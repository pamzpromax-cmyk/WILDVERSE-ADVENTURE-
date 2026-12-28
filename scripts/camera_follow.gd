extends Camera3D

@export var follow_offset := Vector3(0.0, 3.8, 8.2)
@export var look_height := 1.55
@export var follow_speed := 7.5
var follow_target: Node3D

func _ready() -> void:
	if is_instance_valid(follow_target):
		global_position = follow_target.global_position + follow_target.global_basis * follow_offset
		look_at(follow_target.global_position + Vector3.UP * look_height, Vector3.UP)

func _process(delta: float) -> void:
	if not is_instance_valid(follow_target):
		return
	var desired_position := follow_target.global_position + follow_target.global_basis * follow_offset
	var blend: float = 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(desired_position, blend)
	look_at(follow_target.global_position + Vector3.UP * look_height, Vector3.UP)
