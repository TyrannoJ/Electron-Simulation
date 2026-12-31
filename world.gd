extends Node2D

@onready var click=$click
@export var charge:PackedScene
@onready var camera=$Camera2D
@export var test_charge:PackedScene
@onready var static_switch=$CanvasLayer/menu/Panel/VBoxContainer/HBoxContainer/static_charge
@onready var moving_switch=$CanvasLayer/menu/Panel/VBoxContainer/HBoxContainer2/moving_charge
@onready var tilemap=$TileMapLayer
@onready var top_notifier=$top
@onready var bottom_notifier=$bottom
@onready var left_notifier=$left
@onready var right_notifier=$right
@onready var menu=$CanvasLayer/menu
@onready var fps_label=$CanvasLayer/menu/Panel/VBoxContainer/FPS
@export var compass:PackedScene
@onready var grid_button=$CanvasLayer/menu/Panel/VBoxContainer/grid
@onready var grid_map=$grid
var field_timer=0
var field_lines=[]
var arrow_heads=[]
var radius=10
var old_charges=[]

func _ready() -> void:
	Global.change_position.connect(on_charge_moved)
	for x in range(0,1200,40):
		Global.field_values.append([])
		for y in range(0,700,40):
			var co=compass.instantiate()
			co.position=Vector2(x,y)
			#add_child(co)
			Global.field_values[x/40].append(co)
	for x in range(0,1200):
		for y in range(0,700):
			if x%30==0 or y%30==0:
				grid_map.set_cell(Vector2i(x,y),1,Vector2i(0,0))
				
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			if camera.zoom.x>=1:
				camera.zoom*=Vector2(0.9,0.9)#-=Vector2(0.05,0.05)
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP:
			if camera.zoom.x<=5:
				camera.zoom*=Vector2(1.1,1.1)#+=Vector2(0.05,0.05)
	if Input.is_action_just_pressed("potential"):
		show_potential()
	if event is InputEventMouseButton and event.is_released() and event.button_index==1:
		for c in Global.charge_objects:
			c.end_move()
		Global.charge_moved=false
	
		
#func _ready() -> void:
	#tilemap.set_cell(Vector2i(0,0),0,Vector2i(0,0),1)
func _on_click_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		
		if event.button_index==1 and event.is_pressed() :
			
			
			var placeable=true
			for c in Global.charges:
				
				if get_global_mouse_position().distance_to(c[0]) <=14:
					
					placeable=false
			if placeable:
				var new_charge=charge.instantiate()
				if !Global.grid_snapping:
					new_charge.position=get_global_mouse_position()
				else:
					var mouse_pos=get_global_mouse_position()
					var pos=Vector2(round_to_number(mouse_pos.x,30),round_to_number(mouse_pos.y,30))
					new_charge.position=pos
				
				var positive_charge
				add_child(new_charge)
				if static_switch.button_pressed:
					new_charge.initialize(false,len(Global.charges))
					positive_charge=false
				else:
					new_charge.initialize(true,len(Global.charges)) 
					positive_charge=true
				#new_charge.scale=Vector2(0.5,0.5)
				Global.charges.append([new_charge.position,positive_charge,1])
				Global.charge_objects.append(new_charge)
				update_potential(new_charge.position,positive_charge)
			#else:
				#near_charge.charge_number+=1
				#Global.charges[near_charge.index][2]+=1
				
		elif event.button_index==2 and event.is_pressed():
			var test=test_charge.instantiate()
			test.position=get_global_mouse_position()
			add_child(test)
			#test.scale=Vector2(0.7,0.7)
			if moving_switch.button_pressed:
				test.initialize(false)
			else:
				test.initialize(true)
			Global.moving_charge_objects.append(test)
	if event is InputEventMouseMotion and event.button_mask==MOUSE_BUTTON_MASK_MIDDLE:
		var moveable=true
		if event.relative.y>0 and top_notifier.is_on_screen():
			moveable=false
		if event.relative.y<0 and bottom_notifier.is_on_screen():
			moveable=false
		if event.relative.x<0 and right_notifier.is_on_screen():
			moveable=false
		if event.relative.x>0 and left_notifier.is_on_screen():
			moveable=false
		if moveable:
			camera.position-=event.relative*1/camera.zoom
		
	
