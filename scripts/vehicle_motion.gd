extends Node3D

@export var flight_mode := false
@export var drift_radius := 4.0
@export var bob_amplitude := 0.12
var origin := Vector3.ZERO

func _ready() -> void:
	origin = position

func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	if flight_mode:
		position = origin + Vector3(sin(t * 0.34) * drift_radius, sin(t * 1.1) * 0.75, cos(t * 0.34) * drift_radius * 0.5)
		rotation.y = -sin(t * 0.34) * 0.16
	else:
		position.y = origin.y + sin(t * 1.8) * bob_amplitude
		rotation.z = sin(t * 1.8) * 0.018
