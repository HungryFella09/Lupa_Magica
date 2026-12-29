class_name DressedCat
extends Node2D

## Pisica imbracata cu ce a ales jucatorul. Poate fi pusa in orice scena.

@onready var layers: Dictionary[int, Sprite2D] = {
	ShopItem.Category.COLOR: $Color,
	ShopItem.Category.CLOTHES: $Clothes,
	ShopItem.Category.HATS: $Hat,
}


func _ready() -> void:
	Inventory.outfit_changed.connect(refresh)
	refresh()


func refresh() -> void:
	for category: int in layers:
		var item: ShopItem = Inventory.get_worn(category)
		layers[category].texture = item.layer if item != null else null
