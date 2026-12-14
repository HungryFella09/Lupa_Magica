extends Node
@onready var current_level:int
@onready var max_level:int = 3

func start_game() -> void:
	current_level = 0
	get_tree().change_scene_to_file("res://test_magnifier.tscn")

func start_math_check() -> void:
	get_tree().change_scene_to_file("res://arithmetic_operation.tscn")
	
func start_level() -> void:
	if current_level <= max_level:
		print("current level = "+str(current_level))
		get_tree().change_scene_to_file("res://test_magnifier.tscn")
	else:
		print("Inca nu avem nivelul "+str(current_level))
		current_level = 0
func on_level_finished() -> void:
	current_level += 1
	start_math_check()
