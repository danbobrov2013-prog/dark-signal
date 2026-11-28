extends Node3D

enum GameState { MENU, PLAYING, PAUSED, INVENTORY, WON, LOST }
enum Biome { BUNKER, DEAD_FOREST }
enum Difficulty { EASY, NORMAL, NIGHTMARE }
enum Rarity { COMMON, RARE, EPIC, LEGENDARY, DEVELOPER }

const TILE_SIZE: float = 4.0
const MAP_SIZE: int = 15
const ROOF_HEIGHT: float = 4.2
const SAVE_PATH: String = "user://save.cfg"
const GAME_VERSION: String = "1.0"
const SLOT_NAMES: Array[String] = ["Шприц", "Аптечка", "EMP", "Батарея", "Флэр"]
const SLOT_SHORT: Array[String] = ["ШПРИЦ", "АПТЕЧКА", "EMP", "БАТАРЕЯ", "ФЛЭР"]
const VIEW_CONE_COS: float = 0.62

# ---- Подключение готовых моделей .glb/.gltf ----
const EXTERNAL_MODELS: Dictionary = {
	"guard": "",
	"roofer": "",
	"digger": "",
	"monster": ""
}
const EXTERNAL_MODEL_SCALE: Dictionary = {"guard": 1.0, "roofer": 1.0, "digger": 1.0, "monster": 1.0}
const EXTERNAL_MODEL_YAW: Dictionary = {"guard": 0.0, "roofer": 0.0, "digger": 0.0, "monster": 0.0}
const EXTERNAL_ANIM_NAMES: Dictionary = {
	"idle": "idle", "walk": "walk", "run": "run", "attack": "attack",
	"scan": "idle", "freeze": "idle", "stun": "idle", "perch": "idle",
	"stalk": "walk", "retreat": "walk", "leap": "run"
}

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
		"desc": "Тёмный штормовой комплект диггера с респиратором, ручным фонарём и налобным светом.",
		"skin_tone": Color(0.72, 0.52, 0.40),
		"body_color": Color(0.22, 0.25, 0.22),
		"accent_color": Color(0.76, 0.54, 0.16),
		"eye_color": Color(0.32, 0.72, 0.48),
		"hat": "helmet",
		"style": "digger"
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
		"hat": "santa",
		"style": "digger"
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
		"desc": "Ночной патруль охраны: фонарь с лучом, тревожный маячок, детальное лицо, бронежилет, светоотражающие полосы и дубинка.",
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
		"desc": "Тяжёлый охранник комплекса с забралом, наплечниками, лучом фонаря и тревожным маячком.",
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

const ENEMY_SKINS: Dictionary = {
	"roofer": {
		"id": "enemy_roofer",
		"name": "Руфер-Тень",
		"category": "enemy",
		"rarity": Rarity.EPIC,
		"price": 0,
		"desc": "Высотный охотник: ползёт во тьме, прячется от луча, срывается на шум и прыгает.",
		"skin_tone": Color(0.60, 0.46, 0.40),
		"body_color": Color(0.09, 0.10, 0.13),
		"accent_color": Color(0.86, 0.34, 0.08),
		"eye_color": Color(1.0, 0.22, 0.12),
		"hat": "roofer_rig",
		"style": "roofer"
	},
	"digger": {
		"id": "enemy_digger",
		"name": "Диггер-Глубинник",
		"category": "enemy",
		"rarity": Rarity.EPIC,
		"price": 0,
		"desc": "Подземный исследователь: респиратор, налобный и ручной фонарь. Осторожен, боится яркого света.",
		"skin_tone": Color(0.58, 0.45, 0.38),
		"body_color": Color(0.17, 0.16, 0.11),
		"accent_color": Color(0.82, 0.58, 0.14),
		"eye_color": Color(1.0, 0.72, 0.20),
		"hat": "helmet",
		"style": "digger"
	}
}

