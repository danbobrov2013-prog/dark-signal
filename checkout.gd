extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — ручная касса
#  Сканирование товаров, наличные, сдача и карта.
#  Игрок сам обслуживает покупателя за кассой.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")

signal sale(amount: int, customer: Dictionary, world_position: Vector3)
signal service_failed(customer: Dictionary, reason: String)

const CASH_VALUES := [50, 100, 200, 500, 1000]
const PATIENCE_BASE := 24.0
const PATIENCE_PER_ITEM := 4.0

var registers: Array[Dictionary] = []
var auto_cashier := false
var auto_timer := 0.0
var auto_register := 0


func setup(world_registers: Array) -> void:
	registers.clear()
	for reg in world_registers:
		_reset_reg(reg)
		registers.append(reg)
		_set_lamp(reg, false, false)


func update(delta: float) -> void:
	for reg in registers:
		if bool(reg["active"]):
			reg["patience"] = float(reg["patience"]) - delta
			if float(reg["patience"]) <= 0.0:
				_fail(reg, "Покупатель ушёл, не дождавшись обслуживания")
		else:
			_refresh_waiting(reg)
	if auto_cashier:
		_update_auto_cashier(delta)
	_update_lamps()


func _update_auto_cashier(delta: float) -> void:
	if auto_register < 0 or auto_register >= registers.size():
		return
	var reg: Dictionary = registers[auto_register]
	if bool(reg.get("manual", false)):
		return
	if not bool(reg["active"]):
		if not bool(reg.get("waiting", false)):
			return
		_begin(reg)
		reg["patience"] = 999.0
		auto_timer = 0.85
		return
	reg["patience"] = 999.0
	auto_timer -= delta
	if auto_timer > 0.0:
		return
	auto_timer = 0.75
	match String(reg.get("stage", "")):
		"scan":
			_scan(reg)
		"cash":
			reg["cash"] = int(reg["total"])
			reg["change"] = 0
			_finish(reg)
		"change":
			_finish(reg)
		_:
			_finish(reg)


func reset() -> void:
	for reg in registers:
		(reg["queue"] as Array).clear()
		_cancel(reg)
		_set_lamp(reg, false, false)


func remove_customer(customer: Dictionary) -> void:
	var cid := int(customer.get("id", -1))
	for reg in registers:
		var queue: Array = reg["queue"]
		for i in range(queue.size() - 1, -1, -1):
			if int(queue[i].get("id", -2)) == cid:
				queue.remove_at(i)
		var active: Variant = reg["customer"]
		if active is Dictionary and int((active as Dictionary).get("id", -2)) == cid:
			_cancel(reg)


func request_register(customer: Dictionary) -> int:
	var best := -1
	var best_size := 9999
	for reg in registers:
		var size: int = (reg["queue"] as Array).size() + (1 if bool(reg["active"]) else 0)
		if size < best_size:
			best_size = size
			best = int(reg["id"])
	if best < 0:
		return -1
	var reg: Dictionary = registers[best]
	(reg["queue"] as Array).append(customer)
	return best


func queue_size(reg_id: int) -> int:
	if reg_id < 0 or reg_id >= registers.size():
		return 0
	return (registers[reg_id]["queue"] as Array).size()


func queue_position(reg_id: int, slot: int) -> Vector3:
	if reg_id < 0 or reg_id >= registers.size():
		return Vector3.ZERO
	var reg: Dictionary = registers[reg_id]
	var pos: Vector3 = reg["pos"]
	return Vector3(pos.x, 0.0, pos.z - 1.75 - float(slot) * 1.15)


func waiting_slot(reg_id: int, customer: Dictionary) -> int:
	if reg_id < 0 or reg_id >= registers.size():
		return 0
	var queue: Array = registers[reg_id]["queue"]
	var cid := int(customer.get("id", -1))
	for i in range(queue.size()):
		if int(queue[i].get("id", -2)) == cid:
			return i
	return 0


func is_active(reg_id: int) -> bool:
	if reg_id < 0 or reg_id >= registers.size():
		return false
	return bool(registers[reg_id]["active"])


