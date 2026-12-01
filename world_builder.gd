extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — построение 3D-мира
#  Магазин, полки, кассы, улица, свет и окружение.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")
const CarBuilder = preload("res://scripts/car_builder.gd")

const WALL_COLOR := Color(0.90, 0.89, 0.85)
const FLOOR_COLOR := Color(0.74, 0.73, 0.69)
const TRIM_COLOR := Color(0.37, 0.33, 0.29)
const WOOD_COLOR := Color(0.53, 0.39, 0.26)


static func build(root: Node3D) -> Dictionary:
	var out := {
		"shelves": [],
		"registers": [],
		"shop_lights": [],
		"terminal_pos": Vector3(-8.2, 0.0, -11.0),
	}
	var env_data := _setup_environment(root)
	out["sun"] = env_data["sun"]
	out["sky"] = env_data["sky"]
	out["env"] = env_data["env"]
	_build_ground(root)
	_build_store_shell(root, out)
	_build_street(root)
	_build_shelves(root, out)
	_build_registers(root, out)
	_build_order_terminal(root, out)
	_build_staff_board(root, out)
	_build_price_board(root, out)
	_build_construction_board(root, out)
	return out


# ------------------------------------------------------------
#  Окружение и свет
# ------------------------------------------------------------
static func _setup_environment(root: Node3D) -> Dictionary:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.33, 0.56, 0.86)
	sky_mat.sky_horizon_color = Color(0.78, 0.87, 0.96)
	sky_mat.ground_bottom_color = Color(0.32, 0.35, 0.30)
	sky_mat.ground_horizon_color = Color(0.72, 0.78, 0.72)
	sky_mat.sun_angle_max = 18.0
	sky_mat.sun_curve = 0.12

	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.78, 0.84, 0.90)
	env.fog_density = 0.006
	env.fog_sky_affect = 0.15

	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	root.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-52.0, -36.0, 0.0)
	sun.light_color = Color(1.0, 0.96, 0.88)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48.0
	root.add_child(sun)
	return {"sun": sun, "sky": sky_mat, "env": env}


# ------------------------------------------------------------
#  Земля и улица
# ------------------------------------------------------------
static func _build_ground(root: Node3D) -> void:
	_ground_body(root, Vector3(120.0, 0.4, 120.0), Vector3(0.0, -0.2, 0.0), Color(0.45, 0.50, 0.40))
	# асфальт и тротуар
	_box(root, Vector3(70.0, 0.1, 15.0), Vector3(0.0, 0.02, 26.0), Color(0.26, 0.27, 0.29))
	_box(root, Vector3(70.0, 0.1, 8.0), Vector3(0.0, 0.03, 14.5), Color(0.66, 0.66, 0.63))
	_box(root, Vector3(70.0, 0.1, 1.4), Vector3(0.0, 0.03, 18.9), Color(0.57, 0.57, 0.54))
	# разметка
	for i in range(-8, 9):
		_box(root, Vector3(2.2, 0.03, 0.22), Vector3(float(i) * 4.2, 0.09, 26.0), Color(0.92, 0.91, 0.82))
	_box(root, Vector3(18.0, 0.02, 1.2), Vector3(0.0, 0.09, 22.0), Color(0.92, 0.91, 0.82))
	# бордюр
	_box(root, Vector3(70.0, 0.22, 0.35), Vector3(0.0, 0.1, 18.55), Color(0.74, 0.73, 0.70))
	# невидимые границы карты
	_barrier(root, Vector3(0.6, 6.0, 120.0), Vector3(-58.0, 3.0, 0.0))
	_barrier(root, Vector3(0.6, 6.0, 120.0), Vector3(58.0, 3.0, 0.0))
	_barrier(root, Vector3(120.0, 6.0, 0.6), Vector3(0.0, 3.0, -58.0))
	_barrier(root, Vector3(120.0, 6.0, 0.6), Vector3(0.0, 3.0, 58.0))


