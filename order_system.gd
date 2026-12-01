extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — заказы и доставка
#  Терминал заказывает товар на склад. Через время к магазину
#  приезжает грузовик, ящики разгружаются нажатием.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")
const CarBuilder = preload("res://scripts/car_builder.gd")

signal order_placed(product: int, qty: int, cost: int)
signal delivery_arrived(product: int, qty: int)
signal crate_collected(product: int, qty: int)

const DELIVERY_TIME := 26.0
const MAX_ORDER_QTY := 60
const TRUCK_POS := Vector3(16.0, 0.0, 17.0)
const CRATE_SPOTS := [
	Vector3(11.3, 0.0, 13.3),
	Vector3(12.5, 0.0, 14.1),
	Vector3(13.6, 0.0, 13.2),
	Vector3(10.2, 0.0, 14.3),
	Vector3(14.7, 0.0, 14.4),
]

var root: Node3D
var state
var crates: Array[Dictionary] = []
var next_crate_id := 1
var truck: Dictionary = {}
var depart_timer := -1.0
var depart_speed := 0.0

static var _materials: Dictionary = {}
static var _meshes: Dictionary = {}


func setup(parent: Node3D, state_ref: RefCounted) -> void:
	state = state_ref
	root = Node3D.new()
	root.name = "Deliveries"
	parent.add_child(root)
	for entry in state.deliveries:
		var data: Dictionary = entry
		_spawn_crate(int(data.get("product", 0)), int(data.get("qty", 1)), false)
	if not crates.is_empty():
		_ensure_truck()


func update(delta: float) -> void:
	var orders: Array = state.orders
	for i in range(orders.size() - 1, -1, -1):
		var order: Dictionary = orders[i]
		order["time"] = float(order.get("time", 0.0)) - delta
		if float(order["time"]) > 0.0:
			continue
		orders.remove_at(i)
		var product := int(order.get("product", 0))
		var qty := int(order.get("qty", 1))
		var left := qty
		while left > 0:
			var part := mini(10, left)
			_spawn_crate(product, part, true)
			left -= part
		delivery_arrived.emit(product, qty)

	if truck.is_empty():
		return
	var car: Dictionary = truck
	var node: Node3D = car.get("node")
	if not is_instance_valid(node):
		truck = {}
		return
	if depart_timer < 0.0 and crates.is_empty() and (state.orders as Array).is_empty():
		depart_timer = 3.0
	if depart_timer >= 0.0:
		depart_timer -= delta
		if depart_timer < 0.0:
			depart_speed = 7.0
		if depart_speed > 0.0:
			node.position.x += depart_speed * delta
			if node.position.x > 46.0:
				node.queue_free()
				truck = {}
				return
		CarBuilder.animate(car, delta, depart_speed, 0.0, false)
	else:
		CarBuilder.animate(car, delta, 0.0, 0.0, false)


func place_order(product: int, qty: int) -> Dictionary:
	if product < 0 or product >= GameData.PRODUCTS.size():
		return {"ok": false, "message": "Неизвестный товар"}
	var amount := clampi(qty, 1, MAX_ORDER_QTY)
	var cost: int = amount * GameData.buy_price(product)
	if not state.spend(cost):
		return {"ok": false, "message": "Не хватает денег: нужно %s" % GameData.money_text(cost)}
	(state.orders as Array).append({
		"product": product,
		"qty": amount,
		"time": DELIVERY_TIME,
	})
	order_placed.emit(product, amount, cost)
	return {
		"ok": true,
		"message": "Заказано %d × %s за %s. Доставка через %d с" % [
			amount,
			GameData.product_name(product),
			GameData.money_text(cost),
			int(DELIVERY_TIME),
		],
	}


func collect(crate_id: int) -> Dictionary:
	for i in range(crates.size()):
		var crate: Dictionary = crates[i]
		if int(crate["id"]) != crate_id:
			continue
		var product := int(crate["product"])
		var qty := int(crate["qty"])
		state.add_warehouse(product, qty)
		_remove_persisted(product, qty)
		var node: Node3D = crate["node"]
		var pos := Vector3.ZERO
		if is_instance_valid(node):
			pos = node.global_position
			node.queue_free()
		crates.remove_at(i)
		crate_collected.emit(product, qty)
		return {
			"ok": true,
			"message": "Разгружено: %s +%d шт." % [GameData.product_name(product), qty],
			"position": pos + Vector3(0.0, 1.4, 0.0),
			"qty": qty,
			"product": product,
		}
	return {"ok": false, "message": "Ящик уже разгружен"}


