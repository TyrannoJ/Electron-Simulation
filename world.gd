extends Node2D

@onready var click=$click
@export var charge:PackedScene
@onready var camera=$Camera2D
@export var test_charge:PackedScene
@onready var static_switch=$CanvasLayer/menu/Panel/VBoxContainer/HBoxContainer/static_charge
@onready var moving_switch=$CanvasLayer/menu/Panel/VBoxContainer/HBoxContainer2/moving_charge
@onready var tilemap=$TileMapLayer
@onready var top_notifier=$click/Top
@onready var bottom_notifier=$click/Bottom
@onready var left_notifier=$click/Left
@onready var right_notifier=$click/Right
var radius=10
func _ready() -> void:
	Global.moving.connect(on_charge_moved)
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			if camera.zoom.x>=0.5:
				camera.zoom*=Vector2(0.9,0.9)#-=Vector2(0.05,0.05)
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP:
			if camera.zoom.x<=5:
				camera.zoom*=Vector2(1.1,1.1)#+=Vector2(0.05,0.05)
	if Input.is_action_just_pressed("potential"):
		print(Global.charges)
		for x in range(0,600):
			
			for y in range(0,400):
				var potential=0
				for p in Global.charges:
					var pos=Vector2(x*2+1,y*2+1)
					var r=pos.distance_to(p[0])
					var e0=8.8541878128*10e-12
					var pot=0
					if p[1]:
						pot=(1/(4*PI*e0))*1e-4/pow(r,2)
					else:
						pot=(1/(4*PI*e0))*-1e-4/pow(r,2)
					potential+=pot
				
				
					
				if potential>10:
					tilemap.set_cell(Vector2i(x,y),0,Vector2i(0,0),1)
				elif potential<-10:
					tilemap.set_cell(Vector2i(x,y),0,Vector2i(0,0),2)
				else:
					tilemap.erase_cell(Vector2i(x,y))
					
		tilemap.show()
	if event is InputEventMouseButton and event.button_index==1 and event.is_released():
		Global.moved_charges=false
		
#func _ready() -> void:
	#tilemap.set_cell(Vector2i(0,0),0,Vector2i(0,0),1)
func _on_click_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index==1 and event.is_pressed() :
			print(Global.charges)
			var placeable=true
			for c in Global.charges:
				
				if get_global_mouse_position().distance_to(c[0]) <=14:
					placeable=false
			if placeable:
				var new_charge=charge.instantiate()
				new_charge.position=get_global_mouse_position()
				var positive_charge
				add_child(new_charge)
				if static_switch.button_pressed:
					new_charge.initialize(false,len(Global.charges))
					positive_charge=false
				else:
					new_charge.initialize(true,len(Global.charges)) 
					positive_charge=true
				new_charge.scale=Vector2(0.5,0.5)
				Global.charges.append([new_charge.position,positive_charge])
		elif event.button_index==2 and event.is_pressed():
			var test=test_charge.instantiate()
			test.position=get_global_mouse_position()
			add_child(test)
			test.scale=Vector2(0.7,0.7)
			if moving_switch.button_pressed:
				test.initialize(false)
			else:
				test.initialize(true)
	if event is InputEventMouseMotion and event.button_mask==MOUSE_BUTTON_MASK_MIDDLE:
		
		camera.position-=event.relative*1/camera.zoom
		
			
		
			
			
func _process(delta: float) -> void:
	pass
	#if Input.is_action_pressed("up") :
		#camera.position.y-=10
	#if Input.is_action_pressed("down") :
		#camera.position.y+=10
	#if Input.is_action_pressed("right") :
		#camera.position.x+=10
	#if Input.is_action_pressed("left") :
		#camera.position.x-=10


func on_charge_moved():
	tilemap.hide()


func _on_time_slider_value_changed(value: float) -> void:
	Engine.time_scale=value
