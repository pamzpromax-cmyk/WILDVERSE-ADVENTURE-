extends Control

func _ready() -> void:
	UINavigation.add_back_arrow(self)
	$Page/Content/BackButton.pressed.connect(_go_back)
	_refresh()

func _refresh() -> void:
	$Page/Content/ProfileLines.text = "\n".join(GameState.get_profile_summary())
	$Page/Content/Health.text = "HEALTH: %d%%    STAMINA: %d%%" % [roundi(GameState.player_health), roundi(GameState.player_stamina)]
	$Page/Content/BadgeLines.text = "BADGES\n" + "\n".join(GameState.get_badge_lines())

func _go_back() -> void:
	var destination := GameState.secondary_return_scene_path
	if not destination.is_empty():
		GameState.secondary_return_scene_path = ""
	else:
		destination = GameState.return_scene_path
	get_tree().change_scene_to_file(destination)
