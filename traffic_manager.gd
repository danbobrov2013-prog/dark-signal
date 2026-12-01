extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — дорожное движение
#  Машины едут по улице, крутят колёса и включают фары.
#  Возле магазина стоит служебный пикап с открытым багажником.
# ============================================================

const CarBuilder = preload("res://scripts/car_builder.gd")

const ROAD_LEFT := -38.0
const ROAD_RIGHT := 38.0
const LANE_FORWARD := 24.2
const LANE_BACKWARD := 27.8

var root: Node3D
var cars: Array[Dictionary] = []
var demo_car: Dictionary = {}
var demo: Dictionary = {}


func setup(parent: Node3D) -> void:
	root = Node3D.new()
	root.name = "Traffic"
	parent.add_child(root)

	var all_types := CarBuilder.types()
	var lane := 0
	for i in range(6):
		var type: String = all_types[i % all_types.size()]
		var forward := lane % 2 == 0
		var x := ROAD_LEFT + (ROAD_RIGHT - ROAD_LEFT) * float(i) / 6.0
		var z := LANE_FORWARD if forward else LANE_BACKWARD
		var car := CarBuilder.build(root, {
			"type": type,
			"position": Vector3(x, 0.0, z),
			"rotation": 0.0 if forward else PI,
		})
		cars.append({
			"car": car,
			"dir": 1.0 if forward else -1.0,
			"speed": randf_range(4.8, 7.2),
			"night": 0.0,
			"night_target": 0.0,
		})
		lane += 1

	# служебный пикап у магазина
	var pickup := CarBuilder.build(root, {
		"type": "pickup",
		"position": Vector3(8.6, 0.0, 20.7),
		"rotation": 0.0,
	})
	demo_car = pickup
	CarBuilder.set_trunk(pickup, true)
	CarBuilder.set_door(pickup, 0, true)
	demo = {"car": pickup, "age": 0.0}


func update(delta: float, night: bool, player_position := Vector3.ZERO) -> void:
	var target := 1.0 if night else 0.0
	for entry in cars:
		var car: Dictionary = entry["car"]
		var node: Node3D = car.get("node")
		if not is_instance_valid(node):
			continue
		var dir := float(entry["dir"])
		var speed := float(entry["speed"])
		node.position.x += dir * speed * delta
		if node.position.x > ROAD_RIGHT:
			node.position.x = ROAD_LEFT
		elif node.position.x < ROAD_LEFT:
			node.position.x = ROAD_RIGHT
		entry["night"] = lerpf(float(entry["night"]), target, minf(1.0, delta * 2.0))
		var lights := float(entry["night"]) > 0.5
		CarBuilder.animate(car, delta, speed, 0.0, lights)

	# у служебной машины двери и багажник плавно закрываются при приближении игрока
	if not demo.is_empty():
		var car: Dictionary = demo["car"]
		var node: Node3D = car.get("node")
		if is_instance_valid(node):
			demo["age"] = float(demo["age"]) + delta
			var near := node.global_position.distance_to(player_position) < 4.5
			if near and float(demo["age"]) > 1.5:
				CarBuilder.set_trunk(car, false)
				CarBuilder.set_door(car, 0, false)
			CarBuilder.animate(car, delta, 0.0, 0.0, night)


func clear() -> void:
	for entry in cars:
		var car: Dictionary = entry["car"]
		var node: Node3D = car.get("node")
		if is_instance_valid(node):
			node.queue_free()
	cars.clear()
	if not demo.is_empty():
		var car: Dictionary = demo["car"]
		var node: Node3D = car.get("node")
		if is_instance_valid(node):
			node.queue_free()
	demo = {}
	demo_car = {}
