extends Control

func _ready() -> void:
	# Focus on start button if exists
	pass

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/RaceStage.tscn")

func _on_quit_button_pressed() -> void:
	get_tree().quit()
