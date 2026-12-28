extends Node3D

var world_root: Node3D
var velocity := Vector3.ZERO
var damage := 48.0
var remaining_life := 4.5
var spent := false

func _ready() -> void:
	_build_arrow_visual()

func configure(world: Node3D, direction: Vector3, damage_amount: float) -> void:
	world_root = world
	damage = damage_amount
	velocity = direction.normalized() * 34.0 + Vector3.UP * 2.2

func _physics_process(delta: float) -> void:
	if spent or not is_instance_valid(world_root):
		queue_free()
		return
	remaining_life -= delta
	if remaining_life <= 0.0:
		queue_free()
		return

	var previous := global_position
	velocity.y -= 12.0 * delta
	global_position += velocity * delta
	if velocity.length_squared() > 0.01:
		look_at(global_position + velocity, Vector3.UP)

	var segment := global_position - previous
	var segment_length_squared := maxf(segment.length_squared(), 0.0001)
	for candidate in world_root.get_tree().get_nodes_in_group("combat_hostiles"):
		if not is_instance_valid(candidate):
			continue
		var target_point: Vector3 = candidate.global_position + Vector3.UP * 1.25
		var fraction := clampf((target_point - previous).dot(segment) / segment_length_squared, 0.0, 1.0)
		var closest_point := previous + segment * fraction
		if target_point.distance_to(closest_point) <= 0.82:
			spent = true
			world_root.call("damage_hostile", candidate, damage)
			queue_free()
			return

func _build_arrow_visual() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.34, 0.19, 0.095)
	wood.roughness = 0.82
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.62, 0.66, 0.68)
	metal.metallic = 0.72
	metal.roughness = 0.28
	var feather := StandardMaterial3D.new()
	feather.albedo_color = Color(0.55, 0.16, 0.09)
	feather.roughness = 0.72

	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.014
	shaft_mesh.bottom_radius = 0.014
	shaft_mesh.height = 0.82
	shaft_mesh.radial_segments = 8
	var shaft := MeshInstance3D.new()
	shaft.name = "WoodShaft"
	shaft.mesh = shaft_mesh
	shaft.material_override = wood
	shaft.rotation.x = -PI * 0.5
	add_child(shaft)

	var tip_mesh := CylinderMesh.new()
	tip_mesh.top_radius = 0.0
	tip_mesh.bottom_radius = 0.045
	tip_mesh.height = 0.15
	tip_mesh.radial_segments = 8
	var tip := MeshInstance3D.new()
	tip.name = "MetalArrowhead"
	tip.mesh = tip_mesh
	tip.material_override = metal
	tip.position.z = -0.47
	tip.rotation.x = -PI * 0.5
	add_child(tip)

	for side in [-1.0, 1.0]:
		var feather_mesh := BoxMesh.new()
		feather_mesh.size = Vector3(0.075, 0.012, 0.13)
		var feather_piece := MeshInstance3D.new()
		feather_piece.name = "ArrowFletching"
		feather_piece.mesh = feather_mesh
		feather_piece.material_override = feather
		feather_piece.position = Vector3(side * 0.025, 0.0, 0.33)
		feather_piece.rotation.z = side * 0.3
		add_child(feather_piece)
