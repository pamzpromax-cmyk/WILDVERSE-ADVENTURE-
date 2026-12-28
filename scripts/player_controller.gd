extends CharacterBody3D

@export var move_speed := 7.0
@export var sprint_multiplier := 1.55
@export var turn_speed := 9.0
@export var jump_velocity := 8.5
var move_input := Vector2.ZERO
var sprint_requested := false
var jump_requested := false
var stamina := 100.0
var gravity := 24.0

func _ready() -> void:
	stamina = clampf(GameState.player_stamina, 0.0, 100.0)

func set_move_input(value: Vector2) -> void:
	move_input = value

func set_sprint(active: bool) -> void:
	sprint_requested = active

func request_jump() -> void:
	jump_requested = true

func get_stamina() -> float:
	return stamina

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.2

	var keyboard_input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_key_pressed(KEY_A):
		keyboard_input.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		keyboard_input.x += 1.0
	if Input.is_key_pressed(KEY_W):
		keyboard_input.y -= 1.0
	if Input.is_key_pressed(KEY_S):
		keyboard_input.y += 1.0
	keyboard_input = keyboard_input.limit_length(1.0)
	var input_direction := move_input if move_input.length() > 0.01 else keyboard_input
	var direction := (global_transform.basis.x * input_direction.x) + (-global_transform.basis.z * input_direction.y)
	direction.y = 0.0
	direction = direction.normalized()

	var moving := direction.length() > 0.05
	var sprinting := sprint_requested and moving and stamina > 1.0
	var speed := move_speed * (sprint_multiplier if sprinting else 1.0)
	if sprinting:
		stamina = maxf(0.0, stamina - delta * 20.0)
	else:
		stamina = minf(100.0, stamina + delta * 12.0)
	GameState.player_stamina = stamina

	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	if (jump_requested or Input.is_action_just_pressed("ui_accept")) and is_on_floor():
		velocity.y = jump_velocity
	jump_requested = false

	if moving:
		var target_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)

	move_and_slide()