const NEWS_ITEMS: Array[Dictionary] = [
	{
		"version": "Версия 1.0",
		"date": "29.11.2026",
		"title": "Релиз 1.0: исправил видимость карт и добавил 10 новых функций",
		"body": "Я переработал освещение и туман на всех картах, чтобы локации и объекты всегда читались чётко. Я добавил тактический рывок, пульс-сканер с азимутом, второе дыхание при критическом HP, систему рангов S-C, динамические импульсы среды, индикатор угрозы, быстрый цикл слотов и статистику вылазок."
	},
	{
		"version": "Версия 0.9",
		"date": "28.11.2026",
		"title": "Я собрал модели Охранника, Руфера и Диггера + 3D-меню",
		"body": "Я сделал процедурные 3D-риги с детализацией, фонарями и поведением под лучом света и шум, а также добавил 3D-предпросмотр и примерку скинов в меню."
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
	const ST_PATROL: int = 0
	const ST_SUSPECT: int = 1
	const ST_CHASE: int = 2
	const ST_SEARCH: int = 3
	const ST_RETREAT: int = 4

	var kind: String = "guard"
	var archetype: String = "tall"
	var display_name: String = "Тень"
	var is_guard: bool = false
	var patrol_speed: float = 2.0
	var chase_speed: float = 4.1
	var damage: float = 14.0
	var detect_range: float = 15.0
	var attack_range: float = 1.55

	var alert: float = 0.0
	var ai_state: int = 0
	var last_known: Vector3 = Vector3.ZERO
	var has_last_known: bool = false
	var search_timer: float = 0.0
	var pause_timer: float = 0.0
	var pause_yaw: float = 0.0
	var freeze_timer: float = 0.0
	var freeze_cd: float = 0.0
	var retreat_timer: float = 0.0
	var leap_time: float = 0.0
	var leap_cd: float = 0.0
	var alarm_timer: float = 0.0
	var stuck_timer: float = 0.0
	var last_pos: Vector3 = Vector3.ZERO
	var pose: String = ""
	var lit_by_player: bool = false

	var stun_timer: float = 0.0
	var attack_cooldown: float = 0.0
	var attack_anim_timer: float = 0.0
	var anim_clock: float = 0.0
	var step_timer: float = 0.0

	var path: PackedVector2Array = PackedVector2Array()
	var path_index: int = 0

	var rig: Node3D
	var eye_beacon: OmniLight3D
	var beacon_base: Color = Color(1.0, 0.15, 0.15)
	var lamp: SpotLight3D
	var lens_mat: StandardMaterial3D
	var alarm_mat: StandardMaterial3D
	var lantern_light: OmniLight3D
	var lantern_mat: StandardMaterial3D
	var step_player: AudioStreamPlayer3D
	var step_playback: AudioStreamGeneratorPlayback
	var audio_phase: float = 0.0
	var step_burst: float = 0.0

	func setup(p_archetype: String, p_kind: String, unit_skin: Dictionary, built_rig: Node3D, is_mobile: bool, diff_cfg: Dictionary) -> void:
		archetype = p_archetype
		kind = p_kind
		is_guard = kind == "guard"
		var speed_mul: float = float(diff_cfg.get("speed_mul", 1.0))
		var dmg_mul: float = float(diff_cfg.get("damage_mul", 0.65))
		var det_mul: float = float(diff_cfg.get("detect_mul", 1.0))

		match kind:
			"guard":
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
			"roofer":
				display_name = "Руфер-Тень"
				patrol_speed = 2.3 * speed_mul
				chase_speed = 5.1 * speed_mul
				damage = 12.0 * dmg_mul
				detect_range = 15.0 * det_mul
				attack_range = 1.60
			"digger":
				display_name = "Диггер-Глубинник"
				patrol_speed = 1.5 * speed_mul
				chase_speed = 3.5 * speed_mul
				damage = 18.0 * dmg_mul
				detect_range = 13.0 * det_mul
				attack_range = 1.70
			_:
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

		lamp = rig.get_meta("lamp", null) as SpotLight3D
		lens_mat = rig.get_meta("lens_mat", null) as StandardMaterial3D
		alarm_mat = rig.get_meta("alarm_mat", null) as StandardMaterial3D
		lantern_light = rig.get_meta("lantern_light", null) as OmniLight3D
		lantern_mat = rig.get_meta("lantern_mat", null) as StandardMaterial3D

		if not is_mobile:
			eye_beacon = OmniLight3D.new()
			if kind == "guard":
				beacon_base = Color(0.98, 0.88, 0.62)
				eye_beacon.light_energy = 1.65
				eye_beacon.omni_range = 7.0
				eye_beacon.position = Vector3(0.0, 1.25, -0.45)
			elif kind == "digger":
				beacon_base = Color(1.0, 0.72, 0.25)
				eye_beacon.light_energy = 1.0
				eye_beacon.omni_range = 5.0
				eye_beacon.position = Vector3(0.0, 1.15, -0.4)
			else:
				beacon_base = unit_skin.get("eye_color", Color(1.0, 0.15, 0.15))
				eye_beacon.light_energy = 1.15
				eye_beacon.omni_range = 4.5
				eye_beacon.position = Vector3(0.0, 1.15, -0.35)
			eye_beacon.light_color = beacon_base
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
		ai_state = ST_PATROL
		has_last_known = false
		freeze_timer = 0.0
		retreat_timer = 0.0
		leap_time = 0.0
		path = PackedVector2Array()
		velocity = Vector3.ZERO

	func face_yaw(target_yaw: float, delta: float, speed: float) -> void:
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(speed * delta, 0.0, 1.0))

	func face_point(point: Vector3, delta: float, speed: float) -> void:
		var d: Vector3 = point - global_position
		d.y = 0.0
		if d.length() < 0.05:
			return
		face_yaw(atan2(-d.x, -d.z), delta, speed)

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
var total_runs: int = 0
var total_wins: int = 0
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
var level_sun: DirectionalLight3D
var player: CharacterBody3D
var head: Node3D
var camera: Camera3D
var flashlight: SpotLight3D
var generator_lamp_mat: StandardMaterial3D
var generator_pos: Vector3 = Vector3.ZERO
var exit_pos_world: Vector3 = Vector3.ZERO
var fuse_positions: Array[Vector3] = []
var locker_positions: Array[Vector3] = []
var active_fuses: Array[Node3D] = []
var monsters: Array[MonsterUnit] = []
var astar := AStarGrid2D.new()
var grid: Array[PackedInt32Array] = []
var free_cells: Array[Vector2i] = []
var deck_cell: Vector2i = Vector2i(1, 1)

var hp: float = 100.0
var stamina: float = 100.0
var battery: float = 100.0
var noise_percent: float = 0.0
var run_time: float = 0.0
var status_timer: float = 0.0
var status_message: String = ""
var flashlight_on: bool = true
var beacon_flash_timer: float = 0.0
var dash_timer: float = 0.0
var dash_cooldown: float = 0.0
var pulse_timer: float = 0.0
var second_wind_available: bool = true
var hiding: bool = false
var hide_timer: float = 0.0
var hide_anchor_pos: Vector3 = Vector3.ZERO
var invulnerability: float = 0.0
var bleeding: bool = false
var fuses: int = 0
var generator_active: bool = false
var fear_level: float = 0.0
var jumpscare_cooldown: float = 0.0
var blood_alpha: float = 0.0
var camera_shake: float = 0.0
var event_timer: float = 20.0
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
var action_dash: Button
var action_cycle_slot: Button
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
	viewport_size = get_viewport().get_visible_rect().size
	if viewport_size.x < 10.0:
		viewport_size = Vector2(1280.0, 720.0)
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
	viewport_size = get_viewport().get_visible_rect().size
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
	dash_timer = maxf(0.0, dash_timer - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	pulse_timer = maxf(0.0, pulse_timer - delta)
	blood_alpha = maxf(0.0, blood_alpha - delta * 0.55)
	fear_level = maxf(0.0, fear_level - delta * 0.45)
	camera_shake = maxf(0.0, camera_shake - delta * 2.4)

	if bleeding:
		hp = maxf(0.0, hp - delta * 0.9)
		blood_alpha = maxf(blood_alpha, 0.22 + sin(world_clock * 6.0) * 0.07)

	# Функция 3: Второе дыхание при критическом здоровье
	if second_wind_available and hp > 0.0 and hp <= 20.0:
		second_wind_available = false
		invulnerability = maxf(invulnerability, 2.2)
		stamina = maxf(stamina, 65.0)
		dash_cooldown = 0.0
		_set_status("ВТОРОЕ ДЫХАНИЕ! Адреналин и защита активированы.", 2.8)

	if hp <= 0.0:
		_finish(false)
		return

	_update_random_events(delta)
	_update_player(delta)
	_update_monsters(delta)
	_update_flashlight(delta)
	_update_pulse_markers(delta)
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
				elif state == GameState.PAUSED or state == GameState.INVENTORY:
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
			KEY_SHIFT:
				if state == GameState.PLAYING:
					_trigger_dash()
			KEY_TAB:
				if state == GameState.PLAYING:
					_cycle_active_slot()
			KEY_I:
				if state == GameState.INVENTORY:
					_resume_game()
				elif state == GameState.PLAYING:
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


func _set_status(msg: String, duration: float = 2.6) -> void:
	status_message = msg
	status_timer = duration
	if status_label != null:
		status_label.text = msg


# ==================== СОХРАНЕНИЯ, ЗАДАНИЯ И ДОСТИЖЕНИЯ ====================

func _get_today_key() -> String:
	var dt := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(dt.get("year", 2026)), int(dt.get("month", 11)), int(dt.get("day", 29))]


func _roll_daily_task() -> void:
	daily_day = _get_today_key()
	var pool: Array = [
		{"type": "fuses", "target": 3, "reward": 90},
		{"type": "escapes", "target": 1, "reward": 110},
		{"type": "hides", "target": 4, "reward": 75}
	]
	var pick: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
	daily_type = str(pick.get("type", "fuses"))
	daily_progress = 0
	daily_target = int(pick.get("target", 3))
	daily_reward = int(pick.get("reward", 90))
	daily_claimed = false


func _get_daily_text() -> String:
	var label_txt: String = ""
	match daily_type:
		"fuses":
			label_txt = "Соберите предохранители (%d/%d)" % [mini(daily_progress, daily_target), daily_target]
		"escapes":
			label_txt = "Совершите побег (%d/%d)" % [mini(daily_progress, daily_target), daily_target]
		_:
			label_txt = "Спрячьтесь в укрытии (%d/%d)" % [mini(daily_progress, daily_target), daily_target]
	if daily_claimed:
		label_txt += " [ПОЛУЧЕНО]"
	else:
		label_txt += " (+%d)" % daily_reward
	return label_txt


func _advance_daily(task_kind: String, amount: int = 1) -> void:
	if daily_day != _get_today_key():
		_roll_daily_task()
	if daily_type == task_kind and not daily_claimed:
		daily_progress += amount
		if daily_progress >= daily_target:
			daily_progress = daily_target
			daily_claimed = true
			coins += daily_reward
			_set_status("Задание дня выполнено! +%d монет" % daily_reward, 3.5)
			_refresh_menu_header()


func _add_achievement_progress(ach_id: String, amount: int = 1) -> void:
	var prev: int = int(achievement_progress.get(ach_id, 0))
	var target: int = 1
	var reward: int = 50
	for def in ACHIEVEMENTS_DEF:
		if str(def.get("id", "")) == ach_id:
			target = int(def.get("target", 1))
			reward = int(def.get("reward", 50))
			break
	var next_val: int = prev + amount
	achievement_progress[ach_id] = next_val
	if prev < target and next_val >= target and not bool(achievement_claimed.get(ach_id, false)):
		achievement_claimed[ach_id] = true
		coins += reward
		_set_status("Достижение открыто! +%d монет" % reward, 3.5)
		_refresh_menu_header()


func _save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("player", "coins", coins)
	cfg.set_value("player", "total_runs", total_runs)
	cfg.set_value("player", "total_wins", total_wins)
	cfg.set_value("player", "owned_skins", owned_skins)
	cfg.set_value("player", "selected_char_skin", selected_char_skin)
	cfg.set_value("player", "selected_guard_skin", selected_guard_skin)
	cfg.set_value("player", "selected_monster_skin", selected_monster_skin)
	cfg.set_value("player", "upgrades", upgrades)
	cfg.set_value("player", "inventory", inventory)
	cfg.set_value("run", "has_active_run", has_active_run)
	cfg.set_value("run", "saved_biome", saved_biome)
	cfg.set_value("run", "saved_difficulty", saved_difficulty)
	cfg.set_value("progress", "achievement_progress", achievement_progress)
	cfg.set_value("progress", "achievement_claimed", achievement_claimed)
	cfg.set_value("daily", "day", daily_day)
	cfg.set_value("daily", "type", daily_type)
	cfg.set_value("daily", "progress", daily_progress)
	cfg.set_value("daily", "target", daily_target)
	cfg.set_value("daily", "reward", daily_reward)
	cfg.set_value("daily", "claimed", daily_claimed)
	cfg.set_value("settings", "sensitivity", sensitivity)
	cfg.set_value("settings", "fov_setting", fov_setting)
	cfg.set_value("settings", "camera_shake_enabled", camera_shake_enabled)
	cfg.set_value("settings", "show_compass", show_compass)
	cfg.set_value("settings", "show_hints", show_hints)
	cfg.set_value("settings", "show_bottom_hotbar", show_bottom_hotbar)
	cfg.set_value("settings", "smart_light_saver", smart_light_saver)
	cfg.set_value("settings", "auto_rotate_preview", auto_rotate_preview)
	cfg.set_value("settings", "quiet_step_mode", quiet_step_mode)
	cfg.set_value("settings", "music_enabled", music_enabled)
	cfg.set_value("settings", "sfx_enabled", sfx_enabled)
	cfg.save(SAVE_PATH)


func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		_roll_daily_task()
		return
	coins = int(cfg.get_value("player", "coins", 150))
	total_runs = int(cfg.get_value("player", "total_runs", 0))
	total_wins = int(cfg.get_value("player", "total_wins", 0))
	var loaded_owned: Variant = cfg.get_value("player", "owned_skins", owned_skins)
	if loaded_owned is Array:
		owned_skins.clear()
		for item in loaded_owned:
			owned_skins.append(str(item))
	if not owned_skins.has("roofer_digger"):
		owned_skins.append("roofer_digger")
	if not owned_skins.has("guard_patrol"):
		owned_skins.append("guard_patrol")
	if not owned_skins.has("monster_default"):
		owned_skins.append("monster_default")

	selected_char_skin = str(cfg.get_value("player", "selected_char_skin", "roofer_digger"))
	selected_guard_skin = str(cfg.get_value("player", "selected_guard_skin", "guard_patrol"))
	selected_monster_skin = str(cfg.get_value("player", "selected_monster_skin", "monster_default"))
	upgrades = cfg.get_value("player", "upgrades", upgrades)

	var loaded_inv: Variant = cfg.get_value("player", "inventory", inventory)
	if loaded_inv is Array and loaded_inv.size() >= 5:
		for i in range(5):
			inventory[i] = int(loaded_inv[i])

	has_active_run = bool(cfg.get_value("run", "has_active_run", false))
	saved_biome = int(cfg.get_value("run", "saved_biome", 0))
	saved_difficulty = int(cfg.get_value("run", "saved_difficulty", 1))
	achievement_progress = cfg.get_value("progress", "achievement_progress", achievement_progress)
	achievement_claimed = cfg.get_value("progress", "achievement_claimed", achievement_claimed)

	daily_day = str(cfg.get_value("daily", "day", ""))
	if daily_day != _get_today_key():
		_roll_daily_task()
	else:
		daily_type = str(cfg.get_value("daily", "type", "fuses"))
		daily_progress = int(cfg.get_value("daily", "progress", 0))
		daily_target = int(cfg.get_value("daily", "target", 3))
		daily_reward = int(cfg.get_value("daily", "reward", 90))
		daily_claimed = bool(cfg.get_value("daily", "claimed", false))

	sensitivity = float(cfg.get_value("settings", "sensitivity", 0.0028))
	fov_setting = float(cfg.get_value("settings", "fov_setting", 74.0))
	camera_shake_enabled = bool(cfg.get_value("settings", "camera_shake_enabled", true))
	show_compass = bool(cfg.get_value("settings", "show_compass", true))
	show_hints = bool(cfg.get_value("settings", "show_hints", true))
	show_bottom_hotbar = bool(cfg.get_value("settings", "show_bottom_hotbar", true))
	smart_light_saver = bool(cfg.get_value("settings", "smart_light_saver", true))
	auto_rotate_preview = bool(cfg.get_value("settings", "auto_rotate_preview", true))
	quiet_step_mode = bool(cfg.get_value("settings", "quiet_step_mode", false))
	music_enabled = bool(cfg.get_value("settings", "music_enabled", true))
	sfx_enabled = bool(cfg.get_value("settings", "sfx_enabled", true))


func _get_skin_by_id(skin_id: String) -> Dictionary:
	for s in SKINS:
		if str(s.get("id", "")) == skin_id:
			return s
	for k in ENEMY_SKINS.keys():
		var es: Dictionary = ENEMY_SKINS[k]
		if str(es.get("id", "")) == skin_id:
			return es
	return SKINS[0]


# ==================== СОСТОЯНИЯ ИГРЫ И МЕНЮ ====================

func _show_menu() -> void:
	state = GameState.MENU
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if level_root != null and is_instance_valid(level_root):
		level_root.visible = false
	if menu_world != null:
		menu_world.visible = true
	if menu_layer != null:
		menu_layer.visible = true
	if hud_root != null:
		hud_root.visible = true
	if pause_panel != null:
		pause_panel.visible = false
	if inventory_panel != null:
		inventory_panel.visible = false
	if end_panel != null:
		end_panel.visible = false
	_set_gameplay_hud_visible(false)
	_refresh_menu_header()
	_layout_menu_ui()


func _start_game() -> void:
	_clear_try_on_silent()
	state = GameState.PLAYING
	has_active_run = true
	total_runs += 1
	saved_biome = int(biome)
	saved_difficulty = int(difficulty)
	_save_game()

	if menu_world != null:
		menu_world.visible = false
	if menu_layer != null:
		menu_layer.visible = false
	if pause_panel != null:
		pause_panel.visible = false
	if inventory_panel != null:
		inventory_panel.visible = false
	if end_panel != null:
		end_panel.visible = false

	hp = 100.0
	stamina = 100.0
	battery = 100.0
	noise_percent = 0.0
	run_time = 0.0
	fuses = 0
	generator_active = false
	second_wind_available = true
	dash_timer = 0.0
	dash_cooldown = 0.0
	pulse_timer = 0.0
	hiding = false
	hide_timer = 0.0
	invulnerability = 0.0
	bleeding = false
	fear_level = 0.0
	jumpscare_cooldown = 0.0
	blood_alpha = 0.0
	camera_shake = 0.0
	event_timer = 18.0
	blackout_timer = 0.0
	scan_cooldown = 0.0
	beacon_flash_timer = 0.0
	flashlight_on = true

	_build_level()
	_set_gameplay_hud_visible(true)
	if not is_mobile_device:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_set_status("Найдите 3 предохранителя и активируйте генератор!", 3.5)
	_update_hud()


func _pause_game() -> void:
	if state != GameState.PLAYING:
		return
	state = GameState.PAUSED
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if pause_panel != null:
		pause_panel.visible = true


func _resume_game() -> void:
	if state != GameState.PAUSED and state != GameState.INVENTORY:
		return
	state = GameState.PLAYING
	if pause_panel != null:
		pause_panel.visible = false
	if inventory_panel != null:
		inventory_panel.visible = false
	if not is_mobile_device:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _open_inventory() -> void:
	if state != GameState.PLAYING:
		return
	state = GameState.INVENTORY
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_refresh_inventory_panel()
	if inventory_panel != null:
		inventory_panel.visible = true


func _return_to_menu_from_run() -> void:
	_save_game()
	if level_root != null and is_instance_valid(level_root):
		level_root.queue_free()
		level_root = null
	monsters.clear()
	_show_menu()


func _compute_run_rank(won: bool) -> String:
	if not won:
		return "F"
	var score: float = hp + fuses * 25.0 - run_time * 0.35
	if score >= 150.0:
		return "S"
	elif score >= 115.0:
		return "A"
	elif score >= 80.0:
		return "B"
	return "C"


func _finish(won: bool) -> void:
	state = GameState.WON if won else GameState.LOST
	has_active_run = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var cfg: Dictionary = DIFFICULTY_CONFIG.get(difficulty, DIFFICULTY_CONFIG[Difficulty.NORMAL])
	var mul: float = float(cfg.get("reward_mul", 1.0))
	var rank: String = _compute_run_rank(won)
	var rank_bonus: float = 40.0 if rank == "S" else (25.0 if rank == "A" else (10.0 if rank == "B" else 0.0))
	var earned: int = int(round((120.0 + fuses * 35.0 + rank_bonus) * mul)) if won else int(round((25.0 + fuses * 20.0) * mul))
	coins += earned

	if won:
		total_wins += 1
		_add_achievement_progress("first_escape", 1)
		_add_achievement_progress("survivor_vet", 1)
		_advance_daily("escapes", 1)

	_save_game()
	_refresh_menu_header()

	if end_panel != null:
		end_panel.visible = true
		var title_lbl := end_panel.get_node_or_null("VBox/Title") as Label
		var info_lbl := end_panel.get_node_or_null("VBox/Info") as Label
		if title_lbl != null:
			title_lbl.text = "ВЫХОД ПОДТВЕРЖДЁН [РАНГ %s]" % rank if won else "СИГНАЛ ПОТЕРЯН [РАНГ %s]" % rank
			title_lbl.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55) if won else Color(0.95, 0.25, 0.30))
		if info_lbl != null:
			info_lbl.text = "Время: %.1f сек | Предохранители: %d/3 | Награда: +%d монет (Всего: %d)" % [run_time, fuses, earned, coins]


