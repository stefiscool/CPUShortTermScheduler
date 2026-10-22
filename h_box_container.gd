extends HBoxContainer

@export var id = 0
func _ready() -> void:
	if id < Global.statArray.size():
		$Label.text = "Process " + str(Global.statArray[id][0]) + ":             "
		$Label2.text = "             " + str(Global.statArray[id][1]) 
		$Label3.text = "             " + str(Global.statArray[id][2]) + "            "
		if Global.statArray[id][3] == 0:
			$Label.queue_free()
			$Label2.queue_free()
			$Label3.queue_free()
			$Label4.text = "Process " + str(Global.statArray[id][0]) + " was not completed (-10 points)"
		else:
			$Label4.text = "Yes"
	else:
		queue_free()
	
