extends CharacterBody3D

@export var move_speed := 7.0
@export var turn_speed := 9.0
var move_input := Vector2.ZERO
var gravity := 24.0

func set_move_input(value: Vector2) -> void:
	move_input = value

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.2

	var direction := (global_transform.basis.x * move_input.x) + (-global_transform.basis.z * move_input.y)
	direction.y = 0.0
	direction = direction.normalized()

	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed

	if direction.length() > 0.05:
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)

	move_and_slide()
