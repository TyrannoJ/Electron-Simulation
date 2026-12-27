extends Node2D
@onready var line=$Line2D
var field=Vector2.ZERO
func _process(delta: float) -> void:
	var forces=[]
	
	
	for p in Global.charges:
		var r=position.distance_to(p[0])
		var e0=8.8541878128*10e-12
		var f=(1/(4*PI*e0))*(1e-4*p[2])/pow(r,2)
		
		var dir =position.direction_to(p[0])
		if p[1]:
			dir=-dir
		var force=dir*f
		
		forces.append(force)
	
		
	var final_force=Vector2.ZERO
	field=final_force
	for f in forces:
		final_force+=f
	line.rotation=final_force.angle()
	
	
	