static func _build_street(root: Node3D) -> void:
	# дома напротив
	var buildings := [
		{"pos": Vector3(-24.0, 0.0, 38.0), "size": Vector3(14.0, 12.0, 10.0), "color": Color(0.72, 0.62, 0.52)},
		{"pos": Vector3(-6.0, 0.0, 37.0), "size": Vector3(12.0, 8.0, 9.0), "color": Color(0.55, 0.62, 0.70)},
		{"pos": Vector3(12.0, 0.0, 39.0), "size": Vector3(13.0, 14.0, 11.0), "color": Color(0.78, 0.70, 0.58)},
		{"pos": Vector3(30.0, 0.0, 38.0), "size": Vector3(12.0, 10.0, 10.0), "color": Color(0.62, 0.58, 0.64)},
	]
	for b in buildings:
		var pos: Vector3 = b["pos"]
		var size: Vector3 = b["size"]
		var color: Color = b["color"]
		_wall(root, size, pos + Vector3(0.0, size.y * 0.5, 0.0), color)
		var rows := int(size.y / 2.4)
		var cols := int(size.x / 2.6)
		for r in range(rows):
			for c in range(cols):
				var wx := pos.x - size.x * 0.5 + 1.4 + float(c) * 2.6
				var wy := pos.y + 1.6 + float(r) * 2.4
				if wy > pos.y + size.y - 1.0:
					continue
				_box(root, Vector3(1.15, 1.15, 0.12), Vector3(wx, wy, pos.z - size.z * 0.5 - 0.06), Color(0.55, 0.70, 0.80), 0.0, false)

	# деревья
	for tp in [Vector3(-15.0, 0.0, 17.6), Vector3(-2.0, 0.0, 17.8), Vector3(11.0, 0.0, 17.4), Vector3(23.0, 0.0, 17.7)]:
		_make_tree(root, tp)
	# фонари
	for lp in [Vector3(-19.0, 0.0, 17.0), Vector3(-6.0, 0.0, 17.0), Vector3(7.0, 0.0, 17.0), Vector3(20.0, 0.0, 17.0)]:
		_make_lamp(root, lp)
	# припаркованные машины
	CarBuilder.build(root, {"type": "sedan", "position": Vector3(-14.0, 0.0, 20.7), "color": Color(0.75, 0.25, 0.24)})
	CarBuilder.build(root, {"type": "taxi", "position": Vector3(18.0, 0.0, 20.7)})
	CarBuilder.build(root, {"type": "police", "position": Vector3(-27.0, 0.0, 20.7)})
	CarBuilder.build(root, {"type": "van", "position": Vector3(29.0, 0.0, 20.7), "rotation": PI, "color": Color(0.30, 0.48, 0.72)})


static func _make_tree(root: Node3D, pos: Vector3) -> void:
	_cylinder(root, 0.16, 0.26, 2.3, Vector3(pos.x, pos.y + 1.15, pos.z), Color(0.36, 0.26, 0.17))
	_sphere(root, 1.25, Vector3(pos.x, pos.y + 2.9, pos.z), Color(0.24, 0.48, 0.24))
	_sphere(root, 0.95, Vector3(pos.x - 0.55, pos.y + 3.35, pos.z + 0.2), Color(0.30, 0.56, 0.29))
	_sphere(root, 0.85, Vector3(pos.x + 0.6, pos.y + 3.25, pos.z - 0.25), Color(0.27, 0.52, 0.25))


static func _make_lamp(root: Node3D, pos: Vector3) -> void:
	_cylinder(root, 0.09, 0.12, 4.6, Vector3(pos.x, pos.y + 2.3, pos.z), Color(0.20, 0.21, 0.22))
	_box(root, Vector3(1.1, 0.12, 0.12), Vector3(pos.x + 0.45, pos.y + 4.55, pos.z), Color(0.20, 0.21, 0.22))
	_box(root, Vector3(0.55, 0.16, 0.36), Vector3(pos.x + 0.9, pos.y + 4.44, pos.z), Color(1.0, 0.93, 0.70), 0.0, true)
	var light := OmniLight3D.new()
	light.position = Vector3(pos.x + 0.9, pos.y + 4.2, pos.z)
	light.light_color = Color(1.0, 0.88, 0.64)
	light.light_energy = 1.2
	light.omni_range = 7.0
	light.shadow_enabled = false
	root.add_child(light)



