extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — CarBuilder
#  Восемь типов машин из простых фигур: седан, хэтчбек,
#  универсал, фургон, пикап, грузовик, такси и полиция.
#  Колёса, фары, двери, багажник и капот — всё кодом.
# ============================================================

const GLASS := Color(0.42, 0.60, 0.72)
const TIRE := Color(0.10, 0.10, 0.12)
const RIM := Color(0.68, 0.70, 0.74)
const DARK := Color(0.18, 0.18, 0.20)

static var _materials: Dictionary = {}
static var _meshes: Dictionary = {}


static func types() -> Array[String]:
	return ["sedan", "hatchback", "wagon", "van", "pickup", "truck", "taxi", "police"]


static func build(parent: Node3D, params: Dictionary = {}) -> Dictionary:
	var type := String(params.get("type", "sedan"))
	var cfg := _config(type)
	var length: float = float(cfg["length"])
	var width: float = float(cfg["width"])
	var body_h: float = float(cfg["body_h"])
	var body_y: float = float(cfg["body_y"])
	var cabin_len: float = float(cfg["cabin_len"])
	var cabin_x: float = length * float(cfg["cabin_x"])
	var cabin_h: float = float(cfg["cabin_h"])
	var wheel_r: float = float(cfg["wheel_r"])
	var style := String(cfg["style"])
	var color: Color = params.get("color", cfg["color"])

	var node := Node3D.new()
	node.name = "Car_%s" % type
	node.position = params.get("position", Vector3.ZERO)
	node.rotation.y = float(params.get("rotation", 0.0))
	parent.add_child(node)

	var body := Node3D.new()
	node.add_child(body)

	# кузов и днище
	_box(body, Vector3(length, body_h, width), Vector3(0.0, body_y, 0.0), color)
	_box(body, Vector3(length * 0.98, 0.22, width * 0.82), Vector3(0.0, body_y - body_h * 0.5 - 0.06, 0.0), DARK)
	_box(body, Vector3(length * 0.98, 0.06, width * 0.96), Vector3(0.0, body_y - body_h * 0.5 + 0.03, 0.0), color.darkened(0.22))

	var top_y := body_y + body_h * 0.5
	var trunk: Dictionary = {}
	var hood: Dictionary = {}
	var doors: Array[Dictionary] = []

	if style == "van":
		_add_van_details(body, length, width, body_y, body_h, color)
	elif style == "pickup":
		_add_cabin(body, cabin_len, cabin_x, cabin_h, top_y, width, color)
		_add_pickup_bed(body, length, width, top_y, color, cabin_x - cabin_len * 0.5 - 0.05)
	elif style == "truck":
		_add_cabin(body, cabin_len, cabin_x, cabin_h, top_y, width, color)
		_add_truck_cargo(body, length, width, top_y, color)
	else:
		_add_cabin(body, cabin_len, cabin_x, cabin_h, top_y, width, color)
	if style == "taxi":
		_add_taxi_sign(body, top_y + cabin_h + 0.12)
	elif style == "police":
		_add_police_details(body, length, width, top_y + cabin_h + 0.11, cabin_x)

	# капот и крышка багажника
	var front_deck := length * 0.5 - (cabin_x + cabin_len * 0.5)
	if style != "van" and front_deck > 0.25:
		_box(body, Vector3(front_deck, 0.10, width * 0.90), Vector3(cabin_x + cabin_len * 0.5 + front_deck * 0.5, top_y + 0.02, 0.0), color.darkened(0.08))
	if style != "van" and style != "pickup" and style != "truck":
		var rear_deck := (cabin_x - cabin_len * 0.5) - (-length * 0.5)
		if rear_deck > 0.2:
			_box(body, Vector3(rear_deck, 0.10, width * 0.90), Vector3(-length * 0.5 + rear_deck * 0.5, top_y + 0.02, 0.0), color.darkened(0.08))
			trunk = _add_trunk(body, length, width, top_y, color)
		hood = _add_hood(body, length, width, top_y, color)

	# бамперы, решётка, номерные знаки
	_box(body, Vector3(0.18, 0.24, width * 0.98), Vector3(length * 0.5 + 0.04, 0.55, 0.0), DARK)
	_box(body, Vector3(0.18, 0.24, width * 0.98), Vector3(-length * 0.5 - 0.04, 0.55, 0.0), DARK)
	_box(body, Vector3(0.05, 0.16, width * 0.52), Vector3(length * 0.5 + 0.01, body_y - 0.08, 0.0), Color(0.12, 0.12, 0.13))
	_box(body, Vector3(0.05, 0.13, 0.46), Vector3(length * 0.5 + 0.02, 0.60, 0.0), Color(0.92, 0.92, 0.88))
	_box(body, Vector3(0.05, 0.13, 0.46), Vector3(-length * 0.5 - 0.02, 0.60, 0.0), Color(0.92, 0.92, 0.88))

	# фары и стопы
	var head_mat := _emissive(Color(1.0, 0.94, 0.72), 0.0)
	var tail_mat := _emissive(Color(0.92, 0.16, 0.14), 0.0)
	for side in [-1.0, 1.0]:
		var head_lamp := _box(body, Vector3(0.07, 0.15, 0.30), Vector3(length * 0.5 + 0.05, body_y + 0.10, side * width * 0.30), color)
		head_lamp.material_override = head_mat
		var tail_lamp := _box(body, Vector3(0.07, 0.14, 0.28), Vector3(-length * 0.5 - 0.05, body_y + 0.13, side * width * 0.32), color)
		tail_lamp.material_override = tail_mat

	# двери
	if style != "van":
		doors = _add_doors(body, cabin_len, cabin_x, cabin_h, body_h, body_y, width, color)
	else:
		doors = _add_van_doors(body, length, width, body_y, body_h, color)

	# колёса
	var wheels: Array[Dictionary] = []
	var axles: Array = cfg["axles"]
	for a in range(axles.size()):
		var axle_x: float = length * float(axles[a])
		for side in [-1.0, 1.0]:
			var steer_node := Node3D.new()
			steer_node.position = Vector3(axle_x, wheel_r, side * (width * 0.5 - 0.02))
			node.add_child(steer_node)
			var spin_node := Node3D.new()
			steer_node.add_child(spin_node)
			var tire := _cyl(spin_node, wheel_r, wheel_r, 0.27, Vector3.ZERO, TIRE)
			tire.rotation.x = PI * 0.5
			var hub := _cyl(spin_node, wheel_r * 0.46, wheel_r * 0.46, 0.285, Vector3.ZERO, RIM)
			hub.rotation.x = PI * 0.5
			_box(spin_node, Vector3(wheel_r * 1.15, 0.07, 0.29), Vector3.ZERO, RIM)
			wheels.append({
				"steer": steer_node,
				"spin": spin_node,
				"front": a == 0,
			})

	return {
		"node": node,
		"body": body,
		"type": type,
		"wheels": wheels,
		"doors": doors,
		"trunk": trunk,
		"hood": hood,
		"head_mat": head_mat,
		"tail_mat": tail_mat,
		"spin": 0.0,
		"wheel_r": wheel_r,
		"length": length,
		"width": width,
	}


