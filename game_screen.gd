extends Node2D
@onready var process = preload("res://process.tscn")
@onready var enemyProcess = preload("res://enemyprocess.tscn")
# Burst = 4, Arrival = 3, Priority = 0
@export var processes = [
		[4, 3, 0],
		[3, 9, 0]
	]
@export var algorithm = "fcfs"
var gantt_chart = GanttGenerator.generate_gantt_chart(processes, int(Global.maxSeconds), algorithm)

func _ready() -> void:
	Global.makeArray = false
	Global.currentProcessID = -1
	Global.seconds = 0.0
	Global.maxSeconds = 15.0
	print("Gantt Chart Output: ", gantt_chart)
	Global.enemyProcessID = gantt_chart[0]
	
	for child in $GanttChart/HBoxContainer.get_children():
		child.queue_free()
	for i in range(int(Global.maxSeconds)):
		var processInstance = process.instantiate()
		$GanttChart/HBoxContainer.add_child(processInstance)
		var enemyProcessInstance = enemyProcess.instantiate()
		$GanttChart/HBoxContainer2.add_child(enemyProcessInstance)

func _process(_delta: float) -> void:
	$GanttChart/GanttChartTime.scale.x = float(Global.seconds/Global.maxSeconds)
	$Labels/TimeLabel.text = "Time Left: " + str(Global.maxSeconds - Global.seconds) + " ns"
	if Global.seconds >= Global.maxSeconds:
		Global.makeArray = true
		await get_tree().create_timer(0.1).timeout
		get_tree().change_scene_to_file("res://game_over.tscn")
		
func _on_timer_timeout() -> void:
	Global.seconds += 1
	Global.enemyProcessID = gantt_chart[Global.seconds]
	if $ReadyQueue.get_child_count() >= 1:
		for child in $ReadyQueue.get_children():
			if child.visible == true:
				child.starveTime -= 1
	if $WaitingQueue.get_child_count() >= 1:
		for child in $WaitingQueue.get_children():
			child.starveTime -= 1
	if $CPU.get_child_count() == 1:
		$CPU.get_child(0,true).burstTime -= 1
	$Timer.start()
