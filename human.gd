extends StaticBody3D
var zombie=false
var current_iteration=0
var iteration_infected=-1
func _ready() -> void:
	Global.next_iteration.connect(_on_next_iteration)
func infect_neighbor():
	if zombie==false or iteration_infected!=current_iteration-1:
		return
	if $RayCast3D.is_colliding():
		var next_human=$RayCast3D.get_collider()
		if next_human.is_in_group("humans"):
			if next_human.zombie==false:
				next_human.infect(current_iteration)
	if $RayCast3D2.is_colliding():
		var next_human=$RayCast3D2.get_collider()
		if next_human.is_in_group("humans"):
			if next_human.zombie==false:
				next_human.infect(current_iteration)
	if $RayCast3D3.is_colliding():
		var next_human=$RayCast3D3.get_collider()
		if next_human.is_in_group("humans"):
			if next_human.zombie==false:
				next_human.infect(current_iteration)
	if $RayCast3D4.is_colliding():
		var next_human=$RayCast3D4.get_collider()
		if next_human.is_in_group("humans"):
			if next_human.zombie==false:
				next_human.infect(current_iteration)
				
func infect(it):
	$Human.hide()
	$Zombie.show()
	zombie=true
	iteration_infected=it

func _on_next_iteration():
	infect_neighbor()
	current_iteration+=1
	
