extends Node3D
## BLACKOUT — ZENX Technologies
## Procedural third-person Android action prototype.

const PLAYER_SPEED := 5.2
const SPRINT_SPEED := 8.0
const LOOK_SPEED := 0.004
const CITY_RADIUS := 4
const OBJECTIVE_COUNT := 3

var player: CharacterBody3D
var camera: Camera3D
var flashlight: SpotLight3D
var yaw := 0.0
var pitch := -0.22
var move_input := Vector2.ZERO
var stamina := 100.0
var sprinting := false
var stamina_label: Label
var look_touch := -1
var move_touch := -1
var objective_nodes: Array[Node3D] = []
var objectives_done := 0
var started := false
var mission_label: Label
var status_label: Label
var menu_layer: CanvasLayer
var hud_layer: CanvasLayer
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var touch_look_last := Vector2.ZERO
var interact_button: Button

func _ready() -> void:
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	_build_world()
	_build_player()
	_build_ui()
	_show_menu()

func _process(_delta: float) -> void:
	if not started or player == null:
		return
	var target := player.global_position + Vector3(0.0, 2.2, 0.0)
	var back := Vector3(sin(yaw) * 6.2, 3.0 + pitch * 2.0, cos(yaw) * 6.2)
	camera.global_position = camera.global_position.lerp(target + back, 0.12)
	camera.look_at(target, Vector3.UP)
	_update_objective_hint()

func _physics_process(delta: float) -> void:
	if not started or player == null:
		return
	var direction := Vector3.ZERO
	var basis := Basis(Vector3.UP, yaw)
	direction = basis * Vector3(move_input.x, 0.0, move_input.y)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	var current_speed := PLAYER_SPEED
	if sprinting and stamina > 0.0 and direction.length_squared() > 0.01:
		current_speed = SPRINT_SPEED
		stamina = maxf(0.0, stamina - 28.0 * delta)
	else:
		stamina = minf(100.0, stamina + 18.0 * delta)
	if stamina <= 0.0:
		sprinting = false
	if stamina_label != null:
		stamina_label.text = "ВЫНОСЛИВОСТЬ: %d%%" % int(stamina)
	player.velocity.x = move_toward(player.velocity.x, direction.x * current_speed, 18.0 * delta)
	player.velocity.z = move_toward(player.velocity.z, direction.z * current_speed, 18.0 * delta)
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * delta
	else:
		player.velocity.y = -0.5
	if direction.length_squared() > 0.01:
		player.rotation.y = lerp_angle(player.rotation.y, atan2(direction.x, direction.z), 10.0 * delta)
	player.move_and_slide()

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.018, 0.035, 0.075)
	sky_mat.sky_horizon_color = Color(0.12, 0.16, 0.22)
	sky_mat.ground_bottom_color = Color(0.012, 0.016, 0.022)
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.32, 0.39, 0.52)
	environment.ambient_light_energy = 0.55
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = environment
	add_child(env)

	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-48, -32, 0)
	moon.light_color = Color(0.48, 0.62, 0.86)
	moon.light_energy = 0.7
	moon.shadow_enabled = true
	add_child(moon)

	_make_box("Asphalt", Vector3(180, 0.5, 180), Vector3(0, -0.3, 0), Color(0.055, 0.065, 0.078), true)
	_make_box("MainRoad", Vector3(13, 0.03, 150), Vector3(0, -0.02, 0), Color(0.085, 0.095, 0.11), false)
	for i in range(-6, 7):
		_make_box("LaneMark", Vector3(0.22, 0.04, 3.0), Vector3(0, 0.02, i * 10.0), Color(0.72, 0.66, 0.42), false)
	for x in range(-CITY_RADIUS, CITY_RADIUS + 1):
		for z in range(-CITY_RADIUS, CITY_RADIUS + 1):
			if abs(x) <= 1 and abs(z) <= 1:
				continue
			var height := randf_range(7.0, 22.0)
			var width := randf_range(7.0, 11.0)
			var depth := randf_range(7.0, 11.0)
			var pos := Vector3(x * 19.0 + randf_range(-2, 2), height * 0.5, z * 19.0 + randf_range(-2, 2))
			_make_box("Building", Vector3(width, height, depth), pos, Color(0.075, 0.09, 0.11).lerp(Color(0.16, 0.17, 0.18), randf()), true)
			_add_windows(pos, width, height, depth)
	_add_lamps()
	_add_wreckage()
	_add_objectives()

func _make_box(node_name: String, size: Vector3, pos: Vector3, color: Color, collision: bool) -> Node3D:
	var body: Node3D
	if collision:
		var static_body := StaticBody3D.new()
		body = static_body
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		static_body.add_child(shape_node)
	else:
		body = Node3D.new()
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.92
	mesh.material_override = mat
	body.add_child(mesh)
	body.position = pos
	body.name = node_name
	add_child(body)
	return body