# ------------------------------------------------------------
#  Магазин: коробка здания
# ------------------------------------------------------------
static func _build_store_shell(root: Node3D, out: Dictionary) -> void:
	# пол
	_box(root, Vector3(19.6, 0.04, 23.4), Vector3(0.0, 0.02, -1.0), FLOOR_COLOR)
	var line_color := Color(0.62, 0.61, 0.58)
	for gx in range(-4, 5):
		_box(root, Vector3(0.035, 0.02, 23.4), Vector3(float(gx) * 2.2, 0.045, -1.0), line_color)
	for gz in range(-5, 6):
		_box(root, Vector3(19.6, 0.02, 0.035), Vector3(0.0, 0.045, -1.0 + float(gz) * 2.2), line_color)

	# стены
	_wall(root, Vector3(19.9, 3.8, 0.3), Vector3(0.0, 1.9, -12.75), WALL_COLOR)
	_wall(root, Vector3(0.3, 3.8, 23.7), Vector3(-9.85, 1.9, -1.0), WALL_COLOR)
	_wall(root, Vector3(0.3, 3.8, 23.7), Vector3(9.85, 1.9, -1.0), WALL_COLOR)

	# фасад: низ, витрины, верх
	_wall(root, Vector3(8.05, 1.05, 0.3), Vector3(-5.83, 0.525, 10.75), WALL_COLOR)
	_wall(root, Vector3(8.05, 1.05, 0.3), Vector3(5.83, 0.525, 10.75), WALL_COLOR)
	_box(root, Vector3(8.05, 1.65, 0.08), Vector3(-5.83, 1.9, 10.75), Color(0.62, 0.82, 0.92), 0.0, true)
	_box(root, Vector3(8.05, 1.65, 0.08), Vector3(5.83, 1.9, 10.75), Color(0.62, 0.82, 0.92), 0.0, true)
	_box(root, Vector3(19.9, 0.95, 0.3), Vector3(0.0, 3.325, 10.75), WALL_COLOR)
	# рамы витрин
	for px in [-9.75, -1.75, 1.75, 9.75]:
		_box(root, Vector3(0.2, 2.6, 0.4), Vector3(px, 1.3, 10.75), TRIM_COLOR)
	for px in [-6.9, -4.0, 4.0, 6.9]:
		_box(root, Vector3(0.09, 1.65, 0.32), Vector3(px, 1.9, 10.75), TRIM_COLOR)
	# дверной проём
	_box(root, Vector3(3.5, 0.16, 0.42), Vector3(0.0, 2.6, 10.75), TRIM_COLOR)

	# плинтус
	_box(root, Vector3(19.6, 0.16, 0.08), Vector3(0.0, 0.1, -12.55), TRIM_COLOR)
	_box(root, Vector3(0.08, 0.16, 23.2), Vector3(-9.68, 0.1, -1.0), TRIM_COLOR)
	_box(root, Vector3(0.08, 0.16, 23.2), Vector3(9.68, 0.1, -1.0), TRIM_COLOR)

	# потолок
	_box(root, Vector3(19.9, 0.2, 23.7), Vector3(0.0, 3.75, -1.0), Color(0.86, 0.86, 0.83))
	# потолочные панели и лампы
	for lx in [-6.0, -2.0, 2.0, 6.0]:
		for lz in [-9.0, -4.0, 1.0, 6.0]:
			_box(root, Vector3(2.0, 0.06, 0.65), Vector3(float(lx), 3.62, float(lz)), Color(1.0, 0.98, 0.90), 0.0, true)
	for lx in [-5.6, 5.6]:
		var light := OmniLight3D.new()
		light.position = Vector3(float(lx), 3.3, -3.0)
		light.light_color = Color(1.0, 0.95, 0.86)
		light.light_energy = 1.45
		light.omni_range = 15.0
		light.shadow_enabled = false
		root.add_child(light)
		out["shop_lights"].append(light)
	var light2 := OmniLight3D.new()
	light2.position = Vector3(0.0, 3.3, 4.5)
	light2.light_color = Color(1.0, 0.96, 0.88)
	light2.light_energy = 1.25
	light2.omni_range = 12.0
	light2.shadow_enabled = false
	root.add_child(light2)
	out["shop_lights"].append(light2)

	# вывеска над входом
	_box(root, Vector3(11.5, 1.15, 0.22), Vector3(0.0, 3.35, 10.95), Color(0.20, 0.16, 0.13))
	var sign := Label3D.new()
	sign.text = "МИНИ-МАГАЗИН"
	sign.font_size = 72
	sign.pixel_size = 0.006
	sign.outline_size = 14
	sign.modulate = Color(1.0, 0.87, 0.42)
	sign.outline_modulate = Color(0.10, 0.08, 0.06)
	sign.double_sided = true
	sign.position = Vector3(0.0, 3.35, 11.08)
	root.add_child(sign)


