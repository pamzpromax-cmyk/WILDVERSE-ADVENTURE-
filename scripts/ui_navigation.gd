extends Node

func add_back_arrow(page: Control) -> void:
	if not is_instance_valid(page) or page.has_node("PageBackArrow"):
		return
	var source_back := page.find_child("BackButton", true, false) as Button
	if source_back == null:
		push_warning("Back arrow skipped: the page has no BackButton destination.")
		return

	# Keep existing navigation handlers intact; the floating arrow activates the same one.
	source_back.visible = false
	source_back.custom_minimum_size = Vector2.ZERO

	var arrow := Button.new()
	arrow.name = "PageBackArrow"
	arrow.text = "←"
	arrow.tooltip_text = "Back"
	arrow.focus_mode = Control.FOCUS_NONE
	arrow.z_index = 200
	arrow.set_anchors_preset(Control.PRESET_TOP_LEFT)
	arrow.offset_left = 16.0
	arrow.offset_top = 14.0
	arrow.offset_right = 82.0
	arrow.offset_bottom = 74.0
	arrow.custom_minimum_size = Vector2(66, 60)

	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0.035, 0.16, 0.11, 0.97)
	normal_style.border_color = Color(0.88, 0.72, 0.35, 1.0)
	normal_style.set_border_width_all(2)
	normal_style.set_corner_radius_all(12)
	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color(0.10, 0.28, 0.18, 1.0)
	var pressed_style := normal_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.16, 0.34, 0.21, 1.0)
	arrow.add_theme_stylebox_override("normal", normal_style)
	arrow.add_theme_stylebox_override("hover", hover_style)
	arrow.add_theme_stylebox_override("pressed", pressed_style)
	arrow.add_theme_color_override("font_color", Color(1.0, 0.93, 0.72, 1.0))
	arrow.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.9, 1.0))
	arrow.add_theme_font_size_override("font_size", 34)
	page.add_child(arrow)
	arrow.pressed.connect(func(): source_back.pressed.emit())
