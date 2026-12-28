extends Node3D

var gait_clock := 0.0
var leg_pivots: Array[Node3D] = []
var head: Node3D
var tail: Node3D
var imported_horse: Node3D
var imported_animation_player: AnimationPlayer
var imported_animation_name := ""
var imported_bob := 0.0

func _ready() -> void:
	for node in get_children():
		if node is Node3D and str(node.name).begins_with("LegPivot"):
			leg_pivots.append(node as Node3D)
	head = get_node_or_null("HorseHead") as Node3D
	tail = get_node_or_null("HorseTail") as Node3D
	imported_horse = get_node_or_null("ImportedHorseModel") as Node3D
	if imported_horse:
		imported_animation_player = imported_horse.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if imported_animation_player:
			imported_animation_name = _find_animation(["idle"])
			if not imported_animation_name.is_empty():
				imported_animation_player.play(imported_animation_name)

func _process(delta: float) -> void:
	var speed := 0.0
	var parent_node := get_parent()
	if parent_node is CharacterBody3D:
		var body := parent_node as CharacterBody3D
		speed = Vector2(body.velocity.x, body.velocity.z).length()
	var moving := speed > 0.35
	_update_imported_gait(speed, delta)
	var cadence := 8.5 if speed > 8.0 else 5.8
	gait_clock += delta * (cadence if moving else 1.4)
	var stride := clampf(speed / 7.0, 0.0, 1.0)
	for index in range(leg_pivots.size()):
		var phase := gait_clock + (PI if index == 1 or index == 2 else 0.0)
		var target := sin(phase) * 0.42 * stride
		leg_pivots[index].rotation.x = lerpf(leg_pivots[index].rotation.x, target, 1.0 - exp(-delta * 10.0))
	if is_instance_valid(head):
		head.rotation.x = lerpf(head.rotation.x, sin(gait_clock * 0.5) * 0.035 * stride, 1.0 - exp(-delta * 5.0))
	if is_instance_valid(tail):
		tail.rotation.x = lerpf(tail.rotation.x, sin(gait_clock * 0.75) * 0.16, 1.0 - exp(-delta * 4.0))

func _find_animation(preferred: Array[String]) -> String:
	if not is_instance_valid(imported_animation_player):
		return ""
	var available := imported_animation_player.get_animation_list()
	for keyword in preferred:
		for animation_name in available:
			if str(animation_name).to_lower().contains(keyword):
				return str(animation_name)
	return ""

func _update_imported_gait(speed: float, delta: float) -> void:
	if not is_instance_valid(imported_horse):
		return
	var wanted := ""
	if speed < 0.35:
		wanted = _find_animation(["idle", "stand"])
	elif speed < 3.2:
		wanted = _find_animation(["walk"])
	elif speed < 6.2:
		wanted = _find_animation(["trot", "canter", "walk"])
	else:
		wanted = _find_animation(["gallop", "run", "canter", "trot"])
	if not wanted.is_empty() and is_instance_valid(imported_animation_player):
		if imported_animation_player.current_animation != wanted:
			imported_animation_player.play(wanted, 0.22)
	else:
		# Graceful fallback for a GLB exporter that stripped the animation tracks.
		imported_bob += delta * (9.0 if speed > 6.2 else (6.0 if speed > 0.35 else 1.5))
		imported_horse.position.y = sin(imported_bob) * 0.035 * clampf(speed / 6.0, 0.0, 1.0)
		imported_horse.rotation.z = sin(imported_bob * 0.5) * 0.018 * clampf(speed / 6.0, 0.0, 1.0)
