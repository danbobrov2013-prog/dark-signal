extends CharacterBody3D
# ============================================================
#  МИНИ-МАГАЗИН — игрок от первого лица
#  Ходьба, обзор, коллизии, наведение и взаимодействие.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")

signal focus_changed(info: Dictionary)
signal interact_requested(info: Dictionary)

const WALK_SPEED := 4.1
const ACCELERATION := 24.0
const GRAVITY := 22.0
const LOOK_SENSITIVITY := 0.0032
const CAMERA_HEIGHT := 1.62
const TAP_MAX_MOVE := 22.0
const TAP_MAX_TIME := 380

var camera: Camera3D
var focus_ray: RayCast3D
var yaw := 0.0
var pitch := 0.0
var move_input := Vector2.ZERO
var bob_time := 0.0
var last_focus_key := ""
var last_focus: Dictionary = {}

var _look_touch := -1
var _look_started := 0
var _look_moved := 0.0
var _mouse_look := false
var _mouse_started := 0
var _mouse_moved := 0.0


func _ready() -> void:
	name = "Player"
	collision_layer = 4
	collision_mask = GameData.LAYER_WORLD
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50.0)
	var shape_node := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.7
	shape_node.shape = capsule
	shape_node.position = Vector3(0.0, 0.85, 0.0)
	add_child(shape_node)

	camera = Camera3D.new()
	camera.name = "Camera"
	camera.position = Vector3(0.0, CAMERA_HEIGHT, 0.0)
	camera.fov = 74.0
	camera.near = 0.05
	camera.far = 180.0
	camera.current = true
	add_child(camera)

	focus_ray = RayCast3D.new()
	focus_ray.name = "FocusRay"
	focus_ray.target_position = Vector3(0.0, 0.0, -3.9)
	focus_ray.collision_mask = GameData.INTERACT_MASK
	focus_ray.collide_with_areas = false
	focus_ray.collide_with_bodies = true
	focus_ray.enabled = true
	focus_ray.add_exception(self)
	camera.add_child(focus_ray)

	rotation.y = yaw
	camera.rotation.x = pitch


func teleport_to(pos: Vector3) -> void:
	global_position = pos
	velocity = Vector3.ZERO


func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)


func interact_focus() -> void:
	if not last_focus.is_empty():
		interact_requested.emit(last_focus)


func _physics_process(delta: float) -> void:
	var input_dir := _collect_input()
	var direction := Vector3.ZERO
	if input_dir.length_squared() > 0.0001:
		var basis := Basis(Vector3.UP, yaw)
		direction = (basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	var target := direction * WALK_SPEED
	velocity.x = move_toward(velocity.x, target.x, ACCELERATION * delta)
	velocity.z = move_toward(velocity.z, target.z, ACCELERATION * delta)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.5
	move_and_slide()

	_update_head_bob(delta, direction.length())
	_update_focus()


func _collect_input() -> Vector2:
	var result := move_input
	var keys := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		keys.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		keys.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		keys.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		keys.y += 1.0
	if keys.length_squared() > 0.0:
		result = keys.normalized()
	return result.limit_length(1.0)


func _update_head_bob(delta: float, moving: float) -> void:
	if moving > 0.2 and is_on_floor():
		bob_time += delta * 8.5
		var bob := sin(bob_time) * 0.028
		camera.position.y = lerpf(camera.position.y, CAMERA_HEIGHT + bob, 0.35)
	else:
		camera.position.y = lerpf(camera.position.y, CAMERA_HEIGHT, 6.0 * delta)


func _update_focus() -> void:
	focus_ray.force_raycast_update()
	var info := {}
	if focus_ray.is_colliding():
		var collider := focus_ray.get_collider()
		if collider != null and collider.has_meta("interact_type"):
			info = {
				"type": String(collider.get_meta("interact_type")),
				"id": int(collider.get_meta("interact_id")),
				"position": focus_ray.get_collision_point(),
			}
	var key := ""
	if not info.is_empty():
		key = "%s:%d" % [String(info["type"]), int(info["id"])]
	if key != last_focus_key:
		last_focus_key = key
		last_focus = info
		focus_changed.emit(info)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _look_touch == -1:
				_look_touch = event.index
				_look_started = Time.get_ticks_msec()
				_look_moved = 0.0
		elif event.index == _look_touch:
			_look_touch = -1
			var elapsed := Time.get_ticks_msec() - _look_started
			if _look_moved < TAP_MAX_MOVE and elapsed < TAP_MAX_TIME:
				_try_tap(event.position)
	elif event is InputEventScreenDrag:
		if event.index == _look_touch:
			_look_moved += event.relative.length()
			_apply_look(event.relative)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_mouse_look = true
				_mouse_started = Time.get_ticks_msec()
				_mouse_moved = 0.0
			else:
				_mouse_look = false
				var elapsed := Time.get_ticks_msec() - _mouse_started
				if _mouse_moved < float(TAP_MAX_MOVE) and elapsed < TAP_MAX_TIME:
					_try_tap(event.position)
	elif event is InputEventMouseMotion:
		if _mouse_look:
			_mouse_moved += event.relative.length()
			_apply_look(event.relative)
	elif event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_E:
			interact_focus()


func _apply_look(relative: Vector2) -> void:
	yaw = wrapf(yaw - relative.x * LOOK_SENSITIVITY, -PI, PI)
	pitch = clampf(pitch - relative.y * LOOK_SENSITIVITY, deg_to_rad(-78.0), deg_to_rad(78.0))
	rotation.y = yaw
	camera.rotation.x = pitch


func _try_tap(screen_pos: Vector2) -> void:
	if camera == null:
		return
	var origin := camera.project_ray_origin(screen_pos)
	var normal := camera.project_ray_normal(screen_pos)
	var to := origin + normal * 9.0
	var query := PhysicsRayQueryParameters3D.create(origin, to, GameData.INTERACT_MASK)
	var exclude_list: Array[RID] = [get_rid()]
	query.exclude = exclude_list
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var collider: Object = hit.get("collider")
	if collider == null or not collider.has_meta("interact_type"):
		return
	var info := {
		"type": String(collider.get_meta("interact_type")),
		"id": int(collider.get_meta("interact_id")),
		"position": hit.get("position", Vector3.ZERO),
	}
	interact_requested.emit(info)
