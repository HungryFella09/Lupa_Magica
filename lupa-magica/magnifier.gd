class_name Magnifier
extends Node2D

signal drag_started
signal dropped(global_pos: Vector2)

@export var lens_radius_in_png: float = 295
@export var debug_draw: bool = true
@onready var sprite: Sprite2D = $sprite
@export var handle: Rect2 = Rect2(480, 980, 240, 920) #the pixels of the handle based on the picture
var _dragging: bool = false
var _locked: bool = false
var _grab_offset: Vector2 = Vector2.ZERO
var _start_position: Vector2 = Vector2.ZERO

func _ready() -> void:
	_start_position = global_position
	queue_redraw()

#for verification step
func get_lens_center() -> Vector2:
	return global_position

func get_lens_radius() -> float:
	return _local_radius() * global_scale.x

func set_locked(locked: bool) -> void:
	_locked = locked
	if locked:
		_dragging = false

func is_dragging() -> bool:
	return _dragging

func reset_position() -> void:
	global_position = _start_position
	
func is_on_handle(mouse) -> bool:
	var p: Vector2 = sprite.to_local(mouse) - sprite.offset
	return handle.has_point(p)


#drag and drop part
func _input(event: InputEvent) -> void:
	if _locked:
		return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse: Vector2 = get_global_mouse_position()
		print("CLICK | mouse=", mouse, " pos=", global_position, " dist=", mouse.distance_to(global_position), " radius=", get_lens_radius())
		if event.pressed:
			if mouse.distance_to(global_position) <= get_lens_radius() or is_on_handle(mouse):
				_dragging = true
				_grab_offset = global_position - mouse
				drag_started.emit()
				get_viewport().set_input_as_handled()
		elif _dragging:
			_dragging = false
			dropped.emit(global_position)
			get_viewport().set_input_as_handled()

	elif event is InputEventMouseMotion and _dragging:
		global_position = _clamp_to_screen(get_global_mouse_position() + _grab_offset)
		get_viewport().set_input_as_handled()


func _clamp_to_screen(p: Vector2) -> Vector2:
	var rect: Rect2 = get_viewport_rect()
	var m: float = get_lens_radius()
	return Vector2(
		clamp(p.x, rect.position.x + m, rect.end.x - m),
		clamp(p.y, rect.position.y + m, rect.end.y - m)
	)

func _local_radius() -> float:
	return lens_radius_in_png * sprite.scale.x