# ==================== ПОСТРОЕНИЕ 3D-УРОВНЯ (ИСПРАВЛЕНА ВИДИМОСТЬ) ====================

func _build_level() -> void:
	if level_root != null and is_instance_valid(level_root):
		level_root.queue_free()
	monsters.clear()
	fuse_positions.clear()
	locker_positions.clear()
	active_fuses.clear()
	free_cells.clear()

	level_root = Node3D.new()
	level_root.name = "LevelRoot"
	add_child(level_root)

	# Умное окружение: видимый свет + умеренный туман, чтобы ничего не тонуло в сплошной заливке
	level_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.72
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_energy = 0.65
	env.fog_density = 0.022 if biome == Biome.BUNKER else 0.026
	if biome == Biome.BUNKER:
		env.background_color = Color(0.06, 0.08, 0.12)
		env.ambient_light_color = Color(0.45, 0.55, 0.72)
		env.fog_light_color = Color(0.14, 0.19, 0.28)
	else:
		env.background_color = Color(0.05, 0.09, 0.06)
		env.ambient_light_color = Color(0.38, 0.54, 0.42)
		env.fog_light_color = Color(0.12, 0.20, 0.15)
	level_env.environment = env
	level_root.add_child(level_env)

	level_sun = DirectionalLight3D.new()
	level_sun.rotation_degrees = Vector3(-52.0, 28.0, 0.0)
	level_sun.light_energy = 1.35 if biome == Biome.BUNKER else 1.15
	level_sun.light_color = Color(0.84, 0.90, 1.0) if biome == Biome.BUNKER else Color(0.76, 0.92, 0.80)
	level_sun.shadow_enabled = false
	level_root.add_child(level_sun)

	# Генерация сетки 15x15 с гарантированно открытым стартовым пространством и путями
	grid.clear()
	for y in range(MAP_SIZE):
		var row := PackedInt32Array()
		row.resize(MAP_SIZE)
		for x in range(MAP_SIZE):
			if x == 0 or y == 0 or x == MAP_SIZE - 1 or y == MAP_SIZE - 1:
				row[x] = 1
			elif x <= 3 and y <= 3:
				row[x] = 0
			elif x >= MAP_SIZE - 4 and y >= MAP_SIZE - 4:
				row[x] = 0
			elif x % 2 == 0 and y % 2 == 0:
				row[x] = 1 if rng.randf() < 0.65 else 0
			else:
				row[x] = 1 if rng.randf() < 0.14 else 0
		grid.append(row)

	var start_cell := Vector2i(1, 1)
	var floor_mat := _mat_hd(
		Color(0.18, 0.20, 0.25) if biome == Biome.BUNKER else Color(0.14, 0.20, 0.13),
		"metal_plate" if biome == Biome.BUNKER else "cloth",
		0.65,
		0.32 if biome == Biome.BUNKER else 0.06,
		Color(0.28, 0.34, 0.42) if biome == Biome.BUNKER else Color(0.22, 0.30, 0.20)
	)
	var wall_mat := _mat_hd(
		Color(0.26, 0.30, 0.38) if biome == Biome.BUNKER else Color(0.20, 0.26, 0.18),
		"metal_plate" if biome == Biome.BUNKER else "chitin",
		0.58,
		0.38 if biome == Biome.BUNKER else 0.12,
		Color(0.85, 0.55, 0.18) if biome == Biome.BUNKER else Color(0.32, 0.46, 0.28)
	)

	var floor_mi := MeshInstance3D.new()
	var floor_box := BoxMesh.new()
	floor_box.size = Vector3(MAP_SIZE * TILE_SIZE, 0.5, MAP_SIZE * TILE_SIZE)
	floor_mi.mesh = floor_box
	floor_mi.position = Vector3(MAP_SIZE * TILE_SIZE * 0.5, -0.25, MAP_SIZE * TILE_SIZE * 0.5)
	floor_mi.material_override = floor_mat
	level_root.add_child(floor_mi)

	var floor_body := StaticBody3D.new()
	var floor_col := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = floor_box.size
	floor_col.shape = floor_shape
	floor_body.add_child(floor_col)
	floor_body.position = floor_mi.position
	level_root.add_child(floor_body)

	# Навигационные маяки на полу (полосы разметки / столбики), чтобы игрок сразу видел глубину и направление
	var strip_mat := _material(Color(0.92, 0.62, 0.18) if biome == Biome.BUNKER else Color(0.42, 0.78, 0.52), true)
	for k in range(1, 5):
		var marker := MeshInstance3D.new()
		var m_box := BoxMesh.new()
		m_box.size = Vector3(0.25, 0.06, 1.4)
		marker.mesh = m_box
		var wp := _cell_to_world(Vector2i(1, 1 + k), 0.03)
		marker.position = wp
		marker.material_override = strip_mat
		level_root.add_child(marker)

	if biome == Biome.BUNKER:
		deck_cell = Vector2i(3, 3)
		var roof_mi := MeshInstance3D.new()
		var roof_box := BoxMesh.new()
		roof_box.size = Vector3(TILE_SIZE * 4.0, 0.35, TILE_SIZE * 4.0)
		roof_mi.mesh = roof_box
		roof_mi.position = Vector3(TILE_SIZE * 9.0, ROOF_HEIGHT, TILE_SIZE * 9.0)
		roof_mi.material_override = wall_mat
		level_root.add_child(roof_mi)

	for y in range(MAP_SIZE):
		for x in range(MAP_SIZE):
			var w_pos := _cell_to_world(Vector2i(x, y), 0.0)
			if grid[y][x] == 1:
				var h: float = 3.4 if biome == Biome.BUNKER else 3.8
				var wall := MeshInstance3D.new()
				var box := BoxMesh.new()
				box.size = Vector3(TILE_SIZE, h, TILE_SIZE)
				wall.mesh = box
				wall.position = Vector3(w_pos.x, h * 0.5, w_pos.z)
				wall.material_override = wall_mat
				level_root.add_child(wall)

				var sb := StaticBody3D.new()
				var col := CollisionShape3D.new()
				var shp := BoxShape3D.new()
				shp.size = box.size
				col.shape = shp
				sb.add_child(col)
				sb.position = wall.position
				level_root.add_child(sb)
			else:
				if Vector2i(x, y) != start_cell:
					free_cells.append(Vector2i(x, y))

	astar.region = Rect2i(0, 0, MAP_SIZE, MAP_SIZE)
	astar.cell_size = Vector2(TILE_SIZE, TILE_SIZE)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for y in range(MAP_SIZE):
		for x in range(MAP_SIZE):
			if grid[y][x] == 1:
				astar.set_point_solid(Vector2i(x, y), true)

	# Шкафчики (укрытия), 3 предохранителя, генератор и выход
	for i in range(6):
		var c: Vector2i = _pick_free_cell()
		var p: Vector3 = _cell_to_world(c, 0.0)
		locker_positions.append(p)
		var locker := MeshInstance3D.new()
		var l_box := BoxMesh.new()
		l_box.size = Vector3(1.2, 2.2, 1.2)
		locker.mesh = l_box
		locker.position = Vector3(p.x, 1.1, p.z)
		locker.material_override = _mat_hd(Color(0.30, 0.40, 0.52), "metal_plate", 0.42, 0.65)
		level_root.add_child(locker)

	for f_idx in range(3):
		var fc: Vector2i = _pick_free_cell()
		var fp: Vector3 = _cell_to_world(fc, 0.85)
		fuse_positions.append(fp)
		var f_node := Node3D.new()
		f_node.position = fp
		var f_mesh := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.28
		cyl.bottom_radius = 0.28
		cyl.height = 0.8
		f_mesh.mesh = cyl
		f_mesh.material_override = _material(Color(0.25, 0.88, 1.0), true)
		f_node.add_child(f_mesh)
		var f_light := OmniLight3D.new()
		f_light.light_color = Color(0.25, 0.88, 1.0)
		f_light.light_energy = 1.6
		f_light.omni_range = 7.5
		f_light.shadow_enabled = false
		f_node.add_child(f_light)
		level_root.add_child(f_node)
		active_fuses.append(f_node)

	var gen_cell: Vector2i = _pick_free_cell()
	generator_pos = _cell_to_world(gen_cell, 0.0)
	var gen_mesh := MeshInstance3D.new()
	var g_box := BoxMesh.new()
	g_box.size = Vector3(1.7, 1.5, 1.7)
	gen_mesh.mesh = g_box
	gen_mesh.position = Vector3(generator_pos.x, 0.75, generator_pos.z)
	generator_lamp_mat = _material(Color(0.95, 0.55, 0.12), true)
	gen_mesh.material_override = generator_lamp_mat
	var gen_light := OmniLight3D.new()
	gen_light.position = Vector3(generator_pos.x, 2.0, generator_pos.z)
	gen_light.light_color = Color(0.95, 0.55, 0.12)
	gen_light.light_energy = 2.0
	gen_light.omni_range = 9.0
	gen_light.shadow_enabled = false
	level_root.add_child(gen_light)
	level_root.add_child(gen_mesh)

	exit_pos_world = _cell_to_world(Vector2i(MAP_SIZE - 2, MAP_SIZE - 2), 0.0)
	var exit_mesh := MeshInstance3D.new()
	var e_box := BoxMesh.new()
	e_box.size = Vector3(2.3, 2.9, 0.6)
	exit_mesh.mesh = e_box
	exit_mesh.position = Vector3(exit_pos_world.x, 1.45, exit_pos_world.z)
	exit_mesh.material_override = _material(Color(0.20, 0.90, 0.45), true)
	var exit_light := OmniLight3D.new()
	exit_light.position = Vector3(exit_pos_world.x, 2.4, exit_pos_world.z)
	exit_light.light_color = Color(0.20, 0.90, 0.45)
	exit_light.light_energy = 2.2
	exit_light.omni_range = 9.5
	exit_light.shadow_enabled = false
	level_root.add_child(exit_light)
	level_root.add_child(exit_mesh)

	_setup_level_player(start_cell)
	_spawn_level_enemies()


