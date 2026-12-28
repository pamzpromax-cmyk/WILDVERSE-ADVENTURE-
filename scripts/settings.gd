extends Control

func _ready() -> void:
	$Page/Content/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	$Page/Content/QualityOptions.item_selected.connect(_on_quality_selected)
	$Page/Content/AudioOptions.item_selected.connect(_on_audio_selected)
	$Page/Content/QualityOptions.select(GameState.graphics_quality)
	$Page/Content/AudioOptions.select(1 if GameState.audio_enabled else 0)
	_apply_audio()
	$Page/Content/Note.text = "LOW suits older phones. HIGH uses more graphics power. Audio control changes the master sound setting."

func _on_quality_selected(index: int) -> void:
	GameState.graphics_quality = clampi(index, 0, 2)
	GameState.save_game()
	var quality_scales := [0.75, 1.0, 1.15]
	get_viewport().scaling_3d_scale = quality_scales[GameState.graphics_quality]

func _on_audio_selected(index: int) -> void:
	GameState.audio_enabled = index == 1
	GameState.save_game()
	_apply_audio()

func _apply_audio() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_mute(master_bus, not GameState.audio_enabled)
