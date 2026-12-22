extends VehicleBody3D

@export var max_engine_force: float = 300.0
@export var max_brake_force: float = 50.0
@export var max_steering: float = 0.4
@export var steering_speed: float = 5.0

var current_steering: float = 0.0

func _physics_process(delta: float) -> void:
	var engine = 0.0
	var brake = 0.0
	
	if Input.is_action_pressed("accelerate"):
		engine = max_engine_force
	if Input.is_action_pressed("brake"):
		brake = max_brake_force
		engine = 0.0
	
	engine_force = engine
	brake = brake
	
	var steer_target = 0.0
	if Input.is_action_pressed("steer_left"):
		steer_target = max_steering
	elif Input.is_action_pressed("steer_right"):
		steer_target = -max_steering
	
	current_steering = move_toward(current_steering, steer_target, steering_speed * delta)
	steering = current_steering
