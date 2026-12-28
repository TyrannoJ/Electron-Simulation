extends StaticBody2D
@onready var positive=$positive
@onready var negative=$negative
@onready var input_area=$input_area
@onready var charge_label=$charge_label
@onready var field_line=$Line2D
var index=0
var moved=false
var charge_number=1
var potential_timer=0
var old_position
var positive_charge=false
var field_lines=[]
func initialize(charge,ind):
	index=ind
	positive_charge=charge
	if charge==true:
		positive.show()
		negative.hide()
		
	else:
		positive.hide()
		negative.show()
	




func _on_input_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index==1 and !Global.charge_moved and event.is_pressed():
		
		
		old_position=position
		Global.charge_moved=true
		moved=true
	
			
		
func _process(delta: float) -> void:
	#find_field_line()
	charge_label.text=str(charge_number)
	#potential_timer+=delta
	if moved:
		position=get_global_mouse_position()
		Global.charges[index][0]=position
		#if potential_timer>=1:
			#print(position)
			#print(old_position)
			#print("")
			#Global.change_position.emit(index,position,old_position)
			#potential_timer=0
			#old_position=position
			
func end_move():
	if moved:
		moved=false
		Global.change_position.emit(index,position,old_position,positive_charge,charge_number)
		
func find_field_line():
	#if !positive_charge:
		#return
	for f in field_lines:
		f.queue_free()
	field_lines.clear()
	var directions=[Vector2(-10,-10),Vector2(-14,0),Vector2(-10,10),
					Vector2(0,-14),Vector2(0,14),
					Vector2(10,-10),Vector2(14,0),Vector2(10,10),]
	field_line.clear_points()
	field_line.add_point(Vector2(10,10))
	for i in range (0,8):
		var line=Line2D.new()
		line.width=1
		line.add_point(directions[i])
		for j in range(0,1000):
			
			var pos=line.get_point_position(line.get_point_count()-1)
			
			var real_force=find_point_field(self.to_global(pos))
			var force=real_force.normalized()*5
			#if index==0:
				#print(len(field_line.points))
				#print(pos)
				#print(force)
			line.add_point(pos+force)
			#if index==0:
				#if real_force.length()>500:
					#print(real_force.length())
			if real_force.length()>200 and j>5:
				
				break
		add_child(line)
		field_lines.append(line)
	
func find_point_field(pos):
	
	var forces=[]
	
	
	for p in Global.charges:
		var r=pos.distance_to(p[0])
		var e0=8.8541878128*10e-12
		var f=(1/(4*PI*e0))*(1e-4*p[2])/pow(r,2)
		
		var dir =pos.direction_to(p[0])
		if p[1] ==positive_charge:
			dir=-dir
		var force=dir*f
		
		forces.append(force)
	
		
	var final_force=Vector2.ZERO
	for f in forces:
		final_force+=f
	return final_force
	
		
		
		
	
