extends SceneTree

const SCENES := [
	{"name": "01_main_menu", "path": "res://scenes/main_menu.tscn"},
	{"name": "02_about", "path": "res://scenes/about.tscn"},
	{"name": "03_character_select", "path": "res://scenes/character_select.tscn"},
	{"name": "04_world_select", "path": "res://scenes/world_select.tscn"},
	{"name": "05_gameplay_hud", "path": "res://scenes/gameplay.tscn"},
	{"name": "06_world_3d_emerald_canopy", "path": "res://scenes/world_3d.tscn", "region": "Emerald Canopy"},
	{"name": "07_world_3d_riverlands", "path": "res://scenes/world_3d.tscn", "region": "Riverlands"},
	{"name": "08_world_3d_highland_frontier", "path": "res://scenes/world_3d.tscn", "region": "Highland Frontier"},
	{"name": "09_world_3d_savannah_basin", "path": "res://scenes/world_3d.tscn", "region": "Savannah Basin"},
	{"name": "10_missions", "path": "res://scenes/missions.tscn"},
	{"name": "11_inventory", "path": "res://scenes/inventory.tscn"},
	{"name": "12_profile", "path": "res://scenes/profile.tscn"},
	{"name": "13_rewards", "path": "res://scenes/rewards.tscn"},
	{"name": "14_daily_rewards", "path": "res://scenes/daily_rewards.tscn"},
	{"name": "15_settings", "path": "res://scenes/settings.tscn"},
	{"name": "16_frontier_store", "path": "res://scenes/frontier_store.tscn"},
	{"name": "17_wildlife_field_guide", "path": "res://scenes/wildlife.tscn"}
]

func _initialize() -> void:
	call_deferred("_capture_all_scenes")

func _capture_all_scenes() -> void:
	var root_window := get_root()
	root_window.size = Vector2i(1280, 720)
	var output_dir := OS.get_environment("CAPTURE_DIR")
	if output_dir.is_empty():
		output_dir = ProjectSettings.globalize_path("user://scene_captures")
	var mkdir_error := DirAccess.make_dir_recursive_absolute(output_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("Could not create screenshot directory: " + output_dir)
		quit(1)
		return

	var game_state: Node = root_window.get_node_or_null("GameState")
	if game_state == null:
		push_error("GameState autoload is unavailable during scene capture")
		quit(1)
		return
	var original_region: String = str(game_state.get("selected_region"))
	var failures := 0
	for scene_info in SCENES:
		var scene_path: String = scene_info["path"]
		var scene_name: String = scene_info["name"]
		if scene_info.has("region"):
			game_state.set("selected_region", scene_info["region"])
		var packed_scene := load(scene_path) as PackedScene
		if packed_scene == null:
			push_error("Could not load scene for screenshot: " + scene_path)
			failures += 1
			continue

		var instance := packed_scene.instantiate()
		root_window.add_child(instance)
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var screenshot := root_window.get_texture().get_image()
		if screenshot.is_empty():
			push_error("Rendered screenshot is empty for: " + scene_path)
			failures += 1
		else:
			var output_path := output_dir.path_join(scene_name + ".png")
			var save_error := screenshot.save_png(output_path)
			if save_error != OK:
				push_error("Could not save screenshot: " + output_path)
				failures += 1
			else:
				print("SCENE SCREENSHOT SAVED: " + output_path)

		instance.queue_free()
		await process_frame

	game_state.set("selected_region", original_region)
	print("SCENE SCREENSHOT CAPTURE COMPLETE: %d scenes, %d failures" % [SCENES.size(), failures])
	quit(1 if failures > 0 else 0)