# ------------------------------------------------------------
#  Полки
# ------------------------------------------------------------
static func _build_shelves(root: Node3D, out: Dictionary) -> void:
	for i in range(GameData.SHELF_LAYOUT.size()):
		var slot: Dictionary = GameData.SHELF_LAYOUT[i]
		var shelf := _make_shelf(root, slot["pos"], float(slot["rot"]), int(slot["product"]), i)
		out["shelves"].append(shelf)


static func add_shelf(root: Node3D, pos: Vector3, rot: float, product_index: int, id: int) -> Dictionary:
	return _make_shelf(root, pos, rot, product_index, id)


static func _make_shelf(root: Node3D, pos: Vector3, rot: float, product_index: int, id: int) -> Dictionary:
	var node := Node3D.new()
	node.name = "Shelf%d" % id
	node.position = pos
	node.rotation.y = rot
	root.add_child(node)

	_box(node, Vector3(5.5, 0.22, 1.3), Vector3(0.0, 0.11, 0.0), Color(0.26, 0.27, 0.28))
	_box(node, Vector3(0.14, 2.0, 1.3), Vector3(-2.68, 1.0, 0.0), TRIM_COLOR)
	_box(node, Vector3(0.14, 2.0, 1.3), Vector3(2.68, 1.0, 0.0), TRIM_COLOR)
	_box(node, Vector3(5.5, 0.12, 1.3), Vector3(0.0, 1.94, 0.0), TRIM_COLOR)
	_box(node, Vector3(5.3, 0.08, 0.1), Vector3(0.0, 1.0, 0.0), Color(0.55, 0.55, 0.53))

	var boards: Array[float] = [0.52, 1.02, 1.52]
	var meshes: Array[MeshInstance3D] = []
	var base_color := GameData.product_color(product_index)
	for by in boards:
		_box(node, Vector3(5.3, 0.08, 1.2), Vector3(0.0, by, 0.0), Color(0.62, 0.61, 0.58))
		for col in range(5):
			for side in [-1.0, 1.0]:
				var px := -2.15 + float(col) * 1.075
				var pz := float(side) * 0.34
				var pcolor := base_color.lightened(0.06 * float((col + int(side) + 3) % 3))
				var mesh := _box(node, Vector3(0.62, 0.34, 0.34), Vector3(px, by + 0.23, pz), pcolor)
				meshes.append(mesh)
	# ценник
	var label := Label3D.new()
	label.text = GameData.product_name(product_index)
	label.font_size = 56
	label.pixel_size = 0.0055
	label.outline_size = 10
	label.modulate = Color(1.0, 1.0, 1.0)
	label.outline_modulate = Color(0.12, 0.10, 0.08)
	label.position = Vector3(0.0, 2.22, 0.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	node.add_child(label)

	var body := _interact_body(node, Vector3(5.6, 2.5, 1.5), Vector3(0.0, 1.25, 0.0), 0.0, "shelf", id)
	return {
		"id": id,
		"node": node,
		"body": body,
		"label": label,
		"product": product_index,
		"meshes": meshes,
		"pos": pos,
	}


static func apply_shelf_product(shelf: Dictionary, product_index: int) -> void:
	shelf["product"] = product_index
	var color := GameData.product_color(product_index)
	var meshes: Array = shelf["meshes"]
	for k in range(meshes.size()):
		var mesh: MeshInstance3D = meshes[k]
		var mat := mesh.material_override as StandardMaterial3D
		if mat == null:
			mat = StandardMaterial3D.new()
			mesh.material_override = mat
		mat.albedo_color = color.lightened(0.06 * float(k % 3))
		mat.roughness = 0.75
	var label: Label3D = shelf["label"]
	label.text = GameData.product_name(product_index)


# ------------------------------------------------------------
#  Кассы
# ------------------------------------------------------------
static func _build_registers(root: Node3D, out: Dictionary) -> void:
	for i in range(GameData.REGISTER_LAYOUT.size()):
		var slot: Dictionary = GameData.REGISTER_LAYOUT[i]
		var pos: Vector3 = slot["pos"]
		var node := Node3D.new()
		node.name = "Register%d" % i
		node.position = pos
		root.add_child(node)

		_box(node, Vector3(2.6, 0.95, 1.15), Vector3(0.0, 0.475, 0.0), Color(0.73, 0.71, 0.66))
		_box(node, Vector3(2.75, 0.12, 1.3), Vector3(0.0, 1.0, 0.0), Color(0.35, 0.30, 0.26))
		_box(node, Vector3(2.4, 0.35, 0.05), Vector3(0.0, 0.55, -0.59), Color(0.42, 0.39, 0.35))
		# кассовый аппарат
		_box(node, Vector3(0.72, 0.34, 0.52), Vector3(0.0, 1.22, -0.08), Color(0.22, 0.24, 0.27))
		_box(node, Vector3(0.56, 0.32, 0.06), Vector3(0.0, 1.34, -0.36), Color(0.35, 0.85, 0.92), 0.0, true)
		# лампа кассы
		var lamp_mat := StandardMaterial3D.new()
		lamp_mat.albedo_color = Color(0.45, 0.78, 0.48)
		lamp_mat.emission_enabled = true
		lamp_mat.emission = Color(0.35, 0.9, 0.45)
		lamp_mat.emission_energy_multiplier = 1.4
		var lamp := _sphere(node, 0.12, Vector3(0.95, 1.28, -0.1), Color(0.4, 0.8, 0.45))
		lamp.material_override = lamp_mat
		# табличка
		var sign_label := Label3D.new()
		sign_label.text = "КАССА"
		sign_label.font_size = 44
		sign_label.pixel_size = 0.005
		sign_label.outline_size = 8
		sign_label.modulate = Color(1.0, 0.96, 0.82)
		sign_label.outline_modulate = Color(0.12, 0.10, 0.08)
		sign_label.position = Vector3(0.0, 1.72, -0.42)
		node.add_child(sign_label)

		var body := _interact_body(node, Vector3(2.9, 1.8, 1.5), Vector3(0.0, 0.9, 0.0), 0.0, "register", i)
		out["registers"].append({
			"id": i,
			"node": node,
			"body": body,
			"pos": pos,
			"lamp_mat": lamp_mat,
			"lamp": lamp,
			"queue": [],
			"active": false,
			"customer": null,
			"timer": 0.0,
			"last_tap": 0,
		})


static func _build_order_terminal(root: Node3D, out: Dictionary) -> void:
	var node := Node3D.new()
	node.name = "OrderTerminal"
	node.position = Vector3(-8.2, 0.0, -11.25)
	root.add_child(node)

	# стол и монитор поставок
	_box(node, Vector3(2.2, 0.10, 1.0), Vector3(0.0, 0.92, 0.0), Color(0.42, 0.31, 0.22))
	_box(node, Vector3(0.14, 0.92, 0.14), Vector3(-0.85, 0.46, 0.0), Color(0.24, 0.24, 0.26))
	_box(node, Vector3(0.14, 0.92, 0.14), Vector3(0.85, 0.46, 0.0), Color(0.24, 0.24, 0.26))
	_box(node, Vector3(0.85, 0.56, 0.16), Vector3(0.0, 1.36, -0.10), Color(0.16, 0.18, 0.21))
	_box(node, Vector3(0.72, 0.44, 0.03), Vector3(0.0, 1.37, 0.0), Color(0.35, 0.78, 0.90), 0.0, true)
	_box(node, Vector3(0.50, 0.08, 0.24), Vector3(0.0, 1.06, 0.10), Color(0.22, 0.23, 0.25))

	var label := Label3D.new()
	label.text = "ЗАКАЗ ТОВАРА"
	label.font_size = 54
	label.pixel_size = 0.0055
	label.outline_size = 10
	label.modulate = Color(1.0, 0.88, 0.45)
	label.outline_modulate = Color(0.10, 0.08, 0.06)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0.0, 2.05, 0.0)
	node.add_child(label)

	var body := _interact_body(node, Vector3(2.5, 2.2, 1.5), Vector3(0.0, 1.1, 0.25), 0.0, "terminal", 0)
	out["terminal"] = body
	out["terminal_node"] = node


