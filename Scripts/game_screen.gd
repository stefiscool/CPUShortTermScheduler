extends Node2D
@onready var process = preload("res://Scenes/process.tscn")
@onready var enemyProcess = preload("res://Scenes/enemyprocess.tscn")
# Burst = 4, Arrival = 3, Priority = 0 StarveTime = 10
@export var processes = [
		[3, 3, 0, 10],
		[3, 9, 3, 10],
		[5, 1, 2, 10],
		[2, 1, 1, 10],
		[4, 10, 4, 10],
	]
@export var algorithm = Global.algorithm
var gantt_chart = GanttGenerator.generate_gantt_chart(processes, int(Global.maxSeconds + 1), algorithm)
var tat_array = GanttGenerator.calculate_turnaround_time(processes, gantt_chart)
var wt_array = GanttGenerator.calculate_waiting_time(processes, gantt_chart)
var avg_tat = GanttGenerator.calculate_average_turnaround_time(processes, gantt_chart)
var avg_wt = GanttGenerator.calculate_average_waiting_time(processes, gantt_chart)

func _ready() -> void:
	$Timer.wait_time = Global.diffTime
	Global.makeArray = false
	Global.currentProcessID = -1
	Global.seconds = 0.0
	Global.maxSeconds = 20.0
	print("Gantt Chart Output: ", gantt_chart)
	Global.enemyProcessID = gantt_chart[0]
	Global.tatArray = tat_array
	Global.wtArray = wt_array
	Global.avgTat = avg_tat
	Global.avgWt = avg_wt
	$GanttChart/Label7.text = Global.playerName
	$GanttChart/Label8.text = algorithm + " algorithm"
	for child in $GanttChart/HBoxContainer.get_children():
		child.queue_free()
	for i in range(int(Global.maxSeconds)):
		var processInstance = process.instantiate()
		$GanttChart/HBoxContainer.add_child(processInstance)
		var enemyProcessInstance = enemyProcess.instantiate()
		$GanttChart/HBoxContainer2.add_child(enemyProcessInstance)

func _process(_delta: float) -> void:
	print(Global.currentProcessID)
	$GanttChart/GanttChartTime.scale.x = float(Global.seconds/Global.maxSeconds)
	$Labels/TimeLabel.text = "Time Left: " + str(Global.maxSeconds - Global.seconds) + " ns"
	if Global.seconds >= Global.maxSeconds:
		Global.makeArray = true
		await get_tree().create_timer(0.1).timeout
		get_tree().change_scene_to_file("res://Scenes/game_over.tscn")
		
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
