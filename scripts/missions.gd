extends Control

func _ready() -> void:
	UINavigation.add_back_arrow(self)
	$Page/Content/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/gameplay.tscn"))