static func _build_staff_board(root: Node3D, out: Dictionary) -> void:
	var node := Node3D.new()
	node.name = "StaffBoard"
	node.position = Vector3(8.2, 0.0, -11.25)
	root.add_child(node)

	_box(node, Vector3(0.22, 2.30, 0.22), Vector3(-0.85, 1.15, 0.0), Color(0.30, 0.27, 0.24))
	_box(node, Vector3(0.22, 2.30, 0.22), Vector3(0.85, 1.15, 0.0), Color(0.30, 0.27, 0.24))
	_box(node, Vector3(1.95, 1.20, 0.10), Vector3(0.0, 1.62, 0.0), Color(0.66, 0.52, 0.34))
	_box(node, Vector3(1.62, 0.88, 0.03), Vector3(0.0, 1.64, 0.06), Color(0.16, 0.34, 0.28))
	_box(node, Vector3(1.05, 0.10, 0.05), Vector3(0.0, 2.10, 0.10), Color(0.92, 0.86, 0.60))
	_box(node, Vector3(0.75, 0.08, 0.05), Vector3(0.0, 1.85, 0.10), Color(0.92, 0.86, 0.60))
	_box(node, Vector3(0.90, 0.08, 0.05), Vector3(0.0, 1.62, 0.10), Color(0.92, 0.86, 0.60))
	_box(node, Vector3(0.60, 0.08, 0.05), Vector3(0.0, 1.38, 0.10), Color(0.92, 0.86, 0.60))

	var label := Label3D.new()
	label.text = "ПЕРСОНАЛ"
	label.font_size = 54
	label.pixel_size = 0.0055
	label.outline_size = 10
	label.modulate = Color(1.0, 0.88, 0.45)
	label.outline_modulate = Color(0.10, 0.08, 0.06)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0.0, 2.55, 0.0)
	node.add_child(label)

	var body := _interact_body(node, Vector3(2.2, 2.5, 1.3), Vector3(0.0, 1.25, 0.25), 0.0, "staff", 0)
	out["staff_pos"] = Vector3(8.2, 0.0, -11.0)
	out["staff_body"] = body