func round_to_number(num:float,round:int):
	
	var max=0
	var min=0
	for i in range(int(floorf(num)),100000):
		if i%round==0:
			max=i
			break
	for i in range(int(floorf(num)),-100000,-1):
		if i%round==0:
			min=i
			break
	var interval_max=abs(num-max)
	var interval_min=abs(num-min)
	
	
	if interval_max <= interval_min:
		
		return max
	else:
		
		return min
func update_potential(charge_pos,charge):
	for x in range(0,600):
		if x%50==0:
			await get_tree().process_frame
		#print(Engine.get_process_frames())
		for y in range(0,400):
			
			var potential=0
			
			var pos=Vector2(x*2+1,y*2+1)
			var r=pos.distance_to(charge_pos)
			var e0=8.8541878128*10e-12
			var pot=0
			if charge:
				pot=(1/(4*PI*e0))*1e-4/pow(r,2)
			else:
				pot=(1/(4*PI*e0))*-1e-4/pow(r,2)
			Global.potential_values[x][y]+=pot
			potential=Global.potential_values[x][y]
			var color_value=0
			if potential>=50:
				color_value=Vector2i(0,0)
			elif potential >=10:
				color_value=Vector2i(1,0)
			elif potential >=5:
				color_value=Vector2i(2,0)
			elif potential >=2:
				color_value=Vector2i(3,0)
			elif potential >=1:
				color_value=Vector2i(4,0)
			elif potential<=-50:
				color_value=Vector2i(0,1)
			elif potential<=-10:
				color_value=Vector2i(1,1)
			elif potential<=-5:
				color_value=Vector2i(2,1)
			elif potential<=-2:
				color_value=Vector2i(3,1)
			elif potential<=-1:
				color_value=Vector2i(4,1)
			else:
				color_value=Vector2i(-1,-1)
			
			Global.color_values[x][y]=color_value
	#print("finished")
	make_potential()
func make_potential():
	tilemap.hide()
	await get_tree().process_frame
	await get_tree().process_frame
	var skip_counter=0
	for x in range(0,600):
		if x%10==0:
			
			await get_tree().process_frame
			
		for y in range(0,400):
		
			var potential=Global.potential_values[x][y]
			var color_value=Global.color_values[x][y]
		
			if color_value==Global.old_color_values[x][y]:
				skip_counter+=1
				continue
			else:
				Global.old_color_values[x][y]=color_value
			if color_value !=Vector2i(-1,-1):
				#tilemap.set_cell(Vector2i(x,y),0,Vector2i(0,0),color_value)
				tilemap.set_cell(Vector2i(x,y),3,color_value)
			else:
				tilemap.erase_cell(Vector2i(x,y))
	Global.old_potential_values.clear()
	for p in Global.potential_values:
		Global.old_potential_values.append(p.duplicate())
	#print(skip_counter)
	if Global.auto_potential:
		show_potential()
func show_potential():
	##print(Global.charges)
	#tilemap.hide()
	#await get_tree().process_frame
	#await get_tree().process_frame
	#var skip_counter=0
	#for x in range(0,600):
		##if x%10==0:
			##await get_tree().process_frame
			#
		#for y in range(0,400):
		#
			#var potential=Global.potential_values[x][y]
			#var color_value=Global.color_values[x][y]
		#
			#if color_value==Global.old_color_values[x][y]:
				#skip_counter+=1
				#continue
			#else:
				#Global.old_color_values[x][y]=color_value
			#if color_value !=Vector2i(-1,-1):
				##tilemap.set_cell(Vector2i(x,y),0,Vector2i(0,0),color_value)
				#tilemap.set_cell(Vector2i(x,y),3,color_value)
			#else:
				#tilemap.erase_cell(Vector2i(x,y))
	#Global.old_potential_values.clear()
	#for p in Global.potential_values:
		#Global.old_potential_values.append(p.duplicate())
	tilemap.show()
	#print(skip_counter)
			
