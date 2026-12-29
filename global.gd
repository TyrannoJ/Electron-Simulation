extends Node

var charges=[]
var charge_objects=[]
var moving_charge_objects=[]
var charge_moved=false
var potential_values=[]
var color_values=[]
var old_potential_values=[]
var old_color_values=[]
var field_values=[]
var show_field_lines=true
signal change_position(index,pos,old_pos,charge,charge_number)
var grid_snapping=false
var auto_potential=false
func _ready() -> void:
	for x in range(0,600):
		potential_values.append([])
		old_potential_values.append([])
		old_color_values.append([])
		color_values.append([])
		if x%100==0:
			await get_tree().process_frame
			
		for y in range(0,400):
			potential_values[x].append(0)
			old_potential_values[x].append(0)
			old_color_values[x].append(Vector2i(-1,-1))
			color_values[x].append(Vector2i(-1,-1))