func is_waiting(reg_id: int) -> bool:
	if reg_id < 0 or reg_id >= registers.size():
		return false
	return bool(registers[reg_id].get("waiting", false))


func status_text(reg_id: int) -> String:
	if reg_id < 0 or reg_id >= registers.size():
		return ""
	var reg: Dictionary = registers[reg_id]
	if bool(reg["active"]):
		match String(reg.get("stage", "")):
			"scan":
				return "Касса — сканировать товары"
			"cash":
				return "Касса — принять оплату"
			"change":
				return "Касса — выдать сдачу"
		return "Касса — обслуживание"
	if bool(reg.get("waiting", false)):
		return "Касса — начать обслуживание (в очереди %d)" % (reg["queue"] as Array).size()
	var wait: int = (reg["queue"] as Array).size()
	if wait > 0:
		return "Касса — в очереди %d" % wait
	return "Касса — свободна"


# ------------------------------------------------------------
#  Управление ручной кассой
# ------------------------------------------------------------
func action(reg_id: int, action_name: String, value := 0) -> Dictionary:
	if reg_id < 0 or reg_id >= registers.size():
		return {"message": "Касса не найдена", "ok": false}
	var reg: Dictionary = registers[reg_id]
	if action_name == "begin":
		if bool(reg["active"]):
			return {"message": "Касса уже обслуживает покупателя", "ok": false}
		if not bool(reg.get("waiting", false)):
			return {"message": "Покупатель ещё не подошёл", "ok": false}
		_begin(reg)
		reg["manual"] = true
		return {"message": "Начните сканировать товары", "ok": true}

	if not bool(reg["active"]):
		return {"message": "Сначала начните обслуживание", "ok": false}

	var stage := String(reg.get("stage", ""))
	var pos: Vector3 = reg["pos"]
	if action_name == "scan" and stage == "scan":
		return _scan(reg)
	if action_name == "cash" and stage == "cash":
		return _pay_cash(reg, value)
	if action_name == "card" and stage == "cash":
		var card_total := int(reg["total"])
		reg["cash"] = card_total
		reg["change"] = 0
		_finish(reg)
		return {
			"message": "Оплата картой прошла: %s" % GameData.money_text(card_total),
			"ok": true,
			"position": pos + Vector3(0.0, 1.9, -0.4),
		}
	if action_name == "change" and stage == "change":
		var change := int(reg["change"])
		_finish(reg)
		return {"message": "Сдача %s выдана. Покупатель доволен" % GameData.money_text(change), "ok": true, "position": pos + Vector3(0.0, 1.9, -0.4)}
	return {"message": "Сейчас это действие недоступно", "ok": false}


func interact(reg_id: int) -> Dictionary:
	if reg_id < 0 or reg_id >= registers.size():
		return {"message": "Касса не найдена", "ok": false}
	var reg: Dictionary = registers[reg_id]
	if not bool(reg["active"]):
		if bool(reg.get("waiting", false)):
			return action(reg_id, "begin", 0)
		return {"message": "Покупатели ещё идут", "ok": false}
	match String(reg.get("stage", "")):
		"scan":
			return _scan(reg)
		"change":
			return action(reg_id, "change", 0)
		"cash":
			return {"message": "Выберите оплату на панели кассы", "ok": false}
	return {"message": "Касса занята", "ok": false}


