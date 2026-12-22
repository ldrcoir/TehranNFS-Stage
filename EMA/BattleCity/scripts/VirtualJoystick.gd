extends Control
class_name VirtualJoystick

## High quality virtual joystick optimized for mobile tank control
## Supports both touch and mouse for testing

signal joystick_moved(direction: Vector2)
signal joystick_released

@export var base_radius: float = 80.0
@export var knob_radius: float = 35.0
@export var deadzone: float = 0.15
@export var return_speed: float = 12.0

var _touch_index: int = -1
var _base_center: Vector2
var _knob_position: Vector2
var _direction: Vector2 = Vector2.ZERO
var _is_active: bool = false

func _ready() -> void:
	_base_center = size / 2.0
	_knob_position = _base_center
	mouse_filter = Control.MOUSE_FILTER_STOP

func _draw() -> void:
	# Outer base ring
	draw_circle(_base_center, base_radius, Color(0.15, 0.15, 0.18, 0.65))
	draw_arc(_base_center, base_radius, 0, TAU, 64, Color(0.4, 0.75, 1.0, 0.9), 3.0)
	
	# Inner deadzone circle
	draw_circle(_base_center, base_radius * deadzone, Color(0.2, 0.2, 0.25, 0.4))
	
	# Direction indicator line when active
	if _is_active and _direction.length() > deadzone:
		var end_pos = _base_center + _direction * base_radius * 0.85
		draw_line(_base_center, end_pos, Color(0.3, 0.9, 1.0, 0.5), 2.0)
	
	# Knob
	var knob_color = Color(0.25, 0.85, 1.0, 0.95) if _is_active else Color(0.7, 0.75, 0.8, 0.85)
	draw_circle(_knob_position, knob_radius, knob_color)
	draw_arc(_knob_position, knob_radius, 0, TAU, 48, Color(1, 1, 1, 0.6), 2.5)
	
	# Center dot
	draw_circle(_knob_position, 8.0, Color(1, 1, 1, 0.9))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event)
	elif event is InputEventMouseMotion and _is_active:
		_handle_mouse_motion(event)

func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed and _touch_index == -1:
		var local_pos = event.position
		if local_pos.distance_to(_base_center) <= base_radius * 1.4:
			_touch_index = event.index
			_is_active = true
			_update_knob(local_pos)
			accept_event()
	elif not event.pressed and event.index == _touch_index:
		_release()
		accept_event()

func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == _touch_index:
		_update_knob(event.position)
		accept_event()

func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _touch_index == -1:
			var local_pos = event.position
			if local_pos.distance_to(_base_center) <= base_radius * 1.4:
				_touch_index = 0
				_is_active = true
				_update_knob(local_pos)
				accept_event()
		elif not event.pressed and _touch_index == 0:
			_release()
			accept_event()

func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if _touch_index == 0:
		_update_knob(event.position)
		accept_event()

func _update_knob(local_pos: Vector2) -> void:
	var offset = local_pos - _base_center
	var dist = offset.length()
	
	if dist > base_radius:
		offset = offset.normalized() * base_radius
		dist = base_radius
	
	_knob_position = _base_center + offset
	
	if dist > base_radius * deadzone:
		_direction = offset / base_radius
	else:
		_direction = Vector2.ZERO
	
	joystick_moved.emit(_direction)
	queue_redraw()

func _release() -> void:
	_touch_index = -1
	_is_active = false
	_direction = Vector2.ZERO
	joystick_released.emit()
	queue_redraw()

func _process(delta: float) -> void:
	if not _is_active:
		_knob_position = _knob_position.lerp(_base_center, return_speed * delta)
		queue_redraw()

func get_direction() -> Vector2:
	return _direction

func is_active() -> bool:
	return _is_active
