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
var player_stamina := 100.0
var player_health := 100.0
var graphics_quality := 1
var audio_enabled := true
var return_scene_path := "res://scenes/main_menu.tscn"

func _ready() -> void:
	load_game()

func record_discovery() -> void:
	discoveries += 1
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
	save_game()
	return true

func collect_field_item(item_id: String, item_name: String, inventory_key: String, payout: int = 5, amount: int = 1) -> bool:
	if collected_items.has(item_id):
		return false
	collected_items[item_id] = item_name
	if not inventory_key.is_empty() and amount > 0:
		inventory[inventory_key] = int(inventory.get(inventory_key, 0)) + amount
	award_credits(payout)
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
	config.set_value("inventory", "items", inventory)
	config.set_value("player", "stamina", player_stamina)
	config.set_value("player", "health", player_health)
	config.set_value("settings", "graphics_quality", graphics_quality)
	config.set_value("settings", "audio_enabled", audio_enabled)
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
	var saved_inventory: Variant = config.get_value("inventory", "items", {})
	player_stamina = clampf(float(config.get_value("player", "stamina", player_stamina)), 0.0, 100.0)
	player_health = clampf(float(config.get_value("player", "health", player_health)), 1.0, 100.0)
	graphics_quality = clampi(int(config.get_value("settings", "graphics_quality", graphics_quality)), 0, 2)
	audio_enabled = bool(config.get_value("settings", "audio_enabled", audio_enabled))
	if saved_missions is Dictionary:
		completed_missions = saved_missions
	if saved_rewards is Dictionary:
		claimed_rewards = saved_rewards
	if saved_sites is Dictionary:
		discovered_sites = saved_sites
	if saved_items is Dictionary:
		collected_items = saved_items
	if saved_inventory is Dictionary:
		inventory = saved_inventory
