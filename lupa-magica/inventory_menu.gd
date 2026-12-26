extends Control

const SLOT_SCENE: PackedScene = preload("res://shop_slot.tscn")
const CLICK_GUARD_TIME: float = 0.4
## Nuanta calda, ca sa nu para blocate ca articolele cu lacat (care sunt gri).
const INACTIVE_TAB: Color = Color(0.9, 0.72, 0.55)

@onready var fish_label: Label = $FishCounter/FishLabel
@onready var slots: GridContainer = $ItemScroll/Margin/Slots
@onready var tabs: Dictionary[int, TextureButton] = {
	ShopItem.Category.CLOTHES: $Tabs/ClothesTab,
	ShopItem.Category.HATS: $Tabs/HatsTab,
	ShopItem.Category.COLOR: $Tabs/ColorTab,
}


func _ready() -> void:
	for category: int in tabs:
		tabs[category].pressed.connect(show_tab.bind(category))
		HoverEffect.add_to(tabs[category])
	HoverEffect.add_to($TextureButton)
	Inventory.fish_changed.connect(_on_fish_changed)
	Inventory.outfit_changed.connect(_refresh_slots)
	_on_fish_changed(Inventory.total_fish)
	show_tab(ShopItem.Category.CLOTHES)
	# Un dublu-click pe butonul din meniu ar cumpara articolul de sub cursor.
	get_tree().create_timer(CLICK_GUARD_TIME).timeout.connect($ClickGuard.queue_free)


func show_tab(category: ShopItem.Category) -> void:
	for tab: int in tabs:
		tabs[tab].modulate = Color.WHITE if tab == category else INACTIVE_TAB
	for slot: Node in slots.get_children():
		slots.remove_child(slot)
		slot.queue_free()
	for item: ShopItem in Inventory.available_items:
		if item.category == category:
			var slot: ShopSlot = SLOT_SCENE.instantiate()
			slot.setup(item)
			slots.add_child(slot)


func _on_fish_changed(total: int) -> void:
	fish_label.text = str(total)
	_refresh_slots()


func _refresh_slots() -> void:
	for slot: ShopSlot in slots.get_children():
		slot.refresh()


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
