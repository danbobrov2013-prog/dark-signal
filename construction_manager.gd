extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — строительство и улучшения
#  Новые полки в зале и улучшение витрины. Всё строится
#  из примитивов и сохраняется в состоянии игры.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")
const WorldBuilder = preload("res://scripts/world_builder.gd")

signal shelf_built(index: int)
signal decor_changed(level: int)

const SHELF_COST := 420
const DECOR_COST := 350

const SLOTS := [
	{"pos": Vector3(-8.9, 0.0, -8.6), "rot": PI * 0.5},
	{"pos": Vector3(-8.9, 0.0, -2.6), "rot": PI * 0.5},
	{"pos": Vector3(8.9, 0.0, -8.6), "rot": PI * 0.5},
	{"pos": Vector3(8.9, 0.0, -2.6), "rot": PI * 0.5},
]

var state
var root: Node3D
var shelves: Array = []


func setup(state_ref: RefCounted, world_root: Node3D, shelf_list: Array) -> void:
	state = state_ref
	root = world_root
	shelves = shelf_list
	for i in range(int(state.extra_shelves)):
		_spawn_shelf(i)


func build_shelf() -> Dictionary:
	if state == null:
		return {"ok": false, "message": "Стройка недоступна"}
	if int(state.extra_shelves) >= SLOTS.size():
		return {"ok": false, "message": "Все места под полки заняты"}
	if not state.spend(SHELF_COST):
		return {"ok": false, "message": "Не хватает денег: нужно %s" % GameData.money_text(SHELF_COST)}
	var slot_index := int(state.extra_shelves)
	state.extra_shelves = slot_index + 1
	var shelf := _spawn_shelf(slot_index)
	shelf_built.emit(int(shelf["id"]))
	return {
		"ok": true,
		"message": "Построена полка «%s»" % GameData.product_name(int(shelf["product"])),
	}


func build_decor() -> Dictionary:
	if state == null:
		return {"ok": false, "message": "Стройка недоступна"}
	if int(state.decor_level) >= GameData.MAX_DECOR:
		return {"ok": false, "message": "Витрина уже максимального уровня"}
	if not state.spend(DECOR_COST):
		return {"ok": false, "message": "Не хватает денег: нужно %s" % GameData.money_text(DECOR_COST)}
	state.decor_level = int(state.decor_level) + 1
	decor_changed.emit(int(state.decor_level))
	return {
		"ok": true,
		"message": "Витрина улучшена до уровня %d. Покупателей больше" % int(state.decor_level),
	}


func get_ui() -> Dictionary:
	var lines: Array[String] = []
	var used := int(state.extra_shelves)
	var decor := int(state.decor_level)
	lines.append("Построено полок: %d / %d" % [used, SLOTS.size()])
	lines.append("Уровень витрины: %d / %d" % [decor, GameData.MAX_DECOR])
	lines.append("Новые полки расширяют ассортимент в зале.")
	var buttons: Array[Dictionary] = []
	if used < SLOTS.size():
		buttons.append({
			"label": "ПОСТРОИТЬ ПОЛКУ — %s" % GameData.money_text(SHELF_COST),
			"action": "shelf",
		})
	if decor < GameData.MAX_DECOR:
		buttons.append({
			"label": "УЛУЧШИТЬ ВИТРИНУ — %s" % GameData.money_text(DECOR_COST),
			"action": "decor",
		})
	return {
		"visible": true,
		"title": "СТРОЙКА И УЛУЧШЕНИЯ",
		"body": "\n".join(lines),
		"buttons": buttons,
		"signature": "%d|%d|%d" % [used, decor, int(state.money)],
	}


func customer_bonus() -> int:
	if state == null:
		return 0
	return int(state.decor_level)


func _spawn_shelf(slot_index: int) -> Dictionary:
	var id := shelves.size()
	var product := slot_index % GameData.PRODUCTS.size()
	var is_new := id >= state.shelf_products.size()
	if is_new:
		while state.shelf_products.size() < id:
			state.shelf_products.append(0)
			state.shelf_stocks.append(0)
		state.shelf_products.append(product)
		state.shelf_stocks.append(GameData.SHELF_MAX_STOCK)
	else:
		product = int(state.shelf_products[id])
	var slot: Dictionary = SLOTS[slot_index % SLOTS.size()]
	var shelf := WorldBuilder.add_shelf(root, slot["pos"], float(slot["rot"]), product, id)
	shelves.append(shelf)
	return shelf
