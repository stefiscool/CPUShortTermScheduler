extends HBoxContainer
@export var id = 0


func _ready() -> void:
	if id < Global.statArray.size():
		$Label.text = "Process " + str(id) + ":             "
		$Label2.text = "             " + str(Global.wtArray[id]) 
		$Label3.text = "             " + str(Global.tatArray[id]) + "            "
	else:
		queue_free()
	
