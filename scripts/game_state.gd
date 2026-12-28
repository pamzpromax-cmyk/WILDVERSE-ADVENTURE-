extends Node

const SAVE_PATH := "user://wildverse_save.cfg"

var selected_character := "Ranger"
var selected_region := "Emerald Canopy"
var discoveries := 0
var credits := 0
var total_credits_earned := 0
var completed_missions: Dictionary = {}
var claimed_rewards: Dictionary = {}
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

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "selected_character", selected_character)
	config.set_value("player", "selected_region", selected_region)
	config.set_value("player", "discoveries", discoveries)
	config.set_value("wallet", "credits", credits)
	config.set_value("wallet", "total_credits_earned", total_credits_earned)
	config.set_value("progress", "completed_missions", completed_missions)
	config.set_value("progress", "claimed_rewards", claimed_rewards)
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
	if saved_missions is Dictionary:
		completed_missions = saved_missions
	if saved_rewards is Dictionary:
		claimed_rewards = saved_rewards
