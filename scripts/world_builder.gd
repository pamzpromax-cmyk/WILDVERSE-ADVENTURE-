extends Node3D

const WORLD_SIZE := 480.0
const GRID_STEPS := 96
var rng := RandomNumberGenerator.new()
var materials: Dictionary = {}
var player: CharacterBody3D
var message_label: Label
var wallet_label: Label
var propellers: Array[Node3D] = []
var sun_light: DirectionalLight3D
var interaction_target: Node3D
var interaction_scan_timer := 0.0
var stamina_label: Label
var health_label: Label
var hazard_damage_timer := 0.0
var pause_overlay: Control
var jeep: CharacterBody3D
var current_transport: CharacterBody3D
var current_transport_mode := ""
var current_transport_last_position := Vector3.ZERO
var current_transport_session_distance := 0.0
var player_camera: Camera3D
var vehicle_camera: Camera3D
var driving_vehicle := false
var combat_controller: Node
var saved_player_collision_layer := 1
var saved_player_collision_mask := 1

func _ready() -> void:
	rng.randomize()
	_apply_saved_settings()
	_build_sky()
	_build_terrain()
	_build_river_and_waterfall()
	_build_paths_and_bridge()
	_build_mountains()
	_build_forest()
	_build_grass()
	_build_rocks()
	_build_beehives()
	_build_city()
	_build_frontier_hub()
	_build_frontier_regions()
	_build_realistic_landmark_vegetation()
	_build_professor_lab()
	_build_ice_region()
	_build_vehicles()
	_build_animals()
	_build_friendly_characters()
	_build_opponents()
	_build_interactables()
	_build_player()
	_build_hud()
	var pause_input_router := Node.new()
	pause_input_router.name = "PauseInputRouter"
	pause_input_router.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_input_router.set_script(load("res://scripts/pause_input.gd"))
	add_child(pause_input_router)
	_update_wallet()

func _process(delta: float) -> void:
	for propeller in propellers:
		if is_instance_valid(propeller):
			propeller.rotate_z(18.0 * delta)
	if sun_light:
		sun_light.rotate_x(delta * 0.00018)
	var wind_time := Time.get_ticks_msec() * 0.001
	for leaf in get_tree().get_nodes_in_group("wind_canopy"):
		if is_instance_valid(leaf):
			leaf.rotation.z = sin(wind_time * 0.8 + leaf.global_position.x * 0.04) * 0.025
	for wing in get_tree().get_nodes_in_group("bird_wings"):
		if is_instance_valid(wing):
			wing.rotation.z = sin(wind_time * 9.0 + wing.global_position.x) * 0.55
	for marker in get_tree().get_nodes_in_group("field_markers"):
		if is_instance_valid(marker):
			marker.rotation.y += delta * 0.7
	_update_hazards(delta)
	if driving_vehicle and is_instance_valid(current_transport) and is_instance_valid(player):
		match current_transport_mode:
			"horse":
				player.global_position = current_transport.global_position + Vector3.UP * 1.17
			"boat":
				player.global_position = current_transport.global_position + Vector3.UP * 0.25
			"plane":
				player.global_position = current_transport.global_position + Vector3.UP * 0.35
		player.global_rotation.y = current_transport.global_rotation.y
		current_transport_session_distance += current_transport_last_position.distance_to(current_transport.global_position)
		current_transport_last_position = current_transport.global_position
	interaction_scan_timer -= delta
	if interaction_scan_timer <= 0.0:
		interaction_scan_timer = 0.25
		_refresh_nearby_interactable()
		if stamina_label and is_instance_valid(player):
			stamina_label.text = "STAMINA: " + str(roundi(player.call("get_stamina"))) + "%"