static func animate(car: Dictionary, delta: float, speed := 0.0, steer := 0.0, lights_on := false) -> void:
	var node: Node3D = car.get("node")
	if not is_instance_valid(node):
		return
	var wheel_r: float = maxf(0.08, float(car.get("wheel_r", 0.34)))
	var spin := float(car.get("spin", 0.0)) + speed / wheel_r * delta
	car["spin"] = spin
	var wheels: Array = car.get("wheels", [])
	for w in wheels:
		var spin_node: Node3D = w["spin"]
		if is_instance_valid(spin_node):
			spin_node.rotation.z = spin
		if bool(w["front"]):
			var steer_node: Node3D = w["steer"]
			if is_instance_valid(steer_node):
				steer_node.rotation.y = lerp_angle(steer_node.rotation.y, steer, minf(1.0, delta * 7.0))
	var body: Node3D = car.get("body")
	if is_instance_valid(body):
		var amount := clampf(absf(speed) / 6.0, 0.0, 1.0)
		body.position.y = sin(spin * 0.55) * 0.006 * amount
		body.rotation.z = sin(spin * 0.4) * 0.004 * amount
	_animate_lids(car, delta)
	_set_light_state(car, lights_on)


static func set_door(car: Dictionary, index: int, open: bool) -> void:
	var doors: Array = car.get("doors", [])
	if index < 0 or index >= doors.size():
		return
	var door: Dictionary = doors[index]
	door["target"] = (1.0 if bool(door["right"]) else -1.0) * (1.05 if open else 0.0)


