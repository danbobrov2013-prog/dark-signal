extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — PersonBuilder
#  Low-poly люди из простых фигур: покупатели, персонал,
#  воры и прохожие. Анимации ходьбы, дыхания и оплаты.
# ============================================================

const SKIN_COLORS := [
	Color(0.98, 0.82, 0.68), Color(0.92, 0.73, 0.55), Color(0.83, 0.63, 0.46),
	Color(0.68, 0.49, 0.35), Color(0.54, 0.38, 0.27), Color(0.99, 0.87, 0.76),
]
const SHIRT_COLORS := [
	Color(0.88, 0.38, 0.33), Color(0.24, 0.62, 0.64), Color(0.55, 0.42, 0.80),
	Color(0.94, 0.68, 0.25), Color(0.31, 0.55, 0.84), Color(0.34, 0.70, 0.44),
	Color(0.87, 0.47, 0.66), Color(0.90, 0.56, 0.26), Color(0.93, 0.91, 0.86),
]
const PANTS_COLORS := [
	Color(0.20, 0.24, 0.33), Color(0.30, 0.28, 0.26), Color(0.24, 0.32, 0.42),
	Color(0.16, 0.18, 0.22), Color(0.42, 0.36, 0.30),
]
const HAIR_COLORS := [
	Color(0.14, 0.10, 0.08), Color(0.28, 0.18, 0.11), Color(0.48, 0.32, 0.16),
	Color(0.72, 0.60, 0.38), Color(0.58, 0.20, 0.14), Color(0.82, 0.80, 0.76),
]

static var _materials: Dictionary = {}
static var _meshes: Dictionary = {}


