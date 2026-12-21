extends Node

@export var max_level: int = 3
@export var fish_multiplier: int = 5

var current_level: int = 1
var mistakes_in_level: int = 0
var total_stars: int = 0
var last_level_stars: int = 0
var last_fish_earned: int = 0
var total_fish: int = 0
const PALETTE: Array[Color] = [
	Color("e63946"),
	Color("2a9d8f"),
	Color("f8a04eff"),
	Color("4d2ee0ff"),
	Color("f2cb37ff"),
	Color("9b5de5"),
	Color("ff66b2"),
	Color("009137ff"),
]

func start_game() -> void:
	current_level = 1
	mistakes_in_level = 0
	total_stars = 0
	last_level_stars = 0
	last_fish_earned = 0
	get_tree().change_scene_to_file("res://test_magnifier.tscn")

func register_mistake() -> void:
	mistakes_in_level += 1

func calculate_stars() -> int:
	if mistakes_in_level == 0:
		return 3
	elif mistakes_in_level <= 2:
		return 2
	elif mistakes_in_level <= 6:
		return 1
	else:
		return 0

func on_level_finished() -> void:
	get_tree().change_scene_to_file("res://arithmetic_operation.tscn")

func on_math_finished() -> void:
	last_level_stars = calculate_stars()
	total_stars += last_level_stars
	mistakes_in_level = 0
	get_tree().change_scene_to_file("res://score_menu.tscn")

func start_next_step() -> void:
	if current_level < max_level:
		current_level += 1
		get_tree().change_scene_to_file("res://test_magnifier.tscn")
	else:
		last_fish_earned = total_stars * fish_multiplier
		total_fish += last_fish_earned
		get_tree().change_scene_to_file("res://success_menu.tscn")