static func set_trunk(car: Dictionary, open: bool) -> void:
	var trunk: Dictionary = car.get("trunk", {})
	if not trunk.is_empty():
		trunk["target"] = 1.08 if open else 0.0


static func set_hood(car: Dictionary, open: bool) -> void:
	var hood: Dictionary = car.get("hood", {})
	if not hood.is_empty():
		hood["target"] = -0.85 if open else 0.0


# ------------------------------------------------------------
#  Детали кузова
# ------------------------------------------------------------
static func _add_cabin(body: Node3D, cabin_len: float, cabin_x: float, cabin_h: float, top_y: float, width: float, color: Color) -> void:
	var cab_y := top_y + cabin_h * 0.5
	_box(body, Vector3(cabin_len, cabin_h, width * 0.86), Vector3(cabin_x, cab_y, 0.0), color.darkened(0.06))
	_box(body, Vector3(cabin_len * 1.02, 0.07, width * 0.90), Vector3(cabin_x, top_y + cabin_h, 0.0), color.darkened(0.16))
	# лобовое и заднее стекло
	_box(body, Vector3(0.045, cabin_h * 0.56, width * 0.76), Vector3(cabin_x + cabin_len * 0.5 - 0.02, cab_y + cabin_h * 0.08, 0.0), GLASS)
	_box(body, Vector3(0.045, cabin_h * 0.50, width * 0.74), Vector3(cabin_x - cabin_len * 0.5 + 0.02, cab_y + cabin_h * 0.06, 0.0), GLASS)
	# боковые стёкла
	for side in [-1.0, 1.0]:
		_box(body, Vector3(cabin_len * 0.78, cabin_h * 0.46, 0.035), Vector3(cabin_x, cab_y + cabin_h * 0.08, side * width * 0.432), GLASS)
		# стойки
		_box(body, Vector3(0.07, cabin_h * 0.52, width * 0.88), Vector3(cabin_x - cabin_len * 0.18, cab_y + cabin_h * 0.05, 0.0), color.darkened(0.10))


static func _add_van_details(body: Node3D, length: float, width: float, body_y: float, body_h: float, color: Color) -> void:
	var top_y := body_y + body_h * 0.5
	_box(body, Vector3(length * 0.98, 0.08, width * 0.94), Vector3(0.0, top_y, 0.0), color.darkened(0.12))
	# лобовое стекло и окна кабины
	_box(body, Vector3(0.05, 0.58, width * 0.76), Vector3(length * 0.5 - 0.06, body_y + 0.18, 0.0), GLASS)
	for side in [-1.0, 1.0]:
		_box(body, Vector3(0.85, 0.52, 0.04), Vector3(length * 0.28, body_y + 0.18, side * width * 0.487), GLASS)
		_box(body, Vector3(0.75, 0.46, 0.04), Vector3(-0.20, body_y + 0.18, side * width * 0.487), GLASS)
		_box(body, Vector3(0.06, body_h * 0.8, 0.04), Vector3(0.72, body_y, side * width * 0.492), Color(0.30, 0.31, 0.33))
	# полоса по борту
	for side in [-1.0, 1.0]:
		_box(body, Vector3(length * 0.86, 0.13, 0.025), Vector3(-0.15, body_y - 0.18, side * width * 0.5), color.lightened(0.18))


