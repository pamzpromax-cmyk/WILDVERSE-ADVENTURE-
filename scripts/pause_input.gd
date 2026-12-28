extends Node

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if event is InputEventKey and (event as InputEventKey).echo:
		return
	var world := get_parent()
	if world == null:
		return
	if get_tree().paused:
		world.call("_resume_game")
	else:
		world.call("_toggle_pause")
	get_viewport().set_input_as_handled()
