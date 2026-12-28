extends Node

const WEAPONS := ["PUNCH", "BOW", "STUN RIFLE", "STUN SIDEARM", "FIELD KNIFE"]
const STARTING_ARROWS := 16
const STARTING_CELLS := 24

var player: CharacterBody3D
var world_root: Node3D
var weapon_index := 0
var attack_cooldown := 0.0
var weapon_mount: Node3D

func configure(player_body: CharacterBody3D, world: Node3D) -> void:
	player = player_body
	world_root = world
	weapon_mount = player.find_child("WeaponMount", true, false) as Node3D
	if not GameState.inventory.has("Arrows"):
		GameState.inventory["Arrows"] = STARTING_ARROWS
	if not GameState.inventory.has("Stun Rifle Cells"):
		GameState.inventory["Stun Rifle Cells"] = STARTING_CELLS
	GameState.save_game()
	_update_weapon_visibility()

func _process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)

func get_weapon_name() -> String:
	return WEAPONS[weapon_index]

func cycle_weapon() -> String:
	weapon_index = (weapon_index + 1) % WEAPONS.size()
	_update_weapon_visibility()
	return get_status_text()

func get_status_text() -> String:
	if weapon_index == 1:
		return "EQUIPPED: BOW  |  ARROWS: " + str(int(GameState.inventory.get("Arrows", 0)))
	if weapon_index == 2:
		return "EQUIPPED: STUN RIFLE  |  CELLS: " + str(int(GameState.inventory.get("Stun Rifle Cells", 0)))
	if weapon_index == 3:
		return "EQUIPPED: STUN SIDEARM  |  CELLS: " + str(int(GameState.inventory.get("Stun Rifle Cells", 0)))
	if weapon_index == 4:
		return "EQUIPPED: FIELD KNIFE  |  CLOSE-RANGE DEFENCE"
	return "EQUIPPED: PUNCH  |  CLOSE-RANGE DEFENCE"

func attack() -> String:
	if not is_instance_valid(player) or not is_instance_valid(world_root):
		return "PROTECTION SYSTEM NOT READY."
	if attack_cooldown > 0.0:
		return "READYING — TRY AGAIN."
	if not player.is_physics_processing():
		return "EXIT THE VEHICLE BEFORE USING PROTECTION EQUIPMENT."

	match weapon_index:
		0:
			return _punch()
		1:
			return _fire_arrow()
		2:
			return _fire_stun_rifle()
		3:
			return _fire_stun_sidearm()
		4:
			return _knife_slash()
	return "UNKNOWN EQUIPMENT."

func _request_attack_pose(pose_name: String) -> void:
	var visual := player.get_node_or_null("PlayerVisual")
	if is_instance_valid(visual) and visual.has_method("request_attack"):
		visual.call("request_attack", pose_name)

func _spawn_hit_flash(position: Vector3) -> void:
	var flash := MeshInstance3D.new()
	flash.name = "StunImpactFlash"
	var mesh := SphereMesh.new()
	mesh.radius = 0.22
	mesh.height = 0.44
	mesh.radial_segments = 12
	mesh.rings = 8
	flash.mesh = mesh
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.12, 0.78, 0.98)
	glow.emission_enabled = true
	glow.emission = Color(0.08, 0.62, 0.95)
	glow.emission_energy_multiplier = 2.0
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash.material_override = glow
	world_root.add_child(flash)
	flash.global_position = position
	var timer := Timer.new()
	timer.wait_time = 0.14
	timer.one_shot = true
	flash.add_child(timer)
	timer.timeout.connect(flash.queue_free)
	timer.start()

func _punch() -> String:
	attack_cooldown = 0.48
	var target := _find_hostile(2.0, 1.0, 1.15)
	var visual := player.get_node_or_null("PlayerVisual")
	if is_instance_valid(visual) and visual.has_method("request_attack"):
		visual.call("request_attack", "punch")
	if not is_instance_valid(target):
		return "PUNCH — NO ROGUE SURVEYOR IN RANGE."
	world_root.call("damage_hostile", target, 22.0)
	return "PUNCH CONNECTED."

