extends Node3D

var rest_position := Vector3.ZERO
var phase := 0.0

func _ready() -> void:
	rest_position = position
	phase = randf() * TAU

func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	position.y = rest_position.y + sin(t * 1.8 + phase) * 0.035