static func _add_van_doors(body: Node3D, length: float, width: float, body_y: float, body_h: float, color: Color) -> Array[Dictionary]:
	var doors: Array[Dictionary] = []
	# сдвижная дверь с каждой стороны
	for side in [-1.0, 1.0]:
		var pivot := Node3D.new()
		pivot.position = Vector3(0.95, body_y, side * (width * 0.5 + 0.01))
		body.add_child(pivot)
		var right := side > 0.0
		_box(pivot, Vector3(1.15, body_h * 0.82, 0.035), Vector3(-0.58, 0.0, 0.0), color.darkened(0.04))
		_box(pivot, Vector3(0.8, 0.45, 0.045), Vector3(-0.58, body_h * 0.18, side * 0.01), GLASS)
		_box(pivot, Vector3(0.12, 0.05, 0.05), Vector3(-1.02, -0.05, side * 0.03), Color(0.72, 0.72, 0.72))
		doors.append({"node": pivot, "target": 0.0, "right": right})
	return doors


static func _add_pickup_bed(body: Node3D, length: float, width: float, top_y: float, color: Color, bed_end: float) -> void:
	var bed_start := -length * 0.5 + 0.05
	var bed_center := (bed_start + bed_end) * 0.5
	var bed_len := bed_end - bed_start
	_box(body, Vector3(bed_len, 0.08, width * 0.88), Vector3(bed_center, top_y + 0.04, 0.0), color.darkened(0.18))
	for side in [-1.0, 1.0]:
		_box(body, Vector3(bed_len, 0.34, 0.08), Vector3(bed_center, top_y + 0.19, side * width * 0.44), color)
		_box(body, Vector3(bed_len, 0.05, 0.10), Vector3(bed_center, top_y + 0.36, side * width * 0.44), color.darkened(0.12))
	_box(body, Vector3(0.08, 0.34, width * 0.88), Vector3(bed_start, top_y + 0.19, 0.0), color.darkened(0.06))


static func _add_truck_cargo(body: Node3D, length: float, width: float, top_y: float, color: Color) -> void:
	var cargo_len := length * 0.62
	var cargo_x := -length * 0.16
	_box(body, Vector3(cargo_len, 1.95, width * 0.98), Vector3(cargo_x, top_y + 1.02, 0.0), Color(0.88, 0.88, 0.84))
	_box(body, Vector3(cargo_len * 1.01, 0.10, width * 1.01), Vector3(cargo_x, top_y + 2.02, 0.0), color.darkened(0.12))
	for side in [-1.0, 1.0]:
		_box(body, Vector3(cargo_len * 0.92, 0.10, 0.05), Vector3(cargo_x, top_y + 1.55, side * width * 0.495), Color(0.55, 0.56, 0.58))
	_box(body, Vector3(0.06, 1.7, width * 0.80), Vector3(cargo_x - cargo_len * 0.5 - 0.01, top_y + 1.0, 0.0), Color(0.70, 0.70, 0.68))


static func _add_doors(body: Node3D, cabin_len: float, cabin_x: float, cabin_h: float, body_h: float, body_y: float, width: float, color: Color) -> Array[Dictionary]:
	var doors: Array[Dictionary] = []
	var height := body_h + cabin_h * 0.45
	var center_y := body_y + cabin_h * 0.20
	var hinge_x := cabin_x + cabin_len * 0.42
	for side in [-1.0, 1.0]:
		var pivot := Node3D.new()
		pivot.position = Vector3(hinge_x, center_y, side * (width * 0.5 + 0.015))
		body.add_child(pivot)
		var right := side > 0.0
		_box(pivot, Vector3(cabin_len * 0.84, height, 0.035), Vector3(-cabin_len * 0.42, 0.0, 0.0), color.darkened(0.03))
		_box(pivot, Vector3(cabin_len * 0.58, cabin_h * 0.30, 0.045), Vector3(-cabin_len * 0.42, height * 0.22, side * 0.012), GLASS)
		_box(pivot, Vector3(0.14, 0.04, 0.06), Vector3(-cabin_len * 0.74, -height * 0.10, side * 0.035), Color(0.78, 0.79, 0.80))
		doors.append({"node": pivot, "target": 0.0, "right": right})
	return doors


static func _add_taxi_sign(body: Node3D, y: float) -> void:
	var sign_mat := _emissive(Color(1.0, 0.86, 0.28), 1.1)
	var sign := _box(body, Vector3(0.66, 0.20, 0.26), Vector3(0.0, y, 0.0), Color(1.0, 0.86, 0.28))
	sign.material_override = sign_mat
	for side in [-1.0, 1.0]:
		_box(body, Vector3(1.9, 0.10, 0.03), Vector3(0.0, y - 0.55, side * 0.90), Color(0.16, 0.16, 0.18))
		_box(body, Vector3(0.20, 0.34, 0.04), Vector3(-1.30, y - 0.55, side * 0.91), Color(0.98, 0.98, 0.94))