func _cell_to_world(cell: Vector2i, y_offset: float) -> Vector3:
	return Vector3((float(cell.x) + 0.5) * TILE_SIZE, y_offset, (float(cell.y) + 0.5) * TILE_SIZE)


func _world_to_cell(pos: Vector3) -> Vector2i:
	return Vector2i(
		clampi(int(floor(pos.x / TILE_SIZE)), 0, MAP_SIZE - 1),
		clampi(int(floor(pos.z / TILE_SIZE)), 0, MAP_SIZE - 1)
	)


func _pick_free_cell() -> Vector2i:
	if free_cells.is_empty():
		return Vector2i(5, 5)
	var idx: int = rng.randi_range(0, free_cells.size() - 1)
	var c: Vector2i = free_cells[idx]
	free_cells.remove_at(idx)
	return c


func _setup_level_player(start_cell: Vector2i) -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = _cell_to_world(start_cell, 1.05)
	level_root.add_child(player)

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.8
	col.shape = cap
	player.add_child(col)

	head = Node3D.new()
	head.position = Vector3(0.0, 0.65, 0.0)
	player.add_child(head)

	camera = Camera3D.new()
	camera.fov = fov_setting
	camera.near = 0.08
	head.add_child(camera)

	flashlight = SpotLight3D.new()
	flashlight.position = Vector3(0.18, -0.14, -0.1)
	flashlight.spot_range = 24.0 + float(upgrades.get("flash", 1)) * 2.5
	flashlight.spot_angle = 40.0
	flashlight.light_energy = 4.2
	flashlight.light_color = Color(1.0, 0.94, 0.82)
	flashlight.shadow_enabled = false
	camera.add_child(flashlight)


func _spawn_level_enemies() -> void:
	var diff_cfg: Dictionary = DIFFICULTY_CONFIG.get(difficulty, DIFFICULTY_CONFIG[Difficulty.NORMAL])
	if biome == Biome.BUNKER:
		_add_enemy("guard", "tall", _get_skin_by_id(selected_guard_skin), diff_cfg)
		_add_enemy("guard", "heavy", _get_skin_by_id(selected_guard_skin), diff_cfg)
		_add_enemy("roofer", "fast", ENEMY_SKINS["roofer"], diff_cfg)
		_add_enemy("digger", "heavy", ENEMY_SKINS["digger"], diff_cfg)
	else:
		_add_enemy("monster", "tall", _get_skin_by_id(selected_monster_skin), diff_cfg)
		_add_enemy("monster", "fast", _get_skin_by_id(selected_monster_skin), diff_cfg)
		_add_enemy("monster", "heavy", _get_skin_by_id(selected_monster_skin), diff_cfg)


func _add_enemy(p_kind: String, p_arch: String, unit_skin: Dictionary, diff_cfg: Dictionary) -> void:
	var m := MonsterUnit.new()
	var rig: Node3D = _build_humanoid_rig(unit_skin, p_kind, p_arch)
	m.setup(p_arch, p_kind, unit_skin, rig, is_mobile_device, diff_cfg)
	var cell: Vector2i = _pick_free_cell()
	m.global_position = _cell_to_world(cell, 1.05)
	m.last_pos = m.global_position
	level_root.add_child(m)
	monsters.append(m)


# ==================== ЛОГИКА ИГРОКА И ВРАГОВ ====================

func _update_random_events(delta: float) -> void:
	event_timer -= delta
	if event_timer <= 0.0:
		event_timer = rng.randf_range(20.0, 32.0)
		if rng.randf() < 0.5:
			blackout_timer = 4.0
			_set_status("ИМПУЛЬС СРЕДЫ! Кратковременный скачок питания.", 2.8)
		else:
			_alert_nearest_enemies(player.global_position if player != null else Vector3.ZERO, 15.0)
			_set_status("Сигнальный импульс! Патрули насторожились.", 2.8)


func _update_pulse_markers(delta: float) -> void:
	if pulse_timer <= 0.0:
		return
	var s: float = 1.0 + sin(world_clock * 16.0) * 0.25
	for fn in active_fuses:
		if fn != null and is_instance_valid(fn):
			fn.scale = Vector3.ONE * s


func _update_player(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return

	if hiding:
		hide_timer += delta
		player.global_position = player.global_position.lerp(hide_anchor_pos, delta * 12.0)
		noise_percent = 0.0
		stamina = minf(100.0, stamina + delta * 18.0)
		if hide_timer > 0.2 and int(hide_timer) % 4 == 0:
			_add_achievement_progress("ghost", 1)
			_advance_daily("hides", 1)
		return

	var input_vec := Vector2.ZERO
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		input_vec.x += 1.0
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		input_vec.x -= 1.0
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		input_vec.y += 1.0
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		input_vec.y -= 1.0
	if move_axis.length() > 0.05:
		input_vec += move_axis
	if input_vec.length() > 1.0:
		input_vec = input_vec.normalized()

	var want_sprint: bool = (sprint_pressed or Input.is_key_pressed(KEY_SHIFT)) and input_vec.y > 0.1 and stamina > 4.0 and not crouch_pressed
	var want_crouch: bool = crouch_pressed or Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_C)

	var speed: float = 4.6
	if dash_timer > 0.0:
		speed = 11.5
	elif want_crouch:
		speed = 2.2
	elif want_sprint:
		speed = 7.4

	var forward: Vector3 = -player.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right: Vector3 = player.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()

	var wish_dir: Vector3 = (forward * input_vec.y + right * input_vec.x)
	if dash_timer > 0.0 and wish_dir.length() < 0.1:
		wish_dir = forward
	if wish_dir.length() > 1.0:
		wish_dir = wish_dir.normalized()

	player.velocity.x = wish_dir.x * speed
	player.velocity.z = wish_dir.z * speed
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * delta
	else:
		player.velocity.y = 0.0

	player.move_and_slide()

	if want_sprint and wish_dir.length() > 0.1 and dash_timer <= 0.0:
		stamina = maxf(0.0, stamina - delta * 20.0)
	else:
		stamina = minf(100.0, stamina + delta * (15.0 if want_crouch else 12.0))

	var stealth_lv: int = int(upgrades.get("stealth", 1))
	var base_noise: float = wish_dir.length() * (82.0 if want_sprint else (12.0 if want_crouch else 38.0))
	if quiet_step_mode:
		base_noise *= 0.35
	base_noise *= maxf(0.45, 1.0 - (stealth_lv - 1) * 0.10)
	noise_percent = clampf(base_noise, 0.0, 100.0)

	if wish_dir.length() > 0.15:
		step_timer -= delta * (1.5 if want_sprint else (0.75 if want_crouch else 1.0))
		if step_timer <= 0.0:
			step_timer = 0.44
			_play_step()
			if noise_percent > 35.0:
				_alert_nearest_enemies(player.global_position, 9.5 + noise_percent * 0.06)

	if camera != null:
		var shake_offset := Vector3.ZERO
		if camera_shake > 0.01 and camera_shake_enabled:
			shake_offset = Vector3(
				rng.randf_range(-1.0, 1.0) * camera_shake * 0.06,
				rng.randf_range(-1.0, 1.0) * camera_shake * 0.06,
				0.0
			)
		var bob_y: float = sin(world_clock * (13.0 if want_sprint else 7.5)) * 0.035 * wish_dir.length()
		var target_head_y: float = 0.25 if want_crouch else 0.65
		head.position.y = lerpf(head.position.y, target_head_y + bob_y, delta * 12.0)
		camera.position = shake_offset


