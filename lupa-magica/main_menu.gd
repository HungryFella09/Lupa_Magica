extends Control

## Imaginea meniului contine deja butoanele desenate. Butoanele reale stau exact
## peste ele si folosesc decupaje din aceeasi imagine, ca sa poata fi animate.

const SHOP_SCENE: String = "res://shop.tscn"
const INVENTORY_SCENE: String = "res://inventory.tscn"
const HOVER_SCALE: Vector2 = Vector2(1.05, 1.05)

@onready var play_button: TextureButton = $MenuPanel/PlayButton
@onready var shop_button: TextureButton = $MenuPanel/ShopButton
@onready var quit_button: TextureButton = $QuitButton
@onready var cat_button: TextureButton = $CatButton


func _ready() -> void:
	for button: TextureButton in [play_button, shop_button, quit_button, cat_button]:
		button.mouse_entered.connect(_animate_scale.bind(button, HOVER_SCALE))
		button.mouse_exited.connect(_animate_scale.bind(button, Vector2.ONE))
		button.button_down.connect(_animate_scale.bind(button, Vector2.ONE))
		button.button_up.connect(_animate_scale.bind(button, HOVER_SCALE))


func _animate_scale(button: TextureButton, target: Vector2) -> void:
	button.pivot_offset = button.size / 2.0
	button.create_tween().tween_property(button, "scale", target, 0.08)


func _on_play_button_pressed() -> void:
	Game.start_game()


func _on_shop_button_pressed() -> void:
	get_tree().change_scene_to_file(SHOP_SCENE)


func _on_cat_button_pressed() -> void:
	get_tree().change_scene_to_file(INVENTORY_SCENE)


func _on_quit_button_pressed() -> void:
	get_tree().quit()
