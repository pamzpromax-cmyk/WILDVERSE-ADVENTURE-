extends Control

func _ready() -> void:
	UINavigation.add_back_arrow(self)
	$Page/Content/BackButton.pressed.connect(_go_back)
	$Page/Content/QualityOptions.item_selected.connect(_on_quality_selected)
	$Page/Content/AudioOptions.item_selected.connect(_on_audio_selected)
	$Page/Content/VolumeSlider.value_changed.connect(_on_volume_changed)
	$Page/Content/ControlSizeSlider.value_changed.connect(_on_control_size_changed)
	$Page/Content/QualityOptions.select(GameState.graphics_quality)
	$Page/Content/AudioOptions.select(1 if GameState.audio_enabled else 0)
	$Page/Content/VolumeSlider.value = GameState.master_volume * 100.0
	$Page/Content/ControlSizeSlider.value = GameState.touch_control_scale * 100.0
	_apply_graphics()
	_apply_audio()
	$Page/Content/Note.text = "LOW improves performance on older phones. Larger controls are easier to tap. Changes save automatically."

func _go_back() -> void:
	var destination := GameState.return_scene_path
	if destination.is_empty():
		destination = "res://scenes/main_menu.tscn"
	get_tree().change_scene_to_file(destination)

func _on_quality_selected(index: int) -> void:
	GameState.graphics_quality = clampi(index, 0, 2)
	GameState.save_game()
	_apply_graphics()

func _apply_graphics() -> void:
	var quality_scales := [0.75, 1.0, 1.15]
	get_viewport().scaling_3d_scale = quality_scales[clampi(GameState.graphics_quality, 0, 2)]

func _on_audio_selected(index: int) -> void:
	GameState.audio_enabled = index == 1
	GameState.save_game()
	_apply_audio()

func _on_volume_changed(value: float) -> void:
	GameState.master_volume = clampf(value / 100.0, 0.0, 1.0)
	GameState.save_game()
	_apply_audio()

func _on_control_size_changed(value: float) -> void:
	GameState.touch_control_scale = clampf(value / 100.0, 0.8, 1.4)
	GameState.save_game()

func _apply_audio() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus < 0:
		return
	AudioServer.set_bus_mute(master_bus, not GameState.audio_enabled or GameState.master_volume <= 0.001)
	if GameState.master_volume > 0.001:
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(GameState.master_volume))