func _update_monsters(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	var diff_cfg: Dictionary = DIFFICULTY_CONFIG.get(difficulty, DIFFICULTY_CONFIG[Difficulty.NORMAL])
	var cd_base: float = float(diff_cfg.get("cooldown", 1.85))
	var closest_dist: float = 999.0

	for m in monsters:
		if m == null or not is_instance_valid(m):
			continue

		m.anim_clock += delta
		m.attack_cooldown = maxf(0.0, m.attack_cooldown - delta)
		m.attack_anim_timer = maxf(0.0, m.attack_anim_timer - delta)
		m.freeze_cd = maxf(0.0, m.freeze_cd - delta)
		m.leap_cd = maxf(0.0, m.leap_cd - delta)
		m.alarm_timer = maxf(0.0, m.alarm_timer - delta)

		if m.stun_timer > 0.0:
			m.stun_timer = maxf(0.0, m.stun_timer - delta)
			m.velocity = Vector3.ZERO
			m.move_and_slide()
			_animate_humanoid_rig(m.rig, m.anim_clock, 0.0, false, m.kind == "monster", "stun")
			m.update_spatial_audio(delta, sfx_enabled)
			continue

		var to_player: Vector3 = player.global_position - m.global_position
		var dist: float = to_player.length()
		closest_dist = minf(closest_dist, dist)

		var forward_cam: Vector3 = -camera.global_transform.basis.z if camera != null else Vector3.FORWARD
		var dir_from_cam: Vector3 = (m.global_position - camera.global_position).normalized() if camera != null else Vector3.FORWARD
		m.lit_by_player = flashlight_on and battery > 1.0 and dist < 14.0 and forward_cam.dot(dir_from_cam) > 0.78

		var can_see: bool = false
		if not hiding and dist <= m.detect_range:
			var flat_dir: Vector3 = Vector3(to_player.x, 0.0, to_player.z).normalized()
			var m_fwd: Vector3 = -m.global_transform.basis.z
			m_fwd.y = 0.0
			m_fwd = m_fwd.normalized()
			var cone: float = VIEW_CONE_COS if dist > 3.2 else -0.35
			if m_fwd.dot(flat_dir) >= cone:
				can_see = true

		if can_see:
			m.alert = minf(100.0, m.alert + delta * (52.0 + (1.0 - dist / maxf(1.0, m.detect_range)) * 65.0))
			m.last_known = player.global_position
			m.has_last_known = true
			if m.alert >= 55.0 or dist < 4.5:
				m.ai_state = MonsterUnit.ST_CHASE
				if m.is_guard and m.alarm_timer <= 0.0:
					m.alarm_timer = 8.0
					_alert_nearest_enemies(player.global_position, 18.0)
			else:
				m.ai_state = MonsterUnit.ST_SUSPECT
		else:
			m.alert = maxf(0.0, m.alert - delta * 18.0)
			if m.ai_state == MonsterUnit.ST_CHASE:
				m.ai_state = MonsterUnit.ST_SEARCH
				m.search_timer = 5.0

		if m.freeze_timer > 0.0:
			m.freeze_timer = maxf(0.0, m.freeze_timer - delta)
			m.velocity = Vector3.ZERO
			m.move_and_slide()
			_animate_humanoid_rig(m.rig, m.anim_clock, 0.0, false, false, "freeze")
			m.update_spatial_audio(delta, sfx_enabled)
			continue

		if m.retreat_timer > 0.0:
			m.retreat_timer = maxf(0.0, m.retreat_timer - delta)
			var away_dir: Vector3 = (m.global_position - player.global_position)
			away_dir.y = 0.0
			away_dir = away_dir.normalized()
			m.velocity.x = away_dir.x * (m.patrol_speed * 1.1)
			m.velocity.z = away_dir.z * (m.patrol_speed * 1.1)
			m.face_yaw(atan2(away_dir.x, away_dir.z), delta, 8.0)
			m.move_and_slide()
			_animate_humanoid_rig(m.rig, m.anim_clock, m.velocity.length(), false, false, "retreat")
			m.update_spatial_audio(delta, sfx_enabled)
			continue

		if m.kind == "roofer" and m.lit_by_player and m.freeze_cd <= 0.0 and dist < 11.0:
			m.freeze_timer = 1.35
			m.freeze_cd = 4.5
			continue

		if m.kind == "digger" and m.lit_by_player and m.ai_state != MonsterUnit.ST_CHASE and dist < 7.5:
			m.retreat_timer = 1.6
			continue

		if m.kind == "roofer" and m.ai_state == MonsterUnit.ST_CHASE and dist < 5.2 and dist > 2.0 and m.leap_cd <= 0.0:
			m.leap_time = 0.35
			m.leap_cd = 3.8
			m.velocity.y = 5.5

		if m.leap_time > 0.0:
			m.leap_time = maxf(0.0, m.leap_time - delta)

		var goal_pos: Vector3 = m.global_position
		var move_spd: float = m.patrol_speed

		match m.ai_state:
			MonsterUnit.ST_CHASE:
				goal_pos = player.global_position
				move_spd = m.chase_speed * (1.35 if m.leap_time > 0.0 else 1.0)
			MonsterUnit.ST_SUSPECT, MonsterUnit.ST_SEARCH:
				move_spd = m.patrol_speed * 1.18
				if m.has_last_known:
					goal_pos = m.last_known
				if m.ai_state == MonsterUnit.ST_SEARCH:
					m.search_timer -= delta
					if m.search_timer <= 0.0 or m.global_position.distance_to(goal_pos) < 1.3:
						m.ai_state = MonsterUnit.ST_PATROL
						m.has_last_known = false
			_:
				if m.path.is_empty() or m.path_index >= m.path.size():
					_compute_monster_path(m, _cell_to_world(_pick_free_cell(), 1.05))
				if not m.path.is_empty() and m.path_index < m.path.size():
					var p2: Vector2 = m.path[m.path_index]
					goal_pos = Vector3(p2.x, m.global_position.y, p2.y)
					if Vector2(m.global_position.x, m.global_position.z).distance_to(p2) < 1.1:
						m.path_index += 1

		var to_goal: Vector3 = goal_pos - m.global_position
		to_goal.y = 0.0
		if to_goal.length() > 0.25:
			var dir: Vector3 = to_goal.normalized()
			m.velocity.x = dir.x * move_spd
			m.velocity.z = dir.z * move_spd
			m.face_point(goal_pos, delta, 8.5)
		else:
			m.velocity.x = 0.0
			m.velocity.z = 0.0

		if not m.is_on_floor():
			m.velocity.y -= 22.0 * delta
		elif m.leap_time <= 0.0:
			m.velocity.y = 0.0

		m.move_and_slide()

		if m.global_position.distance_to(m.last_pos) < 0.15 and to_goal.length() > 0.5:
			m.stuck_timer += delta
			if m.stuck_timer > 1.4:
				m.stuck_timer = 0.0
				m.path = PackedVector2Array()
		else:
			m.stuck_timer = 0.0
		m.last_pos = m.global_position

		if not hiding and dist <= m.attack_range and m.attack_cooldown <= 0.0 and invulnerability <= 0.0:
			m.attack_cooldown = cd_base
			m.attack_anim_timer = 0.45
			hp = maxf(0.0, hp - m.damage)
			invulnerability = 0.75
			blood_alpha = 0.75
			fear_level = minf(1.0, fear_level + 0.45)
			camera_shake = 0.65
			scare_burst = 0.45
			if rng.randf() < 0.28:
				bleeding = true
			_set_status("Атака: %s (-%.0f HP)" % [m.display_name, m.damage], 2.0)

		var h_spd: float = Vector2(m.velocity.x, m.velocity.z).length()
		var pose_name: String = ""
		if m.attack_anim_timer > 0.0:
			pose_name = "attack"
		elif m.leap_time > 0.0:
			pose_name = "leap"
		elif m.kind == "digger" and m.ai_state == MonsterUnit.ST_SUSPECT:
			pose_name = "stalk"
		elif m.alarm_timer > 5.5:
			pose_name = "scan"

		_animate_humanoid_rig(m.rig, m.anim_clock, h_spd, m.ai_state == MonsterUnit.ST_CHASE, m.kind == "monster", pose_name)

		if h_spd > 0.5:
			m.step_timer -= delta * (h_spd / 2.8)
			if m.step_timer <= 0.0:
				m.step_timer = 0.48
				m.step_burst = 0.14

		if m.alarm_mat != null:
			var pulse: float = 0.5 + 0.5 * sin(world_clock * 14.0)
			m.alarm_mat.emission_energy_multiplier = 4.0 * pulse if m.alarm_timer > 0.0 else 0.4

		m.update_spatial_audio(delta, sfx_enabled)

	if closest_dist < 10.0:
		fear_level = maxf(fear_level, clampf(1.0 - closest_dist / 10.0, 0.0, 0.75))


func _compute_monster_path(m: MonsterUnit, target_world: Vector3) -> void:
	var start_c: Vector2i = _world_to_cell(m.global_position)
	var end_c: Vector2i = _world_to_cell(target_world)
	if astar.is_point_solid(end_c):
		end_c = start_c
	var pts: PackedVector2Array = astar.get_point_path(start_c, end_c)
	m.path.clear()
	for p in pts:
		var wp: Vector3 = _cell_to_world(Vector2i(int(p.x), int(p.y)), 0.0)
		m.path.append(Vector2(wp.x, wp.z))
	m.path_index = 0


func _alert_nearest_enemies(pos: Vector3, radius: float) -> void:
	for m in monsters:
		if m != null and is_instance_valid(m) and m.stun_timer <= 0.0:
			if m.global_position.distance_to(pos) <= radius:
				m.last_known = pos
				m.has_last_known = true
				m.search_timer = 5.5
				if m.ai_state == MonsterUnit.ST_PATROL:
					m.ai_state = MonsterUnit.ST_SUSPECT


# ==================== ФОНАРЬ И ДЕЙСТВИЯ ИГРОКА ====================

func _update_flashlight(delta: float) -> void:
	if flashlight == null:
		return
	var bat_lv: int = int(upgrades.get("battery", 1))
	var drain: float = (1.15 if flashlight_on else -1.8) / (1.0 + (bat_lv - 1) * 0.22)
	if smart_light_saver and flashlight_on and (noise_percent < 5.0 or hiding):
		drain *= 0.55

	if flashlight_on and battery > 0.0:
		battery = maxf(0.0, battery - drain * delta)
		if battery <= 0.0:
			flashlight_on = false
			_set_status("Батарея фонаря разряжена!", 2.2)
	else:
		battery = minf(100.0, battery + absf(drain) * delta * 0.65)

	var active_light: bool = flashlight_on and battery > 0.0 and blackout_timer <= 0.0
	flashlight.visible = active_light
	if active_light and battery < 15.0:
		flashlight.light_energy = 2.0 + sin(world_clock * 28.0) * 1.1
	else:
		flashlight.light_energy = 4.2


func _toggle_flashlight() -> void:
	if state != GameState.PLAYING:
		return
	if not flashlight_on and battery <= 1.0:
		_set_status("Нет заряда батареи!", 1.8)
		return
	flashlight_on = not flashlight_on
	_set_status("Фонарь: ВКЛ" if flashlight_on else "Фонарь: ВЫКЛ", 1.5)


func _toggle_hide() -> void:
	if state != GameState.PLAYING or player == null:
		return
	if hiding:
		hiding = false
		hide_timer = 0.0
		_set_status("Вы вышли из укрытия.", 1.8)
		return

	var best_pos: Vector3 = Vector3.ZERO
	var best_dist: float = 3.8
	for lp in locker_positions:
		var d: float = player.global_position.distance_to(lp)
		if d <= best_dist:
			best_dist = d
			best_pos = lp

	if best_dist <= 3.8:
		hiding = true
		hide_timer = 0.0
		hide_anchor_pos = Vector3(best_pos.x, player.global_position.y, best_pos.z)
		_set_status("Вы спрятались в шкафчике (E — выйти).", 2.2)
	else:
		_set_status("Рядом нет шкафчика.", 1.8)


func _collect_nearby_items() -> void:
	if state != GameState.PLAYING or player == null:
		return

	for i in range(active_fuses.size() - 1, -1, -1):
		var fn: Node3D = active_fuses[i]
		if fn != null and is_instance_valid(fn) and player.global_position.distance_to(fn.global_position) < 3.2:
			fn.queue_free()
			active_fuses.remove_at(i)
			fuses += 1
			_add_achievement_progress("fuse_master", 1)
			_advance_daily("fuses", 1)
			_set_status("Подобран предохранитель (%d/3)!" % fuses, 2.5)
			return

	if not generator_active and player.global_position.distance_to(generator_pos) < 3.5:
		if fuses >= 3:
			generator_active = true
			if generator_lamp_mat != null:
				generator_lamp_mat.albedo_color = Color(0.20, 0.95, 0.45)
				generator_lamp_mat.emission = Color(0.20, 0.95, 0.45)
			_set_status("Генератор запущен! Бегите к зелёному выходу!", 3.5)
		else:
			_set_status("Нужно 3 предохранителя (сейчас %d/3)." % fuses, 2.2)
		return

	if player.global_position.distance_to(exit_pos_world) < 3.5:
		if generator_active:
			_finish(true)
		else:
			_set_status("Сначала запустите генератор!", 2.2)
		return

	_set_status("Рядом нет предметов для взаимодействия.", 1.6)


func _use_emp() -> void:
	if state != GameState.PLAYING or player == null:
		return
	if int(inventory[2]) <= 0:
		_set_status("Нет EMP-импульсов!", 1.8)
		return
	inventory[2] = int(inventory[2]) - 1
	camera_shake = 0.5
	var stunned_count: int = 0
	for m in monsters:
		if m != null and is_instance_valid(m) and player.global_position.distance_to(m.global_position) <= 10.5:
			m.apply_emp(4.5)
			stunned_count += 1
	_set_status("EMP-импульс! Оглушено целей: %d" % stunned_count, 2.4)


func _get_azimuth_label(from_pos: Vector3, to_pos: Vector3) -> String:
	var dx: float = to_pos.x - from_pos.x
	var dz: float = to_pos.z - from_pos.z
	var deg: float = fposmod(rad_to_deg(atan2(dx, -dz)), 360.0)
	var dirs: Array[String] = ["С", "СВ", "В", "ЮВ", "Ю", "ЮЗ", "З", "СЗ"]
	return dirs[int(round(deg / 45.0)) % 8]


func _scan_objective() -> void:
	if state != GameState.PLAYING or player == null or scan_cooldown > 0.0:
		return
	scan_cooldown = 3.5
	pulse_timer = 4.0
	var goal: Vector3 = exit_pos_world if generator_active else (generator_pos if fuses >= 3 else generator_pos)
	var label_name: String = "выхода" if generator_active else "генератора"
	if not generator_active and fuses < 3:
		var nearest_d: float = 999.0
		for fn in active_fuses:
			if fn != null and is_instance_valid(fn):
				var d: float = player.global_position.distance_to(fn.global_position)
				if d < nearest_d:
					nearest_d = d
					goal = fn.global_position
		label_name = "предохранителя"
	var dist: float = player.global_position.distance_to(goal)
	var az: String = _get_azimuth_label(player.global_position, goal)
	_set_status("Пульс: до %s ~%.1f м [%s]" % [label_name, dist, az], 2.8)


func _trigger_dash() -> void:
	if state != GameState.PLAYING or hiding or dash_cooldown > 0.0 or stamina < 22.0:
		return
	stamina = maxf(0.0, stamina - 22.0)
	dash_timer = 0.22
	dash_cooldown = 1.8
	invulnerability = maxf(invulnerability, 0.28)
	_set_status("Рывок!", 1.2)


func _cycle_active_slot() -> void:
	if state != GameState.PLAYING:
		return
	active_slot = (active_slot + 1) % SLOT_NAMES.size()
	_use_slot(active_slot)


func _quick_heal_or_syringe() -> void:
	if state != GameState.PLAYING:
		return
	if int(inventory[0]) > 0:
		_use_slot(0)
	elif int(inventory[1]) > 0:
		_use_slot(1)
	else:
		_set_status("Нет шприцев или аптечек!", 1.8)


func _locate_nearest_locker() -> void:
	if state != GameState.PLAYING or player == null or locker_positions.is_empty():
		return
	var best_d: float = 999.0
	var best_p: Vector3 = locker_positions[0]
	for lp in locker_positions:
		var d: float = player.global_position.distance_to(lp)
		if d < best_d:
			best_d = d
			best_p = lp
	_set_status("Шкафчик в %.1f м [%s]" % [best_d, _get_azimuth_label(player.global_position, best_p)], 2.4)


func _toggle_quiet_step() -> void:
	quiet_step_mode = not quiet_step_mode
	_set_status("Тихий шаг: ВКЛ" if quiet_step_mode else "Тихий шаг: ВЫКЛ", 1.8)


func _trigger_beacon_flash() -> void:
	if state != GameState.PLAYING or player == null:
		return
	beacon_flash_timer = 1.5
	_alert_nearest_enemies(player.global_position, 14.0)
	_set_status("Вспышка маячка! Внимание привлечено.", 2.0)


func _unstuck_player() -> void:
	if state != GameState.PLAYING or player == null:
		return
	hiding = false
	player.global_position = _cell_to_world(Vector2i(1, 1), 1.05)
	_set_status("Позиция игрока сброшена на старт.", 2.0)


func _use_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= inventory.size():
		return
	if int(inventory[slot_idx]) <= 0:
		_set_status("Слот «%s» пуст." % SLOT_NAMES[slot_idx], 1.6)
		return

	match slot_idx:
		0:
			inventory[0] = int(inventory[0]) - 1
			hp = minf(100.0, hp + 28.0)
			stamina = minf(100.0, stamina + 45.0)
			_set_status("Использован шприц (+28 HP, выносливость).", 2.0)
		1:
			inventory[1] = int(inventory[1]) - 1
			hp = minf(100.0, hp + 55.0)
			bleeding = false
			_set_status("Использована аптечка (+55 HP, кровь остановлена).", 2.2)
		2:
			_use_emp()
		3:
			inventory[3] = int(inventory[3]) - 1
			battery = 100.0
			flashlight_on = true
			_set_status("Батарея заряжена до 100%.", 2.0)
		4:
			inventory[4] = int(inventory[4]) - 1
			var flare_pos: Vector3 = player.global_position + (-player.global_transform.basis.z * 5.0) if player != null else Vector3.ZERO
			_alert_nearest_enemies(flare_pos, 16.0)
			_set_status("Флэр брошен! Враги отвлечены.", 2.2)

	_refresh_inventory_panel()


# ==================== HUD, ИНВЕНТАРЬ И ПАУЗА ====================

func _build_hud() -> void:
	hud = CanvasLayer.new()
	hud.name = "HUDLayer"
	add_child(hud)

	hud_root = Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hud_root)

	blood_overlay = ColorRect.new()
	blood_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blood_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blood_overlay.color = Color(0.65, 0.04, 0.06, 0.0)
	hud_root.add_child(blood_overlay)

	fear_overlay = ColorRect.new()
	fear_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fear_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fear_overlay.color = Color(0.05, 0.02, 0.12, 0.0)
	hud_root.add_child(fear_overlay)

	var top_bar := VBoxContainer.new()
	top_bar.position = Vector2(18, 14)
	top_bar.size = Vector2(390, 130)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(top_bar)

	hp_bar = ProgressBar.new()
	hp_bar.max_value = 100.0
	hp_bar.value = 100.0
	hp_bar.custom_minimum_size = Vector2(260, 18)
	top_bar.add_child(hp_bar)

	stamina_bar = ProgressBar.new()
	stamina_bar.max_value = 100.0
	stamina_bar.value = 100.0
	stamina_bar.custom_minimum_size = Vector2(260, 14)
	top_bar.add_child(stamina_bar)

	battery_bar = ProgressBar.new()
	battery_bar.max_value = 100.0
	battery_bar.value = 100.0
	battery_bar.custom_minimum_size = Vector2(260, 14)
	top_bar.add_child(battery_bar)

	target_info_label = Label.new()
	target_info_label.add_theme_font_size_override("font_size", 15)
	top_bar.add_child(target_info_label)

	threat_label = Label.new()
	threat_label.add_theme_font_size_override("font_size", 14)
	top_bar.add_child(threat_label)

	var top_right := VBoxContainer.new()
	top_right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_right.position = Vector2(-300, 14)
	top_right.size = Vector2(280, 90)
	top_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(top_right)

	timer_label = Label.new()
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	timer_label.add_theme_font_size_override("font_size", 16)
	top_right.add_child(timer_label)

	compass_label = Label.new()
	compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	compass_label.add_theme_font_size_override("font_size", 14)
	top_right.add_child(compass_label)

	status_label = Label.new()
	status_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	status_label.position = Vector2(-280, 22)
	status_label.size = Vector2(560, 44)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	hud_root.add_child(status_label)

	hint_label = Label.new()
	hint_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hint_label.position = Vector2(20, -108)
	hint_label.size = Vector2(560, 32)
	hint_label.add_theme_font_size_override("font_size", 13)
	hud_root.add_child(hint_label)

	hotbar_container = HBoxContainer.new()
	hotbar_container.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hotbar_container.position = Vector2(20, -68)
	hotbar_container.add_theme_constant_override("separation", 6)
	hud_root.add_child(hotbar_container)

	hotbar_buttons.clear()
	for i in range(5):
		var sb := _create_menu_button("%s: %d" % [SLOT_SHORT[i], int(inventory[i])], Callable(self, "_use_slot").bind(i))
		sb.custom_minimum_size = Vector2(88, 42)
		hotbar_container.add_child(sb)
		hotbar_buttons.append(sb)

	joystick = Control.new()
	joystick.size = Vector2(144, 144)
	joystick.visible = false
	joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(joystick)

	var joy_bg := ColorRect.new()
	joy_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	joy_bg.color = Color(0.15, 0.18, 0.24, 0.35)
	joy_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick.add_child(joy_bg)

	joystick_knob = ColorRect.new()
	joystick_knob.size = Vector2(44, 44)
	joystick_knob.position = Vector2(50, 50)
	joystick_knob.color = Color(0.90, 0.72, 0.25, 0.85)
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick.add_child(joystick_knob)

	var act_grid := GridContainer.new()
	act_grid.columns = 3
	act_grid.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	act_grid.position = Vector2(-345, -290)
	act_grid.add_theme_constant_override("separation", 6)
	hud_root.add_child(act_grid)

	action_pickup = _create_menu_button("ПОДОБРАТЬ [G]", Callable(self, "_collect_nearby_items"))
	action_hide = _create_menu_button("ШКАФ [E]", Callable(self, "_toggle_hide"))
	action_flash = _create_menu_button("ФОНАРЬ [F]", Callable(self, "_toggle_flashlight"))
	action_emp = _create_menu_button("EMP [Q]", Callable(self, "_use_emp"))
	action_scan = _create_menu_button("СКАНЕР [R]", Callable(self, "_scan_objective"))
	action_quick_heal = _create_menu_button("ЛЕЧИТЬ [H]", Callable(self, "_quick_heal_or_syringe"))
	action_find_locker = _create_menu_button("ШКАФ РЯД [Z]", Callable(self, "_locate_nearest_locker"))
	action_quiet = _create_menu_button("ТИХО [X]", Callable(self, "_toggle_quiet_step"))
	action_beacon = _create_menu_button("МАЯЧОК [V]", Callable(self, "_trigger_beacon_flash"))
	action_dash = _create_menu_button("РЫВОК [SHIFT]", Callable(self, "_trigger_dash"))
	action_cycle_slot = _create_menu_button("СЛОТ [TAB]", Callable(self, "_cycle_active_slot"))
	action_inv = _create_menu_button("ИНВ [I]", Callable(self, "_open_inventory"))
	action_pause = _create_menu_button("ПАУЗА", Callable(self, "_pause_game"))

	for b in [action_pickup, action_hide, action_flash, action_emp, action_scan, action_quick_heal, action_find_locker, action_quiet, action_beacon, action_dash, action_cycle_slot, action_inv, action_pause]:
		b.custom_minimum_size = Vector2(108, 42)
		act_grid.add_child(b)

	_build_pause_panel()
	_build_inventory_panel()
	_build_end_panel()


