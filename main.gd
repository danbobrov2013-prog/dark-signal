extends Node3D

enum GameState { MENU, PLAYING, PAUSED, INVENTORY, WON, LOST }
enum Biome { BUNKER, DEAD_FOREST }
enum Difficulty { EASY, NORMAL, NIGHTMARE }
enum Rarity { COMMON, RARE, EPIC, LEGENDARY, DEVELOPER }

const TILE_SIZE: float = 4.0
const MAP_SIZE: int = 15
const ROOF_HEIGHT: float = 4.2
const SAVE_PATH: String = "user://save.cfg"
const GAME_VERSION: String = "v3.3.0-anatomy-hd-no-pc-apk"
const SLOT_NAMES: Array[String] = ["Шприц", "Аптечка", "EMP", "Батарея", "Флэр"]
const SLOT_SHORT: Array[String] = ["ШПРИЦ", "АПТЕЧКА", "EMP", "БАТАРЕЯ", "ФЛЭР"]

const DIFFICULTY_CONFIG: Dictionary = {
	Difficulty.EASY: {
		"name": "Лёгкая",
		"damage_mul": 0.42,
		"speed_mul": 0.85,
		"detect_mul": 0.80,
		"cooldown": 2.3,
		"reward_mul": 0.85
	},
	Difficulty.NORMAL: {
		"name": "Средняя",
		"damage_mul": 0.65,
		"speed_mul": 1.0,
		"detect_mul": 1.0,
		"cooldown": 1.85,
		"reward_mul": 1.0
	},
	Difficulty.NIGHTMARE: {
		"name": "Кошмар",
		"damage_mul": 0.92,
		"speed_mul": 1.16,
		"detect_mul": 1.22,
		"cooldown": 1.45,
		"reward_mul": 1.35
	}
}

const RARITY_NAMES: Dictionary = {
	Rarity.COMMON: "Обычный",
	Rarity.RARE: "Редкий",
	Rarity.EPIC: "Эпический",
	Rarity.LEGENDARY: "Легендарный",
	Rarity.DEVELOPER: "Разработчик"
}

const RARITY_COLORS: Dictionary = {
	Rarity.COMMON: Color(0.68, 0.72, 0.76),
	Rarity.RARE: Color(0.22, 0.58, 0.96),
	Rarity.EPIC: Color(0.68, 0.28, 0.92),
	Rarity.LEGENDARY: Color(0.98, 0.72, 0.16),
	Rarity.DEVELOPER: Color(0.95, 0.18, 0.28)
}

const SKINS: Array[Dictionary] = [
	{
		"id": "roofer_digger",
		"name": "Руфер-Диггер Высотник",
		"category": "character",
		"rarity": Rarity.RARE,
		"price": 0,
		"desc": "Высотный руфер-диггер: проработанное лицо (подбородок, уши, нос, глаза и веки), выраженная талия, ноги со стопами, обвязка и трос.",
		"skin_tone": Color(0.76, 0.56, 0.43),
		"body_color": Color(0.16, 0.22, 0.28),
		"accent_color": Color(0.92, 0.48, 0.12),
		"eye_color": Color(0.22, 0.64, 0.88),
		"hat": "roofer_rig"
	},
	{
		"id": "digger_pro",
		"name": "Проходчик Глубин",
		"category": "character",
		"rarity": Rarity.COMMON,
		"price": 90,
		"desc": "Тёмный штормовой комплект диггера с усиленной разгрузкой и налобным фонарём.",
		"skin_tone": Color(0.72, 0.52, 0.40),
		"body_color": Color(0.22, 0.25, 0.22),
		"accent_color": Color(0.76, 0.54, 0.16),
		"eye_color": Color(0.32, 0.72, 0.48),
		"hat": "helmet"
	},
	{
		"id": "winter_scout",
		"name": "Арктический Руфер",
		"category": "character",
		"rarity": Rarity.RARE,
		"price": 160,
		"desc": "Зимний высотный комплект в ушанке с фактурой снежного камуфляжа.",
		"skin_tone": Color(0.82, 0.64, 0.52),
		"body_color": Color(0.80, 0.85, 0.90),
		"accent_color": Color(0.24, 0.36, 0.50),
		"eye_color": Color(0.30, 0.68, 0.94),
		"hat": "ushanka"
	},
	{
		"id": "new_year",
		"name": "Новогодний Диггер",
		"category": "character",
		"rarity": Rarity.EPIC,
		"price": 260,
		"desc": "Праздничная форма руфера-диггера с отделкой и мехом.",
		"skin_tone": Color(0.78, 0.59, 0.46),
		"body_color": Color(0.78, 0.10, 0.14),
		"accent_color": Color(0.95, 0.95, 0.97),
		"eye_color": Color(0.42, 0.68, 0.45),
		"hat": "santa"
	},
	{
		"id": "cyber_sentinel",
		"name": "Страж Периметра",
		"category": "character",
		"rarity": Rarity.LEGENDARY,
		"price": 450,
		"desc": "Тактический шлем с визором, усиленной броней и детальной фактурой.",
		"skin_tone": Color(0.69, 0.50, 0.38),
		"body_color": Color(0.11, 0.13, 0.17),
		"accent_color": Color(0.96, 0.70, 0.14),
		"eye_color": Color(1.0, 0.78, 0.15),
		"hat": "visor"
	},
	{
		"id": "dev_skin",
		"name": "Скин Разработчика",
		"category": "character",
		"rarity": Rarity.DEVELOPER,
		"price": 777,
		"desc": "Эксклюзивный комплект создателя DARK SIGNAL.",
		"skin_tone": Color(0.75, 0.55, 0.42),
		"body_color": Color(0.09, 0.09, 0.12),
		"accent_color": Color(0.96, 0.16, 0.26),
		"eye_color": Color(1.0, 0.15, 0.25),
		"hat": "crown"
	},
	{
		"id": "guard_patrol",
		"name": "Охранник Бункера",
		"category": "guard",
		"rarity": Rarity.RARE,
		"price": 0,
		"desc": "Патрульный охраны бункера: детальное лицо, уши, нос, глаза, талия, бронежилет, светоотражающие полосы и тактические ноги.",
		"skin_tone": Color(0.74, 0.55, 0.42),
		"body_color": Color(0.12, 0.16, 0.23),
		"accent_color": Color(0.88, 0.66, 0.14),
		"eye_color": Color(0.95, 0.24, 0.24),
		"hat": "guard_helmet"
	},
	{
		"id": "guard_heavy",
		"name": "Охранник Штурма",
		"category": "guard",
		"rarity": Rarity.EPIC,
		"price": 220,
		"desc": "Тяжёлый охранник комплекса с забралом, наплечниками, проработанной нижней частью корпуса и тревожным маячком.",
		"skin_tone": Color(0.70, 0.51, 0.39),
		"body_color": Color(0.08, 0.10, 0.15),
		"accent_color": Color(0.95, 0.45, 0.12),
		"eye_color": Color(1.0, 0.30, 0.15),
		"hat": "guard_visor"
	},
	{
		"id": "monster_default",
		"name": "Зубастый Сталкер",
		"category": "monster",
		"rarity": Rarity.COMMON,
		"price": 0,
		"desc": "Хищник с хитиновыми рёбрами, шипами позвоночника, пастью, клыками и длинными когтями.",
		"skin_tone": Color(0.15, 0.10, 0.12),
		"body_color": Color(0.15, 0.10, 0.12),
		"accent_color": Color(0.48, 0.08, 0.09),
		"eye_color": Color(1.0, 0.14, 0.14),
		"hat": "teeth"
	},
	{
		"id": "monster_frost",
		"name": "Ледяной Вендиго",
		"category": "monster",
		"rarity": Rarity.EPIC,
		"price": 300,
		"desc": "Рогатый ночной хищник с ледяной фактурой, рёбрами, клыками и когтями.",
		"skin_tone": Color(0.40, 0.62, 0.78),
		"body_color": Color(0.40, 0.62, 0.78),
		"accent_color": Color(0.84, 0.94, 0.99),
		"eye_color": Color(0.25, 0.88, 1.0),
		"hat": "horns"
	},
	{
		"id": "monster_abyss",
		"name": "Владыка Бездны",
		"category": "monster",
		"rarity": Rarity.LEGENDARY,
		"price": 500,
		"desc": "Древний охотник с рогами, оскалом и багрово-фиолетовыми глазами.",
		"skin_tone": Color(0.08, 0.04, 0.10),
		"body_color": Color(0.08, 0.04, 0.10),
		"accent_color": Color(0.78, 0.14, 0.88),
		"eye_color": Color(0.95, 0.35, 1.0),
		"hat": "horns"
	}
]

const NEWS_ITEMS: Array[Dictionary] = [
	{
		"version": "Обновление 3.3",
		"date": "28.11.2026",
		"title": "Детальная анатомия человека и охранника + APK без ПК",
		"body": "Улучшены подбородки, уши, носы, глаза и веки, талия и ноги со стопами у человека и охранника, плюс добавлена инструкция по сборке APK без компьютера."
	}
]

const ACHIEVEMENTS_DEF: Array[Dictionary] = [
	{"id": "first_escape", "title": "Первый выход", "desc": "Успешно эвакуируйтесь из комплекса.", "reward": 60, "target": 1},
	{"id": "fuse_master", "title": "Мастер щитовой", "desc": "Соберите 9 предохранителей за всё время.", "reward": 80, "target": 9},
	{"id": "survivor_vet", "title": "Диггер-ветеран", "desc": "Совершите 5 успешных выходов.", "reward": 150, "target": 5},
	{"id": "collector", "title": "Коллекционер", "desc": "Купите 3 скина в магазине.", "reward": 120, "target": 3},
	{"id": "ghost", "title": "Невидимка", "desc": "Спрячьтесь в укрытии 10 раз.", "reward": 70, "target": 10}
]

class MonsterUnit extends CharacterBody3D:
	var archetype: String = "tall"
	var display_name: String = "Тень"
	var is_guard: bool = false
	var patrol_speed: float = 2.0
	var chase_speed: float = 4.1
	var damage: float = 14.0
	var detect_range: float = 15.0
	var attack_range: float = 1.55

	var alert: float = 0.0
	var stun_timer: float = 0.0
	var attack_cooldown: float = 0.0
	var attack_anim_timer: float = 0.0
	var anim_clock: float = 0.0
	var step_timer: float = 0.0

	var path: PackedVector2Array = PackedVector2Array()
	var path_index: int = 0

	var rig: Node3D
	var eye_beacon: OmniLight3D
	var step_player: AudioStreamPlayer3D
	var step_playback: AudioStreamGeneratorPlayback
	var audio_phase: float = 0.0
	var step_burst: float = 0.0

	func setup(p_archetype: String, p_is_guard: bool, unit_skin: Dictionary, built_rig: Node3D, is_mobile: bool, diff_cfg: Dictionary) -> void:
		archetype = p_archetype
		is_guard = p_is_guard
		var speed_mul: float = float(diff_cfg.get("speed_mul", 1.0))
		var dmg_mul: float = float(diff_cfg.get("damage_mul", 0.65))
		var det_mul: float = float(diff_cfg.get("detect_mul", 1.0))

		if is_guard:
			match archetype:
				"tall":
					display_name = "Охранник-патруль"
					patrol_speed = 2.0 * speed_mul
					chase_speed = 4.1 * speed_mul
					damage = 15.0 * dmg_mul
					detect_range = 16.5 * det_mul
				"fast":
					display_name = "Охранник-разведчик"
					patrol_speed = 2.5 * speed_mul
					chase_speed = 4.8 * speed_mul
					damage = 12.0 * dmg_mul
					detect_range = 15.5 * det_mul
				"heavy":
					display_name = "Охранник-штурмовик"
					patrol_speed = 1.6 * speed_mul
					chase_speed = 3.4 * speed_mul
					damage = 21.0 * dmg_mul
					detect_range = 14.0 * det_mul
					attack_range = 1.70
		else:
			match archetype:
				"tall":
					display_name = "Высокий Сталкер"
					patrol_speed = 1.9 * speed_mul
					chase_speed = 3.9 * speed_mul
					damage = 16.0 * dmg_mul
					detect_range = 16.0 * det_mul
				"fast":
					display_name = "Быстрый Преследователь"
					patrol_speed = 2.6 * speed_mul
					chase_speed = 4.9 * speed_mul
					damage = 11.0 * dmg_mul
					detect_range = 14.0 * det_mul
				"heavy":
					display_name = "Тяжёлый Громила"
					patrol_speed = 1.5 * speed_mul
					chase_speed = 3.2 * speed_mul
					damage = 22.0 * dmg_mul
					detect_range = 13.0 * det_mul
					attack_range = 1.75

		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.56 if archetype == "heavy" else 0.42
		cap.height = 2.2 if archetype == "tall" else 1.95
		col.shape = cap
		add_child(col)

		rig = built_rig
		rig.position = Vector3(0.0, -0.95, 0.0)
		add_child(rig)

		if not is_mobile:
			eye_beacon = OmniLight3D.new()
			if is_guard:
				eye_beacon.light_color = Color(0.98, 0.88, 0.62)
				eye_beacon.light_energy = 1.65
				eye_beacon.omni_range = 7.0
				eye_beacon.position = Vector3(0.0, 1.25, -0.45)
			else:
				eye_beacon.light_color = unit_skin.get("eye_color", Color(1.0, 0.15, 0.15))
				eye_beacon.light_energy = 1.15
				eye_beacon.omni_range = 4.5
				eye_beacon.position = Vector3(0.0, 1.15, -0.35)
			eye_beacon.shadow_enabled = false
			add_child(eye_beacon)

		step_player = AudioStreamPlayer3D.new()
		var gen := AudioStreamGenerator.new()
		gen.mix_rate = 16000.0
		gen.buffer_length = 0.15
		step_player.stream = gen
		step_player.unit_size = 6.0
		step_player.max_distance = 26.0
		step_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(step_player)
		step_player.play()
		step_playback = step_player.get_stream_playback() as AudioStreamGeneratorPlayback

	func apply_emp(duration: float) -> void:
		stun_timer = duration
		alert = 0.0
		velocity = Vector3.ZERO

	func update_spatial_audio(delta: float, sfx_enabled: bool) -> void:
		if step_playback == null:
			return
		step_burst = maxf(0.0, step_burst - delta)
		var frames: int = step_playback.get_frames_available()
		var base_freq: float = 52.0 if archetype == "heavy" else (95.0 if archetype == "fast" else 70.0)
		for i in range(frames):
			var sample: float = 0.0
			if sfx_enabled and step_burst > 0.0:
				sample = sin(audio_phase * TAU) * 0.22 * (step_burst / 0.14)
				audio_phase = fmod(audio_phase + base_freq / 16000.0, 1.0)
			step_playback.push_frame(Vector2(sample, sample))


var state: GameState = GameState.MENU
var biome: Biome = Biome.BUNKER
var difficulty: Difficulty = Difficulty.NORMAL
var coins: int = 150
var sensitivity: float = 0.0028
var fov_setting: float = 74.0
var camera_shake_enabled: bool = true
var show_compass: bool = true
var show_hints: bool = true
var show_bottom_hotbar: bool = true
var smart_light_saver: bool = true
var auto_rotate_preview: bool = true
var quiet_step_mode: bool = false
var music_enabled: bool = true
var sfx_enabled: bool = true
var upgrades: Dictionary = {"flash": 1, "battery": 1, "stealth": 1}
var inventory: Array[int] = [2, 2, 1, 2, 2]
var active_slot: int = 0
var owned_skins: Array[String] = ["roofer_digger", "guard_patrol", "monster_default"]
var selected_char_skin: String = "roofer_digger"
var prev_char_skin_before_bunker: String = ""
var selected_guard_skin: String = "guard_patrol"
var selected_monster_skin: String = "monster_default"
var has_active_run: bool = false
var saved_biome: int = 0
var saved_difficulty: int = 1
var achievement_progress: Dictionary = {"first_escape": 0, "fuse_master": 0, "survivor_vet": 0, "collector": 0, "ghost": 0}
var achievement_claimed: Dictionary = {}
var daily_day: String = ""
var daily_type: String = "fuses"
var daily_progress: int = 0
var daily_target: int = 3
var daily_reward: int = 90
var daily_claimed: bool = false

var level_root: Node3D
var level_env: WorldEnvironment
var player: CharacterBody3D
var head: Node3D
var camera: Camera3D
var flashlight: SpotLight3D
var generator_lamp_mat: StandardMaterial3D
var generator_pos: Vector3 = Vector3.ZERO
var exit_pos_world: Vector3 = Vector3.ZERO
var fuse_positions: Array[Vector3] = []
var monsters: Array[MonsterUnit] = []
var astar := AStarGrid2D.new()
var grid: Array[PackedInt32Array] = []
var free_cells: Array[Vector2i] = []

var hp: float = 100.0
var stamina: float = 100.0
var battery: float = 100.0
var noise_percent: float = 0.0
var run_time: float = 0.0
var status_timer: float = 0.0
var status_message: String = ""
var flashlight_on: bool = true
var beacon_flash_timer: float = 0.0
var hiding: bool = false
var hide_timer: float = 0.0
var invulnerability: float = 0.0
var bleeding: bool = false
var fuses: int = 0
var generator_active: bool = false
var fear_level: float = 0.0
var jumpscare_cooldown: float = 0.0
var blood_alpha: float = 0.0
var camera_shake: float = 0.0
var event_timer: float = 22.0
var blackout_timer: float = 0.0
var scan_cooldown: float = 0.0

var move_axis: Vector2 = Vector2.ZERO
var sprint_pressed: bool = false
var crouch_pressed: bool = false
var move_touch_id: int = -1
var look_touch_id: int = -1
var move_origin: Vector2 = Vector2.ZERO
var joystick_radius: float = 72.0
var viewport_size: Vector2 = Vector2(1280.0, 720.0)
var is_mobile_device: bool = false

var hud: CanvasLayer
var hud_root: Control
var blood_overlay: ColorRect
var fear_overlay: ColorRect
var hp_bar: ProgressBar
var stamina_bar: ProgressBar
var battery_bar: ProgressBar
var status_label: Label
var threat_label: Label
var target_info_label: Label
var hint_label: Label
var timer_label: Label
var compass_label: Label
var hotbar_container: HBoxContainer
var hotbar_buttons: Array[Button] = []
var joystick: Control
var joystick_knob: ColorRect
var action_hide: Button
var action_flash: Button
var action_emp: Button
var action_scan: Button
var action_pickup: Button
var action_quick_heal: Button
var action_find_locker: Button
var action_quiet: Button
var action_beacon: Button
var action_sprint: Button
var action_crouch: Button
var action_inv: Button
var action_pause: Button
var pause_panel: PanelContainer
var inventory_panel: PanelContainer
var end_panel: PanelContainer

var menu_layer: Control
var menu_world: Node3D
var menu_camera: Camera3D
var menu_env: WorldEnvironment
var menu_light: DirectionalLight3D
var preview_anchor: Node3D
var preview_rig: Node3D
var showcase_role: String = "character"
var close_up_camera: bool = false
var tried_on_skin_id: String = ""
var tried_on_role: String = ""
var inspected_skin: Dictionary = {}
var inspected_role: String = "character"
var preview_yaw: float = 0.25
var drag_preview: bool = false
var last_drag_x: float = 0.0
var left_panel: PanelContainer
var right_card: PanelContainer
var panel_tween: Tween
var tab_title: Label
var tab_scroll: ScrollContainer
var tab_list: VBoxContainer
var coins_header: Label
var daily_banner: Label
var continue_btn: Button
var showcase_toggle_btn: Button
var current_tab: String = "showcase"
var shop_filter: String = "character"

var _texture_cache: Dictionary = {}

var audio_player: AudioStreamPlayer
var audio_playback: AudioStreamGeneratorPlayback
var audio_phase: float = 0.0
var ambient_phase: float = 0.0
var click_burst: float = 0.0
var scare_burst: float = 0.0
var heartbeat_timer: float = 0.0
var step_timer: float = 0.0
var world_clock: float = 0.0
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	is_mobile_device = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
	rng.randomize()
	_load_save()
	_setup_audio()
	_build_hud()
	_build_menu_3d()
	_build_menu_ui()
	_apply_menu_biome_atmosphere(int(biome))
	_rebuild_preview_model(_get_skin_by_id(selected_char_skin), "character")
	_show_menu()


func _process(delta: float) -> void:
	world_clock += delta
	_update_procedural_audio(delta)

	if state == GameState.MENU:
		_update_menu_3d(delta)
		return

	if state != GameState.PLAYING:
		return

	run_time += delta
	invulnerability = maxf(0.0, invulnerability - delta)
	status_timer = maxf(0.0, status_timer - delta)
	jumpscare_cooldown = maxf(0.0, jumpscare_cooldown - delta)
	blackout_timer = maxf(0.0, blackout_timer - delta)
	scan_cooldown = maxf(0.0, scan_cooldown - delta)
	beacon_flash_timer = maxf(0.0, beacon_flash_timer - delta)
	blood_alpha = maxf(0.0, blood_alpha - delta * 0.55)
	fear_level = maxf(0.0, fear_level - delta * 0.45)
	camera_shake = maxf(0.0, camera_shake - delta * 2.4)

	if bleeding:
		hp = maxf(0.0, hp - delta * 0.9)
		blood_alpha = maxf(blood_alpha, 0.22 + sin(world_clock * 6.0) * 0.07)

	if hp <= 0.0:
		_finish(false)
		return

	_update_random_events(delta)
	_update_player(delta)
	_update_monsters(delta)
	_update_flashlight(delta)
	_update_hud()


