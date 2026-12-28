extends Control

const MISSIONS := [
	{"id": "first_footprint", "required": 1, "payout": 40, "title": "THE FIRST FOOTPRINT"},
	{"id": "wildlife_watch", "required": 3, "payout": 60, "title": "WILDLIFE WATCH"},
	{"id": "river_rescue", "required": 5, "payout": 100, "title": "RIVER RESCUE"}
]

const FRONTIER_CAMPAIGNS := [
	{"site": "sunrise_ranch", "title": "SUNRISE RANCH", "description": "Reach the ranch and inspect its horse stables.", "payout": 80},
	{"site": "red_rock_outpost", "title": "RED ROCK OUTPOST", "description": "Explore the watchtower and frontier bunkhouse.", "payout": 90},
	{"site": "mangrove_harbour", "title": "MANGROVE DELTA HARBOUR", "description": "Survey the harbour and fishery jetty.", "payout": 90},
	{"site": "cloudridge_observatory", "title": "CLOUDRIDGE OBSERVATORY", "description": "Find the highland observation site.", "payout": 100},
	{"site": "old_mining_camp", "title": "OLD MINING CAMP", "description": "Investigate the abandoned mining camp.", "payout": 100},
	{"site": "windmill_highlands", "title": "WINDMILL HIGHLANDS", "description": "Survey the remote windmill settlement.", "payout": 110},
	{"site": "red_rock_canyon", "title": "RED ROCK CANYON", "description": "Cross the canyon frontier and map its ridges.", "payout": 120},
	{"site": "lost_temple", "title": "THE LOST TEMPLE", "description": "Locate and record the lost temple.", "payout": 130},
	{"site": "cave_entrance", "title": "ECHO CAVE", "description": "Find the entrance and log the cave site.", "payout": 110},
	{"site": "canopy_bridge", "title": "CANOPY BRIDGE", "description": "Reach the elevated forest crossing.", "payout": 100},
	{"site": "wildlife_rehab", "title": "WILDLIFE REHABILITATION", "description": "Visit the wildlife rehabilitation centre.", "payout": 120},
	{"site": "eastern_coast_dock", "title": "EASTERN COAST DOCK", "description": "Explore the far eastern dock.", "payout": 110},
	{"site": "delta_research_station", "title": "DELTA RESEARCH STATION", "description": "Record the remote delta research station.", "payout": 125},
	{"site": "professor_kato_lab", "title": "KATO'S FIELD BRIEFING", "description": "Return to the research laboratory.", "payout": 70},
	{"site": "savannah_habitat", "title": "SAVANNAH SURVEY", "description": "Complete the savannah habitat survey.", "payout": 85}
]

var campaign_buttons: Dictionary = {}
var contract_progress: Label
var contract_button: Button

func _ready() -> void:
	$Page/Content/MissionOne/Body/ClaimButton.pressed.connect(func(): _claim(0))
	$Page/Content/MissionTwo/Body/ClaimButton.pressed.connect(func(): _claim(1))
	$Page/Content/MissionThree/Body/ClaimButton.pressed.connect(func(): _claim(2))
	$Page/Content/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/world_3d.tscn"))
	_build_frontier_campaign_cards()
	_build_repeatable_contract_card()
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

func _build_frontier_campaign_cards() -> void:
	var campaign_list := $Page/Content/CampaignScroll/CampaignList as VBoxContainer
	for campaign in FRONTIER_CAMPAIGNS:
		var site_id := str(campaign.site)
		var card := PanelContainer.new()
		card.name = "Campaign_" + site_id
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation", 4)
		card.add_child(body)
		var title := Label.new()
		title.text = str(campaign.title) + "  —  " + str(campaign.description)
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(title)
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 46)
		body.add_child(button)
		var payout := int(campaign.payout)
		button.pressed.connect(func(): _claim_frontier_campaign(site_id, payout))
		campaign_buttons[site_id] = button
		campaign_list.add_child(card)

func _build_repeatable_contract_card() -> void:
	var campaign_list := $Page/Content/CampaignScroll/CampaignList as VBoxContainer
	var card := PanelContainer.new()
	card.name = "EndlessFrontierContract"
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 4)
	card.add_child(body)
	var title := Label.new()
	title.text = "ENDLESS FRONTIER CONTRACT\nComplete any five frontier activities to earn a repeatable credit payout."
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(title)
	contract_progress = Label.new()
	body.add_child(contract_progress)
	contract_button = Button.new()
	contract_button.custom_minimum_size = Vector2(0, 48)
	body.add_child(contract_button)
	contract_button.pressed.connect(_claim_contract)
	campaign_list.add_child(card)

func _claim_frontier_campaign(site_id: String, payout: int) -> void:
	if not GameState.discovered_sites.has(site_id):
		$Page/Content/Message.text = "Travel to that location and record its discovery first."
		return
	if GameState.complete_mission("frontier_" + site_id, payout):
		$Page/Content/Message.text = "FRONTIER MISSION COMPLETE! +" + str(payout) + " CR."
	else:
		$Page/Content/Message.text = "THIS FRONTIER MISSION HAS ALREADY BEEN CLAIMED."
	_refresh()

func _claim_contract() -> void:
	if GameState.claim_frontier_contract():
		$Page/Content/Message.text = "FRONTIER CONTRACT PAID. YOUR NEXT CONTRACT IS READY."
	else:
		$Page/Content/Message.text = "COMPLETE FIVE MORE FIELD ACTIVITIES TO CLAIM THIS CONTRACT."
	_refresh()

func _refresh() -> void:
	$Page/Content/Wallet.text = "AVAILABLE CREDITS: " + str(GameState.credits) + " CR"
	_set_mission("MissionOne", MISSIONS[0])
	_set_mission("MissionTwo", MISSIONS[1])
	_set_mission("MissionThree", MISSIONS[2])
	for campaign in FRONTIER_CAMPAIGNS:
		var site_id := str(campaign.site)
		var button := campaign_buttons.get(site_id) as Button
		if not is_instance_valid(button):
			continue
		var mission_id := "frontier_" + site_id
		var discovered := GameState.discovered_sites.has(site_id)
		var completed := GameState.completed_missions.has(mission_id)
		button.disabled = not discovered or completed
		if completed:
			button.text = "COMPLETED"
		elif discovered:
			button.text = "CLAIM +" + str(campaign.payout) + " CR"
		else:
			button.text = "LOCKED — DISCOVER LOCATION"
	if is_instance_valid(contract_progress):
		contract_progress.text = "FIELD ACTIVITIES: " + str(GameState.get_frontier_contract_progress()) + "/5  |  CONTRACTS COMPLETED: " + str(GameState.repeatable_contracts_completed)
	if is_instance_valid(contract_button):
		contract_button.disabled = GameState.get_frontier_contract_progress() < 5
		contract_button.text = "CLAIM REPEATABLE CONTRACT" if not contract_button.disabled else "COMPLETE FIVE MORE ACTIVITIES"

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