func _set_gameplay_hud_visible(vis: bool) -> void:
	for n in [hp_bar, stamina_bar, battery_bar, target_info_label, threat_label, timer_label, compass_label, hint_label, hotbar_container]:
		if n != null:
			n.visible = vis
	if hotbar_container != null:
		hotbar_container.visible = vis and show_bottom_hotbar
	if hint_label != null:
		hint_label.visible = vis and show_hints
	for b in [action_pickup, action_hide, action_flash, action_emp, action_scan, action_quick_heal, action_find_locker, action_quiet, action_beacon, action_dash, action_cycle_slot, action_inv, action_pause]:
		if b != null:
			b.visible = vis


func _update_hud() -> void:
	if hp_bar != null:
		hp_bar.value = hp
	if stamina_bar != null:
		stamina_bar.value = stamina
	if battery_bar != null:
		battery_bar.value = battery

	if blood_overlay != null:
		blood_overlay.color.a = blood_alpha * 0.45
	if fear_overlay != null:
		fear_overlay.color.a = fear_level * 0.25

	if status_label != null:
		status_label.visible = status_timer > 0.0 and not status_message.is_empty()

	if target_info_label != null:
		target_info_label.text = "Предохранители: %d/3 | Генератор: %s" % [fuses, "ВКЛ" if generator_active else "ВЫКЛ"]

	if threat_label != null:
		var alert_max: float = 0.0
		var nearest_m: float = 999.0
		for m in monsters:
			if m != null and is_instance_valid(m):
				alert_max = maxf(alert_max, m.alert)
				if player != null:
					nearest_m = minf(nearest_m, player.global_position.distance_to(m.global_position))
		var threat_txt: String = "%.0f м" % nearest_m if nearest_m < 900.0 else "—"
		threat_label.text = "Шум: %.0f%% | Тревога: %.0f%% | Угроза: %s" % [noise_percent, alert_max, threat_txt]

	if timer_label != null:
		timer_label.text = "Время: %.1fс | Монеты: %d" % [run_time, coins]

	if compass_label != null:
		compass_label.visible = show_compass
		if show_compass and player != null:
			var goal: Vector3 = exit_pos_world if generator_active else (generator_pos if fuses >= 3 else (fuse_positions[0] if not fuse_positions.is_empty() else generator_pos))
			var d_goal: float = player.global_position.distance_to(goal)
			compass_label.text = "Цель: %.0f м [%s]" % [d_goal, _get_azimuth_label(player.global_position, goal)]

	if hint_label != null:
		hint_label.visible = show_hints
		hint_label.text = "WASD/свайп — движение | Shift — рывок | G — подобрать | E — шкаф | R — пульс"

	if hotbar_container != null:
		hotbar_container.visible = show_bottom_hotbar
		for i in range(mini(hotbar_buttons.size(), inventory.size())):
			var prefix: String = "▶ " if i == active_slot else ""
			hotbar_buttons[i].text = "%s%s: %d" % [prefix, SLOT_SHORT[i], int(inventory[i])]


func _build_pause_panel() -> void:
	pause_panel = PanelContainer.new()
	pause_panel.visible = false
	pause_panel.position = Vector2(440, 180)
	pause_panel.size = Vector2(400, 320)
	_style_panel(pause_panel, Color(0.05, 0.06, 0.09, 0.96), Color(0.85, 0.25, 0.30, 0.9))
	hud_root.add_child(pause_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	pause_panel.add_child(vb)

	var lbl := Label.new()
	lbl.text = "ПАУЗА"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 24)
	vb.add_child(lbl)

	vb.add_child(_create_menu_button("ПРОДОЛЖИТЬ", Callable(self, "_resume_game")))
	vb.add_child(_create_menu_button("ПЕРЕЗАПУСТИТЬ ВЫЛАЗКУ", Callable(self, "_start_game")))
	vb.add_child(_create_menu_button("ВЫЙТИ В МЕНЮ", Callable(self, "_return_to_menu_from_run")))


