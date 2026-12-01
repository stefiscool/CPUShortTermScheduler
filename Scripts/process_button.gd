extends Button

@export var processName = "Web Browser"
@export var processID = 1
@export var originalBurstTime = 2
@export var priority = 0
var burstTime = 2
@export var arrivalTime = 0
@export var starveTime = 10
var completionTime = 0
var wt = 0
var completed = 0
enum State {READY, RUNNING, WAITING, TERMINATED, STARVED}
var currentState: State = State.READY
var changed = false
var finished = false
var terminated = false

func _ready() -> void:
	burstTime = originalBurstTime

func _process(_delta: float) -> void:
	if Global.makeArray == true and finished == false:
		Global.statArray.append([processID,((completionTime-arrivalTime)-originalBurstTime),(completionTime-arrivalTime),completed])
		finished = true
	if starveTime <= 0:
		currentState = State.STARVED
	if Global.seconds >= arrivalTime: 
		visible = true
	text = "P" + str(processID) + " " + str(processName) + " BT:" + str(burstTime) + " ST: " + str(starveTime) + " PR: " + str(priority)
	if burstTime <= 0:
		currentState = State.TERMINATED
		burstTime = 0
		
	match currentState:
		State.READY:
			reparent($"..",true)
		State.RUNNING:
			Global.currentProcessID = processID
			reparent($"../../CPU",true)
		State.WAITING:
			reparent($"../../WaitingQueue",true)
		State.TERMINATED:
			completed = 1
			if terminated == false:
				completionTime = int(Global.seconds)
				terminated = true
			if changed == false:
				Global.currentProcessID = -1
				changed = true
			reparent($"../../Terminated",true)
		State.STARVED:
			text = "PROCESS STARVED"
func _on_pressed() -> void:
	if currentState == State.READY and $"../../CPU".get_child_count() == 0:
		currentState = State.RUNNING
	if currentState == State.RUNNING:
		Global.currentProcessID = -1
		currentState = State.WAITING
	if currentState == State.WAITING and $"../../CPU".get_child_count() == 0:
		currentState = State.RUNNING
		
	
