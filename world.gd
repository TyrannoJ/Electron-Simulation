extends Node2D

@onready var click=$click
@export var charge:PackedScene
@onready var camera=$Camera2D
@export var test_charge:PackedScene
@onready var static_switch=$CanvasLayer/menu/Panel/VBoxContainer/HBoxContainer/static_charge
@onready var moving_switch=$CanvasLayer/menu/Panel/VBoxContainer/HBoxContainer2/moving_charge

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			if camera.zoom.x>=0.5:
				camera.zoom*=Vector2(0.9,0.9)#-=Vector2(0.05,0.05)
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP:
			if camera.zoom.x<=5:
				camera.zoom*=Vector2(1.1,1.1)#+=Vector2(0.05,0.05)
	
func _on_click_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index==1 and event.is_pressed():
			var new_charge=charge.instantiate()
			new_charge.position=get_global_mouse_position()
			var positive_charge
			add_child(new_charge)
			if static_switch.button_pressed:
				new_charge.initialize(false)
				
				positive_charge=false
			else:
				new_charge.initialize(true)
				
				positive_charge=true
			
			Global.charges.append([new_charge.position,positive_charge])
		elif event.button_index==2 and event.is_pressed():
			var test=test_charge.instantiate()
			test.position=get_global_mouse_position()
			add_child(test)
			if moving_switch.button_pressed:
				test.initialize(false)
			else:
				test.initialize(true)
			
			
func _process(delta: float) -> void:
	if Input.is_action_pressed("up"):
		camera.position.y-=10
	if Input.is_action_pressed("down"):
		camera.position.y+=10
	if Input.is_action_pressed("right"):
		camera.position.x+=10
	if Input.is_action_pressed("left"):
		camera.position.x-=10





func _on_time_slider_value_changed(value: float) -> void:
	Engine.time_scale=value