func _process(delta: float) -> void:
	field_timer+=delta
	if field_timer>=0.05:
		if old_charges !=Global.charges:
			if Global.show_field_lines:
				
				find_field_line()
				field_timer=0
				old_charges.clear()
				for c in Global.charges:
					old_charges.append(c.duplicate())
			else:
				delete_field_lines()
	if Global.charge_moved:
		tilemap.hide()
	fps_label.text="FPS: "+str(Engine.get_frames_per_second())
	


func on_charge_moved(index,charge_pos,old_pos,positive,charge_number):
	tilemap.hide()
	for x in range(0,600):
		if x%100==0:
			await get_tree().process_frame
			
		for y in range(0,400):
			var pos=Vector2(x*2+1,y*2+1)
			var r=pos.distance_to(old_pos)
			var e0=8.8541878128*10e-12
			var pot_old=0
			if positive:
				pot_old=(1/(4*PI*e0))*1e-4/pow(r,2)
			else:
				pot_old=(1/(4*PI*e0))*-1e-4/pow(r,2)
			
			
			r=pos.distance_to(charge_pos)
			
			var pot=0
			if positive:
				pot=(1/(4*PI*e0))*1e-4/pow(r,2)
			else:
				pot=(1/(4*PI*e0))*-1e-4/pow(r,2)
			Global.potential_values[x][y]-=pot_old
			Global.potential_values[x][y]+=pot
			var potential=Global.potential_values[x][y]
			var color_value=0
			if potential>=50:
				color_value=Vector2i(0,0)
			elif potential >=10:
				color_value=Vector2i(1,0)
			elif potential >=5:
				color_value=Vector2i(2,0)
			elif potential >=2:
				color_value=Vector2i(3,0)
			elif potential >=1:
				color_value=Vector2i(4,0)
			elif potential<=-50:
				color_value=Vector2i(0,1)
			elif potential<=-10:
				color_value=Vector2i(1,1)
			elif potential<=-5:
				color_value=Vector2i(2,1)
			elif potential<=-2:
				color_value=Vector2i(3,1)
			elif potential<=-1:
				color_value=Vector2i(4,1)
			else:
				color_value=Vector2i(-1,-1)
			
			Global.color_values[x][y]=color_value
	make_potential()


func _on_time_slider_value_changed(value: float) -> void:
	Engine.time_scale=value


func _on_potential_pressed() -> void:
	show_potential()




func _on_grid_toggled(toggled_on: bool) -> void:
	
	Global.grid_snapping=toggled_on


func _on_field_toggled(toggled_on: bool) -> void:
	Global.show_field_lines=toggled_on
	if !toggled_on:
		old_charges=[]
		delete_field_lines()
		#for c in Global.charge_objects:
			#c.delete_field_lines()
func _on_auto_potential_toggled(toggled_on: bool) -> void:
	Global.auto_potential=toggled_on
	if toggled_on:
		show_potential()


func _on_field_lines_pressed() -> void:
	#for c in Global.charge_objects:
		#c.find_field_line()
	find_field_line()
		
