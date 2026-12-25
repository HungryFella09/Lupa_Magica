extends Node


func _on_play_button_pressed() -> void:
	Game.start_game()


func _on_cat_button_pressed() -> void:
	get_tree().change_scene_to_file("res://inventory.tscn")
