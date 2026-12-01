extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — персонал
#  Кассир, уборщик и кладовщик. Наём, зарплата и автоматика.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")

signal staff_changed(role: String, hired: bool)
signal shelf_restocked(shelf_id: int)

const ROLES := {
	"cashier": {"name": "Кассир", "wage": 140, "desc": "сам обслуживает кассу №1"},
	"cleaner": {"name": "Уборщик", "wage": 80, "desc": "поддерживает чистоту в зале"},
	"stock": {"name": "Кладовщик", "wage": 110, "desc": "сам пополняет полки со склада"},
}

var state
var checkout
var shelves: Array = []
var people
var stock_timer := 2.0


func setup(state_ref: RefCounted, checkout_ref: RefCounted, shelf_list: Array, people_ref: RefCounted) -> void:
	state = state_ref
	checkout = checkout_ref
	shelves = shelf_list
	people = people_ref
	for role in ROLES.keys():
		if not state.staff.has(role):
			state.staff[role] = false
	_apply_roles()
	if checkout != null:
		checkout.auto_cashier = is_hired("cashier")


func update(delta: float) -> void:
	if state == null:
		return
	var cleaner := is_hired("cleaner")
	if cleaner:
		state.cleanliness = minf(100.0, float(state.cleanliness) + delta * 12.0)
	else:
		state.cleanliness = maxf(0.0, float(state.cleanliness) - delta * 0.35)
	if checkout != null:
		checkout.auto_cashier = is_hired("cashier")
	if is_hired("stock"):
		stock_timer -= delta
		if stock_timer <= 0.0:
			stock_timer = 2.2
			_auto_restock()


func hire(role: String) -> Dictionary:
	if not ROLES.has(role):
		return {"ok": false, "message": "Неизвестная должность"}
	if is_hired(role):
		return {"ok": false, "message": "%s уже работает" % String(ROLES[role]["name"])}
	state.staff[role] = true
	_apply_roles()
	staff_changed.emit(role, true)
	return {
		"ok": true,
		"message": "%s нанят. Зарплата %s в день" % [
			String(ROLES[role]["name"]),
			GameData.money_text(int(ROLES[role]["wage"])),
		],
	}


func fire(role: String) -> Dictionary:
	if not ROLES.has(role):
		return {"ok": false, "message": "Неизвестная должность"}
	if not is_hired(role):
		return {"ok": false, "message": "%s не работает" % String(ROLES[role]["name"])}
	state.staff[role] = false
	_apply_roles()
	staff_changed.emit(role, false)
	return {
		"ok": true,
		"message": "%s уволен" % String(ROLES[role]["name"]),
	}


func is_hired(role: String) -> bool:
	if state == null:
		return false
	return bool(state.staff.get(role, false))


func total_wages() -> int:
	var total := 0
	for role in ROLES.keys():
		if is_hired(String(role)):
			total += int(ROLES[role]["wage"])
	return total


func pay_wages(state_ref: RefCounted) -> Dictionary:
	var total := 0
	for role in ROLES.keys():
		if is_hired(String(role)):
			total += int(ROLES[role]["wage"])
	if total <= 0:
		return {"paid": 0, "message": ""}
	var fired: Array[String] = []
	while total > int(state_ref.money):
		var role := _expensive_role()
		if role.is_empty():
			break
		fired.append(String(ROLES[role]["name"]))
		state_ref.staff[role] = false
		total -= int(ROLES[role]["wage"])
	_apply_roles()
	if total > 0:
		state_ref.spend(total)
	var message := "Зарплата персоналу: %s" % GameData.money_text(total)
	if not fired.is_empty():
		message += ". Уволены за нехватку денег: " + ", ".join(fired)
	return {"paid": total, "message": message}


func get_ui() -> Dictionary:
	var lines: Array[String] = []
	lines.append("Чистота зала: %d%%" % int(round(float(state.cleanliness))))
	var buttons: Array[Dictionary] = []
	for role in ["cashier", "cleaner", "stock"]:
		var data: Dictionary = ROLES[role]
		var hired := is_hired(role)
		lines.append("%s — %s, %s ₽/день" % [
			String(data["name"]),
			"работает" if hired else "не нанят",
			str(int(data["wage"])),
		])
		buttons.append({
			"role": role,
			"label": "%s %s" % ["УВОЛИТЬ" if hired else "НАНЯТЬ", String(data["name"])],
			"hired": hired,
		})
	var sig := ""
	for role in ["cashier", "cleaner", "stock"]:
		sig += "%s:%s|" % [role, str(is_hired(role))]
	sig += str(int(state.money))
	return {
		"visible": true,
		"title": "ПЕРСОНАЛ МАГАЗИНА",
		"body": "\n".join(lines),
		"buttons": buttons,
		"signature": sig,
	}


func _apply_roles() -> void:
	if people == null:
		return
	people.set_role_active("seller", is_hired("cashier"))
	people.set_role_active("cleaner", is_hired("cleaner"))
	people.set_role_active("stock", is_hired("stock"))


func _auto_restock() -> void:
	if state == null:
		return
	for i in range(shelves.size()):
		if i >= state.shelf_stocks.size():
			break
		var shelf: Dictionary = shelves[i]
		var product := int(shelf["product"])
		var stock := int(state.shelf_stocks[i])
		if stock >= GameData.SHELF_MAX_STOCK:
			continue
		if state.warehouse_count(product) <= 0:
			continue
		var need := mini(GameData.RESTOCK_UNITS, GameData.SHELF_MAX_STOCK - stock)
		var taken: int = state.take_warehouse(product, need)
		if taken <= 0:
			continue
		state.shelf_stocks[i] = stock + taken
		shelf_restocked.emit(i)
		return


func _expensive_role() -> String:
	var best := ""
	var best_wage := -1
	for role in ROLES.keys():
		if not is_hired(String(role)):
			continue
		var wage := int(ROLES[role]["wage"])
		if wage > best_wage:
			best_wage = wage
			best = String(role)
	return best
