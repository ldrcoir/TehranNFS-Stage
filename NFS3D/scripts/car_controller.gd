extends CharacterBody3D

@export var acceleration := 24.0
@export var reverse_acceleration := 11.0
@export var max_speed := 49.0
@export var brake_power := 38.0
@export var steering_rate := 1.8
@export var grip := 5.2
@export var drift_grip := 1.25
@export var turbo_multiplier := 1.42

var speed := 0.0
var speed_kmh: float:
	get:
		return abs(speed) * 3.6
var steer_input := 0.0
var throttle_input := 0.0
var brake_input := 0.0
var handbrake_input := false
var turbo_input := false
var heading := 0.0
var lateral_velocity := 0.0

func _physics_process(delta: float) -> void:
	_read_input()
	var accel := acceleration
	if turbo_input and throttle_input > 0.1:
		accel *= turbo_multiplier
		speed = move_toward(speed, max_speed * (turbo_multiplier if turbo_input else 1.0), accel * delta)
	elif throttle_input > 0.0:
		speed = move_toward(speed, max_speed, accel * throttle_input * delta)
	elif brake_input > 0.0:
		if speed > 1.0:
			speed = move_toward(speed, 0.0, brake_power * brake_input * delta)
		else:
			speed = move_toward(speed, -max_speed * 0.25, reverse_acceleration * brake_input * delta)
	else:
		speed = move_toward(speed, 0.0, 4.5 * delta)

	var steer_strength := clamp(abs(speed) / 12.0, 0.12, 1.0)
	var direction_sign := 1.0 if speed >= 0.0 else -1.0
	heading -= steer_input * steering_rate * steer_strength * direction_sign * delta
	rotation.y = heading
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var target_lateral := steer_input * abs(speed) * (0.32 if handbrake_input else 0.10)
	lateral_velocity = lerp(lateral_velocity, target_lateral, clamp((drift_grip if handbrake_input else grip) * delta, 0.0, 1.0))
	var desired_velocity := forward * speed + right * lateral_velocity
	velocity.x = desired_velocity.x
	velocity.z = desired_velocity.z
	velocity.y -= 24.0 * delta
	move_and_slide()
	if is_on_floor():
		velocity.y = 0.0
	# Keep the arcade prototype recoverable if the player leaves the test area.
	if global_position.y < -12.0:
		global_position = Vector3(0, 2, 65)
		velocity = Vector3.ZERO
		speed = 0.0

func _read_input() -> void:
	var left := Input.is_action_pressed("steer_left") or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A)
	var right := Input.is_action_pressed("steer_right") or Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)
	steer_input = float(right) - float(left)
	throttle_input = float(Input.is_action_pressed("accelerate") or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	brake_input = float(Input.is_action_pressed("brake") or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	handbrake_input = Input.is_action_pressed("handbrake") or Input.is_key_pressed(KEY_SPACE)
	turbo_input = Input.is_action_pressed("turbo") or Input.is_key_pressed(KEY_SHIFT)