static func _build_price_board(root: Node3D, out: Dictionary) -> void:
	var node := Node3D.new()
	node.name = "PriceBoard"
	node.position = Vector3(0.0, 0.0, -11.25)
	root.add_child(node)

	_box(node, Vector3(0.16, 1.90, 0.16), Vector3(-0.72, 0.95, 0.0), Color(0.30, 0.27, 0.24))
	_box(node, Vector3(0.16, 1.90, 0.16), Vector3(0.72, 0.95, 0.0), Color(0.30, 0.27, 0.24))
	_box(node, Vector3(1.70, 1.10, 0.09), Vector3(0.0, 1.42, 0.0), Color(0.34, 0.29, 0.24))
	_box(node, Vector3(1.46, 0.86, 0.03), Vector3(0.0, 1.42, 0.06), Color(0.93, 0.90, 0.80))
	_box(node, Vector3(1.10, 0.06, 0.04), Vector3(0.0, 1.68, 0.09), Color(0.30, 0.30, 0.32))
	_box(node, Vector3(0.90, 0.06, 0.04), Vector3(0.0, 1.50, 0.09), Color(0.30, 0.30, 0.32))
	_box(node, Vector3(1.00, 0.06, 0.04), Vector3(0.0, 1.32, 0.09), Color(0.30, 0.30, 0.32))
	_box(node, Vector3(0.70, 0.06, 0.04), Vector3(0.0, 1.14, 0.09), Color(0.30, 0.30, 0.32))

	var label := Label3D.new()
	label.text = "ЦЕНЫ"
	label.font_size = 54
	label.pixel_size = 0.0055
	label.outline_size = 10
	label.modulate = Color(1.0, 0.88, 0.45)
	label.outline_modulate = Color(0.10, 0.08, 0.06)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0.0, 2.25, 0.0)
	node.add_child(label)

	var body := _interact_body(node, Vector3(1.9, 2.3, 1.2), Vector3(0.0, 1.15, 0.25), 0.0, "prices", 0)
	out["prices_pos"] = Vector3(0.0, 0.0, -11.0)
	out["prices_body"] = body


