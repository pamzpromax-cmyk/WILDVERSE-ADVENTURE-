extends Node3D

@export var spin_speed := 16.0

func _process(delta: float) -> void:
	rotate_z(spin_speed * delta)
