extends CharacterBody3D

@export var max_forward_speed := 13.0
@export var max_reverse_speed := 5.0
@export var acceleration := 7.0
@export var braking_rate := 11.0
@export var steering_rate := 1.15
@export var gravity := 24.0

var throttle_input := 0.0
var steering_input := 0.0
var current_speed := 0.0
var is_occupied := false
var tyre_nodes: Array[Node3D] = []

func _ready() -> void:
	refresh_components()

func refresh_components() -> void:
	tyre_nodes.clear()
	for node in find_children("*", "Node3D", true, false):
		var node_name := str(node.name).to_lower()
		if node_name.begins_with("tyre") or node_name.begins_with("wheel_"):
			if node is Node3D:
				tyre_nodes.append(node as Node3D)

func set_occupied(active: bool) -> void:
	is_occupied = active
	if not active:
		throttle_input = 0.0
		steering_input = 0.0
		current_speed = 0.0

func set_drive_input(throttle: float, steering: float) -> void:
	throttle_input = clampf(throttle, -1.0, 1.0)
	steering_input = clampf(steering, -1.0, 1.0)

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

	if throttle > 0.0:
		current_speed = move_toward(current_speed, throttle * max_forward_speed, acceleration * delta)
	elif throttle < 0.0:
		current_speed = move_toward(current_speed, throttle * max_reverse_speed, acceleration * delta)
	else:
		current_speed = move_toward(current_speed, 0.0, braking_rate * delta)

	var speed_factor := clampf(absf(current_speed) / max_forward_speed, 0.0, 1.0)
	rotation.y -= steering * steering_rate * speed_factor * delta * signf(current_speed if absf(current_speed) > 0.1 else 1.0)
	var forward := -global_transform.basis.z
	velocity.x = forward.x * current_speed
	velocity.z = forward.z * current_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.2
	move_and_slide()

	for tyre in tyre_nodes:
		if is_instance_valid(tyre):
			tyre.rotate_object_local(Vector3.RIGHT, current_speed * delta / 0.75)

func stop_vehicle() -> void:
	set_drive_input(0.0, 0.0)
	current_speed = move_toward(current_speed, 0.0, braking_rate * 0.5)
