extends Node

signal fish_changed(total: int)
signal item_bought(item_id: String)

const SAVE_PATH: String = "user://inventory.cfg"

var total_fish: int = 0
var available_items: Array[ShopItem] = []
var bought_items: Array[String] = []

func _ready() -> void:
	load_inventory()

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
	return item_id in bought_items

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

func save_inventory() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("inventory", "total_fish", total_fish)
	config.set_value("inventory", "bought_items", bought_items)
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