static func build(parent: Node3D, params: Dictionary = {}) -> Dictionary:
	var kind := String(params.get("kind", "customer"))
	var skin: Color = params.get("skin", SKIN_COLORS[randi() % SKIN_COLORS.size()])
	var shirt: Color = params.get("shirt", SHIRT_COLORS[randi() % SHIRT_COLORS.size()])
	var pants: Color = params.get("pants", PANTS_COLORS[randi() % PANTS_COLORS.size()])
	var hair: Color = params.get("hair", HAIR_COLORS[randi() % HAIR_COLORS.size()])
	var shoe: Color = params.get("shoe", Color(0.12, 0.12, 0.14))
	var height_scale := float(params.get("height", randf_range(0.94, 1.07)))
	var sleeve := shirt.darkened(0.08)

	match kind:
		"seller":
			shirt = Color(0.20, 0.52, 0.38)
			pants = Color(0.18, 0.20, 0.24)
		"cleaner":
			shirt = Color(0.20, 0.42, 0.68)
			pants = Color(0.18, 0.26, 0.38)
		"stock":
			shirt = Color(0.95, 0.55, 0.16)
			pants = Color(0.22, 0.24, 0.28)
		"thief":
			shirt = Color(0.16, 0.16, 0.19)
			pants = Color(0.12, 0.12, 0.15)
			hair = Color(0.10, 0.09, 0.08)
		"guard":
			shirt = Color(0.14, 0.20, 0.34)
			pants = Color(0.12, 0.14, 0.18)

	var node := Node3D.new()
	node.scale = Vector3(height_scale, height_scale, height_scale)
	parent.add_child(node)

	var body := Node3D.new()
	node.add_child(body)

	# туловище, плечи и бёдра
	_box(body, Vector3(0.50, 0.56, 0.29), Vector3(0.0, 1.18, 0.0), shirt)
	_box(body, Vector3(0.43, 0.22, 0.27), Vector3(0.0, 0.93, 0.0), pants)
	_box(body, Vector3(0.56, 0.14, 0.30), Vector3(0.0, 1.44, 0.0), sleeve)
	_box(body, Vector3(0.16, 0.26, 0.27), Vector3(0.0, 1.44, 0.0), shirt.darkened(0.05))
	# воротник
	_box(body, Vector3(0.24, 0.05, 0.22), Vector3(0.0, 1.49, 0.04), shirt.lightened(0.15))
	# ремень
	_box(body, Vector3(0.44, 0.06, 0.28), Vector3(0.0, 0.86, 0.0), Color(0.16, 0.13, 0.11))

	if kind == "seller":
		_box(body, Vector3(0.42, 0.50, 0.035), Vector3(0.0, 1.06, 0.155), Color(0.16, 0.40, 0.30))
		_box(body, Vector3(0.16, 0.08, 0.02), Vector3(0.13, 1.30, 0.178), Color(1.0, 0.85, 0.40))
	elif kind == "stock":
		_box(body, Vector3(0.17, 0.44, 0.035), Vector3(-0.15, 1.16, 0.16), Color(0.98, 0.72, 0.16))
		_box(body, Vector3(0.17, 0.44, 0.035), Vector3(0.15, 1.16, 0.16), Color(0.98, 0.72, 0.16))
		_box(body, Vector3(0.48, 0.045, 0.03), Vector3(0.0, 1.22, 0.17), Color(0.90, 0.92, 0.94))
	elif kind == "cleaner":
		_box(body, Vector3(0.30, 0.34, 0.03), Vector3(0.0, 1.10, 0.16), Color(0.86, 0.88, 0.90))
	elif kind == "guard":
		_box(body, Vector3(0.46, 0.20, 0.32), Vector3(0.0, 1.28, 0.0), Color(0.10, 0.16, 0.28))
		_box(body, Vector3(0.08, 0.08, 0.02), Vector3(0.17, 1.30, 0.17), Color(1.0, 0.80, 0.28))
	elif kind == "customer":
		# сумка через плечо
		_box(body, Vector3(0.035, 0.62, 0.035), Vector3(0.18, 1.18, 0.10), Color(0.30, 0.22, 0.16))
		_box(body, Vector3(0.24, 0.24, 0.12), Vector3(0.28, 0.92, 0.10), Color(0.36, 0.26, 0.18))

	# шея и голова
	_cyl(body, 0.075, 0.085, 0.14, Vector3(0.0, 1.56, 0.0), skin)
	var head := Node3D.new()
	head.position = Vector3(0.0, 1.58, 0.0)
	body.add_child(head)
	_sphere(head, 0.195, Vector3(0.0, 0.15, 0.0), skin)
	_box(head, Vector3(0.34, 0.20, 0.10), Vector3(0.0, 0.15, -0.13), hair)
	_world_face(head, kind, skin, hair)

	# руки
	var arm_l := _make_arm(body, -0.32, 1.38, sleeve, skin)
	var arm_r := _make_arm(body, 0.32, 1.38, sleeve, skin)
	# ноги
	var leg_l := _make_leg(body, -0.13, 0.88, pants, shoe)
	var leg_r := _make_leg(body, 0.13, 0.88, pants, shoe)

	var interact: StaticBody3D = null
	var interact_type := String(params.get("interact_type", ""))
	if not interact_type.is_empty():
		interact = StaticBody3D.new()
		interact.collision_layer = 3
		interact.collision_mask = 0
		interact.set_meta("interact_type", interact_type)
		interact.set_meta("interact_id", int(params.get("interact_id", 0)))
		var shape_node := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.34
		capsule.height = 1.7
		shape_node.shape = capsule
		shape_node.position = Vector3(0.0, 0.85, 0.0)
		interact.add_child(shape_node)
		node.add_child(interact)

	return {
		"node": node,
		"body": body,
		"head": head,
		"arm_l": arm_l,
		"arm_r": arm_r,
		"leg_l": leg_l,
		"leg_r": leg_r,
		"kind": kind,
		"walk_phase": randf() * TAU,
		"breathe": randf() * TAU,
		"interact": interact,
	}


