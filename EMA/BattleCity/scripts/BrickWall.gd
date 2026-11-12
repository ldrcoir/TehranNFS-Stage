extends StaticBody2D
class_name BrickWall

@export var hits_to_destroy: int = 2
var _hits: int = 0

@onready var visual: Polygon2D = $Visual

func _ready() -> void:
	add_to_group("wall")

func take_hit() -> void:
	_hits += 1
	# Visual feedback - darken
	visual.color = visual.color.darkened(0.25)
	if _hits >= hits_to_destroy:
		queue_free()
