extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — состояние игры и сохранение
# ============================================================

const GameData = preload("res://scripts/game_data.gd")
const SAVE_PATH := "user://save.json"
const SAVE_VERSION := 6
const WAREHOUSE_START := 8
const WAREHOUSE_MAX := 999
const MAX_EXTRA_SHELVES := 4
const MAX_DECOR := 3

const STAFF_ROLES := ["cashier", "cleaner", "stock"]

var money := GameData.START_MONEY
var day := 1
var day_time := 0.0
var total_earned := 0
var total_spent := 0
var daily_earned := 0
var daily_spent := 0
var customers_served := 0
var reputation := 50.0

var shelf_products: Array[int] = []
var shelf_stocks: Array[int] = []
var warehouse: Array[int] = []
var orders: Array[Dictionary] = []
var deliveries: Array[Dictionary] = []
var staff: Dictionary = {}
var cleanliness := 100.0
var prices: Array[int] = []
var extra_shelves := 0
var decor_level := 0


func _init() -> void:
	reset()


func reset() -> void:
	money = GameData.START_MONEY
	day = 1
	day_time = 0.0
	total_earned = 0
	total_spent = 0
	daily_earned = 0
	daily_spent = 0
	customers_served = 0
	reputation = 50.0
	shelf_products.clear()
	shelf_stocks.clear()
	for slot in GameData.SHELF_LAYOUT:
		shelf_products.append(int(slot["product"]))
		shelf_stocks.append(GameData.SHELF_MAX_STOCK)
	warehouse.clear()
	for _p in range(GameData.PRODUCTS.size()):
		warehouse.append(WAREHOUSE_START)
	orders.clear()
	deliveries.clear()
	staff.clear()
	for role in STAFF_ROLES:
		staff[role] = false
	cleanliness = 100.0
	prices.clear()
	for slot in GameData.PRODUCTS:
		prices.append(int(slot["sell"]))
	extra_shelves = 0
	decor_level = 0


func spend(amount: int) -> bool:
	if amount <= 0:
		return true
	if money < amount:
		return false
	money -= amount
	total_spent += amount
	daily_spent += amount
	return true


func earn(amount: int) -> void:
	if amount <= 0:
		return
	money += amount
	total_earned += amount
	daily_earned += amount


func warehouse_count(product: int) -> int:
	if product < 0 or product >= warehouse.size():
		return 0
	return int(warehouse[product])


func add_warehouse(product: int, qty: int) -> void:
	if product < 0 or product >= warehouse.size() or qty <= 0:
		return
	warehouse[product] = mini(WAREHOUSE_MAX, int(warehouse[product]) + qty)


func take_warehouse(product: int, qty: int) -> int:
	if product < 0 or product >= warehouse.size() or qty <= 0:
		return 0
	var taken := mini(qty, int(warehouse[product]))
	warehouse[product] = int(warehouse[product]) - taken
	return taken


func start_new_day() -> void:
	day += 1
	day_time = 0.0
	daily_earned = 0
	daily_spent = 0


func begin_day() -> void:
	day_time = 0.0
	daily_earned = 0
	daily_spent = 0


func clock_text() -> String:
	var minutes_total := int(lerpf(8.0 * 60.0, 22.0 * 60.0, clampf(day_time / GameData.DAY_LENGTH, 0.0, 1.0)))
	var h := int(minutes_total / 60)
	var m := minutes_total % 60
	return "%02d:%02d" % [h, m]


