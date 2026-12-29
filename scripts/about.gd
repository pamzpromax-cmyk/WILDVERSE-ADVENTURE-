extends Control

func _ready() -> void:
	$Page/Content/BackButton.pressed.connect(_on_back_pressed)
	UINavigation.add_back_arrow(self)

func _on_back_pressed() -> void:
	var destination := GameState.return_scene_path
	if destination.is_empty():
		destination = "res://scenes/main_menu.tscn"
	get_tree().change_scene_to_file(destination)
