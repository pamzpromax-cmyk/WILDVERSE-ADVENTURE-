extends Control

func _ready() -> void:
	$HUD/TopBar/MissionButton.pressed.connect(_open_missions)
	$HUD/TopBar/MenuButton.pressed.connect(_open_menu)
	$HUD/TopBar/FieldGuideButton.pressed.connect(_open_wildlife)
	$HUD/TopBar/InventoryButton.pressed.connect(_open_inventory)
	$HUD/TouchControls/DiscoverButton.pressed.connect(_discover)
	$HUD/TouchControls/JournalButton.pressed.connect(_open_missions)
	_update_status()

func _update_status() -> void:
	$HUD/Info.text = "EXPLORER: " + GameState.selected_character.to_upper() + "     REGION: " + GameState.selected_region.to_upper() + "     DISCOVERIES: " + str(GameState.discoveries)

func _discover() -> void:
	GameState.discoveries += 1
	$HUD/Message.text = "New field discovery recorded!"
	_update_status()

func _open_missions() -> void:
	get_tree().change_scene_to_file("res://scenes/missions.tscn")

func _open_wildlife() -> void:
	get_tree().change_scene_to_file("res://scenes/wildlife.tscn")

func _open_inventory() -> void:
	get_tree().change_scene_to_file("res://scenes/inventory.tscn")

func _open_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
