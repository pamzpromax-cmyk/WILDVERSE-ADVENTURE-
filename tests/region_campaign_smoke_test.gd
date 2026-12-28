extends SceneTree

func _initialize() -> void:
	call_deferred("_run_region_campaign_test")

func _fail(reason: String) -> void:
	push_error("REGION CAMPAIGN TEST FAILED: " + reason)
	quit(1)

func _run_region_campaign_test() -> void:
	var state := root.get_node_or_null("GameState")
	if state == null:
		_fail("GameState autoload missing")
		return

	state.set("transport_distance", {"horse": 0.0, "boat": 0.0, "plane": 0.0, "jeep": 0.0})
	state.set("progression_stats", {
		"horse_rides": 0, "boat_trips": 0, "jeep_drives": 0, "flights": 0,
		"trades": 0, "hostiles_disabled": 0, "friendship_points": 0, "frontier_activity": 0
	})
	state.set("discoveries", 0)
	state.set("discovered_sites", {})
	state.set("completed_missions", {})

	if bool(state.call("record_transport_trip", "horse", 20.0)):
		_fail("a short horse movement was incorrectly counted as a verified trip")
		return
	if float(state.call("get_transport_distance", "horse")) != 0.0:
		_fail("a short trip incorrectly increased campaign distance")
		return
	if not bool(state.call("record_transport_trip", "horse", 40.0)):
		_fail("a horse ride above the trip threshold was not recorded")
		return
	if int(state.get("progression_stats").get("horse_rides", 0)) != 1:
		_fail("verified horse trip did not update the ride count")
		return
	if absf(float(state.call("get_transport_distance", "horse")) - 40.0) > 0.1:
		_fail("verified horse distance was not accumulated")
		return

	var packed := load("res://scenes/missions.tscn") as PackedScene
	if packed == null:
		_fail("mission journal scene failed to load")
		return
	var journal := packed.instantiate()
	if journal == null:
		_fail("mission journal scene failed to instantiate")
		return
	root.add_child(journal)
	await process_frame

	var regional_buttons: Dictionary = journal.get("regional_buttons")
	if regional_buttons.size() != 12:
		_fail("journal must expose twelve regional campaign stages")
		return
	if journal.get_node_or_null("PageBackArrow") == null:
		_fail("mission journal is missing its floating back arrow")
		return

	state.set("selected_region", "Emerald Canopy")
	state.set("transport_distance", {"horse": 350.0, "boat": 0.0, "plane": 0.0, "jeep": 0.0})
	state.set("discoveries", 4)
	state.set("discovered_sites", {"bee_grove": "THE BEEKEEPER'S GROVE", "canopy_bridge": "CANOPY BRIDGE"})
	var stats: Dictionary = state.get("progression_stats")
	stats["hostiles_disabled"] = 1
	state.set("progression_stats", stats)
	var stage_one := {
		"id": "canopy_perimeter", "region": "Emerald Canopy", "stage": 1,
		"transport": "horse", "distance": 350.0, "sites": ["bee_grove", "canopy_bridge"],
		"discoveries": 4, "hostiles": 1, "payout": 180
	}
	var stage_two := {"id": "canopy_wildlife_recovery", "region": "Emerald Canopy", "stage": 2}
	if not bool(journal.call("_mission_objectives_met", stage_one)):
		_fail("complete stage-one objectives were not recognised")
		return
	if bool(journal.call("_previous_stage_completed", stage_two)):
		_fail("stage two unlocked before stage one was claimed")
		return
	if not bool(state.call("complete_mission", "regional_canopy_perimeter", 180)):
		_fail("stage-one mission claim failed")
		return
	if not bool(journal.call("_previous_stage_completed", stage_two)):
		_fail("stage two did not unlock after stage one completion")
		return

	for path in [
		"res://scenes/profile.tscn",
		"res://scenes/daily_rewards.tscn",
		"res://scenes/settings.tscn",
		"res://scenes/rewards.tscn",
		"res://scenes/inventory.tscn",
		"res://scenes/wildlife.tscn",
		"res://scenes/character_select.tscn",
		"res://scenes/world_select.tscn",
		"res://scenes/frontier_store.tscn"
	]:
		var page_scene := load(path) as PackedScene
		if page_scene == null:
			_fail("page failed to load: " + path)
			return
		var page := page_scene.instantiate() as Control
		if page == null:
			_fail("page failed to instantiate: " + path)
			return
		root.add_child(page)
		await process_frame
		if page.get_node_or_null("PageBackArrow") == null:
			_fail("floating back arrow missing from " + path)
			return
		page.queue_free()
		await process_frame

	journal.queue_free()
	print("REGION CAMPAIGN TEST PASSED: verified vehicle distance, 12 staged missions, unlock order and back arrows on all journal pages.")
	quit(0)
