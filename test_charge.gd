extends RigidBody2D
@onready var line=$Line2D
@onready var head=$head
@onready var positive=$positive
@onready var negative=$negative
var positive_charge=false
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
	var forces=[]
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
	var final_force=Vector2.ZERO
	for f in forces:
		final_force+=f
	
	constant_force=final_force
	line.set_point_position(1,constant_force*3)
	head.position=constant_force*3
	head.rotation=constant_force.angle()+PI/2
