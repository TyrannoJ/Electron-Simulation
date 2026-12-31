extends RigidBody2D
@onready var line=$Line2D
@onready var head=$head
@onready var positive=$positive
@onready var negative=$negative
@onready var check_area=$check_area
var positive_charge=false
var sub_forces=[]
var old_position
var moved=false

func initialize(charge):
	if charge==true:
		positive.show()
		negative.hide()
		positive_charge=true
	else:
		positive.hide()
		negative.show()
		positive_charge=false
		
func _physics_process(delta: float) -> void:
	if moved:
		
		position=get_global_mouse_position()
	
		
	var forces=[]
	for s in sub_forces:
		s.queue_free()
	sub_forces.clear()
	line.global_rotation=0
	for p in Global.charges:
		var r=position.distance_to(p[0])
		var e0=8.8541878128*10e-12
		var f=(1/(4*PI*e0))*(1e-4*p[2])/pow(r,2)
		
		var dir =position.direction_to(p[0])
		if p[1] == positive_charge:
			dir=-dir
		var force=dir*f
		
		forces.append(force)
		var arrow:=Line2D.new()
		arrow.width=1
		if p[1]:
			arrow.default_color=Color.from_hsv(0.0, 1.0, 1.0, 0.867)
		else:
			arrow.default_color=Color.from_hsv(0.642, 1.0, 1.0, 0.827)
		
		arrow.add_point(Vector2(0,0))
		arrow.add_point(force*3)
		sub_forces.append(arrow)
		arrow.z_index=1
		add_child(arrow)
		arrow.z_as_relative=false
		arrow.global_rotation=0
		
		var arrow_head:=Polygon2D.new()
		if p[1]:
			arrow_head.color=Color.from_hsv(0.0, 1.0, 1.0, 0.867)
		else:
			arrow_head.color=Color.from_hsv(0.642, 1.0, 1.0, 0.827)
		arrow_head.polygon=PackedVector2Array([Vector2(-2,0),Vector2(2,0),Vector2(0,-6)])
		
		
		arrow_head.z_index=1
		add_child(arrow_head)
		arrow_head.global_position=position+3*force
		arrow_head.global_rotation=force.angle()+PI/2
		arrow_head.z_as_relative=false
		#arrow_head.global_rotation=0
		sub_forces.append(arrow_head)
	var final_force=Vector2.ZERO
	for f in forces:
		final_force+=f
	if !moved:
		constant_force=final_force
	else:
		constant_force=Vector2.ZERO
	line.set_point_position(1,constant_force*3)
	head.global_position=position+constant_force*3
	head.global_rotation=constant_force.angle()+PI/2


func _on_check_area_area_exited(area: Area2D) -> void:
	
	if area.is_in_group("field"):
		
		Global.moving_charge_objects.remove_at(Global.moving_charge_objects.find(self))
		queue_free()
		
func _on_input_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index==1 and !Global.charge_moved and event.is_pressed():
		
		
		old_position=position
		#Global.charge_moved=true
		moved=true
