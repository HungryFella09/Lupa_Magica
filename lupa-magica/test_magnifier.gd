extends Node2D

@onready var square1_root: Node2D = $SquaresBoard/Square
@onready var square1: Node2D = $SquaresBoard/Square/RotatableSquare
@onready var square2_root: Node2D = $SquaresBoard/Square2
@onready var square2: Node2D = $SquaresBoard/Square2/RotatableSquare
@onready var answer_circle: Node2D = $AnswerCircle
@onready var answer_checker: AnswerChecker = $AnswerChecker

var _sq1_pair_pos: Vector2
var _center_pos: Vector2


func _ready() -> void:
	_sq1_pair_pos = square1_root.position
	_center_pos = (square1_root.position + square2_root.position) * 0.5

	if Game.current_level <= 2:
		_setup_single_square_level(Game.current_level == 1)
	else:
		_setup_double_square_level()

	_update_active_squares()


func _update_active_squares() -> void:
	var active: Array[Node2D] = []
	var roots: Array[Node2D] = [square1_root, square2_root]
	for root in roots:
		if root.visible:
			var sq: Node2D = root.get_node_or_null("RotatableSquare") as Node2D
			if sq and sq.visible:
				active.append(sq)
	answer_checker.squares.assign(active)


func _setup_single_square_level(two_colors: bool) -> void:
	square1_root.visible = true
	square2_root.visible = false
	square1_root.position = _center_pos

	var pool: Array[Color] = Game.PALETTE.duplicate()
	pool.shuffle()
	var cols: Array[Color] = [pool[0], pool[1], pool[2], pool[3]]
	square1.set_colors(cols)

	if two_colors:
		_set_random_two_colors_in_square(cols, square1)
	else:
		_rotate_times(square1, randi_range(1, 3))
		answer_circle.set_four_colors(cols[1], cols[2], cols[3], cols[0])


func _setup_double_square_level() -> void:
	square1_root.visible = true
	square2_root.visible = true
	square1_root.position = _sq1_pair_pos

	var pool: Array[Color] = Game.PALETTE.duplicate()
	pool.shuffle()
	var cols1: Array[Color] = [pool[0], pool[1], pool[2], pool[3]]
	var cols2: Array[Color] = [pool[4], pool[5], pool[6], pool[7]]
	square1.set_colors(cols1)
	square2.set_colors(cols2)

	var use_two_colors: bool = (randi() % 2 == 0)
	var source: int = randi() % 3

	if use_two_colors:
		match source:
			0:
				_set_random_two_colors_in_square(cols1, square1)
				_rotate_times(square2, randi_range(1, 3))
			1:
				_set_random_two_colors_in_square(cols2, square2)
				_rotate_times(square1, randi_range(1, 3))
			2:
				# Vertical: first = DREAPTA (TL din Square2), second = STANGA (TR din Square)
				answer_circle.set_two_colors(cols2[0], cols1[1], false)
				var rot1: int = randi_range(1, 3)
				var rot2: int = randi_range(1, 3)
				if rot1 == 1 and rot2 == 3:
					rot2 = randi_range(1, 2)
				_rotate_times(square1, rot1)
				_rotate_times(square2, rot2)
	else:
		match source:
			0:
				answer_circle.set_four_colors(cols1[1], cols1[2], cols1[3], cols1[0])
			1:
				answer_circle.set_four_colors(cols2[1], cols2[2], cols2[3], cols2[0])
			2:
				answer_circle.set_four_colors(cols2[0], cols2[3], cols1[2], cols1[1])
		_rotate_times(square1, randi_range(1, 3))
		_rotate_times(square2, randi_range(1, 3))


func _set_random_two_colors_in_square(cols: Array[Color], target_square: Node2D) -> void:
	var idx: int = randi() % 4
	var a: Color = cols[idx]
	var b: Color = cols[(idx + 1) % 4]
	var horizontal: bool = (randi() % 2 == 0)
	var flip: bool = (randi() % 2 == 0)

	var first: Color = a if flip else b
	var second: Color = b if flip else a
	answer_circle.set_two_colors(first, second, horizontal)

	var solved_a_pos: int = (2 if flip else 0) + (1 if horizontal else 0)
	var rot: int = posmod(solved_a_pos - idx + randi_range(1, 3), 4)
	_rotate_times(target_square, rot)


func _rotate_times(target_square: Node2D, steps: int) -> void:
	for i in range(steps):
		target_square.rotate_cw()
