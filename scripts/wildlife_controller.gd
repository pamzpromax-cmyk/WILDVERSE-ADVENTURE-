extends Node3D

@export var wander_radius := 5.0
@export var move_speed := 1.2
var home_position := Vector3.ZERO
var destination := Vector3.ZERO
var visual_root: Node3D
var wait_time := 0.0

func _ready() -> void:
	home_position = global_position
	visual_root = get_node_or_null("VisualRoot") as Node3D
	if visual_root == null:
		visual_root = get_node_or_null("RealisticModel") as Node3D
	if name == "RiverHippo":
		wander_radius = 2.0
		move_speed = 0.32
	_choose_destination()

func _process(delta: float) -> void:
	wait_time -= delta
	var flat_target := Vector3(destination.x, global_position.y, destination.z)
	var offset := flat_target - global_position
	if offset.length() > 0.35:
		var direction := offset.normalized()
		global_position += direction * move_speed * delta
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 2.0)
	else:
		if wait_time <= 0.0:
			_choose_destination()
	if visual_root:
		visual_root.position.y = sin(Time.get_ticks_msec() * 0.003) * 0.035

func _choose_destination() -> void:
	var angle := randf() * TAU
	var radius := randf_range(1.0, wander_radius)
	destination = home_position + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
	wait_time = randf_range(1.0, 3.5)
