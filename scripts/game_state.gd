extends Node

const SAVE_PATH := "user://wildverse_save.cfg"

var selected_character := "Amuzah Promax"
var selected_region := "Emerald Canopy"
var discoveries := 0
var credits := 0
var total_credits_earned := 0
var completed_missions: Dictionary = {}
var claimed_rewards: Dictionary = {}
var inventory: Dictionary = {}
var discovered_sites: Dictionary = {}
var collected_items: Dictionary = {}
var progression_stats: Dictionary = {
	"horse_rides": 0,
	"boat_trips": 0,
	"jeep_drives": 0,
	"flights": 0,
	"trades": 0,
	"hostiles_disabled": 0,
	"friendship_points": 0,
	"frontier_activity": 0
}
var unlocked_badges: Dictionary = {}
var transport_distance: Dictionary = {"horse": 0.0, "boat": 0.0, "plane": 0.0, "jeep": 0.0}
var relationships: Dictionary = {}
var repeatable_contracts_completed := 0
var player_stamina := 100.0
var player_health := 100.0
var graphics_quality := 1
var audio_enabled := true
var master_volume := 0.8
var touch_control_scale := 1.0
var daily_reward_last_claim_date := ""
var daily_reward_streak := 0
var return_scene_path := "res://scenes/main_menu.tscn"
var secondary_return_scene_path := ""
var restore_world_position := false
var saved_world_position := Vector3.ZERO
var saved_world_rotation_y := 0.0

const BADGE_CATALOG := [
	{"id": "first_footprint", "title": "FIRST FOOTPRINT", "description": "Discover your first landmark.", "stat": "discoveries", "target": 1},
	{"id": "pathfinder", "title": "PATHFINDER", "description": "Discover five landmarks.", "stat": "discoveries", "target": 5},
	{"id": "world_surveyor", "title": "WORLD SURVEYOR", "description": "Discover fifteen landmarks.", "stat": "discoveries", "target": 15},
	{"id": "horse_rider", "title": "TRAIL RIDER", "description": "Ride a horse for the first time.", "stat": "horse_rides", "target": 1},
	{"id": "river_captain", "title": "RIVER CAPTAIN", "description": "Pilot a boat for the first time.", "stat": "boat_trips", "target": 1},
	{"id": "sky_pathfinder", "title": "SKY PATHFINDER", "description": "Take your first flight.", "stat": "flights", "target": 1},
	{"id": "frontier_trader", "title": "FRONTIER TRADER", "description": "Complete three market trades.", "stat": "trades", "target": 3},
	{"id": "machine_defender", "title": "MACHINE DEFENDER", "description": "Disable a hostile machine.", "stat": "hostiles_disabled", "target": 1},
	{"id": "trusted_companion", "title": "TRUSTED COMPANION", "description": "Build a close friendship in town.", "stat": "friendship_points", "target": 5},
	{"id": "contract_veteran", "title": "CONTRACT VETERAN", "description": "Complete ten repeatable frontier contracts.", "stat": "repeatable_contracts_completed", "target": 10}
]

func _ready() -> void:
	load_game()

func record_discovery() -> void:
	discoveries += 1
	_record_frontier_activity()
	_refresh_badges()
	save_game()

func award_credits(amount: int) -> void:
	if amount <= 0:
		return
	credits += amount
	total_credits_earned += amount
	save_game()

func complete_mission(mission_id: String, payout: int) -> bool:
	if completed_missions.has(mission_id):
		return false
	completed_missions[mission_id] = true
	award_credits(payout)
	_record_frontier_activity()
	save_game()
	return true

func claim_reward(reward_id: String, payout: int) -> bool:
	if claimed_rewards.has(reward_id):
		return false
	claimed_rewards[reward_id] = true
	award_credits(payout)
	save_game()
	return true

func discover_site(site_id: String, site_name: String, payout: int = 15) -> bool:
	if discovered_sites.has(site_id):
		return false
	discovered_sites[site_id] = site_name
	discoveries += 1
	award_credits(payout)
	_record_frontier_activity()
	_refresh_badges()
	save_game()
	return true