static func animate(person: Dictionary, delta: float, moving: bool, paying := false) -> void:
	if person.is_empty():
		return
	var body: Node3D = person.get("body")
	var head: Node3D = person.get("head")
	var arm_l: Node3D = person.get("arm_l")
	var arm_r: Node3D = person.get("arm_r")
	var leg_l: Node3D = person.get("leg_l")
	var leg_r: Node3D = person.get("leg_r")
	if not is_instance_valid(body):
		return

	var phase := float(person.get("walk_phase", 0.0))
	var breathe := float(person.get("breathe", 0.0))
	breathe += delta * 2.1
	person["breathe"] = breathe

	var swing := 0.0
	if moving:
		phase += delta * 8.8
		swing = sin(phase) * 0.58
	else:
		phase = lerpf(phase, 0.0, minf(1.0, delta * 5.0))
	person["walk_phase"] = phase

	if is_instance_valid(leg_l):
		leg_l.rotation.x = swing
	if is_instance_valid(leg_r):
		leg_r.rotation.x = -swing
	if is_instance_valid(arm_l):
		arm_l.rotation.x = lerpf(arm_l.rotation.x, -swing * 0.75, minf(1.0, delta * 12.0))
		arm_l.rotation.z = 0.06 + sin(breathe) * 0.015
	if is_instance_valid(arm_r):
		if paying:
			arm_r.rotation.x = lerpf(arm_r.rotation.x, 1.28, minf(1.0, delta * 6.0))
			arm_r.rotation.z = lerpf(arm_r.rotation.z, -0.16, minf(1.0, delta * 6.0))
		else:
			arm_r.rotation.x = lerpf(arm_r.rotation.x, swing * 0.75, minf(1.0, delta * 12.0))
			arm_r.rotation.z = -0.06 - sin(breathe) * 0.015
	if is_instance_valid(body):
		body.position.y = sin(breathe) * 0.008
		body.rotation.z = sin(phase * 0.5) * 0.012 * (1.0 if moving else 0.25)
	if is_instance_valid(head):
		head.rotation.x = sin(breathe * 0.7) * 0.025
		head.rotation.y = sin(phase * 0.35) * 0.05 * (1.0 if moving else 0.2)


static func _world_face(head: Node3D, kind: String, skin: Color, hair: Color) -> void:
	# глаза, брови, нос и рот
	var eye_white := Color(0.97, 0.96, 0.94)
	_sphere(head, 0.033, Vector3(-0.075, 0.17, 0.176), eye_white)
	_sphere(head, 0.033, Vector3(0.075, 0.17, 0.176), eye_white)
	_sphere(head, 0.018, Vector3(-0.075, 0.17, 0.202), Color(0.12, 0.10, 0.09))
	_sphere(head, 0.018, Vector3(0.075, 0.17, 0.202), Color(0.12, 0.10, 0.09))
	_box(head, Vector3(0.072, 0.014, 0.02), Vector3(-0.075, 0.208, 0.19), hair.darkened(0.1))
	_box(head, Vector3(0.072, 0.014, 0.02), Vector3(0.075, 0.208, 0.19), hair.darkened(0.1))
	_box(head, Vector3(0.045, 0.06, 0.055), Vector3(0.0, 0.13, 0.198), skin.darkened(0.08))
	_box(head, Vector3(0.10, 0.022, 0.015), Vector3(0.0, 0.075, 0.196), Color(0.55, 0.24, 0.22))
	_sphere(head, 0.045, Vector3(-0.195, 0.14, 0.0), skin.darkened(0.04))
	_sphere(head, 0.045, Vector3(0.195, 0.14, 0.0), skin.darkened(0.04))

	# причёска / головной убор
	if kind == "cleaner" or kind == "stock":
		_cyl(head, 0.205, 0.205, 0.11, Vector3(0.0, 0.29, 0.0), Color(0.18, 0.36, 0.60) if kind == "cleaner" else Color(0.92, 0.52, 0.12))
		_box(head, Vector3(0.30, 0.035, 0.20), Vector3(0.0, 0.245, 0.12), Color(0.16, 0.16, 0.18))
	elif kind == "thief":
		_cyl(head, 0.208, 0.215, 0.15, Vector3(0.0, 0.29, -0.01), Color(0.10, 0.10, 0.12))
		_box(head, Vector3(0.34, 0.10, 0.035), Vector3(0.0, 0.13, 0.19), Color(0.09, 0.09, 0.11))
	elif kind == "guard":
		_cyl(head, 0.21, 0.215, 0.10, Vector3(0.0, 0.29, 0.0), Color(0.10, 0.15, 0.24))
		_box(head, Vector3(0.32, 0.03, 0.20), Vector3(0.0, 0.255, 0.13), Color(0.08, 0.12, 0.20))
	else:
		var cap := _sphere(head, 0.203, Vector3(0.0, 0.235, -0.015), hair)
		cap.scale = Vector3(1.02, 0.62, 1.02)
		_box(head, Vector3(0.30, 0.16, 0.14), Vector3(0.0, 0.22, -0.10), hair)
		if kind == "customer" and randf() < 0.28:
			_box(head, Vector3(0.34, 0.045, 0.24), Vector3(0.0, 0.255, 0.08), Color(0.22, 0.28, 0.40))


