extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — общие данные игры
#  Каталог товаров, цены, планировка магазина.
# ============================================================

const START_MONEY := 320
const DAY_LENGTH := 150.0
const SHELF_MAX_STOCK := 10
const RESTOCK_UNITS := 4
const REGISTER_SERVICE_TIME := 2.0
const CUSTOMER_SPEED := 1.55

const LAYER_WORLD := 1
const LAYER_INTERACT := 2
const INTERACT_MASK := LAYER_WORLD | LAYER_INTERACT

# id: номер товара, buy: закупка, sell: продажа
const PRODUCTS := [
	{"name": "Овощи", "color": Color(0.38, 0.72, 0.34), "buy": 6, "sell": 14},
	{"name": "Хлеб", "color": Color(0.87, 0.62, 0.31), "buy": 9, "sell": 22},
	{"name": "Молоко", "color": Color(0.62, 0.79, 0.93), "buy": 13, "sell": 30},
	{"name": "Сыр", "color": Color(0.96, 0.80, 0.27), "buy": 18, "sell": 42},
]

# Полки: позиция, поворот, начальный товар
const SHELF_LAYOUT := [
	{"pos": Vector3(-4.6, 0.0, -6.2), "rot": 0.0, "product": 0},
	{"pos": Vector3(4.6, 0.0, -6.2), "rot": 0.0, "product": 1},
	{"pos": Vector3(-4.6, 0.0, -1.0), "rot": 0.0, "product": 2},
	{"pos": Vector3(4.6, 0.0, -1.0), "rot": 0.0, "product": 3},
]

# Кассы: позиция прилавка
const REGISTER_LAYOUT := [
	{"pos": Vector3(-3.6, 0.0, 6.3), "rot": 0.0},
	{"pos": Vector3(3.6, 0.0, 6.3), "rot": 0.0},
]

const PLAYER_SPAWN := Vector3(0.0, 0.05, 8.6)
const CUSTOMER_SPAWN := Vector3(0.0, 0.0, 15.5)
const STORE_DOOR := Vector3(0.0, 0.0, 10.2)
const STORE_CENTER := Vector3(0.0, 0.0, 3.6)

static var _sell_override: Array = []
static var buy_discount := 1.0


static func set_sell_prices(list: Array) -> void:
	_sell_override = list.duplicate()


static func clear_sell_prices() -> void:
	_sell_override.clear()


static func base_sell_price(index: int) -> int:
	return int(product(index)["sell"])


static func product(index: int) -> Dictionary:
	var i := clampi(index, 0, PRODUCTS.size() - 1)
	return PRODUCTS[i]


static func product_name(index: int) -> String:
	return String(product(index)["name"])


static func product_color(index: int) -> Color:
	return product(index)["color"]


static func buy_price(index: int) -> int:
	var base := int(product(index)["buy"])
	return maxi(1, int(round(float(base) * buy_discount)))


static func sell_price(index: int) -> int:
	var i := clampi(index, 0, PRODUCTS.size() - 1)
	if i < _sell_override.size():
		return maxi(1, int(_sell_override[i]))
	return int(product(i)["sell"])


static func money_text(value: int) -> String:
	var s := str(absi(value))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = " " + out
	if value < 0:
		out = "-" + out
	return out + " ₽"