static func _add_police_details(body: Node3D, length: float, width: float, y: float, cabin_x: float) -> void:
	var red_mat := _emissive(Color(0.95, 0.15, 0.12), 1.6)
	var blue_mat := _emissive(Color(0.18, 0.36, 0.98), 1.6)
	var red := _box(body, Vector3(0.42, 0.16, 0.24), Vector3(cabin_x - 0.24, y, 0.0), Color(0.95, 0.15, 0.12))
	red.material_override = red_mat
	var blue := _box(body, Vector3(0.42, 0.16, 0.24), Vector3(cabin_x + 0.24, y, 0.0), Color(0.18, 0.36, 0.98))
	blue.material_override = blue_mat
	for side in [-1.0, 1.0]:
		_box(body, Vector3(length * 0.62, 0.24, 0.035), Vector3(-0.05, y - 0.72, side * width * 0.502), Color(0.16, 0.28, 0.62))
		_box(body, Vector3(0.34, 0.22, 0.05), Vector3(0.0, y - 0.72, side * width * 0.515), Color(0.95, 0.95, 0.92))


static func _add_trunk(body: Node3D, length: float, width: float, top_y: float, color: Color) -> Dictionary:
	var pivot := Node3D.new()
	pivot.position = Vector3(-length * 0.5 + 0.05, top_y + 0.05, 0.0)
	body.add_child(pivot)
	_box(pivot, Vector3(length * 0.20, 0.07, width * 0.84), Vector3(length * 0.10, 0.0, 0.0), color.darkened(0.10))
	return {"node": pivot, "target": 0.0}


static func _add_hood(body: Node3D, length: float, width: float, top_y: float, color: Color) -> Dictionary:
	var pivot := Node3D.new()
	pivot.position = Vector3(length * 0.5 - 0.05, top_y + 0.06, 0.0)
	body.add_child(pivot)
	_box(pivot, Vector3(length * 0.18, 0.06, width * 0.86), Vector3(-length * 0.09, 0.0, 0.0), color.darkened(0.13))
	return {"node": pivot, "target": 0.0}


static func _animate_lids(car: Dictionary, delta: float) -> void:
	var doors: Array = car.get("doors", [])
	for door in doors:
		var pivot: Node3D = door["node"]
		if is_instance_valid(pivot):
			pivot.rotation.y = lerpf(pivot.rotation.y, float(door["target"]), minf(1.0, delta * 5.0))
	var trunk: Dictionary = car.get("trunk", {})
	if not trunk.is_empty():
		var tp: Node3D = trunk["node"]
		if is_instance_valid(tp):
			tp.rotation.z = lerpf(tp.rotation.z, float(trunk["target"]), minf(1.0, delta * 5.0))
	var hood: Dictionary = car.get("hood", {})
	if not hood.is_empty():
		var hp: Node3D = hood["node"]
		if is_instance_valid(hp):
			hp.rotation.z = lerpf(hp.rotation.z, float(hood["target"]), minf(1.0, delta * 5.0))


static func _set_light_state(car: Dictionary, lights_on: bool) -> void:
	var head: StandardMaterial3D = car.get("head_mat")
	if head != null:
		head.emission_energy_multiplier = 2.4 if lights_on else 0.0
	var tail: StandardMaterial3D = car.get("tail_mat")
	if tail != null:
		tail.emission_energy_multiplier = 1.15 if lights_on else 0.18


