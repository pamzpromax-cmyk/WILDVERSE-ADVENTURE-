extends Control

func _ready() -> void:
	UINavigation.add_back_arrow(self)
	$Page/Content/ClaimButton.pressed.connect(_claim)
	$Page/Content/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/rewards.tscn"))
	_refresh()

func _claim() -> void:
	if GameState.claim_daily_reward():
		$Page/Content/Message.text = "REWARD CLAIMED! CREDITS ADDED TO YOUR WALLET."
	else:
		$Page/Content/Message.text = "TODAY'S REWARD HAS ALREADY BEEN CLAIMED."
	_refresh()

func _refresh() -> void:
	var ready_to_claim := GameState.can_claim_daily_reward()
	$Page/Content/Streak.text = "CURRENT LOGIN STREAK: " + str(GameState.daily_reward_streak) + " DAYS"
	$Page/Content/Reward.text = "TODAY'S REWARD: " + str(GameState.get_daily_reward_amount()) + " CR"
	$Page/Content/Wallet.text = "YOUR WALLET: " + str(GameState.credits) + " CR"
	$Page/Content/ClaimButton.disabled = not ready_to_claim
	$Page/Content/ClaimButton.text = "CLAIM TODAY'S REWARD" if ready_to_claim else "ALREADY CLAIMED TODAY"