func get_ui() -> Dictionary:
	var lines: Array[String] = []
	var parts: Array[String] = []
	for i in range(GameData.PRODUCTS.size()):
		parts.append("%s: %d" % [GameData.product_name(i), state.warehouse_count(i)])
	lines.append("Склад — " + " · ".join(parts))
	if not (state.orders as Array).is_empty():
		var eta := 9999.0
		for order in state.orders:
			eta = minf(eta, float(order.get("time", 0.0)))
		lines.append("Заказов в пути: %d · ближайший через %d с" % [
			(state.orders as Array).size(),
			int(ceil(eta)),
		])
	else:
		lines.append("Заказов в пути нет")
	if not crates.is_empty():
		lines.append("На улице ждёт ящиков: %d — разгрузите их" % crates.size())
	else:
		lines.append("Доставленных ящиков нет")

	var buttons: Array[Dictionary] = []
	for i in range(GameData.PRODUCTS.size()):
		for qty in [10, 25]:
			var cost: int = qty * GameData.buy_price(i)
			buttons.append({
				"label": "%s ×%d — %s" % [GameData.product_name(i), qty, GameData.money_text(cost)],
				"product": i,
				"qty": qty,
			})
	return {
		"visible": true,
		"title": "ТЕРМИНАЛ ЗАКАЗОВ",
		"body": "\n".join(lines),
		"buttons": buttons,
		"signature": "%d|%d|%d" % [(state.orders as Array).size(), crates.size(), int(state.money)],
	}


func _spawn_crate(product: int, qty: int, persist: bool) -> void:
	var spot_index := crates.size() % CRATE_SPOTS.size()
	var row := int(crates.size() / CRATE_SPOTS.size())
	var pos: Vector3 = CRATE_SPOTS[spot_index] + Vector3(0.0, 0.0, float(row) * 1.0)
	var node := Node3D.new()
	node.name = "Crate%d" % next_crate_id
	node.position = pos
	root.add_child(node)

	_box(node, Vector3(0.85, 0.70, 0.80), Vector3(0.0, 0.35, 0.0), Color(0.55, 0.40, 0.24))
	_box(node, Vector3(0.88, 0.10, 0.83), Vector3(0.0, 0.12, 0.0), Color(0.38, 0.27, 0.16))
	_box(node, Vector3(0.88, 0.10, 0.83), Vector3(0.0, 0.60, 0.0), Color(0.38, 0.27, 0.16))
	_box(node, Vector3(0.10, 0.72, 0.83), Vector3(-0.40, 0.36, 0.0), Color(0.44, 0.32, 0.19))
	_box(node, Vector3(0.10, 0.72, 0.83), Vector3(0.40, 0.36, 0.0), Color(0.44, 0.32, 0.19))
	_box(node, Vector3(0.52, 0.30, 0.04), Vector3(0.0, 0.40, 0.41), GameData.product_color(product))

	var label := Label3D.new()
	label.text = "%s\n+%d шт." % [GameData.product_name(product), qty]
	label.font_size = 44
	label.pixel_size = 0.005
	label.outline_size = 8
	label.modulate = Color(1.0, 0.96, 0.82)
	label.outline_modulate = Color(0.10, 0.08, 0.06)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0.0, 1.15, 0.0)
	node.add_child(label)

	var body := StaticBody3D.new()
	body.collision_layer = GameData.LAYER_WORLD | GameData.LAYER_INTERACT
	body.collision_mask = 0
	body.set_meta("interact_type", "delivery")
	body.set_meta("interact_id", next_crate_id)
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.05, 1.1, 1.0)
	shape_node.shape = shape
	shape_node.position = Vector3(0.0, 0.55, 0.0)
	body.add_child(shape_node)
	node.add_child(body)

	crates.append({
		"id": next_crate_id,
		"node": node,
		"product": product,
		"qty": qty,
	})
	next_crate_id += 1
	if persist:
		(state.deliveries as Array).append({"product": product, "qty": qty})
	_ensure_truck()


func _remove_persisted(product: int, qty: int) -> void:
	var deliveries: Array = state.deliveries
	for i in range(deliveries.size()):
		var entry: Dictionary = deliveries[i]
		if int(entry.get("product", -1)) == product and int(entry.get("qty", 0)) == qty:
			deliveries.remove_at(i)
			return
	if not deliveries.is_empty():
		deliveries.pop_back()


func _ensure_truck() -> void:
	if not truck.is_empty():
		var node: Node3D = truck.get("node")
		if is_instance_valid(node):
			return
	depart_timer = -1.0
	depart_speed = 0.0
	truck = CarBuilder.build(root, {
		"type": "truck",
		"position": TRUCK_POS,
		"color": Color(0.20, 0.42, 0.30),
	})


func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = _get_box_mesh(size)
	mesh.position = pos
	mesh.material_override = _material(color)
	parent.add_child(mesh)
	return mesh


static func _material(color: Color) -> StandardMaterial3D:
	var key := color.to_html(true)
	var cached: StandardMaterial3D = _materials.get(key)
	if cached != null:
		return cached
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.8
	_materials[key] = mat
	return mat


static func _get_box_mesh(size: Vector3) -> BoxMesh:
	var key := "b%.3f_%.3f_%.3f" % [size.x, size.y, size.z]
	var cached: BoxMesh = _meshes.get(key)
	if cached != null:
		return cached
	var mesh := BoxMesh.new()
	mesh.size = size
	_meshes[key] = mesh
	return mesh
