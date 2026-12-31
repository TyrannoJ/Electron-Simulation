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
var field_timer=0
var old_charges=[]
var line_ends=[]
var destruction=false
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
	if destruction and !moved:
		delete_charge()
	#field_timer+=delta
	#if field_timer>=0.05:
		#if old_charges !=Global.charges:
			#if Global.show_field_lines:
				#print("a")
				##find_field_line()
				#field_timer=0
				#old_charges.clear()
				#for c in Global.charges:
					#old_charges.append(c.duplicate())
			#else:
				#delete_field_lines()
	charge_label.text=str(charge_number)
	#potential_timer+=delta
	if moved:
		if !Global.grid_snapping:
			position=get_global_mouse_position()
		else:
			var mouse_pos=get_global_mouse_position()
			var pos=Vector2(round_to_number(mouse_pos.x,30),round_to_number(mouse_pos.y,30))
			position=pos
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
	var directions=[0,PI/6,PI/3,PI/2,2*PI/3,5*PI/6,-PI,-PI/6,-PI/3,-PI/2,-2*PI/3,-5*PI/6]
	field_line.clear_points()
	#field_line.add_point(position+Vector2(10,10))
	for i in range (0,12):
		var line=Line2D.new()
		
		line.width=1
		line.add_point(self.to_global(Vector2(cos(directions[i])*14,sin(directions[i])*14)))
		for j in range(0,1000):
			
			var pos=line.get_point_position(line.get_point_count()-1)
			
			var real_force=find_point_field(pos)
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
			if pos.x <-10 or pos.x >1200 or pos.y <-10 or pos.y>700:
				
				break
		add_child(line)
		line.top_level=true
		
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
	
func round_to_number(num:float,round:int):
	print(num)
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
	print(min)
	print(max)
	print("")
	if interval_max <= interval_min:
		
		return max
	else:
		
		return min
		
func delete_field_lines():
	for f in field_lines:
		f.queue_free()
	field_lines.clear()
	
func delete_charge():
	Global.charges.pop_at(index)
	Global.charge_objects.pop_at(index)
	queue_free()
		
	


func _on_check_area_area_exited(area: Area2D) -> void:
	if area.is_in_group("field"):
		destruction=true
		