func _input(event: InputEvent) -> void:
	if state == GameState.MENU:
		if _handle_menu_preview_input(event):
			return

	if event is InputEventKey and event.pressed and not event.echo:
		var key_event := event as InputEventKey
		match key_event.keycode:
			KEY_ESCAPE:
				if state == GameState.PLAYING:
					_pause_game()
				elif state == GameState.PAUSED:
					_resume_game()
			KEY_E:
				_toggle_hide()
			KEY_F:
				_toggle_flashlight()
			KEY_G:
				_collect_nearby_items()
			KEY_K:
				_unstuck_player()
			KEY_Q:
				_use_emp()
			KEY_R:
				_scan_objective()
			KEY_H:
				_quick_heal_or_syringe()
			KEY_Z:
				_locate_nearest_locker()
			KEY_X:
				_toggle_quiet_step()
			KEY_V:
				_trigger_beacon_flash()
			KEY_I:
				if state == GameState.INVENTORY:
					_resume_game()
				else:
					_open_inventory()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
				var slot_idx: int = int(key_event.keycode) - int(KEY_1)
				active_slot = slot_idx
				_use_slot(slot_idx)

	if event is InputEventScreenTouch:
		_handle_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_handle_drag(event as InputEventScreenDrag)
	elif event is InputEventMouseMotion and state == GameState.PLAYING and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look((event as InputEventMouseMotion).relative)


func _handle_touch(event: InputEventScreenTouch) -> void:
	if state != GameState.PLAYING:
		return
	var half: float = viewport_size.x * 0.5
	if event.pressed:
		if event.position.x < half and move_touch_id == -1:
			move_touch_id = event.index
			move_origin = event.position
			if joystick != null:
				joystick.visible = true
				joystick.position = event.position - joystick.size * 0.5
			_update_joystick(event.position)
		elif event.position.x >= half and look_touch_id == -1:
			look_touch_id = event.index
	else:
		if event.index == move_touch_id:
			move_touch_id = -1
			move_axis = Vector2.ZERO
			if joystick != null:
				joystick.visible = false
			if joystick_knob != null and joystick != null:
				joystick_knob.position = joystick.size * 0.5 - joystick_knob.size * 0.5
		if event.index == look_touch_id:
			look_touch_id = -1


func _handle_drag(event: InputEventScreenDrag) -> void:
	if state != GameState.PLAYING:
		return
	if event.index == move_touch_id:
		_update_joystick(event.position)
	elif event.index == look_touch_id:
		_apply_look(event.relative)


func _update_joystick(pos: Vector2) -> void:
	var offset: Vector2 = pos - move_origin
	if offset.length() > joystick_radius:
		offset = offset.normalized() * joystick_radius
	move_axis = Vector2(offset.x, -offset.y) / joystick_radius
	if joystick != null and joystick_knob != null:
		joystick_knob.position = joystick.size * 0.5 + offset - joystick_knob.size * 0.5


func _apply_look(relative: Vector2) -> void:
	if camera == null or player == null:
		return
	player.rotate_y(-relative.x * sensitivity)
	camera.rotation.x = clampf(camera.rotation.x - relative.y * sensitivity, deg_to_rad(-82.0), deg_to_rad(82.0))


# ==================== АУДИО ====================

func _setup_audio() -> void:
	audio_player = AudioStreamPlayer.new()
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = 22050.0
	generator.buffer_length = 0.2
	audio_player.stream = generator
	audio_player.volume_db = -10.0
	add_child(audio_player)
	audio_player.play()
	audio_playback = audio_player.get_stream_playback() as AudioStreamGeneratorPlayback


func _update_procedural_audio(delta: float) -> void:
	if audio_playback == null:
		return
	heartbeat_timer -= delta
	click_burst = maxf(0.0, click_burst - delta)
	scare_burst = maxf(0.0, scare_burst - delta)

	var danger: float = 0.0
	if state == GameState.PLAYING and player != null and is_instance_valid(player):
		for m in monsters:
			if m != null and is_instance_valid(m):
				var d: float = clampf(1.0 - player.global_position.distance_to(m.global_position) / 18.0, 0.0, 1.0)
				danger = maxf(danger, d)

	if heartbeat_timer <= 0.0 and danger > 0.05:
		heartbeat_timer = lerpf(0.95, 0.28, danger)
		audio_phase = 0.0

	var frames: int = audio_playback.get_frames_available()
	for i in range(frames):
		var sample: float = 0.0
		if sfx_enabled and click_burst > 0.0:
			sample += sin(ambient_phase * TAU * 14.0) * 0.14
		if sfx_enabled and scare_burst > 0.0:
			sample += sin(ambient_phase * TAU * 4.5) * 0.28 * (scare_burst / 0.55)
		if state == GameState.MENU and music_enabled:
			sample += sin(ambient_phase * TAU) * 0.04 + sin(ambient_phase * TAU * 1.5) * 0.025
		elif state == GameState.PLAYING and sfx_enabled:
			sample += sin(ambient_phase * TAU * 0.65) * 0.022
			if danger > 0.05 and heartbeat_timer > 0.0:
				var frequency: float = 48.0 + danger * 28.0
				sample += sin(audio_phase * TAU) * 0.13 * danger
				audio_phase = fmod(audio_phase + frequency / 22050.0, 1.0)

		ambient_phase = fmod(ambient_phase + 55.0 / 22050.0, 1.0)
		audio_playback.push_frame(Vector2(sample, sample))


func _play_step() -> void:
	if audio_playback == null or not sfx_enabled:
		return
	var frames: int = audio_playback.get_frames_available()
	for i in range(mini(frames, 1800)):
		var value: float = sin(float(i) * 0.11) * 0.035 * (1.0 - float(i) / 1800.0)
		audio_playback.push_frame(Vector2(value, value))


# ==================== 3D-МЕНЮ, ОСМОТР РУФЕРА-ДИГГЕРА / ОХРАННИКА / МОНСТРА ====================

func _build_menu_3d() -> void:
	menu_world = Node3D.new()
	menu_world.name = "Menu3DScene"
	add_child(menu_world)

	menu_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.04, 0.05)
	env.fog_enabled = true
	env.fog_light_color = Color(0.09, 0.12, 0.16)
	env.fog_density = 0.06
	env.glow_enabled = not is_mobile_device
	env.glow_intensity = 0.65
	menu_env.environment = env
	menu_world.add_child(menu_env)

	var floor_mi := MeshInstance3D.new()
	var floor_mesh := CylinderMesh.new()
	floor_mesh.top_radius = 4.6
	floor_mesh.bottom_radius = 5.0
	floor_mesh.height = 0.25
	floor_mi.mesh = floor_mesh
	floor_mi.position = Vector3(1.15, -0.12, 0.0)
	var floor_mat := _mat_hd(Color(0.11, 0.12, 0.15), "metal_plate", 0.60, 0.28)
	floor_mi.material_override = floor_mat
	menu_world.add_child(floor_mi)

	for i in range(6):
		var angle: float = float(i) * TAU / 6.0 + 0.3
		var pillar := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.45, 4.5, 0.45)
		pillar.mesh = box
		pillar.position = Vector3(1.15 + cos(angle) * 3.5, 2.1, sin(angle) * 3.5 - 1.2)
		pillar.material_override = floor_mat
		menu_world.add_child(pillar)

	menu_light = DirectionalLight3D.new()
	menu_light.rotation_degrees = Vector3(-38.0, 24.0, 0.0)
	menu_light.light_energy = 1.75
	menu_light.shadow_enabled = not is_mobile_device
	menu_world.add_child(menu_light)

	var key_spot := SpotLight3D.new()
	key_spot.position = Vector3(1.65, 2.35, 2.35)
	key_spot.look_at_from_position(key_spot.position, Vector3(1.15, 1.32, 0.0), Vector3.UP)
	key_spot.spot_range = 9.0
	key_spot.spot_angle = 44.0
	key_spot.light_energy = 3.8
	key_spot.light_color = Color(1.0, 0.95, 0.88)
	key_spot.shadow_enabled = false
	menu_world.add_child(key_spot)

	preview_anchor = Node3D.new()
	preview_anchor.position = Vector3(1.15, 0.0, 0.0)
	menu_world.add_child(preview_anchor)

	menu_camera = Camera3D.new()
	menu_camera.position = Vector3(1.22, 1.48, 2.55)
	menu_camera.fov = 48.0
	menu_world.add_child(menu_camera)


func _apply_menu_biome_atmosphere(biome_id: int) -> void:
	if menu_env == null or menu_env.environment == null:
		return
	var env := menu_env.environment
	if biome_id == 0:
		env.background_color = Color(0.03, 0.04, 0.05)
		env.fog_light_color = Color(0.10, 0.14, 0.18)
		if menu_light != null:
			menu_light.light_color = Color(0.84, 0.90, 0.98)
	else:
		env.background_color = Color(0.03, 0.05, 0.03)
		env.fog_light_color = Color(0.12, 0.18, 0.11)
		if menu_light != null:
			menu_light.light_color = Color(0.75, 0.92, 0.72)


func _sync_bunker_guard_skin(entering_bunker: bool) -> void:
	if entering_bunker:
		if not selected_char_skin.begins_with("guard_"):
			prev_char_skin_before_bunker = selected_char_skin
		selected_char_skin = selected_guard_skin
	else:
		if not prev_char_skin_before_bunker.is_empty():
			selected_char_skin = prev_char_skin_before_bunker
			prev_char_skin_before_bunker = ""


func _rebuild_preview_model(skin: Dictionary, role: String) -> void:
	if preview_anchor == null:
		return
	showcase_role = role
	if preview_rig != null and is_instance_valid(preview_rig):
		preview_rig.queue_free()
	preview_rig = _build_humanoid_rig(skin, role, "tall")
	preview_rig.scale = Vector3(0.86, 0.86, 0.86)
	preview_anchor.add_child(preview_rig)

	var pop := preview_rig.create_tween()
	pop.set_trans(Tween.TRANS_BACK)
	pop.set_ease(Tween.EASE_OUT)
	pop.tween_property(preview_rig, "scale", Vector3.ONE, 0.26)

	if showcase_toggle_btn != null:
		match showcase_role:
			"character":
				showcase_toggle_btn.text = "3D-МОДЕЛЬ: РУФЕР-ДИГГЕР"
			"guard":
				showcase_toggle_btn.text = "3D-МОДЕЛЬ: ОХРАННИК"
			_:
				showcase_toggle_btn.text = "3D-МОДЕЛЬ: МОНСТР"


func _update_menu_3d(delta: float) -> void:
	if menu_camera != null:
		var target_cam_x: float = 1.15 if current_tab == "inspect_3d" else (1.25 if current_tab == "shop" else 1.20)
		var target_cam_y: float = 1.62 if close_up_camera else 1.48
		var target_cam_z: float = 1.15 if close_up_camera else 2.55
		menu_camera.position.x = lerpf(menu_camera.position.x, target_cam_x + sin(world_clock * 0.45) * 0.12, delta * 4.0)
		menu_camera.position.y = lerpf(menu_camera.position.y, target_cam_y + cos(world_clock * 0.35) * 0.04, delta * 4.0)
		menu_camera.position.z = lerpf(menu_camera.position.z, target_cam_z, delta * 4.0)
		var look_y: float = 1.62 if close_up_camera else 1.20
		menu_camera.look_at(Vector3(1.15, look_y, 0.0), Vector3.UP)
	if preview_anchor != null:
		if not drag_preview and auto_rotate_preview and (current_tab == "showcase" or current_tab == "inspect_3d"):
			preview_yaw += delta * 0.22
		preview_anchor.rotation.y = lerpf(preview_anchor.rotation.y, preview_yaw, delta * 14.0)
	if preview_rig != null and is_instance_valid(preview_rig):
		_animate_humanoid_rig(preview_rig, world_clock, 0.0, false, showcase_role == "monster")


func _handle_menu_preview_input(event: InputEvent) -> bool:
	if menu_layer == null or not menu_layer.visible:
		return false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.double_click and mb.position.x > viewport_size.x * 0.22 and mb.position.x < viewport_size.x * 0.85:
				_reset_menu_camera_view()
				return true
			if mb.pressed and mb.position.x > viewport_size.x * 0.22 and mb.position.x < viewport_size.x * 0.85:
				drag_preview = true
				last_drag_x = mb.position.x
			else:
				drag_preview = false
	elif event is InputEventMouseMotion and drag_preview:
		var mm := event as InputEventMouseMotion
		preview_yaw += (mm.position.x - last_drag_x) * 0.012
		last_drag_x = mm.position.x
		return true
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and st.position.x > viewport_size.x * 0.22 and st.position.x < viewport_size.x * 0.85:
			drag_preview = true
			last_drag_x = st.position.x
		else:
			drag_preview = false
	elif event is InputEventScreenDrag and drag_preview:
		var sd := event as InputEventScreenDrag
		preview_yaw += (sd.position.x - last_drag_x) * 0.014
		last_drag_x = sd.position.x
		return true
	return false


func _reset_menu_camera_view() -> void:
	preview_yaw = 0.25
	close_up_camera = false


func _on_toggle_showcase_clicked() -> void:
	_clear_try_on_silent()
	match showcase_role:
		"character":
			_rebuild_preview_model(_get_skin_by_id(selected_guard_skin), "guard")
		"guard":
			_rebuild_preview_model(_get_skin_by_id(selected_monster_skin), "monster")
		_:
			_rebuild_preview_model(_get_skin_by_id(selected_char_skin), "character")


func _on_toggle_closeup_clicked() -> void:
	close_up_camera = not close_up_camera


func _on_continue_clicked() -> void:
	if has_active_run:
		_clear_try_on_silent()
		biome = saved_biome as Biome
		difficulty = saved_difficulty as Difficulty
		_start_game()


func _build_menu_ui() -> void:
	menu_layer = Control.new()
	menu_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	if hud_root != null:
		hud_root.add_child(menu_layer)
	else:
		add_child(menu_layer)

	left_panel = PanelContainer.new()
	left_panel.position = Vector2(20, 20)
	left_panel.size = Vector2(310, 650)
	_style_panel(left_panel, Color(0.05, 0.06, 0.08, 0.86), Color(0.28, 0.34, 0.42, 0.78))
	menu_layer.add_child(left_panel)

	var left_box := VBoxContainer.new()
	left_box.add_theme_constant_override("separation", 5)
	left_panel.add_child(left_box)

	var title := Label.new()
	title.text = "DARK SIGNAL"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.92, 0.18, 0.22))
	left_box.add_child(title)

	var ver := Label.new()
	ver.text = "ANATOMY HD & GUARDS  •  " + GAME_VERSION
	ver.add_theme_font_size_override("font_size", 11)
	ver.add_theme_color_override("font_color", Color(0.65, 0.70, 0.78))
	left_box.add_child(ver)

	coins_header = Label.new()
	coins_header.text = "МОНЕТЫ: %d" % coins
	coins_header.add_theme_font_size_override("font_size", 15)
	coins_header.add_theme_color_override("font_color", Color(0.98, 0.78, 0.22))
	left_box.add_child(coins_header)

	daily_banner = Label.new()
	daily_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	daily_banner.add_theme_font_size_override("font_size", 12)
	daily_banner.add_theme_color_override("font_color", Color(0.55, 0.88, 0.65))
	left_box.add_child(daily_banner)

	showcase_toggle_btn = _create_menu_button("3D-МОДЕЛЬ: РУФЕР-ДИГГЕР", Callable(self, "_on_toggle_showcase_clicked"))
	left_box.add_child(showcase_toggle_btn)

	left_box.add_child(_create_menu_button("КРУПНЫЙ ПЛАН / ОБЩИЙ", Callable(self, "_on_toggle_closeup_clicked")))
	left_box.add_child(_create_menu_button("СБРОС ВИДА 3D", Callable(self, "_reset_menu_camera_view")))
	left_box.add_child(_create_menu_button("ОСМОТР 3D (БЕЗ ОКОН)", Callable(self, "_open_menu_tab").bind("inspect_3d")))
	left_box.add_child(_create_menu_button("1. ИГРАТЬ", Callable(self, "_open_menu_tab").bind("play_setup")))

	continue_btn = _create_menu_button("2. ПРОДОЛЖИТЬ", Callable(self, "_on_continue_clicked"))
	left_box.add_child(continue_btn)

	left_box.add_child(_create_menu_button("3. МАГАЗИН", Callable(self, "_open_menu_tab").bind("shop")))
	left_box.add_child(_create_menu_button("4. НОВОСТИ", Callable(self, "_open_menu_tab").bind("news")))
	left_box.add_child(_create_menu_button("5. НАСТРОЙКИ", Callable(self, "_open_menu_tab").bind("settings")))
	left_box.add_child(_create_menu_button("6. ДОСТИЖЕНИЯ", Callable(self, "_open_menu_tab").bind("achievements")))
	left_box.add_child(_create_menu_button("7. ВЫХОД", Callable(self, "_quit_game")))

	right_card = PanelContainer.new()
	right_card.position = Vector2(820, 20)
	right_card.size = Vector2(440, 660)
	right_card.visible = false
	_style_panel(right_card, Color(0.05, 0.06, 0.09, 0.94), Color(0.36, 0.44, 0.56, 0.92))
	menu_layer.add_child(right_card)

	var right_vbox := VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 10)
	right_card.add_child(right_vbox)

	var header_row := HBoxContainer.new()
	right_vbox.add_child(header_row)

	tab_title = Label.new()
	tab_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_title.add_theme_font_size_override("font_size", 20)
	header_row.add_child(tab_title)

	var close_tab := _create_menu_button("✕", Callable(self, "_close_right_tab"))
	close_tab.custom_minimum_size = Vector2(46, 42)
	header_row.add_child(close_tab)

	tab_scroll = ScrollContainer.new()
	tab_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_child(tab_scroll)

	tab_list = VBoxContainer.new()
	tab_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_list.add_theme_constant_override("separation", 10)
	tab_scroll.add_child(tab_list)

	_layout_menu_ui()


func _layout_menu_ui() -> void:
	if menu_layer == null or right_card == null:
		return
	var vs: Vector2 = get_viewport().get_visible_rect().size
	if vs.x < 10.0 or vs.y < 10.0:
		return
	var card_w: float = clampf(vs.x * 0.34, 340.0, 460.0)
	var card_h: float = clampf(vs.y - 40.0, 360.0, 720.0)
	right_card.size = Vector2(card_w, card_h)
	right_card.position.y = 20.0
	if right_card.visible:
		right_card.position.x = vs.x - card_w - 20.0
	if left_panel != null:
		left_panel.size.y = clampf(vs.y - 40.0, 360.0, 720.0)


func _quit_game() -> void:
	_clear_try_on_silent()
	get_tree().quit()


func _clear_try_on_silent() -> void:
	tried_on_skin_id = ""
	tried_on_role = ""


func _close_right_tab() -> void:
	_clear_try_on_silent()
	inspected_skin.clear()
	current_tab = "showcase"
	_rebuild_preview_model(_get_skin_by_id(selected_char_skin), "character")

	var vs: Vector2 = get_viewport().get_visible_rect().size
	if panel_tween != null and panel_tween.is_valid():
		panel_tween.kill()
	if right_card == null:
		return
	panel_tween = right_card.create_tween()
	panel_tween.set_parallel(true)
	panel_tween.set_trans(Tween.TRANS_CUBIC)
	panel_tween.set_ease(Tween.EASE_IN)
	panel_tween.tween_property(right_card, "position:x", vs.x + 40.0, 0.18)
	panel_tween.tween_property(right_card, "modulate:a", 0.0, 0.18)
	panel_tween.chain().tween_callback(func() -> void:
		if current_tab == "showcase" and right_card != null:
			right_card.visible = false
	)


func _open_menu_tab(tab_name: String) -> void:
	if tab_name == "inspect_3d":
		current_tab = "inspect_3d"
		if right_card != null:
			right_card.visible = false
		return

	if tab_name != "shop":
		_clear_try_on_silent()
		inspected_skin.clear()
	current_tab = tab_name
	_layout_menu_ui()
	if right_card == null:
		return

	var vs: Vector2 = get_viewport().get_visible_rect().size
	var target_x: float = vs.x - right_card.size.x - 20.0
	right_card.visible = true
	right_card.position = Vector2(vs.x + 30.0, 20.0)
	right_card.modulate = Color(1.0, 1.0, 1.0, 0.0)

	if panel_tween != null and panel_tween.is_valid():
		panel_tween.kill()
	panel_tween = right_card.create_tween()
	panel_tween.set_parallel(true)
	panel_tween.set_trans(Tween.TRANS_CUBIC)
	panel_tween.set_ease(Tween.EASE_OUT)
	panel_tween.tween_property(right_card, "position:x", target_x, 0.24)
	panel_tween.tween_property(right_card, "modulate:a", 1.0, 0.24)
	_populate_menu_tab()


