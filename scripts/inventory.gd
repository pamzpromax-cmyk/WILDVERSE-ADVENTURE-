extends Control

func _ready() -> void:
	UINavigation.add_back_arrow(self)
	$Page/Content/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/world_3d.tscn"))
	_refresh_inventory()

func _refresh_inventory() -> void:
	var lines := PackedStringArray()
	lines.append("DISCOVERED LANDMARKS: " + str(GameState.discoveries))
	lines.append("")
	lines.append("COLLECTED FIELD ITEMS")
	if GameState.inventory.is_empty():
		lines.append("No research items collected yet. Look for glowing markers in the world.")
	else:
		for item_name in GameState.inventory.keys():
			lines.append(str(item_name) + "  x" + str(GameState.inventory[item_name]))
	var summary := Label.new()
	summary.name = "CollectedItemsSummary"
	summary.text = "\n".join(lines)
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.custom_minimum_size = Vector2(0, 145)
	summary.add_theme_font_size_override("font_size", 20)
	var content := $Page/Content
	content.add_child(summary)
	content.move_child(summary, content.get_child_count() - 2)
