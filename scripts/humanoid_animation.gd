extends Node3D

var rest_y := 0.0
var animation_clock := 0.0
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var torso_mesh: MeshInstance3D
var torso_rest_scale := Vector3.ONE
var attack_pose := ""
var attack_pose_timer := 0.0
var imported_model: Node3D
var imported_animation_player: AnimationPlayer
var imported_attack_clip := ""

func _ready() -> void:
	rest_y = position.y
	imported_model = get_node_or_null("ImportedPlayerCharacter") as Node3D
	if imported_model:
		imported_animation_player = imported_model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	left_arm_pivot = get_node_or_null("ArmPivotLeft") as Node3D
	right_arm_pivot = get_node_or_null("ArmPivotRight") as Node3D
	left_leg_pivot = get_node_or_null("LegPivotLeft") as Node3D
	right_leg_pivot = get_node_or_null("LegPivotRight") as Node3D
	torso_mesh = get_node_or_null("ExplorerTorso") as MeshInstance3D
	if torso_mesh == null:
		torso_mesh = get_node_or_null("Torso") as MeshInstance3D
	if is_instance_valid(torso_mesh):
		torso_rest_scale = torso_mesh.scale

func request_attack(pose_name: String) -> void:
	attack_pose = pose_name
	attack_pose_timer = 0.24 if pose_name == "punch" else 0.32

func _process(delta: float) -> void:
	var horizontal_speed := 0.0
	var grounded := true
	var parent_node := get_parent()
	if parent_node is CharacterBody3D:
		var body := parent_node as CharacterBody3D
		horizontal_speed = Vector2(body.velocity.x, body.velocity.z).length()
		grounded = body.is_on_floor()

	if is_instance_valid(imported_model) and is_instance_valid(imported_animation_player):
		_update_imported_animation(horizontal_speed)
		return

	var moving := horizontal_speed > 0.35
	var sprinting := horizontal_speed > 8.4
	var stride_rate := 8.8 if sprinting else 7.0
	if moving:
		animation_clock += delta * stride_rate
	else:
		animation_clock += delta * 1.8

	var blend := clampf(horizontal_speed / 5.5, 0.0, 1.0) if grounded else 0.0
	var leg_amount := (0.42 if not sprinting else 0.62) * blend
	var arm_amount := (0.30 if not sprinting else 0.48) * blend
	var leg_swing := sin(animation_clock) * leg_amount
	var arm_swing := -sin(animation_clock) * arm_amount
	var left_leg_target := leg_swing
	var right_leg_target := -leg_swing
	var left_arm_target := arm_swing
	var right_arm_target := -arm_swing

	if not grounded:
		left_leg_target = 0.12
		right_leg_target = -0.12
		left_arm_target = -0.34
		right_arm_target = -0.34
	elif not moving:
		left_arm_target = sin(animation_clock) * 0.025
		right_arm_target = -left_arm_target

	attack_pose_timer = maxf(0.0, attack_pose_timer - delta)
	if attack_pose_timer > 0.0 and grounded:
		if attack_pose == "punch":
			right_arm_target = 1.12
		elif attack_pose == "knife":
			right_arm_target = 0.82
		elif attack_pose == "bow":
			left_arm_target = 0.68
			right_arm_target = 0.82
		elif attack_pose == "rifle" or attack_pose == "sidearm":
			left_arm_target = 0.28
			right_arm_target = 0.72

	var blend_speed := 1.0 - exp(-delta * 13.0)
	if is_instance_valid(left_leg_pivot):
		left_leg_pivot.rotation.x = lerpf(left_leg_pivot.rotation.x, left_leg_target, blend_speed)
	if is_instance_valid(right_leg_pivot):
		right_leg_pivot.rotation.x = lerpf(right_leg_pivot.rotation.x, right_leg_target, blend_speed)
	if is_instance_valid(left_arm_pivot):
		left_arm_pivot.rotation.x = lerpf(left_arm_pivot.rotation.x, left_arm_target, blend_speed)
		left_arm_pivot.rotation.z = lerpf(left_arm_pivot.rotation.z, -0.035, blend_speed)
	if is_instance_valid(right_arm_pivot):
		right_arm_pivot.rotation.x = lerpf(right_arm_pivot.rotation.x, right_arm_target, blend_speed)
		right_arm_pivot.rotation.z = lerpf(right_arm_pivot.rotation.z, 0.035, blend_speed)

	# Keep the older companion models animated while the player uses shoulder and hip pivots.
	var legacy_blend := maxf(blend, 0.08)
	var legacy_leg_index := 0
	var legacy_arm_index := 0
	for part in get_children():
		if part is MeshInstance3D:
			if str(part.name).contains("Leg"):
				part.rotation.x = sin(animation_clock + float(legacy_leg_index) * PI) * 0.32 * legacy_blend
				legacy_leg_index += 1
			elif str(part.name).contains("Arm"):
				part.rotation.x = sin(animation_clock + float(legacy_arm_index) * PI + PI) * 0.24 * legacy_blend
				legacy_arm_index += 1

	var idle_breath := sin(animation_clock * 0.5) * 0.008
	if is_instance_valid(torso_mesh):
		torso_mesh.scale.y = torso_rest_scale.y * (1.0 + idle_breath)
	var step_bounce := absf(sin(animation_clock * 2.0)) * 0.035 * blend if grounded and moving else 0.0
	var idle_sway := sin(animation_clock * 0.8) * 0.012 if not moving else 0.0
	position.y = rest_y + step_bounce + idle_sway

func _find_imported_clip(keywords: Array[String]) -> String:
	if not is_instance_valid(imported_animation_player):
		return ""
	for keyword in keywords:
		for animation_name in imported_animation_player.get_animation_list():
			if str(animation_name).to_lower().contains(keyword.to_lower()):
				return str(animation_name)
	return ""

func _update_imported_animation(horizontal_speed: float) -> void:
	var wanted := ""
	if attack_pose_timer > 0.0:
		if attack_pose == "punch" or attack_pose == "knife":
			wanted = _find_imported_clip(["punch", "melee", "attack"])
		elif attack_pose == "bow":
			wanted = _find_imported_clip(["aim", "shoot", "bow"])
		else:
			wanted = _find_imported_clip(["shoot", "fire", "aim"])
	if wanted.is_empty():
		if horizontal_speed > 0.35:
			wanted = _find_imported_clip(["walk"])
		else:
			wanted = _find_imported_clip(["idle", "stand"])
	if not wanted.is_empty():
		if imported_animation_player.current_animation != wanted:
			imported_animation_player.play(wanted, 0.22)
		imported_animation_player.speed_scale = 1.55 if horizontal_speed > 8.4 else 1.0