func get_ui(reg_id: int) -> Dictionary:
	if reg_id < 0 or reg_id >= registers.size():
		return {"visible": false}
	var reg: Dictionary = registers[reg_id]
	var active := bool(reg["active"])
	var waiting := bool(reg.get("waiting", false))
	var queue: Array = reg["queue"]
	if not active and not waiting and queue.is_empty():
		return {"visible": false}

	var lines: Array[String] = []
	var buttons: Array[Dictionary] = []
	var title := "КАССА %d" % (int(reg["id"]) + 1)
	if active:
		var items: Array = reg["items"]
		var index := int(reg["item_index"])
		if items.is_empty():
			lines.append("Товар: разная мелочь")
		else:
			var names: Array[String] = []
			for i in range(items.size()):
				var mark := "✓" if i < index else "•"
				names.append("%s %s" % [mark, GameData.product_name(int(items[i]))])
			lines.append("Товары: " + "  ".join(names))
		lines.append("Отсканировано: %d / %d • %s" % [
			index,
			items.size(),
			GameData.money_text(int(reg["scanned"])),
		])
		var stage := String(reg.get("stage", ""))
		match stage:
			"scan":
				lines.append("Сканируйте товары по одному.")
				buttons.append({"label": "СКАНИРОВАТЬ", "action": "scan", "value": 0})
			"cash":
				lines.append("К оплате: %s" % GameData.money_text(int(reg["total"])))
				lines.append("Выберите купюру или оплату картой.")
				for cash in CASH_VALUES:
					buttons.append({"label": "%s ₽" % cash, "action": "cash", "value": cash})
				buttons.append({"label": "КАРТОЙ", "action": "card", "value": 0})
			"change":
				lines.append("Получено: %s" % GameData.money_text(int(reg["cash"])))
				lines.append("Сдача: %s" % GameData.money_text(int(reg["change"])))
				buttons.append({"label": "ВЫДАТЬ СДАЧУ", "action": "change", "value": 0})
			_:
				lines.append("Обслуживание...")
		var patience := maxi(0, int(ceil(float(reg["patience"]))))
		lines.append("Терпение покупателя: %d с" % patience)
	else:
		lines.append("Покупатель ждёт у кассы" if waiting else "Покупатели подходят")
		lines.append("В очереди: %d" % queue.size())
		if waiting:
			buttons.append({"label": "НАЧАТЬ", "action": "begin", "value": 0})

	return {
		"visible": true,
		"reg_id": reg_id,
		"title": title,
		"body": "\n".join(lines),
		"buttons": buttons,
		"stage": String(reg.get("stage", "")),
		"item_index": int(reg["item_index"]),
		"cash": int(reg["cash"]),
		"waiting": waiting,
	}


# ------------------------------------------------------------
#  Внутренняя логика
# ------------------------------------------------------------
func _refresh_waiting(reg: Dictionary) -> void:
	var queue: Array = reg["queue"]
	while not queue.is_empty():
		var front: Dictionary = queue[0]
		var node: Variant = front.get("node")
		if node is Node3D and is_instance_valid(node):
			break
		queue.pop_front()
	if queue.is_empty():
		reg["waiting"] = false
		return
	var front: Dictionary = queue[0]
	var node: Node3D = front["node"]
	var pos: Vector3 = reg["pos"]
	var service := Vector3(pos.x, 0.0, pos.z - 1.75)
	reg["waiting"] = node.global_position.distance_to(service) <= 3.0


func _begin(reg: Dictionary) -> void:
	var queue: Array = reg["queue"]
	if queue.is_empty():
		reg["waiting"] = false
		return
	var customer: Dictionary = queue.pop_front()
	var items: Array = []
	if customer.get("items") is Array:
		items = (customer["items"] as Array).duplicate()
	var total := 0
	for item in items:
		total += GameData.sell_price(int(item))
	if items.is_empty():
		total = int(customer.get("cart_value", 0))
	reg["customer"] = customer
	reg["active"] = true
	reg["waiting"] = false
	reg["items"] = items
	reg["item_index"] = 0
	reg["scanned"] = 0
	reg["total"] = total
	reg["cash"] = 0
	reg["change"] = 0
	reg["stage"] = "scan" if not items.is_empty() else "cash"
	reg["patience"] = PATIENCE_BASE + PATIENCE_PER_ITEM * float(maxi(1, items.size()))
	customer["state"] = "paying"
	customer["reg_slot"] = 0


