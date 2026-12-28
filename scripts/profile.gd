extends Control

func _ready() -> void:
	$Page/Content/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	_refresh()

func _refresh() -> void:
	$Page/Content/ProfileLines.text = "\n".join(GameState.get_profile_summary())
	$Page/Content/Health.text = "HEALTH: %d%%    STAMINA: %d%%" % [roundi(GameState.player_health), roundi(GameState.player_stamina)]
	$Page/Content/BadgeLines.text = "BADGES\n" + "\n".join(GameState.get_badge_lines())
