extends Control

@onready var fish_label: Label = $Background/MenuPanel/FishLabel

func _ready() -> void:
	fish_label.text = str(Game.last_fish_earned)

func _on_home_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
