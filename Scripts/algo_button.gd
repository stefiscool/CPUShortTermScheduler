extends Button


func _on_pressed() -> void:
	Global.algorithm = text
	get_tree().change_scene_to_file("res://Scenes/game_screen.tscn")