func collect_field_item(item_id: String, item_name: String, inventory_key: String, payout: int = 5, amount: int = 1) -> bool:
	if collected_items.has(item_id):
		return false
	collected_items[item_id] = item_name
	if not inventory_key.is_empty() and amount > 0:
		inventory[inventory_key] = int(inventory.get(inventory_key, 0)) + amount
	award_credits(payout)
	_record_frontier_activity()
	save_game()
	return true

func _record_frontier_activity(amount: int = 1) -> void:
	progression_stats["frontier_activity"] = int(progression_stats.get("frontier_activity", 0)) + maxi(0, amount)

func record_transport_use(transport_mode: String) -> void:
	var stat_key := ""
	match transport_mode.to_lower():
		"horse":
			stat_key = "horse_rides"
		"jeep":
			stat_key = "jeep_drives"
		"boat":
			stat_key = "boat_trips"
		"plane":
			stat_key = "flights"
	if stat_key.is_empty():
		return
	progression_stats[stat_key] = int(progression_stats.get(stat_key, 0)) + 1
	_record_frontier_activity()
	_refresh_badges()
	save_game()


func record_transport_trip(transport_mode: String, distance_metres: float) -> bool:
	var mode := transport_mode.to_lower()
	var minimum_trip_distance := 0.0
	match mode:
		"horse":
			minimum_trip_distance = 30.0
		"jeep":
			minimum_trip_distance = 45.0
		"boat":
			minimum_trip_distance = 55.0
		"plane":
			minimum_trip_distance = 120.0
		_:
			return false
	if distance_metres < minimum_trip_distance:
		return false
	transport_distance[mode] = float(transport_distance.get(mode, 0.0)) + distance_metres
	record_transport_use(mode)
	save_game()
	return true

func get_transport_distance(transport_mode: String) -> float:
	return float(transport_distance.get(transport_mode.to_lower(), 0.0))

func record_trade() -> void:
	progression_stats["trades"] = int(progression_stats.get("trades", 0)) + 1
	_record_frontier_activity()
	_refresh_badges()
	save_game()

func record_hostile_disabled() -> void:
	progression_stats["hostiles_disabled"] = int(progression_stats.get("hostiles_disabled", 0)) + 1
	_record_frontier_activity()
	_refresh_badges()
	save_game()

func add_relationship_progress(npc_id: String, points: int = 1) -> int:
	if npc_id.is_empty() or points <= 0:
		return 0
	var next_value := int(relationships.get(npc_id, 0)) + points
	relationships[npc_id] = next_value
	progression_stats["friendship_points"] = int(progression_stats.get("friendship_points", 0)) + points
	_record_frontier_activity(points)
	_refresh_badges()
	save_game()
	return next_value

func get_relationship_progress(npc_id: String) -> int:
	return int(relationships.get(npc_id, 0))

func get_badge_lines() -> PackedStringArray:
	var result := PackedStringArray()
	for badge in BADGE_CATALOG:
		var unlocked := unlocked_badges.has(str(badge.id))
		result.append(("★ " if unlocked else "◇ ") + str(badge.title) + " — " + str(badge.description) + ("  [UNLOCKED]" if unlocked else "  [LOCKED]"))
	return result

func _refresh_badges() -> void:
	for badge in BADGE_CATALOG:
		var stat_name := str(badge.stat)
		var current_value := discoveries if stat_name == "discoveries" else (repeatable_contracts_completed if stat_name == "repeatable_contracts_completed" else int(progression_stats.get(stat_name, 0)))
		if current_value >= int(badge.target):
			unlocked_badges[str(badge.id)] = true

func get_frontier_contract_progress() -> int:
	var total := int(progression_stats.get("frontier_activity", 0))
	return maxi(0, total - repeatable_contracts_completed * 5)