static func _make_arm(parent: Node3D, x: float, y: float, sleeve: Color, skin: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(x, y, 0.0)
	parent.add_child(pivot)
	_cyl(pivot, 0.072, 0.085, 0.34, Vector3(0.0, -0.17, 0.0), sleeve)
	_cyl(pivot, 0.058, 0.068, 0.30, Vector3(0.0, -0.47, 0.0), skin)
	_sphere(pivot, 0.075, Vector3(0.0, -0.64, 0.0), skin)
	return pivot


static func _make_leg(parent: Node3D, x: float, y: float, pants: Color, shoe: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(x, y, 0.0)
	parent.add_child(pivot)
	_cyl(pivot, 0.085, 0.10, 0.48, Vector3(0.0, -0.24, 0.0), pants)
	_cyl(pivot, 0.075, 0.085, 0.34, Vector3(0.0, -0.63, 0.0), pants.darkened(0.08))
	_box(pivot, Vector3(0.19, 0.11, 0.31), Vector3(0.0, -0.82, 0.07), shoe)
	return pivot


static func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := _get_box_mesh(size)
	mesh.mesh = box
	mesh.position = pos
	mesh.material_override = _material(color)
	parent.add_child(mesh)
	return mesh


static func _cyl(parent: Node3D, top_radius: float, bottom_radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var cyl := _get_cyl_mesh(top_radius, bottom_radius, height)
	mesh.mesh = cyl
	mesh.position = pos
	mesh.material_override = _material(color)
	parent.add_child(mesh)
	return mesh


static func _sphere(parent: Node3D, radius: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var sphere := _get_sphere_mesh(radius)
	mesh.mesh = sphere
	mesh.position = pos
	mesh.material_override = _material(color)
	parent.add_child(mesh)
	return mesh


static func _material(color: Color, roughness := 0.85) -> StandardMaterial3D:
	var key := "%s|%.2f" % [color.to_html(true), roughness]
	var cached: StandardMaterial3D = _materials.get(key)
	if cached != null:
		return cached
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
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


static func _get_cyl_mesh(top_radius: float, bottom_radius: float, height: float) -> CylinderMesh:
	var key := "c%.3f_%.3f_%.3f" % [top_radius, bottom_radius, height]
	var cached: CylinderMesh = _meshes.get(key)
	if cached != null:
		return cached
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 10
	mesh.rings = 2
	_meshes[key] = mesh
	return mesh


static func _get_sphere_mesh(radius: float) -> SphereMesh:
	var key := "s%.3f" % radius
	var cached: SphereMesh = _meshes.get(key)
	if cached != null:
		return cached
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	_meshes[key] = mesh
	return mesh