func _add_windows(origin: Vector3, width: float, height: float, depth: float) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.22, 0.29)
	mat.emission_enabled = true
	mat.emission = Color(0.12, 0.3, 0.42)
	mat.emission_energy_multiplier = 0.65
	for floor_index in range(1, int(height / 3.2)):
		for side in [-1.0, 1.0]:
			var win := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(1.15, 1.05, 0.08)
			win.mesh = mesh
			win.material_override = mat
			win.position = origin + Vector3(side * width * 0.28, -height * 0.5 + floor_index * 3.0, -depth * 0.5 - 0.05)
			add_child(win)

func _add_lamps() -> void:
	for z in range(-60, 70, 20):
		var pole := _make_box("StreetLightPole", Vector3(0.16, 5.5, 0.16), Vector3(8.2, 2.75, z), Color(0.12, 0.14, 0.16), false)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0, 2.4, 0)
		lamp.light_color = Color(0.48, 0.68, 0.88)
		lamp.light_energy = 1.4
		lamp.omni_range = 11.0
		pole.add_child(lamp)

func _add_wreckage() -> void:
	for i in range(7):
		var x := randf_range(-5.2, 5.2)
		var z := randf_range(-38, 38)
		if abs(x) < 2.5:
			x = sign(x) * 4.0
		var wreck := _make_box("AbandonedVehicle", Vector3(2.0, 1.0, 4.0), Vector3(x, 0.55, z), Color(0.12, 0.105, 0.09), true)
		wreck.rotation.y = randf_range(-0.35, 0.35)
		_make_box("VehicleGlass", Vector3(1.65, 0.6, 1.5), Vector3(x, 1.25, z - 0.2), Color(0.055, 0.12, 0.16), false)

func _add_objectives() -> void:
	var positions := [Vector3(-7, 0.2, -16), Vector3(7, 0.2, 12), Vector3(-6, 0.2, 36)]
	for i in range(OBJECTIVE_COUNT):
		var marker := Node3D.new()
		marker.name = "RescueSignal_%d" % i
		marker.position = positions[i]
		add_child(marker)
		var glow := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.42
		sphere.height = 0.84
		glow.mesh = sphere
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.12, 0.72, 1.0)
		material.emission_enabled = true
		material.emission = Color(0.08, 0.55, 1.0)
		material.emission_energy_multiplier = 2.4
		glow.material_override = material
		marker.add_child(glow)
		var light := OmniLight3D.new()
		light.light_color = Color(0.08, 0.55, 1.0)
		light.light_energy = 1.8
		light.omni_range = 5.0
		marker.add_child(light)
		objective_nodes.append(marker)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "RescueOperator"
	player.position = Vector3(0, 1.1, 4)
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.36
	capsule.height = 1.65
	var visual := MeshInstance3D.new()
	visual.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.17, 0.2)
	visual.material_override = mat
	visual.position.y = 0.9
	player.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.9
	player.add_child(collision)
	add_child(player)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 72
	camera.far = 180
	add_child(camera)
	camera.global_position = Vector3(0, 4, 11)
	camera.look_at(player.global_position + Vector3.UP * 1.5)
	flashlight = SpotLight3D.new()
	flashlight.name = "OperatorFlashlight"
	flashlight.position = Vector3(0.18, -0.12, -0.28)
	flashlight.light_color = Color(0.72, 0.84, 1.0)
	flashlight.light_energy = 2.6
	flashlight.spot_range = 24.0
	flashlight.spot_angle = 34.0
	flashlight.shadow_enabled = false
	camera.add_child(flashlight)

func _build_ui() -> void:
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)
	hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = 18
	panel.offset_top = 14
	panel.offset_right = -18
	panel.offset_bottom = 78
	hud_layer.add_child(panel)
	var row := HBoxContainer.new()
	panel.add_child(row)
	var brand := Label.new()
	brand.text = "BLACKOUT  /  NORTHBRIDGE"
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.add_theme_font_size_override("font_size", 20)
	row.add_child(brand)
	mission_label = Label.new()
	mission_label.text = "СИГНАЛЫ: 0 / 3"
	row.add_child(mission_label)
	stamina_label = Label.new()
	stamina_label.text = "ВЫНОСЛИВОСТЬ: 100%"
	row.add_child(stamina_label)
	status_label = Label.new()
	status_label.text = "Найдите три сигнала бедствия"
	status_label.position = Vector2(24, 88)
	status_label.add_theme_font_size_override("font_size", 18)
	hud_layer.add_child(status_label)
	var interact := Button.new()
	interact.text = "ВЗАИМОДЕЙСТВИЕ"
	interact.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	interact.position = Vector2(-230, -94)
	interact.custom_minimum_size = Vector2(205, 66)
	interact.pressed.connect(_try_interact)
	hud_layer.add_child(interact)
	interact_button = interact
	var sprint_button := Button.new()
	sprint_button.text = "БЕГ"
	sprint_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	sprint_button.position = Vector2(-410, -94)
	sprint_button.custom_minimum_size = Vector2(160, 66)
	sprint_button.button_down.connect(_set_sprinting.bind(true))
	sprint_button.button_up.connect(_set_sprinting.bind(false))
	hud_layer.add_child(sprint_button)
	var light_button := Button.new()
	light_button.text = "ФОНАРЬ: ВКЛ"
	light_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	light_button.position = Vector2(-590, -94)
	light_button.custom_minimum_size = Vector2(160, 66)
	light_button.pressed.connect(_toggle_flashlight)
	hud_layer.add_child(light_button)
	hud_layer.visible = false

