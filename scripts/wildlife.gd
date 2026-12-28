extends Control

func _ready() -> void:
	UINavigation.add_back_arrow(self)
	$Page/Content/Count.text = "FIELD RECORDS: " + str(GameState.discoveries) + " discoveries logged"
	$Page/Content/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/world_3d.tscn"))
