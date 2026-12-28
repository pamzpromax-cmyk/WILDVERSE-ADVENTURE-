extends Control

func _ready() -> void:
	$HUD/TopBar/MissionButton.pressed.connect(_open_missions)
	$HUD/TopBar/MenuButton.pressed.connect(_open_menu)
	$HUD/TouchControls/DiscoverButton.pressed.connect(_discover)
	$HUD/TouchControls/JournalButton.pressed.connect(_open_missions)

func _discover() -> void:
	$HUD/Message.text = "Discovery logged! Explore nearby trails to find more."

func _open_missions() -> void:
	get_tree().change_scene_to_file("res://scenes/missions.tscn")

func _open_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
