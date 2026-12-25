extends StaticBody2D
@onready var positive=$positive
@onready var negative=$negative
@onready var input_area=$input_area
var index=0

func initialize(charge,ind):
	index=ind
	if charge==true:
		positive.show()
		negative.hide()
	else:
		positive.hide()
		negative.show()




func _on_input_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseMotion and event.button_mask==MOUSE_BUTTON_MASK_LEFT:
		position=get_global_mouse_position()
		Global.charges[index][0]=position
		Global.moving.emit()
		Global.moved_charges=true
		
	if event is InputEventMouseButton and event.button_index==3 and event.is_released():
		Global.moved_charges=false
	
	
