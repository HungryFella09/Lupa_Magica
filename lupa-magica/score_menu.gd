extends Control

@onready var stars: Array[TextureRect] = [
	$Background/StarPanel/Star1,
	$Background/StarPanel/Star2,
	$Background/StarPanel/Star3
]

func _ready() -> void:
	var earned: int = Game.last_level_stars
	for i in range(stars.size()):
		stars[i].visible = i < earned

func _on_next_button_pressed() -> void:
	Game.start_next_step()
