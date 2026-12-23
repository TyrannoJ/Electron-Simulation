extends Node2D
@export var human:PackedScene
@onready var density_slider=$CanvasLayer/Control/Density_Slider
@onready var density_label=$CanvasLayer/Control/Density_Label
@onready var current_density=$CanvasLayer/Control/Current_Density_Label
@onready var start_button=$CanvasLayer/Control/Start_Simulation
@onready var iteration_timer=$Iteration_Timer
@onready var iteration_time=$CanvasLayer/Control/Iteration_time
@onready var regenerate=$CanvasLayer/Control/Regenerate
@onready var infect=$CanvasLayer/Control/Infect
@onready var auto_mode=$CanvasLayer/Control/Auto
@onready var infected_label=$CanvasLayer/Control/Infected_Number
@onready var people_label=$CanvasLayer/Control/People_Number
var last_infected_number=0
var infected_number=0
var max_x=6000
var max_y=6000
var step_width=100
var threshold=60
var last_threshold=60
var human_list=[]
var current_iteration=0
var time=0.1
func _ready() -> void:
	spawn_humans()
	$Camera2D.position=Vector2(max_x/2,max_y/2)
func spawn_humans():
	threshold=float(density_slider.value)
	last_threshold=threshold
	current_density.text="Current Density: "+str(last_threshold)
	for x in range(0,max_x,step_width):
		for y in range(0,max_y,step_width):
			if randf_range(0,100)<threshold:
				var hu=human.instantiate()
				add_child(hu)
				hu.position=Vector2(x,y)
				human_list.append(hu)
				
func _unhandled_input(_event):
	if Input.is_action_just_pressed("map"):
		for hu in human_list:
			hu.queue_free()
		human_list.clear()
		spawn_humans()
func _process(delta: float) -> void:
	density_label.text=str(density_slider.value)
	iteration_time.text=str(round_to_decimals($Iteration_Timer.time_left,2))
	
	infected_label.text="Number of Infected: "+str(infected_number)
	people_label.text="Number of People: "+str(len(human_list))
	
	
func round_to_decimals(value: float, decimals: int) -> float:
	var factor = pow(10, decimals)
	return round(value * factor) / factor
	

func infect_random():
	var next_zombie=randi_range(0,len(human_list)-1)
	human_list[next_zombie].infect(current_iteration)



func _on_start_simulation_pressed() -> void:
	if iteration_timer.paused:
		iteration_timer.paused=false
	else:
		iteration_timer.start(time)

#func auto():
	


func _on_stop_simulation_pressed() -> void:
	iteration_timer.paused=true


func _on_iteration_timer_timeout() -> void:
	var counter=0
	for hu in human_list:
		if hu.zombie==true:
			counter+=1
	infected_number=counter
	Global.next_iteration.emit()
	current_iteration+=1
	last_infected_number=infected_number
	
	


func _on_regenerate_pressed() -> void:
	infected_number=0
	iteration_timer.stop()
	current_iteration=0
	for hu in human_list:
		hu.queue_free()
	human_list.clear()
	spawn_humans()


func _on_infect_pressed() -> void:
	infect_random()


func _on_auto_pressed() -> void:
	#auto()
	pass
