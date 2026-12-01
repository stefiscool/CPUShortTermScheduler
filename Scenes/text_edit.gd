extends TextEdit


func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			accept_event()


func _on_text_changed() -> void:
	Global.playerName = text
