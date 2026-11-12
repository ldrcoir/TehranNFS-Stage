extends Node3D

@onready var car: VehicleBody3D = $PlayerCar
@onready var timer_label: Label = $UI/TimerLabel
@onready var speed_label: Label = $UI/SpeedLabel

var race_time: float = 0.0
var race_started: bool = false

func _ready() -> void:
	race_started = true

func _process(delta: float) -> void:
	if race_started:
		race_time += delta
		timer_label.text = "زمان: %.1f ثانیه" % race_time
		
		if car:
			var speed_kmh = car.linear_velocity.length() * 3.6
			speed_label.text = "سرعت: %.0f کیلومتر بر ساعت" % speed_kmh

func _on_finish_area_body_entered(body: Node3D) -> void:
	if body == car:
		race_started = false
		timer_label.text = "پایان مسابقه! زمان نهایی: %.1f ثانیه" % race_time
