extends PanelContainer

var regex: RegEx = RegEx.new()
var node_number: int = 1
var processID = -1

func _ready() -> void:
	regex.compile("\\d+$")


func _process(_delta: float) -> void:
	
	$Label.text =str(node_number)
	var result = regex.search(self.name)
	if result:
		node_number = result.get_string().to_int()
		if node_number != 1:
			node_number = (node_number/2)+1
	if (node_number - 1) == int(Global.seconds):
		if Global.currentProcessID != -1:
			processID = Global.currentProcessID
			$Label.text = "P" + str(processID) 
		else:
			$Label.text = ""
	match processID:
		-1:
			$ColorRect.color = Color(0.541, 0.541, 0.541, 1.0)
		0:
			$ColorRect.color = Color(1.0, 1.0, 0.0, 1.0)
		1:
			$ColorRect.color = Color(1.0, 0.0, 0.0, 1.0)
		2:
			$ColorRect.color = Color(0.0, 0.0, 1.0, 1.0)
		3:
			$ColorRect.color = Color(0.0, 0.808, 0.0, 1.0)
		4:
			$ColorRect.color = Color(0.194, 0.198, 0.0, 1.0)
		5:
			$ColorRect.color = Color(0.412, 0.597, 1.0, 1.0)
		6:
			$ColorRect.color = Color(0.219, 0.001, 0.489, 1.0)
