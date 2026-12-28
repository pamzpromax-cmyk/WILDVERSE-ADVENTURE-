extends Control

const MISSIONS := [
	{"id": "first_footprint", "required": 1, "payout": 40, "title": "THE FIRST FOOTPRINT"},
	{"id": "wildlife_watch", "required": 3, "payout": 60, "title": "WILDLIFE WATCH"},
	{"id": "river_rescue", "required": 5, "payout": 100, "title": "RIVER RESCUE"}
]

func _ready() -> void:
	$Page/Content/MissionOne/Body/ClaimButton.pressed.connect(func(): _claim(0))
	$Page/Content/MissionTwo/Body/ClaimButton.pressed.connect(func(): _claim(1))
	$Page/Content/MissionThree/Body/ClaimButton.pressed.connect(func(): _claim(2))
	$Page/Content/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/world_3d.tscn"))
	_refresh()

func _claim(index: int) -> void:
	var mission: Dictionary = MISSIONS[index]
	if GameState.discoveries < int(mission.required):
		$Page/Content/Message.text = "Complete the discovery requirement first."
		return
	if GameState.complete_mission(str(mission.id), int(mission.payout)):
		$Page/Content/Message.text = "MISSION COMPLETE! +" + str(mission.payout) + " CREDITS"
	else:
		$Page/Content/Message.text = "This mission reward has already been collected."
	_refresh()

func _refresh() -> void:
	$Page/Content/Wallet.text = "AVAILABLE CREDITS: " + str(GameState.credits) + " CR"
	_set_mission("MissionOne", MISSIONS[0])
	_set_mission("MissionTwo", MISSIONS[1])
	_set_mission("MissionThree", MISSIONS[2])

func _set_mission(node_name: String, mission: Dictionary) -> void:
	var card := $Page/Content.get_node(node_name) as Control
	var claim_button := card.get_node("Body/ClaimButton") as Button
	var mission_id := str(mission.id)
	var required := int(mission.required)
	if GameState.completed_missions.has(mission_id):
		claim_button.text = "COMPLETED"
		claim_button.disabled = true
	elif GameState.discoveries >= required:
		claim_button.text = "CLAIM +" + str(mission.payout) + " CR"
		claim_button.disabled = false
	else:
		claim_button.text = str(GameState.discoveries) + "/" + str(required) + " DISCOVERIES"
		claim_button.disabled = true