func _update_hazards(delta: float) -> void:
	if not is_instance_valid(player) or driving_vehicle or get_tree().paused:
		return
	hazard_damage_timer = maxf(0.0, hazard_damage_timer - delta)
	var nearest_distance := 9999.0
	var nearest_name := ""
	for hazard in get_tree().get_nodes_in_group("dangerous_actors"):
		if not is_instance_valid(hazard):
			continue
		var distance := player.global_position.distance_to(hazard.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_name = str(hazard.name)
	if nearest_distance < 3.4 and hazard_damage_timer <= 0.0:
		GameState.damage_player(12.0)
		hazard_damage_timer = 1.25
		message_label.text = "DANGER! " + nearest_name + " IS TOO CLOSE — MOVE AWAY!"
		if GameState.player_health <= 0.0:
			player.global_position = Vector3(0, _terrain_height(0, 56) + 0.3, 56)
			player.velocity = Vector3.ZERO
			GameState.player_health = 60.0
			GameState.save_game()
			message_label.text = "YOU WERE RESCUED AND RETURNED TO EXPLORER CAMP. HEALTH RESTORED TO 60%."
	if health_label:
		health_label.text = "HEALTH: " + str(roundi(GameState.player_health)) + "%"

func _apply_saved_settings() -> void:
	var quality_scales := [0.75, 1.0, 1.15]
	get_viewport().scaling_3d_scale = quality_scales[clampi(GameState.graphics_quality, 0, 2)]
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_mute(master_bus, not GameState.audio_enabled or GameState.master_volume <= 0.001)
		if GameState.master_volume > 0.001:
			AudioServer.set_bus_volume_db(master_bus, linear_to_db(GameState.master_volume))

func _material(key: String, color: Color, roughness := 0.88, metallic := 0.0) -> StandardMaterial3D:
	if materials.has(key):
		return materials[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	materials[key] = mat
	return mat

func _terrain_material() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
varying vec3 world_position;

float hash_value(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise_value(vec2 p) {
	vec2 cell = floor(p);
	vec2 local_pos = fract(p);
	local_pos = local_pos * local_pos * (3.0 - 2.0 * local_pos);
	float a = hash_value(cell);
	float b = hash_value(cell + vec2(1.0, 0.0));
	float c = hash_value(cell + vec2(0.0, 1.0));
	float d = hash_value(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, local_pos.x), mix(c, d, local_pos.x), local_pos.y);
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float broad = noise_value(world_position.xz * 0.055);
	float detail = noise_value(world_position.xz * 0.31);
	float pattern = broad * 0.72 + detail * 0.28;
	vec3 dry_soil = vec3(0.36, 0.29, 0.19);
	vec3 grass_dark = vec3(0.28, 0.38, 0.18);
	vec3 grass_light = vec3(0.49, 0.58, 0.29);
	vec3 grass_tone = mix(grass_dark, grass_light, detail);
	ALBEDO = mix(dry_soil, grass_tone, smoothstep(0.22, 0.68, pattern));
	ROUGHNESS = 0.96;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	return material

func _sphere_mesh() -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 18
	mesh.rings = 10
	return mesh

func _cylinder_mesh(top_radius := 0.5, bottom_radius := 0.5, height := 1.0) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 16
	return mesh

func _capsule_mesh(radius := 0.25, height := 1.0) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 6
	return mesh

func _box_mesh(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh

func _add_mesh(parent: Node3D, node_name: String, mesh: Mesh, mat: Material, pos: Vector3, scale := Vector3.ONE, rot := Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = mat
	instance.position = pos
	instance.scale = scale
	instance.rotation = rot
	parent.add_child(instance)
	return instance

func _terrain_height(x: float, z: float) -> float:
	if abs(x - 38.0) < 9.0:
		return -1.65 + sin(z * 0.07) * 0.12
	return sin(x * 0.026) * 1.25 + cos(z * 0.031) * 1.1 + sin((x + z) * 0.018) * 0.7

func _build_sky() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.18, 0.38, 0.58)
	sky_material.sky_horizon_color = Color(0.72, 0.82, 0.86)
	sky_material.ground_bottom_color = Color(0.12, 0.18, 0.13)
	sky_material.ground_horizon_color = Color(0.48, 0.56, 0.42)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 1.3
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = environment
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.name = "MovingSun"
	sun_light.rotation_degrees = Vector3(-48, -28, 0)
	sun_light.light_energy = 1.8
	sun_light.light_color = Color(1.0, 0.96, 0.88)
	sun_light.shadow_enabled = true
	add_child(sun_light)

func _build_terrain() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := WORLD_SIZE * 0.5
	for z_step in range(GRID_STEPS):
		for x_step in range(GRID_STEPS):
			var x0 := -half + float(x_step) * WORLD_SIZE / GRID_STEPS
			var x1 := -half + float(x_step + 1) * WORLD_SIZE / GRID_STEPS
			var z0 := -half + float(z_step) * WORLD_SIZE / GRID_STEPS
			var z1 := -half + float(z_step + 1) * WORLD_SIZE / GRID_STEPS
			var p00 := Vector3(x0, _terrain_height(x0, z0), z0)
			var p10 := Vector3(x1, _terrain_height(x1, z0), z0)
			var p01 := Vector3(x0, _terrain_height(x0, z1), z1)
			var p11 := Vector3(x1, _terrain_height(x1, z1), z1)
			surface.add_vertex(p00)
			surface.add_vertex(p01)
			surface.add_vertex(p11)
			surface.add_vertex(p00)
			surface.add_vertex(p11)
			surface.add_vertex(p10)
	surface.generate_normals()
	var terrain_mesh := surface.commit()
	var terrain := MeshInstance3D.new()
	terrain.name = "RollingLandscape"
	terrain.mesh = terrain_mesh
	terrain.material_override = _terrain_material()
	add_child(terrain)
	terrain.create_trimesh_collision()

func _build_river_and_waterfall() -> void:
	var water_shader := Shader.new()
	water_shader.code = """
shader_type spatial;
render_mode blend_mix, cull_disabled;
uniform vec4 water_tint : source_color = vec4(0.12, 0.46, 0.62, 0.82);
void vertex() {
	VERTEX.y += sin(VERTEX.x * 0.22 + TIME * 1.6) * 0.07;
	VERTEX.y += cos(VERTEX.z * 0.15 + TIME * 1.1) * 0.05;
}
void fragment() {
	float ripple = 0.04 * sin(UV.x * 36.0 + TIME * 2.0);
	ALBEDO = water_tint.rgb + vec3(ripple);
	ROUGHNESS = 0.18;
	METALLIC = 0.22;
	ALPHA = water_tint.a;
}
"""
	var water_mat := ShaderMaterial.new()
	water_mat.shader = water_shader
	var river_mesh := PlaneMesh.new()
	river_mesh.size = Vector2(16, 255)
	var river := MeshInstance3D.new()
	river.name = "FlowingRiver"
	river.mesh = river_mesh
	river.material_override = water_mat
	river.position = Vector3(38, -1.24, -8)
	add_child(river)

	var falls_mesh := QuadMesh.new()
	falls_mesh.size = Vector2(15, 18)
	var falls := MeshInstance3D.new()
	falls.name = "WaterfallCurtain"
	falls.mesh = falls_mesh
	falls.material_override = water_mat
	falls.position = Vector3(38, 7.8, -137)
	add_child(falls)

	var foam_mat := _material("foam", Color(0.72, 0.9, 0.92), 0.25)
	for i in range(9):
		_add_mesh(self, "WaterFoam", _sphere_mesh(), foam_mat, Vector3(31 + rng.randf_range(-3, 3), -1.08, -128 + i * 2.4), Vector3(1.1, 0.12, 1.8))

func _build_paths_and_bridge() -> void:
	var path_mat := _material("trail", Color(0.44, 0.32, 0.20))
	_add_path(Vector3(0, 0.12, 42), Vector3(-70, 0.12, -52), 4.2, path_mat)
	_add_path(Vector3(0, 0.12, 42), Vector3(95, 0.12, 25), 4.5, path_mat)
	_add_path(Vector3(0, 0.12, 42), Vector3(0, 0.12, -115), 4.0, path_mat)
	_add_path(Vector3(-70, 0.12, -52), Vector3(-100, 0.12, -115), 3.5, path_mat)
	_add_path(Vector3(95, 0.12, 25), Vector3(90, 0.12, -68), 3.5, path_mat)

	var deck_mat := _material("bridge_wood", Color(0.35, 0.22, 0.12))
	for i in range(12):
		_add_mesh(self, "BridgePlank", _box_mesh(Vector3(1.0, 0.18, 3.2)), deck_mat, Vector3(30.3 + i * 1.4, 0.0, -8))
	for side in [-1.0, 1.0]:
		_add_mesh(self, "BridgeRail", _box_mesh(Vector3(17, 1.0, 0.18)), deck_mat, Vector3(38, 0.55, -8 + side * 1.65))

func _add_path(a: Vector3, b: Vector3, width: float, mat: Material) -> void:
	var start := Vector3(a.x, _terrain_height(a.x, a.z) + 0.08, a.z)
	var finish := Vector3(b.x, _terrain_height(b.x, b.z) + 0.08, b.z)
	var direction := finish - start
	var length := direction.length()
	var center := (start + finish) * 0.5
	var slab := _add_mesh(self, "WindingTrail", _box_mesh(Vector3(width, 0.12, length)), mat, center)
	slab.rotation.y = atan2(direction.x, direction.z)

func _build_mountains() -> void:
	var ridge := _instance_glb_asset(self, "res://assets/models/mountain_ridge_lod2.glb", "MountainRidge", Vector3(0, -1.0, -202), Vector3.ONE * 0.11, 0.0)
	var peak := _instance_glb_asset(self, "res://assets/models/mountain_peak_lod2.glb", "MountainPeak", Vector3(-150, -1.0, -218), Vector3.ONE * 0.08, 0.18)
	if ridge == null and peak == null:
		var stone := _material("mountain_rock", Color(0.29, 0.31, 0.30))
		var snow := _material("mountain_snow", Color(0.88, 0.93, 0.96), 0.72)
		var positions := [Vector3(-105, 0, -142), Vector3(-60, 0, -160), Vector3(5, 0, -166), Vector3(85, 0, -150), Vector3(125, 0, -130)]
		for i in range(positions.size()):
			var pos: Vector3 = positions[i]
			var height := rng.randf_range(32.0, 52.0)
			var base := rng.randf_range(20.0, 31.0)
			var fallback_peak := _add_mesh(self, "Mountain", _cylinder_mesh(0.2, base, height), stone, Vector3(pos.x, height * 0.5 - 0.5, pos.z))
			fallback_peak.rotation.y = rng.randf_range(0, TAU)
			_add_mesh(self, "SnowCap", _cylinder_mesh(0.1, base * 0.34, height * 0.38), snow, Vector3(pos.x, height * 0.79 - 0.5, pos.z))

func _build_forest() -> void:
	var tree_index := 0
	for i in range(145):
		var x := rng.randf_range(-125, 18)
		var z := rng.randf_range(-95, 112)
		if Vector2(x + 70, z + 52).length() < 18:
			continue
		if Vector2(x - 0, z - 42).length() < 13:
			continue
		if z < -112:
			continue
		_add_imported_forest_tree(Vector3(x, _terrain_height(x, z), z), rng.randf_range(0.78, 1.22), tree_index)
		tree_index += 1
	for i in range(28):
		var x := rng.randf_range(72, 130)
		var z := rng.randf_range(-95, 105)
		if Vector2(x - 95, z - 25).length() > 34:
			_add_imported_forest_tree(Vector3(x, _terrain_height(x, z), z), rng.randf_range(0.78, 1.18), tree_index)
			tree_index += 1

func _add_imported_forest_tree(pos: Vector3, size: float, tree_index: int) -> void:
	var asset_path := "res://assets/models/tree_fern_lod2.glb" if tree_index % 3 == 0 else "res://assets/models/olive_tree_lod2.glb"
	var imported_tree := _instance_glb_asset(self, asset_path, "ForestTree_" + str(tree_index), pos, Vector3.ONE * size, rng.randf_range(0.0, TAU))
	if imported_tree != null:
		imported_tree.add_to_group("wind_canopy")
	else:
		_add_tree(pos, size)

func _add_tree(pos: Vector3, size: float) -> void:
	var tree := Node3D.new()
	tree.name = "ForestTree"
	tree.position = pos
	add_child(tree)
	var bark := _material("bark", Color(0.24, 0.13, 0.075))
	var trunk_scale := size
	_add_mesh(tree, "Trunk", _cylinder_mesh(0.26, 0.42, 1.0), bark, Vector3(0, 2.6 * trunk_scale, 0), Vector3(trunk_scale, 5.2 * trunk_scale, trunk_scale))
	var leaf_colors := [
		_material("leaves_dark", Color(0.08, 0.23, 0.095)),
		_material("leaves_mid", Color(0.13, 0.34, 0.13)),
		_material("leaves_light", Color(0.22, 0.42, 0.17))
	]
	var canopy_main := _add_mesh(tree, "CanopyMain", _sphere_mesh(), leaf_colors[1], Vector3(0, 5.7 * size, 0), Vector3(2.3, 2.2, 2.0) * size)
	var canopy_left := _add_mesh(tree, "CanopyLeft", _sphere_mesh(), leaf_colors[0], Vector3(-1.0 * size, 5.0 * size, 0.2), Vector3(1.35, 1.45, 1.35) * size)
	var canopy_right := _add_mesh(tree, "CanopyRight", _sphere_mesh(), leaf_colors[2], Vector3(0.95 * size, 5.05 * size, -0.15), Vector3(1.4, 1.5, 1.4) * size)
	canopy_main.add_to_group("wind_canopy")
	canopy_left.add_to_group("wind_canopy")
	canopy_right.add_to_group("wind_canopy")

func _build_grass() -> void:
	var blade := QuadMesh.new()
	blade.size = Vector2(0.18, 0.85)
	var grass_shader := Shader.new()
	grass_shader.code = """
shader_type spatial;
render_mode cull_disabled;
void vertex() {
	VERTEX.x += sin(TIME * 1.7 + VERTEX.y * 2.4) * 0.11 * UV.y;
}
void fragment() {
	ALBEDO = mix(vec3(0.12, 0.25, 0.07), vec3(0.36, 0.52, 0.18), UV.y);
	ROUGHNESS = 0.95;
}
"""
	var grass_mat := ShaderMaterial.new()
	grass_mat.shader = grass_shader
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = blade
	multimesh.instance_count = 900
	for i in range(multimesh.instance_count):
		var x := rng.randf_range(-132, 138)
		var z := rng.randf_range(-112, 125)
		if abs(x - 38) < 11 or (x > 65 and z > -5 and z < 55) or (x < -45 and z < -28 and z > -82):
			x = rng.randf_range(-30, 25)
		var basis := Basis()
		basis = basis.rotated(Vector3.UP, rng.randf_range(0, TAU))
		basis = basis.scaled(Vector3(rng.randf_range(0.7, 1.4), rng.randf_range(0.7, 1.5), 1.0))
		var pos := Vector3(x, _terrain_height(x, z) + 0.38, z)
		multimesh.set_instance_transform(i, Transform3D(basis, pos))
	var grass_instance := MultiMeshInstance3D.new()
	grass_instance.name = "WindGrass"
	grass_instance.multimesh = multimesh
	grass_instance.custom_aabb = AABB(Vector3(-140, -5, -140), Vector3(280, 24, 280))
	grass_instance.material_override = grass_mat
	add_child(grass_instance)

func _build_rocks() -> void:
	var rock_mat := _material("rocks", Color(0.34, 0.34, 0.31))
	var dark_rock := _material("dark_rock", Color(0.19, 0.22, 0.21))
	var rock_index := 0
	for i in range(125):
		var x := rng.randf_range(-132, 135)
		var z := rng.randf_range(-130, 120)
		if abs(x - 38) < 12:
			continue
		var spawn_clearance := [Vector2(-16, 56), Vector2(27.5, 26), Vector2(-18, -57), Vector2(5, 64)]
		var too_close_to_spawn := false
		for spawn_point in spawn_clearance:
			if Vector2(x, z).distance_to(spawn_point) < 18.0:
				too_close_to_spawn = true
				break
		if too_close_to_spawn:
			continue
		var size := rng.randf_range(0.45, 1.35)
		var asset_path := "res://assets/models/granite_boulder_lod2.glb" if rock_index % 2 == 0 else "res://assets/models/limestone_boulder_large_lod2.glb"
		var imported_rock := _instance_glb_asset(self, asset_path, "ImportedRock_" + str(rock_index), Vector3(x, _terrain_height(x, z), z), Vector3.ONE * size, rng.randf_range(0.0, TAU))
		if imported_rock == null:
			var fallback_rock := _add_mesh(self, "WeatheredBoulder", _sphere_mesh(), rock_mat if i % 4 != 0 else dark_rock, Vector3(x, _terrain_height(x, z) + size * 0.35, z), Vector3(size * 1.2, size * 0.65, size))
			fallback_rock.rotation = Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(0, TAU), rng.randf_range(-0.3, 0.3))
		rock_index += 1

func _build_beehives() -> void:
	for pos in [Vector3(-92, 0, 8), Vector3(-112, 0, 40), Vector3(-48, 0, 75), Vector3(-25, 0, -5)]:
		var hive_root := Node3D.new()
		hive_root.name = "BeehiveTree"
		hive_root.position = Vector3(pos.x, _terrain_height(pos.x, pos.z), pos.z)
		add_child(hive_root)
		_add_tree(hive_root.position, 0.85)
		var hive_mat := _material("hive", Color(0.56, 0.31, 0.11))
		_add_mesh(hive_root, "HangingBeehive", _sphere_mesh(), hive_mat, Vector3(1.1, 4.2, 0.1), Vector3(0.62, 0.82, 0.58))
		_add_mesh(hive_root, "HiveEntrance", _sphere_mesh(), _material("hive_hole", Color(0.07, 0.045, 0.025)), Vector3(1.1, 4.0, 0.62), Vector3(0.13, 0.1, 0.04))
		var swarm := Node3D.new()
		swarm.name = "BuzzingBees"
		swarm.position = Vector3(1.1, 4.2, 0.2)
		swarm.set_script(load("res://scripts/bee_swarm.gd"))
		hive_root.add_child(swarm)
		for bee_index in range(5):
			var bee := _add_mesh(swarm, "Bee", _sphere_mesh(), _material("bee_yellow", Color(0.98, 0.66, 0.08)), Vector3.ZERO, Vector3(0.08, 0.055, 0.12))
			bee.add_to_group("flying_bees")

func _build_city() -> void:
	var road_mat := _material("city_road", Color(0.16, 0.17, 0.17))
	_add_mesh(self, "CityRoad", _box_mesh(Vector3(82, 0.16, 7)), road_mat, Vector3(96, _terrain_height(96, 25) + 0.14, 25))
	var wall := _material("city_wall", Color(0.67, 0.62, 0.49))
	var roof := _material("roof", Color(0.28, 0.18, 0.13))
	var glass := _material("window_glass", Color(0.15, 0.35, 0.43), 0.2, 0.15)
	for i in range(8):
		var x := 72.0 + float(i % 4) * 15.0
		var z := 3.0 + floori(float(i) / 4.0) * 26.0
		var y := _terrain_height(x, z)
		var height := rng.randf_range(7.0, 13.0)
		_add_mesh(self, "TownBuilding", _box_mesh(Vector3(10, height, 9)), wall, Vector3(x, y + height * 0.5, z))
		_add_mesh(self, "BuildingRoof", _box_mesh(Vector3(11, 1.0, 10)), roof, Vector3(x, y + height + 0.4, z))
		for floor_index in range(2):
			_add_mesh(self, "Window", _box_mesh(Vector3(1.5, 1.7, 0.12)), glass, Vector3(x - 2.7, y + 2.4 + floor_index * 3.0, z - 4.58))
			_add_mesh(self, "Window", _box_mesh(Vector3(1.5, 1.7, 0.12)), glass, Vector3(x + 2.7, y + 2.4 + floor_index * 3.0, z - 4.58))
	_add_label("WILDVERSE TOWN", Vector3(96, 12, -2), Color(1, 0.87, 0.55))
	var hall_y := _terrain_height(140, -18)
	var imported_town_hall := _instance_glb_asset(self, "res://assets/models/town_hall_lod2.glb", "ImportedTownHall", Vector3(140, hall_y, -18), Vector3.ONE * 0.88, PI)
	if imported_town_hall:
		_add_label("WILDVERSE MUNICIPAL HALL", Vector3(140, hall_y + 27.0, -18), Color(0.94, 0.84, 0.55))

func _build_frontier_hub() -> void:
	var stucco := _material("town_house_stucco", Color(0.68, 0.55, 0.39), 0.94)
	var plaster := _material("town_house_plaster", Color(0.77, 0.72, 0.60), 0.91)
	var timber := _material("town_timber", Color(0.22, 0.12, 0.065), 0.9)
	var roof := _material("town_roof_tiles", Color(0.32, 0.13, 0.08), 0.86)
	var glass := _material("town_window_glass", Color(0.10, 0.26, 0.29), 0.2, 0.1)
	var stone := _material("town_stone", Color(0.35, 0.34, 0.29), 0.96)
	for house_index in range(6):
		var x := 61.0 + float(house_index % 3) * 21.0
		var z := 56.0 + floorf(float(house_index) / 3.0) * 22.0
		var y := _terrain_height(x, z)
		var wall := stucco if house_index % 2 == 0 else plaster
		_add_mesh(self, "TownHouse_" + str(house_index), _box_mesh(Vector3(8.0, 4.8, 7.0)), wall, Vector3(x, y + 2.4, z))
		_add_mesh(self, "HouseFrontGable", _box_mesh(Vector3(8.9, 0.24, 3.9)), roof, Vector3(x, y + 5.0, z - 0.9), Vector3.ONE, Vector3(0, 0, 0.45))
		_add_mesh(self, "HouseRearGable", _box_mesh(Vector3(8.9, 0.24, 3.9)), roof, Vector3(x, y + 5.0, z + 0.9), Vector3.ONE, Vector3(0, 0, -0.45))
		_add_mesh(self, "HouseDoor", _box_mesh(Vector3(1.25, 2.7, 0.16)), timber, Vector3(x, y + 1.35, z - 3.58))
		for side in [-1.0, 1.0]:
			_add_mesh(self, "HouseWindowFrame", _box_mesh(Vector3(1.75, 1.55, 0.16)), timber, Vector3(x + side * 2.25, y + 2.8, z - 3.62))
			_add_mesh(self, "HouseWindowGlass", _box_mesh(Vector3(1.42, 1.24, 0.05)), glass, Vector3(x + side * 2.25, y + 2.8, z - 3.73))
			_add_mesh(self, "HouseShutter", _box_mesh(Vector3(0.22, 1.6, 0.12)), roof, Vector3(x + side * 3.2, y + 2.8, z - 3.68))
			_add_mesh(self, "PorchPost", _box_mesh(Vector3(0.16, 2.35, 0.16)), timber, Vector3(x + side * 2.1, y + 1.18, z - 4.35))
		_add_mesh(self, "HousePorch", _box_mesh(Vector3(5.8, 0.2, 1.9)), stone, Vector3(x, y + 0.25, z - 4.25))
		_add_mesh(self, "HousePorchRoof", _box_mesh(Vector3(6.2, 0.2, 2.2)), roof, Vector3(x, y + 2.55, z - 4.25))
		_add_mesh(self, "HouseChimney", _box_mesh(Vector3(0.55, 1.7, 0.55)), stone, Vector3(x + 2.8, y + 5.5, z + 1.9))

	# A frontier saloon and common room give the town a recognisable social centre.
	var saloon_pos := Vector3(116, _terrain_height(116, 53), 53)
	var saloon_wall := _material("saloon_wall", Color(0.36, 0.20, 0.11), 0.88)
	var saloon_roof := _material("saloon_roof", Color(0.12, 0.09, 0.065), 0.9)
	_add_mesh(self, "FrontierSaloon", _box_mesh(Vector3(15, 6.4, 11)), saloon_wall, saloon_pos + Vector3(0, 3.2, 0))
	_add_mesh(self, "SaloonRoof", _box_mesh(Vector3(16, 0.45, 12)), saloon_roof, saloon_pos + Vector3(0, 6.55, 0))
	_add_mesh(self, "SaloonPorch", _box_mesh(Vector3(17, 0.2, 2.7)), stone, saloon_pos + Vector3(0, 0.25, -6.0))
	_add_mesh(self, "SaloonDoubleDoors", _box_mesh(Vector3(2.7, 3.2, 0.18)), timber, saloon_pos + Vector3(0, 1.6, -5.62))
	for side in [-1.0, 1.0]:
		_add_mesh(self, "SaloonFrontWindow", _box_mesh(Vector3(2.2, 2.0, 0.16)), glass, saloon_pos + Vector3(side * 4.6, 3.1, -5.62))
		_add_mesh(self, "SaloonPorchColumn", _cylinder_mesh(0.12, 0.14, 3.2), timber, saloon_pos + Vector3(side * 6.3, 1.7, -6.3))
	_add_mesh(self, "SaloonSignBoard", _box_mesh(Vector3(7.2, 1.0, 0.25)), timber, saloon_pos + Vector3(0, 5.15, -5.8))
	_add_label("THE FRONTIER SALOON", saloon_pos + Vector3(0, 5.2, -6.0), Color(1.0, 0.84, 0.51))
	var imported_saloon := _instance_glb_asset(self, "res://assets/models/frontier_saloon_lod1.glb", "ImportedFrontierSaloon", saloon_pos, Vector3.ONE * 1.08, 0.0)
	if imported_saloon:
		# The CC0 saloon includes its boardwalk and a furnished interior.
		for old_node_name in ["FrontierSaloon", "SaloonRoof", "SaloonPorch", "SaloonDoubleDoors", "SaloonFrontWindow", "SaloonPorchColumn", "SaloonSignBoard", "SaloonBarCounter", "SaloonStoolSeat", "SaloonStoolLeg", "SaloonTableTop", "SaloonTableLeg"]:
			var old_node := get_node_or_null(old_node_name)
			if old_node is MeshInstance3D:
				(old_node as MeshInstance3D).visible = false
	_add_mesh(self, "SaloonBarCounter", _box_mesh(Vector3(8.0, 1.35, 1.2)), timber, saloon_pos + Vector3(0, 1.0, 2.3))
	for stool_index in range(4):
		var stool_x := -3.0 + float(stool_index) * 2.0
		_add_mesh(self, "SaloonStoolSeat", _cylinder_mesh(0.3, 0.3, 0.18), timber, saloon_pos + Vector3(stool_x, 0.85, 1.0))
		_add_mesh(self, "SaloonStoolLeg", _cylinder_mesh(0.08, 0.08, 0.75), timber, saloon_pos + Vector3(stool_x, 0.42, 1.0))
	for table_x in [-4.3, 4.3]:
		_add_mesh(self, "SaloonTableTop", _cylinder_mesh(0.72, 0.72, 0.16), timber, saloon_pos + Vector3(table_x, 0.85, -1.6))
		for side in [-1.0, 1.0]:
			_add_mesh(self, "SaloonTableLeg", _cylinder_mesh(0.07, 0.07, 0.8), timber, saloon_pos + Vector3(table_x + side * 0.4, 0.43, -1.6))
	_add_label("MARKET • TRADING • SOCIAL CLUB", saloon_pos + Vector3(0, 7.6, 0), Color(1.0, 0.87, 0.58))
	var mira_npc := _add_humanoid(self, "Mira", saloon_pos + Vector3(2.5, 0, -8.0), Color(0.31, 0.22, 0.36), Color(0.52, 0.30, 0.21), Color(0.76, 0.54, 0.29))
	mira_npc.set_meta("character_age", 24)
	mira_npc.set_meta("social_role", "adult_companion")
	_add_humanoid(self, "Town Trader", saloon_pos + Vector3(-3.2, 0, -8.0), Color(0.15, 0.29, 0.24), Color(0.47, 0.28, 0.19), Color(0.84, 0.75, 0.54))
	_add_label("MIRA • FRIENDSHIP & PICNIC DATES", saloon_pos + Vector3(2.5, 3.8, -8.0), Color(1.0, 0.76, 0.85))

func _hide_mesh_descendants(root: Node) -> void:
	for child in root.get_children():
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false
		if child is Node:
			_hide_mesh_descendants(child)

func _instance_glb_asset(parent: Node3D, asset_path: String, instance_name: String, local_position := Vector3.ZERO, local_scale := Vector3.ONE, yaw := 0.0) -> Node3D:
	if not ResourceLoader.exists(asset_path):
		return null
	var packed := load(asset_path) as PackedScene
	if packed == null:
		push_warning("3D asset could not be loaded: " + asset_path)
		return null
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_warning("3D asset root is not Node3D: " + asset_path)
		return null
	instance.name = instance_name
	instance.position = local_position
	instance.rotation.y = yaw
	instance.scale = local_scale
	parent.add_child(instance)
	return instance

func _replace_visual_with_glb(parent: Node3D, asset_path: String, instance_name: String, local_position := Vector3.ZERO, local_scale := Vector3.ONE, yaw := 0.0) -> Node3D:
	if not ResourceLoader.exists(asset_path):
		return null
	_hide_mesh_descendants(parent)
	return _instance_glb_asset(parent, asset_path, instance_name, local_position, local_scale, yaw)

func _hide_model_meshes_except(root: Node, keep: Node) -> void:
	for child in root.get_children():
		if child == keep or keep.is_ancestor_of(child):
			continue
		if child is MeshInstance3D:
			(child as MeshInstance3D).visible = false
		if child is Node:
			_hide_model_meshes_except(child, keep)

func _make_bone_attachment(root: Node3D, attachment_name: String, bone_keywords: Array[String]) -> BoneAttachment3D:
	var skeleton_nodes := root.find_children("*", "Skeleton3D", true, false)
	var skeleton: Skeleton3D
	if not skeleton_nodes.is_empty():
		skeleton = skeleton_nodes[0] as Skeleton3D
	if skeleton == null:
		return null
	var selected_bone := ""
	for bone_index in range(skeleton.get_bone_count()):
		var bone_name := str(skeleton.get_bone_name(bone_index))
		var lowered := bone_name.to_lower().replace("_", "").replace(":", "")
		for keyword in bone_keywords:
			if lowered.contains(keyword.to_lower().replace("_", "")):
				selected_bone = bone_name
				break
		if not selected_bone.is_empty():
			break
	if selected_bone.is_empty():
		return null
	var attachment := BoneAttachment3D.new()
	attachment.name = attachment_name
	attachment.bone_name = selected_bone
	skeleton.add_child(attachment)
	return attachment

func _play_imported_idle(root: Node) -> void:
	var animation_player := root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player == null:
		return
	for animation_name in animation_player.get_animation_list():
		if str(animation_name).to_lower().contains("idle"):
			animation_player.play(str(animation_name))
			return

func _add_imported_wildlife(actor_name: String, asset_path: String, pos: Vector3, model_scale := Vector3.ONE) -> Node3D:
	if not ResourceLoader.exists(asset_path):
		return null
	var actor := Node3D.new()
	actor.name = actor_name
	actor.position = pos
	actor.add_to_group("wildlife_actors")
	if actor_name == "SavannahLion" or actor_name == "RiverCrocodile":
		actor.add_to_group("dangerous_actors")
	actor.set_script(load("res://scripts/wildlife_controller.gd"))
	var model := _instance_glb_asset(actor, asset_path, "RealisticModel", Vector3.ZERO, model_scale, PI)
	if model == null:
		actor.free()
		return null
	add_child(actor)
	_play_imported_idle(model)
	return actor

func _build_frontier_regions() -> void:
	var timber := _material("frontier_timber", Color(0.28, 0.17, 0.09), 0.9)
	var plaster := _material("frontier_plaster", Color(0.61, 0.54, 0.40), 0.94)
	var roof := _material("frontier_roof", Color(0.23, 0.13, 0.08), 0.88)
	var metal := _material("frontier_metal", Color(0.22, 0.25, 0.23), 0.55, 0.28)

	# Southern ranch: stable, paddock, water trough and hay loft.
	var ranch := Vector3(-166, _terrain_height(-166, 118), 118)
	_add_mesh(self, "RanchHouse", _box_mesh(Vector3(13, 5.5, 10)), plaster, ranch + Vector3(0, 2.75, 0))
	_add_mesh(self, "RanchRoof", _box_mesh(Vector3(14, 0.35, 11)), roof, ranch + Vector3(0, 5.65, 0))
	_add_mesh(self, "RanchStable", _box_mesh(Vector3(18, 4.2, 9)), timber, ranch + Vector3(17, 2.1, 3))
	_add_mesh(self, "StableRoof", _box_mesh(Vector3(19, 0.35, 10)), roof, ranch + Vector3(17, 4.35, 3))
	_add_mesh(self, "RanchWaterTrough", _box_mesh(Vector3(3.6, 0.7, 1.1)), metal, ranch + Vector3(-5, 0.4, 8))
	var ranch_model := _instance_glb_asset(self, "res://assets/models/village_house_lod1.glb", "RanchTimberHouse", ranch, Vector3.ONE, 0.0)
	if ranch_model:
		var old_ranch := get_node_or_null("RanchHouse") as MeshInstance3D
		var old_roof := get_node_or_null("RanchRoof") as MeshInstance3D
		if old_ranch: old_ranch.visible = false
		if old_roof: old_roof.visible = false
	for fence_index in range(8):
		_add_mesh(self, "RanchFencePost", _box_mesh(Vector3(0.18, 1.2, 0.18)), timber, ranch + Vector3(-4 + float(fence_index) * 1.2, 0.6, 11))
	_add_label("SUNRISE RANCH & STABLES", ranch + Vector3(0, 7.0, -6), Color(1.0, 0.86, 0.6))

	# Red Rock frontier station with watch tower and a small bunkhouse.
	var canyon := Vector3(182, _terrain_height(182, -132), -132)
	_add_mesh(self, "CanyonBunkhouse", _box_mesh(Vector3(15, 5.0, 10)), timber, canyon + Vector3(0, 2.5, 0))
	_add_mesh(self, "CanyonBunkhouseRoof", _box_mesh(Vector3(16, 0.32, 11)), roof, canyon + Vector3(0, 5.1, 0))
	var adobe_model := _instance_glb_asset(self, "res://assets/models/adobe_house_lod1.glb", "RedRockAdobeHouse", canyon, Vector3.ONE, 0.0)
	if adobe_model:
		var old_bunkhouse := get_node_or_null("CanyonBunkhouse") as MeshInstance3D
		var old_bunkhouse_roof := get_node_or_null("CanyonBunkhouseRoof") as MeshInstance3D
		if old_bunkhouse: old_bunkhouse.visible = false
		if old_bunkhouse_roof: old_bunkhouse_roof.visible = false
	_add_mesh(self, "CanyonWatchTower", _box_mesh(Vector3(3.0, 12, 3.0)), timber, canyon + Vector3(11, 6, 7))
	_add_mesh(self, "CanyonWatchDeck", _box_mesh(Vector3(5.0, 0.3, 5.0)), metal, canyon + Vector3(11, 10, 7))
	_add_mesh(self, "CanyonWatchRoof", _box_mesh(Vector3(5.5, 0.28, 5.5)), roof, canyon + Vector3(11, 12.2, 7))
	_add_label("RED ROCK OUTPOST", canyon + Vector3(0, 7.0, -6), Color(1.0, 0.72, 0.5))

	# Mangrove delta harbour with a timber jetty and fishery hut.
	var delta := Vector3(168, _terrain_height(168, 158), 158)
	_add_mesh(self, "DeltaFisheryHut", _box_mesh(Vector3(10, 4.5, 8)), plaster, delta + Vector3(0, 2.25, 0))
	_add_mesh(self, "DeltaFisheryRoof", _box_mesh(Vector3(11, 0.3, 9)), roof, delta + Vector3(0, 4.65, 0))
	var boathouse_model := _instance_glb_asset(self, "res://assets/models/boathouse_lod1.glb", "DeltaTimberBoathouse", delta, Vector3.ONE, 0.0)
	if boathouse_model:
		var old_fishery := get_node_or_null("DeltaFisheryHut") as MeshInstance3D
		var old_fishery_roof := get_node_or_null("DeltaFisheryRoof") as MeshInstance3D
		if old_fishery: old_fishery.visible = false
		if old_fishery_roof: old_fishery_roof.visible = false
	_add_mesh(self, "DeltaJetty", _box_mesh(Vector3(5, 0.35, 18)), timber, delta + Vector3(0, 0.1, 10))
	for rail_side in [-1.0, 1.0]:
		for post_index in range(5):
			_add_mesh(self, "JettyPost", _cylinder_mesh(0.12, 0.14, 1.1), timber, delta + Vector3(rail_side * 2.35, 0.2, 2 + float(post_index) * 4))
	_add_label("MANGROVE DELTA HARBOUR", delta + Vector3(0, 6.2, -5), Color(0.75, 0.9, 0.82))

func _build_realistic_landmark_vegetation() -> void:
	# These low-LOD African trees add recognizable silhouettes without loading their
	# high-poly source meshes on a mobile device.
	for index in range(3):
		var baobab_positions := [
			Vector2(150, -90),
			Vector2(190, -35),
			Vector2(122, -142)
		]
		var baobab_pos: Vector2 = baobab_positions[index]
		_instance_glb_asset(self, "res://assets/models/baobab_tree_lod2.glb", "AfricanBaobab_" + str(index + 1), Vector3(baobab_pos.x, _terrain_height(baobab_pos.x, baobab_pos.y), baobab_pos.y), Vector3.ONE * 0.82, float(index) * 0.7)
	var acacia_positions := [
		Vector2(74, -83),
		Vector2(142, 37),
		Vector2(196, 88),
		Vector2(112, -18)
	]
	for index in range(acacia_positions.size()):
		var acacia_pos: Vector2 = acacia_positions[index]
		_instance_glb_asset(self, "res://assets/models/umbrella_acacia_lod2.glb", "SavannahAcacia_" + str(index + 1), Vector3(acacia_pos.x, _terrain_height(acacia_pos.x, acacia_pos.y), acacia_pos.y), Vector3.ONE * 0.88, float(index) * 0.9)
	var mangrove_positions := [
		Vector2(143, 143),
		Vector2(190, 145),
		Vector2(145, 190),
		Vector2(198, 188)
	]
	for index in range(mangrove_positions.size()):
		var mangrove_pos: Vector2 = mangrove_positions[index]
		_instance_glb_asset(self, "res://assets/models/mangrove_tree_lod2.glb", "DeltaMangrove_" + str(index + 1), Vector3(mangrove_pos.x, _terrain_height(mangrove_pos.x, mangrove_pos.y), mangrove_pos.y), Vector3.ONE * 0.82, float(index) * 0.75)

func _build_professor_lab() -> void:
	var base := Vector3(-70, _terrain_height(-70, -52), -52)
	var lab_mat := _material("lab_concrete", Color(0.72, 0.76, 0.77))
	var trim := _material("lab_trim", Color(0.12, 0.31, 0.39), 0.28, 0.25)
	var glass := _material("lab_glass", Color(0.12, 0.43, 0.52), 0.16, 0.22)
	_add_mesh(self, "ProfessorResearchLab", _box_mesh(Vector3(28, 12, 23)), lab_mat, base + Vector3(0, 6, 0))
	_add_mesh(self, "LabFlatRoof", _box_mesh(Vector3(30, 1.0, 25)), trim, base + Vector3(0, 12.2, 0))
	_add_mesh(self, "ObservationDome", _sphere_mesh(), glass, base + Vector3(0, 14, -1), Vector3(5.5, 3.8, 5.5))
	for x_offset in [-9.0, 9.0]:
		_add_mesh(self, "LabWindow", _box_mesh(Vector3(4.5, 5.5, 0.2)), glass, base + Vector3(x_offset, 6.5, 11.7))
	_add_mesh(self, "LabDoor", _box_mesh(Vector3(3, 5.6, 0.25)), trim, base + Vector3(0, 2.8, 11.8))
	_add_mesh(self, "Antenna", _cylinder_mesh(0.08, 0.08, 9), trim, base + Vector3(9, 17, -7))
	_add_label("PROFESSOR KATO'S LAB", base + Vector3(0, 17, 13), Color(0.78, 0.95, 1.0))
	_add_humanoid(self, "Professor Kato", base + Vector3(0, 0, 17), Color(0.86, 0.88, 0.86), Color(0.55, 0.34, 0.22), Color(0.65, 0.68, 0.72))
	_add_mesh(self, "LabEquipmentTank", _cylinder_mesh(0.85, 0.85, 3.5), glass, base + Vector3(-19, 1.75, -2))
	_add_mesh(self, "LabPowerUnit", _box_mesh(Vector3(3, 3, 3)), trim, base + Vector3(18, 1.5, -3))
	_add_label("FIELD RESEARCH • WILDLIFE • CLIMATE", base + Vector3(0, 1, 16), Color(0.9, 0.95, 1.0))

func _build_ice_region() -> void:
	var snow_mat := _material("snow", Color(0.84, 0.91, 0.96), 0.82)
	var ice_mat := _material("blue_ice", Color(0.31, 0.7, 0.82), 0.2, 0.18)
	_add_mesh(self, "SnowField", _box_mesh(Vector3(95, 0.5, 62)), snow_mat, Vector3(0, 0.2, -118))
	for i in range(24):
		var x := rng.randf_range(-43, 43)
		var z := rng.randf_range(-145, -90)
		var size := rng.randf_range(1.8, 5.4)
		var shard := _add_mesh(self, "IceShard", _cylinder_mesh(0.05, size * 0.55, size * 2.2), ice_mat, Vector3(x, size * 1.05, z))
		shard.rotation.z = rng.randf_range(-0.2, 0.2)
		shard.rotation.x = rng.randf_range(-0.18, 0.18)
	for i in range(14):
		var x := rng.randf_range(-42, 42)
		var z := rng.randf_range(-145, -90)
		var snowball := _add_mesh(self, "Snowdrift", _sphere_mesh(), snow_mat, Vector3(x, 0.8, z), Vector3(rng.randf_range(2, 5), 0.7, rng.randf_range(2, 4)))
		snowball.rotation.y = rng.randf_range(0, TAU)
	_add_mesh(self, "IceCave", _sphere_mesh(), ice_mat, Vector3(-22, 4, -142), Vector3(9, 5, 7))
	_add_label("FROSTBOUND PEAK", Vector3(0, 6, -87), Color(0.8, 0.95, 1.0))
	_add_humanoid(self, "Ice Ranger", Vector3(12, 0.55, -112), Color(0.18, 0.49, 0.68), Color(0.55, 0.34, 0.22), Color(0.92, 0.95, 0.98))

func _build_vehicles() -> void:
	_build_jeep(Vector3(5.0, _terrain_height(5.0, 56.0), 56.0))
	_build_horse(Vector3(-8.0, _terrain_height(-8.0, 56.0), 56.0))
	_build_plane(Vector3(-18, _terrain_height(-18, -64), -64))
	_build_boat(Vector3(38, -1.0, 26))

func _build_jeep(pos: Vector3) -> void:
	jeep = CharacterBody3D.new()
	jeep.name = "TrailJeep"
	jeep.add_to_group("rideable_transport")
	jeep.set_meta("transport_mode", "jeep")
	jeep.position = pos
	jeep.set_script(load("res://scripts/vehicle_controller.gd"))
	var body_collision := CollisionShape3D.new()
	var body_shape := BoxShape3D.new()
	body_shape.size = Vector3(2.5, 1.2, 4.8)
	body_collision.shape = body_shape
	body_collision.position = Vector3(0, 1.25, 0)
	jeep.add_child(body_collision)
	add_child(jeep)
	var paint := _material("jeep_paint", Color(0.48, 0.30, 0.12), 0.42, 0.12)
	var rubber := _material("tyres", Color(0.035, 0.04, 0.04))
	var glass := _material("vehicle_glass", Color(0.1, 0.3, 0.38), 0.18)
	var trim := _material("jeep_trim", Color(0.13, 0.15, 0.13), 0.58, 0.18)
	_add_mesh(jeep, "Chassis", _box_mesh(Vector3(4.2, 1.0, 6.0)), paint, Vector3(0, 1.3, 0))
	_add_mesh(jeep, "Cabin", _box_mesh(Vector3(3.6, 1.7, 2.8)), paint, Vector3(0, 2.5, -0.5))
	_add_mesh(jeep, "Windscreen", _box_mesh(Vector3(3.1, 1.2, 0.12)), glass, Vector3(0, 2.55, -1.92))
	_add_mesh(jeep, "FrontBumper", _box_mesh(Vector3(4.35, 0.3, 0.28)), trim, Vector3(0, 0.92, -3.05))
	_add_mesh(jeep, "RearBumper", _box_mesh(Vector3(4.35, 0.3, 0.28)), trim, Vector3(0, 0.92, 3.05))
	_add_mesh(jeep, "RoofRack", _box_mesh(Vector3(2.8, 0.12, 2.3)), trim, Vector3(0, 3.42, -0.5))
	for x in [-1.8, 1.8]:
		for z in [-2.0, 2.0]:
			_add_mesh(jeep, "Tyre", _cylinder_mesh(0.75, 0.75, 0.42), rubber, Vector3(x, 0.72, z), Vector3.ONE, Vector3(0, 0, PI * 0.5))
	var jeep_model := _replace_visual_with_glb(jeep, "res://assets/models/pickup_truck_lod1.glb", "ImportedPickupTruck", Vector3.ZERO, Vector3.ONE, PI)
	if jeep_model:
		# The imported truck is roughly 5.3 m long; keep a matching low-cost collision hull.
		body_shape.size = Vector3(2.35, 1.95, 5.45)
		body_collision.position = Vector3(0, 0.98, 0)
		var model_wheels := jeep_model.find_children("*", "Node3D", true, false)
		for wheel in model_wheels:
			if str(wheel.name).to_lower().begins_with("wheel_") and wheel is Node3D:
				jeep.set_meta("imported_wheel_" + str(wheel.name), wheel.get_path())
	jeep.call("refresh_components")
	vehicle_camera = Camera3D.new()
	vehicle_camera.name = "VehicleCamera"
	vehicle_camera.set_script(load("res://scripts/camera_follow.gd"))
	vehicle_camera.set("follow_target", jeep)
	vehicle_camera.set("follow_offset", Vector3(0, 4.1, 9.2))
	vehicle_camera.set("look_height", 1.8)
	vehicle_camera.current = false
	add_child(vehicle_camera)
	_add_label("FIELD JEEP", pos + Vector3(0, 4.0, 0), Color(1, 0.9, 0.7))

func _build_plane(pos: Vector3) -> void:
	var runway := _add_mesh(self, "FrontierAirstrip", _box_mesh(Vector3(25, 0.18, 58)), _material("airstrip_concrete", Color(0.24, 0.25, 0.24), 0.94), pos + Vector3(0, 0.08, 4))
	_add_mesh(self, "AirstripCentreLine", _box_mesh(Vector3(0.28, 0.025, 42)), _material("airstrip_paint", Color(0.86, 0.84, 0.68), 0.82), pos + Vector3(0, 0.19, 4))
	var plane := CharacterBody3D.new()
	plane.name = "SkyFriendGyroPlane"
	plane.add_to_group("rideable_transport")
	plane.set_meta("transport_mode", "plane")
	plane.position = pos
	plane.set_script(load("res://scripts/transport_controller.gd"))
	plane.set("transport_mode", "plane")
	plane.set("max_forward_speed", 22.0)
	plane.set("acceleration", 4.4)
	plane.set("steering_rate", 0.95)
	var plane_collision := CollisionShape3D.new()
	var plane_shape := BoxShape3D.new()
	plane_shape.size = Vector3(5.8, 1.5, 7.2)
	plane_collision.shape = plane_shape
	plane_collision.position.y = 0.75
	plane.add_child(plane_collision)
	add_child(plane)
	var body := _material("plane_body", Color(0.85, 0.73, 0.24), 0.38, 0.18)
	var glass := _material("plane_glass", Color(0.12, 0.4, 0.5), 0.15)
	_add_mesh(plane, "Fuselage", _capsule_mesh(0.48, 7), body, Vector3(0, 1.1, 0), Vector3(1, 1, 0.55), Vector3(PI * 0.5, 0, 0))
	_add_mesh(plane, "LeftWing", _box_mesh(Vector3(12, 0.25, 2.4)), body, Vector3(0, 1.35, 0))
	_add_mesh(plane, "Cockpit", _sphere_mesh(), glass, Vector3(0, 1.75, 1.6), Vector3(1.0, 0.65, 1.1))
	_add_mesh(plane, "Tail", _box_mesh(Vector3(4, 0.2, 1.2)), body, Vector3(0, 1.5, -3.0))
	var rotor := Node3D.new()
	rotor.name = "SpinningPropeller"
	rotor.position = Vector3(0, 1.2, 3.8)
	plane.add_child(rotor)
	propellers.append(rotor)
	_add_mesh(rotor, "PropellerBladeA", _box_mesh(Vector3(0.22, 3.5, 0.25)), _material("propeller", Color(0.08, 0.09, 0.1)), Vector3.ZERO)
	_add_mesh(rotor, "PropellerBladeB", _box_mesh(Vector3(3.5, 0.22, 0.25)), _material("propeller", Color(0.08, 0.09, 0.1)), Vector3.ZERO)
	var aircraft_model := _replace_visual_with_glb(plane, "res://assets/models/light_aircraft_lod1.glb", "ImportedLightAircraft", Vector3.ZERO, Vector3.ONE, PI)
	if aircraft_model:
		plane_shape.size = Vector3(11.3, 1.8, 8.4)
		plane_collision.position.y = 1.25
		var imported_propeller := aircraft_model.find_child("propeller", true, false) as Node3D
		if imported_propeller:
			propellers.append(imported_propeller)

func _build_boat(pos: Vector3) -> void:
	var boat := CharacterBody3D.new()
	boat.name = "RiverRescueBoat"
	boat.add_to_group("rideable_transport")
	boat.set_meta("transport_mode", "boat")
	boat.position = pos
	boat.set_script(load("res://scripts/transport_controller.gd"))
	boat.set("transport_mode", "boat")
	boat.set("surface_height", -1.0)
	boat.set("max_forward_speed", 12.5)
	boat.set("max_reverse_speed", 3.0)
	boat.set("steering_rate", 1.2)
	var hull_collision := CollisionShape3D.new()
	var hull_shape := BoxShape3D.new()
	hull_shape.size = Vector3(3.0, 1.2, 6.8)
	hull_collision.shape = hull_shape
	hull_collision.position.y = 0.15
	boat.add_child(hull_collision)
	add_child(boat)
	var hull_mat := _material("boat_red", Color(0.62, 0.12, 0.075), 0.38, 0.16)
	var deck_mat := _material("boat_deck", Color(0.66, 0.65, 0.54), 0.78)
	var dark_trim := _material("boat_trim", Color(0.075, 0.09, 0.095), 0.54, 0.35)
	var glass := _material("boat_glass", Color(0.11, 0.35, 0.42), 0.16, 0.12)
	_add_mesh(boat, "BoatHull", _capsule_mesh(0.62, 7.2), hull_mat, Vector3(0, 0.22, 0), Vector3(1.7, 0.72, 0.55), Vector3(PI * 0.5, 0, 0))
	_add_mesh(boat, "BoatDeck", _box_mesh(Vector3(2.5, 0.12, 5.8)), deck_mat, Vector3(0, 0.82, 0))
	_add_mesh(boat, "BoatBowNose", _sphere_mesh(), hull_mat, Vector3(0, 0.56, -3.15), Vector3(0.65, 0.38, 0.95))
	_add_mesh(boat, "BoatSeat", _box_mesh(Vector3(2.0, 0.34, 0.72)), dark_trim, Vector3(0, 1.08, 0.25))
	_add_mesh(boat, "BoatConsole", _box_mesh(Vector3(1.05, 0.72, 0.72)), dark_trim, Vector3(0, 1.2, -0.7))
	_add_mesh(boat, "BoatScreen", _box_mesh(Vector3(1.55, 0.72, 0.10)), glass, Vector3(0, 1.63, -1.05))
	_add_mesh(boat, "BoatRubRailLeft", _cylinder_mesh(0.075, 0.075, 6.6), dark_trim, Vector3(-1.32, 0.9, 0), Vector3.ONE, Vector3(PI * 0.5, 0, 0))
	_add_mesh(boat, "BoatRubRailRight", _cylinder_mesh(0.075, 0.075, 6.6), dark_trim, Vector3(1.32, 0.9, 0), Vector3.ONE, Vector3(PI * 0.5, 0, 0))
	_add_mesh(boat, "OutboardMotor", _box_mesh(Vector3(0.72, 1.3, 0.56)), dark_trim, Vector3(0, 0.45, 3.2))
	_add_mesh(boat, "PropellerHub", _cylinder_mesh(0.13, 0.13, 0.3), dark_trim, Vector3(0, -0.12, 3.45), Vector3.ONE, Vector3(PI * 0.5, 0, 0))
	var speedboat_model := _replace_visual_with_glb(boat, "res://assets/models/speedboat_lod1.glb", "ImportedSpeedboat", Vector3(0, 0.15, 0), Vector3.ONE, PI)
	if speedboat_model:
		hull_shape.size = Vector3(2.8, 1.5, 9.0)
		hull_collision.position.y = 0.45
	_add_label("RIVER RESCUE BOAT", pos + Vector3(0, 2.7, 0), Color(0.9, 0.95, 1.0))

func _build_horse(pos: Vector3) -> void:
	var horse := CharacterBody3D.new()
	horse.name = "TrailHorse"
	horse.add_to_group("rideable_transport")
	horse.set_meta("transport_mode", "horse")
	horse.position = pos
	horse.set_script(load("res://scripts/transport_controller.gd"))
	horse.set("transport_mode", "horse")
	horse.set("max_forward_speed", 8.5)
	horse.set("max_reverse_speed", 1.8)
	horse.set("acceleration", 5.8)
	horse.set("steering_rate", 1.5)
	var horse_collision := CollisionShape3D.new()
	var horse_shape := CapsuleShape3D.new()
	horse_shape.radius = 0.58
	horse_shape.height = 2.35
	horse_collision.shape = horse_shape
	horse_collision.position.y = 1.18
	horse.add_child(horse_collision)
	add_child(horse)
	var visual := Node3D.new()
	visual.name = "HorseVisual"
	visual.set_script(load("res://scripts/horse_animation.gd"))
	horse.add_child(visual)
	var coat := _material("horse_coat", Color(0.34, 0.15, 0.075), 0.88)
	var dark_coat := _material("horse_lower_legs", Color(0.12, 0.075, 0.045), 0.92)
	var mane := _material("horse_mane", Color(0.055, 0.038, 0.026), 0.95)
	var saddle := _material("horse_saddle", Color(0.19, 0.105, 0.055), 0.68)
	var saddle_trim := _material("horse_saddle_trim", Color(0.66, 0.48, 0.22), 0.48, 0.14)
	var leather := _material("horse_bridle", Color(0.09, 0.055, 0.035), 0.8)
	_add_mesh(visual, "HorseBarrel", _sphere_mesh(), coat, Vector3(0, 1.42, 0.05), Vector3(0.67, 0.66, 1.08))
	_add_mesh(visual, "HorseChest", _sphere_mesh(), coat, Vector3(0, 1.48, -0.66), Vector3(0.57, 0.72, 0.62))
	var neck := _add_mesh(visual, "HorseNeck", _capsule_mesh(0.3, 1.25), coat, Vector3(0, 1.98, -0.86), Vector3(1.0, 1.0, 0.9), Vector3(-0.48, 0, 0))
	_add_mesh(visual, "HorseHeadBase", _sphere_mesh(), coat, Vector3(0, 2.47, -1.43), Vector3(0.32, 0.42, 0.43))
	var head := Node3D.new()
	head.name = "HorseHead"
	head.position = Vector3(0, 2.45, -1.45)
	visual.add_child(head)
	_add_mesh(head, "Muzzle", _sphere_mesh(), _material("horse_muzzle", Color(0.24, 0.13, 0.09)), Vector3(0, -0.12, -0.31), Vector3(0.24, 0.20, 0.34))
	for side in [-1.0, 1.0]:
		_add_mesh(head, "HorseEye", _sphere_mesh(), _material("horse_eye", Color(0.035, 0.022, 0.018)), Vector3(side * 0.27, 0.06, -0.14), Vector3(0.045, 0.055, 0.045))
		_add_mesh(head, "HorseEar", _capsule_mesh(0.075, 0.34), coat, Vector3(side * 0.15, 0.38, 0.0), Vector3(0.8, 1.0, 0.8), Vector3(-0.18, 0, side * -0.12))
	_add_mesh(visual, "HorseMane", _capsule_mesh(0.105, 0.95), mane, Vector3(0, 2.3, -1.05), Vector3.ONE, Vector3(-0.52, 0, 0))
	var tail := Node3D.new()
	tail.name = "HorseTail"
	tail.position = Vector3(0, 1.55, 1.03)
	visual.add_child(tail)
	_add_mesh(tail, "TailHair", _capsule_mesh(0.10, 0.8), mane, Vector3(0, -0.35, 0.22), Vector3(1.0, 1.1, 0.85), Vector3(0.62, 0, 0))
	# Western saddle, stirrups and bridle are separate parts for later replacement by a rigged GLB.
	_add_mesh(visual, "SaddleBlanket", _box_mesh(Vector3(1.1, 0.12, 1.18)), saddle_trim, Vector3(0, 2.03, 0.06))
	_add_mesh(visual, "SaddleSeat", _sphere_mesh(), saddle, Vector3(0, 2.13, 0.06), Vector3(0.46, 0.20, 0.58))
	_add_mesh(visual, "SaddleHorn", _cylinder_mesh(0.09, 0.12, 0.22), saddle, Vector3(0, 2.32, -0.24))
	for side in [-1.0, 1.0]:
		_add_mesh(visual, "StirrupStrap", _cylinder_mesh(0.025, 0.025, 0.48), leather, Vector3(side * 0.47, 1.82, 0.11))
		_add_mesh(visual, "Stirrup", _box_mesh(Vector3(0.19, 0.24, 0.09)), saddle_trim, Vector3(side * 0.48, 1.54, 0.11))
		_add_mesh(head, "BridleCheekStrap", _cylinder_mesh(0.025, 0.025, 0.72), leather, Vector3(side * 0.24, 0.08, -0.10))
	_add_mesh(head, "NoseBand", _cylinder_mesh(0.028, 0.028, 0.48), leather, Vector3(0, -0.22, -0.28), Vector3.ONE, Vector3(0, 0, PI * 0.5))
	# Four leg pivots keep the horse's motion readable until the rigged model is imported.
	var leg_positions := [Vector3(-0.42, 1.1, -0.62), Vector3(0.42, 1.1, -0.62), Vector3(-0.43, 1.1, 0.72), Vector3(0.43, 1.1, 0.72)]
	for index in range(leg_positions.size()):
		var leg_pivot := Node3D.new()
		leg_pivot.name = "LegPivot" + str(index)
		leg_pivot.position = leg_positions[index]
		visual.add_child(leg_pivot)
		_add_mesh(leg_pivot, "UpperLeg", _capsule_mesh(0.14, 0.66), coat, Vector3(0, -0.24, 0))
		_add_mesh(leg_pivot, "LowerLeg", _capsule_mesh(0.095, 0.58), dark_coat, Vector3(0, -0.68, -0.01))
		_add_mesh(leg_pivot, "Hoof", _box_mesh(Vector3(0.21, 0.15, 0.26)), _material("horse_hoof", Color(0.075, 0.06, 0.05)), Vector3(0, -0.98, -0.07))
	var imported_horse := _instance_glb_asset(visual, "res://assets/models/trail_horse.glb", "ImportedHorseModel", Vector3.ZERO, Vector3.ONE * 1.25, PI)
	if imported_horse:
		_hide_model_meshes_except(visual, imported_horse)
		# Rebuild tack on the imported horse at its native meter scale.
		_add_mesh(visual, "ImportedSaddleBlanket", _box_mesh(Vector3(0.92, 0.10, 1.0)), saddle_trim, Vector3(0, 1.20, 0.02))
		_add_mesh(visual, "ImportedSaddleSeat", _sphere_mesh(), saddle, Vector3(0, 1.31, 0.02), Vector3(0.40, 0.16, 0.52))
		_add_mesh(visual, "ImportedSaddleHorn", _cylinder_mesh(0.075, 0.09, 0.17), saddle, Vector3(0, 1.47, -0.20))
		for side in [-1.0, 1.0]:
			_add_mesh(visual, "ImportedStirrupStrap", _cylinder_mesh(0.02, 0.02, 0.40), leather, Vector3(side * 0.42, 1.06, 0.10))
			_add_mesh(visual, "ImportedStirrup", _box_mesh(Vector3(0.17, 0.20, 0.08)), saddle_trim, Vector3(side * 0.43, 0.84, 0.10))
	_add_label("TRAIL HORSE", pos + Vector3(0, 3.1, 0), Color(0.96, 0.84, 0.61))

func _build_animals() -> void:
	_add_elephant(Vector3(-18, _terrain_height(-18, 12), 12))
	_add_giraffe(Vector3(90, _terrain_height(90, -55), -55))
	_add_zebra(Vector3(108, _terrain_height(108, -48), -48))
	_add_lion(Vector3(122, _terrain_height(122, -76), -76))
	_add_bird(Vector3(-42, _terrain_height(-42, 18) + 4.0, 18))
	_add_bird(Vector3(25, _terrain_height(25, -20) + 6.0, -20))
	_add_buffalo(Vector3(100, _terrain_height(100, -88), -88))
	_add_hippo(Vector3(48, -1.0, 42))
	_add_crocodile(Vector3(45, -1.0, -24))
	_add_monkey(Vector3(-55, _terrain_height(-55, 52), 52))
	_add_arctic_fox(Vector3(-35, _terrain_height(-35, -120), -120))
	# Imported CC0 animals supplement the original African wildlife roster.
	_add_imported_wildlife("CanopyRoeDeer", "res://assets/models/roe_deer_lod1.glb", Vector3(-82, _terrain_height(-82, 52), 52), Vector3.ONE)
	_add_imported_wildlife("FrontierRedFox", "res://assets/models/red_fox_lod1.glb", Vector3(-48, _terrain_height(-48, -104), -104), Vector3.ONE)
	_add_imported_wildlife("RanchSheep", "res://assets/models/sheep_lod1.glb", Vector3(-146, _terrain_height(-146, 132), 132), Vector3.ONE)

func _new_animal(name: String, pos: Vector3) -> Node3D:
	var animal := Node3D.new()
	animal.name = name
	animal.position = pos
	if name == "SavannahLion" or name == "RiverCrocodile":
		animal.add_to_group("dangerous_actors")
	var visual := Node3D.new()
	visual.name = "VisualRoot"
	visual.set_script(load("res://scripts/animal_animation.gd"))
	animal.add_child(visual)
	animal.set_script(load("res://scripts/wildlife_controller.gd"))
	add_child(animal)
	return visual

func _add_elephant(pos: Vector3) -> void:
	if _add_imported_wildlife("AfricanElephant", "res://assets/models/african_elephant.glb", pos, Vector3.ONE * 1.35):
		return
	var visual := _new_animal("AfricanElephant", pos)
	var grey := _material("elephant_skin", Color(0.34, 0.37, 0.36))
	_add_mesh(visual, "Body", _sphere_mesh(), grey, Vector3(0, 1.5, 0), Vector3(1.9, 1.25, 2.2))
	_add_mesh(visual, "Head", _sphere_mesh(), grey, Vector3(0, 2.2, 1.65), Vector3(0.95, 0.9, 0.9))
	_add_mesh(visual, "Trunk", _cylinder_mesh(0.2, 0.32, 1.5), grey, Vector3(0, 1.25, 2.45), Vector3.ONE, Vector3(0.25, 0, 0))
	for x in [-1.15, 1.15]:
		for z in [-1.3, 1.25]:
			_add_mesh(visual, "Leg", _cylinder_mesh(0.36, 0.42, 1.35), grey, Vector3(x, 0.65, z))
	_add_mesh(visual, "EarLeft", _sphere_mesh(), grey, Vector3(-0.9, 2.5, 1.55), Vector3(0.75, 0.62, 0.16))
	_add_mesh(visual, "EarRight", _sphere_mesh(), grey, Vector3(0.9, 2.5, 1.55), Vector3(0.75, 0.62, 0.16))

func _add_giraffe(pos: Vector3) -> void:
	if _add_imported_wildlife("Giraffe", "res://assets/models/giraffe.glb", pos, Vector3.ONE * 2.2):
		return
	var visual := _new_animal("Giraffe", pos)
	var coat := _material("giraffe_coat", Color(0.82, 0.61, 0.27))
	var spots := _material("giraffe_spots", Color(0.35, 0.18, 0.08))
	_add_mesh(visual, "Body", _sphere_mesh(), coat, Vector3(0, 1.6, 0), Vector3(1.0, 0.85, 1.9))
	_add_mesh(visual, "Neck", _cylinder_mesh(0.42, 0.62, 3.2), coat, Vector3(0, 3.1, 1.15), Vector3.ONE, Vector3(-0.15, 0, 0))
	_add_mesh(visual, "Head", _sphere_mesh(), coat, Vector3(0, 4.85, 1.35), Vector3(0.55, 0.55, 0.82))
	for x in [-0.55, 0.55]:
		for z in [-1.1, 0.0, 0.9]:
			_add_mesh(visual, "CoatSpot", _sphere_mesh(), spots, Vector3(x, 1.9, z), Vector3(0.24, 0.22, 0.25))
	for x in [-0.65, 0.65]:
		for z in [-1.25, 1.25]:
			_add_mesh(visual, "LongLeg", _cylinder_mesh(0.13, 0.17, 1.55), coat, Vector3(x, 0.75, z))
	_add_mesh(visual, "OssiconeLeft", _cylinder_mesh(0.07, 0.1, 0.55), spots, Vector3(-0.28, 5.45, 1.25))
	_add_mesh(visual, "OssiconeRight", _cylinder_mesh(0.07, 0.1, 0.55), spots, Vector3(0.28, 5.45, 1.25))

func _add_zebra(pos: Vector3) -> void:
	if _add_imported_wildlife("PlainsZebra", "res://assets/models/zebra.glb", pos, Vector3.ONE * 1.35):
		return
	var visual := _new_animal("PlainsZebra", pos)
	var white := _material("zebra_white", Color(0.89, 0.9, 0.84))
	var black := _material("zebra_black", Color(0.08, 0.09, 0.09))
	_add_mesh(visual, "Body", _sphere_mesh(), white, Vector3(0, 1.45, 0), Vector3(0.9, 0.85, 1.65))
	_add_mesh(visual, "Neck", _capsule_mesh(0.35, 1.2), white, Vector3(0, 2.1, 1.15), Vector3.ONE, Vector3(-0.4, 0, 0))
	_add_mesh(visual, "Head", _sphere_mesh(), white, Vector3(0, 2.8, 1.55), Vector3(0.45, 0.48, 0.66))
	for i in range(7):
		var z := -1.15 + float(i) * 0.38
		_add_mesh(visual, "Stripe", _box_mesh(Vector3(0.08, 1.25, 0.12)), black, Vector3(-0.82, 1.5, z), Vector3.ONE, Vector3(0, 0, -0.22))
		_add_mesh(visual, "Stripe", _box_mesh(Vector3(0.08, 1.25, 0.12)), black, Vector3(0.82, 1.5, z), Vector3.ONE, Vector3(0, 0, 0.22))
	for x in [-0.62, 0.62]:
		for z in [-1.0, 1.0]:
			_add_mesh(visual, "Leg", _cylinder_mesh(0.12, 0.15, 1.2), black, Vector3(x, 0.6, z))

func _add_lion(pos: Vector3) -> void:
	if _add_imported_wildlife("SavannahLion", "res://assets/models/african_lion.glb", pos, Vector3.ONE * 1.25):
		return
	var visual := _new_animal("SavannahLion", pos)
	var tan := _material("lion_tan", Color(0.69, 0.48, 0.25))
	var mane := _material("lion_mane", Color(0.36, 0.19, 0.09))
	_add_mesh(visual, "Body", _sphere_mesh(), tan, Vector3(0, 1.25, 0), Vector3(1.0, 0.85, 1.65))
	_add_mesh(visual, "Mane", _sphere_mesh(), mane, Vector3(0, 2.1, 1.2), Vector3(1.0, 1.0, 0.92))
	_add_mesh(visual, "Face", _sphere_mesh(), tan, Vector3(0, 2.1, 1.9), Vector3(0.56, 0.55, 0.6))
	for x in [-0.6, 0.6]:
		for z in [-1.0, 1.0]:
			_add_mesh(visual, "Leg", _cylinder_mesh(0.15, 0.2, 1.0), tan, Vector3(x, 0.5, z))


func _add_buffalo(pos: Vector3) -> void:
	if _add_imported_wildlife("AfricanBuffalo", "res://assets/models/cape_buffalo.glb", pos, Vector3.ONE * 1.25):
		return
	var visual := _new_animal("AfricanBuffalo", pos)
	var coat := _material("buffalo_coat", Color(0.19, 0.16, 0.12))
	var horn := _material("buffalo_horn", Color(0.67, 0.61, 0.48))
	_add_mesh(visual, "Body", _sphere_mesh(), coat, Vector3(0, 1.35, 0), Vector3(1.25, 1.0, 1.7))
	_add_mesh(visual, "Head", _sphere_mesh(), coat, Vector3(0, 2.05, 1.35), Vector3(0.65, 0.72, 0.72))
	for side in [-1.0, 1.0]:
		_add_mesh(visual, "Horn", _cylinder_mesh(0.05, 0.2, 0.9), horn, Vector3(side * 0.62, 2.55, 1.2), Vector3.ONE, Vector3(0, 0, side * -0.65))
		_add_mesh(visual, "Leg", _cylinder_mesh(0.15, 0.2, 1.1), coat, Vector3(side * 0.78, 0.55, 1.0))
		_add_mesh(visual, "Leg", _cylinder_mesh(0.15, 0.2, 1.1), coat, Vector3(side * 0.78, 0.55, -1.0))

func _add_hippo(pos: Vector3) -> void:
	if _add_imported_wildlife("RiverHippo", "res://assets/models/hippopotamus.glb", pos, Vector3.ONE * 1.4):
		return
	var visual := _new_animal("RiverHippo", pos)
	var hide := _material("hippo_hide", Color(0.39, 0.34, 0.36))
	_add_mesh(visual, "Body", _sphere_mesh(), hide, Vector3(0, 1.0, 0), Vector3(1.35, 0.9, 1.7))
	_add_mesh(visual, "Head", _sphere_mesh(), hide, Vector3(0, 1.25, 1.35), Vector3(0.95, 0.75, 0.85))
	_add_mesh(visual, "Snout", _sphere_mesh(), hide, Vector3(0, 0.95, 2.0), Vector3(0.72, 0.45, 0.5))
	for side in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_add_mesh(visual, "Leg", _cylinder_mesh(0.25, 0.3, 0.72), hide, Vector3(side * 0.85, 0.36, z))

func _add_crocodile(pos: Vector3) -> void:
	if _add_imported_wildlife("RiverCrocodile", "res://assets/models/crocodile.glb", pos, Vector3.ONE * 2.0):
		return
	var visual := _new_animal("RiverCrocodile", pos)
	var scales := _material("crocodile_scales", Color(0.18, 0.27, 0.16))
	_add_mesh(visual, "Body", _sphere_mesh(), scales, Vector3(0, 0.55, 0), Vector3(0.68, 0.48, 2.1))
	_add_mesh(visual, "Head", _sphere_mesh(), scales, Vector3(0, 0.55, 1.9), Vector3(0.58, 0.38, 0.88))
	_add_mesh(visual, "Tail", _cylinder_mesh(0.04, 0.36, 2.2), scales, Vector3(0, 0.48, -2.0), Vector3.ONE, Vector3(PI * 0.5, 0, 0))
	for side in [-1.0, 1.0]:
		for z in [-1.1, 1.1]:
			_add_mesh(visual, "Leg", _cylinder_mesh(0.1, 0.15, 0.48), scales, Vector3(side * 0.58, 0.28, z), Vector3.ONE, Vector3(0, 0, side * 0.45))

func _add_monkey(pos: Vector3) -> void:
	if _add_imported_wildlife("ForestMonkey", "res://assets/models/monkey.glb", pos, Vector3.ONE * 0.82):
		return
	var visual := _new_animal("ForestMonkey", pos)
	var fur := _material("monkey_fur", Color(0.36, 0.22, 0.13))
	var face := _material("monkey_face", Color(0.57, 0.37, 0.25))
	_add_mesh(visual, "Body", _sphere_mesh(), fur, Vector3(0, 1.15, 0), Vector3(0.65, 0.82, 0.55))
	_add_mesh(visual, "Head", _sphere_mesh(), fur, Vector3(0, 2.0, 0.15), Vector3(0.54, 0.55, 0.5))
	_add_mesh(visual, "Face", _sphere_mesh(), face, Vector3(0, 1.95, 0.58), Vector3(0.36, 0.34, 0.12))
	_add_mesh(visual, "Tail", _cylinder_mesh(0.08, 0.1, 1.7), fur, Vector3(0, 1.0, -0.8), Vector3.ONE, Vector3(0.55, 0, 0))
	for side in [-1.0, 1.0]:
		_add_mesh(visual, "Arm", _capsule_mesh(0.12, 0.75), fur, Vector3(side * 0.62, 1.15, 0.05), Vector3.ONE, Vector3(0, 0, side * 0.45))
		_add_mesh(visual, "Leg", _capsule_mesh(0.14, 0.75), fur, Vector3(side * 0.3, 0.45, 0))

func _add_arctic_fox(pos: Vector3) -> void:
	var visual := _new_animal("ArcticFox", pos)
	var fur := _material("arctic_fox_fur", Color(0.91, 0.94, 0.96))
	var dark := _material("arctic_fox_ear", Color(0.35, 0.39, 0.42))
	_add_mesh(visual, "Body", _sphere_mesh(), fur, Vector3(0, 0.75, 0), Vector3(0.62, 0.48, 1.05))
	_add_mesh(visual, "Head", _sphere_mesh(), fur, Vector3(0, 1.18, 0.85), Vector3(0.45, 0.42, 0.5))
	_add_mesh(visual, "Nose", _sphere_mesh(), dark, Vector3(0, 1.08, 1.3), Vector3(0.1, 0.1, 0.12))
	for side in [-1.0, 1.0]:
		_add_mesh(visual, "Ear", _cylinder_mesh(0.02, 0.16, 0.42), dark, Vector3(side * 0.28, 1.65, 0.78))
		_add_mesh(visual, "Leg", _cylinder_mesh(0.1, 0.13, 0.58), fur, Vector3(side * 0.38, 0.32, 0.55))
		_add_mesh(visual, "Leg", _cylinder_mesh(0.1, 0.13, 0.58), fur, Vector3(side * 0.38, 0.32, -0.55))

func _add_bird(pos: Vector3) -> void:
	var bird := Node3D.new()
	bird.name = "ForestBird"
	bird.position = pos
	bird.set_script(load("res://scripts/wildlife_controller.gd"))
	add_child(bird)
	var plumage := _material("bird_plumage", Color(0.17, 0.36, 0.29))
	_add_mesh(bird, "Body", _sphere_mesh(), plumage, Vector3.ZERO, Vector3(0.38, 0.3, 0.62))
	var wing_left := _add_mesh(bird, "WingLeft", _sphere_mesh(), _material("bird_wing", Color(0.11, 0.22, 0.18)), Vector3(-0.42, 0.05, 0), Vector3(0.55, 0.09, 0.32))
	var wing_right := _add_mesh(bird, "WingRight", _sphere_mesh(), _material("bird_wing", Color(0.11, 0.22, 0.18)), Vector3(0.42, 0.05, 0), Vector3(0.55, 0.09, 0.32))
	wing_left.add_to_group("bird_wings")
	wing_right.add_to_group("bird_wings")
	_add_mesh(bird, "Beak", _cylinder_mesh(0.02, 0.12, 0.3), _material("beak", Color(0.9, 0.58, 0.1)), Vector3(0, -0.02, 0.6), Vector3.ONE, Vector3(PI * 0.5, 0, 0))

func _build_friendly_characters() -> void:
	_add_humanoid(self, "Amani - Player Companion", Vector3(5, _terrain_height(5, 38), 38), Color(0.9, 0.39, 0.12), Color(0.48, 0.29, 0.2), Color(0.18, 0.22, 0.2))
	_add_humanoid(self, "Kito - Mechanic", Vector3(-8, _terrain_height(-8, 38), 38), Color(0.08, 0.42, 0.45), Color(0.4, 0.24, 0.17), Color(0.2, 0.2, 0.19))
	_add_humanoid(self, "Nia - Naturalist", Vector3(12, _terrain_height(12, 44), 44), Color(0.37, 0.2, 0.58), Color(0.55, 0.35, 0.23), Color(0.12, 0.13, 0.12))
	_add_humanoid(self, "Zuri - Sky Pilot", Vector3(-20, _terrain_height(-20, -70), -70), Color(0.12, 0.35, 0.76), Color(0.56, 0.34, 0.22), Color(0.93, 0.7, 0.13))
	_add_label("EXPLORER CAMP", Vector3(0, 5, 50), Color(1, 0.88, 0.56))

func _add_humanoid(parent: Node3D, character_name: String, pos: Vector3, outfit: Color, skin: Color, accent: Color) -> Node3D:
	var actor := Node3D.new()
	actor.name = character_name
	actor.position = pos
	var model_path := "res://assets/models/casual_walker_lod1.glb"
	if character_name.contains("Nia") or character_name.contains("Zuri"):
		model_path = "res://assets/models/hiker_lod1.glb"
	elif character_name.contains("Kito") or character_name.contains("Professor"):
		model_path = "res://assets/models/road_worker_lod1.glb"
	if not ResourceLoader.exists(model_path):
		actor.set_script(load("res://scripts/humanoid_animation.gd"))
	parent.add_child(actor)

	var imported_model := _instance_glb_asset(actor, model_path, "ImportedHumanCharacter")
	if imported_model:
		_play_imported_idle(imported_model)
		_add_label(character_name, pos + Vector3(0, 2.25, 0), Color(1, 0.95, 0.75))
		return actor

	# Procedural fallback remains available for editor sessions before the asset fetch step.
	var body_mat := _material("outfit_" + character_name, outfit)
	var skin_mat := _material("skin_" + character_name, skin)
	var accent_mat := _material("accent_" + character_name, accent)
	_add_mesh(actor, "Torso", _capsule_mesh(0.42, 1.05), body_mat, Vector3(0, 1.28, 0))
	_add_mesh(actor, "Head", _sphere_mesh(), skin_mat, Vector3(0, 2.25, 0), Vector3(0.38, 0.45, 0.36))
	_add_mesh(actor, "HairOrHelmet", _sphere_mesh(), accent_mat, Vector3(0, 2.5, -0.04), Vector3(0.4, 0.2, 0.38))
	for side in [-1.0, 1.0]:
		_add_mesh(actor, "Arm", _capsule_mesh(0.14, 0.78), body_mat, Vector3(side * 0.55, 1.35, 0), Vector3.ONE, Vector3(0, 0, side * -0.18))
		_add_mesh(actor, "Hand", _sphere_mesh(), skin_mat, Vector3(side * 0.59, 0.92, 0.04), Vector3(0.15, 0.14, 0.15))
		_add_mesh(actor, "Leg", _capsule_mesh(0.17, 0.78), accent_mat, Vector3(side * 0.23, 0.48, 0))
	_add_label(character_name, pos + Vector3(0, 3.1, 0), Color(1, 0.95, 0.75))
	return actor

func _build_opponents() -> void:
	for pos in [
		Vector3(-38, _terrain_height(-38, -20), -20),
		Vector3(-28, _terrain_height(-28, -34), -34),
		Vector3(20, _terrain_height(20, -42), -42),
		Vector3(-178, _terrain_height(-178, 174), 174),
		Vector3(184, _terrain_height(184, -130), -130),
		Vector3(158, _terrain_height(158, 160), 160),
		Vector3(4, _terrain_height(4, -202), -202),
		Vector3(-202, _terrain_height(-202, -32), -32),
		Vector3(209, _terrain_height(209, 44), 44)
	]:
		var bot := Node3D.new()
		bot.name = "RogueSurveyor"
		bot.set_meta("combat_archetype", "Surveyor")
		bot.add_to_group("dangerous_actors")
		bot.add_to_group("combat_hostiles")
		bot.set_meta("combat_health", 100.0)
		bot.position = pos
		bot.set_script(load("res://scripts/wildlife_controller.gd"))
		add_child(bot)
		var red := _material("opponent_red", Color(0.35, 0.08, 0.06), 0.35, 0.3)
		var metal := _material("opponent_metal", Color(0.14, 0.17, 0.18), 0.32, 0.58)
		_add_mesh(bot, "RobotBody", _box_mesh(Vector3(1.1, 1.45, 0.72)), metal, Vector3(0, 1.25, 0))
		_add_mesh(bot, "RobotHead", _box_mesh(Vector3(0.9, 0.72, 0.8)), red, Vector3(0, 2.35, 0.08))
		_add_mesh(bot, "EyeLeft", _sphere_mesh(), _material("robot_eye", Color(1, 0.08, 0.025), 0.2, 0.2), Vector3(-0.22, 2.4, 0.5), Vector3(0.12, 0.12, 0.05))
		_add_mesh(bot, "EyeRight", _sphere_mesh(), _material("robot_eye", Color(1, 0.08, 0.025), 0.2, 0.2), Vector3(0.22, 2.4, 0.5), Vector3(0.12, 0.12, 0.05))
		for side in [-1.0, 1.0]:
			_add_mesh(bot, "RobotArm", _cylinder_mesh(0.12, 0.16, 1.0), metal, Vector3(side * 0.72, 1.35, 0))
			_add_mesh(bot, "RobotLeg", _cylinder_mesh(0.16, 0.2, 0.9), red, Vector3(side * 0.3, 0.45, 0))
	_add_label("ROGUE SURVEYOR PATROL", Vector3(-26, 5, -15), Color(1.0, 0.55, 0.42))

func _make_field_interactable(item_id: String, title: String, pos: Vector3, kind: String, payout: int, inventory_key := "", amount := 1) -> void:
	if kind == "site" and GameState.discovered_sites.has(item_id):
		return
	if kind == "item" and GameState.collected_items.has(item_id):
		return
	var root := Node3D.new()
	root.name = "Field_" + item_id
	root.position = pos + Vector3(0.0, 1.15, 0.0)
	root.set_meta("item_id", item_id)
	root.set_meta("title", title)
	root.set_meta("kind", kind)
	root.set_meta("payout", payout)
	root.set_meta("inventory_key", inventory_key)
	root.set_meta("amount", amount)
	root.add_to_group("field_interactables")
	add_child(root)
	var marker := Node3D.new()
	marker.name = "RotatingMarker"
	marker.add_to_group("field_markers")
	root.add_child(marker)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.1, 0.75, 0.85) if kind == "item" else Color(1.0, 0.72, 0.2)
	glow.emission_enabled = true
	glow.emission = glow.albedo_color
	glow.emission_energy_multiplier = 1.35
	glow.roughness = 0.28
	_add_mesh(marker, "BeaconRing", _cylinder_mesh(0.72, 0.72, 0.08), glow, Vector3(0, 0.0, 0), Vector3(1.0, 1.0, 1.0))
	_add_mesh(marker, "BeaconCore", _sphere_mesh(), glow, Vector3(0, 0.82, 0), Vector3(0.24, 0.24, 0.24))
	var label := Label3D.new()
	label.text = title
	label.position = Vector3(0, 1.45, 0)
	label.font_size = 30
	label.pixel_size = 0.006
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.92, 0.68)
	root.add_child(label)

func _build_interactables() -> void:
	_make_field_interactable("trailhead_camp", "EXPEDITION TRAILHEAD", Vector3(0, _terrain_height(0, 44), 44), "site", 15)
	_make_field_interactable("professor_kato_lab", "PROFESSOR KATO'S LAB", Vector3(-70, _terrain_height(-70, -52), -52), "site", 20)
	_make_field_interactable("river_waterfall", "THE GREAT WATERFALL", Vector3(38, -1.0, -120), "site", 20)
	_make_field_interactable("wildverse_town", "WILDVERSE TOWN", Vector3(96, _terrain_height(96, 25), 25), "site", 15)
	_make_field_interactable("frostbound_peak", "FROSTBOUND PEAK", Vector3(0, 0.4, -106), "site", 25)
	_make_field_interactable("bee_grove", "THE BEEKEEPER'S GROVE", Vector3(-92, _terrain_height(-92, 8), 8), "site", 15)
	_make_field_interactable("savannah_habitat", "SAVANNAH WILDLIFE HABITAT", Vector3(105, _terrain_height(105, -62), -62), "site", 20)
	_make_field_interactable("blue_crystal", "BLUE CRYSTAL SAMPLE", Vector3(-16, _terrain_height(-16, -84), -84), "item", 5, "Crystal fragments")
	_make_field_interactable("rare_feather", "RARE BIRD FEATHER", Vector3(20, _terrain_height(20, 14), 14), "item", 5, "Rare feathers")
	_make_field_interactable("medicinal_flower", "MEDICINAL FLOWER", Vector3(-40, _terrain_height(-40, 70), 70), "item", 5, "Medicinal flowers")
	_make_field_interactable("lab_sample", "LAB RESEARCH SAMPLE", Vector3(-58, _terrain_height(-58, -52), -52), "item", 8, "Research samples")
	_make_field_interactable("medkit_camp", "FIRST AID KIT", Vector3(8, _terrain_height(8, 48), 48), "item", 3, "Medkits")
	_make_field_interactable("medkit_lab", "FIRST AID KIT", Vector3(-58, _terrain_height(-58, -43), -43), "item", 3, "Medkits")
	_make_field_interactable("medkit_town", "FIRST AID KIT", Vector3(101, _terrain_height(101, 35), 35), "item", 3, "Medkits")
	_make_field_interactable("arrow_bundle_camp", "ARROW BUNDLE", Vector3(1, _terrain_height(1, 53), 53), "item", 4, "Arrows", 8)
	_make_field_interactable("stun_cells_camp", "STUN RIFLE CELL CRATE", Vector3(-2, _terrain_height(-2, 53), 53), "item", 4, "Stun Rifle Cells", 12)
	_make_field_interactable("frontier_supply_trader", "TOWN TRADER — OPEN MARKET", Vector3(112, _terrain_height(112, 53), 53), "trade", 0)
	_make_field_interactable("mira_picnic_social", "MIRA — CONVERSATION & PICNIC", Vector3(120, _terrain_height(120, 46), 46), "social", 0)
	_make_field_interactable("sunrise_ranch", "SUNRISE RANCH & STABLES", Vector3(-166, _terrain_height(-166, 118), 118), "site", 25)
	_make_field_interactable("red_rock_outpost", "RED ROCK OUTPOST", Vector3(182, _terrain_height(182, -132), -132), "site", 25)
	_make_field_interactable("mangrove_harbour", "MANGROVE DELTA HARBOUR", Vector3(168, _terrain_height(168, 158), 158), "site", 25)
	_make_field_interactable("cloudridge_observatory", "CLOUDRIDGE OBSERVATORY", Vector3(4, _terrain_height(4, -204), -204), "site", 30)
	_make_field_interactable("old_mining_camp", "OLD MINING CAMP", Vector3(-205, _terrain_height(-205, -35), -35), "site", 25)
	_make_field_interactable("windmill_highlands", "WINDMILL HIGHLANDS", Vector3(-178, _terrain_height(-178, 174), 174), "site", 25)
	_make_field_interactable("red_rock_canyon", "RED ROCK CANYON", Vector3(205, _terrain_height(205, -100), -100), "site", 30)
	_make_field_interactable("lost_temple", "THE LOST TEMPLE", Vector3(16, _terrain_height(16, -177), -177), "site", 30)
	_make_field_interactable("cave_entrance", "ECHO CAVE ENTRANCE", Vector3(-132, _terrain_height(-132, -154), -154), "site", 25)
	_make_field_interactable("canopy_bridge", "CANOPY BRIDGE", Vector3(-200, _terrain_height(-200, 28), 28), "site", 25)
	_make_field_interactable("wildlife_rehab", "WILDLIFE REHABILITATION CENTRE", Vector3(116, _terrain_height(116, -202), -202), "site", 30)
	_make_field_interactable("eastern_coast_dock", "EASTERN COAST DOCK", Vector3(214, _terrain_height(214, 46), 46), "site", 25)
	_make_field_interactable("delta_research_station", "DELTA RESEARCH STATION", Vector3(156, _terrain_height(156, 178), 178), "site", 25)

func _refresh_nearby_interactable() -> void:
	if not is_instance_valid(player) or not is_instance_valid(message_label):
		return
	var closest: Node3D
	var closest_distance := 6.0
	for candidate in get_tree().get_nodes_in_group("field_interactables"):
		if not is_instance_valid(candidate):
			continue
		var distance := player.global_position.distance_to(candidate.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest = candidate
	if closest != interaction_target:
		interaction_target = closest
		if is_instance_valid(interaction_target):
			message_label.text = "NEARBY: " + str(interaction_target.get_meta("title")) + "  |  TAP INTERACT"
		else:
			message_label.text = "Explore the Wildverse. Find your own path."

func _interact() -> void:
	if not is_instance_valid(interaction_target):
		message_label.text = "Move closer to a glowing field marker to interact."
		return
	var item_id := str(interaction_target.get_meta("item_id"))
	var title := str(interaction_target.get_meta("title"))
	var kind := str(interaction_target.get_meta("kind"))
	var payout := int(interaction_target.get_meta("payout"))
	var success := false
	if kind == "trade":
		GameState.return_scene_path = "res://scenes/world_3d.tscn"
		get_tree().change_scene_to_file("res://scenes/frontier_store.tscn")
		return
	if kind == "social":
		var npc_id := "mira"
		var relationship_points := 1
		if GameState.consume_inventory("Picnic baskets"):
			relationship_points = 3
			message_label.text = "YOU SHARED A PICNIC WITH MIRA. FRIENDSHIP GROWS."
		else:
			message_label.text = "YOU HAD A FRIENDLY CONVERSATION WITH MIRA. BRING A PICNIC BASKET NEXT TIME."
		var previous_relationship := GameState.get_relationship_progress(npc_id)
		var total_relationship := GameState.add_relationship_progress(npc_id, relationship_points)
		if previous_relationship < 5 and total_relationship >= 5:
			message_label.text = "MIRA ACCEPTED A PICNIC DATE. YOU SPENT A PEACEFUL AFTERNOON TOGETHER."
		elif total_relationship >= 5:
			message_label.text = "YOU SPENT MORE TIME WITH MIRA IN TOWN."
		message_label.text += "  RELATIONSHIP: " + str(mini(total_relationship, 10)) + "/10."
		_update_wallet()
		return
	if kind == "site":
		success = GameState.discover_site(item_id, title, payout)
		message_label.text = "DISCOVERY LOGGED: " + title + "  +" + str(payout) + " CR" if success else "THIS LOCATION IS ALREADY IN YOUR FIELD JOURNAL."
	else:
		var inventory_key := str(interaction_target.get_meta("inventory_key"))
		var item_amount := int(interaction_target.get_meta("amount", 1))
		success = GameState.collect_field_item(item_id, title, inventory_key, payout, item_amount)
		message_label.text = "RESEARCH ITEM COLLECTED: " + title + "  +" + str(payout) + " CR" if success else "YOU HAVE ALREADY COLLECTED THIS ITEM."
		if success and inventory_key == "Arrows":
			message_label.text = "ARROW BUNDLE COLLECTED: +" + str(item_amount) + " ARROWS."
		elif success and inventory_key == "Stun Rifle Cells":
			message_label.text = "STUN RIFLE CELLS COLLECTED: +" + str(item_amount) + "."
	if success:
		if kind == "item" and str(interaction_target.get_meta("inventory_key")) == "Medkits":
			message_label.text = "FIRST AID KIT ADDED TO INVENTORY. USE IT TO RESTORE 35% HEALTH."
		interaction_target.queue_free()
		interaction_target = null
	_update_wallet()

func _cycle_weapon() -> void:
	if not is_instance_valid(combat_controller):
		message_label.text = "PROTECTION EQUIPMENT NOT AVAILABLE."
		return
	message_label.text = str(combat_controller.call("cycle_weapon"))

func _attack() -> void:
	if driving_vehicle:
		message_label.text = "EXIT YOUR TRANSPORT BEFORE USING PROTECTION EQUIPMENT."
		return
	if not is_instance_valid(combat_controller):
		message_label.text = "PROTECTION EQUIPMENT NOT AVAILABLE."
		return
	message_label.text = str(combat_controller.call("attack"))

func damage_hostile(target: Node3D, amount: float) -> void:
	if not is_instance_valid(target) or not target.is_in_group("combat_hostiles"):
		return
	var remaining_health := maxf(0.0, float(target.get_meta("combat_health", 100.0)) - maxf(0.0, amount))
	target.set_meta("combat_health", remaining_health)
	if remaining_health <= 0.0:
		target.remove_from_group("combat_hostiles")
		target.remove_from_group("dangerous_actors")
		GameState.award_credits(10)
		GameState.record_hostile_disabled()
		message_label.text = "ROGUE SURVEYOR DISABLED — +10 CR. BADGE PROGRESS UPDATED."
		target.queue_free()
	else:
		message_label.text = "ROGUE SURVEYOR HIT — ARMOUR: " + str(roundi(remaining_health)) + "%."

func _use_medkit() -> void:
	if GameState.player_health >= 100.0:
		message_label.text = "YOUR HEALTH IS ALREADY FULL."
		return
	if not GameState.consume_inventory("Medkits"):
		message_label.text = "NO FIRST AID KIT AVAILABLE. SEARCH THE WORLD FOR BLUE MEDKIT MARKERS."
		return
	GameState.heal_player(35.0)
	if health_label:
		health_label.text = "HEALTH: " + str(roundi(GameState.player_health)) + "%"
	message_label.text = "FIRST AID USED. HEALTH RESTORED."

func _toggle_vehicle() -> void:
	if not is_instance_valid(player):
		return
	if driving_vehicle:
		_exit_transport()
		return
	var nearest: CharacterBody3D
	var nearest_distance := 11.0
	for candidate in get_tree().get_nodes_in_group("rideable_transport"):
		if not is_instance_valid(candidate) or not candidate is CharacterBody3D:
			continue
		var distance := player.global_position.distance_to(candidate.global_position)
		if distance < nearest_distance:
			nearest = candidate as CharacterBody3D
			nearest_distance = distance
	if not is_instance_valid(nearest):
		message_label.text = "MOVE CLOSER TO A HORSE, JEEP, BOAT OR PLANE TO BOARD."
		return
	current_transport = nearest
	current_transport_mode = str(current_transport.get_meta("transport_mode", "jeep"))
	if current_transport_mode == "horse" or current_transport_mode == "jeep":
		current_transport.global_position = player.global_position
		current_transport.rotation.y = player.rotation.y
	current_transport.velocity = Vector3.ZERO
	current_transport.call("set_occupied", true)
	current_transport_last_position = current_transport.global_position
	current_transport_session_distance = 0.0
	if vehicle_camera:
		vehicle_camera.set("follow_target", current_transport)
		match current_transport_mode:
			"horse":
				vehicle_camera.set("follow_offset", Vector3(0, 3.2, 6.8))
				vehicle_camera.set("look_height", 1.65)
				vehicle_camera.set("follow_speed", 7.0)
			"boat":
				vehicle_camera.set("follow_offset", Vector3(0, 5.0, 10.0))
				vehicle_camera.set("look_height", 1.2)
				vehicle_camera.set("follow_speed", 5.0)
			"plane":
				vehicle_camera.set("follow_offset", Vector3(0, 7.5, 18.0))
				vehicle_camera.set("look_height", 2.0)
				vehicle_camera.set("follow_speed", 3.5)
			_:
				vehicle_camera.set("follow_offset", Vector3(0, 4.1, 9.2))
				vehicle_camera.set("look_height", 1.8)
				vehicle_camera.set("follow_speed", 6.0)
	saved_player_collision_layer = player.collision_layer
	saved_player_collision_mask = player.collision_mask
	player.collision_layer = 0
	player.collision_mask = 0
	player.visible = current_transport_mode in ["horse", "boat", "plane"]
	player.set_physics_process(false)
	player_camera.current = false
	if vehicle_camera:
		vehicle_camera.current = true
	driving_vehicle = true
	var transport_title := "HORSEBACK" if current_transport_mode == "horse" else ("BOATING" if current_transport_mode == "boat" else ("FLYING" if current_transport_mode == "plane" else "DRIVING FIELD JEEP"))
	message_label.text = transport_title + " — USE THE D-PAD TO MOVE. USE SPRINT TO GALLOP ON HORSEBACK."

func _exit_transport() -> void:
	if not is_instance_valid(current_transport) or not is_instance_valid(player):
		driving_vehicle = false
		return
	if current_transport_mode == "plane":
		if not current_transport.is_on_floor() or absf(float(current_transport.get("current_speed"))) > 1.2:
			message_label.text = "LAND THE PLANE ON THE RUNWAY AND STOP BEFORE EXITING THE COCKPIT."
			return
	var verified_trip := GameState.record_transport_trip(current_transport_mode, current_transport_session_distance)
	if verified_trip and is_instance_valid(message_label):
		message_label.text = current_transport_mode.to_upper() + " TRIP LOGGED — DISTANCE ADDED TO REGION CAMPAIGN."
	current_transport.call("set_drive_input", 0.0, 0.0)
	current_transport.call("set_occupied", false)
	var exit_distance := 2.5
	if current_transport_mode == "boat":
		exit_distance = 8.5
	var exit_position := current_transport.global_position + current_transport.global_basis.x * exit_distance
	exit_position.y = _terrain_height(exit_position.x, exit_position.z) + 0.35
	player.global_position = exit_position
	player.rotation.y = current_transport.rotation.y
	player.velocity = Vector3.ZERO
	player.visible = true
	player.set_physics_process(true)
	player.collision_layer = saved_player_collision_layer
	player.collision_mask = saved_player_collision_mask
	if vehicle_camera:
		vehicle_camera.current = false
	player_camera.current = true
	var previous_mode := current_transport_mode
	current_transport = null
	current_transport_mode = ""
	current_transport_session_distance = 0.0
	current_transport_last_position = Vector3.ZERO
	driving_vehicle = false
	message_label.text = ("TRIP VERIFIED: " + previous_mode.to_upper() + " DISTANCE ADDED TO YOUR CAMPAIGN.") if verified_trip else "YOU LEFT THE " + previous_mode.to_upper() + "."

func _set_move_input(direction: Vector2) -> void:
	if driving_vehicle and is_instance_valid(current_transport):
		current_transport.call("set_drive_input", direction.y, direction.x)
	elif is_instance_valid(player):
		player.call("set_move_input", direction)

func _set_vertical_input(direction: float) -> void:
	if driving_vehicle and is_instance_valid(current_transport) and current_transport_mode == "plane":
		current_transport.call("set_vertical_input", direction)

func _climb_start() -> void:
	_set_vertical_input(1.0)

func _descend_start() -> void:
	_set_vertical_input(-1.0)

func _vertical_end() -> void:
	_set_vertical_input(0.0)

func _jump() -> void:
	if driving_vehicle and current_transport_mode == "horse" and is_instance_valid(current_transport):
		current_transport.call("request_jump")
	elif not driving_vehicle and is_instance_valid(player):
		player.call("request_jump")

func _sprint_start() -> void:
	if driving_vehicle and is_instance_valid(current_transport):
		if current_transport.has_method("set_sprint"):
			current_transport.call("set_sprint", true)
	elif is_instance_valid(player):
		player.call("set_sprint", true)

func _sprint_end() -> void:
	if driving_vehicle and is_instance_valid(current_transport) and current_transport.has_method("set_sprint"):
		current_transport.call("set_sprint", false)
	if is_instance_valid(player):
		player.call("set_sprint", false)

func _toggle_pause() -> void:
	if get_tree().paused:
		_resume_game()
	else:
		get_tree().paused = true
		if is_instance_valid(pause_overlay):
			pause_overlay.visible = true

func _resume_game() -> void:
	get_tree().paused = false
	if is_instance_valid(pause_overlay):
		pause_overlay.visible = false

func _build_pause_overlay(root: Control) -> void:
	pause_overlay = ColorRect.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.color = Color(0.015, 0.035, 0.025, 0.9)
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	root.add_child(pause_overlay)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-210, -220)
	panel.size = Vector2(420, 440)
	pause_overlay.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	panel.add_child(content)
	var heading := Label.new()
	heading.text = "EXPEDITION PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(heading)
	var resume := Button.new()
	resume.text = "RESUME EXPEDITION"
	resume.custom_minimum_size = Vector2(0, 54)
	content.add_child(resume)
	resume.pressed.connect(_resume_game)
	var profile := Button.new()
	profile.text = "PLAYER PROFILE"
	profile.custom_minimum_size = Vector2(0, 54)
	content.add_child(profile)
	profile.pressed.connect(_open_profile_from_pause)
	var settings := Button.new()
	settings.text = "SETTINGS"
	settings.custom_minimum_size = Vector2(0, 54)
	content.add_child(settings)
	settings.pressed.connect(_open_settings_from_pause)
	var menu := Button.new()
	menu.text = "RETURN TO MAIN MENU"
	menu.custom_minimum_size = Vector2(0, 54)
	content.add_child(menu)
	menu.pressed.connect(func():
		_resume_game()
		_open_menu()
	)


func _prepare_world_return() -> bool:
	if driving_vehicle:
		_exit_transport()
	if driving_vehicle:
		if is_instance_valid(message_label):
			message_label.text = "LAND AND EXIT YOUR VEHICLE BEFORE OPENING THIS SCREEN."
		return false
	if is_instance_valid(player):
		GameState.player_stamina = player.call("get_stamina")
		GameState.saved_world_position = player.global_position
		GameState.saved_world_rotation_y = player.rotation.y
		GameState.restore_world_position = true
	GameState.return_scene_path = "res://scenes/world_3d.tscn"
	GameState.secondary_return_scene_path = ""
	GameState.save_game()
	return true

func _open_profile_from_pause() -> void:
	if not _prepare_world_return():
		return
	_resume_game()
	get_tree().change_scene_to_file("res://scenes/profile.tscn")

func _open_settings_from_pause() -> void:
	if not _prepare_world_return():
		return
	_resume_game()
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _build_amuzah_face(visual: Node3D) -> void:
	# Face details are a low-poly, photo-guided approximation. The reference photo itself
	# is intentionally not stored in the public project or used as a face texture.
	var skin := _material("amuzah_skin_detail", Color(0.34, 0.18, 0.13), 0.9)
	var skin_shadow := _material("amuzah_skin_shadow", Color(0.25, 0.12, 0.09), 0.92)
	var hair := _material("amuzah_close_crop_hair", Color(0.035, 0.027, 0.024), 0.96)
	var eye_white := _material("amuzah_eye_white", Color(0.72, 0.64, 0.55), 0.62)
	var iris := _material("amuzah_iris", Color(0.075, 0.045, 0.03), 0.42)
	var brow := _material("amuzah_brows", Color(0.085, 0.052, 0.036), 0.95)
	var lips := _material("amuzah_lips", Color(0.25, 0.105, 0.085), 0.82)
	var mouth_line := _material("amuzah_mouth_line", Color(0.10, 0.045, 0.035), 0.96)

	var hair_mesh := _sphere_mesh()
	hair_mesh.radial_segments = 36
	hair_mesh.rings = 20
	_add_mesh(visual, "CloseCroppedHair", hair_mesh, hair, Vector3(0, 2.675, 0.012), Vector3(0.386, 0.082, 0.365))

	# Broad cheek and jaw planes keep the face softer and fuller than the old featureless sphere.
	for side in [-1.0, 1.0]:
		_add_mesh(visual, "CheekVolume", _sphere_mesh(), skin, Vector3(side * 0.205, 2.16, -0.255), Vector3(0.16, 0.125, 0.105))
		_add_mesh(visual, "Ear", _sphere_mesh(), skin, Vector3(side * 0.375, 2.205, -0.015), Vector3(0.065, 0.092, 0.052))
		_add_mesh(visual, "EarInner", _sphere_mesh(), skin_shadow, Vector3(side * 0.397, 2.205, -0.055), Vector3(0.024, 0.047, 0.018))

	# Eyes, dark irises and gently angled brows are placed on the forward (-Z) face.
	for side in [-1.0, 1.0]:
		_add_mesh(visual, "EyeSclera", _sphere_mesh(), eye_white, Vector3(side * 0.145, 2.335, -0.329), Vector3(0.073, 0.043, 0.026))
		_add_mesh(visual, "EyeIris", _sphere_mesh(), iris, Vector3(side * 0.145, 2.333, -0.354), Vector3(0.034, 0.032, 0.014))
		_add_mesh(visual, "EyePupil", _sphere_mesh(), mouth_line, Vector3(side * 0.145, 2.333, -0.365), Vector3(0.016, 0.021, 0.008))
		_add_mesh(visual, "Eyebrow", _capsule_mesh(0.022, 0.16), brow, Vector3(side * 0.145, 2.414, -0.326), Vector3.ONE, Vector3(0, 0, PI * 0.5))

	# Nose bridge, rounded tip and understated nostrils.
	_add_mesh(visual, "NoseBridge", _sphere_mesh(), skin, Vector3(0, 2.225, -0.349), Vector3(0.055, 0.125, 0.058))
	_add_mesh(visual, "NoseTip", _sphere_mesh(), skin, Vector3(0, 2.145, -0.397), Vector3(0.084, 0.06, 0.066))
	for side in [-1.0, 1.0]:
		_add_mesh(visual, "NoseWing", _sphere_mesh(), skin, Vector3(side * 0.061, 2.135, -0.375), Vector3(0.042, 0.035, 0.044))
		_add_mesh(visual, "Nostril", _sphere_mesh(), skin_shadow, Vector3(side * 0.043, 2.119, -0.432), Vector3(0.018, 0.012, 0.009))

	# Closed, naturally full lips and a very subtle mouth seam.
	_add_mesh(visual, "UpperLip", _sphere_mesh(), lips, Vector3(0, 2.025, -0.365), Vector3(0.112, 0.033, 0.038))
	_add_mesh(visual, "LowerLip", _sphere_mesh(), lips, Vector3(0, 1.986, -0.363), Vector3(0.104, 0.034, 0.035))
	_add_mesh(visual, "MouthSeam", _sphere_mesh(), mouth_line, Vector3(0, 2.008, -0.399), Vector3(0.086, 0.006, 0.008))


func _build_weapon_models(mount: Node3D) -> void:
	var dark_metal := _material("field_weapon_dark_metal", Color(0.075, 0.09, 0.095), 0.38, 0.72)
	var steel := _material("field_weapon_steel", Color(0.34, 0.39, 0.40), 0.28, 0.78)
	var polymer := _material("field_weapon_polymer", Color(0.12, 0.16, 0.14), 0.82)
	var bow_wood := _material("field_bow_wood", Color(0.22, 0.12, 0.065), 0.76)
	var bow_wrap := _material("field_bow_wrap", Color(0.43, 0.29, 0.14), 0.86)
	var bow_string := _material("field_bow_string", Color(0.72, 0.68, 0.57), 0.62)

	var rifle := Node3D.new()
	rifle.name = "StunRifleModel"
	rifle.visible = false
	mount.add_child(rifle)
	_add_mesh(rifle, "RifleReceiver", _box_mesh(Vector3(0.16, 0.15, 0.40)), dark_metal, Vector3(0, 0, -0.16))
	_add_mesh(rifle, "RifleBarrel", _cylinder_mesh(0.035, 0.035, 0.48), steel, Vector3(0, 0.015, -0.56), Vector3.ONE, Vector3(-PI * 0.5, 0, 0))
	_add_mesh(rifle, "RifleMuzzle", _cylinder_mesh(0.052, 0.052, 0.08), dark_metal, Vector3(0, 0.015, -0.82), Vector3.ONE, Vector3(-PI * 0.5, 0, 0))
	_add_mesh(rifle, "RifleStock", _box_mesh(Vector3(0.13, 0.13, 0.27)), polymer, Vector3(0, -0.02, 0.18))
	_add_mesh(rifle, "RifleGrip", _box_mesh(Vector3(0.105, 0.22, 0.12)), polymer, Vector3(0, -0.17, -0.08), Vector3.ONE, Vector3(-0.16, 0, 0))
	_add_mesh(rifle, "RifleSightRail", _box_mesh(Vector3(0.07, 0.035, 0.34)), steel, Vector3(0, 0.10, -0.20))
	_add_mesh(rifle, "RifleSightFront", _box_mesh(Vector3(0.025, 0.075, 0.025)), steel, Vector3(0, 0.14, -0.52))
	_add_mesh(rifle, "RifleSightRear", _box_mesh(Vector3(0.06, 0.07, 0.045)), steel, Vector3(0, 0.14, -0.02))
	_add_mesh(rifle, "RifleEnergyCore", _sphere_mesh(), _material("field_weapon_energy", Color(0.12, 0.72, 0.94), 0.22, 0.4), Vector3(0, 0.02, -0.20), Vector3(0.055, 0.055, 0.10))

	var sidearm := Node3D.new()
	sidearm.name = "StunSidearmModel"
	sidearm.visible = false
	mount.add_child(sidearm)
	_add_mesh(sidearm, "SidearmSlide", _box_mesh(Vector3(0.12, 0.12, 0.27)), steel, Vector3(0, 0.02, -0.10))
	_add_mesh(sidearm, "SidearmFrame", _box_mesh(Vector3(0.105, 0.075, 0.23)), dark_metal, Vector3(0, -0.035, -0.10))
	_add_mesh(sidearm, "SidearmBarrel", _cylinder_mesh(0.022, 0.022, 0.20), steel, Vector3(0, 0.025, -0.315), Vector3.ONE, Vector3(-PI * 0.5, 0, 0))
	_add_mesh(sidearm, "SidearmGrip", _box_mesh(Vector3(0.10, 0.19, 0.12)), polymer, Vector3(0, -0.14, 0.015), Vector3.ONE, Vector3(-0.22, 0, 0))
	_add_mesh(sidearm, "SidearmPowerCell", _box_mesh(Vector3(0.07, 0.055, 0.07)), _material("field_sidearm_cell", Color(0.1, 0.66, 0.86), 0.22, 0.4), Vector3(0, 0.09, -0.10))
	_add_mesh(sidearm, "SidearmSight", _box_mesh(Vector3(0.035, 0.035, 0.035)), dark_metal, Vector3(0, 0.10, -0.12))

	var knife := Node3D.new()
	knife.name = "FieldKnifeModel"
	knife.visible = false
	mount.add_child(knife)
	var knife_handle := _material("field_knife_handle", Color(0.12, 0.13, 0.11), 0.72)
	var knife_blade := _material("field_knife_blade", Color(0.56, 0.62, 0.64), 0.24, 0.82)
	_add_mesh(knife, "KnifeGrip", _box_mesh(Vector3(0.075, 0.09, 0.22)), knife_handle, Vector3(0, -0.01, 0.08))
	_add_mesh(knife, "KnifeGuard", _box_mesh(Vector3(0.16, 0.045, 0.07)), dark_metal, Vector3(0, 0.025, -0.04))
	_add_mesh(knife, "KnifeBlade", _box_mesh(Vector3(0.07, 0.035, 0.34)), knife_blade, Vector3(0, 0.025, -0.24))
	_add_mesh(knife, "KnifeTip", _sphere_mesh(), knife_blade, Vector3(0, 0.025, -0.42), Vector3(0.035, 0.022, 0.07))

	var bow := Node3D.new()
	bow.name = "BowModel"
	bow.visible = false
	mount.add_child(bow)
	var bow_points: Array[Vector3] = [
		Vector3(0.0, -0.55, 0.0),
		Vector3(-0.19, -0.42, 0.0),
		Vector3(-0.30, -0.20, 0.0),
		Vector3(-0.32, 0.0, 0.0),
		Vector3(-0.30, 0.20, 0.0),
		Vector3(-0.19, 0.42, 0.0),
		Vector3(0.0, 0.55, 0.0)
	]
	for i in range(bow_points.size() - 1):
		_add_weapon_rod(bow, "BowLimb", bow_points[i], bow_points[i + 1], 0.045, bow_wood)
	_add_weapon_rod(bow, "BowString", Vector3(0, -0.55, -0.015), Vector3(0, 0.55, -0.015), 0.006, bow_string)
	_add_mesh(bow, "BowGrip", _cylinder_mesh(0.055, 0.055, 0.20), bow_wrap, Vector3(-0.32, 0, 0.02), Vector3.ONE, Vector3(0, 0, PI * 0.5))
	_add_mesh(bow, "BowGripTop", _cylinder_mesh(0.07, 0.07, 0.06), steel, Vector3(-0.32, 0.12, 0.02))
	_add_mesh(bow, "BowGripBottom", _cylinder_mesh(0.07, 0.07, 0.06), steel, Vector3(-0.32, -0.12, 0.02))

func _add_weapon_rod(parent: Node3D, node_name: String, start: Vector3, finish: Vector3, radius: float, mat: Material) -> void:
	var direction := finish - start
	var length := direction.length()
	if length <= 0.001:
		return
	var rod := _add_mesh(parent, node_name, _cylinder_mesh(radius, radius, length), mat, (start + finish) * 0.5)
	rod.look_at(parent.to_global(finish), Vector3.UP)
	rod.rotate_object_local(Vector3.RIGHT, -PI * 0.5)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "AmuzahPromax" if GameState.selected_character == "Amuzah Promax" else "PlayerCharacter"
	player.position = Vector3(0, _terrain_height(0, 56) + 0.3, 56)
	if GameState.restore_world_position:
		player.position = GameState.saved_world_position
		player.rotation.y = GameState.saved_world_rotation_y
		GameState.restore_world_position = false
	else:
		match GameState.selected_region:
			"Emerald Canopy":
				player.position = Vector3(-16, _terrain_height(-16, 56) + 0.3, 56)
			"Riverlands":
				player.position = Vector3(27.5, _terrain_height(27.5, 26) + 0.3, 26)
			"Highland Frontier":
				player.position = Vector3(-18, _terrain_height(-18, -57) + 0.3, -57)
			"Savannah Basin":
				player.position = Vector3(5, _terrain_height(5, 64) + 0.3, 64)
	player.set_script(load("res://scripts/player_controller.gd"))
	add_child(player)
	var collision := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.36
	capsule_shape.height = 1.9
	collision.shape = capsule_shape
	collision.position.y = 0.95
	player.add_child(collision)
	var visual := Node3D.new()
	visual.name = "PlayerVisual"
	visual.set_script(load("res://scripts/humanoid_animation.gd"))
	player.add_child(visual)
	var player_outfit := Color(0.88, 0.42, 0.12)
	if GameState.selected_character == "Tracker":
		player_outfit = Color(0.08, 0.42, 0.45)
	elif GameState.selected_character == "Scout":
		player_outfit = Color(0.37, 0.2, 0.58)
	elif GameState.selected_character == "Amuzah Promax":
		player_outfit = Color(0.12, 0.28, 0.22)
	var outfit_material := _material("player_outfit_" + GameState.selected_character, player_outfit)
	_add_mesh(visual, "ExplorerTorso", _capsule_mesh(0.40, 1.04), outfit_material, Vector3(0, 1.34, 0), Vector3(1.12, 1.0, 0.92))
	if GameState.selected_character == "Amuzah Promax":
		_add_mesh(visual, "ExplorerPelvis", _capsule_mesh(0.29, 0.48), _material("amuzah_trouser_waist", Color(0.10, 0.14, 0.15)), Vector3(0, 0.96, 0), Vector3(1.2, 0.8, 0.95))
		_add_mesh(visual, "ExplorerNeck", _cylinder_mesh(0.13, 0.15, 0.19), _material("amuzah_neck_skin", Color(0.34, 0.18, 0.13)), Vector3(0, 1.91, 0))
		for side in [-1.0, 1.0]:
			_add_mesh(visual, "ShoulderShape", _sphere_mesh(), outfit_material, Vector3(side * 0.39, 1.65, 0), Vector3(0.22, 0.23, 0.22))
	var player_skin := _material("player_skin", Color(0.34, 0.18, 0.13), 0.9)
	if GameState.selected_character == "Amuzah Promax":
		var detailed_head := _sphere_mesh()
		detailed_head.radial_segments = 36
		detailed_head.rings = 24
		_add_mesh(visual, "ExplorerHead", detailed_head, player_skin, Vector3(0, 2.25, 0), Vector3(0.39, 0.46, 0.37))
		_build_amuzah_face(visual)
	else:
		_add_mesh(visual, "ExplorerHead", _sphere_mesh(), player_skin, Vector3(0, 2.25, 0), Vector3(0.38, 0.45, 0.36))
		_add_mesh(visual, "ExplorerCap", _sphere_mesh(), _material("player_cap", Color(0.18, 0.23, 0.16)), Vector3(0, 2.5, 0), Vector3(0.42, 0.18, 0.4))
	var trouser_material := _material("player_trousers", Color(0.12, 0.17, 0.19))
	if GameState.selected_character == "Amuzah Promax":
		var boot_material := _material("amuzah_dark_leather", Color(0.075, 0.095, 0.075), 0.9)
		var sole_material := _material("amuzah_boot_soles", Color(0.24, 0.20, 0.12), 0.9)
		for side in [-1.0, 1.0]:
			var side_name := "Left" if side < 0.0 else "Right"
			var arm_pivot := Node3D.new()
			arm_pivot.name = "ArmPivot" + side_name
			arm_pivot.position = Vector3(side * 0.48, 1.69, 0)
			visual.add_child(arm_pivot)
			_add_mesh(arm_pivot, "UpperArm", _capsule_mesh(0.13, 0.54), outfit_material, Vector3(0, -0.25, 0), Vector3(1.0, 1.0, 0.92))
			_add_mesh(arm_pivot, "Forearm", _capsule_mesh(0.105, 0.43), outfit_material, Vector3(0, -0.67, -0.005))
			_add_mesh(arm_pivot, "Hand", _sphere_mesh(), player_skin, Vector3(0, -0.91, -0.01), Vector3(0.105, 0.13, 0.095))
			var leg_pivot := Node3D.new()
			leg_pivot.name = "LegPivot" + side_name
			leg_pivot.position = Vector3(side * 0.23, 0.93, 0)
			visual.add_child(leg_pivot)
			_add_mesh(leg_pivot, "UpperLeg", _capsule_mesh(0.155, 0.55), trouser_material, Vector3(0, -0.25, 0))
			_add_mesh(leg_pivot, "LowerLeg", _capsule_mesh(0.12, 0.48), trouser_material, Vector3(0, -0.65, 0.005))
			_add_mesh(leg_pivot, "ExplorerBoot", _box_mesh(Vector3(0.27, 0.16, 0.40)), boot_material, Vector3(0, -0.82, -0.055))
			_add_mesh(leg_pivot, "BootSole", _box_mesh(Vector3(0.28, 0.045, 0.41)), sole_material, Vector3(0, -0.91, -0.055))
	else:
		for side in [-1.0, 1.0]:
			_add_mesh(visual, "ExplorerArm", _capsule_mesh(0.14, 0.78), outfit_material, Vector3(side * 0.55, 1.35, 0))
			_add_mesh(visual, "ExplorerLeg", _capsule_mesh(0.17, 0.78), trouser_material, Vector3(side * 0.23, 0.48, 0))
	if GameState.selected_character == "Amuzah Promax":
		var field_gear := _material("amuzah_field_gear", Color(0.10, 0.16, 0.13), 0.78)
		var gold_trim := _material("amuzah_gold_trim", Color(0.78, 0.57, 0.20), 0.48, 0.18)
		var vest_material := _material("amuzah_vest", Color(0.16, 0.32, 0.25), 0.72)
		var leather := _material("amuzah_dark_leather", Color(0.075, 0.095, 0.075), 0.9)
		var canvas := _material("amuzah_canvas_panels", Color(0.25, 0.34, 0.25), 0.86)
		_add_mesh(visual, "SignatureExpeditionVest", _box_mesh(Vector3(0.62, 0.82, 0.16)), vest_material, Vector3(0, 1.42, -0.30))
		# Gold-edged shoulder straps and front utility pockets give the hero a readable explorer silhouette.
		for side in [-1.0, 1.0]:
			_add_mesh(visual, "VestShoulderStrap", _box_mesh(Vector3(0.13, 0.48, 0.19)), leather, Vector3(side * 0.20, 1.69, -0.31), Vector3.ONE, Vector3(0, 0, side * -0.12))
			_add_mesh(visual, "VestPocket", _box_mesh(Vector3(0.19, 0.20, 0.07)), canvas, Vector3(side * 0.19, 1.27, -0.397))
			_add_mesh(visual, "PocketFlap", _box_mesh(Vector3(0.20, 0.055, 0.025)), gold_trim, Vector3(side * 0.19, 1.385, -0.414))
		_add_mesh(visual, "VestZipper", _box_mesh(Vector3(0.018, 0.58, 0.018)), gold_trim, Vector3(0, 1.43, -0.397))
		_add_mesh(visual, "FieldRadio", _box_mesh(Vector3(0.16, 0.28, 0.12)), field_gear, Vector3(0.38, 1.55, -0.24))
		_add_mesh(visual, "RadioAntenna", _cylinder_mesh(0.012, 0.012, 0.22), leather, Vector3(0.41, 1.79, -0.24))
		_add_mesh(visual, "ChestEmblem", _cylinder_mesh(0.12, 0.12, 0.045), gold_trim, Vector3(-0.22, 1.58, -0.395), Vector3.ONE, Vector3(PI * 0.5, 0, 0))
		_add_mesh(visual, "ExpeditionBackpack", _box_mesh(Vector3(0.52, 0.66, 0.28)), field_gear, Vector3(0, 1.48, 0.38))
		_add_mesh(visual, "BackpackTopRoll", _cylinder_mesh(0.12, 0.12, 0.48), canvas, Vector3(0, 1.83, 0.43), Vector3.ONE, Vector3(0, 0, PI * 0.5))
		_add_mesh(visual, "ArrowQuiver", _cylinder_mesh(0.13, 0.17, 0.58), leather, Vector3(0.34, 1.57, 0.56), Vector3.ONE, Vector3(0.12, 0, -0.16))
		_add_mesh(visual, "QuiverRim", _cylinder_mesh(0.14, 0.14, 0.06), gold_trim, Vector3(0.34, 1.88, 0.56))
		var quiver_arrow_wood := _material("quiver_arrow_wood", Color(0.32, 0.18, 0.09), 0.82)
		for arrow_index in range(3):
			var arrow_x := 0.27 + float(arrow_index) * 0.065
			_add_mesh(visual, "SpareArrowShaft", _cylinder_mesh(0.012, 0.012, 0.48), quiver_arrow_wood, Vector3(arrow_x, 2.12, 0.56))
			_add_mesh(visual, "SpareArrowFletching", _box_mesh(Vector3(0.055, 0.10, 0.018)), gold_trim, Vector3(arrow_x, 2.31, 0.56))
		_add_mesh(visual, "UtilityBelt", _box_mesh(Vector3(0.74, 0.12, 0.46)), gold_trim, Vector3(0, 0.92, 0))
		_add_mesh(visual, "BeltBuckle", _box_mesh(Vector3(0.13, 0.09, 0.035)), leather, Vector3(0, 0.93, -0.245))
		_add_mesh(visual, "LeftUtilityPouch", _box_mesh(Vector3(0.16, 0.20, 0.14)), leather, Vector3(-0.39, 0.91, 0))
		_add_mesh(visual, "RightUtilityPouch", _box_mesh(Vector3(0.16, 0.20, 0.14)), leather, Vector3(0.39, 0.91, 0))
		_add_mesh(visual, "NeckScarf", _cylinder_mesh(0.16, 0.16, 0.12), canvas, Vector3(0, 1.91, 0))

	# Use a rigged male field explorer for the playable creator character.
	# The existing procedural model remains as a safe fallback when assets are absent.
	var imported_player: Node3D
	var right_hand_socket: BoneAttachment3D
	if GameState.selected_character == "Amuzah Promax" and ResourceLoader.exists("res://assets/models/casual_walker_lod1.glb"):
		imported_player = _instance_glb_asset(visual, "res://assets/models/casual_walker_lod1.glb", "ImportedPlayerCharacter", Vector3.ZERO, Vector3.ONE, PI)
		if imported_player:
			_hide_model_meshes_except(visual, imported_player)
			_play_imported_idle(imported_player)
			var vest_material := _material("imported_amuzah_vest", Color(0.11, 0.26, 0.19), 0.78)
			var strap_material := _material("imported_amuzah_leather", Color(0.09, 0.065, 0.04), 0.88)
			var trim_material := _material("imported_amuzah_trim", Color(0.72, 0.52, 0.20), 0.52, 0.12)
			_add_mesh(imported_player, "SignatureExpeditionVest", _box_mesh(Vector3(0.58, 0.54, 0.18)), vest_material, Vector3(0, 1.12, 0.24))
			_add_mesh(imported_player, "VestStrapLeft", _box_mesh(Vector3(0.10, 0.54, 0.08)), strap_material, Vector3(-0.18, 1.18, 0.34))
			_add_mesh(imported_player, "VestStrapRight", _box_mesh(Vector3(0.10, 0.54, 0.08)), strap_material, Vector3(0.18, 1.18, 0.34))
			_add_mesh(imported_player, "VestPocketLeft", _box_mesh(Vector3(0.15, 0.16, 0.07)), strap_material, Vector3(-0.18, 0.98, 0.35))
			_add_mesh(imported_player, "VestPocketRight", _box_mesh(Vector3(0.15, 0.16, 0.07)), strap_material, Vector3(0.18, 0.98, 0.35))
			_add_mesh(imported_player, "ChestEmblem", _cylinder_mesh(0.065, 0.065, 0.028), trim_material, Vector3(-0.12, 1.31, 0.36), Vector3.ONE, Vector3(PI * 0.5, 0, 0))
			_add_mesh(imported_player, "ExpeditionBackpack", _box_mesh(Vector3(0.40, 0.48, 0.22)), strap_material, Vector3(0, 1.13, -0.28))
			_add_mesh(imported_player, "UtilityBelt", _box_mesh(Vector3(0.62, 0.08, 0.40)), trim_material, Vector3(0, 0.86, 0))
			right_hand_socket = _make_bone_attachment(imported_player, "RightHandWeaponSocket", ["rightHand", "handR", "rHand"])
	# Equipment is attached to the imported right hand when its skeleton exposes one.
	var weapon_parent: Node3D = visual
	var weapon_position := Vector3(0.42, 1.05, -0.18)
	if is_instance_valid(right_hand_socket):
		weapon_parent = right_hand_socket
		weapon_position = Vector3(0.02, 0.0, 0.04)
	else:
		var right_arm := visual.get_node_or_null("ArmPivotRight") as Node3D
		if is_instance_valid(right_arm) and imported_player == null:
			weapon_parent = right_arm
			weapon_position = Vector3(0.04, -0.78, -0.08)
		elif imported_player:
			weapon_position = Vector3(0.30, 1.02, 0.20)
	var weapon_mount := Node3D.new()
	weapon_mount.name = "WeaponMount"
	weapon_mount.position = weapon_position
	weapon_parent.add_child(weapon_mount)
	_build_weapon_models(weapon_mount)
	combat_controller = Node.new()
	combat_controller.name = "CombatController"
	combat_controller.set_script(load("res://scripts/combat_controller.gd"))
	player.add_child(combat_controller)
	combat_controller.call("configure", player, self)

	var name_tag := Label3D.new()
	name_tag.name = "PlayerNameTag"
	name_tag.text = GameState.selected_character.to_upper()
	name_tag.position = Vector3(0, 2.48, 0) if imported_player else Vector3(0, 3.05, 0)
	name_tag.font_size = 28
	name_tag.pixel_size = 0.006
	name_tag.modulate = Color(1.0, 0.89, 0.62)
	name_tag.outline_size = 5
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	visual.add_child(name_tag)
	player_camera = Camera3D.new()
	player_camera.name = "FollowCamera"
	player_camera.set_script(load("res://scripts/camera_follow.gd"))
	player_camera.set("follow_target", player)
	player_camera.set("follow_offset", Vector3(0, 3.8, 8.2))
	player_camera.set("look_height", 1.55)
	player_camera.current = true
	add_child(player_camera)

func _add_label(text_value: String, pos: Vector3, tint: Color) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.position = pos
	label.font_size = 42
	label.pixel_size = 0.004
	label.modulate = tint
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.outline_size = 6
	add_child(label)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileGameHUD"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var top := HBoxContainer.new()
	top.anchor_left = 0.0
	top.anchor_right = 1.0
	top.offset_left = 12
	top.offset_right = -12
	top.offset_top = 12
	top.offset_bottom = 64
	root.add_child(top)
	wallet_label = Label.new()
	wallet_label.text = "CREDITS: 0 CR"
	wallet_label.add_theme_color_override("font_color", Color(1, 0.88, 0.5))
	wallet_label.add_theme_font_size_override("font_size", 16)
	top.add_child(wallet_label)
	health_label = Label.new()
	health_label.text = "HEALTH: " + str(roundi(GameState.player_health)) + "%"
	health_label.add_theme_color_override("font_color", Color(1.0, 0.62, 0.56))
	health_label.add_theme_font_size_override("font_size", 15)
	top.add_child(health_label)
	stamina_label = Label.new()
	stamina_label.text = "STAMINA: 100%"
	stamina_label.add_theme_color_override("font_color", Color(0.68, 0.92, 0.82))
	stamina_label.add_theme_font_size_override("font_size", 15)
	top.add_child(stamina_label)
	top.add_theme_constant_override("separation", 5)
	_add_topbar_button(top, "MISSIONS", _open_missions)
	_add_topbar_button(top, "WILDLIFE", _open_wildlife)
	_add_topbar_button(top, "INVENTORY", _open_inventory)
	_add_topbar_button(top, "REWARDS", _open_rewards)
	_add_topbar_button(top, "MENU", _open_menu)

	message_label = Label.new()
	message_label.text = "Explore the Wildverse. Find your own path."
	message_label.anchor_left = 0.25
	message_label.anchor_right = 0.75
	message_label.anchor_top = 0.15
	message_label.anchor_bottom = 0.23
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_color_override("font_color", Color(1, 0.94, 0.76))
	message_label.add_theme_font_size_override("font_size", 18)
	root.add_child(message_label)

	var pad := GridContainer.new()
	pad.columns = 3
	pad.anchor_left = 0.02
	pad.anchor_top = 0.68
	pad.anchor_bottom = 0.98
	pad.offset_right = 220 * clampf(GameState.touch_control_scale, 0.8, 1.4)
	pad.add_theme_constant_override("h_separation", 5)
	pad.add_theme_constant_override("v_separation", 5)
	root.add_child(pad)
	_add_blank_control(pad)
	_add_move_button(pad, "▲", Vector2(0, 1))
	_add_blank_control(pad)
	_add_move_button(pad, "◀", Vector2(-1, 0))
	_add_move_button(pad, "▼", Vector2(0, -1))
	_add_move_button(pad, "▶", Vector2(1, 0))

	var flight_row := HBoxContainer.new()
	flight_row.anchor_left = 1.0
	flight_row.anchor_right = 1.0
	flight_row.anchor_top = 0.25
	flight_row.anchor_bottom = 0.35
	flight_row.offset_left = -230 * clampf(GameState.touch_control_scale, 0.8, 1.4)
	flight_row.offset_right = -8 * clampf(GameState.touch_control_scale, 0.8, 1.4)
	flight_row.add_theme_constant_override("separation", 6)
	root.add_child(flight_row)
	_add_hold_hud_button(flight_row, "CLIMB", _climb_start, _vertical_end)
	_add_hold_hud_button(flight_row, "DESCEND", _descend_start, _vertical_end)

	var combat_row := HBoxContainer.new()
	combat_row.anchor_left = 1.0
	combat_row.anchor_right = 1.0
	combat_row.anchor_top = 0.37
	combat_row.anchor_bottom = 0.49
	combat_row.offset_left = -230 * clampf(GameState.touch_control_scale, 0.8, 1.4)
	combat_row.offset_right = -8 * clampf(GameState.touch_control_scale, 0.8, 1.4)
	combat_row.add_theme_constant_override("separation", 6)
	root.add_child(combat_row)
	_add_hud_button(combat_row, "WEAPON", _cycle_weapon)
	_add_hud_button(combat_row, "ATTACK", _attack)

	var actions := VBoxContainer.new()
	actions.anchor_left = 1.0
	actions.anchor_right = 1.0
	actions.anchor_top = 0.51
	actions.anchor_bottom = 0.98
	actions.offset_left = -125 * clampf(GameState.touch_control_scale, 0.8, 1.4)
	actions.offset_right = -8 * clampf(GameState.touch_control_scale, 0.8, 1.4)
	actions.add_theme_constant_override("separation", 7)
	root.add_child(actions)
	_add_hud_button(actions, "STORE", _open_frontier_store)
	_add_hud_button(actions, "INTERACT", _interact)
	_add_hud_button(actions, "VEHICLE", _toggle_vehicle)
	_add_hud_button(actions, "JUMP", _jump)
	_add_hud_button(actions, "USE MEDKIT", _use_medkit)
	_add_hold_hud_button(actions, "SPRINT", _sprint_start, _sprint_end)
	_add_hud_button(actions, "PAUSE", _toggle_pause)
	_build_pause_overlay(root)
	if is_instance_valid(combat_controller):
		message_label.text = str(combat_controller.call("get_status_text"))

func _add_topbar_button(parent: Control, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(92, 40)
	button.add_theme_font_size_override("font_size", 14)
	button.focus_mode = Control.FOCUS_NONE
	parent.add_child(button)
	button.pressed.connect(callback)

func _add_hud_button(parent: Control, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(106, 42) * clampf(GameState.touch_control_scale, 0.8, 1.4)
	button.focus_mode = Control.FOCUS_NONE
	parent.add_child(button)
	button.pressed.connect(callback)

func _add_hold_hud_button(parent: Control, caption: String, pressed_callback: Callable, released_callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(106, 42) * clampf(GameState.touch_control_scale, 0.8, 1.4)
	button.focus_mode = Control.FOCUS_NONE
	parent.add_child(button)
	button.button_down.connect(pressed_callback)
	button.button_up.connect(released_callback)

func _add_blank_control(parent: Control) -> void:
	var blank := Control.new()
	blank.custom_minimum_size = Vector2(62, 54) * clampf(GameState.touch_control_scale, 0.8, 1.4)
	parent.add_child(blank)

func _add_move_button(parent: Control, caption: String, direction: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(62, 54) * clampf(GameState.touch_control_scale, 0.8, 1.4)
	button.focus_mode = Control.FOCUS_NONE
	parent.add_child(button)
	button.button_down.connect(func(): _set_move_input(direction))
	button.button_up.connect(func(): _set_move_input(Vector2.ZERO))

func _update_wallet() -> void:
	if wallet_label:
		wallet_label.text = "CREDITS: " + str(GameState.credits) + " CR"
	if stamina_label and is_instance_valid(player):
		stamina_label.text = "STAMINA: " + str(roundi(player.call("get_stamina"))) + "%"
	if health_label:
		health_label.text = "HEALTH: " + str(roundi(GameState.player_health)) + "%"

func _discover() -> void:
	_interact()

func _open_missions() -> void:
	get_tree().change_scene_to_file("res://scenes/missions.tscn")

func _open_wildlife() -> void:
	get_tree().change_scene_to_file("res://scenes/wildlife.tscn")

func _open_inventory() -> void:
	get_tree().change_scene_to_file("res://scenes/inventory.tscn")

func _open_frontier_store() -> void:
	GameState.return_scene_path = "res://scenes/world_3d.tscn"
	get_tree().change_scene_to_file("res://scenes/frontier_store.tscn")

func _open_rewards() -> void:
	GameState.return_scene_path = "res://scenes/world_3d.tscn"
	get_tree().change_scene_to_file("res://scenes/rewards.tscn")

func _open_menu() -> void:
	if driving_vehicle:
		_toggle_vehicle()
	if is_instance_valid(player):
		GameState.player_stamina = player.call("get_stamina")
		GameState.save_game()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _stop_movement() -> void:
	_set_move_input(Vector2.ZERO)
	if is_instance_valid(player):
		player.call("set_sprint", false)
