class_name ShopItem
extends Resource

## Cum adaugi un articol nou, fara cod:
## 1. Pune imaginea (1920x1080, desenata peste pisica) in assets/Cat_clothes/.
## 2. In res://items/ creeaza o resursa noua de tip ShopItem, sau duplica una.
## 3. Completeaza id (unic), display_name, category, price si layer.
## Articolul apare singur in shop, in tab-ul lui, ordonat dupa pret.

## Fiecare categorie este un tab in shop. Pisica poarta cate un articol din fiecare.
enum Category { CLOTHES, HATS, COLOR }

## Unique and permanent: this is what gets written to the save file.
@export var id: String = ""
@export var display_name: String = ""
@export var category: Category = Category.CLOTHES
## Articolele cu pretul 0 sunt detinute de la inceput.
@export var price: int = 0
## Optional. Daca lipseste, se decupeaza automat din layer.
@export var icon: Texture2D
## Imaginea intreaga (1920x1080), desenata peste pisica.
@export var layer: Texture2D


func get_icon() -> Texture2D:
	if icon == null:
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = layer
		atlas.region = layer.get_image().get_used_rect()
		icon = atlas
	return icon
