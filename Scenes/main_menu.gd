extends Node2D



func _process(delta: float) -> void:
	if Input.is_action_pressed("alt"):
		get_tree().change_scene_to_file("res://Scenes/game_screen.tscn")
