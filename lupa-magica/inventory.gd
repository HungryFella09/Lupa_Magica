extends Node

signal fish_changed(total: int)
signal item_bought(item_id: String)
signal outfit_changed

const SAVE_PATH: String = "user://inventory.cfg"
const ITEMS_DIR: String = "res://items/"

var total_fish: int = 0
## Se umple singura cu tot ce este in ITEMS_DIR.
var available_items: Array[ShopItem] = []
var bought_items: Array[String] = []
## Ce poarta pisica: ShopItem.Category -> id-ul articolului.
var outfit: Dictionary[int, String] = {}

func _ready() -> void:
	_load_items()
	outfit = _default_outfit()
	load_inventory()

func _load_items() -> void:
	for file_name: String in ResourceLoader.list_directory(ITEMS_DIR):
		if file_name.get_extension() != "tres":
			continue
		var item: ShopItem = load(ITEMS_DIR + file_name) as ShopItem
		if item == null or item.id.is_empty() or item.layer == null:
			push_error("%s: articolul are nevoie de id si layer" % file_name)
		elif get_item(item.id) != null:
			push_error("%s: id-ul '%s' este deja folosit" % [file_name, item.id])
		else:
			available_items.append(item)
	available_items.sort_custom(_sort_by_price)

func _sort_by_price(a: ShopItem, b: ShopItem) -> bool:
	return a.id < b.id if a.price == b.price else a.price < b.price

## Pisica incepe cu prima culoare gratuita.
func _default_outfit() -> Dictionary[int, String]:
	var result: Dictionary[int, String] = {}
	for item in available_items:
		if item.category == ShopItem.Category.COLOR and item.price == 0:
			result[item.category] = item.id
			break
	return result

func add_fish(amount: int) -> void:
	total_fish += amount
	save_inventory()
	fish_changed.emit(total_fish)

func get_item(item_id: String) -> ShopItem:
	for item in available_items:
		if item.id == item_id:
			return item
	return null

func is_bought(item_id: String) -> bool:
	if item_id in bought_items:
		return true
	var item: ShopItem = get_item(item_id)
	return item != null and item.price == 0

func can_afford(item: ShopItem) -> bool:
	return total_fish >= item.price

## Returns true if the item was bought, false if nothing changed.
func buy_item(item_id: String) -> bool:
	var item: ShopItem = get_item(item_id)
	if item == null:
		push_warning("Unknown shop item: %s" % item_id)
		return false
	if is_bought(item_id) or not can_afford(item):
		return false

	total_fish -= item.price
	bought_items.append(item_id)
	save_inventory()
	fish_changed.emit(total_fish)
	item_bought.emit(item_id)
	return true

func get_worn(category: ShopItem.Category) -> ShopItem:
	return get_item(outfit.get(category, ""))

func is_worn(item: ShopItem) -> bool:
	return outfit.get(item.category, "") == item.id

func wear_item(item_id: String) -> void:
	var item: ShopItem = get_item(item_id)
	if item == null or not is_bought(item_id):
		return
	outfit[item.category] = item_id
	save_inventory()
	outfit_changed.emit()

## Culoarea nu poate fi scoasa, doar schimbata.
func take_off(category: ShopItem.Category) -> void:
	if category == ShopItem.Category.COLOR:
		return
	outfit.erase(category)
	save_inventory()
	outfit_changed.emit()

func save_inventory() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("inventory", "total_fish", total_fish)
	config.set_value("inventory", "bought_items", bought_items)
	config.set_value("inventory", "outfit", outfit)
	var error: Error = config.save(SAVE_PATH)
	if error != OK:
		push_error("Could not save inventory: %s" % error_string(error))

func load_inventory() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var config: ConfigFile = ConfigFile.new()
	var error: Error = config.load(SAVE_PATH)
	if error != OK:
		push_error("Could not load inventory: %s" % error_string(error))
		return
	total_fish = config.get_value("inventory", "total_fish", 0)
	bought_items.assign(config.get_value("inventory", "bought_items", []))
	_load_outfit(config.get_value("inventory", "outfit", {}))

## Ignora articolele care nu mai exista sau nu au fost cumparate.
func _load_outfit(saved: Dictionary) -> void:
	outfit = _default_outfit()
	for item_id: String in saved.values():
		var item: ShopItem = get_item(item_id)
		if item != null and is_bought(item_id):
			outfit[item.category] = item_id
