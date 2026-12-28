extends Node3D

func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	var leg_index := 0
	for part in get_children():
		if part is MeshInstance3D:
			if str(part.name).contains("Leg"):
				part.rotation.x = sin(t * 5.2 + float(leg_index) * PI) * 0.22
				leg_index += 1
			elif part.name.contains("Tail"):
				part.rotation.x = sin(t * 2.1) * 0.16
			elif part.name.contains("Trunk"):
				part.rotation.z = sin(t * 1.4) * 0.08
