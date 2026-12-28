extends SceneTree

func _initialize() -> void:
	call_deferred("_run_frontier_test")

func _fail(reason: String) -> void:
	push_error("FRONTIER TEST FAILED: " + reason)
	quit(1)

func _run_frontier_test() -> void:
	var game_state := root.get_node_or_null("GameState")
	if game_state == null:
		_fail("GameState autoload not available")
		return

	var packed_world := load("res://scenes/world_3d.tscn") as PackedScene
	if packed_world == null:
		_fail("world scene did not load")
		return
	var world := packed_world.instantiate() as Node3D
	if world == null:
		_fail("world scene did not instantiate")
		return
	root.add_child(world)
	await process_frame
	await physics_frame
	await process_frame

	# Pause and resume must remain functional with the dynamically-built mobile HUD.
	var pause_overlay := world.find_child("PauseOverlay", true, false) as Control
	if pause_overlay == null:
		_fail("pause overlay was not created")
		return
	var pause_router := world.get_node_or_null("PauseInputRouter")
	if pause_router == null:
		_fail("keyboard and Android back input router is missing")
		return
	var back_event := InputEventAction.new()
	back_event.action = "ui_cancel"
	back_event.pressed = true
	pause_router.call("_input", back_event)
	if not paused or not pause_overlay.visible:
		_fail("back action did not pause the world and show the overlay")
		return
	pause_router.call("_input", back_event)
	if paused or pause_overlay.visible:
		_fail("back action did not resume the paused world")
		return

	# The player should now have four transport classes, each with an active controller.
	var required_transports := {
		"TrailJeep": "jeep",
		"TrailHorse": "horse",
		"RiverRescueBoat": "boat",
		"SkyFriendGyroPlane": "plane"
	}
	for node_name in required_transports.keys():
		var transport := world.get_node_or_null(str(node_name)) as CharacterBody3D
		if transport == null:
			_fail("missing transport: " + str(node_name))
			return
		if not transport.is_in_group("rideable_transport"):
			_fail("transport is not registered for boarding: " + str(node_name))
			return
		if not transport.has_method("set_occupied") or not transport.has_method("set_drive_input"):
			_fail("transport controller missing required methods: " + str(node_name))
			return
		if str(transport.get_meta("transport_mode", "")) != str(required_transports[node_name]):
			_fail("transport mode metadata mismatch: " + str(node_name))
			return

	var horse := world.get_node_or_null("TrailHorse") as CharacterBody3D
	if horse == null or horse.get_node_or_null("HorseVisual") == null:
		_fail("horse visual was not built")
		return
	if horse.find_child("SaddleSeat", true, false) == null:
		_fail("horse saddle is missing")
		return

	var world_script := world
	if not world_script.has_method("_toggle_vehicle") or not world_script.has_method("_exit_transport"):
		_fail("generic boarding and exit handlers are not available")
		return

	# Reset progression data so the badge and repeatable-contract checks are deterministic.
	var stats: Dictionary = game_state.get("progression_stats")
	for key in stats.keys():
		stats[key] = 0
	game_state.set("progression_stats", stats)
	game_state.set("unlocked_badges", {})
	game_state.set("relationships", {})
	game_state.set("repeatable_contracts_completed", 0)
	game_state.set("credits", 500)
	game_state.set("discoveries", 0)
	game_state.set("inventory", {})
	game_state.call("record_transport_use", "horse")
	game_state.call("record_transport_use", "boat")
	game_state.call("record_transport_use", "plane")
	var badges: Dictionary = game_state.get("unlocked_badges")
	for badge_id in ["horse_rider", "river_captain", "sky_pathfinder"]:
		if not badges.has(badge_id):
			_fail("transport badge not unlocked: " + badge_id)
			return

	# Town market trades must spend credits and add inventory.
	for purchase_index in range(3):
		if not bool(game_state.call("purchase_with_credits", "Picnic baskets", 25, 1)):
			_fail("credits-only store purchase failed")
			return
	var inventory: Dictionary = game_state.get("inventory")
	if int(inventory.get("Picnic baskets", 0)) != 3:
		_fail("store purchases did not add all picnic baskets")
		return
	badges = game_state.get("unlocked_badges")
	if not badges.has("frontier_trader"):
		_fail("trader badge was not unlocked after three market trades")
		return

	# Five activities unlock a repeatable contract; claiming it adds progress and credits.
	for i in range(5):
		game_state.call("record_transport_use", "horse")
	if int(game_state.call("get_frontier_contract_progress")) < 5:
		_fail("repeatable contract progress did not reach five activities")
		return
	if not bool(game_state.call("claim_frontier_contract")):
		_fail("repeatable frontier contract could not be claimed")
		return
	if int(game_state.get("repeatable_contracts_completed")) != 1:
		_fail("repeatable contract count was not saved")
		return

	game_state.call("add_relationship_progress", "mira", 5)
	badges = game_state.get("unlocked_badges")
	if not badges.has("trusted_companion"):
		_fail("friendship badge did not unlock at five points")
		return

	# The store and progression views must both instantiate on the Godot UI tree.
	for scene_path in ["res://scenes/frontier_store.tscn", "res://scenes/missions.tscn", "res://scenes/rewards.tscn"]:
		var packed_ui := load(scene_path) as PackedScene
		if packed_ui == null:
			_fail("UI scene failed to load: " + scene_path)
			return
		var ui := packed_ui.instantiate()
		if ui == null:
			_fail("UI scene failed to instantiate: " + scene_path)
			return
		root.add_child(ui)
		await process_frame
		ui.queue_free()
		await process_frame

	print("FRONTIER TEST PASSED: four rideable transports, horse tack, badges, credits store, relationships and repeatable contracts.")
	quit(0)