func _populate_menu_tab() -> void:
	if tab_list == null or tab_title == null:
		return
	for child in tab_list.get_children():
		child.queue_free()

	match current_tab:
		"play_setup":
			tab_title.text = "ВЫБОР ВЫЛАЗКИ"
			_build_play_setup_content()
		"shop":
			tab_title.text = "МАГАЗИН И ПРИМЕРКА"
			_build_shop_content()
		"news":
			tab_title.text = "НОВОСТИ И ОБНОВЛЕНИЯ"
			_build_news_content()
		"achievements":
			tab_title.text = "ДОСТИЖЕНИЯ"
			_build_achievements_content()
		"settings":
			tab_title.text = "НАСТРОЙКИ"
			_build_settings_content()


func _select_biome_in_setup(b: Biome) -> void:
	biome = b
	_sync_bunker_guard_skin(biome == Biome.BUNKER)
	_apply_menu_biome_atmosphere(int(biome))
	if biome == Biome.BUNKER:
		_rebuild_preview_model(_get_skin_by_id(selected_guard_skin), "guard")
	else:
		_rebuild_preview_model(_get_skin_by_id(selected_monster_skin), "monster")
	_populate_menu_tab()


func _select_difficulty_in_setup(d: Difficulty) -> void:
	difficulty = d
	_populate_menu_tab()


func _build_play_setup_content() -> void:
	var map_lbl := Label.new()
	map_lbl.text = "1. ВЫБЕРИТЕ КАРТУ:"
	map_lbl.add_theme_font_size_override("font_size", 16)
	map_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.35))
	tab_list.add_child(map_lbl)

	var bunker_btn := _create_menu_button(
		("✓ " if biome == Biome.BUNKER else "") + "БУНКЕР + РУФ (авто-охранник + 3 щита)",
		Callable(self, "_select_biome_in_setup").bind(Biome.BUNKER)
	)
	tab_list.add_child(bunker_btn)

	var forest_btn := _create_menu_button(
		("✓ " if biome == Biome.DEAD_FOREST else "") + "DEAD FOREST (монстры + туманный лес)",
		Callable(self, "_select_biome_in_setup").bind(Biome.DEAD_FOREST)
	)
	tab_list.add_child(forest_btn)

	var diff_lbl := Label.new()
	diff_lbl.text = "2. ВЫБЕРИТЕ СЛОЖНОСТЬ:"
	diff_lbl.add_theme_font_size_override("font_size", 16)
	diff_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.35))
	tab_list.add_child(diff_lbl)

	for d_key in [Difficulty.EASY, Difficulty.NORMAL, Difficulty.NIGHTMARE]:
		var cfg: Dictionary = DIFFICULTY_CONFIG[d_key]
		var prefix: String = "✓ " if difficulty == d_key else ""
		var d_btn := _create_menu_button(
			"%s%s (урон x%.2f, награда x%.2f)" % [prefix, cfg["name"], cfg["damage_mul"], cfg["reward_mul"]],
			Callable(self, "_select_difficulty_in_setup").bind(d_key)
		)
		tab_list.add_child(d_btn)

	var info_card := PanelContainer.new()
	_style_panel(info_card, Color(0.08, 0.10, 0.13, 0.9), Color(0.28, 0.36, 0.46, 0.7))
	tab_list.add_child(info_card)
	var info_lbl := Label.new()
	info_lbl.text = "Управление: WASD / джойстик, 1–5 хотбар, E шкафчик, F фонарь, G подобрать, Q EMP, R сканер, Z шкаф рядом, X тихий шаг, V маячок, K анти-застревание."
	info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_lbl.add_theme_font_size_override("font_size", 13)
	info_card.add_child(info_lbl)

	var launch_btn := _create_menu_button("ЗАПУСТИТЬ ВЫЛАЗКУ", Callable(self, "_start_game"))
	launch_btn.custom_minimum_size = Vector2(0, 50)
	tab_list.add_child(launch_btn)


func _set_shop_filter(new_filter: String) -> void:
	shop_filter = new_filter
	inspected_skin.clear()
	if shop_filter == "guard":
		_rebuild_preview_model(_get_skin_by_id(selected_guard_skin), "guard")
	elif shop_filter == "monster":
		_rebuild_preview_model(_get_skin_by_id(selected_monster_skin), "monster")
	else:
		_rebuild_preview_model(_get_skin_by_id(selected_char_skin), "character")
	_populate_menu_tab()


func _buy_upgrade_slot(key_name: String) -> void:
	if not upgrades.has(key_name):
		return
	if coins >= 40 and int(upgrades[key_name]) < 5:
		coins -= 40
		upgrades[key_name] = int(upgrades[key_name]) + 1
		_save_game()
		_refresh_menu_header()
		_populate_menu_tab()


func _get_selected_skin_for_role(role: String) -> String:
	if role == "guard":
		return selected_guard_skin
	elif role == "monster":
		return selected_monster_skin
	return selected_char_skin


func _set_selected_skin_for_role(role: String, skin_id: String) -> void:
	if role == "guard":
		selected_guard_skin = skin_id
		if biome == Biome.BUNKER:
			selected_char_skin = skin_id
	elif role == "monster":
		selected_monster_skin = skin_id
	else:
		selected_char_skin = skin_id
		prev_char_skin_before_bunker = skin_id


func _inspect_skin_item(skin: Dictionary, role: String) -> void:
	inspected_skin = skin.duplicate()
	inspected_role = role
	_rebuild_preview_model(skin, role)
	_populate_menu_tab()


func _try_on_skin(skin: Dictionary, role: String) -> void:
	tried_on_skin_id = str(skin.get("id", ""))
	tried_on_role = role
	_rebuild_preview_model(skin, role)
	_populate_menu_tab()


func _reset_try_on() -> void:
	_clear_try_on_silent()
	var active_skin: Dictionary = _get_skin_by_id(_get_selected_skin_for_role(inspected_role))
	_rebuild_preview_model(active_skin, inspected_role)
	_populate_menu_tab()


func _buy_skin_card(skin: Dictionary, role: String) -> void:
	var skin_id: String = str(skin.get("id", ""))
	var price: int = int(skin.get("price", 0))
	if coins >= price and not owned_skins.has(skin_id):
		coins -= price
		owned_skins.append(skin_id)
		_set_selected_skin_for_role(role, skin_id)
		if tried_on_skin_id == skin_id:
			_clear_try_on_silent()
		_add_achievement_progress("collector", 1)
		_save_game()
		_rebuild_preview_model(skin, role)
		_refresh_menu_header()
		_populate_menu_tab()


func _select_skin_card(skin: Dictionary, role: String) -> void:
	var skin_id: String = str(skin.get("id", ""))
	_set_selected_skin_for_role(role, skin_id)
	if tried_on_skin_id == skin_id:
		_clear_try_on_silent()
	_save_game()
	_rebuild_preview_model(skin, role)
	_populate_menu_tab()


func _build_shop_content() -> void:
	var hint := Label.new()
	hint.text = "Выберите вкладку РУФЕРЫ/ЛЮДИ, ОХРАННИКИ или МОНСТРЫ для осмотра и примерки в 3D."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.7, 0.78, 0.88))
	tab_list.add_child(hint)

	var filter_row := HBoxContainer.new()
	tab_list.add_child(filter_row)

	var char_tab := _create_menu_button("ЛЮДИ", Callable(self, "_set_shop_filter").bind("character"))
	char_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_row.add_child(char_tab)

	var guard_tab := _create_menu_button("ОХРАННИКИ", Callable(self, "_set_shop_filter").bind("guard"))
	guard_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_row.add_child(guard_tab)

	var mon_tab := _create_menu_button("МОНСТРЫ", Callable(self, "_set_shop_filter").bind("monster"))
	mon_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_row.add_child(mon_tab)

	if not inspected_skin.is_empty():
		var sp_id: String = str(inspected_skin.get("id", ""))
		var sp_rarity: int = int(inspected_skin.get("rarity", Rarity.COMMON))
		var sp_color: Color = RARITY_COLORS.get(sp_rarity, Color.WHITE)
		var sp_owned: bool = owned_skins.has(sp_id)
		var sp_selected: bool = _get_selected_skin_for_role(inspected_role) == sp_id
		var sp_trying: bool = tried_on_skin_id == sp_id

		var inspect_box := PanelContainer.new()
		_style_panel(inspect_box, Color(0.09, 0.11, 0.15, 0.98), sp_color)
		tab_list.add_child(inspect_box)

		var iv := VBoxContainer.new()
		iv.add_theme_constant_override("separation", 6)
		inspect_box.add_child(iv)

		var badge := Label.new()
		badge.text = "3D-ПРЕВЬЮ В СЦЕНЕ  •  [%s]" % RARITY_NAMES.get(sp_rarity, "Обычный")
		badge.add_theme_font_size_override("font_size", 12)
		badge.add_theme_color_override("font_color", sp_color)
		iv.add_child(badge)

		var i_title := Label.new()
		i_title.text = str(inspected_skin.get("name", ""))
		i_title.add_theme_font_size_override("font_size", 19)
		iv.add_child(i_title)

		var i_desc := Label.new()
		i_desc.text = str(inspected_skin.get("desc", ""))
		i_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		i_desc.add_theme_font_size_override("font_size", 13)
		iv.add_child(i_desc)

		var act_row := HBoxContainer.new()
		iv.add_child(act_row)

		var try_btn := _create_menu_button(
			"СБРОСИТЬ ПРИМЕРКУ" if sp_trying else "ПРИМЕРИТЬ",
			Callable(self, "_reset_try_on") if sp_trying else Callable(self, "_try_on_skin").bind(inspected_skin, inspected_role)
		)
		try_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		act_row.add_child(try_btn)

		if not sp_owned:
			var price: int = int(inspected_skin.get("price", 0))
			var buy_btn := _create_menu_button("КУПИТЬ (%d)" % price, Callable(self, "_buy_skin_card").bind(inspected_skin, inspected_role))
			buy_btn.disabled = coins < price
			buy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			act_row.add_child(buy_btn)
		else:
			var eq_btn := _create_menu_button("НАДЕТО" if sp_selected else "ВЫБРАТЬ", Callable(self, "_select_skin_card").bind(inspected_skin, inspected_role))
			eq_btn.disabled = sp_selected
			eq_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			act_row.add_child(eq_btn)

	var upg_panel := PanelContainer.new()
	_style_panel(upg_panel, Color(0.08, 0.10, 0.13, 0.9), Color(0.3, 0.45, 0.55, 0.7))
	tab_list.add_child(upg_panel)
	var upg_box := VBoxContainer.new()
	upg_panel.add_child(upg_box)

	var upg_label := Label.new()
	upg_label.text = "УЛУЧШЕНИЯ (40 монет): Фонарь ур.%d | Батарея ур.%d | Скрытность ур.%d" % [
		upgrades.get("flash", 1), upgrades.get("battery", 1), upgrades.get("stealth", 1)
	]
	upg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	upg_box.add_child(upg_label)

	var upg_btns := HBoxContainer.new()
	upg_box.add_child(upg_btns)
	for key_pair in [["flash", "+Фонарь"], ["battery", "+Батарея"], ["stealth", "+Скрытность"]]:
		var b := _create_menu_button(key_pair[1], Callable(self, "_buy_upgrade_slot").bind(key_pair[0]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		upg_btns.add_child(b)

	for skin in SKINS:
		if skin.get("category", "") != shop_filter:
			continue
		var skin_id: String = str(skin.get("id", ""))
		var rarity: int = int(skin.get("rarity", Rarity.COMMON))
		var r_color: Color = RARITY_COLORS.get(rarity, Color.WHITE)
		var is_owned: bool = owned_skins.has(skin_id)
		var is_selected: bool = _get_selected_skin_for_role(shop_filter) == skin_id

		var card := PanelContainer.new()
		_style_panel(card, Color(0.07, 0.08, 0.11, 0.95), r_color)
		tab_list.add_child(card)

		var c_box := VBoxContainer.new()
		card.add_child(c_box)

		var top_line := HBoxContainer.new()
		c_box.add_child(top_line)

		var name_lbl := Label.new()
		name_lbl.text = str(skin.get("name", ""))
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.add_theme_font_size_override("font_size", 17)
		top_line.add_child(name_lbl)

		var rar_lbl := Label.new()
		rar_lbl.text = "[%s]" % RARITY_NAMES.get(rarity, "Обычный")
		rar_lbl.add_theme_color_override("font_color", r_color)
		top_line.add_child(rar_lbl)

		var btn_row := HBoxContainer.new()
		c_box.add_child(btn_row)

		var inspect_btn := _create_menu_button("ОСМОТР И 3D", Callable(self, "_inspect_skin_item").bind(skin, shop_filter))
		inspect_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_row.add_child(inspect_btn)

		var try_quick_btn := _create_menu_button("ПРИМЕРИТЬ", Callable(self, "_try_on_skin").bind(skin, shop_filter))
		try_quick_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_row.add_child(try_quick_btn)

		if not is_owned:
			var price: int = int(skin.get("price", 0))
			var buy_btn := _create_menu_button("КУПИТЬ (%d)" % price, Callable(self, "_buy_skin_card").bind(skin, shop_filter))
			buy_btn.disabled = coins < price
			buy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn_row.add_child(buy_btn)
		else:
			var select_btn := _create_menu_button("ВЫБРАНО" if is_selected else "ВЫБРАТЬ", Callable(self, "_select_skin_card").bind(skin, shop_filter))
			select_btn.disabled = is_selected
			select_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn_row.add_child(select_btn)


func _build_news_content() -> void:
	for item in NEWS_ITEMS:
		var card := PanelContainer.new()
		_style_panel(card, Color(0.07, 0.08, 0.11, 0.94), Color(0.75, 0.22, 0.28, 0.8))
		tab_list.add_child(card)
		var box := VBoxContainer.new()
		card.add_child(box)

		var head_lbl := Label.new()
		head_lbl.text = "%s  •  %s" % [item.get("version", ""), item.get("date", "")]
		head_lbl.add_theme_font_size_override("font_size", 13)
		head_lbl.add_theme_color_override("font_color", Color(0.95, 0.45, 0.48))
		box.add_child(head_lbl)

		var title_lbl := Label.new()
		title_lbl.text = str(item.get("title", ""))
		title_lbl.add_theme_font_size_override("font_size", 17)
		box.add_child(title_lbl)

		var body_lbl := Label.new()
		body_lbl.text = str(item.get("body", ""))
		body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body_lbl.add_theme_font_size_override("font_size", 13)
		body_lbl.add_theme_color_override("font_color", Color(0.80, 0.83, 0.88))
		box.add_child(body_lbl)


func _build_achievements_content() -> void:
	for ach in ACHIEVEMENTS_DEF:
		var ach_id: String = str(ach.get("id", ""))
		var prog: int = int(achievement_progress.get(ach_id, 0))
		var target: int = int(ach.get("target", 1))
		var done: bool = prog >= target

		var card := PanelContainer.new()
		var border: Color = Color(0.98, 0.76, 0.20) if done else Color(0.30, 0.34, 0.40)
		_style_panel(card, Color(0.07, 0.08, 0.11, 0.94), border)
		tab_list.add_child(card)

		var box := VBoxContainer.new()
		card.add_child(box)

		var t := Label.new()
		t.text = "%s  (%d/%d)  +%d монет" % [ach.get("title", ""), mini(prog, target), target, ach.get("reward", 0)]
		t.add_theme_font_size_override("font_size", 16)
		t.add_theme_color_override("font_color", Color(0.98, 0.85, 0.35) if done else Color.WHITE)
		box.add_child(t)

		var d := Label.new()
		d.text = str(ach.get("desc", ""))
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.add_theme_font_size_override("font_size", 13)
		box.add_child(d)


func _toggle_sens() -> void:
	sensitivity = 0.0018 if sensitivity >= 0.0040 else sensitivity + 0.0006
	_save_game()
	_populate_menu_tab()


func _cycle_fov() -> void:
	fov_setting = 68.0 if fov_setting >= 88.0 else fov_setting + 6.0
	if camera != null:
		camera.fov = fov_setting
	_save_game()
	_populate_menu_tab()


func _toggle_shake() -> void:
	camera_shake_enabled = not camera_shake_enabled
	_save_game()
	_populate_menu_tab()


func _toggle_compass() -> void:
	show_compass = not show_compass
	_save_game()
	_populate_menu_tab()


func _toggle_hints() -> void:
	show_hints = not show_hints
	_save_game()
	_populate_menu_tab()


func _toggle_hotbar() -> void:
	show_bottom_hotbar = not show_bottom_hotbar
	_save_game()
	_populate_menu_tab()


func _toggle_smart_light() -> void:
	smart_light_saver = not smart_light_saver
	_save_game()
	_populate_menu_tab()


func _toggle_auto_rotate() -> void:
	auto_rotate_preview = not auto_rotate_preview
	_save_game()
	_populate_menu_tab()


func _toggle_music() -> void:
	music_enabled = not music_enabled
	_save_game()
	_populate_menu_tab()


func _toggle_sfx() -> void:
	sfx_enabled = not sfx_enabled
	_save_game()
	_populate_menu_tab()


func _build_settings_content() -> void:
	tab_list.add_child(_create_menu_button("ЧУВСТВИТЕЛЬНОСТЬ: %.4f" % sensitivity, Callable(self, "_toggle_sens")))
	tab_list.add_child(_create_menu_button("УГОЛ ОБЗОРА (FOV): %.0f°" % fov_setting, Callable(self, "_cycle_fov")))
	tab_list.add_child(_create_menu_button("ТРЯСКА КАМЕРЫ: %s" % ("ВКЛ" if camera_shake_enabled else "ВЫКЛ"), Callable(self, "_toggle_shake")))
	tab_list.add_child(_create_menu_button("КОМПАС: %s" % ("ВКЛ" if show_compass else "ВЫКЛ"), Callable(self, "_toggle_compass")))
	tab_list.add_child(_create_menu_button("ПОДСКАЗКИ: %s" % ("ВКЛ" if show_hints else "ВЫКЛ"), Callable(self, "_toggle_hints")))
	tab_list.add_child(_create_menu_button("НИЖНИЙ ХОТБАР 1-5: %s" % ("ВКЛ" if show_bottom_hotbar else "ВЫКЛ"), Callable(self, "_toggle_hotbar")))
	tab_list.add_child(_create_menu_button("ЭКОНОМИЯ ФОНАРЯ: %s" % ("ВКЛ" if smart_light_saver else "ВЫКЛ"), Callable(self, "_toggle_smart_light")))
	tab_list.add_child(_create_menu_button("АВТО-ВРАЩЕНИЕ 3D: %s" % ("ВКЛ" if auto_rotate_preview else "ВЫКЛ"), Callable(self, "_toggle_auto_rotate")))
	tab_list.add_child(_create_menu_button("МУЗЫКА МЕНЮ: %s" % ("ВКЛ" if music_enabled else "ВЫКЛ"), Callable(self, "_toggle_music")))
	tab_list.add_child(_create_menu_button("ЗВУКИ И ЭФФЕКТЫ: %s" % ("ВКЛ" if sfx_enabled else "ВЫКЛ"), Callable(self, "_toggle_sfx")))


func _create_menu_button(caption: String, callback: Callable) -> Button:
	var btn := Button.new()
	btn.text = caption
	btn.custom_minimum_size = Vector2(0, 42)
	btn.add_theme_font_size_override("font_size", 15)

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.11, 0.13, 0.17, 0.92)
	normal.border_color = Color(0.32, 0.36, 0.44, 0.85)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.18, 0.21, 0.28, 0.96)
	hover.border_color = Color(0.88, 0.24, 0.28, 1.0)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)

	if callback.is_valid():
		btn.pressed.connect(func() -> void:
			click_burst = 0.06
			callback.call()
		)
	return btn


