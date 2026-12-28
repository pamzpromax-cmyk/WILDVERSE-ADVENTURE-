extends Control

func _ready() -> void:
	$Page/Content/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
