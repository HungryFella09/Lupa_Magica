class_name ShopSlot
extends TextureButton

## Un articol din shop: pretul daca nu e cumparat, contur daca pisica il poarta.

var item: ShopItem

@onready var icon_rect: TextureRect = $Icon
@onready var price_label: Label = $PriceLabel
@onready var lock_icon: TextureRect = $LockIcon
@onready var worn_outline: Panel = $WornOutline


## Trebuie apelat inainte ca slotul sa fie adaugat in scena.
func setup(shop_item: ShopItem) -> void:
	item = shop_item


func _ready() -> void:
	tooltip_text = item.display_name
	icon_rect.texture = item.get_icon()
	price_label.text = str(item.price)
	HoverEffect.add_to(self)
	refresh()


func refresh() -> void:
	var bought: bool = Inventory.is_bought(item.id)
	var locked: bool = not bought and not Inventory.can_afford(item)
	price_label.visible = not bought
	lock_icon.visible = locked
	worn_outline.visible = Inventory.is_worn(item)
	disabled = locked
	self_modulate = Color(0.6, 0.6, 0.6) if locked else Color.WHITE
	icon_rect.modulate.a = 0.5 if locked else 1.0


func _on_pressed() -> void:
	if Inventory.is_worn(item):
		Inventory.take_off(item.category)
	elif Inventory.is_bought(item.id) or Inventory.buy_item(item.id):
		Inventory.wear_item(item.id)