func _style_panel(panel: PanelContainer, bg: Color, border: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", sb)


func _refresh_menu_header() -> void:
	if coins_header != null:
		coins_header.text = "МОНЕТЫ: %d" % coins
	if daily_banner != null:
		daily_banner.text = "ЗАДАНИЕ ДНЯ: " + _get_daily_text()
	if continue_btn != null:
		continue_btn.disabled = not has_active_run
		continue_btn.text = "2. ПРОДОЛЖИТЬ" if has_active_run else "2. ПРОДОЛЖИТЬ (НЕТ)"


# ==================== ПРОЦЕДУРНЫЕ HD-ТЕКСТУРЫ И ДЕТАЛИЗИРОВАННЫЕ 3D-РИГИ ====================

func _get_hd_texture(pattern_kind: String, tint: Color, stripe_tint: Color) -> ImageTexture:
	var key: String = "%s_%s_%s" % [pattern_kind, tint.to_html(true), stripe_tint.to_html(true)]
	if _texture_cache.has(key):
		return _texture_cache[key] as ImageTexture

	var w: int = 128
	var h: int = 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)

	for y in range(h):
		for x in range(w):
			var fx: float = float(x) / float(w)
			var fy: float = float(y) / float(h)
			var col: Color = tint
			match pattern_kind:
				"cloth":
					var weave: float = sin(fx * 180.0) * cos(fy * 180.0) * 0.065
					var seam: float = 0.84 if (x % 32 == 0 or y % 64 == 0) else 1.0
					col = Color(
						clampf((tint.r + weave) * seam, 0.0, 1.0),
						clampf((tint.g + weave) * seam, 0.0, 1.0),
						clampf((tint.b + weave) * seam, 0.0, 1.0),
						1.0
					)
				"skin":
					var pore: float = sin(fx * 240.0 + cos(fy * 210.0) * 2.2) * 0.038
					var warmth: float = sin(fy * PI) * 0.028
					col = Color(
						clampf(tint.r + pore + warmth, 0.0, 1.0),
						clampf(tint.g + pore * 0.85, 0.0, 1.0),
						clampf(tint.b + pore * 0.68, 0.0, 1.0),
						1.0
					)
				"chitin":
					var ridge: float = absf(sin(fy * 64.0 + sin(fx * 28.0) * 0.7))
					var crack: float = 0.58 if (x % 24 == 0 and sin(fy * 32.0) > 0.25) else 1.0
					col = tint.lerp(stripe_tint, (1.0 - ridge) * 0.42) * crack
					col.a = 1.0
				"guard_vest":
					var mesh_pat: float = sin(fx * 140.0) * sin(fy * 140.0) * 0.055
					var is_stripe: bool = absf(fy - 0.52) < 0.065
					if is_stripe:
						col = stripe_tint
					else:
						col = Color(
							clampf(tint.r + mesh_pat, 0.0, 1.0),
							clampf(tint.g + mesh_pat, 0.0, 1.0),
							clampf(tint.b + mesh_pat, 0.0, 1.0),
							1.0
						)
				_:
					var grit: float = sin(fx * 110.0) * cos(fy * 110.0) * 0.055
					col = Color(
						clampf(tint.r + grit, 0.0, 1.0),
						clampf(tint.g + grit, 0.0, 1.0),
						clampf(tint.b + grit, 0.0, 1.0),
						1.0
					)
			img.set_pixel(x, y, col)

	var tex := ImageTexture.create_from_image(img)
	_texture_cache[key] = tex
	return tex


func _mat_hd(color: Color, pattern_kind: String, rough: float, metal: float, stripe_color: Color = Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _get_hd_texture(pattern_kind, color, stripe_color)
	m.roughness = rough
	m.metallic = metal
	return m


func _build_humanoid_rig(skin: Dictionary, role: String, archetype: String) -> Node3D:
	var root := Node3D.new()
	root.name = "VisualRig"

	var is_monster: bool = role == "monster"
	var is_guard: bool = role == "guard"
	var is_roofer: bool = (not is_monster and not is_guard and str(skin.get("hat", "")) == "roofer_rig")

	var raw_skin_tone: Color = skin.get("skin_tone", Color(0.76, 0.56, 0.43))
	var body_color: Color = skin.get("body_color", Color(0.16, 0.22, 0.28))
	var accent_color: Color = skin.get("accent_color", Color(0.92, 0.48, 0.12))
	var eye_color: Color = skin.get("eye_color", Color(0.22, 0.64, 0.88))
	var hat_type: String = str(skin.get("hat", "none"))

	var skin_mat := _mat_hd(raw_skin_tone, "skin", 0.52, 0.02, raw_skin_tone.darkened(0.22))
	var shadow_skin_mat := _mat_hd(raw_skin_tone.darkened(0.18), "skin", 0.58, 0.02)
	var lip_mat := _mat_hd(raw_skin_tone.darkened(0.32), "skin", 0.34, 0.02)
	var cloth_mat := _mat_hd(body_color, "chitin" if is_monster else "cloth", 0.72, 0.14 if not is_monster else 0.26, accent_color)
	var accent_mat := _mat_hd(accent_color, "guard_vest" if is_guard else "cloth", 0.48, 0.36 if is_guard else 0.22, Color(0.98, 0.92, 0.72))
	var joint_mat := _mat_hd(body_color.darkened(0.26), "chitin" if is_monster else "metal_plate", 0.62, 0.30)
	var metal_mat := _mat_hd(Color(0.68, 0.72, 0.78), "metal_plate", 0.25, 0.88)
	var sclera_mat := _mat_pbr(Color(0.99, 0.98, 0.96), 0.14, 0.0)
	var iris_mat := _mat_pbr(eye_color, 0.15, 0.06) if not is_monster else _material(eye_color, true)
	var pupil_mat := _mat_pbr(Color(0.015, 0.015, 0.02), 0.08, 0.0)
	var highlight_mat := _material(Color(1.0, 1.0, 1.0), true)
	var tooth_mat := _mat_pbr(Color(0.96, 0.93, 0.84), 0.24, 0.05)
	var mouth_mat := _mat_pbr(Color(0.14, 0.02, 0.03), 0.88, 0.0)

	var scale_h: float = 1.0
	var width_mul: float = 1.05 if is_guard else (0.98 if is_roofer else 1.0)
	var arm_len_mul: float = 1.0
	var hunch: float = 0.04 if is_roofer else 0.0

	if is_monster:
		match archetype:
			"tall":
				scale_h = 1.24
				width_mul = 0.84
				arm_len_mul = 1.34
				hunch = 0.22
			"fast":
				scale_h = 0.98
				width_mul = 0.92
				arm_len_mul = 1.18
				hunch = 0.40
			"heavy":
				scale_h = 1.15
				width_mul = 1.45
				arm_len_mul = 1.12
				hunch = 0.24

	var pelvis := Node3D.new()
	pelvis.name = "Pelvis"
	pelvis.position = Vector3(0.0, 0.92 * scale_h, 0.0)
	root.add_child(pelvis)
	_add_rig_part(pelvis, "PelvisMesh", Vector3(0.38 * width_mul, 0.21, 0.25 * width_mul), Vector3.ZERO, cloth_mat)

	if not is_monster:
		_add_rig_part(pelvis, "HipL", Vector3(0.08 * width_mul, 0.14, 0.21 * width_mul), Vector3(-0.18 * width_mul, 0.01, 0.0), joint_mat)
		_add_rig_part(pelvis, "HipR", Vector3(0.08 * width_mul, 0.14, 0.21 * width_mul), Vector3(0.18 * width_mul, 0.01, 0.0), joint_mat)
		_add_rig_part(pelvis, "Belt", Vector3(0.39 * width_mul, 0.072, 0.27 * width_mul), Vector3(0.0, 0.068, 0.0), accent_mat)
		_add_rig_part(pelvis, "BeltBuckle", Vector3(0.076, 0.064, 0.038), Vector3(0.0, 0.068, -0.14 * width_mul), metal_mat)
		_add_rig_part(pelvis, "PouchL", Vector3(0.092, 0.125, 0.092), Vector3(-0.22 * width_mul, 0.02, -0.02), accent_mat)
		_add_rig_part(pelvis, "PouchR", Vector3(0.092, 0.125, 0.092), Vector3(0.22 * width_mul, 0.02, -0.02), accent_mat)
		_add_rig_part(pelvis, "BackPack", Vector3(0.27, 0.31, 0.13), Vector3(0.0, 0.24, 0.18), joint_mat)
		if is_roofer:
			_add_rig_part(pelvis, "CarabinerL", Vector3(0.04, 0.08, 0.04), Vector3(-0.21, -0.06, -0.05), metal_mat)
			_add_rig_part(pelvis, "CarabinerR", Vector3(0.04, 0.08, 0.04), Vector3(0.21, -0.06, -0.05), metal_mat)
			_add_rig_part(pelvis, "RopeCoil", Vector3(0.16, 0.09, 0.16), Vector3(0.0, -0.04, 0.19), accent_mat)
		if is_guard:
			_add_rig_part(pelvis, "Holster", Vector3(0.09, 0.18, 0.11), Vector3(0.24 * width_mul, -0.05, -0.03), metal_mat)
			_add_rig_part(pelvis, "BatonCase", Vector3(0.05, 0.24, 0.05), Vector3(-0.24 * width_mul, -0.08, 0.03), metal_mat)

	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0.0, 0.10, 0.0)
	torso.rotation.x = hunch
	pelvis.add_child(torso)

	var waist_w: float = (0.285 if is_roofer else 0.315) * width_mul
	_add_rig_part(torso, "Waist", Vector3(waist_w, 0.13 * scale_h, 0.205 * width_mul), Vector3(0.0, 0.065 * scale_h, 0.0), cloth_mat if not is_monster else skin_mat)
	_add_rig_part(torso, "Abdomen", Vector3(0.345 * width_mul, 0.16 * scale_h, 0.225 * width_mul), Vector3(0.0, 0.20 * scale_h, 0.0), cloth_mat if not is_monster else skin_mat)
	if not is_monster:
		_add_rig_part(torso, "WaistLineL", Vector3(0.032, 0.12 * scale_h, 0.16 * width_mul), Vector3(-waist_w * 0.52, 0.065 * scale_h, 0.0), shadow_skin_mat if is_roofer else joint_mat)
		_add_rig_part(torso, "WaistLineR", Vector3(0.032, 0.12 * scale_h, 0.16 * width_mul), Vector3(waist_w * 0.52, 0.065 * scale_h, 0.0), shadow_skin_mat if is_roofer else joint_mat)

	var chest := Node3D.new()
	chest.name = "Chest"
	chest.position = Vector3(0.0, 0.28 * scale_h, 0.0)
	torso.add_child(chest)
	_add_rig_part(chest, "ChestMesh", Vector3(0.48 * width_mul, 0.32 * scale_h, 0.295 * width_mul), Vector3(0.0, 0.15 * scale_h, 0.0), cloth_mat)

	if not is_monster:
		_add_rig_part(chest, "PecL", Vector3(0.17 * width_mul, 0.11, 0.045), Vector3(-0.10 * width_mul, 0.21, -0.145), accent_mat if is_guard else cloth_mat)
		_add_rig_part(chest, "PecR", Vector3(0.17 * width_mul, 0.11, 0.045), Vector3(0.10 * width_mul, 0.21, -0.145), accent_mat if is_guard else cloth_mat)
		_add_rig_part(chest, "Collar", Vector3(0.23, 0.042, 0.21), Vector3(0.0, 0.31, 0.0), accent_mat)
		var strap_l := _add_rig_part(chest, "StrapL", Vector3(0.068, 0.32, 0.31), Vector3(-0.12, 0.15, 0.0), accent_mat)
		strap_l.rotation.z = -0.14 if is_roofer else 0.0
		var strap_r := _add_rig_part(chest, "StrapR", Vector3(0.068, 0.32, 0.31), Vector3(0.12, 0.15, 0.0), accent_mat)
		strap_r.rotation.z = 0.14 if is_roofer else 0.0
		_add_rig_part(chest, "ChestPlate", Vector3(0.22, 0.15, 0.036), Vector3(0.0, 0.16, -0.162), accent_mat if is_guard else joint_mat)
		_add_rig_part(chest, "RadioBox", Vector3(0.085, 0.13, 0.055), Vector3(0.16, 0.19, -0.155), metal_mat)
		_add_rig_part(chest, "Antenna", Vector3(0.014, 0.18, 0.014), Vector3(0.18, 0.32, -0.155), metal_mat)
		if is_guard:
			var ref_mat := _material(Color(0.98, 0.78, 0.18), true)
			_add_rig_part(chest, "ReflectStripFront", Vector3(0.495 * width_mul, 0.034, 0.315 * width_mul), Vector3(0.0, 0.08, 0.0), ref_mat)
			_add_rig_part(chest, "GuardBeacon", Vector3(0.055, 0.045, 0.055), Vector3(-0.17 * width_mul, 0.28, -0.05), _material(Color(1.0, 0.18, 0.18), true))
	else:
		for r in range(4):
			var ry: float = 0.06 + float(r) * 0.075
			_add_rig_part(chest, "Rib_%d" % r, Vector3(0.46 * width_mul, 0.038, 0.32 * width_mul), Vector3(0.0, ry, 0.0), tooth_mat if r % 2 == 0 else joint_mat)
			_add_rig_part(chest, "SpineSpike_%d" % r, Vector3(0.05, 0.14, 0.075), Vector3(0.0, ry + 0.01, 0.18), tooth_mat)

	var shoulder_span: float = 0.30 * width_mul
	_add_rig_sphere(chest, "LeftShoulder", 0.108 * width_mul, Vector3(-shoulder_span, 0.26 * scale_h, 0.0), accent_mat if not is_monster else joint_mat)
	_add_rig_sphere(chest, "RightShoulder", 0.108 * width_mul, Vector3(shoulder_span, 0.26 * scale_h, 0.0), accent_mat if not is_monster else joint_mat)

	var neck := Node3D.new()
	neck.name = "Neck"
	neck.position = Vector3(0.0, 0.31 * scale_h, -0.02 if is_monster else 0.0)
	chest.add_child(neck)
	_add_rig_part(neck, "NeckMesh", Vector3(0.132 * width_mul, 0.135 * scale_h, 0.132 * width_mul), Vector3(0.0, 0.068 * scale_h, 0.0), skin_mat)
	if not is_monster:
		_add_rig_part(neck, "NeckCollarShadow", Vector3(0.138 * width_mul, 0.025, 0.138 * width_mul), Vector3(0.0, 0.018, 0.0), shadow_skin_mat)
		_add_rig_part(neck, "AdamApple", Vector3(0.036, 0.042, 0.030), Vector3(0.0, 0.085, -0.066), shadow_skin_mat)

	var head_node := Node3D.new()
	head_node.name = "Head"
	head_node.position = Vector3(0.0, 0.13 * scale_h, 0.0)
	neck.add_child(head_node)

	var cranium := MeshInstance3D.new()
	var head_sphere := SphereMesh.new()
	head_sphere.radius = 0.152 * (1.12 if archetype == "heavy" else 1.0)
	head_sphere.height = 0.350 * (1.15 if archetype == "tall" else 1.0)
	cranium.mesh = head_sphere
	cranium.position = Vector3(0.0, 0.155, 0.0)
	cranium.material_override = skin_mat
	head_node.add_child(cranium)

	if not is_monster:
		_add_rig_part(head_node, "JawLine", Vector3(0.154, 0.042, 0.132), Vector3(0.0, 0.055, -0.056), shadow_skin_mat)
		var chin_main := _add_rig_sphere(head_node, "ChinTip", 0.044, Vector3(0.0, 0.034, -0.106), skin_mat)
		chin_main.scale = Vector3(1.15, 0.85, 1.0)
		_add_rig_part(head_node, "ChinBase", Vector3(0.088, 0.040, 0.088), Vector3(0.0, 0.024, -0.082), shadow_skin_mat)
		_add_rig_part(head_node, "UnderLipCrease", Vector3(0.056, 0.012, 0.024), Vector3(0.0, 0.055, -0.136), shadow_skin_mat)

		for side in [-1.0, 1.0]:
			var s: float = float(side)
			_add_rig_sphere(head_node, "Cheek", 0.047, Vector3(s * 0.076, 0.118, -0.098), skin_mat)
			_add_rig_part(head_node, "JawAngle", Vector3(0.042, 0.065, 0.068), Vector3(s * 0.098, 0.068, -0.032), shadow_skin_mat)

			var ear_group := Node3D.new()
			ear_group.name = "EarL" if s < 0.0 else "EarR"
			ear_group.position = Vector3(s * 0.150, 0.148, 0.005)
			head_node.add_child(ear_group)
			_add_rig_part(ear_group, "Pinna", Vector3(0.034, 0.088, 0.052), Vector3(0.0, 0.006, 0.0), skin_mat)
			var helix := _add_rig_part(ear_group, "HelixRidge", Vector3(0.022, 0.078, 0.024), Vector3(s * 0.010, 0.010, 0.014), shadow_skin_mat)
			helix.rotation.x = 0.12
			_add_rig_part(ear_group, "InnerEar", Vector3(0.020, 0.054, 0.030), Vector3(-s * 0.009, 0.006, 0.0), lip_mat)
			_add_rig_sphere(ear_group, "Lobe", 0.022, Vector3(0.0, -0.038, 0.0), lip_mat)

			_add_rig_sphere(head_node, "NoseWing", 0.017, Vector3(s * 0.026, 0.121, -0.146), skin_mat)
			_add_rig_sphere(head_node, "Nostril", 0.011, Vector3(s * 0.021, 0.117, -0.154), lip_mat)

			var brow := _add_rig_part(head_node, "Eyebrow", Vector3(0.066, 0.020, 0.028), Vector3(s * 0.054, 0.192, -0.132), accent_mat)
			brow.rotation.z = -s * 0.14

			var eye_x: float = s * 0.054
			var eye_y: float = 0.158
			var eye_z: float = -0.130
			_add_rig_sphere(head_node, "EyeBall", 0.025, Vector3(eye_x, eye_y, eye_z), sclera_mat)
			_add_rig_sphere(head_node, "Iris", 0.0155, Vector3(eye_x, eye_y, eye_z - 0.015), iris_mat)
			_add_rig_sphere(head_node, "Pupil", 0.0085, Vector3(eye_x, eye_y, eye_z - 0.023), pupil_mat)
			_add_rig_sphere(head_node, "EyeHighlight", 0.0042, Vector3(eye_x + 0.0045, eye_y + 0.0045, eye_z - 0.026), highlight_mat)
			_add_rig_part(head_node, "UpperEyelid", Vector3(0.054, 0.013, 0.034), Vector3(eye_x, eye_y + 0.021, eye_z - 0.005), lip_mat)
			_add_rig_part(head_node, "LowerEyelid", Vector3(0.050, 0.009, 0.030), Vector3(eye_x, eye_y - 0.020, eye_z - 0.004), shadow_skin_mat)

		var nose_bridge := _add_rig_part(head_node, "NoseBridge", Vector3(0.038, 0.072, 0.054), Vector3(0.0, 0.156, -0.136), skin_mat)
		nose_bridge.rotation.x = -0.26
		var nose_tip := _add_rig_sphere(head_node, "NoseTip", 0.028, Vector3(0.0, 0.124, -0.160), lip_mat)
		nose_tip.scale = Vector3(1.12, 0.92, 1.0)

		_add_rig_part(head_node, "UpperLip", Vector3(0.074, 0.017, 0.028), Vector3(0.0, 0.088, -0.141), lip_mat)
		_add_rig_part(head_node, "MouthLine", Vector3(0.068, 0.009, 0.024), Vector3(0.0, 0.078, -0.142), mouth_mat)
		_add_rig_part(head_node, "LowerLip", Vector3(0.066, 0.018, 0.026), Vector3(0.0, 0.068, -0.140), lip_mat)
	else:
		_add_rig_part(head_node, "BrowRidge", Vector3(0.19, 0.035, 0.085), Vector3(0.0, 0.188, -0.118), joint_mat)
		for side in [-1.0, 1.0]:
			var s: float = float(side)
			_add_rig_part(head_node, "MonsterEar", Vector3(0.038, 0.10, 0.058), Vector3(s * 0.152, 0.165, 0.01), joint_mat)
			_add_rig_sphere(head_node, "Eye", 0.028, Vector3(s * 0.052, 0.155, -0.128), iris_mat)
		_add_rig_part(head_node, "MouthCavity", Vector3(0.165, 0.098, 0.135), Vector3(0.0, 0.082, -0.098), mouth_mat)
		_add_rig_part(head_node, "Tongue", Vector3(0.078, 0.024, 0.092), Vector3(0.0, 0.056, -0.115), lip_mat)
		_add_rig_part(head_node, "LowerJaw", Vector3(0.17, 0.050, 0.155), Vector3(0.0, 0.036, -0.108), joint_mat)
		for t in [-2, -1, 0, 1, 2]:
			var tx: float = float(t) * 0.030
			var upper_tooth := _add_rig_part(head_node, "UTooth_%d" % t, Vector3(0.019, 0.044, 0.019), Vector3(tx, 0.104, -0.152), tooth_mat)
			upper_tooth.rotation.x = 0.15
			var lower_tooth := _add_rig_part(head_node, "LTooth_%d" % t, Vector3(0.018, 0.038, 0.018), Vector3(tx + 0.01, 0.064, -0.148), tooth_mat)
			lower_tooth.rotation.x = -0.15

	_build_headgear(head_node, hat_type, accent_color, iris_mat, metal_mat, tooth_mat)

	var upper_arm_len: float = 0.30 * scale_h * arm_len_mul
	var forearm_len: float = 0.28 * scale_h * arm_len_mul
	for side in [-1.0, 1.0]:
		var s: float = float(side)
		var side_name: String = "Left" if s < 0.0 else "Right"
		var arm_pivot := Node3D.new()
		arm_pivot.name = side_name + "Arm"
		arm_pivot.position = Vector3(s * shoulder_span, 0.25 * scale_h, 0.0)
		chest.add_child(arm_pivot)

		_add_rig_part(arm_pivot, side_name + "UpperArm", Vector3(0.112 * width_mul, upper_arm_len, 0.112 * width_mul), Vector3(0.0, -upper_arm_len * 0.5, 0.0), cloth_mat)
		_add_rig_sphere(arm_pivot, side_name + "Elbow", 0.068 * width_mul, Vector3(0.0, -upper_arm_len, 0.0), joint_mat)

		var forearm := Node3D.new()
		forearm.name = side_name + "Forearm"
		forearm.position = Vector3(0.0, -upper_arm_len, 0.0)
		forearm.rotation.x = -0.24 if is_monster else (-0.28 if is_guard else -0.14)
		arm_pivot.add_child(forearm)
		_add_rig_part(forearm, side_name + "ForearmMesh", Vector3(0.096 * width_mul, forearm_len, 0.096 * width_mul), Vector3(0.0, -forearm_len * 0.5, 0.0), joint_mat if is_guard else skin_mat)

		var hand := Node3D.new()
		hand.name = side_name + "Hand"
		hand.position = Vector3(0.0, -forearm_len, 0.0)
		forearm.add_child(hand)
		_add_rig_part(hand, side_name + "HandMesh", Vector3(0.098 * width_mul, 0.11, 0.058), Vector3(0.0, -0.055, 0.0), joint_mat if (is_guard or is_roofer) else skin_mat)

		if is_guard and s > 0.0:
			_add_rig_part(hand, "GuardFlashlight", Vector3(0.045, 0.045, 0.18), Vector3(0.0, -0.07, -0.11), metal_mat)
			_add_rig_sphere(hand, "GuardTorchLens", 0.022, Vector3(0.0, -0.07, -0.205), _material(Color(1.0, 0.96, 0.78), true))

		if is_monster:
			for c in [-1, 0, 1]:
				var claw := _add_rig_part(hand, "Claw_%d" % c, Vector3(0.021, 0.14, 0.021), Vector3(float(c) * 0.028, -0.16, -0.026), tooth_mat)
				claw.rotation.x = 0.24
		else:
			for f in [-1, 0, 1]:
				_add_rig_part(hand, "Finger_%d" % f, Vector3(0.020, 0.060, 0.024), Vector3(float(f) * 0.025, -0.128, -0.012), joint_mat if (is_guard or is_roofer) else skin_mat)

	var thigh_len: float = 0.42 * scale_h
	var shin_len: float = 0.42 * scale_h
	var hip_span: float = 0.118 * width_mul
	for side in [-1.0, 1.0]:
		var s: float = float(side)
		var side_name: String = "Left" if s < 0.0 else "Right"
		var leg_pivot := Node3D.new()
		leg_pivot.name = side_name + "Leg"
		leg_pivot.position = Vector3(s * hip_span, -0.06, 0.0)
		pelvis.add_child(leg_pivot)

		_add_rig_part(leg_pivot, side_name + "Thigh", Vector3(0.146 * width_mul, thigh_len, 0.148 * width_mul), Vector3(0.0, -thigh_len * 0.5, 0.0), cloth_mat)
		_add_rig_part(leg_pivot, side_name + "ThighOuter", Vector3(0.034 * width_mul, thigh_len * 0.72, 0.11 * width_mul), Vector3(s * 0.075 * width_mul, -thigh_len * 0.46, 0.0), accent_mat if (is_roofer or is_guard) else joint_mat)
		if is_roofer or is_guard:
			_add_rig_part(leg_pivot, side_name + "KneePad", Vector3(0.154 * width_mul, 0.082, 0.072), Vector3(0.0, -thigh_len, -0.068), accent_mat if is_roofer else metal_mat)
		_add_rig_sphere(leg_pivot, side_name + "Knee", 0.080 * width_mul, Vector3(0.0, -thigh_len, 0.0), joint_mat)

		var shin := Node3D.new()
		shin.name = side_name + "Shin"
		shin.position = Vector3(0.0, -thigh_len, 0.0)
		leg_pivot.add_child(shin)
		_add_rig_part(shin, side_name + "ShinMesh", Vector3(0.124 * width_mul, shin_len, 0.126 * width_mul), Vector3(0.0, -shin_len * 0.5, 0.0), cloth_mat if (is_guard or is_roofer) else skin_mat)
		_add_rig_sphere(shin, side_name + "Calf", 0.068 * width_mul, Vector3(0.0, -shin_len * 0.42, 0.032), cloth_mat if (is_guard or is_roofer) else skin_mat)
		_add_rig_part(shin, side_name + "Ankle", Vector3(0.106 * width_mul, 0.065, 0.112), Vector3(0.0, -shin_len + 0.025, 0.0), joint_mat)

		var foot := Node3D.new()
		foot.name = side_name + "Foot"
		foot.position = Vector3(0.0, -shin_len, 0.0)
		shin.add_child(foot)
		_add_rig_part(foot, side_name + "FootSole", Vector3(0.138 * width_mul, 0.026, 0.275), Vector3(0.0, -0.072, -0.058), metal_mat if is_guard else joint_mat)
		_add_rig_part(foot, side_name + "FootMesh", Vector3(0.132 * width_mul, 0.058, 0.265), Vector3(0.0, -0.036, -0.055), joint_mat)
		_add_rig_part(foot, side_name + "Instep", Vector3(0.118 * width_mul, 0.042, 0.125), Vector3(0.0, -0.012, -0.075), accent_mat if is_roofer else joint_mat)

	return root


