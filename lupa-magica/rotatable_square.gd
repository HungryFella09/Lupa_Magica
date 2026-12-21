extends Node2D

signal rotated(quadrant_colors: Array[Color])

@export var step_duration: float = 0.2

@onready var top_left: ColorRect = $TopLeft
@onready var top_right: ColorRect = $TopRight
@onready var bottom_left: ColorRect = $BottomLeft
@onready var bottom_right: ColorRect = $BottomRight

var _tween: Tween
var _target_angle_deg: float = 0.0
var _colors_cw: Array[Color] = []

func _ready() -> void:
	randomize_colors()

func randomize_colors() -> void:
	var pool: Array[Color] = Game.PALETTE.duplicate()
	pool.shuffle()
	set_colors([pool[0], pool[1], pool[2], pool[3]])

func set_colors(cw_colors: Array[Color]) -> void:
	if cw_colors.size() != 4:
		push_warning("RotatableSquare expects exactly 4 colors.")
		return
	_colors_cw = cw_colors.duplicate()
	_apply_colors_to_rects()

func rotate_cw() -> void:
	_step_rotation(90.0)
	var last: Color = _colors_cw.pop_back()
	_colors_cw.push_front(last)
	rotated.emit(get_colors_cw())

func rotate_ccw() -> void:
	_step_rotation(-90.0)
	var first: Color = _colors_cw.pop_front()
	_colors_cw.push_back(first)
	rotated.emit(get_colors_cw())

func get_colors_cw() -> Array[Color]:
	return _colors_cw.duplicate()

func _step_rotation(delta_deg: float) -> void:
	_target_angle_deg += delta_deg
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_BACK)
	_tween.set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "rotation_degrees", _target_angle_deg, step_duration)

func _apply_colors_to_rects() -> void:
	top_left.color = _colors_cw[0]
	top_right.color = _colors_cw[1]
	bottom_right.color = _colors_cw[2]
	bottom_left.color = _colors_cw[3]


func _on_texture_rotate_ccw_button_pressed() -> void:
	pass # Replace with function body.
