extends Control

# Main campaigns are intentionally multi-objective and gated in three stages per region.
# A stage is only claimable after the required transport distance, landmark evidence,
# discoveries and hostile-machine encounters have all been completed.
const REGION_MISSIONS := [
	{"id":"canopy_perimeter","region":"Emerald Canopy","stage":1,"title":"THE CANOPY PERIMETER","transport":"horse","distance":350.0,"sites":["bee_grove","canopy_bridge"],"discoveries":4,"hostiles":1,"payout":180,"briefing":"Ride the forest's outer trail, document the beekeeper's grove and cross the suspended canopy bridge. Disable at least one rogue surveyor before reporting."},
	{"id":"canopy_wildlife_recovery","region":"Emerald Canopy","stage":2,"title":"WILDLIFE RECOVERY RUN","transport":"horse","distance":1100.0,"sites":["wildlife_rehab","lost_temple"],"discoveries":9,"hostiles":3,"payout":320,"briefing":"Carry the ranger's recovery report between the rehabilitation centre and lost temple. The route is long; hostile machines are active near the ruins."},
	{"id":"canopy_echo_expedition","region":"Emerald Canopy","stage":3,"title":"ECHOES UNDER THE CANOPY","transport":"horse","distance":2500.0,"sites":["cave_entrance","professor_kato_lab"],"discoveries":13,"hostiles":5,"payout":520,"briefing":"Complete the deep-forest circuit from Echo Cave to Professor Kato's laboratory. Recover the route evidence and survive the machine patrols."},

	{"id":"river_approach","region":"Riverlands","stage":1,"title":"THE FLOODLINE APPROACH","transport":"boat","distance":500.0,"sites":["river_waterfall","mangrove_harbour"],"discoveries":5,"hostiles":1,"payout":190,"briefing":"Pilot the rescue boat through the waterfall reach to Mangrove Harbour. Record both sites and neutralise the machine blocking the landing."},
	{"id":"delta_signal","region":"Riverlands","stage":2,"title":"THE DELTA SIGNAL","transport":"boat","distance":1500.0,"sites":["eastern_coast_dock","delta_research_station"],"discoveries":10,"hostiles":3,"payout":350,"briefing":"Follow the broken beacon from the eastern dock to the remote research station. Complete the long water route and clear the station approach."},
	{"id":"river_recovery","region":"Riverlands","stage":3,"title":"THE LAST RIVER CONVOY","transport":"boat","distance":3500.0,"sites":["river_waterfall","mangrove_harbour","delta_research_station"],"discoveries":15,"hostiles":5,"payout":560,"briefing":"Run a full river-and-delta circuit, confirm all three sites and suppress the hostile patrols before the rescue convoy can enter."},

	{"id":"highland_survey","region":"Highland Frontier","stage":1,"title":"CLOUDLINE SURVEY","transport":"plane","distance":800.0,"sites":["cloudridge_observatory","frostbound_peak"],"discoveries":6,"hostiles":1,"payout":210,"briefing":"Take the aircraft to Cloudridge Observatory and Frostbound Peak. Complete the aerial survey and secure the landing area."},
	{"id":"highland_evacuation","region":"Highland Frontier","stage":2,"title":"THE RIDGE EVACUATION","transport":"plane","distance":2500.0,"sites":["old_mining_camp","cave_entrance"],"discoveries":11,"hostiles":4,"payout":380,"briefing":"Fly the remote highland circuit to the abandoned mine and Echo Cave. Retrieve both records while hostile machines guard the approaches."},
	{"id":"highland_summit","region":"Highland Frontier","stage":3,"title":"SUMMIT RESCUE PROTOCOL","transport":"plane","distance":5000.0,"sites":["red_rock_canyon","windmill_highlands","cloudridge_observatory"],"discoveries":16,"hostiles":6,"payout":620,"briefing":"Complete the long-range summit route, verify three remote installations and clear the ridge patrol before returning to the airstrip."},

	{"id":"savannah_patrol","region":"Savannah Basin","stage":1,"title":"DUST ROAD PATROL","transport":"jeep","distance":500.0,"sites":["savannah_habitat","wildverse_town"],"discoveries":5,"hostiles":1,"payout":190,"briefing":"Drive the field jeep between the habitat and town, document the survey sites and deal with the machine threat on the road."},
	{"id":"savannah_outpost","region":"Savannah Basin","stage":2,"title":"OUTPOST DEFENCE CONVOY","transport":"jeep","distance":1500.0,"sites":["red_rock_outpost","sunrise_ranch"],"discoveries":10,"hostiles":4,"payout":370,"briefing":"Complete the long jeep convoy to Red Rock Outpost and Sunrise Ranch. The outpost is under pressure; clear the patrol before filing your report."},
	{"id":"savannah_long_range","region":"Savannah Basin","stage":3,"title":"THE LONG-RANGE FRONTIER","transport":"jeep","distance":3500.0,"sites":["savannah_habitat","red_rock_outpost","eastern_coast_dock"],"discoveries":16,"hostiles":7,"payout":640,"briefing":"Run the full expedition convoy across the basin to the coast. Verify three locations and defeat the strongest machine patrol encountered."}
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

const REGIONS := ["Emerald Canopy", "Riverlands", "Highland Frontier", "Savannah Basin"]
var campaign_buttons: Dictionary = {}
var regional_buttons: Dictionary = {}
var regional_progress_labels: Dictionary = {}
var contract_progress: Label
var contract_button: Button

func _ready() -> void:
	# Retire the three old discovery-count-only tasks. The new region campaigns replace them.
	for node_name in ["MissionOne", "MissionTwo", "MissionThree"]:
		var legacy_card := $Page/Content.get_node_or_null(node_name)
		if legacy_card:
			legacy_card.visible = false
	$Page/Content/Description.text = "REGIONAL OPERATIONS — campaigns unlock in stages. Each operation demands real distance in its assigned vehicle, multiple landmark records, field discoveries and hostile-machine suppression."
	$Page/Content/BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/world_3d.tscn"))
	_build_regional_campaigns()
	_build_frontier_campaign_cards()
	_build_repeatable_contract_card()
	_refresh()
	UINavigation.add_back_arrow(self)

func _mission_key(mission_id: String) -> String:
	return "regional_" + mission_id

func _mission_completed(mission: Dictionary) -> bool:
	return GameState.completed_missions.has(_mission_key(str(mission.id)))

func _previous_stage_completed(mission: Dictionary) -> bool:
	var stage := int(mission.stage)
	if stage <= 1:
		return true
	for previous in REGION_MISSIONS:
		if str(previous.region) == str(mission.region) and int(previous.stage) == stage - 1:
			return _mission_completed(previous)
	return false

func _mission_objectives_met(mission: Dictionary) -> bool:
	if GameState.selected_region != str(mission.region):
		return false
	var vehicle_distance := GameState.get_transport_distance(str(mission.transport))
	if vehicle_distance < float(mission.distance):
		return false
	if GameState.discoveries < int(mission.discoveries):
		return false
	if int(GameState.progression_stats.get("hostiles_disabled", 0)) < int(mission.hostiles):
		return false
	for site_id in mission.sites:
		if not GameState.discovered_sites.has(str(site_id)):
			return false
	return true

func _mission_progress_text(mission: Dictionary) -> String:
	var region_match := GameState.selected_region == str(mission.region)
	var transport := str(mission.transport)
	var current_distance := GameState.get_transport_distance(transport)
	var target_distance := float(mission.distance)
	var sites_found := 0
	for site_id in mission.sites:
		if GameState.discovered_sites.has(str(site_id)):
			sites_found += 1
	var machine_count := int(GameState.progression_stats.get("hostiles_disabled", 0))
	var current := "ACTIVE REGION" if region_match else "SELECT REGION ON EXPEDITION MAP"
	return "%s  |  %s DISTANCE: %dm / %dm  |  DISCOVERIES: %d / %d  |  LANDMARKS: %d / %d  |  MACHINES: %d / %d" % [
		current, transport.to_upper(), roundi(current_distance), roundi(target_distance),
		GameState.discoveries, int(mission.discoveries), sites_found, mission.sites.size(),
		machine_count, int(mission.hostiles)
	]

func _build_regional_campaigns() -> void:
	var campaign_list := $Page/Content/CampaignScroll/CampaignList as VBoxContainer
	for region in REGIONS:
		var heading := Label.new()
		heading.name = "Region_" + str(region).replace(" ", "")
		heading.text = str(region).to_upper() + " — " + ("ACTIVE REGION" if GameState.selected_region == str(region) else "SELECT THIS REGION ON THE EXPEDITION MAP")
		heading.add_theme_font_size_override("font_size", 23)
		heading.add_theme_color_override("font_color", Color(0.95, 0.82, 0.48))
		campaign_list.add_child(heading)
		for mission in REGION_MISSIONS:
			if str(mission.region) != str(region):
				continue
			var mission_id := str(mission.id)
			var card := PanelContainer.new()
			card.name = "RegionalMission_" + mission_id
			var body := VBoxContainer.new()
			body.add_theme_constant_override("separation", 5)
			card.add_child(body)
			var title := Label.new()
			title.text = "STAGE %d  |  %s" % [int(mission.stage), str(mission.title)]
			title.add_theme_font_size_override("font_size", 19)
			title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			body.add_child(title)
			var description := Label.new()
			description.text = str(mission.briefing)
			description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			body.add_child(description)
			var progress := Label.new()
			progress.name = "ObjectiveProgress"
			progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			progress.add_theme_color_override("font_color", Color(0.72, 0.91, 0.78))
			body.add_child(progress)
			var button := Button.new()
			button.custom_minimum_size = Vector2(0, 48)
			button.pressed.connect(func(): _claim_region_mission(mission_id))
			body.add_child(button)
			regional_buttons[mission_id] = button
			regional_progress_labels[mission_id] = progress
			campaign_list.add_child(card)

func _claim_region_mission(mission_id: String) -> void:
	for mission in REGION_MISSIONS:
		if str(mission.id) != mission_id:
			continue
		if GameState.selected_region != str(mission.region):
			$Page/Content/Message.text = "SELECT " + str(mission.region).to_upper() + " ON THE EXPEDITION MAP FIRST."
			return
		if not _previous_stage_completed(mission):
			$Page/Content/Message.text = "COMPLETE THE PREVIOUS STAGE IN THIS REGION BEFORE CLAIMING THIS OPERATION."
			return
		if not _mission_objectives_met(mission):
			$Page/Content/Message.text = "MISSION OBJECTIVES ARE NOT COMPLETE. CHECK THE DISTANCE, LANDMARK, DISCOVERY AND MACHINE COUNTERS."
			return
		if GameState.complete_mission(_mission_key(mission_id), int(mission.payout)):
			$Page/Content/Message.text = "REGIONAL OPERATION COMPLETE: " + str(mission.title) + "  |  +" + str(mission.payout) + " CR"
		else:
			$Page/Content/Message.text = "THIS OPERATION HAS ALREADY BEEN CLAIMED."
		_refresh()
		return

func _build_frontier_campaign_cards() -> void:
	var campaign_list := $Page/Content/CampaignScroll/CampaignList as VBoxContainer
	var heading := Label.new()
	heading.text = "FIELD REPORTS — OPTIONAL DISCOVERY CONTRACTS"
	heading.add_theme_font_size_override("font_size", 22)
	campaign_list.add_child(heading)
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
		$Page/Content/Message.text = "TRAVEL TO THAT LOCATION AND RECORD ITS DISCOVERY FIRST."
		return
	if GameState.complete_mission("frontier_" + site_id, payout):
		$Page/Content/Message.text = "FIELD REPORT COMPLETE! +" + str(payout) + " CR."
	else:
		$Page/Content/Message.text = "THIS FIELD REPORT HAS ALREADY BEEN CLAIMED."
	_refresh()

func _claim_contract() -> void:
	if GameState.claim_frontier_contract():
		$Page/Content/Message.text = "FRONTIER CONTRACT PAID. YOUR NEXT CONTRACT IS READY."
	else:
		$Page/Content/Message.text = "COMPLETE FIVE MORE FIELD ACTIVITIES TO CLAIM THIS CONTRACT."
	_refresh()

func _refresh() -> void:
	$Page/Content/Wallet.text = "AVAILABLE CREDITS: " + str(GameState.credits) + " CR"
	for mission in REGION_MISSIONS:
		var mission_id := str(mission.id)
		var button := regional_buttons.get(mission_id) as Button
		var progress := regional_progress_labels.get(mission_id) as Label
		if not is_instance_valid(button) or not is_instance_valid(progress):
			continue
		var done := _mission_completed(mission)
		var unlocked := _previous_stage_completed(mission)
		var correct_region := GameState.selected_region == str(mission.region)
		var objectives_met := _mission_objectives_met(mission)
		progress.text = _mission_progress_text(mission)
		button.disabled = done or not unlocked or not correct_region or not objectives_met
		if done:
			button.text = "COMPLETED"
		elif not correct_region:
			button.text = "SELECT " + str(mission.region).to_upper() + " ON MAP"
		elif not unlocked:
			button.text = "LOCKED — COMPLETE STAGE " + str(int(mission.stage) - 1)
		elif objectives_met:
			button.text = "CLAIM STAGE %d  |  +%d CR" % [int(mission.stage), int(mission.payout)]
		else:
			button.text = "OBJECTIVES NOT COMPLETE"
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
			button.text = "CLAIM FIELD REPORT  +%d CR" % int(campaign.payout)
		else:
			button.text = "LOCKED — DISCOVER LOCATION"
	if is_instance_valid(contract_progress):
		contract_progress.text = "FIELD ACTIVITIES: " + str(GameState.get_frontier_contract_progress()) + "/5  |  CONTRACTS COMPLETED: " + str(GameState.repeatable_contracts_completed)
	if is_instance_valid(contract_button):
		contract_button.disabled = GameState.get_frontier_contract_progress() < 5
		contract_button.text = "CLAIM REPEATABLE CONTRACT" if not contract_button.disabled else "COMPLETE FIVE MORE ACTIVITIES"
