extends Control

func _ready() -> void:
	$Content/PlayButton.pressed.connect(_on_play_pressed)
	$Content/ContinueButton.pressed.connect(_on_continue_pressed)
	$Content/CharactersButton.pressed.connect(_on_characters_pressed)
	$Content/SettingsButton.pressed.connect(_on_settings_pressed)
	$Content/RewardsButton.pressed.connect(_on_rewards_pressed)
	$Content/StoreButton.pressed.connect(_on_store_pressed)
	$Content/AboutButton.pressed.connect(_on_about_pressed)
	$Content/ExitButton.pressed.connect(_on_exit_pressed)
	$Content/WalletLabel.text = "CREDITS: " + str(GameState.credits) + " CR"

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world_select.tscn")

func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world_3d.tscn")

func _on_characters_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/character_select.tscn")

func _on_settings_pressed() -> void:
	GameState.return_scene_path = "res://scenes/main_menu.tscn"
	GameState.secondary_return_scene_path = ""
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_rewards_pressed() -> void:
	GameState.return_scene_path = "res://scenes/main_menu.tscn"
	get_tree().change_scene_to_file("res://scenes/rewards.tscn")

func _on_store_pressed() -> void:
	GameState.return_scene_path = "res://scenes/main_menu.tscn"
	get_tree().change_scene_to_file("res://scenes/frontier_store.tscn")

func _on_about_pressed() -> void:
	GameState.return_scene_path = "res://scenes/main_menu.tscn"
	get_tree().change_scene_to_file("res://scenes/about.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
