extends CanvasLayer

var speed_label: Label
var time_label: Label
var checkpoint_label: Label
var help_label: Label

func build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	speed_label = _label(root, "000 KM/H", Vector2(30, 26), 38)
	time_label = _label(root, "00:00.0", Vector2(32, 78), 22)
	checkpoint_label = _label(root, "CHECKPOINT 1/4", Vector2(32, 108), 18)
	help_label = _label(root, "WASD / ARROWS  •  SPACE DRIFT  •  SHIFT TURBO", Vector2(32, 148), 15)
	help_label.modulate = Color(1, 1, 1, 0.78)
	_make_button(root, "◀", Vector2(30, -150), Vector2(90, 90), "steer_left", false, true)
	_make_button(root, "▶", Vector2(130, -150), Vector2(90, 90), "steer_right", false, true)
	_make_button(root, "BRAKE", Vector2(-220, -150), Vector2(90, 65), "brake", true, false)
	_make_button(root, "GAS", Vector2(-120, -150), Vector2(90, 90), "accelerate", true, false)
	_make_button(root, "DRIFT", Vector2(-320, -150), Vector2(82, 65), "handbrake", true, false)
	_make_button(root, "N₂O", Vector2(-120, -250), Vector2(90, 65), "turbo", true, false)

func _label(parent: Control, value: String, pos: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	parent.add_child(label)
	return label

func _make_button(parent: Control, caption: String, offset: Vector2, size: Vector2, action: String, bottom_right: bool, _is_steering: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.size = size
	button.add_theme_font_size_override("font_size", 22 if caption.length() < 4 else 15)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(Color(0.08, 0.12, 0.17, 0.72)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.65, 0.12, 0.12, 0.9)))
	button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if bottom_right else Control.PRESET_BOTTOM_LEFT)
	button.position = offset
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(1, 1, 1, 0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	return style

func update_race(speed_kmh: float, elapsed: float, current_checkpoint: int, total: int) -> void:
	if speed_label:
		speed_label.text = "%03d KM/H" % int(speed_kmh)
	if time_label:
		time_label.text = "%02d:%04.1f" % [int(elapsed / 60.0), fmod(elapsed, 60.0)]
	if checkpoint_label:
		checkpoint_label.text = "CHECKPOINT %d/%d" % [current_checkpoint, total]