func _build_inventory_panel() -> void:
	inventory_panel = PanelContainer.new()
	inventory_panel.visible = false
	inventory_panel.position = Vector2(390, 140)
	inventory_panel.size = Vector2(500, 420)
	_style_panel(inventory_panel, Color(0.05, 0.06, 0.09, 0.96), Color(0.35, 0.65, 0.95, 0.9))
	hud_root.add_child(inventory_panel)

	var vb := VBoxContainer.new()
	vb.name = "InvBox"
	vb.add_theme_constant_override("separation", 8)
	inventory_panel.add_child(vb)


func _refresh_inventory_panel() -> void:
	if inventory_panel == null:
		return
	var vb := inventory_panel.get_node_or_null("InvBox") as VBoxContainer
	if vb == null:
		return
	for c in vb.get_children():
		c.queue_free()

	var title := Label.new()
	title.text = "ИНВЕНТАРЬ И СНАРЯЖЕНИЕ"
	title.add_theme_font_size_override("font_size", 20)
	vb.add_child(title)

	for i in range(SLOT_NAMES.size()):
		var row := HBoxContainer.new()
		vb.add_child(row)
		var l := Label.new()
		l.text = "%d. %s — %d шт." % [i + 1, SLOT_NAMES[i], int(inventory[i])]
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var use_b := _create_menu_button("ИСПОЛЬЗОВАТЬ", Callable(self, "_use_slot").bind(i))
		use_b.disabled = int(inventory[i]) <= 0
		row.add_child(use_b)

	vb.add_child(_create_menu_button("ЗАКРЫТЬ [I]", Callable(self, "_resume_game")))


func _build_end_panel() -> void:
	end_panel = PanelContainer.new()
	end_panel.visible = false
	end_panel.position = Vector2(360, 180)
	end_panel.size = Vector2(560, 320)
	_style_panel(end_panel, Color(0.05, 0.06, 0.09, 0.97), Color(0.92, 0.72, 0.20, 0.95))
	hud_root.add_child(end_panel)

	var vb := VBoxContainer.new()
	vb.name = "VBox"
	vb.add_theme_constant_override("separation", 12)
	end_panel.add_child(vb)

	var t := Label.new()
	t.name = "Title"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 26)
	vb.add_child(t)

	var info := Label.new()
	info.name = "Info"
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override("font_size", 16)
	vb.add_child(info)

	vb.add_child(_create_menu_button("ИГРАТЬ СНОВА", Callable(self, "_start_game")))
	vb.add_child(_create_menu_button("В ГЛАВНОЕ МЕНЮ", Callable(self, "_return_to_menu_from_run")))


# ==================== 3D-МЕНЮ, ОСМОТР ПЕРСОНАЖЕЙ И ВКЛАДКИ ====================

func _build_menu_3d() -> void:
	menu_world = Node3D.new()
	menu_world.name = "Menu3DScene"
	add_child(menu_world)

	menu_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.04, 0.05, 0.07)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.52, 0.65)
	env.ambient_light_energy = 0.65
	env.fog_enabled = true
	env.fog_light_color = Color(0.10, 0.14, 0.20)
	env.fog_density = 0.035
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
	var floor_mat := _mat_hd(Color(0.14, 0.16, 0.20), "metal_plate", 0.60, 0.28)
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
	menu_light.light_energy = 1.85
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
		env.background_color = Color(0.04, 0.05, 0.07)
		env.fog_light_color = Color(0.11, 0.15, 0.21)
		if menu_light != null:
			menu_light.light_color = Color(0.84, 0.90, 0.98)
	else:
		env.background_color = Color(0.04, 0.06, 0.04)
		env.fog_light_color = Color(0.13, 0.19, 0.13)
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
	var arch: String = "tall"
	if role == "roofer":
		arch = "fast"
	elif role == "digger":
		arch = "heavy"
	preview_rig = _build_humanoid_rig(skin, role, arch)
	preview_rig.scale = Vector3(0.86, 0.86, 0.86)
	preview_anchor.add_child(preview_rig)

	var pop := preview_rig.create_tween()
	pop.set_trans(Tween.TRANS_BACK)
	pop.set_ease(Tween.EASE_OUT)
	pop.tween_property(preview_rig, "scale", Vector3.ONE, 0.26)

	if showcase_toggle_btn != null:
		match showcase_role:
			"character":
				showcase_toggle_btn.text = "3D-МОДЕЛЬ: ИГРОК (РУФЕР/ДИГГЕР)"
			"guard":
				showcase_toggle_btn.text = "3D-МОДЕЛЬ: ОХРАННИК"
			"roofer":
				showcase_toggle_btn.text = "3D-МОДЕЛЬ: РУФЕР-ТЕНЬ"
			"digger":
				showcase_toggle_btn.text = "3D-МОДЕЛЬ: ДИГГЕР-ГЛУБИННИК"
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
		var prev_pose: String = ""
		if showcase_role == "guard" or showcase_role == "digger":
			prev_pose = "scan"
		elif showcase_role == "roofer":
			prev_pose = "perch"
		_animate_humanoid_rig(preview_rig, world_clock, 0.0, false, showcase_role == "monster", prev_pose)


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
			_rebuild_preview_model(ENEMY_SKINS["roofer"], "roofer")
		"roofer":
			_rebuild_preview_model(ENEMY_SKINS["digger"], "digger")
		"digger":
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
	ver.text = "DARK CAST: ОХРАННИК • РУФЕР • ДИГГЕР  •  v" + GAME_VERSION
	ver.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ver.add_theme_font_size_override("font_size", 11)
	ver.add_theme_color_override("font_color", Color(0.65, 0.70, 0.78))
	left_box.add_child(ver)

	coins_header = Label.new()
	coins_header.text = "МОНЕТЫ: %d  |  ПОБЕД: %d/%d" % [coins, total_wins, total_runs]
	coins_header.add_theme_font_size_override("font_size", 14)
	coins_header.add_theme_color_override("font_color", Color(0.98, 0.78, 0.22))
	left_box.add_child(coins_header)

	daily_banner = Label.new()
	daily_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	daily_banner.add_theme_font_size_override("font_size", 12)
	daily_banner.add_theme_color_override("font_color", Color(0.55, 0.88, 0.65))
	left_box.add_child(daily_banner)

	showcase_toggle_btn = _create_menu_button("3D-МОДЕЛЬ: ИГРОК (РУФЕР/ДИГГЕР)", Callable(self, "_on_toggle_showcase_clicked"))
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
	_save_game()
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
		("✓ " if biome == Biome.BUNKER else "") + "БУНКЕР + РУФ (охрана, руфер, диггер + 3 щита)",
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
	info_lbl.text = "Управление: WASD / джойстик, Shift рывок, 1–5 хотбар, E шкафчик, F фонарь, G подобрать, Q EMP, R пульс, Z шкаф рядом, X тихий шаг, V маячок, K анти-застревание."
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
	hint.text = "Выберите вкладку ЛЮДИ, ОХРАННИКИ или МОНСТРЫ для осмотра и примерки в 3D."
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
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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


func _reset_default_settings() -> void:
	sensitivity = 0.0028
	fov_setting = 74.0
	camera_shake_enabled = true
	show_compass = true
	show_hints = true
	show_bottom_hotbar = true
	smart_light_saver = true
	auto_rotate_preview = true
	quiet_step_mode = false
	music_enabled = true
	sfx_enabled = true
	if camera != null:
		camera.fov = fov_setting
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
	tab_list.add_child(_create_menu_button("СБРОСИТЬ НАСТРОЙКИ", Callable(self, "_reset_default_settings")))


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
		coins_header.text = "МОНЕТЫ: %d  |  ПОБЕД: %d/%d" % [coins, total_wins, total_runs]
	if daily_banner != null:
		daily_banner.text = "ЗАДАНИЕ ДНЯ: " + _get_daily_text()
	if continue_btn != null:
		continue_btn.disabled = not has_active_run
		continue_btn.text = "2. ПРОДОЛЖИТЬ" if has_active_run else "2. ПРОДОЛЖИТЬ (НЕТ)"


# ==================== МАТЕРИАЛЫ И ПРОЦЕДУРНЫЕ HD-ТЕКСТУРЫ ====================