func _animate_humanoid_rig(rig: Node3D, time: float, move_speed: float, attacking: bool, is_monster: bool) -> void:
	if rig == null or not is_instance_valid(rig):
		return
	var pelvis := rig.get_node_or_null("Pelvis") as Node3D
	if pelvis == null:
		return
	var torso := pelvis.get_node_or_null("Torso") as Node3D
	var chest := torso.get_node_or_null("Chest") as Node3D if torso != null else null
	var neck := chest.get_node_or_null("Neck") as Node3D if chest != null else null
	var head_n := neck.get_node_or_null("Head") as Node3D if neck != null else null
	var left_arm := chest.get_node_or_null("LeftArm") as Node3D if chest != null else null
	var right_arm := chest.get_node_or_null("RightArm") as Node3D if chest != null else null
	var left_leg := pelvis.get_node_or_null("LeftLeg") as Node3D
	var right_leg := pelvis.get_node_or_null("RightLeg") as Node3D

	var is_moving: bool = move_speed > 0.25
	var freq: float = 8.5 if move_speed > 4.2 else (5.2 if is_moving else 1.8)
	var swing: float = (0.68 if move_speed > 4.2 else 0.42) if is_moving else 0.04

	if torso != null:
		torso.rotation.z = sin(time * freq) * (0.05 if is_moving else 0.022)
	if neck != null:
		neck.rotation.y = sin(time * 1.1) * (0.16 if is_monster else 0.07)
		neck.rotation.z = sin(time * 2.4) * (0.09 if is_monster else 0.015)
	if head_n != null and not is_monster:
		head_n.rotation.x = sin(time * 1.6) * 0.035

	if left_leg != null and right_leg != null:
		left_leg.rotation.x = sin(time * freq) * swing
		right_leg.rotation.x = -sin(time * freq) * swing

	if left_arm != null and right_arm != null:
		if attacking:
			var strike: float = sin(time * 16.0)
			right_arm.rotation.x = -1.65 + strike * 0.65
			left_arm.rotation.x = -1.25 - strike * 0.45
		elif is_monster and move_speed > 3.8:
			left_arm.rotation.x = -0.95 + sin(time * freq) * 0.25
			right_arm.rotation.x = -0.95 - sin(time * freq) * 0.25
		else:
			left_arm.rotation.x = -sin(time * freq) * swing * 0.85
			right_arm.rotation.x = sin(time * freq) * swing * 0.85


func _build_headgear(
	head_node: Node3D,
	hat_type: String,
	accent_color: Color,
	eye_mat: StandardMaterial3D,
	metal_mat: StandardMaterial3D,
	tooth_mat: StandardMaterial3D
) -> void:
	match hat_type:
		"roofer_rig":
			var r_helm := _mat_hd(accent_color, "metal_plate", 0.38, 0.55)
			_add_rig_sphere(head_node, "RooferHelmet", 0.166, Vector3(0.0, 0.228, 0.01), r_helm)
			_add_rig_part(head_node, "RooferVisor", Vector3(0.24, 0.036, 0.05), Vector3(0.0, 0.198, -0.145), metal_mat)
			_add_rig_part(head_node, "Headlamp", Vector3(0.065, 0.048, 0.045), Vector3(0.0, 0.240, -0.158), _material(Color(1.0, 0.94, 0.68), true))
		"guard_helmet":
			var g_helm := _mat_hd(accent_color, "metal_plate", 0.36, 0.72)
			_add_rig_sphere(head_node, "GuardDome", 0.168, Vector3(0.0, 0.228, 0.01), g_helm)
			_add_rig_part(head_node, "GuardBrowShield", Vector3(0.28, 0.045, 0.06), Vector3(0.0, 0.195, -0.145), metal_mat)
			_add_rig_part(head_node, "Headlamp", Vector3(0.065, 0.048, 0.045), Vector3(0.0, 0.238, -0.158), _material(Color(1.0, 0.92, 0.55), true))
		"guard_visor":
			var g_helm := _mat_hd(accent_color, "metal_plate", 0.32, 0.80)
			_add_rig_sphere(head_node, "GuardDome", 0.172, Vector3(0.0, 0.228, 0.01), g_helm)
			_add_rig_part(head_node, "GuardVisor", Vector3(0.27, 0.075, 0.055), Vector3(0.0, 0.165, -0.135), _material(Color(0.95, 0.25, 0.18), true))
		"helmet":
			var helm_mat := _mat_hd(accent_color, "metal_plate", 0.42, 0.45)
			_add_rig_sphere(head_node, "DiggerHelmet", 0.164, Vector3(0.0, 0.225, 0.01), helm_mat)
			_add_rig_part(head_node, "HelmetBrim", Vector3(0.29, 0.024, 0.09), Vector3(0.0, 0.20, -0.13), helm_mat)
			_add_rig_part(head_node, "Headlamp", Vector3(0.06, 0.045, 0.04), Vector3(0.0, 0.235, -0.155), metal_mat)
		"santa":
			var cap_mat := _mat_hd(Color(0.82, 0.1, 0.14), "cloth", 0.7, 0.05)
			var fur_mat := _mat_hd(Color(0.96, 0.96, 0.98), "cloth", 0.9, 0.0)
			_add_rig_part(head_node, "FurTrim", Vector3(0.30, 0.06, 0.30), Vector3(0.0, 0.26, 0.0), fur_mat)
			_add_rig_part(head_node, "CapCone", Vector3(0.20, 0.22, 0.20), Vector3(0.0, 0.37, 0.03), cap_mat)
			_add_rig_sphere(head_node, "Pompon", 0.045, Vector3(0.0, 0.48, 0.08), fur_mat)
		"ushanka":
			var fur_mat := _mat_hd(Color(0.68, 0.72, 0.78), "cloth", 0.92, 0.0)
			_add_rig_part(head_node, "HatTop", Vector3(0.31, 0.14, 0.31), Vector3(0.0, 0.27, 0.0), fur_mat)
			_add_rig_part(head_node, "EarL", Vector3(0.045, 0.14, 0.11), Vector3(-0.162, 0.16, 0.0), fur_mat)
			_add_rig_part(head_node, "EarR", Vector3(0.045, 0.14, 0.11), Vector3(0.162, 0.16, 0.0), fur_mat)
		"hood":
			var hood_mat := _mat_hd(accent_color, "cloth", 0.88, 0.05)
			_add_rig_part(head_node, "Hood", Vector3(0.30, 0.24, 0.26), Vector3(0.0, 0.19, 0.04), hood_mat)
		"visor":
			_add_rig_part(head_node, "Visor", Vector3(0.24, 0.05, 0.055), Vector3(0.0, 0.16, -0.125), eye_mat)
		"crown":
			var crown_mat := _material(Color(1.0, 0.2, 0.3), true)
			_add_rig_part(head_node, "DevCrown", Vector3(0.24, 0.06, 0.24), Vector3(0.0, 0.30, 0.0), crown_mat)
		"horns":
			var horn_mat := _mat_hd(Color(0.18, 0.16, 0.20), "chitin", 0.4, 0.3)
			for s in [-1.0, 1.0]:
				var sf: float = float(s)
				var horn := _add_rig_part(head_node, "Horn", Vector3(0.04, 0.26, 0.04), Vector3(sf * 0.11, 0.31, 0.0), horn_mat)
				horn.rotation.z = -sf * 0.32
		"teeth":
			for s in [-1.0, 1.0]:
				var sf: float = float(s)
				var fang := _add_rig_part(head_node, "Fang", Vector3(0.022, 0.055, 0.022), Vector3(sf * 0.068, 0.085, -0.145), tooth_mat)
				fang.rotation.x = 0.25


