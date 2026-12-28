extends Node3D

var rest_y := 0.0

func _ready() -> void:
	rest_y = position.y

func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	var moving := false
	var parent_node := get_parent()
	if parent_node is CharacterBody3D:
		var body := parent_node as CharacterBody3D
		moving = Vector2(body.velocity.x, body.velocity.z).length() > 0.35

	var speed := 9.0 if moving else 1.8
	var amount := 0.34 if moving else 0.025
	var leg_index := 0
	var arm_index := 0
	for part in get_children():
		if part is MeshInstance3D:
			if str(part.name).contains("Leg"):
				part.rotation.x = sin(t * speed + float(leg_index) * PI) * amount
				leg_index += 1
			elif part.name.contains("Arm"):
				part.rotation.x = sin(t * speed + float(arm_index) * PI + PI) * amount * 0.65
				arm_index += 1
	position.y = rest_y + sin(t * 2.0) * 0.025
