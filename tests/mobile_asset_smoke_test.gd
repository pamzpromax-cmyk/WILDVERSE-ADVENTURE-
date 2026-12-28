extends SceneTree

const MODEL_PATHS := [
	"res://assets/models/trail_horse.glb",
	"res://assets/models/african_elephant.glb",
	"res://assets/models/african_lion.glb",
	"res://assets/models/giraffe.glb",
	"res://assets/models/zebra.glb",
	"res://assets/models/hippopotamus.glb",
	"res://assets/models/crocodile.glb",
	"res://assets/models/monkey.glb",
	"res://assets/models/cape_buffalo.glb",
	"res://assets/models/frontier_saloon_lod1.glb",
	"res://assets/models/town_hall_lod2.glb",
	"res://assets/models/pickup_truck_lod1.glb",
	"res://assets/models/speedboat_lod1.glb",
	"res://assets/models/light_aircraft_lod1.glb",
	"res://assets/models/village_house_lod1.glb",
	"res://assets/models/adobe_house_lod1.glb",
	"res://assets/models/boathouse_lod1.glb",
	"res://assets/models/casual_walker_lod1.glb",
	"res://assets/models/hiker_lod1.glb",
	"res://assets/models/road_worker_lod1.glb",
	"res://assets/models/roe_deer_lod1.glb",
	"res://assets/models/red_fox_lod1.glb",
	"res://assets/models/sheep_lod1.glb",
	"res://assets/models/baobab_tree_lod2.glb",
	"res://assets/models/umbrella_acacia_lod2.glb",
	"res://assets/models/mangrove_tree_lod2.glb"
]

func _initialize() -> void:
	call_deferred("_run_asset_test")

func _fail(reason: String) -> void:
	push_error("MOBILE ASSET TEST FAILED: " + reason)
	quit(1)

func _run_asset_test() -> void:
	for asset_path in MODEL_PATHS:
		if not ResourceLoader.exists(asset_path):
			_fail("downloaded model is missing: " + asset_path)
			return
		var packed_asset := load(asset_path) as PackedScene
		if packed_asset == null:
			_fail("Godot could not import GLB as PackedScene: " + asset_path)
			return
		var asset_root := packed_asset.instantiate()
		if asset_root == null:
			_fail("GLB instance failed: " + asset_path)
			return
		var meshes := asset_root.find_children("*", "MeshInstance3D", true, false)
		if meshes.is_empty():
			_fail("GLB contains no imported MeshInstance3D nodes: " + asset_path)
			return
		asset_root.free()

	var world_scene := load("res://scenes/world_3d.tscn") as PackedScene
	if world_scene == null:
		_fail("world scene could not be loaded")
		return
	var world := world_scene.instantiate() as Node3D
	if world == null:
		_fail("world scene root is not Node3D")
		return
	root.add_child(world)
	await process_frame
	await process_frame
	await process_frame

	var null_mesh_paths: Array[String] = []
	var world_mesh_nodes := world.find_children("*", "MeshInstance3D", true, false)
	for mesh_node in world_mesh_nodes:
		var mesh_instance := mesh_node as MeshInstance3D
		if mesh_instance != null and mesh_instance.mesh == null:
			null_mesh_paths.append(str(world.get_path_to(mesh_instance)))
	print("MOBILE ASSET DIAGNOSTIC: MeshInstance3D nodes=%d, null_mesh_nodes=%d" % [world_mesh_nodes.size(), null_mesh_paths.size()])
	for null_mesh_path in null_mesh_paths.slice(0, 80):
		print("MOBILE ASSET DIAGNOSTIC: null mesh at " + null_mesh_path)

	var expected_nodes := [
		"TrailJeep/ImportedPickupTruck",
		"RiverRescueBoat/ImportedSpeedboat",
		"SkyFriendGyroPlane/ImportedLightAircraft",
		"TrailHorse/HorseVisual/ImportedHorseModel",
		"RanchTimberHouse",
		"RedRockAdobeHouse",
		"DeltaTimberBoathouse",
		"AfricanBaobab_1",
		"SavannahAcacia_1",
		"DeltaMangrove_1",
		"CanopyRoeDeer/RealisticModel",
		"FrontierRedFox/RealisticModel",
		"RanchSheep/RealisticModel",
		"AfricanElephant/RealisticModel",
		"Giraffe/RealisticModel",
		"PlainsZebra/RealisticModel",
		"SavannahLion/RealisticModel",
		"RiverHippo/RealisticModel",
		"RiverCrocodile/RealisticModel",
		"ForestMonkey/RealisticModel",
		"AfricanBuffalo/RealisticModel",
		"ImportedFrontierSaloon",
		"ImportedTownHall",
		"AmuzahPromax/PlayerVisual/ImportedPlayerCharacter",
		"Amani - Player Companion/ImportedHumanCharacter",
		"Kito - Mechanic/ImportedHumanCharacter",
		"Nia - Naturalist/ImportedHumanCharacter",
		"Zuri - Sky Pilot/ImportedHumanCharacter"
	]
	for node_path in expected_nodes:
		if world.get_node_or_null(NodePath(node_path)) == null:
			_fail("expected imported world model was not instantiated: " + node_path)
			return

	var horse_visual := world.get_node("TrailHorse/HorseVisual") as Node3D
	var horse_model := horse_visual.get_node("ImportedHorseModel") as Node3D
	if horse_model == null or horse_model.find_children("*", "MeshInstance3D", true, false).is_empty():
		_fail("imported horse model has no visible mesh")
		return

	var player_visual := world.get_node("AmuzahPromax/PlayerVisual") as Node3D
	var player_model := player_visual.get_node("ImportedPlayerCharacter") as Node3D
	if player_model == null or player_model.find_children("*", "MeshInstance3D", true, false).is_empty():
		_fail("realistic playable explorer model has no visible meshes")
		return
	var weapon_mount := player_visual.find_child("WeaponMount", true, false) as Node3D
	if weapon_mount == null:
		_fail("playable explorer has no attached combat equipment mount")
		return
	var player_animation := player_visual.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if player_animation == null:
		_fail("playable explorer's imported rig has no animation player")
		return

	print("MOBILE ASSET TEST PASSED: %d pinned GLBs load in Godot; imported player, four transports, frontier buildings, saloon, town hall, African wildlife and NPCs appear in the world." % MODEL_PATHS.size())
	quit(0)