func _scan(reg: Dictionary) -> Dictionary:
	var items: Array = reg["items"]
	var index := int(reg["item_index"])
	if index >= items.size():
		reg["stage"] = "cash"
		return {"message": "Все товары отсканированы", "ok": false}
	var product := int(items[index])
	var price := GameData.sell_price(product)
	reg["scanned"] = int(reg["scanned"]) + price
	reg["item_index"] = index + 1
	var pos: Vector3 = reg["pos"]
	if int(reg["item_index"]) >= items.size():
		reg["stage"] = "cash"
		reg["patience"] = float(reg["patience"]) + 5.0
		return {
			"message": "Отсканировано: %s. К оплате %s" % [
				GameData.product_name(product),
				GameData.money_text(int(reg["total"])),
			],
			"ok": true,
			"position": pos + Vector3(0.0, 1.8, -0.4),
		}
	return {
		"message": "Отсканировано: %s (%s)" % [GameData.product_name(product), GameData.money_text(price)],
		"ok": true,
		"position": pos + Vector3(0.0, 1.8, -0.4),
	}


func _pay_cash(reg: Dictionary, value: int) -> Dictionary:
	var total := int(reg["total"])
	if value < total:
		reg["patience"] = float(reg["patience"]) - 4.0
		return {
			"message": "Недостаточно: нужно %s" % GameData.money_text(total),
			"ok": false,
		}
	reg["cash"] = value
	reg["change"] = value - total
	if value == total:
		_finish(reg)
		return {
			"message": "Оплата принята: %s. Без сдачи" % GameData.money_text(total),
			"ok": true,
			"position": reg["pos"] + Vector3(0.0, 1.9, -0.5),
		}
	reg["stage"] = "change"
	return {
		"message": "Получено %s. Сдача: %s" % [
			GameData.money_text(value),
			GameData.money_text(value - total),
		],
		"ok": true,
	}


func _finish(reg: Dictionary) -> void:
	var customer: Dictionary = reg["customer"]
	var amount := int(reg["total"])
	var pos: Vector3 = reg["pos"]
	_cancel(reg)
	if not customer.is_empty():
		sale.emit(amount, customer, pos + Vector3(0.0, 1.9, -0.5))


func _fail(reg: Dictionary, reason: String) -> void:
	var customer: Dictionary = reg["customer"]
	_cancel(reg)
	if not customer.is_empty():
		service_failed.emit(customer, reason)


func _cancel(reg: Dictionary) -> void:
	reg["active"] = false
	reg["waiting"] = false
	reg["customer"] = null
	reg["manual"] = false
	reg["stage"] = ""
	reg["items"] = []
	reg["item_index"] = 0
	reg["scanned"] = 0
	reg["total"] = 0
	reg["cash"] = 0
	reg["change"] = 0
	reg["patience"] = 0.0


func _reset_reg(reg: Dictionary) -> void:
	reg["queue"] = []
	reg["active"] = false
	reg["waiting"] = false
	reg["customer"] = null
	reg["manual"] = false
	reg["stage"] = ""
	reg["items"] = []
	reg["item_index"] = 0
	reg["scanned"] = 0
	reg["total"] = 0
	reg["cash"] = 0
	reg["change"] = 0
	reg["patience"] = 0.0
	reg["last_tap"] = 0


func _update_lamps() -> void:
	for reg in registers:
		_set_lamp(reg, bool(reg["active"]), bool(reg.get("waiting", false)))


func _set_lamp(reg: Dictionary, active: bool, waiting: bool) -> void:
	var mat: StandardMaterial3D = reg["lamp_mat"]
	if mat == null:
		return
	if active:
		mat.albedo_color = Color(0.95, 0.55, 0.25)
		mat.emission = Color(1.0, 0.55, 0.18)
		mat.emission_energy_multiplier = 2.2
	elif waiting:
		mat.albedo_color = Color(0.95, 0.82, 0.35)
		mat.emission = Color(1.0, 0.78, 0.25)
		mat.emission_energy_multiplier = 1.5
	else:
		mat.albedo_color = Color(0.45, 0.78, 0.48)
		mat.emission = Color(0.35, 0.9, 0.45)
		mat.emission_energy_multiplier = 0.9