func _add_rig_part(parent: Node3D, part_name: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part_name
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_rig_sphere(parent: Node3D, part_name: String, radius: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part_name
	var sph := SphereMesh.new()
	sph.radius = radius
	sph.height = radius * 2.0
	mi.mesh = sph
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


# ==================== ИГРОВОЙ HUD, НИЖНИЙ ХОТБАР 1-5 И МОБИЛЬНОЕ УПРАВЛЕНИЕ ====================

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	hud_root = Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(hud_root)

	blood_overlay = ColorRect.new()
	blood_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blood_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blood_overlay.color = Color(0.65, 0.02, 0.04, 0.0)
	hud_root.add_child(blood_overlay)

	fear_overlay = ColorRect.new()
	fear_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fear_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fear_overlay.color = Color(0.95, 0.95, 1.0, 0.0)
	hud_root.add_child(fear_overlay)

	hp_bar = _make_bar("ЗДОРОВЬЕ", Vector2(24, 24), Color(0.85, 0.14, 0.18))
	stamina_bar = _make_bar("СТАМИНА", Vector2(24, 68), Color(0.22, 0.78, 0.36))
	battery_bar = _make_bar("БАТАРЕЯ", Vector2(24, 112), Color(0.95, 0.78, 0.20))

	status_label = _make_label("NO SIGNAL", Vector2(24, 158), 18)
	threat_label = _make_label("", Vector2(24, 184), 16)
	target_info_label = _make_label("", Vector2(24, 208), 15)
	timer_label = _make_label("00:00", Vector2(24, 232), 17)

	compass_label = _make_label("N  000°", Vector2(0, 18), 22)
	compass_label.set_anchors_preset(Control.PRESET_CENTER_TOP)

	hint_label = _make_label("", Vector2(0, 0), 19)
	hint_label.set_anchors_preset(Control.PRESET_CENTER)
	hint_label.position = Vector2(-210, 90)
	hint_label.add_theme_color_override("font_color", Color(0.98, 0.85, 0.35))

	_build_bottom_hotbar()
	_build_mobile_controls()
	_build_pause_panel()
	_build_inventory_panel()
	_build_end_panel()
	_layout_ui()
	if not get_viewport().size_changed.is_connected(_on_viewport_resized):
		get_viewport().size_changed.connect(_on_viewport_resized)


func _build_bottom_hotbar() -> void:
	hotbar_container = HBoxContainer.new()
	hotbar_container.add_theme_constant_override("separation", 8)
	hud_root.add_child(hotbar_container)
	hotbar_buttons.clear()

	for i in range(5):
		var slot_idx: int = i
		var slot_btn := Button.new()
		slot_btn.custom_minimum_size = Vector2(96, 56)
		slot_btn.add_theme_font_size_override("font_size", 12)
		slot_btn.pressed.connect(func() -> void:
			click_burst = 0.06
			active_slot = slot_idx
			_use_slot(slot_idx)
		)
		hotbar_container.add_child(slot_btn)
		hotbar_buttons.append(slot_btn)

	_refresh_hotbar_visuals()


func _refresh_hotbar_visuals() -> void:
	for i in range(hotbar_buttons.size()):
		var btn := hotbar_buttons[i]
		if btn == null:
			continue
		var count: int = inventory[i] if i < inventory.size() else 0
		btn.text = "%d. %s\nx%d" % [i + 1, SLOT_SHORT[i], count]

		var sb := StyleBoxFlat.new()
		var is_sel: bool = i == active_slot
		sb.bg_color = Color(0.20, 0.25, 0.34, 0.95) if is_sel else Color(0.07, 0.08, 0.11, 0.88)
		sb.border_color = Color(0.98, 0.78, 0.22, 1.0) if is_sel else Color(0.30, 0.35, 0.42, 0.80)
		sb.set_border_width_all(2 if is_sel else 1)
		sb.set_corner_radius_all(6)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)


func _on_viewport_resized() -> void:
	_layout_ui()
	_layout_menu_ui()


func _make_label(text_value: String, pos: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text_value
	label.position = pos
	label.add_theme_font_size_override("font_size", font_size)
	hud_root.add_child(label)
	return label


func _make_bar(title_text: String, pos: Vector2, tint: Color) -> ProgressBar:
	var container := VBoxContainer.new()
	container.position = pos
	container.custom_minimum_size = Vector2(220, 38)
	hud_root.add_child(container)

	var label := Label.new()
	label.text = title_text
	label.add_theme_font_size_override("font_size", 14)
	container.add_child(label)

	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 100
	bar.custom_minimum_size = Vector2(210, 16)
	bar.show_percentage = false

	var fill := StyleBoxFlat.new()
	fill.bg_color = tint
	fill.set_corner_radius_all(4)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.10, 0.12, 0.15, 0.85)
	bg.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", bg)
	container.add_child(bar)
	return bar


func _build_mobile_controls() -> void:
	joystick = Control.new()
	joystick.size = Vector2(150, 150)
	joystick.visible = false
	joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base := ColorRect.new()
	base.size = joystick.size
	base.color = Color(0.15, 0.18, 0.22, 0.38)
	joystick.add_child(base)
	joystick_knob = ColorRect.new()
	joystick_knob.size = Vector2(58, 58)
	joystick_knob.position = Vector2(46, 46)
	joystick_knob.color = Color(0.75, 0.82, 0.9, 0.8)
	joystick.add_child(joystick_knob)
	hud_root.add_child(joystick)

	action_hide = _make_action_button("ПРЯТАТЬСЯ", Callable(self, "_toggle_hide"))
	action_flash = _make_action_button("ФОНАРЬ", Callable(self, "_toggle_flashlight"))
	action_emp = _make_action_button("EMP", Callable(self, "_use_emp"))
	action_scan = _make_action_button("СКАНЕР", Callable(self, "_scan_objective"))
	action_pickup = _make_action_button("ПОДНЯТЬ", Callable(self, "_collect_nearby_items"))
	action_quick_heal = _make_action_button("ЛЕЧИТЬ", Callable(self, "_quick_heal_or_syringe"))
	action_find_locker = _make_action_button("ШКАФ", Callable(self, "_locate_nearest_locker"))
	action_quiet = _make_action_button("ТИХО", Callable(self, "_toggle_quiet_step"))
	action_beacon = _make_action_button("МАЯЧОК", Callable(self, "_trigger_beacon_flash"))
	action_inv = _make_action_button("СУМКА", Callable(self, "_open_inventory"))
	action_pause = _make_action_button("Ⅱ", Callable(self, "_pause_game"))
	action_sprint = _make_action_button("БЕГ", Callable())
	action_sprint.button_down.connect(func() -> void: sprint_pressed = true)
	action_sprint.button_up.connect(func() -> void: sprint_pressed = false)
	action_crouch = _make_action_button("ПРИСЕД", Callable(self, "_toggle_crouch_mobile"))


func _toggle_crouch_mobile() -> void:
	crouch_pressed = not crouch_pressed
	if action_crouch != null:
		action_crouch.text = "ВСТАТЬ" if crouch_pressed else "ПРИСЕД"


func _make_action_button(caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(84, 84)
	button.add_theme_font_size_override("font_size", 13)
	if callback.is_valid():
		button.pressed.connect(func() -> void:
			click_burst = 0.06
			callback.call()
		)
	hud_root.add_child(button)
	return button


func _build_pause_panel() -> void:
	pause_panel = PanelContainer.new()
	pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	pause_panel.position = Vector2(-170, -145)
	pause_panel.size = Vector2(340, 290)
	hud_root.add_child(pause_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	pause_panel.add_child(box)
	var title := Label.new()
	title.text = "ПАУЗА"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	box.add_child(title)
	var resume := Button.new()
	resume.text = "ПРОДОЛЖИТЬ"
	resume.pressed.connect(_resume_game)
	box.add_child(resume)
	var unstuck := Button.new()
	unstuck.text = "АНТИ-ЗАСТРЕВАНИЕ (K)"
	unstuck.pressed.connect(func() -> void:
		_resume_game()
		_unstuck_player()
	)
	box.add_child(unstuck)
	var inventory_button := Button.new()
	inventory_button.text = "ИНВЕНТАРЬ"
	inventory_button.pressed.connect(_open_inventory)
	box.add_child(inventory_button)
	var menu := Button.new()
	menu.text = "В ГЛАВНОЕ МЕНЮ"
	menu.pressed.connect(_return_menu)
	box.add_child(menu)
	pause_panel.visible = false


func _build_inventory_panel() -> void:
	inventory_panel = PanelContainer.new()
	inventory_panel.set_anchors_preset(Control.PRESET_CENTER)
	inventory_panel.position = Vector2(-210, -180)
	inventory_panel.size = Vector2(420, 360)
	hud_root.add_child(inventory_panel)
	var box := VBoxContainer.new()
	inventory_panel.add_child(box)
	var title := Label.new()
	title.text = "ИНВЕНТАРЬ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	box.add_child(title)
	for i in range(5):
		var count: int = inventory[i] if i < inventory.size() else 0
		var button := Button.new()
		button.text = "%d. %s x%d" % [i + 1, SLOT_NAMES[i], count]
		button.pressed.connect(_use_slot.bind(i))
		box.add_child(button)
	var close := Button.new()
	close.text = "ЗАКРЫТЬ"
	close.pressed.connect(_resume_game)
	box.add_child(close)
	inventory_panel.visible = false


func _build_end_panel() -> void:
	end_panel = PanelContainer.new()
	end_panel.set_anchors_preset(Control.PRESET_CENTER)
	end_panel.position = Vector2(-190, -110)
	end_panel.size = Vector2(380, 220)
	hud_root.add_child(end_panel)
	var box := VBoxContainer.new()
	end_panel.add_child(box)
	var label := Label.new()
	label.name = "Result"
	label.text = "ЗАВЕРШЕНО"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 26)
	box.add_child(label)
	var again := Button.new()
	again.text = "ЕЩЁ РАЗ"
	again.pressed.connect(_start_game)
	box.add_child(again)
	var back := Button.new()
	back.text = "МЕНЮ"
	back.pressed.connect(_return_menu)
	box.add_child(back)
	end_panel.visible = false


func _layout_ui() -> void:
	if hud_root == null:
		return
	var vs: Vector2 = get_viewport().get_visible_rect().size
	if vs.x < 10.0 or vs.y < 10.0:
		return
	viewport_size = vs
	var compact: bool = viewport_size.x < 720.0 or viewport_size.y > viewport_size.x
	joystick_radius = 62.0 if compact else 76.0
	var bottom: float = viewport_size.y - 104.0

	if action_hide != null:
		action_hide.position = Vector2(viewport_size.x - 100, bottom)
	if action_flash != null:
		action_flash.position = Vector2(viewport_size.x - 100, bottom - 94)
	if action_emp != null:
		action_emp.position = Vector2(viewport_size.x - 194, bottom)
	if action_sprint != null:
		action_sprint.position = Vector2(viewport_size.x - 194, bottom - 94)
	if action_scan != null:
		action_scan.position = Vector2(viewport_size.x - 288, bottom)
	if action_pickup != null:
		action_pickup.position = Vector2(viewport_size.x - 288, bottom - 94)
	if action_quick_heal != null:
		action_quick_heal.position = Vector2(viewport_size.x - 382, bottom)
	if action_crouch != null:
		action_crouch.position = Vector2(viewport_size.x - 382, bottom - 94)
	if action_find_locker != null:
		action_find_locker.position = Vector2(viewport_size.x - 476, bottom)
	if action_quiet != null:
		action_quiet.position = Vector2(viewport_size.x - 476, bottom - 94)
	if action_beacon != null:
		action_beacon.position = Vector2(viewport_size.x - 570, bottom)
	if action_inv != null:
		action_inv.position = Vector2(viewport_size.x - 198, 20)
	if action_pause != null:
		action_pause.position = Vector2(viewport_size.x - 100, 20)

	if hotbar_container != null:
		var hb_w: float = 512.0
		var hb_x: float = clampf((viewport_size.x - hb_w) * 0.5, 20.0, maxf(20.0, viewport_size.x - hb_w - 20.0))
		var hb_y: float = viewport_size.y - 72.0
		hotbar_container.position = Vector2(hb_x, hb_y)


# ==================== БУНКЕР ДИГГЕРА + ПЛОЩАДКИ РУФЕРА ====================

func _show_menu() -> void:
	_sync_bunker_guard_skin(false)
	state = GameState.MENU
	if pause_panel != null:
		pause_panel.visible = false
	if inventory_panel != null:
		inventory_panel.visible = false
	if end_panel != null:
		end_panel.visible = false
	_set_hud_visible(false)
	if menu_layer != null:
		menu_layer.visible = true
	if menu_world != null:
		menu_world.visible = true
	if menu_camera != null:
		menu_camera.current = true
	_rebuild_preview_model(_get_skin_by_id(selected_char_skin), "character")
	_layout_menu_ui()
	_refresh_menu_header()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _set_hud_visible(value: bool) -> void:
	if hp_bar != null and hp_bar.get_parent() != null:
		hp_bar.get_parent().visible = value
	if stamina_bar != null and stamina_bar.get_parent() != null:
		stamina_bar.get_parent().visible = value
	if battery_bar != null and battery_bar.get_parent() != null:
		battery_bar.get_parent().visible = value
	if status_label != null:
		status_label.visible = value
	if threat_label != null:
		threat_label.visible = value
	if target_info_label != null:
		target_info_label.visible = value
	if timer_label != null:
		timer_label.visible = value
	if compass_label != null:
		compass_label.visible = value and show_compass
	if hint_label != null:
		hint_label.visible = value and show_hints
	if hotbar_container != null:
		hotbar_container.visible = value and show_bottom_hotbar
	if joystick != null:
		joystick.visible = false
	if action_hide != null:
		action_hide.visible = value
	if action_flash != null:
		action_flash.visible = value
	if action_emp != null:
		action_emp.visible = value
	if action_scan != null:
		action_scan.visible = value
	if action_pickup != null:
		action_pickup.visible = value
	if action_quick_heal != null:
		action_quick_heal.visible = value
	if action_find_locker != null:
		action_find_locker.visible = value
	if action_quiet != null:
		action_quiet.visible = value
	if action_beacon != null:
		action_beacon.visible = value
	if action_sprint != null:
		action_sprint.visible = value
	if action_crouch != null:
		action_crouch.visible = value
	if action_inv != null:
		action_inv.visible = value
	if action_pause != null:
		action_pause.visible = value


func _start_game() -> void:
	_clear_try_on_silent()
	_sync_bunker_guard_skin(biome == Biome.BUNKER)
	if menu_layer != null:
		menu_layer.visible = false
	if menu_world != null:
		menu_world.visible = false
	_clear_level()
	_generate_level()
	_spawn_player()
	_spawn_monsters_scenario()

	hp = 100.0
	stamina = 100.0
	battery = 100.0
	run_time = 0.0
	fuses = 0
	generator_active = false
	bleeding = false
	hiding = false
	quiet_step_mode = false
	beacon_flash_timer = 0.0
	crouch_pressed = false
	if action_crouch != null:
		action_crouch.text = "ПРИСЕД"
	fear_level = 0.0
	blood_alpha = 0.0
	camera_shake = 0.0
	event_timer = 20.0
	scan_cooldown = 0.0
	status_timer = 0.0
	status_message = ""

	has_active_run = true
	saved_biome = int(biome)
	saved_difficulty = int(difficulty)
	_save_game()

	state = GameState.PLAYING
	if pause_panel != null:
		pause_panel.visible = false
	if inventory_panel != null:
		inventory_panel.visible = false
	if end_panel != null:
		end_panel.visible = false
	_layout_ui()
	_set_hud_visible(true)
	_refresh_hotbar_visuals()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not is_mobile_device else Input.MOUSE_MODE_VISIBLE
	_update_hud()


func _clear_level() -> void:
	if level_root != null and is_instance_valid(level_root):
		level_root.queue_free()
	level_root = null
	player = null
	head = null
	camera = null
	flashlight = null
	generator_lamp_mat = null
	fuse_positions.clear()
	monsters.clear()


func _generate_level() -> void:
	level_root = Node3D.new()
	level_root.name = "Level"
	add_child(level_root)

	level_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.fog_enabled = true
	if biome == Biome.BUNKER:
		env.background_color = Color(0.025, 0.03, 0.038)
		env.fog_light_color = Color(0.09, 0.11, 0.15)
		env.fog_density = 0.038
	else:
		env.background_color = Color(0.02, 0.035, 0.02)
		env.fog_light_color = Color(0.08, 0.14, 0.08)
		env.fog_density = 0.060
	level_env.environment = env
	level_root.add_child(level_env)

	grid.clear()
	free_cells.clear()
	for z in range(MAP_SIZE):
		var row := PackedInt32Array()
		row.resize(MAP_SIZE)
		for x in range(MAP_SIZE):
			var blocked: bool = x == 0 or z == 0 or x == MAP_SIZE - 1 or z == MAP_SIZE - 1
			if not blocked:
				blocked = rng.randf() < (0.14 if biome == Biome.BUNKER else 0.18)
			row[x] = 1 if blocked else 0
		grid.append(row)

	_carve_connected_area()
	_build_astar()

	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(MAP_SIZE * TILE_SIZE, 0.2, MAP_SIZE * TILE_SIZE)
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	floor_node.position = Vector3(MAP_SIZE * TILE_SIZE * 0.5, -0.12, MAP_SIZE * TILE_SIZE * 0.5)
	var floor_col: Color = Color(0.12, 0.14, 0.17) if biome == Biome.BUNKER else Color(0.08, 0.12, 0.07)
	floor_node.material_override = _mat_hd(floor_col, "metal_plate" if biome == Biome.BUNKER else "cloth", 0.78, 0.18)
	level_root.add_child(floor_node)

	var floor_body := StaticBody3D.new()
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(MAP_SIZE * TILE_SIZE, 0.2, MAP_SIZE * TILE_SIZE)
	floor_collision.shape = floor_shape
	floor_body.add_child(floor_collision)
	floor_body.position = floor_node.position
	level_root.add_child(floor_body)

	_build_digger_conduits()

	for cell in free_cells:
		if cell.x == 1 and cell.y == 1:
			continue
		var roll: float = rng.randf()
		if roll < 0.15:
			_spawn_locker(_cell_world(cell))
		elif roll < 0.24:
			_spawn_pickup(_cell_world(cell), false)
		elif roll < 0.28:
			_spawn_pickup(_cell_world(cell), true)
		elif roll < 0.38:
			_spawn_biome_prop(_cell_world(cell))

	var quest_cells: Array[Vector2i] = _choose_quest_cells(6)
	generator_pos = _cell_world(quest_cells[0])
	exit_pos_world = _cell_world(quest_cells[1])
	_spawn_generator(generator_pos)
	_spawn_exit(exit_pos_world)
	for i in range(2, 5):
		var fp: Vector3 = _cell_world(quest_cells[i])
		fuse_positions.append(fp)
		_spawn_fuse(fp)

	_build_roofer_deck(_cell_world(quest_cells[5]))
	_spawn_walls()


func _build_digger_conduits() -> void:
	var pipe_mat := _mat_hd(Color(0.26, 0.29, 0.33), "metal_plate", 0.48, 0.55)
	var cable_mat := _material(Color(0.88, 0.50, 0.12), false)
	var strut_mat := _mat_hd(Color(0.19, 0.22, 0.26), "metal_plate", 0.72, 0.25)

	for z in range(2, MAP_SIZE - 1, 3):
		var pipe := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.13
		cyl.bottom_radius = 0.13
		cyl.height = MAP_SIZE * TILE_SIZE
		cyl.radial_segments = 10
		pipe.mesh = cyl
		pipe.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		pipe.position = Vector3(MAP_SIZE * TILE_SIZE * 0.5, 3.35, float(z) * TILE_SIZE)
		pipe.material_override = pipe_mat
		level_root.add_child(pipe)

	for x in range(2, MAP_SIZE - 1, 4):
		var tray := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.34, 0.08, MAP_SIZE * TILE_SIZE)
		tray.mesh = box
		tray.position = Vector3(float(x) * TILE_SIZE, 3.45, MAP_SIZE * TILE_SIZE * 0.5)
		tray.material_override = cable_mat
		level_root.add_child(tray)

		if biome == Biome.BUNKER:
			var col_post := MeshInstance3D.new()
			var post_box := BoxMesh.new()
			post_box.size = Vector3(0.36, 3.5, 0.36)
			col_post.mesh = post_box
			col_post.position = Vector3(float(x) * TILE_SIZE, 1.75, float(MAP_SIZE / 2) * TILE_SIZE)
			col_post.material_override = strut_mat
			level_root.add_child(col_post)


func _build_roofer_deck(deck_center: Vector3) -> void:
	var roof_node := Node3D.new()
	roof_node.position = Vector3(deck_center.x, ROOF_HEIGHT, deck_center.z)
	level_root.add_child(roof_node)

	var deck_size := Vector3(10.0, 0.35, 10.0)
	var deck_body := StaticBody3D.new()
	var deck_col := CollisionShape3D.new()
	var deck_shape := BoxShape3D.new()
	deck_shape.size = deck_size
	deck_col.shape = deck_shape
	deck_body.add_child(deck_col)

	var deck_mesh := MeshInstance3D.new()
	var d_box := BoxMesh.new()
	d_box.size = deck_size
	deck_mesh.mesh = d_box
	deck_mesh.material_override = _mat_hd(Color(0.22, 0.25, 0.29), "metal_plate", 0.65, 0.35)
	deck_body.add_child(deck_mesh)
	roof_node.add_child(deck_body)

	var rail_mat := _mat_hd(Color(0.75, 0.52, 0.16), "metal_plate", 0.5, 0.4)
	var rail_h: float = 1.05
	var rail_specs: Array[Array] = [
		[Vector3(10.0, 0.1, 0.1), Vector3(0.0, rail_h, -4.9)],
		[Vector3(10.0, 0.1, 0.1), Vector3(0.0, rail_h, 4.9)],
		[Vector3(0.1, 0.1, 10.0), Vector3(-4.9, rail_h, 0.0)],
		[Vector3(0.1, 0.1, 10.0), Vector3(4.9, rail_h, 0.0)]
	]
	for spec in rail_specs:
		var r_mesh := MeshInstance3D.new()
		var r_box := BoxMesh.new()
		r_box.size = spec[0]
		r_mesh.mesh = r_box
		r_mesh.position = spec[1]
		r_mesh.material_override = rail_mat
		roof_node.add_child(r_mesh)

	var mast := MeshInstance3D.new()
	var m_cyl := CylinderMesh.new()
	m_cyl.top_radius = 0.06
	m_cyl.bottom_radius = 0.16
	m_cyl.height = 3.2
	mast.mesh = m_cyl
	mast.position = Vector3(-2.6, 1.75, -2.6)
	mast.material_override = _mat_hd(Color(0.45, 0.48, 0.52), "metal_plate", 0.4, 0.6)
	roof_node.add_child(mast)

	var ramp_len: float = 7.5
	var ramp_body := StaticBody3D.new()
	var ramp_col := CollisionShape3D.new()
	var ramp_shape := BoxShape3D.new()
	ramp_shape.size = Vector3(3.2, 0.25, ramp_len)
	ramp_col.shape = ramp_shape
	ramp_body.add_child(ramp_col)

	var ramp_mesh := MeshInstance3D.new()
	var r_b := BoxMesh.new()
	r_b.size = Vector3(3.2, 0.25, ramp_len)
	ramp_mesh.mesh = r_b
	ramp_mesh.material_override = _mat_hd(Color(0.28, 0.31, 0.35), "metal_plate", 0.6, 0.4)
	ramp_body.add_child(ramp_mesh)

	ramp_body.rotation.x = atan2(ROOF_HEIGHT, ramp_len)
	ramp_body.position = Vector3(deck_center.x, ROOF_HEIGHT * 0.5, deck_center.z + 7.5)
	level_root.add_child(ramp_body)


func _spawn_biome_prop(pos: Vector3) -> void:
	if biome == Biome.DEAD_FOREST:
		var tree := Node3D.new()
		tree.position = pos
		var trunk := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.22
		cyl.bottom_radius = 0.34
		cyl.height = 3.2
		trunk.mesh = cyl
		trunk.position = Vector3(0.0, 1.6, 0.0)
		trunk.material_override = _mat_hd(Color(0.22, 0.15, 0.10), "chitin", 0.9, 0.0)
		tree.add_child(trunk)

		var crown := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.08
		cone.bottom_radius = 1.25
		cone.height = 2.4
		crown.mesh = cone
		crown.position = Vector3(0.0, 3.6, 0.0)
		crown.material_override = _mat_hd(Color(0.09, 0.17, 0.09), "cloth", 0.88, 0.0)
		tree.add_child(crown)
		level_root.add_child(tree)
	else:
		var crate := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(1.05, 0.90, 0.80)
		crate.mesh = box
		crate.position = pos + Vector3(1.15, 0.45, 1.15)
		crate.material_override = _mat_hd(Color(0.24, 0.28, 0.25), "metal_plate", 0.58, 0.35)
		level_root.add_child(crate)


func _carve_connected_area() -> void:
	var start := Vector2i(1, 1)
	grid[start.y][start.x] = 0
	var queue: Array[Vector2i] = [start]
	var visited: Dictionary = {start: true}
	var directions: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for direction in directions:
			var next: Vector2i = cell + direction
			if next.x <= 0 or next.y <= 0 or next.x >= MAP_SIZE - 1 or next.y >= MAP_SIZE - 1:
				continue
			if visited.has(next) or grid[next.y][next.x] == 1:
				continue
			visited[next] = true
			queue.append(next)
	for z in range(1, MAP_SIZE - 1):
		for x in range(1, MAP_SIZE - 1):
			var cell := Vector2i(x, z)
			if not visited.has(cell):
				grid[z][x] = 1
			else:
				grid[z][x] = 0
				free_cells.append(cell)
	if free_cells.is_empty():
		grid[1][1] = 0
		free_cells.append(Vector2i(1, 1))


func _build_astar() -> void:
	astar.region = Rect2i(0, 0, MAP_SIZE, MAP_SIZE)
	astar.cell_size = Vector2(TILE_SIZE, TILE_SIZE)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for z in range(MAP_SIZE):
		for x in range(MAP_SIZE):
			astar.set_point_solid(Vector2i(x, z), grid[z][x] == 1)


func _choose_quest_cells(count: int) -> Array[Vector2i]:
	var candidates: Array[Vector2i] = []
	for cell in free_cells:
		if cell.distance_to(Vector2i(1, 1)) >= 4.0:
			candidates.append(cell)
	candidates.shuffle()
	var chosen: Array[Vector2i] = []
	for cell in candidates:
		var separated: bool = true
		for existing in chosen:
			if cell.distance_to(existing) < 3.0:
				separated = false
				break
		if separated:
			chosen.append(cell)
			if chosen.size() >= count:
				break
	while chosen.size() < count:
		for cell in free_cells:
			if not chosen.has(cell):
				chosen.append(cell)
				break
		if not free_cells.is_empty() and chosen.size() < count:
			chosen.append(free_cells[chosen.size() % free_cells.size()])
	return chosen


func _spawn_walls() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(TILE_SIZE, 3.6, TILE_SIZE)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	var count: int = 0
	for z in range(MAP_SIZE):
		for x in range(MAP_SIZE):
			if grid[z][x] == 1:
				count += 1
	multi.mesh = mesh
	multi.instance_count = count
	var index: int = 0
	for z in range(MAP_SIZE):
		for x in range(MAP_SIZE):
			if grid[z][x] == 1:
				multi.set_instance_transform(index, Transform3D(Basis.IDENTITY, _cell_world(Vector2i(x, z)) + Vector3(0, 1.8, 0)))
				index += 1
	var walls := MultiMeshInstance3D.new()
	walls.multimesh = multi
	var wall_col: Color = Color(0.17, 0.20, 0.24) if biome == Biome.BUNKER else Color(0.12, 0.16, 0.10)
	walls.material_override = _mat_hd(wall_col, "metal_plate" if biome == Biome.BUNKER else "cloth", 0.78, 0.18)
	level_root.add_child(walls)

	for z in range(MAP_SIZE):
		for x in range(MAP_SIZE):
			if grid[z][x] == 1:
				var tile_body := StaticBody3D.new()
				var tile_collision := CollisionShape3D.new()
				var tile_shape := BoxShape3D.new()
				tile_shape.size = Vector3(TILE_SIZE, 3.6, TILE_SIZE)
				tile_collision.shape = tile_shape
				tile_body.add_child(tile_collision)
				tile_body.position = _cell_world(Vector2i(x, z)) + Vector3(0, 1.8, 0)
				level_root.add_child(tile_body)


func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.position = _cell_world(Vector2i(1, 1)) + Vector3(0, 1.0, 0)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	collision.shape = capsule
	player.add_child(collision)

	head = Node3D.new()
	head.position.y = 0.72
	player.add_child(head)

	camera = Camera3D.new()
	camera.current = true
	camera.fov = fov_setting
	head.add_child(camera)

	flashlight = SpotLight3D.new()
	flashlight.spot_range = 28.0 + float(int(upgrades.get("flash", 1)) - 1) * 3.5
	flashlight.spot_angle = 44.0
	flashlight.spot_angle_attenuation = 0.45
	flashlight.spot_attenuation = 1.25
	flashlight.light_energy = 4.2
	flashlight.light_color = Color(1.0, 0.96, 0.88)
	flashlight.shadow_enabled = not is_mobile_device
	flashlight.position = Vector3(0.18, -0.08, -0.25)
	camera.add_child(flashlight)

	level_root.add_child(player)


func _spawn_monsters_scenario() -> void:
	var use_guards: bool = biome == Biome.BUNKER
	var unit_skin: Dictionary = _get_skin_by_id(selected_guard_skin) if use_guards else _get_skin_by_id(selected_monster_skin)
	var role_name: String = "guard" if use_guards else "monster"
	var spawn_cells: Array[Vector2i] = _choose_quest_cells(3)
	var diff_cfg: Dictionary = DIFFICULTY_CONFIG.get(difficulty, DIFFICULTY_CONFIG[Difficulty.NORMAL])
	var scenario: int = rng.randi_range(0, 2)
	var archetypes: Array[String] = ["tall", "fast", "heavy"]
	if scenario == 1:
		archetypes = ["fast", "fast", "tall"]
	elif scenario == 2:
		archetypes = ["heavy", "tall", "fast"]

	for i in range(3):
		var m := MonsterUnit.new()
		var rig := _build_humanoid_rig(unit_skin, role_name, archetypes[i])
		m.setup(archetypes[i], use_guards, unit_skin, rig, is_mobile_device, diff_cfg)
		m.position = _cell_world(spawn_cells[i]) + Vector3(0, 1.0, 0)
		level_root.add_child(m)
		monsters.append(m)


func _spawn_locker(pos: Vector3) -> void:
	var locker := StaticBody3D.new()
	locker.position = pos + Vector3(0, 1.0, 0)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.2, 2.0, 0.8)
	mesh.mesh = box
	mesh.material_override = _mat_hd(Color(0.14, 0.18, 0.22), "metal_plate", 0.55, 0.35)
	locker.add_child(mesh)

	var handle := MeshInstance3D.new()
	var h_box := BoxMesh.new()
	h_box.size = Vector3(0.06, 0.22, 0.08)
	handle.mesh = h_box
	handle.position = Vector3(0.42, 0.0, 0.43)
	handle.material_override = _mat_hd(Color(0.65, 0.68, 0.72), "metal_plate", 0.35, 0.7)
	locker.add_child(handle)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	collision.shape = shape
	locker.add_child(collision)
	locker.add_to_group("lockers")
	level_root.add_child(locker)


