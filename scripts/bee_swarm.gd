extends Node3D

@export var orbit_radius := 0.8
@export var orbit_speed := 2.0
var bee_nodes: Array[Node3D] = []

func _ready() -> void:
	for child in get_children():
		if child is Node3D:
			bee_nodes.append(child)

func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	for i in range(bee_nodes.size()):
		var angle: float = t * orbit_speed + float(i) * TAU / maxf(1.0, float(bee_nodes.size()))
		bee_nodes[i].position = Vector3(cos(angle) * orbit_radius, 0.45 + sin(t * 3.0 + i) * 0.18, sin(angle) * orbit_radius)
		bee_nodes[i].rotation.z = sin(t * 8.0 + i) * 0.35