func claim_frontier_contract() -> bool:
	if get_frontier_contract_progress() < 5:
		return false
	repeatable_contracts_completed += 1
	var payout := 35 + mini(repeatable_contracts_completed, 25) * 3
	award_credits(payout)
	_refresh_badges()
	save_game()
	return true

func purchase_with_credits(item_key: String, cost: int, quantity: int = 1) -> bool:
	if item_key.is_empty() or cost <= 0 or quantity <= 0 or credits < cost:
		return false
	credits -= cost
	inventory[item_key] = int(inventory.get(item_key, 0)) + quantity
	record_trade()
	save_game()
	return true

func damage_player(amount: float) -> void:
	player_health = maxf(0.0, player_health - maxf(0.0, amount))
	save_game()

func heal_player(amount: float) -> void:
	player_health = minf(100.0, player_health + maxf(0.0, amount))
	save_game()

func consume_inventory(item_key: String, amount: int = 1) -> bool:
	var available := int(inventory.get(item_key, 0))
	if amount <= 0 or available < amount:
		return false
	available -= amount
	if available == 0:
		inventory.erase(item_key)
	else:
		inventory[item_key] = available
	save_game()
	return true

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "selected_character", selected_character)
	config.set_value("player", "selected_region", selected_region)
	config.set_value("player", "discoveries", discoveries)
	config.set_value("wallet", "credits", credits)
	config.set_value("wallet", "total_credits_earned", total_credits_earned)
	config.set_value("progress", "completed_missions", completed_missions)
	config.set_value("progress", "claimed_rewards", claimed_rewards)
	config.set_value("progress", "discovered_sites", discovered_sites)
	config.set_value("progress", "collected_items", collected_items)
	config.set_value("progress", "progression_stats", progression_stats)
	config.set_value("progress", "unlocked_badges", unlocked_badges)
	config.set_value("progress", "transport_distance", transport_distance)
	config.set_value("progress", "relationships", relationships)
	config.set_value("progress", "repeatable_contracts_completed", repeatable_contracts_completed)
	config.set_value("inventory", "items", inventory)
	config.set_value("player", "stamina", player_stamina)
	config.set_value("player", "health", player_health)
	config.set_value("settings", "graphics_quality", graphics_quality)
	config.set_value("settings", "audio_enabled", audio_enabled)
	config.set_value("settings", "master_volume", master_volume)
	config.set_value("settings", "touch_control_scale", touch_control_scale)
	config.set_value("daily", "last_claim_date", daily_reward_last_claim_date)
	config.set_value("daily", "streak", daily_reward_streak)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Wildverse save failed: " + str(error))

func load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	selected_character = str(config.get_value("player", "selected_character", selected_character))
	selected_region = str(config.get_value("player", "selected_region", selected_region))
	discoveries = int(config.get_value("player", "discoveries", discoveries))
	credits = int(config.get_value("wallet", "credits", credits))
	total_credits_earned = int(config.get_value("wallet", "total_credits_earned", total_credits_earned))
	var saved_missions: Variant = config.get_value("progress", "completed_missions", {})
	var saved_rewards: Variant = config.get_value("progress", "claimed_rewards", {})
	var saved_sites: Variant = config.get_value("progress", "discovered_sites", {})
	var saved_items: Variant = config.get_value("progress", "collected_items", {})
	var saved_stats: Variant = config.get_value("progress", "progression_stats", progression_stats)
	var saved_badges: Variant = config.get_value("progress", "unlocked_badges", unlocked_badges)
	var saved_transport_distance: Variant = config.get_value("progress", "transport_distance", transport_distance)
	var saved_relationships: Variant = config.get_value("progress", "relationships", relationships)
	repeatable_contracts_completed = int(config.get_value("progress", "repeatable_contracts_completed", repeatable_contracts_completed))
	var saved_inventory: Variant = config.get_value("inventory", "items", {})
	player_stamina = clampf(float(config.get_value("player", "stamina", player_stamina)), 0.0, 100.0)
	player_health = clampf(float(config.get_value("player", "health", player_health)), 1.0, 100.0)
	graphics_quality = clampi(int(config.get_value("settings", "graphics_quality", graphics_quality)), 0, 2)
	audio_enabled = bool(config.get_value("settings", "audio_enabled", audio_enabled))
	master_volume = clampf(float(config.get_value("settings", "master_volume", master_volume)), 0.0, 1.0)
	touch_control_scale = clampf(float(config.get_value("settings", "touch_control_scale", touch_control_scale)), 0.8, 1.4)
	daily_reward_last_claim_date = str(config.get_value("daily", "last_claim_date", daily_reward_last_claim_date))
	daily_reward_streak = maxi(0, int(config.get_value("daily", "streak", daily_reward_streak)))
	if saved_missions is Dictionary:
		completed_missions = saved_missions
	if saved_rewards is Dictionary:
		claimed_rewards = saved_rewards
	if saved_sites is Dictionary:
		discovered_sites = saved_sites
	if saved_items is Dictionary:
		collected_items = saved_items
	if saved_stats is Dictionary:
		progression_stats = saved_stats
	if saved_badges is Dictionary:
		unlocked_badges = saved_badges
	if saved_transport_distance is Dictionary:
		transport_distance = saved_transport_distance
	if saved_relationships is Dictionary:
		relationships = saved_relationships
	_refresh_badges()
	if saved_inventory is Dictionary:
		inventory = saved_inventory


