extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — жители города
#  Продавцы, уборщик, кладовщик, прохожие и вор.
#  Все модели строит PersonBuilder.
# ============================================================

const PersonBuilder = preload("res://scripts/person_builder.gd")
const GameData = preload("res://scripts/game_data.gd")

var root: Node3D
var actors: Array[Dictionary] = []
var thief_timer := 24.0
var thief: Dictionary = {}


func setup(parent: Node3D, register_positions: Array) -> void:
	root = Node3D.new()
	root.name = "AmbientPeople"
	parent.add_child(root)

	for i in range(register_positions.size()):
		var pos: Vector3 = register_positions[i]["pos"]
		_add_static("seller", pos + Vector3(0.0, 0.0, 0.95), PI, i)

	_add_static("stock", Vector3(-2.2, 0.0, -11.4), 0.35, 900)
	_add_patrol("cleaner", [
		Vector3(-7.2, 0.0, 8.4), Vector3(-7.2, 0.0, -10.4),
		Vector3(7.2, 0.0, -10.4), Vector3(7.2, 0.0, 8.4),
	], 1.05, 901)
	_add_patrol("passerby", [
		Vector3(-26.0, 0.0, 15.4), Vector3(26.0, 0.0, 15.4),
	], 1.25, 902)
	_add_patrol("passerby", [
		Vector3(24.0, 0.0, 14.1), Vector3(-24.0, 0.0, 14.1),
	], 1.15, 903)


func update(delta: float) -> void:
	for actor in actors:
		_update_actor(actor, delta)
	_update_thief(delta)


func clear_thief() -> void:
	_free_thief()
	thief_timer = randf_range(26.0, 42.0)


func spawn_thief_now() -> void:
	if not thief.is_empty():
		return
	_spawn_thief()


func set_role_active(role: String, active: bool) -> void:
	for actor in actors:
		if String(actor.get("role", "")) != role:
			continue
		var node: Node3D = actor["node"]
		if is_instance_valid(node):
			node.visible = active


func role_visible(role: String) -> bool:
	for actor in actors:
		if String(actor.get("role", "")) != role:
			continue
		var node: Node3D = actor["node"]
		if is_instance_valid(node):
			return node.visible
	return false


func _add_static(kind: String, pos: Vector3, rot_y: float, id: int) -> Dictionary:
	var parts := PersonBuilder.build(root, {"kind": kind, "interact_id": id})
	var node: Node3D = parts["node"]
	node.position = pos
	node.rotation.y = rot_y
	var actor := {
		"kind": "static",
		"role": kind,
		"parts": parts,
		"node": node,
		"breathe_offset": randf() * TAU,
	}
	actors.append(actor)
	return actor


func _add_patrol(kind: String, path: Array, speed: float, _id: int) -> Dictionary:
	var parts := PersonBuilder.build(root, {"kind": kind})
	var node: Node3D = parts["node"]
	node.position = path[0]
	var actor := {
		"kind": "patrol",
		"role": kind,
		"parts": parts,
		"node": node,
		"path": path,
		"index": 1,
		"direction": 1,
		"speed": speed,
		"wait": 0.0,
	}
	actors.append(actor)
	return actor


func _update_actor(actor: Dictionary, delta: float) -> void:
	var node: Node3D = actor["node"]
	if not is_instance_valid(node):
		return
	if not node.visible:
		return
	if String(actor["kind"]) != "patrol":
		PersonBuilder.animate(actor["parts"], delta, false, false)
		return
	var wait := float(actor["wait"])
	if wait > 0.0:
		actor["wait"] = wait - delta
		PersonBuilder.animate(actor["parts"], delta, false, false)
		return
	var path: Array = actor["path"]
	var index := int(actor["index"])
	var target: Vector3 = path[index]
	var pos := node.position
	var flat := Vector3(target.x - pos.x, 0.0, target.z - pos.z)
	if flat.length() <= 0.18:
		actor["wait"] = randf_range(0.2, 0.8)
		_advance_patrol(actor)
		PersonBuilder.animate(actor["parts"], delta, false, false)
		return
	var dir := flat.normalized()
	var step := float(actor["speed"]) * delta
	if step > flat.length():
		step = flat.length()
	node.position = pos + dir * step
	node.rotation.y = lerp_angle(node.rotation.y, atan2(dir.x, dir.z), minf(1.0, 8.0 * delta))
	PersonBuilder.animate(actor["parts"], delta, true, false)


func _advance_patrol(actor: Dictionary) -> void:
	var path: Array = actor["path"]
	var direction := int(actor["direction"])
	var index := int(actor["index"]) + direction
	if index >= path.size() or index < 0:
		direction = -direction
		index = clampi(int(actor["index"]) + direction, 0, path.size() - 1)
	actor["direction"] = direction
	actor["index"] = index


# ------------------------------------------------------------
#  Вор: заходит в магазин, бродит у полок и уходит
# ------------------------------------------------------------
func _update_thief(delta: float) -> void:
	if thief.is_empty():
		thief_timer -= delta
		if thief_timer <= 0.0:
			_spawn_thief()
		return
	if not is_instance_valid(thief.get("node")):
		thief = {}
		return
	var node: Node3D = thief["node"]
	var path: Array = thief["path"]
	var index := int(thief["index"])
	if index >= path.size():
		var linger := float(thief.get("linger", 0.0)) - delta
		thief["linger"] = linger
		PersonBuilder.animate(thief["parts"], delta, false, true)
		if linger <= 0.0:
			_free_thief()
		return
	var target: Vector3 = path[index]
	var flat := Vector3(target.x - node.position.x, 0.0, target.z - node.position.z)
	if flat.length() <= 0.2:
		thief["index"] = index + 1
		thief["linger"] = 3.5
		PersonBuilder.animate(thief["parts"], delta, false, true)
		return
	var dir := flat.normalized()
	var step := 1.5 * delta
	if step > flat.length():
		step = flat.length()
	node.position += dir * step
	node.rotation.y = lerp_angle(node.rotation.y, atan2(dir.x, dir.z), minf(1.0, 8.0 * delta))
	PersonBuilder.animate(thief["parts"], delta, true, false)


func _spawn_thief() -> void:
	var parts := PersonBuilder.build(root, {"kind": "thief"})
	var node: Node3D = parts["node"]
	node.position = Vector3(14.0, 0.0, 14.8)
	thief = {
		"parts": parts,
		"node": node,
		"index": 0,
		"linger": 0.0,
		"path": [
			Vector3(4.0, 0.0, 14.4),
			Vector3(0.0, 0.0, 12.6),
			Vector3(0.0, 0.0, 8.8),
			Vector3(-1.8, 0.0, 1.0),
			Vector3(-1.8, 0.0, -3.0),
		],
	}
	PersonBuilder.animate(parts, 0.0, false, false)


func _free_thief() -> void:
	if not thief.is_empty():
		var node: Variant = thief.get("node")
		if node is Node3D and is_instance_valid(node):
			(node as Node3D).queue_free()
	thief = {}
	thief_timer = randf_range(30.0, 48.0)
