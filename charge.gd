extends StaticBody2D
@onready var positive=$positive
@onready var negative=$negative
@onready var input_area=$input_area
@onready var charge_label=$charge_label
var index=0
var moved=false
var charge_number=1
var potential_timer=0
var old_position
var positive_charge=false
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
		
		
		
	
