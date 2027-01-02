class_name ResetMenuController
extends Control

const MAX_ATTEMPTS: int = 3

@export var hold_time: float = 3.0

@onready var hold_button: BaseButton = $HoldButton
@onready var gate_panel: Control = $GatePanel
@onready var question_label: Label = $GatePanel/QuestionLabel
@onready var answer_input: LineEdit = $GatePanel/AnswerInput
@onready var error_label: Label = $GatePanel/ErrorLabel
@onready var confirm_button: Button = $GatePanel/ConfirmButton
@onready var gate_cancel_button: Button = $GatePanel/CancelButton

@onready var reset_panel: Control = $ResetPanel
@onready var reset_button: Button = $ResetPanel/ResetButton
@onready var close_button: Button = $ResetPanel/CloseButton
@onready var confirm_label: Label = $ResetPanel/ConfirmLabel

var _holding: bool = false
var _hold_elapsed: float = 0.0
var _expected_answer: int = 0
var _attempts: int = 0
var _confirm_pending: bool = false
var _confirm_color: Color

func _ready() -> void:
	set_process(false)
	gate_panel.hide()
	reset_panel.hide()
	answer_input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER

	hold_button.button_down.connect(_on_hold_down)
	hold_button.button_up.connect(_on_hold_up)
	confirm_button.pressed.connect(_on_confirm_pressed)
	gate_cancel_button.pressed.connect(_close_all)
	answer_input.text_submitted.connect(func(_text: String) -> void: _on_confirm_pressed())
	reset_button.pressed.connect(_on_reset_pressed)
	close_button.pressed.connect(_close_all)
	
	HoverEffect.add_to(hold_button)
	HoverEffect.add_to(confirm_button)
	HoverEffect.add_to(gate_cancel_button)
	HoverEffect.add_to(reset_button)
	HoverEffect.add_to(close_button)
	
	_confirm_color = confirm_label.get_theme_color("font_color")


func _process(delta: float) -> void:
	if not _holding:
		return
	_hold_elapsed += delta
	if _hold_elapsed >= hold_time:
		_on_hold_up()
		_open_gate()


func _on_hold_down() -> void:
	if gate_panel.visible or reset_panel.visible:
		return
	_holding = true
	_hold_elapsed = 0.0
	set_process(true)


func _on_hold_up() -> void:
	_holding = false
	_hold_elapsed = 0.0
	set_process(false)


func _open_gate() -> void:
	_attempts = 0
	error_label.text = ""
	_new_question()
	gate_panel.show()
	answer_input.grab_focus()


func _new_question() -> void:
	var a: int = randi_range(6, 12)
	var b: int = randi_range(4, 9)
	_expected_answer = a * b
	question_label.text = "Cât face %d × %d?" % [a, b]
	answer_input.text = ""


func _on_confirm_pressed() -> void:
	var typed: String = answer_input.text.strip_edges()
	if typed.is_valid_int() and int(typed) == _expected_answer:
		gate_panel.hide()
		_open_reset_panel()
		return

	_attempts += 1
	if _attempts >= MAX_ATTEMPTS:
		_close_all()
	else:
		error_label.text = "Răspuns greșit (%d/%d)." % [_attempts, MAX_ATTEMPTS]
		_new_question()
		answer_input.grab_focus()


func _open_reset_panel() -> void:
	_confirm_pending = false
	reset_button.disabled = false
	confirm_label.add_theme_color_override("font_color", _confirm_color)
	confirm_label.hide()
	reset_panel.show()


func _on_reset_pressed() -> void:
	if not _confirm_pending:
		_confirm_pending = true
		confirm_label.text = "Ești sigur?
		Apasă din nou pentru confirmare."
		confirm_label.show()
		return

	Inventory.reset_progress()
	_confirm_pending = false
	reset_button.disabled = true
	confirm_label.text = "Progresul a fost resetat!"
	confirm_label.add_theme_color_override("font_color", Color(0.25, 0.85, 0.35))


func _close_all() -> void:
	_on_hold_up()
	gate_panel.hide()
	reset_panel.hide()
