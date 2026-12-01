extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — покупатели
#  Приходят, берут товар, стоят в очереди и уходят.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")
const PersonBuilder = preload("res://scripts/person_builder.gd")

signal stock_taken(shelf_id: int, product: int, stock_left: int)

var customers: Array[Dictionary] = []
var checkout
var game_state
var shelves: Array = []
var spawn_root: Node3D
var spawn_timer := 2.0
var max_customers := 4
var next_id := 1
var paused := false


func setup(root: Node3D, shelf_list: Array, checkout_ref: RefCounted, state_ref: RefCounted) -> void:
	spawn_root = root
	shelves = shelf_list
	checkout = checkout_ref
	game_state = state_ref
	spawn_timer = 1.2


func update(delta: float) -> void:
	if paused:
		return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = randf_range(3.0, 5.2)
		if customers.size() < max_customers:
			_spawn_customer()
	for entry in customers.duplicate():
		_update_customer(entry, delta)


func clear_all() -> void:
	for entry in customers:
		var node: Node3D = entry["node"]
		if is_instance_valid(node):
			node.queue_free()
	customers.clear()
	spawn_timer = 1.5


func release(customer: Dictionary) -> void:
	if not customer.has("node") or not is_instance_valid(customer["node"]):
		return
	customer["state"] = "leave"
	customer["path"] = [
		Vector3(0.0, 0.0, 4.2),
		Vector3(0.0, 0.0, 9.2),
		Vector3(0.0, 0.0, 15.0),
	]
	customer["path_index"] = 0
	customer["reg"] = -1
	customer["timer"] = 0.0


func spawn_count() -> int:
	return customers.size()


func _spawn_customer() -> void:
	if not is_instance_valid(spawn_root):
		return
	var parts := PersonBuilder.build(spawn_root, {"kind": "customer"})
	var node: Node3D = parts["node"]
	node.position = GameData.CUSTOMER_SPAWN + Vector3(randf_range(-0.7, 0.7), 0.0, randf_range(-0.6, 0.6))
	var customer := {
		"id": next_id,
		"node": node,
		"parts": parts,
		"state": "enter",
		"path": [Vector3(0.0, 0.0, 12.4), Vector3(0.0, 0.0, 9.2)],
		"path_index": 0,
		"timer": 0.0,
		"cart_value": 0,
		"items": [],
		"shelf_id": -1,
		"reg": -1,
		"reg_slot": 0,
		"speed": GameData.CUSTOMER_SPEED * randf_range(0.92, 1.08),
		"walk_phase": randf() * TAU,
		"anim_time": 0.0,
	}
	next_id += 1
	customers.append(customer)


func _update_customer(customer: Dictionary, delta: float) -> void:
	var state := String(customer["state"])
	var moved := false
	match state:
		"enter":
			moved = _follow_path(customer, delta)
			if _path_finished(customer):
				_choose_shelf(customer)
		"to_shelf":
			moved = _follow_path(customer, delta)
			if _path_finished(customer):
				customer["state"] = "take"
				customer["timer"] = randf_range(1.0, 1.7)
		"take":
			customer["timer"] = float(customer["timer"]) - delta
			if float(customer["timer"]) <= 0.0:
				_take_product(customer)
		"to_queue":
			moved = _follow_path(customer, delta)
			if _path_finished(customer):
				customer["state"] = "queue"
		"queue":
			moved = _move_to_queue(customer, delta)
		"paying":
			moved = _move_to_service(customer, delta)
		"leave":
			moved = _follow_path(customer, delta)
			if _path_finished(customer):
				_remove_customer(customer)
	_animate(customer, moved, delta)


func _choose_shelf(customer: Dictionary) -> void:
	var candidates: Array[int] = []
	for i in range(shelves.size()):
		var shelf: Dictionary = shelves[i]
		var product: int = int(shelf["product"])
		if _stock_of(int(shelf["id"])) > 0 and product >= 0:
			candidates.append(int(shelf["id"]))
	if candidates.is_empty():
		_start_leaving(customer)
		return
	var shelf_id: int = candidates[randi() % candidates.size()]
	customer["shelf_id"] = shelf_id
	var shelf: Dictionary = shelves[shelf_id]
	var pos: Vector3 = shelf["pos"]
	var approach := Vector3(pos.x, 0.0, pos.z + 1.55)
	var node: Node3D = customer["node"]
	var current_z := approach.z
	if is_instance_valid(node):
		current_z = node.global_position.z
	customer["path"] = [
		Vector3(0.0, 0.0, current_z),
		Vector3(0.0, 0.0, approach.z),
		approach,
	]
	customer["path_index"] = 0
	customer["state"] = "to_shelf"


