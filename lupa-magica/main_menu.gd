extends Node


func _on_play_button_pressed() -> void:
	Game.start_game()


func _on_quit_button_pressed() -> void:
	get_tree().quit(67)