func _knife_slash() -> String:
	attack_cooldown = 0.62
	_request_attack_pose("knife")
	var target := _find_hostile(2.4, 1.05, 1.18)
	if not is_instance_valid(target):
		return "KNIFE READY — NO HOSTILE IN CLOSE RANGE."
	world_root.call("damage_hostile", target, 36.0)
	return "FIELD KNIFE STRIKE CONNECTED."

func _fire_arrow() -> String:
	if not GameState.consume_inventory("Arrows", 1):
		return "QUIVER EMPTY — FIND AN ARROW BUNDLE."
	attack_cooldown = 0.78
	_request_attack_pose("bow")
	var direction := -player.global_basis.z.normalized()
	var arrow := Node3D.new()
	arrow.name = "FieldArrowProjectile"
	arrow.set_script(load("res://scripts/arrow_projectile.gd"))
	world_root.add_child(arrow)
	arrow.global_position = player.global_position + Vector3.UP * 1.48 + direction * 0.58
	arrow.call("configure", world_root, direction, 48.0)
	return "ARROW RELEASED  |  REMAINING: " + str(int(GameState.inventory.get("Arrows", 0)))

func _fire_stun_rifle() -> String:
	if not GameState.consume_inventory("Stun Rifle Cells", 1):
		return "STUN RIFLE EMPTY — FIND A CELL CRATE."
	attack_cooldown = 0.32
	_request_attack_pose("rifle")
	var target := _find_hostile(42.0, 1.35, 1.4)
	if is_instance_valid(target):
		_spawn_hit_flash(target.global_position + Vector3.UP * 1.25)
		world_root.call("damage_hostile", target, 42.0)
		return "STUN PULSE HIT  |  CELLS: " + str(int(GameState.inventory.get("Stun Rifle Cells", 0)))
	return "STUN PULSE FIRED — NO HOSTILE HIT  |  CELLS: " + str(int(GameState.inventory.get("Stun Rifle Cells", 0)))

func _fire_stun_sidearm() -> String:
	if not GameState.consume_inventory("Stun Rifle Cells", 1):
		return "STUN SIDEARM EMPTY — FIND A CELL CRATE."
	attack_cooldown = 0.22
	_request_attack_pose("sidearm")
	var target := _find_hostile(26.0, 0.9, 1.35)
	if is_instance_valid(target):
		_spawn_hit_flash(target.global_position + Vector3.UP * 1.25)
		world_root.call("damage_hostile", target, 26.0)
		return "SIDEARM STUN HIT  |  CELLS: " + str(int(GameState.inventory.get("Stun Rifle Cells", 0)))
	return "SIDEARM PULSE FIRED — NO HOSTILE HIT  |  CELLS: " + str(int(GameState.inventory.get("Stun Rifle Cells", 0)))

func _find_hostile(max_range: float, lateral_limit: float, aim_height: float) -> Node3D:
	var direction := -player.global_basis.z.normalized()
	var origin := player.global_position + Vector3.UP * aim_height
	var nearest: Node3D
	var nearest_forward := max_range + 1.0
	for candidate in get_tree().get_nodes_in_group("combat_hostiles"):
		if not is_instance_valid(candidate):
			continue
		var target_point: Vector3 = candidate.global_position + Vector3.UP * 1.25
		var offset := target_point - origin
		var forward_distance := offset.dot(direction)
		if forward_distance <= 0.0 or forward_distance > max_range:
			continue
		var lateral_distance := (offset - direction * forward_distance).length()
		if lateral_distance <= lateral_limit and forward_distance < nearest_forward:
			nearest = candidate as Node3D
			nearest_forward = forward_distance
	return nearest

func _update_weapon_visibility() -> void:
	if not is_instance_valid(weapon_mount):
		return
	var bow := weapon_mount.get_node_or_null("BowModel") as Node3D
	var rifle := weapon_mount.get_node_or_null("StunRifleModel") as Node3D
	var sidearm := weapon_mount.get_node_or_null("StunSidearmModel") as Node3D
	var knife := weapon_mount.get_node_or_null("FieldKnifeModel") as Node3D
	if is_instance_valid(bow):
		bow.visible = weapon_index == 1
	if is_instance_valid(rifle):
		rifle.visible = weapon_index == 2
	if is_instance_valid(sidearm):
		sidearm.visible = weapon_index == 3
	if is_instance_valid(knife):
		knife.visible = weapon_index == 4
