extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — цены
#  Игрок сам назначает цену продажи для каждого товара.
#  Значения хранятся в состоянии игры и применяются к GameData.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")

signal price_changed(product: int, price: int)

var state


func setup(state_ref: RefCounted) -> void:
	state = state_ref
	if state.prices.size() != GameData.PRODUCTS.size():
		state.prices.resize(GameData.PRODUCTS.size())
	for i in range(GameData.PRODUCTS.size()):
		var base := int(GameData.PRODUCTS[i]["sell"])
		var value := int(state.prices[i])
		if value <= 0:
			value = base
		state.prices[i] = clampi(value, 1, base * 5)
	_apply()


func change(product: int, delta: int) -> Dictionary:
	if product < 0 or product >= GameData.PRODUCTS.size():
		return {"ok": false, "message": "Неизвестный товар"}
	if delta == 0:
		return {"ok": false, "message": ""}
	var base := int(GameData.PRODUCTS[product]["sell"])
	var low := int(GameData.PRODUCTS[product]["buy"]) + 1
	var high := maxi(low + 1, base * 4)
	var current := int(state.prices[product])
	var next := clampi(current + delta, low, high)
	if next == current:
		var hint := "ниже закупки нельзя" if delta < 0 else "выше предела нельзя"
		return {"ok": false, "message": "Цена не изменена: %s" % hint}
	state.prices[product] = next
	_apply()
	price_changed.emit(product, next)
	return {
		"ok": true,
		"message": "%s — новая цена %s" % [
			GameData.product_name(product),
			GameData.money_text(next),
		],
	}


func reset_prices() -> Dictionary:
	for i in range(GameData.PRODUCTS.size()):
		state.prices[i] = int(GameData.PRODUCTS[i]["sell"])
	_apply()
	return {"ok": true, "message": "Цены возвращены к стандартным"}


func margin(product: int) -> int:
	if product < 0 or product >= GameData.PRODUCTS.size():
		return 0
	return int(state.prices[product]) - int(GameData.PRODUCTS[product]["buy"])


func get_ui() -> Dictionary:
	var lines: Array[String] = []
	var buttons: Array[Dictionary] = []
	lines.append("Назначайте цену продажи: не ниже закупки.")
	for i in range(GameData.PRODUCTS.size()):
		var buy := int(GameData.PRODUCTS[i]["buy"])
		var sell := int(state.prices[i])
		lines.append("%s — %s (закупка %s, наценка %+d)" % [
			GameData.product_name(i),
			GameData.money_text(sell),
			GameData.money_text(buy),
			sell - buy,
		])
		buttons.append({"label": "%s  −5" % GameData.product_name(i), "product": i, "delta": -5})
		buttons.append({"label": "%s  +5" % GameData.product_name(i), "product": i, "delta": 5})
	return {
		"visible": true,
		"title": "ЦЕНЫ НА ТОВАРЫ",
		"body": "\n".join(lines),
		"buttons": buttons,
		"signature": _signature(),
	}


func _signature() -> String:
	var sig := ""
	for i in range(state.prices.size()):
		sig += "%d," % int(state.prices[i])
	return sig


func _apply() -> void:
	GameData.set_sell_prices(state.prices)
