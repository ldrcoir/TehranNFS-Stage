extends CharacterBody2D
class_name PlayerTank

## Player tank controller - optimized for virtual joystick + fire button

@export var move_speed: float = 180.0
@export var rotation_speed: float = 8.0
@export var bullet_scene: PackedScene
@export var fire_cooldown: float = 0.35

var _direction: Vector2 = Vector2.ZERO
var _can_fire: bool = true
var _facing: Vector2 = Vector2.UP
var _lives: int = 3
var _invincible: bool = false

@onready var sprite: Polygon2D = $TankBody
@onready var muzzle: Marker2D = $Muzzle
@onready var fire_timer: Timer = $FireTimer
@onready var invincible_timer: Timer = $InvincibleTimer

signal died
signal fired

func _ready() -> void:
	fire_timer.wait_time = fire_cooldown
	fire_timer.one_shot = true
	fire_timer.timeout.connect(_on_fire_timeout)
	invincible_timer.one_shot = true
	invincible_timer.timeout.connect(_on_invincible_end)
	add_to_group("player")

func set_move_direction(dir: Vector2) -> void:
	_direction = dir

func request_fire() -> void:
	if _can_fire and is_instance_valid(self):
		_fire()

func _physics_process(delta: float) -> void:
	if _direction.length() > 0.1:
		# Smooth rotation toward movement direction
		var target_angle = _direction.angle() + PI / 2.0
		rotation = lerp_angle(rotation, target_angle, rotation_speed * delta)
		_facing = Vector2.UP.rotated(rotation)
		
		velocity = _direction.normalized() * move_speed
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
	
	# Keep inside play area (simple bounds)
	global_position.x = clamp(global_position.x, 40, 680)
	global_position.y = clamp(global_position.y, 40, 1100)

func _fire() -> void:
	if not bullet_scene:
		return
	_can_fire = false
	fire_timer.start()
	
	var bullet = bullet_scene.instantiate()
	bullet.global_position = muzzle.global_position
	bullet.direction = _facing
	bullet.is_player_bullet = true
	get_parent().add_child(bullet)
	fired.emit()

func _on_fire_timeout() -> void:
	_can_fire = true

func take_damage() -> void:
	if _invincible:
		return
	_lives -= 1
	if _lives <= 0:
		died.emit()
		queue_free()
	else:
		_invincible = true
		invincible_timer.start(2.0)
		modulate.a = 0.5

func _on_invincible_end() -> void:
	_invincible = false
	modulate.a = 1.0

func get_lives() -> int:
	return _lives