func find_field_line():
	#if !positive_charge:
		#return
	var arrow_size=PackedVector2Array([Vector2(-3,0),Vector2(3,0),Vector2(0,9)])
	var start_points=[]
	var end_points=[]
	for f in field_lines:
		f.queue_free()
	field_lines.clear()
	for ar in arrow_heads:
		for a in ar:
			a.queue_free()
	arrow_heads.clear()
	var directions=[0,PI/6,PI/3,PI/2,2*PI/3,5*PI/6,-PI,-PI/6,-PI/3,-PI/2,-2*PI/3,-5*PI/6]
	
	for c in Global.charge_objects:
		for i in range (0,12):
			var line=Line2D.new()
			
			line.width=1
			line.add_point(c.to_global(Vector2(cos(directions[i])*14,sin(directions[i])*14)))
			start_points.append(line.get_point_position(line.get_point_count()-1))
			var current_arrow_heads=[]
			for j in range(0,1000):
				
				var pos=line.get_point_position(line.get_point_count()-1)
				
				var real_force=find_point_field(pos,c.positive_charge)
				var force=real_force.normalized()*5
				#if index==0:
					#print(len(field_line.points))
					#print(pos)
					#print(force)
				line.add_point(pos+force)
				#if index==0:
					#if real_force.length()>500:
						#print(real_force.length())
				if j%20==0:
					var arrow_head:=Polygon2D.new()
					
						
					arrow_head.polygon=arrow_size

					arrow_head.z_index=1
					add_child(arrow_head)
					if !c.positive_charge:
						arrow_head.global_rotation=force.angle()+PI/2
					else:
						arrow_head.global_rotation=force.angle()-PI/2
					arrow_head.global_position=pos+force
					arrow_head.z_as_relative=false
					current_arrow_heads.append(arrow_head)
					
				#if j==2 and !c.positive_charge:
					#
					#var arrow_head:=Polygon2D.new()
					#
						#
					#arrow_head.polygon=PackedVector2Array([Vector2(-2,0),Vector2(2,0),Vector2(0,-6)])
#
					#arrow_head.z_index=1
					#add_child(arrow_head)
					#
					#arrow_head.global_rotation=force.angle()-PI/2
					#arrow_head.global_position=pos+force
					#arrow_head.z_as_relative=false
					#current_arrow_heads.append(arrow_head)
				var end=false
				if real_force.length()>200 and j>5:
					end=true
				if pos.x <0 or pos.x >1180 or pos.y <0 or pos.y>650:
					end=true
				
				if end:
					end_points.append(pos+force)
					#if c.positive_charge:
						#var arrow_head:=Polygon2D.new()
						#
							#
						#arrow_head.polygon=PackedVector2Array([Vector2(-2,0),Vector2(2,0),Vector2(0,-6)])
#
						#arrow_head.z_index=1
						#add_child(arrow_head)
						#
						#arrow_head.global_rotation=force.angle()+PI/2
						#arrow_head.global_position=line.points[len(line.points)-4]
						#arrow_head.z_as_relative=false
						#current_arrow_heads.append(arrow_head)
					break
			add_child(line)
			line.top_level=true
			arrow_heads.append(current_arrow_heads)
			field_lines.append(line)
	var flags=[]
	for i in range(0,len(end_points)):
		var near=false
		
		
		for j in range(0,len(start_points)):
			if end_points[i].distance_to(start_points[j]) <4:
				if end_points[j].distance_to(start_points[i]) <6: #think about
					
					start_points[i]=Vector2(-100,-100)
					near=true
		flags.append(near)
	if len(field_lines) !=len(flags):
		return
	for i in range(0,len(field_lines)):
		#if flags[i]:
			#field_lines[i].default_color=Color(1.0, 0.0, 0.883, 1.0)
			#arrow_heads[i].color=Color(1.0, 0.0, 0.883, 1.0)
		
		field_lines[i].visible=!flags[i]
		for a in arrow_heads[i]:
			a.visible=!flags[i]
func find_point_field(pos,positive_charge):
	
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
		
func delete_field_lines():
	for f in field_lines:
		f.queue_free()
	field_lines.clear()
	
	for ar in arrow_heads:
		for a in ar:
			a.queue_free()
	arrow_heads.clear()
