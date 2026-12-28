extends SceneTree

func _initialize() -> void:
	call_deferred("_run_daily_reward_test")

func _fail(reason: String) -> void:
	push_error("DAILY REWARD TEST FAILED: " + reason)
	quit(1)

func _run_daily_reward_test() -> void:
	var game_state := root.get_node_or_null("GameState")
	if game_state == null:
		_fail("GameState autoload is missing")
		return

	game_state.set("daily_reward_last_claim_date", "")
	game_state.set("daily_reward_streak", 0)
	game_state.set("credits", 0)
	game_state.set("total_credits_earned", 0)

	if int(game_state.call("get_daily_reward_amount")) != 20:
		_fail("first daily reward should be 20 credits")
		return
	if not bool(game_state.call("can_claim_daily_reward")):
		_fail("a fresh player should be eligible for the daily reward")
		return
	if not bool(game_state.call("claim_daily_reward")):
		_fail("first claim was rejected")
		return
	if int(game_state.get("credits")) != 20:
		_fail("first claim did not award exactly 20 credits")
		return
	if bool(game_state.call("can_claim_daily_reward")):
		_fail("same-day second claim was allowed")
		return
	if bool(game_state.call("claim_daily_reward")):
		_fail("same-day duplicate claim was accepted")
		return
	if int(game_state.get("credits")) != 20:
		_fail("duplicate claim changed the wallet")
		return
	if int(game_state.get("daily_reward_streak")) != 1:
		_fail("first claim did not start a one-day streak")
		return
	if int(game_state.call("get_daily_reward_amount")) != 20:
		_fail("claimed-today screen should retain today's 20-credit reward value")
		return

	var today_data: Dictionary = Time.get_date_dict_from_system()
	var today_as_utc := Time.get_unix_time_from_datetime_dict({
		"year": int(today_data.year), "month": int(today_data.month), "day": int(today_data.day),
		"hour": 0, "minute": 0, "second": 0
	})
	var yesterday_data := Time.get_date_dict_from_unix_time(today_as_utc - 86400)
	game_state.set("daily_reward_last_claim_date", "%04d-%02d-%02d" % [int(yesterday_data.year), int(yesterday_data.month), int(yesterday_data.day)])
	game_state.set("daily_reward_streak", 1)
	if int(game_state.call("get_daily_reward_amount")) != 25:
		_fail("consecutive next-day reward should advance to 25 credits")
		return
	if not bool(game_state.call("claim_daily_reward")):
		_fail("next-day consecutive reward was rejected")
		return
	if int(game_state.get("daily_reward_streak")) != 2:
		_fail("consecutive next-day claim did not advance the streak")
		return
	if int(game_state.get("credits")) != 45:
		_fail("second-day reward did not add exactly 25 credits")
		return

	for scene_path in [
		"res://scenes/profile.tscn",
		"res://scenes/daily_rewards.tscn",
		"res://scenes/rewards.tscn",
		"res://scenes/settings.tscn"
	]:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			_fail("could not load " + scene_path)
			return
		var screen := packed.instantiate()
		if screen == null:
			_fail("could not instantiate " + scene_path)
			return
		root.add_child(screen)
		await process_frame
		screen.queue_free()
		await process_frame

	print("DAILY REWARD TEST PASSED: one claim per local day, correct reward tiers, wallet and screens.")
	quit(0)