func _spawn_pickup(pos: Vector3, is_rare: bool) -> void:
	var pickup := Area3D.new()
	pickup.position = pos + Vector3(0, 0.5, 0)
	pickup.add_to_group("pickups")
	pickup.set_meta("is_rare", is_rare)
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.28 if is_rare else 0.20
	mesh.mesh = sphere
	var col: Color = Color(0.68, 0.25, 0.98) if is_rare else Color(0.95, 0.8, 0.2)
	mesh.material_override = _material(col, true)
	pickup.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.85
	collision.shape = shape
	pickup.add_child(collision)
	pickup.body_entered.connect(_on_pickup.bind(pickup, is_rare))
	level_root.add_child(pickup)


func _spawn_fuse(pos: Vector3) -> void:
	var pickup := Area3D.new()
	pickup.position = pos + Vector3(0, 0.45, 0)
	pickup.add_to_group("fuses")
	pickup.set_meta("fuse_pos", pos)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.32, 0.48, 0.18)
	mesh.mesh = box
	mesh.material_override = _material(Color(0.95, 0.55, 0.12), true)
	pickup.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.85
	collision.shape = shape
	pickup.add_child(collision)
	pickup.body_entered.connect(_on_fuse_pickup.bind(pickup, pos))
	level_root.add_child(pickup)


func _collect_nearby_items() -> void:
	if state != GameState.PLAYING or player == null:
		return
	var collected_any: bool = false
	for p_node in get_tree().get_nodes_in_group("fuses"):
		if p_node is Area3D and is_instance_valid(p_node):
			var area := p_node as Area3D
			if area.global_position.distance_to(player.global_position) <= 2.8:
				var fp: Vector3 = area.get_meta("fuse_pos", area.global_position)
				_on_fuse_pickup(player, area, fp)
				collected_any = true
	for p_node in get_tree().get_nodes_in_group("pickups"):
		if p_node is Area3D and is_instance_valid(p_node):
			var area := p_node as Area3D
			if area.global_position.distance_to(player.global_position) <= 2.8:
				var is_rare: bool = bool(area.get_meta("is_rare", false))
				_on_pickup(player, area, is_rare)
				collected_any = true
	if not collected_any:
		_show_status("РЯДОМ НЕТ ПРЕДМЕТОВ ДЛЯ ПОДБОРА", 1.5)


func _unstuck_player() -> void:
	if state != GameState.PLAYING or player == null or hiding:
		return
	var safe_pos: Vector3 = _find_clear_player_position(player.global_position)
	if safe_pos == Vector3.INF:
		safe_pos = _cell_world(Vector2i(1, 1)) + Vector3(0, 1.0, 0)
	player.global_position = safe_pos
	player.velocity = Vector3.ZERO
	_show_status("ПОЗИЦИЯ ВЫРОВНЕНА", 1.8)


func _locate_nearest_locker() -> void:
	if state != GameState.PLAYING or player == null:
		return
	var locker: Node3D = _find_nearest_locker(99.0)
	if locker == null:
		_show_status("ШКАФЧИКИ НЕ НАЙДЕНЫ", 1.8)
		return
	var d: float = locker.global_position.distance_to(player.global_position)
	_show_status("БЛИЖАЙШИЙ ШКАФЧИК: %.1f м" % d, 2.5)


func _toggle_quiet_step() -> void:
	if state != GameState.PLAYING:
		return
	quiet_step_mode = not quiet_step_mode
	_show_status("ТИХИЙ ШАГ: %s" % ("ВКЛ" if quiet_step_mode else "ВЫКЛ"), 1.8)


func _trigger_beacon_flash() -> void:
	if state != GameState.PLAYING or battery < 5.0:
		_show_status("НЕДОСТАТОЧНО ЗАРЯДА ДЛЯ МАЯЧКА", 1.6)
		return
	battery = maxf(0.0, battery - 5.0)
	beacon_flash_timer = 1.4
	flashlight_on = true
	_show_status("АВАРИЙНЫЙ МАЯЧОК ВКЛЮЧЁН (-5% БАТАРЕИ)", 2.0)


func _on_fuse_pickup(body: Node3D, pickup: Area3D, f_pos: Vector3) -> void:
	if body != player or not is_instance_valid(pickup):
		return
	fuses += 1
	coins += 12
	fuse_positions.erase(f_pos)
	_add_achievement_progress("fuse_master", 1)
	_add_daily_progress("fuses", 1)
	pickup.queue_free()
	_show_status("ПРЕДОХРАНИТЕЛИ: %d/3 (+12 монет)" % fuses)
	_save_game()


func _spawn_generator(pos: Vector3) -> void:
	var generator := StaticBody3D.new()
	generator.position = pos + Vector3(0, 0.8, 0)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.4, 1.6, 1.0)
	mesh.mesh = box
	mesh.material_override = _mat_hd(Color(0.28, 0.34, 0.28), "metal_plate", 0.6, 0.25)
	generator.add_child(mesh)

	generator_lamp_mat = _material(Color(0.95, 0.15, 0.15), true)
	var lamp := MeshInstance3D.new()
	var lamp_sph := SphereMesh.new()
	lamp_sph.radius = 0.14
	lamp_sph.height = 0.28
	lamp.mesh = lamp_sph
	lamp.position = Vector3(0.0, 0.92, 0.0)
	lamp.material_override = generator_lamp_mat
	generator.add_child(lamp)

	var area := Area3D.new()
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.1
	collision.shape = sphere
	area.add_child(collision)
	area.body_entered.connect(_on_generator_near)
	generator.add_child(area)
	level_root.add_child(generator)


func _spawn_exit(pos: Vector3) -> void:
	var exit_area := Area3D.new()
	exit_area.position = pos + Vector3(0, 1.0, 0)
	var beacon := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.35
	cyl.bottom_radius = 0.35
	cyl.height = 2.4
	beacon.mesh = cyl
	beacon.material_override = _material(Color(0.18, 0.85, 0.42), true)
	exit_area.add_child(beacon)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 2.2, 2.2)
	collision.shape = shape
	exit_area.add_child(collision)
	exit_area.body_entered.connect(_on_exit_near)
	level_root.add_child(exit_area)


func _cell_world(cell: Vector2i) -> Vector3:
	return Vector3((float(cell.x) + 0.5) * TILE_SIZE, 0.0, (float(cell.y) + 0.5) * TILE_SIZE)


func _world_cell(pos: Vector3) -> Vector2i:
	return Vector2i(clampi(int(pos.x / TILE_SIZE), 0, MAP_SIZE - 1), clampi(int(pos.z / TILE_SIZE), 0, MAP_SIZE - 1))


func _get_current_objective() -> Dictionary:
	var target_pos: Vector3 = exit_pos_world
	var label: String = "ВЫХОД"
	if player != null and is_instance_valid(player) and biome == Biome.BUNKER and not generator_active:
		if fuses < 3 and not fuse_positions.is_empty():
			label = "ПРЕДОХРАНИТЕЛЬ"
			var best_d: float = 99999.0
			for fp in fuse_positions:
				var d: float = player.global_position.distance_to(fp)
				if d < best_d:
					best_d = d
					target_pos = fp
		else:
			label = "ГЕНЕРАТОР"
			target_pos = generator_pos
	return {"label": label, "pos": target_pos}


func _scan_objective() -> void:
	if state != GameState.PLAYING or player == null:
		return
	if scan_cooldown > 0.0:
		_show_status("СКАНЕР ПЕРЕЗАРЯЖАЕТСЯ: %.1fс" % scan_cooldown, 1.5)
		return
	scan_cooldown = 5.0

	var obj: Dictionary = _get_current_objective()
	var label: String = str(obj.get("label", "ВЫХОД"))
	var target_pos: Vector3 = obj.get("pos", exit_pos_world)
	var dist: float = player.global_position.distance_to(target_pos)
	var dx: float = target_pos.x - player.global_position.x
	var dz: float = target_pos.z - player.global_position.z
	var side: String = "ВПЕРЕДИ"
	var forward: Vector3 = -player.global_transform.basis.z
	var right: Vector3 = player.global_transform.basis.x
	var to_target: Vector3 = Vector3(dx, 0.0, dz).normalized()
	var fwd_dot: float = forward.dot(to_target)
	var right_dot: float = right.dot(to_target)
	if fwd_dot < -0.35:
		side = "СЗАДИ"
	elif absf(right_dot) > 0.45:
		side = "СПРАВА" if right_dot > 0.0 else "СЛЕВА"

	_show_status("СКАНЕР: %s — %.1f м (%s)" % [label, dist, side], 3.0)


func _quick_heal_or_syringe() -> void:
	if state != GameState.PLAYING:
		return
	if hp < 75.0 and inventory[1] > 0:
		active_slot = 1
		_use_slot(1)
	elif stamina < 65.0 and inventory[0] > 0:
		active_slot = 0
		_use_slot(0)
	elif hp < 95.0 and inventory[1] > 0:
		active_slot = 1
		_use_slot(1)
	else:
		_show_status("НЕТ ПОДХОДЯЩИХ ПРЕДМЕТОВ В СЛОТАХ", 1.8)


func _update_random_events(delta: float) -> void:
	event_timer -= delta
	if event_timer > 0.0:
		return
	event_timer = rng.randf_range(26.0, 38.0)
	var ev: int = rng.randi_range(0, 2)
	match ev:
		0:
			blackout_timer = 4.0
			if camera_shake_enabled:
				camera_shake = maxf(camera_shake, 0.22)
			_show_status("СОБЫТИЕ: ЭЛЕКТРОМАГНИТНЫЙ СБОЙ ФОНАРЯ!", 3.2)
		1:
			for m in monsters:
				if m != null and is_instance_valid(m):
					m.alert = maxf(m.alert, 0.45)
			if camera_shake_enabled:
				camera_shake = maxf(camera_shake, 0.18)
			_show_status("СОБЫТИЕ: СИРЕНА ТРЕВОГИ В СЕКТОРЕ!", 3.2)
		2:
			stamina = 100.0
			battery = minf(100.0, battery + 25.0)
			_show_status("СОБЫТИЕ: ВЫБРОС АДРЕНАЛИНА И ЗАРЯДА!", 3.2)


func _update_player(delta: float) -> void:
	if player == null or head == null or camera == null:
		return
	var keyboard := Vector2(
		float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
		float(Input.is_key_pressed(KEY_W)) - float(Input.is_key_pressed(KEY_S))
	)
	var axis: Vector2 = move_axis if move_axis.length() > 0.08 else keyboard
	if axis.length() > 1.0:
		axis = axis.normalized()
	var sprinting: bool = (sprint_pressed or Input.is_key_pressed(KEY_SHIFT)) and axis.length() > 0.1 and stamina > 0.0 and not quiet_step_mode
	var crouching: bool = crouch_pressed or Input.is_key_pressed(KEY_C) or quiet_step_mode

	var base_head_y: float = 0.38 if crouching else 0.72
	var bob_y: float = sin(world_clock * (13.0 if sprinting else 7.5)) * (0.04 if axis.length() > 0.1 else 0.006)
	var shake_mult: float = camera_shake if camera_shake_enabled else 0.0
	var shake_x: float = rng.randf_range(-1.0, 1.0) * shake_mult * 0.08
	var shake_y: float = rng.randf_range(-1.0, 1.0) * shake_mult * 0.08
	head.position.y = lerpf(head.position.y, base_head_y + bob_y + shake_y, delta * 12.0)
	camera.position.x = lerpf(camera.position.x, shake_x, delta * 14.0)
	camera.fov = lerpf(camera.fov, fov_setting, delta * 10.0)

	var speed: float = 2.2 if crouching else (7.0 if sprinting else 4.2)
	if hiding:
		player.velocity = Vector3.ZERO
	else:
		var forward: Vector3 = -player.global_transform.basis.z
		var right: Vector3 = player.global_transform.basis.x
		var direction: Vector3 = (right * axis.x + forward * axis.y).normalized()
		player.velocity.x = direction.x * speed
		player.velocity.z = direction.z * speed
		player.velocity.y -= 22.0 * delta
		player.move_and_slide()

	if sprinting:
		stamina = maxf(0.0, stamina - 21.0 * delta)
	else:
		var regen_rate: float = 26.0 if (crouching or axis.length() < 0.08) else 19.0
		stamina = minf(100.0, stamina + regen_rate * delta)

	var stealth_lvl: int = int(upgrades.get("stealth", 1))
	var stealth_factor: float = 1.0 - minf(0.45, float(stealth_lvl - 1) * 0.1)
	var raw_noise: float = 0.0 if hiding else (82.0 if sprinting else (7.0 if quiet_step_mode else (10.0 if crouching else 38.0)))
	noise_percent = raw_noise * stealth_factor

	step_timer -= delta
	if axis.length() > 0.1 and step_timer <= 0.0:
		step_timer = 0.34 if sprinting else (0.72 if quiet_step_mode else 0.58)
		_play_step()

	if hiding:
		hide_timer -= delta
		if hide_timer <= 0.0:
			_toggle_hide()


func _update_monsters(delta: float) -> void:
	if player == null:
		return
	var diff_cfg: Dictionary = DIFFICULTY_CONFIG.get(difficulty, DIFFICULTY_CONFIG[Difficulty.NORMAL])
	var atk_cd: float = float(diff_cfg.get("cooldown", 1.85))
	var light_active: bool = flashlight_on and battery > 0.0 and blackout_timer <= 0.0

	for m in monsters:
		if m == null or not is_instance_valid(m):
			continue
		m.anim_clock += delta
		m.stun_timer = maxf(0.0, m.stun_timer - delta)
		m.attack_cooldown = maxf(0.0, m.attack_cooldown - delta)
		m.attack_anim_timer = maxf(0.0, m.attack_anim_timer - delta)
		m.update_spatial_audio(delta, sfx_enabled)

		if m.stun_timer > 0.0:
			m.velocity = Vector3.ZERO
			_animate_humanoid_rig(m.rig, m.anim_clock, 0.0, false, not m.is_guard)
			continue

		var los: bool = _has_line_of_sight(m, player)
		var dist: float = m.global_position.distance_to(player.global_position)

		if dist < 4.8 and los and not hiding and jumpscare_cooldown <= 0.0:
			jumpscare_cooldown = 16.0
			fear_level = 0.85
			if camera_shake_enabled:
				camera_shake = maxf(camera_shake, 0.45)
			scare_burst = 0.45
			_show_status("ВНИМАНИЕ: %s РЯДОМ!" % m.display_name.to_upper(), 2.0)

		if hiding:
			m.alert = maxf(0.0, m.alert - delta * 0.65)
		else:
			var trigger_boost: float = 0.0
			if m.archetype == "fast" and light_active and dist < 15.0:
				trigger_boost = 1.15
			elif m.archetype == "heavy" and noise_percent > 38.0 and dist < m.detect_range:
				trigger_boost = 1.0
			elif dist < m.detect_range and noise_percent > 26.0:
				trigger_boost = 0.75

			if dist < m.detect_range * 0.70 and los:
				trigger_boost = maxf(trigger_boost, 1.55)

			if trigger_boost > 0.0:
				m.alert = minf(1.0, m.alert + delta * trigger_boost)
			else:
				m.alert = maxf(0.0, m.alert - delta * 0.28)

		var current_speed: float = 0.0
		if m.alert > 0.38:
			current_speed = m.chase_speed
			var p: PackedVector2Array = astar.get_point_path(_world_cell(m.global_position), _world_cell(player.global_position))
			var next_pos: Vector3 = player.global_position
			if p.size() > 1:
				next_pos = Vector3(p[1].x, m.global_position.y, p[1].y)
			_move_monster_toward(m, next_pos, delta, m.chase_speed)
		else:
			current_speed = m.patrol_speed
			if m.path.is_empty() or m.path_index >= m.path.size():
				if not free_cells.is_empty():
					var target_cell: Vector2i = free_cells[rng.randi_range(0, free_cells.size() - 1)]
					m.path = astar.get_point_path(_world_cell(m.global_position), target_cell)
					m.path_index = 0
			if not m.path.is_empty() and m.path_index < m.path.size():
				var wp := Vector3(m.path[m.path_index].x, m.global_position.y, m.path[m.path_index].y)
				if m.global_position.distance_to(wp) < 0.75:
					m.path_index += 1
				else:
					_move_monster_toward(m, wp, delta, m.patrol_speed)

		m.step_timer -= delta
		if current_speed > 0.3 and m.step_timer <= 0.0:
			m.step_timer = clampf(1.55 / current_speed, 0.24, 0.75)
			m.step_burst = 0.14

		_animate_humanoid_rig(m.rig, m.anim_clock, current_speed, m.attack_anim_timer > 0.0, not m.is_guard)

		if dist <= m.attack_range and m.attack_cooldown <= 0.0 and not hiding:
			m.attack_cooldown = atk_cd + (0.25 if m.archetype == "heavy" else 0.0)
			m.attack_anim_timer = 0.45
			_damage_player(m.damage, m.global_position)


func _move_monster_toward(m: MonsterUnit, target: Vector3, delta: float, speed: float) -> void:
	var dir: Vector3 = target - m.global_position
	dir.y = 0.0
	if dir.length() > 0.08:
		dir = dir.normalized()
		m.velocity.x = dir.x * speed
		m.velocity.z = dir.z * speed
		m.look_at(Vector3(target.x, m.global_position.y, target.z), Vector3.UP)
	m.velocity.y -= 22.0 * delta
	m.move_and_slide()


func _has_line_of_sight(from_body: Node3D, to_body: Node3D) -> bool:
	var w3d := get_world_3d()
	if w3d == null or w3d.direct_space_state == null:
		return false
	var query := PhysicsRayQueryParameters3D.create(from_body.global_position + Vector3.UP, to_body.global_position + Vector3.UP)
	query.exclude = [from_body]
	var hit: Dictionary = w3d.direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.get("collider") == to_body


func _update_flashlight(delta: float) -> void:
	if flashlight == null:
		return
	if blackout_timer > 0.0:
		flashlight.light_energy = 0.2 if fmod(world_clock * 30.0, 1.0) > 0.5 else 0.0
		return

	var flash_lvl: int = int(upgrades.get("flash", 1))
	var bat_lvl: int = int(upgrades.get("battery", 1))
	var is_idle_saver: bool = smart_light_saver and player != null and player.velocity.length() < 0.2
	if flashlight_on and battery > 0.0:
		var drain_rate: float = (0.55 if is_idle_saver else 1.20) / float(maxi(1, bat_lvl))
		battery = maxf(0.0, battery - delta * drain_rate)
		var base_energy: float = (3.2 if is_idle_saver else 4.2) + float(flash_lvl - 1) * 0.55
		if beacon_flash_timer > 0.0:
			base_energy += 3.5
		var flicker: float = sin(world_clock * 24.0) * (0.08 if battery > 20.0 else 1.1)
		flashlight.light_energy = maxf(0.2, base_energy + flicker)
		flashlight.spot_range = (28.0 + float(flash_lvl - 1) * 3.5) + (8.0 if beacon_flash_timer > 0.0 else 0.0)
	else:
		battery = minf(100.0, battery + delta * 0.35)
		flashlight.light_energy = 0.0
	if battery <= 0.0:
		flashlight_on = false


func _toggle_flashlight() -> void:
	if state == GameState.PLAYING and battery > 0.0:
		flashlight_on = not flashlight_on