func save_game() -> bool:
	var data := {
		"version": SAVE_VERSION,
		"money": money,
		"day": day,
		"total_earned": total_earned,
		"total_spent": total_spent,
		"customers_served": customers_served,
		"reputation": reputation,
		"shelf_products": shelf_products,
		"shelf_stocks": shelf_stocks,
		"warehouse": warehouse,
		"orders": orders,
		"deliveries": deliveries,
		"staff": staff,
		"cleanliness": cleanliness,
		"prices": prices,
		"extra_shelves": extra_shelves,
		"decor_level": decor_level,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Не удалось открыть файл сохранения: %s" % SAVE_PATH)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		return false
	var data: Dictionary = parsed
	var version := int(data.get("version", 0))
	if version < 2 or version > SAVE_VERSION:
		return false

	money = maxi(0, int(data.get("money", GameData.START_MONEY)))
	day = maxi(1, int(data.get("day", 1)))
	total_earned = maxi(0, int(data.get("total_earned", 0)))
	total_spent = maxi(0, int(data.get("total_spent", 0)))
	customers_served = maxi(0, int(data.get("customers_served", 0)))
	reputation = clampf(float(data.get("reputation", 50.0)), 0.0, 100.0)
	day_time = 0.0
	daily_earned = 0
	daily_spent = 0

	var products_value: Variant = data.get("shelf_products", [])
	var stocks_value: Variant = data.get("shelf_stocks", [])
	var products: Array = products_value if products_value is Array else []
	var stocks: Array = stocks_value if stocks_value is Array else []
	extra_shelves = clampi(int(data.get("extra_shelves", 0)), 0, MAX_EXTRA_SHELVES)
	decor_level = clampi(int(data.get("decor_level", 0)), 0, MAX_DECOR)
	var base_count := GameData.SHELF_LAYOUT.size()
	var total_shelves := base_count + extra_shelves
	shelf_products.resize(total_shelves)
	shelf_stocks.resize(total_shelves)
	for i in range(total_shelves):
		var default_product := 0
		if i < base_count:
			default_product = int(GameData.SHELF_LAYOUT[i]["product"])
		else:
			default_product = (i - base_count) % GameData.PRODUCTS.size()
		shelf_products[i] = default_product
		shelf_stocks[i] = GameData.SHELF_MAX_STOCK
	for i in range(mini(products.size(), total_shelves)):
		shelf_products[i] = clampi(int(products[i]), 0, GameData.PRODUCTS.size() - 1)
	for i in range(mini(stocks.size(), total_shelves)):
		shelf_stocks[i] = clampi(int(stocks[i]), 0, GameData.SHELF_MAX_STOCK)

	if warehouse.size() != GameData.PRODUCTS.size():
		warehouse.resize(GameData.PRODUCTS.size())
	var wh_value: Variant = data.get("warehouse", [])
	var wh: Array = wh_value if wh_value is Array else []
	for i in range(GameData.PRODUCTS.size()):
		if i < wh.size():
			warehouse[i] = clampi(int(wh[i]), 0, WAREHOUSE_MAX)
		else:
			warehouse[i] = WAREHOUSE_START

	orders.clear()
	var orders_value: Variant = data.get("orders", [])
	if orders_value is Array:
		for entry in orders_value:
			if entry is Dictionary:
				orders.append({
					"product": clampi(int(entry.get("product", 0)), 0, GameData.PRODUCTS.size() - 1),
					"qty": clampi(int(entry.get("qty", 10)), 1, 200),
					"time": clampf(float(entry.get("time", 12.0)), 0.1, 600.0),
				})

	deliveries.clear()
	var deliveries_value: Variant = data.get("deliveries", [])
	if deliveries_value is Array:
		for entry in deliveries_value:
			if entry is Dictionary:
				deliveries.append({
					"product": clampi(int(entry.get("product", 0)), 0, GameData.PRODUCTS.size() - 1),
					"qty": clampi(int(entry.get("qty", 1)), 1, 200),
				})

	var staff_value: Variant = data.get("staff", {})
	var staff_data: Dictionary = staff_value if staff_value is Dictionary else {}
	for role in STAFF_ROLES:
		staff[role] = bool(staff_data.get(role, false))
	cleanliness = clampf(float(data.get("cleanliness", 100.0)), 0.0, 100.0)

	if prices.size() != GameData.PRODUCTS.size():
		prices.resize(GameData.PRODUCTS.size())
	var prices_value: Variant = data.get("prices", [])
	var saved_prices: Array = prices_value if prices_value is Array else []
	for i in range(GameData.PRODUCTS.size()):
		var base := int(GameData.PRODUCTS[i]["sell"])
		if i < saved_prices.size():
			prices[i] = clampi(int(saved_prices[i]), 1, base * 5)
		else:
			prices[i] = base
	return true
