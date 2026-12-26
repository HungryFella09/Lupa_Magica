extends Node2D

@export var radius: float = 75.0
@export var outline_color: Color = Color.BLACK
@export var outline_width: float = 4.0
@export var point_count: int = 32

var _colors: Array[Color] = [Color.RED, Color.BLUE]
var _split_horizontal: bool = false

func _ready() -> void:
	set_two_colors(Color.RED, Color.BLUE)
	#set_four_colors(Color.RED, Color.BLUE, Color.ORANGE, Color.GREEN)

func set_two_colors(first_color: Color, second_color: Color, horizontal: bool = false) -> void:
	_colors = [first_color, second_color]
	_split_horizontal = horizontal
	queue_redraw()

func is_split_horizontal() -> bool:
	return _split_horizontal


func set_four_colors(c1: Color, c2: Color, c3: Color, c4: Color) -> void:
	_colors = [c1, c2, c3, c4]
	queue_redraw()

func get_colors() -> Array[Color]:
	return _colors.duplicate()

func get_mode_count() -> int:
	return _colors.size()

func _draw() -> void:
	var count: int = _colors.size()
	if count < 2:
		return

	var slice_deg: float = 360.0 / float(count)
	var start_deg: float = 0.0 if (count == 2 and _split_horizontal) else -90.0

	for i in range(count):
		var a_start: float = deg_to_rad(start_deg + i * slice_deg)
		var a_end: float = deg_to_rad(start_deg + (i + 1) * slice_deg)
		_draw_filled_wedge(_colors[i], a_start, a_end)

	
	if outline_width > 0.0:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, point_count * count, outline_color, outline_width, true)
		if count == 2:
			if _split_horizontal:
				draw_line(Vector2(-radius, 0.0), Vector2(radius, 0.0), outline_color, outline_width, true)
			else:
				draw_line(Vector2(0.0, -radius), Vector2(0.0, radius), outline_color, outline_width, true)
		elif count == 4:
			draw_line(Vector2(0.0, -radius), Vector2(0.0, radius), outline_color, outline_width, true)
			draw_line(Vector2(-radius, 0.0), Vector2(radius, 0.0), outline_color, outline_width, true)

func _draw_filled_wedge(color: Color, angle_from: float, angle_to: float) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	points.append(Vector2.ZERO)

	for step in range(point_count + 1):
		var t: float = float(step) / float(point_count)
		var angle: float = lerp(angle_from, angle_to, t)
		points.append(Vector2(cos(angle), sin(angle)) * radius)

	draw_polygon(points, PackedColorArray([color]))
