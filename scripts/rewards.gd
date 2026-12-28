extends Control

func _ready() -> void:
	_refresh_badges()
	UINavigation.add_back_arrow(self)
	$Page/Content/StarterReward/Row/ClaimButton.pressed.connect(func(): _claim("first_discovery", 1, 25))
	$Page/Content/NaturalistReward/Row/ClaimButton.pressed.connect(func(): _claim("wildlife_observer", 3, 50))
	$Page/Content/ExplorerReward/Row/ClaimButton.pressed.connect(func(): _claim("field_expert", 5, 100))
	$Page/Content/BackButton.pressed.connect(_go_back)
	$Page/Content/DailyButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/daily_rewards.tscn"))
	$Page/Content/ProfileButton.pressed.connect(_open_profile)
	_refresh()

func _claim(reward_id: String, required_discoveries: int, payout: int) -> void:
	if GameState.discoveries < required_discoveries:
		return
	if GameState.claim_reward(reward_id, payout):
		$Page/Content/Message.text = "REWARD CLAIMED: +" + str(payout) + " CREDITS"
	else:
		$Page/Content/Message.text = "You have already claimed that reward."
	_refresh()

func _refresh() -> void:
	$Page/Content/Wallet.text = "YOUR CREDITS: " + str(GameState.credits) + " CR"
	$Page/Content/TotalEarned.text = "TOTAL CREDITS EARNED: " + str(GameState.total_credits_earned) + " CR"
	_set_reward("StarterReward", "first_discovery", 1)
	_set_reward("NaturalistReward", "wildlife_observer", 3)
	_set_reward("ExplorerReward", "field_expert", 5)

func _set_reward(node_name: String, reward_id: String, required: int) -> void:
	var card := $Page/Content.get_node(node_name) as Control
	var button := card.get_node("Row/ClaimButton") as Button
	var claimed := GameState.claimed_rewards.has(reward_id)
	var unlocked := GameState.discoveries >= required
	button.disabled = claimed or not unlocked
	if claimed:
		button.text = "CLAIMED"
	elif unlocked:
		button.text = "CLAIM REWARD"
	else:
		button.text = "LOCKED - " + str(required) + " DISCOVERIES"

func _refresh_badges() -> void:
	var badge_list := $Page/Content.get_node_or_null("BadgeList") as Label
	if badge_list:
		badge_list.text = "EXPLORER BADGES\n" + "\n".join(GameState.get_badge_lines())

func _go_back() -> void:
	get_tree().change_scene_to_file(GameState.return_scene_path)

func _open_profile() -> void:
	GameState.secondary_return_scene_path = "res://scenes/rewards.tscn"
	get_tree().change_scene_to_file("res://scenes/profile.tscn")
