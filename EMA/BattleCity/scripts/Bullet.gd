extends Area2D
class_name Bullet

@export var speed: float = 420.0
var direction: Vector2 = Vector2.UP
var is_player_bullet: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	# Auto destroy after time
	get_tree().create_timer(3.0).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("wall"):
		if body.has_method("take_hit"):
			body.take_hit()
		queue_free()
	elif body.is_in_group("player") and not is_player_bullet:
		if body.has_method("take_damage"):
			body.take_damage()
		queue_free()
	elif body.is_in_group("enemy") and is_player_bullet:
		if body.has_method("take_damage"):
			body.take_damage()
		queue_free()
	elif body.is_in_group("base"):
		if body.has_method("destroy"):
			body.destroy()
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	# Bullet vs bullet
	if area is Bullet and area != self:
		queue_free()
		area.queue_free()
