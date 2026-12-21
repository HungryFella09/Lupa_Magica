class_name AnswerChecker
extends Node2D

## Butonul de verificare: compara culorile de sub lupa cu cercul-raspuns
## si afiseaza o bifa verde (corect) sau un X rosu (gresit). Fara text.

signal checked(is_correct: bool)

@export var magnifier: Magnifier
@export var squares: Array[Node2D] = []
@export var answer_circle: Node2D

@export var button_radius: float = 45.0
@export var button_color: Color = Color("859e4b")
@export var button_outline_color: Color = Color("1c3718")
## Unde apare bifa / X-ul, relativ la buton.
@export var feedback_offset: Vector2 = Vector2(0, -150)
@export var feedback_radius: float = 60.0
## La ce distante din raza lupei luam mostre de culoare (0 = centru, 1 = margine).
@export var sample_radii: Array[float] = [0.35, 0.75]

var _feedback: Node2D
var _feedback_ok: bool = false
var _tween: Tween
var _transitioning: bool = false


func _ready() -> void:
	_feedback = Node2D.new()
	_feedback.position = feedback_offset
	_feedback.visible = false
	_feedback.z_index = 20
	_feedback.draw.connect(_draw_feedback)
	add_child(_feedback)
	queue_redraw()


# ---------- Logica de verificare ----------

## Returneaza true daca fiecare felie din cerc are aceeasi culoare
## ca zona din patrat aflata sub felia corespunzatoare a lupei.
func check_answer() -> bool:
	var expected: Array[Color] = answer_circle.get_colors()
	var count: int = expected.size()
	if count == 0:
		return false
		
	var center: Vector2 = magnifier.get_lens_center()
	var radius: float = magnifier.get_lens_radius()
	var slice: float = TAU / float(count)
	var is_horiz: bool = (count == 2 and answer_circle.has_method("is_split_horizontal") and answer_circle.is_split_horizontal())
	var start_angle: float = 0.0 if is_horiz else -PI / 2.0

	for i in range(count):
		var mid_angle: float = start_angle + (i + 0.5) * slice
		for spread in [-0.3, 0.0, 0.3]:
			var angle: float = mid_angle + spread * slice
			for f in sample_radii:
				var point: Vector2 = center + Vector2(cos(angle), sin(angle)) * radius * f
				var color: Variant = _square_color_at(point)
				if color == null or not (color as Color).is_equal_approx(expected[i]):
					var found: String = "null" if color == null else (color as Color).to_html()
					print("FAIL felia %d | asteptat: %s | gasit: %s | punct: %s | squares: %d" % [i, expected[i].to_html(), found, str(point), squares.size()])
					return false
	return true


## Culoarea patratului intr-un punct global, sau null daca punctul e in afara lui.
## Foloseste transformarea fiecarui ColorRect, deci tine cont de rotatie.
func _square_color_at(global_point: Vector2) -> Variant:
	for sq in squares:
		if not sq or not sq.is_visible_in_tree():
			continue
		for child in sq.get_children():
			if child is ColorRect:
				var rect: ColorRect = child
				if not rect.is_visible_in_tree(): continue
				var local: Vector2 = rect.get_global_transform().affine_inverse() * global_point
				if Rect2(Vector2.ZERO, rect.size).has_point(local):
					return rect.color
	return null

# ---------- Buton ----------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if get_global_mouse_position().distance_to(global_position) <= button_radius:
			get_viewport().set_input_as_handled()
			_on_pressed()


func _on_pressed() -> void:
	if _transitioning or magnifier.is_dragging():
		return
	var press: Tween = create_tween()
	press.tween_property(self, "scale", Vector2(0.9, 0.9), 0.06)
	press.tween_property(self, "scale", Vector2.ONE, 0.1)

	var ok: bool = check_answer()
	_show_feedback(ok)
	checked.emit(ok)
	if ok:
		_transitioning = true
		magnifier.set_locked(true)
		await get_tree().create_timer(1.5).timeout
		Game.on_level_finished()
	else:
		Game.register_mistake()

#func _draw() -> void:
	#draw_circle(Vector2.ZERO, button_radius, button_color)
	#draw_arc(Vector2.ZERO, button_radius, 0.0, TAU, 48, button_outline_color, 4.0, true)
	## iconita de bifa pe buton
	#var s: float = button_radius * 0.45
	#draw_polyline(PackedVector2Array([
		#Vector2(-s, 0.0), Vector2(-s * 0.3, s * 0.7), Vector2(s, -s * 0.6)
	#]), button_outline_color, 7.0, true)


# ---------- Raspuns vizual (bifa / X) ----------

func _show_feedback(ok: bool) -> void:
	_feedback_ok = ok
	_feedback.queue_redraw()
	_feedback.visible = true
	_feedback.scale = Vector2.ZERO
	_feedback.rotation = 0.0
	_feedback.modulate.a = 1.0

	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_feedback, "scale", Vector2.ONE, 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not ok:
		# scuturare pentru raspuns gresit
		for a in [0.25, -0.25, 0.15, -0.15, 0.0]:
			_tween.tween_property(_feedback, "rotation", a, 0.06)
	_tween.tween_interval(1.2)
	_tween.tween_property(_feedback, "modulate:a", 0.0, 0.4)
	_tween.tween_callback(_feedback.hide)


func _draw_feedback() -> void:
	var r: float = feedback_radius
	if _feedback_ok:
		_feedback.draw_circle(Vector2.ZERO, r, Color(0.2, 0.75, 0.3))
		_feedback.draw_polyline(PackedVector2Array([
			Vector2(-r * 0.45, 0.0), Vector2(-r * 0.12, r * 0.35), Vector2(r * 0.5, -r * 0.35)
		]), Color.WHITE, 12.0, true)
	else:
		_feedback.draw_circle(Vector2.ZERO, r, Color(0.9, 0.25, 0.25))
		var d: float = r * 0.4
		_feedback.draw_line(Vector2(-d, -d), Vector2(d, d), Color.WHITE, 12.0, true)
		_feedback.draw_line(Vector2(-d, d), Vector2(d, -d), Color.WHITE, 12.0, true)
