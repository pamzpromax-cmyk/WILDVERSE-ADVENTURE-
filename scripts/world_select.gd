extends Control

var selected_region := "Emerald Canopy"

func _ready() -> void:
	selected_region = GameState.selected_region
	UINavigation.add_back_arrow(self)
	$Page/Content/RegionButtons/EmeraldButton.pressed.connect(func(): _select_region("Emerald Canopy", "Ancient forest trails, hidden clearings and rare birds."))
	$Page/Content/RegionButtons/RiverButton.pressed.connect(func(): _select_region("Riverlands", "Waterfalls, winding rivers and lakeside camps."))
	$Page/Content/RegionButtons/HighlandButton.pressed.connect(func(): _select_region("Highland Frontier", "Rocky ridges, misty valleys and mountain wildlife."))
	$Page/Content/RegionButtons/SavannahButton.pressed.connect(func(): _select_region("Savannah Basin", "Open grasslands, acacia trees and wide horizons."))
	$Page/Content/StartButton.pressed.connect(_start_expedition)
	$Page/Content/BackButton.pressed.connect(_back)
	_update_region(selected_region, "Choose this region to begin your expedition.")

func _select_region(region: String, description: String) -> void:
	selected_region = region
	GameState.selected_region = region
	GameState.save_game()
	_update_region(region, description)

func _update_region(region: String, description: String) -> void:
	var transport := "HORSE"
	match region:
		"Riverlands":
			transport = "RESCUE BOAT"
		"Highland Frontier":
			transport = "AIRCRAFT"
		"Savannah Basin":
			transport = "FIELD JEEP"
	$Page/Content/RegionInfo.text = "DESTINATION: " + region.to_upper() + "\n" + description + "\nREQUIRED CAMPAIGN TRANSPORT: " + transport + "\nTHREE DIFFICULT CAMPAIGN STAGES — COMPLETE THEM IN ORDER."

func _start_expedition() -> void:
	GameState.selected_region = selected_region
	GameState.save_game()
	get_tree().change_scene_to_file("res://scenes/world_3d.tscn")

func _back() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