static func _build_construction_board(root: Node3D, out: Dictionary) -> void:
	var node := Node3D.new()
	node.name = "ConstructionBoard"
	node.position = Vector3(8.2, 0.0, 8.6)
	node.rotation.y = PI
	root.add_child(node)

	_box(node, Vector3(0.16, 1.80, 0.16), Vector3(-0.78, 0.90, 0.0), Color(0.32, 0.28, 0.22))
	_box(node, Vector3(0.16, 1.80, 0.16), Vector3(0.78, 0.90, 0.0), Color(0.32, 0.28, 0.22))
	_box(node, Vector3(1.80, 1.05, 0.09), Vector3(0.0, 1.36, 0.0), Color(0.52, 0.40, 0.24))
	_box(node, Vector3(1.52, 0.78, 0.04), Vector3(0.0, 1.36, 0.06), Color(0.20, 0.30, 0.22))
	_box(node, Vector3(0.78, 0.16, 0.06), Vector3(0.0, 1.56, 0.10), Color(0.95, 0.82, 0.45))
	_box(node, Vector3(0.54, 0.16, 0.06), Vector3(0.0, 1.30, 0.10), Color(0.95, 0.82, 0.45))
	_box(node, Vector3(0.62, 0.12, 0.06), Vector3(0.0, 1.06, 0.10), Color(0.95, 0.82, 0.45))

	var label := Label3D.new()
	label.text = "СТРОЙКА"
	label.font_size = 54
	label.pixel_size = 0.0055
	label.outline_size = 10
	label.modulate = Color(1.0, 0.90, 0.48)
	label.outline_modulate = Color(0.10, 0.08, 0.06)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0.0, 2.15, 0.0)
	node.add_child(label)

	var body := _interact_body(node, Vector3(2.0, 2.2, 1.2), Vector3(0.0, 1.10, 0.25), 0.0, "build", 0)
	out["build_pos"] = Vector3(8.2, 0.0, 8.35)
	out["build_body"] = body


# ------------------------------------------------------------
#  Вспомогательные узлы
# ------------------------------------------------------------
static func _new_material(color: Color, emission := false, rough := 0.82) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = rough
	if emission:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 1.2
	return mat


static func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, rot_y := 0.0, emission := false) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = pos
	mesh.rotation.y = rot_y
	mesh.material_override = _new_material(color, emission)
	parent.add_child(mesh)
	return mesh


static func _cylinder(parent: Node3D, top_radius: float, bottom_radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = top_radius
	cyl.bottom_radius = bottom_radius
	cyl.height = height
	cyl.radial_segments = 12
	cyl.rings = 2
	mesh.mesh = cyl
	mesh.position = pos
	mesh.material_override = _new_material(color)
	parent.add_child(mesh)
	return mesh


static func _sphere(parent: Node3D, radius: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 14
	sphere.rings = 7
	mesh.mesh = sphere
	mesh.position = pos
	mesh.material_override = _new_material(color)
	parent.add_child(mesh)
	return mesh


static func _ground_body(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = GameData.LAYER_WORLD
	body.collision_mask = 0
	body.position = pos
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _new_material(color)
	body.add_child(mesh)
	parent.add_child(body)
	return body


static func _barrier(parent: Node3D, size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = GameData.LAYER_WORLD
	body.collision_mask = 0
	body.position = pos
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	parent.add_child(body)


static func _wall(parent: Node3D, size: Vector3, pos: Vector3, color: Color, rot_y := 0.0) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = GameData.LAYER_WORLD
	body.collision_mask = 0
	body.position = pos
	body.rotation.y = rot_y
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _new_material(color)
	body.add_child(mesh)
	parent.add_child(body)
	return body


static func _interact_body(parent: Node3D, size: Vector3, pos: Vector3, rot_y: float, type_name: String, id: int) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation.y = rot_y
	body.collision_layer = GameData.LAYER_WORLD | GameData.LAYER_INTERACT
	body.collision_mask = 0
	body.set_meta("interact_type", type_name)
	body.set_meta("interact_id", id)
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	parent.add_child(body)
	return body
