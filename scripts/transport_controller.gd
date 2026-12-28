extends CharacterBody3D

@export_enum("horse", "boat", "plane") var transport_mode := "horse"
@export var max_forward_speed := 10.0
@export var max_reverse_speed := 2.5
@export var acceleration := 5.5
@export var braking_rate := 8.0
@export var steering_rate := 1.25
@export var gravity := 24.0
@export var surface_height := -1.0
@export var vertical_speed := 7.0

var throttle_input := 0.0
var steering_input := 0.0
var vertical_input := 0.0
var current_speed := 0.0
var is_occupied := false
var sprint_requested := false
var jump_requested := false
var flight_pitch := 0.0
var bob_clock := 0.0

func set_occupied(active: bool) -> void:
	is_occupied = active
	if not active:
		throttle_input = 0.0
		steering_input = 0.0
		vertical_input = 0.0
		sprint_requested = false
		current_speed = 0.0
		velocity = Vector3.ZERO

func set_drive_input(throttle: float, steering: float) -> void:
	throttle_input = clampf(throttle, -1.0, 1.0)
	steering_input = clampf(steering, -1.0, 1.0)

func set_vertical_input(value: float) -> void:
	vertical_input = clampf(value, -1.0, 1.0)

func set_sprint(active: bool) -> void:
	sprint_requested = active

func request_jump() -> void:
	jump_requested = true

func get_transport_speed() -> float:
	return current_speed

func _physics_process(delta: float) -> void:
	if not is_occupied:
		return
	var keyboard_throttle := 0.0
	var keyboard_steering := 0.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		keyboard_throttle += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		keyboard_throttle -= 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		keyboard_steering -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		keyboard_steering += 1.0
	var throttle := keyboard_throttle if absf(keyboard_throttle) > 0.01 else throttle_input
	var steering := keyboard_steering if absf(keyboard_steering) > 0.01 else steering_input

	var mode_speed := max_forward_speed
	if transport_mode == "horse" and sprint_requested:
		mode_speed *= 1.42
	if throttle > 0.0:
		current_speed = move_toward(current_speed, throttle * mode_speed, acceleration * delta)
	elif throttle < 0.0:
		current_speed = move_toward(current_speed, throttle * max_reverse_speed, acceleration * delta)
	else:
		current_speed = move_toward(current_speed, 0.0, braking_rate * delta)

	var steer_factor := clampf(absf(current_speed) / maxf(mode_speed, 0.1), 0.0, 1.0)
	var direction_sign := signf(current_speed) if absf(current_speed) > 0.1 else 1.0
	rotation.y -= steering * steering_rate * steer_factor * delta * direction_sign
	var forward := -global_transform.basis.z
	velocity.x = forward.x * current_speed
	velocity.z = forward.z * current_speed

	match transport_mode:
		"horse":
			if not is_on_floor():
				velocity.y -= gravity * delta
			else:
				velocity.y = -0.18
			if jump_requested and is_on_floor():
				velocity.y = 6.0
			move_and_slide()
		"boat":
			bob_clock += delta
			velocity.y = 0.0
			move_and_slide()
			global_position.y = surface_height + sin(bob_clock * 1.8) * 0.035
			rotation.z = lerpf(rotation.z, -steering * 0.035 * steer_factor, 1.0 - exp(-delta * 4.0))
		"plane":
			velocity.y = move_toward(velocity.y, vertical_input * vertical_speed, acceleration * delta)
			if absf(vertical_input) < 0.05:
				velocity.y = move_toward(velocity.y, 0.0, delta * 1.6)
				if is_on_floor():
					velocity.y = -0.18
				else:
					velocity.y -= gravity * delta * 0.25
			move_and_slide()
			var pitch_target := -vertical_input * 0.22
			rotation.x = lerpf(rotation.x, pitch_target, 1.0 - exp(-delta * 2.8))
			rotation.z = lerpf(rotation.z, -steering * 0.32 * steer_factor, 1.0 - exp(-delta * 2.8))

	jump_requested = false

func stop_transport() -> void:
	throttle_input = 0.0
	steering_input = 0.0
	vertical_input = 0.0
	current_speed = move_toward(current_speed, 0.0, braking_rate)