func _toggle_hide() -> void:
	if state != GameState.PLAYING or player == null:
		return
	if hiding:
		var exit_pos: Vector3 = _find_clear_player_position(player.global_position + player.global_transform.basis.z * 1.4)
		if exit_pos == Vector3.INF:
			exit_pos = _find_clear_player_position(player.global_position + Vector3(1.5, 0.0, 0.0))
		if exit_pos == Vector3.INF:
			_show_status("НЕТ МЕСТА ДЛЯ ВЫХОДА")
			return
		player.global_position = exit_pos
		hiding = false
		_show_status("ВЫ ВЫШЛИ ИЗ УКРЫТИЯ")
		return

	var closest: Node3D = _find_nearest_locker(2.5)
	if closest != null:
		var hide_pos: Vector3 = closest.global_position + Vector3(0.0, -0.1, 0.0)
		if _is_player_position_clear(hide_pos, closest):
			hiding = true
			hide_timer = 10.0
			player.global_position = hide_pos
			_add_achievement_progress("ghost", 1)
			_add_daily_progress("hide", 1)
			_show_status("ВЫ СПРЯТАЛИСЬ В ШКАФУ")
	else:
		_show_status("РЯДОМ НЕТ ШКАФЧИКА")


func _find_nearest_locker(max_dist: float) -> Node3D:
	if player == null:
		return null
	var closest: Node3D = null
	var best: float = max_dist
	for node in get_tree().get_nodes_in_group("lockers"):
		if node is Node3D:
			var d: float = (node as Node3D).global_position.distance_to(player.global_position)
			if d < best:
				best = d
				closest = node as Node3D
	return closest


func _find_clear_player_position(origin: Vector3) -> Vector3:
	var offsets: Array[Vector3] = [
		Vector3.ZERO, Vector3(1.2, 0.0, 0.0), Vector3(-1.2, 0.0, 0.0),
		Vector3(0.0, 0.0, 1.2), Vector3(0.0, 0.0, -1.2)
	]
	for offset in offsets:
		var candidate: Vector3 = origin + offset
		if _is_player_position_clear(candidate):
			return candidate
	return Vector3.INF


func _is_player_position_clear(pos: Vector3, ignored: Node3D = null) -> bool:
	var w3d := get_world_3d()
	if w3d == null or w3d.direct_space_state == null or player == null:
		return true
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.transform = Transform3D(Basis.IDENTITY, pos)
	query.collision_mask = 1
	query.exclude = [player]
	var hits: Array[Dictionary] = w3d.direct_space_state.intersect_shape(query, 8)
	for hit in hits:
		var collider: Object = hit.get("collider")
		if ignored != null and collider == ignored:
			continue
		return false
	return true


func _use_emp() -> void:
	if state == GameState.PLAYING:
		active_slot = 2
		_use_slot(2)


func _use_slot(index: int) -> void:
	if state != GameState.PLAYING and state != GameState.INVENTORY:
		return
	if index < 0 or index >= inventory.size() or inventory[index] <= 0:
		_show_status("СЛОТ [%s] ПУСТ" % SLOT_SHORT[index], 1.4)
		_refresh_hotbar_visuals()
		return
	match index:
		0:
			inventory[index] -= 1
			stamina = 100.0
			_show_status("ШПРИЦ: СТАМИНА 100%")
		1:
			inventory[index] -= 1
			hp = minf(100.0, hp + 45.0)
			bleeding = false
			_show_status("АПТЕЧКА: +45 HP")
		2:
			inventory[index] -= 1
			_apply_emp_effect()
		3:
			inventory[index] -= 1
			battery = minf(100.0, battery + 60.0)
			_show_status("БАТАРЕЯ: +60% ЗАРЯДА")
		4:
			inventory[index] -= 1
			_throw_flare()
			_show_status("ФЛЭР БРОШЕН")
	_refresh_hotbar_visuals()
	_update_inventory_buttons()
	_save_game()


func _apply_emp_effect() -> void:
	if player == null:
		return
	var affected: bool = false
	for m in monsters:
		if m != null and is_instance_valid(m) and m.global_position.distance_to(player.global_position) < 13.0:
			m.apply_emp(4.5)
			affected = true
	if camera_shake_enabled:
		camera_shake = maxf(camera_shake, 0.3)
	_show_status("EMP: ЦЕЛИ ОГЛУШЕНЫ!" if affected else "EMP: НЕТ ЦЕЛЕЙ В РАДИУСЕ")


func _throw_flare() -> void:
	if player == null or level_root == null:
		return
	var flare := OmniLight3D.new()
	flare.light_color = Color(1.0, 0.28, 0.08)
	flare.light_energy = 2.8
	flare.omni_range = 10.0
	flare.shadow_enabled = false
	var direction: Vector3 = -player.global_transform.basis.z
	flare.position = player.global_position + direction * 2.0 + Vector3(0.0, 0.5, 0.0)
	level_root.add_child(flare)
	var timer := get_tree().create_timer(9.0)
	timer.timeout.connect(flare.queue_free)


func _update_inventory_buttons() -> void:
	if inventory_panel == null or inventory_panel.get_child_count() == 0:
		return
	var box := inventory_panel.get_child(0) as VBoxContainer
	if box == null:
		return
	for i in range(5):
		if i + 1 < box.get_child_count():
			var button := box.get_child(i + 1) as Button
			if button != null:
				button.text = "%d. %s x%d" % [i + 1, SLOT_NAMES[i], inventory[i]]


func _damage_player(amount: float, attacker_pos: Vector3) -> void:
	if invulnerability > 0.0:
		return
	var final_dmg: float = maxf(6.0, amount)
	hp = maxf(0.0, hp - final_dmg)
	invulnerability = 1.65
	blood_alpha = 0.65
	if camera_shake_enabled:
		camera_shake = maxf(camera_shake, 0.55)
	bleeding = rng.randf() < 0.15

	if player != null:
		var push_dir: Vector3 = player.global_position - attacker_pos
		push_dir.y = 0.0
		if push_dir.length() > 0.05:
			var push_target: Vector3 = _find_clear_player_position(player.global_position + push_dir.normalized() * 1.45)
			if push_target != Vector3.INF:
				player.global_position = push_target

	_show_status("УДАР (-%.0f HP)! БЕГИТЕ ИЛИ СПРЯЧЬТЕСЬ" % final_dmg, 2.0)
	if hp <= 0.0:
		_finish(false)


func _on_pickup(body: Node3D, pickup: Area3D, is_rare: bool) -> void:
	if body != player or not is_instance_valid(pickup):
		return
	if is_rare:
		var slot_idx: int = rng.randi_range(0, 4)
		inventory[slot_idx] += 1
		active_slot = slot_idx
		coins += 25
		_show_status("РЕДКИЙ ТАЙНИК: %s + 25 МОНЕТ!" % SLOT_NAMES[slot_idx].to_upper())
	else:
		inventory[3] += 1
		active_slot = 3
		coins += 6
		_show_status("НАЙДЕНА БАТАРЕЯ (+6 МОНЕТ)")
	_refresh_hotbar_visuals()
	pickup.queue_free()
	_save_game()


func _on_generator_near(body: Node3D) -> void:
	if body == player and not generator_active and fuses >= 3:
		generator_active = true
		if generator_lamp_mat != null:
			generator_lamp_mat.albedo_color = Color(0.15, 0.95, 0.35)
			generator_lamp_mat.emission = Color(0.15, 0.95, 0.35)
		_show_status("ГЕНЕРАТОР ЗАПУЩЕН! БЕГИТЕ К ВЫХОДУ!")
	elif body == player and not generator_active:
		_show_status("НУЖНО 3 ПРЕДОХРАНИТЕЛЯ (%d/3)" % fuses)


func _on_exit_near(body: Node3D) -> void:
	if body == player and (generator_active or biome == Biome.DEAD_FOREST):
		_finish(true)


func _finish(won: bool) -> void:
	state = GameState.WON if won else GameState.LOST
	has_active_run = false
	if end_panel != null:
		end_panel.visible = true
	if pause_panel != null:
		pause_panel.visible = false
	if inventory_panel != null:
		inventory_panel.visible = false
	var diff_cfg: Dictionary = DIFFICULTY_CONFIG.get(difficulty, DIFFICULTY_CONFIG[Difficulty.NORMAL])
	var reward: int = int(round(65.0 * float(diff_cfg.get("reward_mul", 1.0))))
	if end_panel != null and end_panel.get_child_count() > 0 and end_panel.get_child(0).get_child_count() > 0:
		var result := end_panel.get_child(0).get_child(0) as Label
		var time_str: String = "%02d:%02d" % [int(run_time) / 60, int(run_time) % 60]
		if result != null:
			if won:
				result.text = "ВЫ СПАСЛИСЬ (+%d МОНЕТ)\nВремя: %s | Щиты: %d/3" % [reward, time_str, fuses]
			else:
				result.text = "ВЫ ПОГИБЛИ\nВремя: %s | Щиты: %d/3" % [time_str, fuses]
	if won:
		coins += reward
		_add_achievement_progress("first_escape", 1)
		_add_achievement_progress("survivor_vet", 1)
		_add_daily_progress("escape", 1)
	_save_game()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _pause_game() -> void:
	if state != GameState.PLAYING:
		return
	state = GameState.PAUSED
	if pause_panel != null:
		pause_panel.visible = true
	_set_gameplay_controls(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _resume_game() -> void:
	if state != GameState.PAUSED and state != GameState.INVENTORY:
		return
	state = GameState.PLAYING
	if pause_panel != null:
		pause_panel.visible = false
	if inventory_panel != null:
		inventory_panel.visible = false
	_set_gameplay_controls(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not is_mobile_device else Input.MOUSE_MODE_VISIBLE


func _open_inventory() -> void:
	if state != GameState.PAUSED and state != GameState.PLAYING:
		return
	state = GameState.INVENTORY
	if pause_panel != null:
		pause_panel.visible = false
	if inventory_panel != null:
		inventory_panel.visible = true
	_update_inventory_buttons()
	_set_gameplay_controls(false)


func _set_gameplay_controls(value: bool) -> void:
	if joystick != null:
		joystick.visible = value and move_touch_id != -1
	if hotbar_container != null:
		hotbar_container.visible = value and show_bottom_hotbar
	if action_hide != null:
		action_hide.visible = value
	if action_flash != null:
		action_flash.visible = value
	if action_emp != null:
		action_emp.visible = value
	if action_scan != null:
		action_scan.visible = value
	if action_pickup != null:
		action_pickup.visible = value
	if action_quick_heal != null:
		action_quick_heal.visible = value
	if action_find_locker != null:
		action_find_locker.visible = value
	if action_quiet != null:
		action_quiet.visible = value
	if action_beacon != null:
		action_beacon.visible = value
	if action_sprint != null:
		action_sprint.visible = value
	if action_crouch != null:
		action_crouch.visible = value
	if action_inv != null:
		action_inv.visible = value
	if action_pause != null:
		action_pause.visible = value


func _return_menu() -> void:
	_clear_level()
	_show_menu()


func _show_status(message: String, duration: float = 2.5) -> void:
	status_message = message
	status_timer = duration
	if status_label != null:
		status_label.text = message


func _update_hud() -> void:
	if player == null:
		return
	if hp_bar != null:
		hp_bar.value = hp
	if stamina_bar != null:
		stamina_bar.value = stamina
	if battery_bar != null:
		battery_bar.value = battery
	if blood_overlay != null:
		blood_overlay.color.a = blood_alpha
	if fear_overlay != null:
		fear_overlay.color.a = fear_level * 0.22

	if compass_label != null:
		compass_label.visible = show_compass
		compass_label.text = "N  %03d°" % posmod(int(rad_to_deg(player.rotation.y)), 360)
	if hint_label != null:
		hint_label.visible = show_hints
	if hotbar_container != null:
		hotbar_container.visible = show_bottom_hotbar
		_refresh_hotbar_visuals()

	var altitude_tag: String = "РУФ" if player.global_position.y > 2.2 else ("ОХРАНА" if biome == Biome.BUNKER else "ЛЕС")
	var diff_name: String = DIFFICULTY_CONFIG.get(difficulty, DIFFICULTY_CONFIG[Difficulty.NORMAL])["name"]
	if timer_label != null:
		timer_label.text = "%02d:%02d  |  %s [%s]  |  МОНЕТЫ: %d" % [
			int(run_time) / 60, int(run_time) % 60, altitude_tag, diff_name, coins
		]

	var obj: Dictionary = _get_current_objective()
	var obj_pos: Vector3 = obj.get("pos", exit_pos_world)
	var gen_state: String = "ВКЛ" if generator_active else ("%d/3" % fuses)
	if target_info_label != null:
		target_info_label.text = "ЦЕЛЬ: %s (%.1f м)  |  ЩИТЫ: %s" % [str(obj.get("label", "ВЫХОД")), player.global_position.distance_to(obj_pos), gen_state]

	var max_alert: float = 0.0
	var nearest_dist: float = 999.0
	for m in monsters:
		if m != null and is_instance_valid(m):
			max_alert = maxf(max_alert, m.alert)
			nearest_dist = minf(nearest_dist, player.global_position.distance_to(m.global_position))

	if threat_label != null:
		if nearest_dist < 16.0:
			threat_label.text = "ДАТЧИК УГРОЗЫ: %.1f м (%d)" % [nearest_dist, monsters.size()]
			threat_label.add_theme_color_override("font_color", Color(1.0, 0.28, 0.28) if nearest_dist < 7.0 else Color(0.98, 0.78, 0.25))
		else:
			threat_label.text = "ДАТЧИК УГРОЗЫ: ЧИСТО (%d)" % monsters.size()
			threat_label.add_theme_color_override("font_color", Color(0.45, 0.85, 0.55))

	if status_label != null:
		if status_timer > 0.0 and not status_message.is_empty():
			status_label.text = status_message
		else:
			status_label.text = "ШУМ %d%%  |  %s  |  %s" % [
				int(noise_percent),
				"ТИХО" if quiet_step_mode else "НОРМ",
				"ТРЕВОГА" if max_alert > 0.38 else "ПОИСК"
			]

	var near_locker: Node3D = _find_nearest_locker(2.5)
	if hint_label != null:
		hint_label.text = "[E] Спрятаться в шкафчике  |  [G] Подобрать" if (near_locker != null and not hiding) else ("[E] Выйти из шкафчика" if hiding else "[G] Подобрать  |  [Z] Шкаф  |  [X] Тихо  |  [V] Маячок")
	if action_hide != null:
		action_hide.text = "ВЫЙТИ" if hiding else "ПРЯТАТЬСЯ"
	if action_scan != null:
		action_scan.text = "%.1fс" % scan_cooldown if scan_cooldown > 0.0 else "СКАНЕР"


# ==================== МАТЕРИАЛЫ, ДОСТИЖЕНИЯ, ДЕЙЛИКИ И СОХРАНЕНИЯ ====================

func _material(color: Color, emission: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if emission:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 2.0
	return material


func _mat_pbr(color: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	return m


func _get_skin_by_id(skin_id: String) -> Dictionary:
	for s in SKINS:
		if s.get("id", "") == skin_id:
			return s
	return SKINS[0]


func _get_daily_text() -> String:
	var desc: String = ""
	match daily_type:
		"fuses":
			desc = "Найти предохранители"
		"escape":
			desc = "Выйти из комплекса"
		"hide":
			desc = "Спрятаться в укрытии"
	return "%s: %d/%d (+%d монет)" % [desc, mini(daily_progress, daily_target), daily_target, daily_reward]


func _add_daily_progress(event_type: String, amount: int = 1) -> void:
	if daily_type != event_type or daily_claimed:
		return
	daily_progress += amount
	if daily_progress >= daily_target and not daily_claimed:
		daily_claimed = true
		coins += daily_reward
	_save_game()


func _add_achievement_progress(ach_id: String, amount: int = 1) -> void:
	if not achievement_progress.has(ach_id):
		return
	achievement_progress[ach_id] = int(achievement_progress[ach_id]) + amount
	for item in ACHIEVEMENTS_DEF:
		if item.get("id", "") == ach_id:
			if int(achievement_progress[ach_id]) >= int(item.get("target", 1)) and not bool(achievement_claimed.get(ach_id, false)):
				achievement_claimed[ach_id] = true
				coins += int(item.get("reward", 0))
	_save_game()


func _refresh_daily_if_needed() -> void:
	var today: String = Time.get_date_string_from_system()
	if daily_day != today:
		daily_day = today
		var types: Array[String] = ["fuses", "escape", "hide"]
		daily_type = types[abs(today.hash()) % types.size()]
		match daily_type:
			"fuses":
				daily_target = 3
				daily_reward = 85
			"escape":
				daily_target = 1
				daily_reward = 110
			"hide":
				daily_target = 3
				daily_reward = 75
		daily_progress = 0
		daily_claimed = false
		_save_game()


func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		coins = int(cfg.get_value("stats", "coins", 150))
		sensitivity = float(cfg.get_value("settings", "sensitivity", 0.0028))
		fov_setting = float(cfg.get_value("settings", "fov", 74.0))
		camera_shake_enabled = bool(cfg.get_value("settings", "shake", true))
		show_compass = bool(cfg.get_value("settings", "compass", true))
		show_hints = bool(cfg.get_value("settings", "hints", true))
		show_bottom_hotbar = bool(cfg.get_value("settings", "hotbar", true))
		smart_light_saver = bool(cfg.get_value("settings", "smart_light", true))
		auto_rotate_preview = bool(cfg.get_value("settings", "auto_rotate", true))
		music_enabled = bool(cfg.get_value("settings", "music_enabled", true))
		sfx_enabled = bool(cfg.get_value("settings", "sfx_enabled", true))

		var loaded_upg: Variant = cfg.get_value("shop", "upgrades", upgrades)
		if loaded_upg is Dictionary:
			upgrades = loaded_upg

		var loaded_inv: Variant = cfg.get_value("items", "inventory", inventory)
		if loaded_inv is Array and loaded_inv.size() >= 5:
			inventory = [
				int(loaded_inv[0]),
				int(loaded_inv[1]),
				int(loaded_inv[2]),
				int(loaded_inv[3]),
				int(loaded_inv[4])
			]

		var loaded_owned: Variant = cfg.get_value("skins", "owned", owned_skins)
		if loaded_owned is Array:
			var arr_s: Array[String] = []
			for item in loaded_owned:
				arr_s.append(str(item))
			if not arr_s.is_empty():
				owned_skins = arr_s

		selected_char_skin = str(cfg.get_value("skins", "char", "roofer_digger"))
		prev_char_skin_before_bunker = str(cfg.get_value("skins", "prev_char", ""))
		selected_guard_skin = str(cfg.get_value("skins", "guard", "guard_patrol"))
		selected_monster_skin = str(cfg.get_value("skins", "monster", "monster_default"))
		has_active_run = bool(cfg.get_value("run", "active", false))
		saved_biome = int(cfg.get_value("run", "biome", 0))
		saved_difficulty = int(cfg.get_value("run", "difficulty", 1))

		var loaded_prog: Variant = cfg.get_value("achievements", "progress", achievement_progress)
		if loaded_prog is Dictionary:
			achievement_progress = loaded_prog

		var loaded_claimed: Variant = cfg.get_value("achievements", "claimed", achievement_claimed)
		if loaded_claimed is Dictionary:
			achievement_claimed = loaded_claimed

		daily_day = str(cfg.get_value("daily", "day", ""))
		daily_type = str(cfg.get_value("daily", "type", "fuses"))
		daily_progress = int(cfg.get_value("daily", "progress", 0))
		daily_target = int(cfg.get_value("daily", "target", 3))
		daily_reward = int(cfg.get_value("daily", "reward", 90))
		daily_claimed = bool(cfg.get_value("daily", "claimed", false))
	_refresh_daily_if_needed()


func _save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("stats", "coins", coins)
	cfg.set_value("settings", "sensitivity", sensitivity)
	cfg.set_value("settings", "fov", fov_setting)
	cfg.set_value("settings", "shake", camera_shake_enabled)
	cfg.set_value("settings", "compass", show_compass)
	cfg.set_value("settings", "hints", show_hints)
	cfg.set_value("settings", "hotbar", show_bottom_hotbar)
	cfg.set_value("settings", "smart_light", smart_light_saver)
	cfg.set_value("settings", "auto_rotate", auto_rotate_preview)
	cfg.set_value("settings", "music_enabled", music_enabled)
	cfg.set_value("settings", "sfx_enabled", sfx_enabled)
	cfg.set_value("shop", "upgrades", upgrades)
	cfg.set_value("items", "inventory", inventory)
	cfg.set_value("skins", "owned", owned_skins)
	cfg.set_value("skins", "char", selected_char_skin)
	cfg.set_value("skins", "prev_char", prev_char_skin_before_bunker)
	cfg.set_value("skins", "guard", selected_guard_skin)
	cfg.set_value("skins", "monster", selected_monster_skin)
	cfg.set_value("run", "active", has_active_run)
	cfg.set_value("run", "biome", saved_biome)
	cfg.set_value("run", "difficulty", saved_difficulty)
	cfg.set_value("achievements", "progress", achievement_progress)
	cfg.set_value("achievements", "claimed", achievement_claimed)
	cfg.set_value("daily", "day", daily_day)
	cfg.set_value("daily", "type", daily_type)
	cfg.set_value("daily", "progress", daily_progress)
	cfg.set_value("daily", "target", daily_target)
	cfg.set_value("daily", "reward", daily_reward)
	cfg.set_value("daily", "claimed", daily_claimed)
	cfg.save(SAVE_PATH)