func get_local_date_key() -> String:
	var date := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(date.year), int(date.month), int(date.day)]

func _get_next_daily_streak() -> int:
	var today := get_local_date_key()
	if daily_reward_last_claim_date.is_empty():
		return 1
	if daily_reward_last_claim_date == today:
		return maxi(1, daily_reward_streak)
	var previous := daily_reward_last_claim_date.split("-")
	var current := today.split("-")
	if previous.size() != 3 or current.size() != 3:
		return 1
	var previous_date := {"year": int(previous[0]), "month": int(previous[1]), "day": int(previous[2]), "hour": 0, "minute": 0, "second": 0}
	var current_date := {"year": int(current[0]), "month": int(current[1]), "day": int(current[2]), "hour": 0, "minute": 0, "second": 0}
	var day_gap := int((Time.get_unix_time_from_datetime_dict(current_date) - Time.get_unix_time_from_datetime_dict(previous_date)) / 86400.0)
	return daily_reward_streak + 1 if day_gap == 1 else 1

func get_daily_reward_amount() -> int:
	var rewards := [20, 25, 30, 40, 50, 65, 100]
	var reward_streak := _get_next_daily_streak()
	return int(rewards[mini(maxi(reward_streak - 1, 0), rewards.size() - 1)])

func can_claim_daily_reward() -> bool:
	return daily_reward_last_claim_date != get_local_date_key()

func claim_daily_reward() -> bool:
	var today := get_local_date_key()
	if daily_reward_last_claim_date == today:
		return false
	var next_streak := _get_next_daily_streak()
	var payout := get_daily_reward_amount()
	daily_reward_streak = next_streak
	daily_reward_last_claim_date = today
	award_credits(payout)
	save_game()
	return true

func get_profile_summary() -> PackedStringArray:
	var lines := PackedStringArray()
	lines.append("PLAYER: " + selected_character)
	lines.append("CURRENT REGION: " + selected_region)
	lines.append("CREDITS: " + str(credits) + " CR")
	lines.append("DISCOVERIES: " + str(discoveries))
	lines.append("MISSIONS COMPLETED: " + str(completed_missions.size()))
	lines.append("BADGES UNLOCKED: " + str(unlocked_badges.size()) + " / " + str(BADGE_CATALOG.size()))
	lines.append("HORSE RIDES: " + str(progression_stats.get("horse_rides", 0)))
	lines.append("BOAT TRIPS: " + str(progression_stats.get("boat_trips", 0)))
	lines.append("FLIGHTS: " + str(progression_stats.get("flights", 0)))
	lines.append("MARKET TRADES: " + str(progression_stats.get("trades", 0)))
	return lines
