extends Node2D

@onready var square: Node2D = $Square/RotatableSquare
@onready var answer_circle: Node2D = $AnswerCircle

func _ready() -> void:
	$AnswerChecker.squares.assign([$Square/RotatableSquare])

	var pool: Array[Color] = Game.PALETTE.duplicate()
	pool.shuffle()

	var cols: Array[Color] = [pool[0], pool[1], pool[2], pool[3]]
	square.set_colors(cols)

	# Rotim aleator (1..3 pasi de 90°) ca sa nu fie mereu in aceeasi pozitie
	var rotations: int = 1 + (randi() % 3)
	for i in range(rotations):
		square.rotate_cw()

	if Game.current_level == 1:
		# 2 culori adiacente din cele 4 ale patratului (merge si stanga/dreapta, si sus/jos)
		var idx: int = randi() % 4
		var a: Color = cols[idx]
		var b: Color = cols[(idx + 1) % 4]
		var horizontal: bool = (randi() % 2 == 0)
		var flip: bool = (randi() % 2 == 0)

		var first: Color = a if flip else b
		var second: Color = b if flip else a
		answer_circle.set_two_colors(first, second, horizontal)
	else:
		# Nivelul 2: toate 4 culorile.
		# In answer_circle, felia 0 e sus-dreapta (cols[1]), apoi in sens orar:
		answer_circle.set_four_colors(cols[1], cols[2], cols[3], cols[0])