func _take_product(customer: Dictionary) -> void:
	var shelf_id := int(customer["shelf_id"])
	if shelf_id < 0 or shelf_id >= shelves.size():
		_start_leaving(customer)
		return
	var shelf: Dictionary = shelves[shelf_id]
	var product := int(shelf["product"])
	if _stock_of(shelf_id) <= 0:
		# товар закончился, пока покупатель шёл — выбираем другую полку
		_choose_shelf(customer)
		return
	if game_state != null and shelf_id < game_state.shelf_stocks.size():
		var stock := int(game_state.shelf_stocks[shelf_id])
		var units := mini(randi_range(1, 3), stock)
		for _u in range(units):
			game_state.shelf_stocks[shelf_id] = maxi(0, int(game_state.shelf_stocks[shelf_id]) - 1)
			(customer["items"] as Array).append(product)
			customer["cart_value"] = int(customer["cart_value"]) + GameData.sell_price(product)
		stock_taken.emit(shelf_id, product, int(game_state.shelf_stocks[shelf_id]))
	customer["reg"] = checkout.request_register(customer)
	if int(customer["reg"]) < 0:
		_start_leaving(customer)
		return
	var node: Node3D = customer["node"]
	var current_z := 4.1
	if is_instance_valid(node):
		current_z = node.global_position.z
	customer["state"] = "to_queue"
	customer["timer"] = 0.0
	customer["path"] = [
		Vector3(0.0, 0.0, current_z),
		Vector3(0.0, 0.0, 4.1),
	]
	customer["path_index"] = 0


func _move_to_queue(customer: Dictionary, delta: float) -> bool:
	var reg_id := int(customer["reg"])
	if reg_id < 0:
		_start_leaving(customer)
		return false
	if String(customer["state"]) == "paying":
		return _move_to_service(customer, delta)
	var slot := checkout.waiting_slot(reg_id, customer)
	var offset := 1 if checkout.is_active(reg_id) else 0
	var target: Vector3 = checkout.queue_position(reg_id, slot + offset)
	return _move_towards(customer, target, delta)


func _move_to_service(customer: Dictionary, delta: float) -> bool:
	var reg_id := int(customer["reg"])
	if reg_id < 0:
		_start_leaving(customer)
		return false
	var target: Vector3 = checkout.queue_position(reg_id, 0)
	return _move_towards(customer, target, delta)


func _follow_path(customer: Dictionary, delta: float) -> bool:
	var path: Array = customer["path"]
	var index := int(customer["path_index"])
	if index >= path.size():
		return false
	var target: Vector3 = path[index]
	if _move_towards(customer, target, delta):
		customer["path_index"] = index + 1
		return true
	return false


func _path_finished(customer: Dictionary) -> bool:
	var path: Array = customer["path"]
	return int(customer["path_index"]) >= path.size()


func _move_towards(customer: Dictionary, target: Vector3, delta: float) -> bool:
	var node: Node3D = customer["node"]
	if not is_instance_valid(node):
		return false
	var pos := node.position
	var flat := Vector3(target.x - pos.x, 0.0, target.z - pos.z)
	if flat.length() <= 0.14:
		return true
	var dir := flat.normalized()
	var speed := float(customer["speed"])
	var step := speed * delta
	if step > flat.length():
		step = flat.length()
	node.position = pos + dir * step
	var target_angle := atan2(dir.x, dir.z)
	node.rotation.y = lerp_angle(node.rotation.y, target_angle, minf(1.0, 9.0 * delta))
	return flat.length() <= 0.2


func _start_leaving(customer: Dictionary) -> void:
	var node: Node3D = customer["node"]
	var current_z := 4.1
	if is_instance_valid(node):
		current_z = node.global_position.z
	customer["state"] = "leave"
	customer["path"] = [
		Vector3(0.0, 0.0, current_z),
		Vector3(0.0, 0.0, 4.2),
		Vector3(0.0, 0.0, 9.2),
		Vector3(0.0, 0.0, 15.0),
	]
	customer["path_index"] = 0
	customer["reg"] = -1
	customer["timer"] = 0.0


func _remove_customer(customer: Dictionary) -> void:
	if checkout != null:
		checkout.remove_customer(customer)
	var node: Node3D = customer["node"]
	if is_instance_valid(node):
		node.queue_free()
	customers.erase(customer)


func _stock_of(shelf_id: int) -> int:
	if game_state == null or shelf_id < 0 or shelf_id >= game_state.shelf_stocks.size():
		return 0
	return int(game_state.shelf_stocks[shelf_id])


func _animate(customer: Dictionary, moving: bool, _delta: float) -> void:
	var parts: Dictionary = customer["parts"]
	var node: Node3D = customer["node"]
	if not is_instance_valid(node):
		return
	var paying := String(customer["state"]) == "paying"
	PersonBuilder.animate(parts, _delta, moving, paying)
