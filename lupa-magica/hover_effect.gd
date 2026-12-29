class_name HoverEffect

## Mareste putin un buton cand mouse-ul e pe el, la fel ca in meniul principal.
## Folosire: HoverEffect.add_to(buton)

const HOVER_SCALE: Vector2 = Vector2(1.05, 1.05)
const DURATION: float = 0.08


static func add_to(button: BaseButton) -> void:
	button.mouse_entered.connect(_grow.bind(button))
	button.mouse_exited.connect(_animate_scale.bind(button, Vector2.ONE))
	button.button_down.connect(_animate_scale.bind(button, Vector2.ONE))
	button.button_up.connect(_on_button_up.bind(button))


static func _grow(button: BaseButton) -> void:
	if not button.disabled:
		_animate_scale(button, HOVER_SCALE)


## Daca mouse-ul a iesit de pe buton intre timp, ramane la marimea normala.
static func _on_button_up(button: BaseButton) -> void:
	if button.is_hovered():
		_grow(button)


static func _animate_scale(button: BaseButton, target: Vector2) -> void:
	if not button.is_inside_tree():
		return
	button.pivot_offset = button.size / 2.0
	button.create_tween().tween_property(button, "scale", target, DURATION)
