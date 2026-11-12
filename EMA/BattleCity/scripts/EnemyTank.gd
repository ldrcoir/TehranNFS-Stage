extends CharacterBody2D
class_name EnemyTank

@export var move_speed: float = 110.0
@export var fire_interval: float = 1.4
@export var bullet_scene: PackedScene
@export var health: int = 1

var _direction: Vector2 = Vector2.DOWN
var _change_dir_timer: float = 0.0
var _fire_timer: float = 0.0

@onready var muzzle: Marker2D = $Muzzle

func _ready() -> void:
	add_to_group("enemy")
	_pick_new_direction()
	if not bullet_scene:
		bullet_scene = load("res://scenes/Bullet.tscn")

func _physics_process(delta: float) -> void:
	_change_dir_timer -= delta
	_fire_timer -= delta
	
	if _change_dir_timer <= 0:
		_pick_new_direction()
	
	velocity = _direction * move_speed
	move_and_slide()
	
	# Bounce on walls / edges
	if get_slide_collision_count() > 0 or global_position.x < 30 or global_position.x > 690 or global_position.y < 30 or global_position.y > 1050:
		_pick_new_direction()
	
	rotation = _direction.angle() + PI / 2.0
	
	if _fire_timer <= 0:
		_try_fire()
		_fire_timer = fire_interval + randf_range(-0.3, 0.4)

func _pick_new_direction() -> void:
	var dirs = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
	_direction = dirs[randi() % dirs.size()]
	_change_dir_timer = randf_range(0.8, 2.2)

func _try_fire() -> void:
	if not bullet_scene:
		return
	var bullet = bullet_scene.instantiate()
	bullet.global_position = muzzle.global_position
	bullet.direction = _direction
	bullet.is_player_bullet = false
	get_parent().add_child(bullet)

func take_damage() -> void:
	health -= 1
	if health <= 0:
		queue_free()
		if get_tree().has_group("game_manager"):
			get_tree().call_group("game_manager", "on_enemy_destroyed")
