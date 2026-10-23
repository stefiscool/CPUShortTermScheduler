extends Node2D
var score = 100

func _ready() -> void:
	print(Global.statArray)
	$HBoxContainer3/Label2.text = str(get_column_average(1))+ "          "
	$HBoxContainer3/Label3.text = str(get_column_average(2))
	$Score.text = "Score: " + str(100 - get_column_average(1) - get_column_average(2) - (count_zeros_in_column_four(Global.statArray)*10)) + "/100"
	$HBoxContainer4/Label2.text = str(Global.avgWt)+ "          "
	$HBoxContainer4/Label3.text = str(Global.avgTat)
	$Score2.text = "Score: " + str(100 - Global.avgWt - Global.avgTat) + "/100"
	if (100 - Global.avgWt - Global.avgTat) == (100 - get_column_average(1) - get_column_average(2) - (count_zeros_in_column_four(Global.statArray)*10)):
		$Label7.text = "Draw"
	elif (100 - Global.avgWt - Global.avgTat) > (100 - get_column_average(1) - get_column_average(2) - (count_zeros_in_column_four(Global.statArray)*10)):
		$Label7.text = "Defeat"
	else:
		$Label7.text = "Victory"
func _on_button_pressed() -> void:
	Global.statArray = []
	get_tree().change_scene_to_file("res://game_screen.tscn")

func get_column_average(column_index: int) -> float:
	var total_rows = Global.statArray.size()
	if total_rows == 0:
		return 0.0 
	
	var sum = 0.0
	var valid_rows = 0
	
	for row in Global.statArray:
		if row[3] != 0:
			sum += float(row[column_index])
			valid_rows += 1
	if valid_rows == 0:
		return 0.0
		
	return sum / float(valid_rows)
	
func count_zeros_in_column_four(array_2d: Array) -> int:
	var zero_count = 0
	
	for row in array_2d:
		if row.size() > 3 and row[3] == 0:
			zero_count += 1
			
	return zero_count
