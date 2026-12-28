extends Control

var chosen_character := "Ranger"

func _ready() -> void:
	chosen_character = GameState.selected_character
	UINavigation.add_back_arrow(self)
	$Page/Content/Cards/ChooseRanger.pressed.connect(func(): _choose("Ranger"))
	$Page/Content/Cards/ChooseTracker.pressed.connect(func(): _choose("Tracker"))
	$Page/Content/Cards/ChooseScout.pressed.connect(func(): _choose("Scout"))
	$Page/Content/Cards/ChooseAmuzah.pressed.connect(func(): _choose("Amuzah Promax"))
	$Page/Content/StartButton.pressed.connect(_start)
	$Page/Content/BackButton.pressed.connect(_back)
	_update_status()

func _choose(character: String) -> void:
	chosen_character = character
	GameState.selected_character = character
	GameState.save_game()
	_update_status()

func _update_status() -> void:
	if chosen_character == "Amuzah Promax":
		$Page/Content/Status.text = "SELECTED EXPLORER: AMUZAH PROMAX — CREATOR & FIELD LEADER"
	else:
		$Page/Content/Status.text = "SELECTED EXPLORER: " + chosen_character.to_upper()

func _start() -> void:
	GameState.selected_character = chosen_character
	GameState.save_game()
	get_tree().change_scene_to_file("res://scenes/world_select.tscn")

func _back() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
