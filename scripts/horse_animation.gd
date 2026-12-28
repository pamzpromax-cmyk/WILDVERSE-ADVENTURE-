extends Node3D

var gait_clock := 0.0
var leg_pivots: Array[Node3D] = []
var head: Node3D
var tail: Node3D

func _ready() -> void:
	for node in get_children():
		if node is Node3D and str(node.name).begins_with("LegPivot"):
			leg_pivots.append(node as Node3D)
	head = get_node_or_null("HorseHead") as Node3D
	tail = get_node_or_null("HorseTail") as Node3D

func _process(delta: float) -> void:
	var speed := 0.0
	var parent_node := get_parent()
	if parent_node is CharacterBody3D:
		var body := parent_node as CharacterBody3D
		speed = Vector2(body.velocity.x, body.velocity.z).length()
	var moving := speed > 0.35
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