func _material(col: Color, emissive: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.55
	if emissive:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 2.0
	return m


func _mat_pbr(col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m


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


# ==================== 3D-РИГИ И АНИМАЦИЯ ====================

func _animate_humanoid_rig(rig: Node3D, t: float, move_speed: float, is_chasing: bool, is_monster: bool, pose_name: String) -> void:
	if rig == null or not is_instance_valid(rig):
		return

	if rig.has_meta("external") and bool(rig.get_meta("external")):
		var ext_anim := rig.get_meta("ext_anim", null) as AnimationPlayer
		if ext_anim != null:
			var state_key: String = pose_name if not pose_name.is_empty() else ("run" if move_speed > 3.2 else ("walk" if move_speed > 0.25 else "idle"))
			var clip_name: String = str(EXTERNAL_ANIM_NAMES.get(state_key, "idle"))
			if ext_anim.has_animation(clip_name) and ext_anim.current_animation != clip_name:
				ext_anim.play(clip_name)
		return

	var pelvis := rig.get_node_or_null("Pelvis") as Node3D
	var torso := pelvis.get_node_or_null("Torso") as Node3D if pelvis != null else null
	var chest := torso.get_node_or_null("Chest") as Node3D if torso != null else null
	var neck := chest.get_node_or_null("Neck") as Node3D if chest != null else null
	var head := neck.get_node_or_null("Head") as Node3D if neck != null else null
	var l_arm := chest.get_node_or_null("LeftArm") as Node3D if chest != null else null
	var r_arm := chest.get_node_or_null("RightArm") as Node3D if chest != null else null
	var l_leg := pelvis.get_node_or_null("LeftLeg") as Node3D if pelvis != null else null
	var r_leg := pelvis.get_node_or_null("RightLeg") as Node3D if pelvis != null else null

	var base_hunch: float = float(rig.get_meta("hunch", 0.0))
	var stride_freq: float = (10.5 if is_chasing else 6.8) if move_speed > 0.25 else 1.8
	var swing: float = clampf(move_speed / 4.2, 0.0, 1.25) * (0.68 if not is_monster else 0.85)
	var phase: float = t * stride_freq

	if pelvis != null:
		pelvis.position.y = 0.92 + (absf(sin(phase)) * 0.055 * swing if move_speed > 0.25 else sin(t * 2.0) * 0.015)

	if torso != null:
		var extra_lean: float = -0.18 if is_chasing else 0.0
		torso.rotation.x = base_hunch + extra_lean + sin(phase * 2.0) * 0.03 * swing
		torso.rotation.y = sin(phase) * 0.08 * swing

	if head != null:
		if pose_name == "scan":
			head.rotation.y = sin(t * 2.6) * 0.55
		else:
			head.rotation.y = -sin(phase) * 0.06 * swing
		head.rotation.x = sin(t * 1.9) * 0.06

	if l_leg != null and r_leg != null:
		l_leg.rotation.x = sin(phase) * swing
		r_leg.rotation.x = -sin(phase) * swing
		var l_knee := l_leg.get_node_or_null("LeftShin") as Node3D
		var r_knee := r_leg.get_node_or_null("RightShin") as Node3D
		if l_knee != null:
			l_knee.rotation.x = maxf(0.0, -cos(phase)) * 0.65 * swing
		if r_knee != null:
			r_knee.rotation.x = maxf(0.0, cos(phase)) * 0.65 * swing

	if l_arm != null and r_arm != null:
		if pose_name == "attack":
			r_arm.rotation.x = -1.35 + sin(t * 22.0) * 0.45
			l_arm.rotation.x = -0.75
		elif pose_name == "freeze":
			l_arm.rotation.x = -0.55
			r_arm.rotation.x = -0.55
		else:
			l_arm.rotation.x = -cos(phase) * swing * 0.72
			r_arm.rotation.x = cos(phase) * swing * 0.72 - (0.35 if str(rig.get_meta("style", "")) == "guard" else 0.0)


func _resolve_rig_style(skin: Dictionary, role: String) -> String:
	match role:
		"monster":
			return "monster"
		"guard":
			return "guard"
		"roofer":
			return "roofer"
		"digger":
			return "digger"
	var explicit_style: String = str(skin.get("style", ""))
	if explicit_style != "":
		return explicit_style
	if str(skin.get("hat", "")) == "helmet":
		return "digger"
	return "roofer"


func _build_humanoid_rig(skin: Dictionary, role: String, archetype: String) -> Node3D:
	var style: String = _resolve_rig_style(skin, role)
	var external: Node3D = _try_external_rig(style)
	if external != null:
		return external

	var root := Node3D.new()
	root.name = "VisualRig"
	root.set_meta("style", style)

	var is_monster: bool = style == "monster"
	var is_guard: bool = style == "guard"
	var is_digger: bool = style == "digger"
	var is_roofer: bool = style == "roofer" or is_digger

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
	var width_mul: float = 1.0
	var arm_len_mul: float = 1.0
	var hunch: float = 0.0
	match style:
		"guard":
			width_mul = 1.08
			scale_h = 1.04
			hunch = -0.02
		"roofer":
			width_mul = 0.90
			scale_h = 1.06
			arm_len_mul = 1.12
			hunch = -0.16
		"digger":
			width_mul = 1.16
			scale_h = 0.96
			arm_len_mul = 1.02
			hunch = -0.24

	if is_monster:
		match archetype:
			"tall":
				scale_h = 1.24
				width_mul = 0.84
				arm_len_mul = 1.34
				hunch = -0.22
			"fast":
				scale_h = 0.98
				width_mul = 0.92
				arm_len_mul = 1.18
				hunch = -0.40
			"heavy":
				scale_h = 1.15
				width_mul = 1.45
				arm_len_mul = 1.12
				hunch = -0.24
	root.set_meta("hunch", hunch)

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

	var waist_w: float = (0.285 if style == "roofer" else 0.315) * width_mul
	_add_rig_part(torso, "Waist", Vector3(waist_w, 0.13 * scale_h, 0.205 * width_mul), Vector3(0.0, 0.065 * scale_h, 0.0), cloth_mat if not is_monster else skin_mat)
	_add_rig_part(torso, "Abdomen", Vector3(0.345 * width_mul, 0.16 * scale_h, 0.225 * width_mul), Vector3(0.0, 0.20 * scale_h, 0.0), cloth_mat if not is_monster else skin_mat)
	if not is_monster:
		_add_rig_part(torso, "WaistLineL", Vector3(0.032, 0.12 * scale_h, 0.16 * width_mul), Vector3(-waist_w * 0.52, 0.065 * scale_h, 0.0), shadow_skin_mat if style == "roofer" else joint_mat)
		_add_rig_part(torso, "WaistLineR", Vector3(0.032, 0.12 * scale_h, 0.16 * width_mul), Vector3(waist_w * 0.52, 0.065 * scale_h, 0.0), shadow_skin_mat if style == "roofer" else joint_mat)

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
		forearm.rotation.x = 0.24 if is_monster else (0.28 if is_guard else 0.14)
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
				claw.rotation.x = -0.24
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
		_add_rig_part(foot, side_name + "Instep", Vector3(0.118 * width_mul, 0.042, 0.125), Vector3(0.0, -0.012, -0.075), accent_mat if style == "roofer" else joint_mat)

	_add_role_gear(root, style, skin)
	return root


func _add_role_gear(root: Node3D, style: String, skin: Dictionary) -> void:
	var pelvis := root.get_node_or_null("Pelvis") as Node3D
	var chest := root.get_node_or_null("Pelvis/Torso/Chest") as Node3D
	var head_node := root.get_node_or_null("Pelvis/Torso/Chest/Neck/Head") as Node3D
	var r_hand := root.get_node_or_null("Pelvis/Torso/Chest/RightArm/RightForearm/RightHand") as Node3D
	var l_hand := root.get_node_or_null("Pelvis/Torso/Chest/LeftArm/LeftForearm/LeftHand") as Node3D
	if pelvis == null or chest == null or head_node == null or r_hand == null or l_hand == null:
		return

	var accent: Color = skin.get("accent_color", Color(0.92, 0.48, 0.12))
	var body: Color = skin.get("body_color", Color(0.16, 0.22, 0.28))
	var eye_col: Color = skin.get("eye_color", Color(1.0, 0.72, 0.24))
	var metal_mat := _mat_hd(Color(0.68, 0.72, 0.78), "metal_plate", 0.25, 0.88)
	var dark_mat := _mat_hd(body.darkened(0.35), "cloth", 0.85, 0.1)
	var accent_mat := _mat_hd(accent, "cloth", 0.5, 0.3)

	if style == "guard":
		var lens_node := r_hand.get_node_or_null("GuardTorchLens") as MeshInstance3D
		if lens_node != null and lens_node.material_override is StandardMaterial3D:
			root.set_meta("lens_mat", lens_node.material_override)
		var siren_mat := _material(Color(1.0, 0.12, 0.10), true)
		siren_mat.emission_energy_multiplier = 0.4
		_add_rig_sphere(chest, "ShoulderSiren", 0.042, Vector3(-0.32, 0.40, 0.0), siren_mat)
		root.set_meta("alarm_mat", siren_mat)
		_add_rig_part(head_node, "ChinStrap", Vector3(0.158, 0.012, 0.012), Vector3(0.0, 0.07, -0.11), dark_mat)
		_add_rig_part(l_hand, "Baton", Vector3(0.03, 0.34, 0.03), Vector3(0.0, -0.10, -0.03), dark_mat)
		_attach_beam(r_hand, Vector3(0.0, -0.07, -0.215), 9.0, 2.0, Color(1.0, 0.86, 0.5), root, 3.2)
	elif style == "roofer":
		_add_rig_part(head_node, "Balaclava", Vector3(0.13, 0.075, 0.03), Vector3(0.0, 0.082, -0.143), dark_mat)
		_add_rig_part(l_hand, "AxeShaft", Vector3(0.026, 0.46, 0.026), Vector3(0.0, -0.12, -0.05), metal_mat)
		_add_rig_part(l_hand, "AxeHead", Vector3(0.026, 0.05, 0.17), Vector3(0.0, 0.10, -0.09), metal_mat)
		var rope := _add_rig_part(chest, "RopeBandolier", Vector3(0.06, 0.52, 0.34), Vector3(0.0, 0.17, 0.0), accent_mat)
		rope.rotation.z = 0.7
		_add_rig_part(pelvis, "GrappleHook", Vector3(0.05, 0.22, 0.05), Vector3(0.12, 0.26, 0.24), metal_mat)
		_attach_beam(head_node, Vector3(0.0, 0.24, -0.17), 8.0, 1.6, Color(0.9, 0.95, 1.0), root, 1.8)
	elif style == "digger":
		var glow_amber: Color = Color(1.0, 0.72, 0.24)
		_add_rig_part(head_node, "Respirator", Vector3(0.14, 0.085, 0.07), Vector3(0.0, 0.085, -0.150), dark_mat)
		_add_rig_sphere(head_node, "FilterL", 0.035, Vector3(-0.062, 0.075, -0.188), metal_mat)
		_add_rig_sphere(head_node, "FilterR", 0.035, Vector3(0.062, 0.075, -0.188), metal_mat)
		var goggle_mat := _material(eye_col, true)
		_add_rig_part(head_node, "GoggleBar", Vector3(0.17, 0.030, 0.03), Vector3(0.0, 0.158, -0.152), dark_mat)
		_add_rig_sphere(head_node, "GoggleL", 0.032, Vector3(-0.054, 0.158, -0.158), goggle_mat)
		_add_rig_sphere(head_node, "GoggleR", 0.032, Vector3(0.054, 0.158, -0.158), goggle_mat)
		_add_rig_part(pelvis, "TankL", Vector3(0.09, 0.40, 0.09), Vector3(-0.10, 0.30, 0.27), metal_mat)
		_add_rig_part(pelvis, "TankR", Vector3(0.09, 0.40, 0.09), Vector3(0.10, 0.30, 0.27), metal_mat)
		var pick := Node3D.new()
		pick.name = "Pickaxe"
		pick.position = Vector3(0.20, 0.32, 0.33)
		pick.rotation.z = -0.5
		pelvis.add_child(pick)
		_add_rig_part(pick, "PickShaft", Vector3(0.03, 0.74, 0.03), Vector3.ZERO, dark_mat)
		_add_rig_part(pick, "PickHead", Vector3(0.30, 0.045, 0.045), Vector3(0.0, 0.37, 0.0), metal_mat)
		var lan_mat := _material(glow_amber, true)
		lan_mat.emission_energy_multiplier = 2.6
		_add_rig_part(l_hand, "LanternHandle", Vector3(0.012, 0.09, 0.012), Vector3(0.0, -0.13, 0.0), metal_mat)
		_add_rig_part(l_hand, "LanternCap", Vector3(0.10, 0.02, 0.10), Vector3(0.0, -0.165, 0.0), metal_mat)
		_add_rig_part(l_hand, "LanternBody", Vector3(0.09, 0.12, 0.09), Vector3(0.0, -0.23, 0.0), lan_mat)
		root.set_meta("lantern_mat", lan_mat)
		if not is_mobile_device:
			var lan_light := OmniLight3D.new()
			lan_light.name = "LanternLight"
			lan_light.position = Vector3(0.0, -0.23, 0.0)
			lan_light.light_color = glow_amber
			lan_light.light_energy = 1.4
			lan_light.omni_range = 6.0
			lan_light.shadow_enabled = false
			l_hand.add_child(lan_light)
			root.set_meta("lantern_light", lan_light)
		_attach_beam(head_node, Vector3(0.0, 0.24, -0.17), 9.0, 1.8, glow_amber, root, 2.4)


func _attach_beam(parent: Node3D, local_pos: Vector3, length: float, radius: float, col: Color, root: Node3D, energy: float) -> void:
	if is_mobile_device:
		return
	var cone := MeshInstance3D.new()
	cone.name = "BeamCone"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.02
	cm.bottom_radius = radius
	cm.height = length
	cm.radial_segments = 14
	cm.rings = 1
	cone.mesh = cm
	cone.rotation.x = PI * 0.5
	cone.position = local_pos + Vector3(0.0, 0.0, -length * 0.5)
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	bm.albedo_color = Color(col.r, col.g, col.b, 0.05)
	cone.material_override = bm
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(cone)

	var spot := SpotLight3D.new()
	spot.name = "BeamLight"
	spot.position = local_pos
	spot.spot_range = length * 1.6
	spot.spot_angle = 24.0
	spot.spot_angle_attenuation = 0.6
	spot.light_energy = energy
	spot.light_color = col
	spot.shadow_enabled = false
	parent.add_child(spot)
	root.set_meta("lamp", spot)


func _try_external_rig(style: String) -> Node3D:
	var path: String = str(EXTERNAL_MODELS.get(style, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var scene: PackedScene = load(path) as PackedScene
	if scene == null:
		return null
	var inst: Node = scene.instantiate()
	var inst3d: Node3D = inst as Node3D
	if inst3d == null:
		inst.free()
		return null
	var root := Node3D.new()
	root.name = "VisualRig"
	inst3d.scale = Vector3.ONE * float(EXTERNAL_MODEL_SCALE.get(style, 1.0))
	inst3d.rotation.y = float(EXTERNAL_MODEL_YAW.get(style, 0.0))
	root.add_child(inst3d)
	root.set_meta("style", style)
	root.set_meta("external", true)
	var players: Array[Node] = inst3d.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		root.set_meta("ext_anim", players[0])
	var mount: Node3D = inst3d.find_child("LampMount", true, false) as Node3D
	if mount != null:
		_attach_beam(mount, Vector3.ZERO, 10.0, 2.0, Color(1.0, 0.82, 0.45), root, 3.0)
	return root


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
