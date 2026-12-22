extends Camera3D

@export var follow_distance := 9.0
@export var follow_height := 4.2
@export var smoothing := 5.5
var target: Node3D

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var back := target.global_transform.basis.z
	var desired := target.global_position + back * follow_distance + Vector3.UP * follow_height
	global_position = global_position.lerp(desired, 1.0 - exp(-smoothing * delta))
	look_at(target.global_position + Vector3.UP * 1.0, Vector3.UP)