func _show_menu() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.04, 0.94)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(shade)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.position = Vector2(-220, -155)
	box.custom_minimum_size = Vector2(440, 310)
	box.add_theme_constant_override("separation", 18)
	shade.add_child(box)
	var title := Label.new()
	title.text = "BLACKOUT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "NORTHBRIDGE  /  RESCUE PROTOCOL"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	box.add_child(subtitle)
	var desc := Label.new()
	desc.text = "Город погрузился во тьму. Найдите три сигнала\nи помогите выжившим."
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(desc)
	var start := Button.new()
	start.text = "НАЧАТЬ ОПЕРАЦИЮ"
	start.custom_minimum_size = Vector2(0, 58)
	start.pressed.connect(_start_game)
	box.add_child(start)
	var studio := Label.new()
	studio.text = "ZENX TECHNOLOGIES"
	studio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(studio)

func _start_game() -> void:
	started = true
	menu_layer.queue_free()
	hud_layer.visible = true
	status_label.text = "Операция: найдите три синих сигнала"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _toggle_flashlight() -> void:
	if flashlight == null:
		return
	flashlight.visible = not flashlight.visible
	for child in hud_layer.get_children():
		if child is Button and child.text.begins_with("ФОНАРЬ"):
			child.text = "ФОНАРЬ: ВКЛ" if flashlight.visible else "ФОНАРЬ: ВЫКЛ"
			break

func _set_sprinting(value: bool) -> void:
	sprinting = value

func _try_interact() -> void:
	if not started:
		return
	var nearest: Node3D = null
	var best := 3.2
	for marker in objective_nodes:
		if not is_instance_valid(marker):
			continue
		var distance := player.global_position.distance_to(marker.global_position)
		if distance < best:
			best = distance
			nearest = marker
	if nearest == null:
		status_label.text = "Подойдите ближе к синему сигналу"
		return
	objectives_done += 1
	objective_nodes.erase(nearest)
	nearest.queue_free()
	mission_label.text = "СИГНАЛЫ: %d / %d" % [objectives_done, OBJECTIVE_COUNT]
	if objectives_done >= OBJECTIVE_COUNT:
		status_label.text = "ЗАДАНИЕ ВЫПОЛНЕНО — район обследован"
	else:
		status_label.text = "Сигнал подтверждён. Продолжайте поиск."

func _update_objective_hint() -> void:
	if objective_nodes.is_empty():
		return
	var nearest := 999.0
	for marker in objective_nodes:
		nearest = minf(nearest, player.global_position.distance_to(marker.global_position))
	if nearest < 3.2:
		status_label.text = "Рядом сигнал бедствия — нажмите ВЗАИМОДЕЙСТВИЕ"
	elif status_label.text.begins_with("Рядом сигнал"):
		status_label.text = "Операция: найдите три синих сигнала"

func _unhandled_input(event: InputEvent) -> void:
	if not started:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.45 and move_touch == -1:
				move_touch = event.index
				joystick_origin = event.position
				joystick_vector = Vector2.ZERO
			elif look_touch == -1:
				look_touch = event.index
				touch_look_last = event.position
		else:
			if event.index == move_touch:
				move_touch = -1
				move_input = Vector2.ZERO
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch:
			joystick_vector = (event.position - joystick_origin).limit_length(85.0) / 85.0
			move_input = Vector2(joystick_vector.x, joystick_vector.y)
		elif event.index == look_touch:
			var look_delta: Vector2 = event.position - touch_look_last
			touch_look_last = event.position
			yaw -= look_delta.x * LOOK_SPEED
			pitch = clampf(pitch - look_delta.y * LOOK_SPEED, -0.65, 0.2)
	elif event is InputEventKey:
		if event.pressed and event.keycode == KEY_E:
			_try_interact()
		if event.pressed and event.keycode == KEY_F:
			_toggle_flashlight()
		if event.keycode in [KEY_W, KEY_A, KEY_S, KEY_D]:
			var horizontal := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
			var vertical := float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
			move_input = Vector2(horizontal, vertical)
