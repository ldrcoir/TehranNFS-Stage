extends Node2D
class_name GameManager

## Main game controller for Battle City EMA

@export var enemy_scene: PackedScene
@export var max_enemies_on_screen: int = 4
@export var total_enemies_per_stage: int = 20

var enemies_spawned: int = 0
var enemies_alive: int = 0
var score: int = 0
var stage: int = 1

@onready var player: PlayerTank = $PlayerTank
@onready var joystick: VirtualJoystick = $UI/VirtualJoystick
@onready var fire_button: TouchScreenButton = $UI/FireButton
@onready var score_label: Label = $UI/ScoreLabel
@onready var lives_label: Label = $UI/LivesLabel
@onready var spawn_points: Array[Marker2D] = []

func _ready() -> void:
	add_to_group("game_manager")
	
	if joystick:
		joystick.joystick_moved.connect(_on_joystick_moved)
		joystick.joystick_released.connect(_on_joystick_released)
	
	if fire_button:
		fire_button.pressed.connect(_on_fire_pressed)
	
	if player:
		player.died.connect(_on_player_died)
		if not player.bullet_scene:
			player.bullet_scene = load("res://scenes/Bullet.tscn")
	
	for child in $SpawnPoints.get_children():
		if child is Marker2D:
			spawn_points.append(child)
	
	_update_ui()
	for i in range(2):
		_spawn_enemy()

func _on_joystick_moved(dir: Vector2) -> void:
	if player:
		player.set_move_direction(dir)

func _on_joystick_released() -> void:
	if player:
		player.set_move_direction(Vector2.ZERO)

func _on_fire_pressed() -> void:
	if player:
		player.request_fire()

func _on_player_died() -> void:
	lives_label.text = "GAME OVER"
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()

func on_enemy_destroyed() -> void:
	enemies_alive -= 1
	score += 100
	_update_ui()
	
	if enemies_spawned < total_enemies_per_stage:
		await get_tree().create_timer(1.2).timeout
		_spawn_enemy()
	elif enemies_alive <= 0:
		stage += 1
		enemies_spawned = 0
		score += 1000
		_update_ui()
		await get_tree().create_timer(2.0).timeout
		_spawn_enemy()

func _spawn_enemy() -> void:
	if enemies_alive >= max_enemies_on_screen:
		return
	if enemies_spawned >= total_enemies_per_stage:
		return
	if spawn_points.is_empty() or not enemy_scene:
		return
	
	var point = spawn_points[randi() % spawn_points.size()]
	var enemy = enemy_scene.instantiate()
	enemy.global_position = point.global_position
	add_child(enemy)
	enemies_spawned += 1
	enemies_alive += 1

func _update_ui() -> void:
	if score_label:
		score_label.text = "امتیاز: %d" % score
	if lives_label and player:
		lives_label.text = "جان: %d" % player.get_lives()