# ------------------------------------------------------------
#  Конфигурация типов
# ------------------------------------------------------------
static func _config(type: String) -> Dictionary:
	match type:
		"hatchback":
			return {"length": 3.75, "width": 1.74, "body_h": 0.50, "body_y": 0.78,
				"cabin_len": 2.00, "cabin_x": -0.11, "cabin_h": 0.66,
				"wheel_r": 0.32, "style": "hatchback", "color": Color(0.80, 0.28, 0.24),
				"axles": [0.33, -0.33]}
		"wagon":
			return {"length": 4.70, "width": 1.84, "body_h": 0.50, "body_y": 0.80,
				"cabin_len": 2.90, "cabin_x": -0.07, "cabin_h": 0.62,
				"wheel_r": 0.34, "style": "wagon", "color": Color(0.28, 0.52, 0.36),
				"axles": [0.33, -0.33]}
		"van":
			return {"length": 4.90, "width": 1.92, "body_h": 1.25, "body_y": 1.00,
				"cabin_len": 0.0, "cabin_x": 0.0, "cabin_h": 0.0,
				"wheel_r": 0.36, "style": "van", "color": Color(0.88, 0.88, 0.85),
				"axles": [0.32, -0.32]}
		"pickup":
			return {"length": 5.10, "width": 1.90, "body_h": 0.55, "body_y": 0.85,
				"cabin_len": 1.70, "cabin_x": 0.14, "cabin_h": 0.72,
				"wheel_r": 0.37, "style": "pickup", "color": Color(0.35, 0.42, 0.55),
				"axles": [0.32, -0.32]}
		"truck":
			return {"length": 6.60, "width": 2.15, "body_h": 0.70, "body_y": 0.95,
				"cabin_len": 1.90, "cabin_x": 0.30, "cabin_h": 1.00,
				"wheel_r": 0.44, "style": "truck", "color": Color(0.22, 0.38, 0.62),
				"axles": [0.33, -0.12, -0.34]}
		"taxi":
			return {"length": 4.30, "width": 1.82, "body_h": 0.52, "body_y": 0.80,
				"cabin_len": 2.15, "cabin_x": -0.04, "cabin_h": 0.62,
				"wheel_r": 0.34, "style": "taxi", "color": Color(0.96, 0.76, 0.18),
				"axles": [0.33, -0.33]}
		"police":
			return {"length": 4.35, "width": 1.84, "body_h": 0.52, "body_y": 0.80,
				"cabin_len": 2.15, "cabin_x": -0.04, "cabin_h": 0.62,
				"wheel_r": 0.34, "style": "police", "color": Color(0.92, 0.93, 0.95),
				"axles": [0.33, -0.33]}
		_:
			return {"length": 4.30, "width": 1.82, "body_h": 0.52, "body_y": 0.80,
				"cabin_len": 2.15, "cabin_x": -0.04, "cabin_h": 0.62,
				"wheel_r": 0.34, "style": "sedan", "color": Color(0.25, 0.44, 0.72),
				"axles": [0.33, -0.33]}


# ------------------------------------------------------------
#  Материалы и меши с кешем
# ------------------------------------------------------------
static func _material(color: Color, roughness := 0.62) -> StandardMaterial3D:
	var key := "%s|%.2f" % [color.to_html(true), roughness]
	var cached: StandardMaterial3D = _materials.get(key)
	if cached != null:
		return cached
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = 0.15
	_materials[key] = mat
	return mat


static func _emissive(color: Color, energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	mat.roughness = 0.35
	return mat


static func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = _get_box_mesh(size)
	mesh.position = pos
	mesh.material_override = _material(color)
	parent.add_child(mesh)
	return mesh


static func _cyl(parent: Node3D, top_radius: float, bottom_radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = _get_cyl_mesh(top_radius, bottom_radius, height)
	mesh.position = pos
	mesh.material_override = _material(color)
	parent.add_child(mesh)
	return mesh


static func _get_box_mesh(size: Vector3) -> BoxMesh:
	var key := "b%.3f_%.3f_%.3f" % [size.x, size.y, size.z]
	var cached: BoxMesh = _meshes.get(key)
	if cached != null:
		return cached
	var mesh := BoxMesh.new()
	mesh.size = size
	_meshes[key] = mesh
	return mesh


static func _get_cyl_mesh(top_radius: float, bottom_radius: float, height: float) -> CylinderMesh:
	var key := "c%.3f_%.3f_%.3f" % [top_radius, bottom_radius, height]
	var cached: CylinderMesh = _meshes.get(key)
	if cached != null:
		return cached
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 2
	_meshes[key] = mesh
	return mesh
