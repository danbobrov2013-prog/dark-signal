extends Node3D
# ============================================================================
#  DARK SIGNAL — 3D survival horror (Godot 4.x), версия 1.8
#  Бункер: комнаты/коридоры, газ, камеры, рубильники, терминалы, 1-2 охранника
#          (мгновенная погоня при визуальном контакте).
#  Лес: выживание — холод, костры, капканы, ягоды, записки, монстр по запаху.
#  Графика: НИЗКАЯ / СРЕДНЯЯ / ВЫСОКАЯ. Кат-сцены 16/12 с. ENet. Сохранения.
# ============================================================================

enum GameState { INTRO, MENU, PLAYING, PAUSED, INVENTORY, CUTSCENE, WON, LOST }
enum Biome { BUNKER, DEAD_FOREST }
enum Difficulty { EASY, NORMAL, NIGHTMARE }
enum Rarity { COMMON, RARE, EPIC, LEGENDARY, DEVELOPER }
enum GraphicsQuality { LOW, MEDIUM, HIGH }

const TILE_SIZE: float = 4.0
const MAP_SIZE: int = 15
const SAVE_PATH: String = "user://save.cfg"
const GAME_VERSION: String = "1.8"
const STUDIO_NAME: String = "DARK SIGNAL STUDIO"
const DEFAULT_PORT: int = 24567
const FUSE_TARGET: int = 3
const SLOT_NAMES: Array[String] = ["Шприц", "Аптечка", "EMP", "Батарея", "Флэр"]
const SLOT_SHORT: Array[String] = ["ШПРИЦ", "АПТЕЧКА", "EMP", "БАТАРЕЯ", "ФЛЭР"]
const SLOT_DESCS: Array[String] = [
	"+28 HP и +45 выносливости",
	"+55 HP и остановка кровотечения",
	"Оглушает врагов рядом на 4.5 сек",
	"Заряжает фонарь до 100%",
	"Шумовая приманка / розжиг костра в лесу"
]
const VIEW_CONE_COS: float = 0.62
const DIFFICULTY_CONFIG: Dictionary = {
	Difficulty.EASY: {"name": "Лёгкая", "damage_mul": 0.42, "speed_mul": 0.85, "detect_mul": 0.80, "cooldown": 2.3, "reward_mul": 0.85},
	Difficulty.NORMAL: {"name": "Средняя", "damage_mul": 0.65, "speed_mul": 1.0, "detect_mul": 1.0, "cooldown": 1.85, "reward_mul": 1.0},
	Difficulty.NIGHTMARE: {"name": "Кошмар", "damage_mul": 0.92, "speed_mul": 1.16, "detect_mul": 1.22, "cooldown": 1.45, "reward_mul": 1.35}
}
const GFX_PRESETS: Dictionary = {
	GraphicsQuality.LOW: {"name": "Низкая", "shadows": false, "glow": false, "fog": false, "lights": 6, "tex": 64, "particles": false, "sss": false, "scale": 0.75, "props": 6},
	GraphicsQuality.MEDIUM: {"name": "Средняя", "shadows": false, "glow": true, "fog": true, "lights": 10, "tex": 96, "particles": true, "sss": false, "scale": 1.0, "props": 14},
	GraphicsQuality.HIGH: {"name": "Высокая", "shadows": true, "glow": true, "fog": true, "lights": 16, "tex": 128, "particles": true, "sss": true, "scale": 1.0, "props": 26}
}
const RARITY_NAMES: Dictionary = {
	Rarity.COMMON: "Обычный", Rarity.RARE: "Редкий", Rarity.EPIC: "Эпический",
	Rarity.LEGENDARY: "Легендарный", Rarity.DEVELOPER: "Разработчик"
}
const RARITY_COLORS: Dictionary = {
	Rarity.COMMON: Color(0.68, 0.72, 0.76), Rarity.RARE: Color(0.22, 0.58, 0.96),
	Rarity.EPIC: Color(0.68, 0.28, 0.92), Rarity.LEGENDARY: Color(0.98, 0.72, 0.16),
	Rarity.DEVELOPER: Color(0.95, 0.18, 0.28)
}
const NOTE_TEXTS: Array[String] = [
	"«Смена 14. Давление в третьем контуре падает. Не спускайся без маски.»",
	"«Охранник не спрашивает. Увидел — берёт. Прячься за стеллажами.»",
	"«Генератор ест три предохранителя. Без них шлюз мёртв.»",
	"«Лес холоднее, чем кажется. Костёр греет, но свет виден далеко.»",
	"«Капканы ставили против зверя. Зверь научился их обходить.»",
	"«Ягоды у камней красные — не ешь. Синие — можно.»",
	"«Он идёт по запаху. Кровь пахнет громче страха.»",
	"«Если сирена пошла — камеры уже передали твой силуэт.»"
]
const NEWS_ITEMS: Array[Dictionary] = [
	{
		"date": "29.11.2026",
		"title": "Обновление 1.8: новый бункер, лес-выживание и графика",
		"body": "Бункер перестроен в комнаты и коридоры с потолком, световыми панелями, газовыми утечками, камерами наблюдения, рубильниками и терминалами. Охранников 1–2, и они бросаются в погоню мгновенно при визуальном контакте. Мёртвый лес стал выживанием: холод, костры, капканы, ягоды, записки и монстр, идущий по запаху крови. Добавлены настройки графики и 10 новых механик."
	},
	{
		"date": "25.11.2026",
		"title": "Кат-сцены и модели",
		"body": "Кинематографичные кат-сцены победы (16 с) и поражения (12 с), леттербокс, искры и свет из шлюза. Модели руфера, диггера, охранника и монстра собраны из капсул со слоями снаряжения."
	}
]
const SKINS: Array[Dictionary] = [
	{
		"id": "roofer_digger", "name": "Руфер-Диггер Высотник", "category": "character",
		"rarity": Rarity.RARE, "price": 0,
		"desc": "Обвязка, карабины, очки, налобный свет и перчатки.",
		"skin_tone": Color(0.78, 0.58, 0.45), "body_color": Color(0.18, 0.25, 0.33),
		"accent_color": Color(0.92, 0.48, 0.12), "eye_color": Color(0.24, 0.56, 0.84),
		"hat": "roofer_rig"
	},
	{
		"id": "digger_pro", "name": "Проходчик Глубин", "category": "character",
		"rarity": Rarity.COMMON, "price": 90,
		"desc": "Каска с гребнем, респиратор, баллон и разгрузка.",
		"skin_tone": Color(0.74, 0.54, 0.42), "body_color": Color(0.24, 0.29, 0.25),
		"accent_color": Color(0.76, 0.54, 0.16), "eye_color": Color(0.30, 0.68, 0.46),
		"hat": "helmet", "style": "digger"
	},
	{
		"id": "winter_scout", "name": "Арктический Руфер", "category": "character",
		"rarity": Rarity.RARE, "price": 160,
		"desc": "Зимний комплект в ушанке с мехом.",
		"skin_tone": Color(0.82, 0.64, 0.52), "body_color": Color(0.80, 0.85, 0.90),
		"accent_color": Color(0.24, 0.36, 0.50), "eye_color": Color(0.28, 0.64, 0.90),
		"hat": "ushanka"
	},
	{
		"id": "cyber_sentinel", "name": "Страж Периметра", "category": "character",
		"rarity": Rarity.LEGENDARY, "price": 450,
		"desc": "Горящий визор, бронеплиты и подсветка.",
		"skin_tone": Color(0.71, 0.52, 0.40), "body_color": Color(0.14, 0.17, 0.22),
		"accent_color": Color(0.96, 0.70, 0.14), "eye_color": Color(1.0, 0.78, 0.15),
		"hat": "visor"
	},
	{
		"id": "dev_skin", "name": "Скин Разработчика", "category": "character",
		"rarity": Rarity.DEVELOPER, "price": 777,
		"desc": "Эксклюзивный комплект создателя DARK SIGNAL.",
		"skin_tone": Color(0.76, 0.56, 0.43), "body_color": Color(0.12, 0.12, 0.16),
		"accent_color": Color(0.96, 0.16, 0.26), "eye_color": Color(1.0, 0.22, 0.28),
		"hat": "crown"
	},
	{
		"id": "guard_patrol", "name": "Охранник Бункера", "category": "guard",
		"rarity": Rarity.RARE, "price": 0,
		"desc": "Шлем со щелью-визором, броня, рация, дубинка и маячок.",
		"skin_tone": Color(0.74, 0.55, 0.42), "body_color": Color(0.15, 0.20, 0.28),
		"accent_color": Color(0.88, 0.66, 0.14), "eye_color": Color(0.95, 0.24, 0.24),
		"hat": "guard_helmet"
	},
	{
		"id": "monster_default", "name": "Зубастый Сталкер 10X", "category": "monster",
		"rarity": Rarity.COMMON, "price": 0,
		"desc": "Двойная челюсть, шипы, хвост-лезвие, когти и ядро.",
		"skin_tone": Color(0.18, 0.10, 0.13), "body_color": Color(0.18, 0.10, 0.13),
		"accent_color": Color(0.88, 0.12, 0.18), "eye_color": Color(1.0, 0.14, 0.16),
		"hat": "teeth"
	},
	{
		"id": "monster_frost", "name": "Ледяной Вендиго 10X", "category": "monster",
		"rarity": Rarity.EPIC, "price": 300,
		"desc": "Рогатый ночной хищник с ледяным ядром.",
		"skin_tone": Color(0.26, 0.48, 0.66), "body_color": Color(0.26, 0.48, 0.66),
		"accent_color": Color(0.55, 0.92, 1.0), "eye_color": Color(0.25, 0.90, 1.0),
		"hat": "horns"
	},
	{
		"id": "monster_abyss", "name": "Владыка Бездны 10X", "category": "monster",
		"rarity": Rarity.LEGENDARY, "price": 500,
		"desc": "Древний охотник с рогами и багровым ядром.",
		"skin_tone": Color(0.12, 0.06, 0.16), "body_color": Color(0.12, 0.06, 0.16),
		"accent_color": Color(0.86, 0.14, 0.95), "eye_color": Color(0.98, 0.30, 1.0),
		"hat": "horns"
	}
]
const ENEMY_SKINS: Dictionary = {
	"roofer": {
		"id": "enemy_roofer", "name": "Руфер-Тень", "category": "enemy",
		"rarity": Rarity.EPIC, "price": 0, "desc": "Высотный охотник: замирает от луча и прыгает.",
		"skin_tone": Color(0.68, 0.52, 0.44), "body_color": Color(0.13, 0.15, 0.19),
		"accent_color": Color(0.86, 0.34, 0.08), "eye_color": Color(0.25, 0.60, 0.86),
		"hat": "roofer_rig", "style": "roofer"
	},
	"digger": {
		"id": "enemy_digger", "name": "Диггер-Глубинник", "category": "enemy",
		"rarity": Rarity.EPIC, "price": 0, "desc": "Подземный исследователь с фонарём.",
		"skin_tone": Color(0.64, 0.49, 0.40), "body_color": Color(0.21, 0.20, 0.15),
		"accent_color": Color(0.82, 0.58, 0.14), "eye_color": Color(0.32, 0.68, 0.48),
		"hat": "helmet", "style": "digger"
	}
}
const ACHIEVEMENTS_DEF: Array[Dictionary] = [
	{"id": "first_escape", "title": "Первый выход", "desc": "Успешно эвакуируйтесь из комплекса.", "reward": 60, "target": 1},
	{"id": "fuse_master", "title": "Мастер щитовой", "desc": "Соберите 9 предохранителей за всё время.", "reward": 80, "target": 9},
	{"id": "survivor_vet", "title": "Диггер-ветеран", "desc": "Совершите 5 успешных выходов.", "reward": 150, "target": 5},
	{"id": "collector", "title": "Коллекционер", "desc": "Купите 3 скина в магазине.", "reward": 120, "target": 3},
	{"id": "ghost", "title": "Невидимка", "desc": "Спрячьтесь в укрытии 10 раз.", "reward": 70, "target": 10},
	{"id": "engineer", "title": "Инженер сектора", "desc": "Перекройте 3 газовых вентиля.", "reward": 90, "target": 3},
	{"id": "lorekeeper", "title": "Архивариус", "desc": "Прочитайте 5 записок.", "reward": 85, "target": 5}
]

# ============================================================================
#  Боевая единица: охранник-ловчий / руфер / диггер / монстр 10X
# ============================================================================
class MonsterUnit extends CharacterBody3D:
	const ST_PATROL: int = 0
	const ST_SUSPECT: int = 1
	const ST_CHASE: int = 2
	const ST_SEARCH: int = 3
	var kind: String = "guard"
	var archetype: String = "tall"
	var display_name: String = "Тень"
	var is_guard: bool = false
	var instant_chase: bool = false
	var patrol_speed: float = 2.1
	var chase_speed: float = 4.3
	var damage: float = 15.0
	var detect_range: float = 16.0
	var attack_range: float = 1.65
	var alert: float = 0.0
	var ai_state: int = ST_PATROL
	var last_known: Vector3 = Vector3.ZERO
	var has_last_known: bool = false
	var search_timer: float = 0.0
	var freeze_timer: float = 0.0
	var freeze_cd: float = 0.0
	var retreat_timer: float = 0.0
	var leap_time: float = 0.0
	var leap_cd: float = 0.0
	var alarm_timer: float = 0.0
	var stuck_timer: float = 0.0
	var path_refresh: float = 0.0
	var last_pos: Vector3 = Vector3.ZERO
	var lit_by_player: bool = false
	var stun_timer: float = 0.0
	var attack_cooldown: float = 0.0
	var attack_anim_timer: float = 0.0
	var anim_clock: float = 0.0
	var step_timer: float = 0.0
	var smooth_speed: float = 0.0
	var path: PackedVector2Array = PackedVector2Array()
	var path_index: int = 0
	var rig: Node3D = null
	var eye_beacon: OmniLight3D = null
	var beacon_base: Color = Color(1.0, 0.15, 0.15)
	var alarm_mat: StandardMaterial3D = null
	var core_mat: StandardMaterial3D = null
	var step_player: AudioStreamPlayer3D = null
	var step_playback: AudioStreamGeneratorPlayback = null
	var audio_phase: float = 0.0
	var step_burst: float = 0.0

	func setup(p_archetype: String, p_kind: String, unit_skin: Dictionary, built_rig: Node3D, is_mobile: bool, diff_cfg: Dictionary) -> void:
		archetype = p_archetype
		kind = p_kind
		is_guard = kind == "guard"
		instant_chase = is_guard
		var speed_mul: float = float(diff_cfg.get("speed_mul", 1.0))
		var dmg_mul: float = float(diff_cfg.get("damage_mul", 0.65))
		var det_mul: float = float(diff_cfg.get("detect_mul", 1.0))
		match kind:
			"guard":
				display_name = "Охранник-ловчий"
				patrol_speed = 2.6 * speed_mul
				chase_speed = 6.4 * speed_mul
				damage = 22.0 * dmg_mul
				detect_range = 21.0 * det_mul
				attack_range = 1.95
			"roofer":
				display_name = "Руфер-Тень"
				patrol_speed = 2.3 * speed_mul
				chase_speed = 5.1 * speed_mul
				damage = 13.0 * dmg_mul
				detect_range = 15.5 * det_mul
			"digger":
				display_name = "Диггер-Глубинник"
				patrol_speed = 1.7 * speed_mul
				chase_speed = 3.6 * speed_mul
				damage = 17.0 * dmg_mul
				detect_range = 14.0 * det_mul
			_:
				display_name = "Сталкер 10X"
				patrol_speed = 2.5 * speed_mul
				chase_speed = 5.3 * speed_mul
				damage = 19.0 * dmg_mul
				detect_range = 19.0 * det_mul
		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.46 if archetype == "heavy" else 0.38
		cap.height = 1.9
		col.shape = cap
		add_child(col)
		rig = built_rig
		rig.position = Vector3(0.0, -0.95, 0.0)
		add_child(rig)
		alarm_mat = rig.get_meta("alarm_mat", null) as StandardMaterial3D
		core_mat = rig.get_meta("core_mat", null) as StandardMaterial3D
		if not is_mobile:
			eye_beacon = OmniLight3D.new()
			beacon_base = unit_skin.get("eye_color", Color(1.0, 0.2, 0.2))
			eye_beacon.light_color = beacon_base
			eye_beacon.light_energy = 1.8 if kind == "monster" else 1.35
			eye_beacon.omni_range = 7.5 if kind == "monster" else 6.0
			eye_beacon.position = Vector3(0.0, 1.1, -0.45)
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

	func _ready() -> void:
		if step_player != null:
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
		var base_freq: float = 52.0 if kind == "monster" else (62.0 if archetype == "heavy" else 84.0)
		for i in range(frames):
			var sample: float = 0.0
			if sfx_enabled and step_burst > 0.0:
				sample = sin(audio_phase * TAU) * 0.22 * (step_burst / 0.14)
				audio_phase = fmod(audio_phase + base_freq / 16000.0, 1.0)
			step_playback.push_frame(Vector2(sample, sample))

# ============================================================================
#  Состояние игры, прогресс, сеть, ввод
# ============================================================================
var state: GameState = GameState.INTRO
var biome: Biome = Biome.BUNKER
var difficulty: Difficulty = Difficulty.NORMAL
var graphics: GraphicsQuality = GraphicsQuality.MEDIUM
var online_enabled: bool = false
var online_mode: String = "coop"
var online_ip: String = "127.0.0.1"
var online_status: String = "Локальный режим"
var online_ping_ms: int = 24
var online_players: int = 1
var online_sync_timer: float = 0.0
var net_peer: ENetMultiplayerPeer = null
var net_ally_rig: Node3D = null
var net_ally_target: Vector3 = Vector3.ZERO
var net_ally_active: bool = false
var net_ally_last_seen: float = -100.0
var coins: int = 150
var total_runs: int = 0
var total_wins: int = 0
var secrets_found: int = 0
var sensitivity: float = 0.0028
var fov_setting: float = 74.0
var camera_shake_enabled: bool = true
var show_compass: bool = true
var show_hints: bool = true
var show_bottom_hotbar: bool = true
var smart_light_saver: bool = true
var auto_rotate_preview: bool = true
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
var achievement_progress: Dictionary = {
	"first_escape": 0, "fuse_master": 0, "survivor_vet": 0, "collector": 0,
	"ghost": 0, "engineer": 0, "lorekeeper": 0
}
var achievement_claimed: Dictionary = {}
var daily_day: String = ""
var daily_type: String = "fuses"
var daily_progress: int = 0
var daily_target: int = 3
var daily_reward: int = 90
var daily_claimed: bool = false
var level_root: Node3D = null
var level_env: WorldEnvironment = null
var level_sun: DirectionalLight3D = null
var level_lights: Array[OmniLight3D] = []
var level_rooms: Array[Rect2i] = []
var player: CharacterBody3D = null
var head: Node3D = null
var camera: Camera3D = null
var flashlight: SpotLight3D = null
var generator_lamp_mat: StandardMaterial3D = null
var generator_pos: Vector3 = Vector3.ZERO
var exit_pos_world: Vector3 = Vector3.ZERO
var cache_pos_world: Vector3 = Vector3.ZERO
var cache_node: Node3D = null
var fuse_positions: Array[Vector3] = []
var locker_positions: Array[Vector3] = []
var active_fuses: Array[Node3D] = []
var monsters: Array[MonsterUnit] = []
var astar := AStarGrid2D.new()
var grid: Array[PackedInt32Array] = []
var free_cells: Array[Vector2i] = []
var nav_free_cells: Array[Vector2i] = []
# --- Новые механики: бункер ---
var gas_vents: Array[Dictionary] = []
var gas_mask_pickups: Array[Node3D] = []
var gas_mask_timer: float = 0.0
var sector_breakers: Array[Dictionary] = []
var sector_dark: bool = false
var sec_cameras: Array[Dictionary] = []
var terminals: Array[Dictionary] = []
var scan_timer: float = 0.0
var valves_closed: int = 0
var camera_alarm: float = 0.0
# --- Новые механики: лес-выживание ---
var warmth: float = 100.0
var campfires: Array[Dictionary] = []
var traps: Array[Dictionary] = []
var forage_nodes: Array[Node3D] = []
var notes: Array[Dictionary] = []
var notes_read: int = 0
var scent_trail: Array[Vector3] = []
var scent_timer: float = 0.0
var trap_slow_timer: float = 0.0
var poison_timer: float = 0.0
var pinned_timer: float = 0.0
# --- Общее состояние забега ---
var hp: float = 100.0
var stamina: float = 100.0
var battery: float = 100.0
var noise_percent: float = 0.0
var run_time: float = 0.0
var status_timer: float = 0.0
var status_message: String = ""
var flashlight_on: bool = true
var hiding: bool = false
var hide_timer: float = 0.0
var hide_anchor_pos: Vector3 = Vector3.ZERO
var invulnerability: float = 0.0
var bleeding: bool = false
var fuses: int = 0
var generator_active: bool = false
var fear_level: float = 0.0
var blood_alpha: float = 0.0
var camera_shake: float = 0.0
var event_timer: float = 20.0
var blackout_timer: float = 0.0
var dash_cooldown: float = 0.0
var dash_timer: float = 0.0
var cutscene_timer: float = 0.0
var cutscene_won: bool = false
var cutscene_phase: int = -1
var cutscene_test_mode: bool = false
var cutscene_world: Node3D = null
var cutscene_actor: Node3D = null
var cutscene_prop: Node3D = null
var cutscene_lever: Node3D = null
var cutscene_door: MeshInstance3D = null
var cutscene_cam: Camera3D = null
var cutscene_lamp_mat: StandardMaterial3D = null
var cutscene_alarm_light: OmniLight3D = null
var cutscene_monster: Node3D = null
var cutscene_env: Environment = null
var cutscene_key_light: DirectionalLight3D = null
var cutscene_door_light: SpotLight3D = null
var cutscene_rim_light: OmniLight3D = null
var cutscene_holo: MeshInstance3D = null
var cutscene_screen_mat: StandardMaterial3D = null
var cutscene_sparks: Array[Dictionary] = []
var cutscene_motes: Array[Node3D] = []
var cutscene_bar_top: ColorRect = null
var cutscene_bar_bottom: ColorRect = null
var cutscene_title: Label = null
var cutscene_sparks_done: bool = false
var intro_timer: float = 0.0
var move_axis: Vector2 = Vector2.ZERO
var sprint_pressed: bool = false
var crouch_pressed: bool = false
var is_sprinting_now: bool = false
var move_touch_id: int = -1
var look_touch_id: int = -1
var move_origin: Vector2 = Vector2.ZERO
var joystick_radius: float = 72.0
var viewport_size: Vector2 = Vector2(1280.0, 720.0)
var is_mobile_device: bool = false
var hud: CanvasLayer = null
var hud_root: Control = null
var intro_panel: PanelContainer = null
var cutscene_panel: PanelContainer = null
var blood_overlay: ColorRect = null
var fear_overlay: ColorRect = null
var gas_overlay: ColorRect = null
var cold_overlay: ColorRect = null
var hp_bar: ProgressBar = null
var stamina_bar: ProgressBar = null
var battery_bar: ProgressBar = null
var warmth_bar: ProgressBar = null
var status_label: Label = null
var threat_label: Label = null
var target_info_label: Label = null
var hint_label: Label = null
var timer_label: Label = null
var compass_label: Label = null
var hotbar_container: HBoxContainer = null
var hotbar_buttons: Array[Button] = []
var joystick: Control = null
var joystick_knob: ColorRect = null
var action_grid: GridContainer = null
var action_dash: Button = null
var action_sprint: Button = null
var action_pickup: Button = null
var action_hide: Button = null
var action_flash: Button = null
var action_emp: Button = null
var action_inv: Button = null
var action_pause: Button = null
var pause_panel: PanelContainer = null
var inventory_panel: PanelContainer = null
var end_panel: PanelContainer = null
var inv_preview_world: Node3D = null
var inv_preview_anchor: Node3D = null
var inv_preview_rig: Node3D = null
var inv_preview_cam: Camera3D = null
var inv_preview_yaw: float = 0.35
var menu_layer: Control = null
var menu_world: Node3D = null
var menu_camera: Camera3D = null
var menu_env: WorldEnvironment = null
var menu_light: DirectionalLight3D = null
var menu_halo_light: OmniLight3D = null
var preview_anchor: Node3D = null
var preview_rig: Node3D = null
var showcase_role: String = "character"
var close_up_camera: bool = false
var preview_yaw: float = 0.25
var drag_preview: bool = false
var last_drag_x: float = 0.0
var left_panel: PanelContainer = null
var right_card: PanelContainer = null
var left_tween: Tween = null
var panel_tween: Tween = null
var tab_title: Label = null
var tab_scroll: ScrollContainer = null
var tab_list: VBoxContainer = null
var coins_header: Label = null
var daily_banner: Label = null
var continue_btn: Button = null
var showcase_toggle_btn: Button = null
var current_tab: String = "showcase"
var shop_filter: String = "character"
var _texture_cache: Dictionary = {}
var _item_icon_cache: Dictionary = {}
var audio_player: AudioStreamPlayer = null
var audio_playback: AudioStreamGeneratorPlayback = null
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
	_setup_multiplayer_signals()
	_load_save()
	_apply_graphics_settings()
	_setup_audio()
	_build_hud()
	_build_menu_3d()
	_build_menu_ui()
	_apply_menu_biome_atmosphere(int(biome))
	_rebuild_preview_model(_get_skin_by_id(selected_char_skin), "character")
	_layout_overlay_panels()
	_start_intro()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_close_network_peer()
		_save_game()

# ============================================================================
#  ГРАФИКА: НИЗКАЯ / СРЕДНЯЯ / ВЫСОКАЯ
# ============================================================================
func _gfx(key: String, def_value: Variant) -> Variant:
	var preset: Dictionary = GFX_PRESETS.get(graphics, GFX_PRESETS[GraphicsQuality.MEDIUM])
	return preset.get(key, def_value)

func _gfx_shadows() -> bool:
	return bool(_gfx("shadows", false))

func _gfx_glow() -> bool:
	return bool(_gfx("glow", true))

func _gfx_fog() -> bool:
	return bool(_gfx("fog", true))

func _gfx_particles() -> bool:
	return bool(_gfx("particles", true))

func _gfx_sss() -> bool:
	return bool(_gfx("sss", false))

func _gfx_tex_size() -> int:
	return int(_gfx("tex", 96))

func _gfx_light_budget() -> int:
	return int(_gfx("lights", 10))

func _gfx_prop_budget() -> int:
	return int(_gfx("props", 14))

func _gfx_name() -> String:
	return str(_gfx("name", "Средняя"))

func _tune_env(env: Environment) -> void:
	if env == null:
		return
	env.glow_enabled = _gfx_glow()
	if _gfx_glow():
		env.glow_intensity = 0.9
		env.glow_bloom = 0.22
	env.fog_enabled = _gfx_fog()
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC

func _apply_graphics_settings() -> void:
	var vp := get_viewport()
	if vp != null:
		vp.scaling_3d_scale = float(_gfx("scale", 1.0))
		match graphics:
			GraphicsQuality.LOW:
				vp.msaa_3d = Viewport.MSAA_DISABLED
				vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
			GraphicsQuality.MEDIUM:
				vp.msaa_3d = Viewport.MSAA_DISABLED
				vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
			GraphicsQuality.HIGH:
				vp.msaa_3d = Viewport.MSAA_2X
				vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	_texture_cache.clear()
	if menu_env != null and menu_env.environment != null:
		_tune_env(menu_env.environment)
	if menu_light != null:
		menu_light.shadow_enabled = _gfx_shadows()
	if level_env != null and level_env.environment != null:
		_tune_env(level_env.environment)
	if level_sun != null:
		level_sun.shadow_enabled = _gfx_shadows()
	var budget: int = _gfx_light_budget()
	for i in range(level_lights.size()):
		var pl: OmniLight3D = level_lights[i]
		if pl != null and is_instance_valid(pl):
			pl.visible = i < budget
	for m in monsters:
		if m != null and is_instance_valid(m) and m.eye_beacon != null:
			m.eye_beacon.visible = graphics != GraphicsQuality.LOW

func _cycle_graphics() -> void:
	match graphics:
		GraphicsQuality.LOW:
			graphics = GraphicsQuality.MEDIUM
		GraphicsQuality.MEDIUM:
			graphics = GraphicsQuality.HIGH
		_:
			graphics = GraphicsQuality.LOW
	_apply_graphics_settings()
	_save_game()
	_set_status("Графика: %s" % _gfx_name(), 2.0)
	_populate_menu_tab()

func _process(delta: float) -> void:
	world_clock += delta
	var vs: Vector2 = get_viewport().get_visible_rect().size
	if vs.x > 10.0 and vs != viewport_size:
		viewport_size = vs
		_layout_menu_ui()
		_layout_overlay_panels()
	_update_procedural_audio(delta)
	_update_online(delta)
	if state == GameState.INTRO:
		_update_intro(delta)
		return
	if state == GameState.MENU:
		_update_menu_3d(delta)
		return
	if state == GameState.INVENTORY:
		_update_inventory_preview(delta)
		return
	if state == GameState.CUTSCENE:
		_update_cutscene(delta)
		return
	if state != GameState.PLAYING:
		return
	run_time += delta
	invulnerability = maxf(0.0, invulnerability - delta)
	status_timer = maxf(0.0, status_timer - delta)
	blackout_timer = maxf(0.0, blackout_timer - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	dash_timer = maxf(0.0, dash_timer - delta)
	gas_mask_timer = maxf(0.0, gas_mask_timer - delta)
	scan_timer = maxf(0.0, scan_timer - delta)
	camera_alarm = maxf(0.0, camera_alarm - delta)
	trap_slow_timer = maxf(0.0, trap_slow_timer - delta)
	pinned_timer = maxf(0.0, pinned_timer - delta)
	poison_timer = maxf(0.0, poison_timer - delta)
	blood_alpha = maxf(0.0, blood_alpha - delta * 0.55)
	fear_level = maxf(0.0, fear_level - delta * 0.45)
	camera_shake = maxf(0.0, camera_shake - delta * 2.4)
	if bleeding:
		hp = maxf(0.0, hp - delta * 0.85)
		blood_alpha = maxf(blood_alpha, 0.22 + sin(world_clock * 6.0) * 0.06)
	if poison_timer > 0.0:
		hp = maxf(0.0, hp - delta * 1.4)
	if hp <= 0.0:
		_begin_cutscene(false)
		return
	_update_random_events(delta)
	_update_player(delta)
	_update_bunker_systems(delta)
	_update_survival_systems(delta)
	_update_monsters(delta)
	_update_flashlight(delta)
	_update_net_ally(delta)
	_update_hud()

func _input(event: InputEvent) -> void:
	if state == GameState.MENU:
		if _handle_menu_preview_input(event):
			return
	if event is InputEventKey and event.pressed and not event.echo:
		var key_event := event as InputEventKey
		match key_event.keycode:
			KEY_SPACE:
				if state == GameState.INTRO:
					_finish_intro()
				elif state == GameState.CUTSCENE:
					_finish_cutscene_now()
				elif state == GameState.PLAYING:
					_trigger_dash()
			KEY_ENTER:
				if state == GameState.INTRO:
					_finish_intro()
			KEY_ESCAPE:
				if state == GameState.PLAYING:
					_pause_game()
				elif state == GameState.PAUSED or state == GameState.INVENTORY:
					_resume_game()
				elif state == GameState.CUTSCENE:
					_finish_cutscene_now()
			KEY_E:
				if state == GameState.PLAYING:
					_toggle_hide()
			KEY_F:
				if state == GameState.PLAYING:
					_toggle_flashlight()
			KEY_G:
				if state == GameState.PLAYING:
					_collect_nearby_items()
			KEY_Q:
				if state == GameState.PLAYING or state == GameState.INVENTORY:
					_use_emp()
			KEY_C, KEY_CTRL:
				if state == GameState.PLAYING:
					crouch_pressed = not crouch_pressed
			KEY_I:
				if state == GameState.INVENTORY:
					_resume_game()
				elif state == GameState.PLAYING:
					_open_inventory()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
				if state == GameState.PLAYING or state == GameState.INVENTORY:
					var slot_idx: int = int(key_event.keycode) - int(KEY_1)
					_use_slot(slot_idx)
	if event is InputEventScreenTouch:
		_handle_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_handle_drag(event as InputEventScreenDrag)
	elif event is InputEventMouseMotion and state == GameState.PLAYING and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look((event as InputEventMouseMotion).relative)

# ============================================================================
#  РЕАЛЬНЫЙ ENET-ОНЛАЙН
# ============================================================================
func _setup_multiplayer_signals() -> void:
	if not multiplayer.peer_connected.is_connected(_on_peer_connected):
		multiplayer.peer_connected.connect(_on_peer_connected)
	if not multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	if not multiplayer.connected_to_server.is_connected(_on_connected_to_server):
		multiplayer.connected_to_server.connect(_on_connected_to_server)
	if not multiplayer.connection_failed.is_connected(_on_connection_failed):
		multiplayer.connection_failed.connect(_on_connection_failed)
	if not multiplayer.server_disconnected.is_connected(_on_server_disconnected):
		multiplayer.server_disconnected.connect(_on_server_disconnected)

func _on_peer_connected(peer_id: int) -> void:
	online_players = maxi(1, multiplayer.get_peers().size() + 1)
	online_status = "Подключён игрок #%d" % peer_id
	_set_status("Игрок #%d вошёл в онлайн-сессию" % peer_id, 2.5)
	if current_tab == "online":
		_populate_menu_tab()

func _on_peer_disconnected(peer_id: int) -> void:
	online_players = maxi(1, multiplayer.get_peers().size() + 1)
	online_status = "Игрок #%d вышел" % peer_id
	_set_status("Игрок #%d отключился" % peer_id, 2.2)
	if current_tab == "online":
		_populate_menu_tab()

func _on_connected_to_server() -> void:
	online_enabled = true
	online_players = maxi(1, multiplayer.get_peers().size() + 1)
	online_status = "Подключено к %s:%d" % [online_ip, DEFAULT_PORT]
	_set_status("Успешное подключение к серверу!", 2.5)
	if current_tab == "online":
		_populate_menu_tab()

func _on_connection_failed() -> void:
	online_status = "Ошибка подключения к %s:%d" % [online_ip, DEFAULT_PORT]
	_set_status("Не удалось подключиться к хосту", 2.5)
	_close_network_peer()
	online_enabled = false
	if current_tab == "online":
		_populate_menu_tab()

func _on_server_disconnected() -> void:
	online_status = "Хост закрыл сессию"
	_set_status("Соединение с хостом потеряно", 2.5)
	_close_network_peer()
	online_enabled = false
	if current_tab == "online":
		_populate_menu_tab()

func _host_online_session() -> void:
	_close_network_peer()
	var peer := ENetMultiplayerPeer.new()
	var err: Error = peer.create_server(DEFAULT_PORT, 4)
	if err != OK:
		online_status = "Ошибка запуска сервера (%d)" % err
		_set_status("Не удалось открыть порт %d" % DEFAULT_PORT, 2.5)
		_populate_menu_tab()
		return
	net_peer = peer
	multiplayer.multiplayer_peer = net_peer
	online_enabled = true
	online_players = 1
	online_status = "Хост активен (порт %d)" % DEFAULT_PORT
	_save_game()
	_set_status("Онлайн-комната открыта на порту %d" % DEFAULT_PORT, 2.5)
	_populate_menu_tab()

func _join_online_session() -> void:
	_close_network_peer()
	var peer := ENetMultiplayerPeer.new()
	var target_ip: String = online_ip.strip_edges() if not online_ip.strip_edges().is_empty() else "127.0.0.1"
	online_ip = target_ip
	var err: Error = peer.create_client(target_ip, DEFAULT_PORT)
	if err != OK:
		online_status = "Ошибка клиента (%d)" % err
		_set_status("Ошибка запуска сетевого клиента", 2.5)
		_populate_menu_tab()
		return
	net_peer = peer
	multiplayer.multiplayer_peer = net_peer
	online_enabled = true
	online_status = "Подключение к %s:%d..." % [target_ip, DEFAULT_PORT]
	_save_game()
	_set_status("Подключение к %s..." % target_ip, 2.2)
	_populate_menu_tab()

func _close_network_peer() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer = null
	if net_peer != null:
		net_peer.close()
		net_peer = null
	online_players = 1
	net_ally_active = false
	if net_ally_rig != null and is_instance_valid(net_ally_rig):
		net_ally_rig.visible = false

func _update_online(delta: float) -> void:
	if online_enabled and multiplayer.has_multiplayer_peer():
		online_sync_timer += delta
		online_players = maxi(1, multiplayer.get_peers().size() + 1)
		if online_sync_timer >= 0.45:
			online_sync_timer = 0.0
			_measure_ping()
			if state == GameState.PLAYING and player != null and is_instance_valid(player):
				rpc("_rpc_sync_run_state", multiplayer.get_unique_id(), player.global_position, fuses, generator_active)
	else:
		online_players = 1

func _measure_ping() -> void:
	if net_peer == null:
		online_ping_ms = rng.randi_range(16, 48)
		return
	var target_id: int = 1
	if multiplayer.is_server():
		var peers: PackedInt32Array = multiplayer.get_peers()
		if peers.is_empty():
			online_ping_ms = rng.randi_range(12, 24)
			return
		target_id = peers[0]
	var ep: ENetPacketPeer = net_peer.get_peer(target_id)
	if ep != null:
		online_ping_ms = maxi(1, int(ep.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)))
	else:
		online_ping_ms = rng.randi_range(16, 48)

@rpc("any_peer", "unreliable")
func _rpc_sync_run_state(peer_id: int, pos: Vector3, synced_fuses: int, synced_gen: bool) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if peer_id == multiplayer.get_unique_id():
		return
	if multiplayer.is_server():
		if sender != peer_id:
			return
		for pid in multiplayer.get_peers():
			if pid != sender:
				rpc_id(pid, "_rpc_sync_run_state", peer_id, pos, synced_fuses, synced_gen)
	elif sender != 1:
		return
	if state == GameState.PLAYING:
		net_ally_target = pos
		net_ally_last_seen = world_clock
		net_ally_active = true
	if synced_fuses > fuses:
		while fuses < synced_fuses:
			fuses += 1
			_sync_remove_fuse_visual()
		_set_status("Союзник нашёл предохранитель (%d/%d)" % [fuses, FUSE_TARGET], 2.0)
	if synced_gen and not generator_active:
		generator_active = true
		_apply_generator_visual_state()
		_set_status("Союзник в сети запустил генератор!", 2.5)

func _apply_generator_visual_state() -> void:
	if generator_lamp_mat != null:
		generator_lamp_mat.albedo_color = Color(0.20, 0.95, 0.45)
		generator_lamp_mat.emission = Color(0.20, 0.95, 0.45)

func _sync_remove_fuse_visual() -> void:
	for i in range(active_fuses.size()):
		var fn: Node3D = active_fuses[i]
		if fn != null and is_instance_valid(fn):
			fn.queue_free()
			active_fuses.remove_at(i)
			return

func _update_net_ally(delta: float) -> void:
	if net_ally_rig == null or not is_instance_valid(net_ally_rig):
		return
	var net_on: bool = online_enabled and multiplayer.has_multiplayer_peer()
	if not net_on or not net_ally_active or world_clock - net_ally_last_seen > 6.0:
		net_ally_rig.visible = false
		return
	net_ally_rig.visible = true
	var target: Vector3 = Vector3(net_ally_target.x, 0.0, net_ally_target.z)
	var move_dist: float = net_ally_rig.global_position.distance_to(target)
	net_ally_rig.global_position = net_ally_rig.global_position.lerp(target, clampf(delta * 8.0, 0.0, 1.0))
	var d: Vector3 = target - net_ally_rig.global_position
	d.y = 0.0
	if d.length() > 0.05:
		net_ally_rig.rotation.y = lerp_angle(net_ally_rig.rotation.y, atan2(-d.x, -d.z), clampf(delta * 8.0, 0.0, 1.0))
	_animate_humanoid_rig(net_ally_rig, world_clock, clampf(move_dist * 6.0, 0.0, 6.0), false, false, "", delta)

# ============================================================================
#  Сенсорное управление, обзор, рывок
# ============================================================================
func _is_touch_over_ui(pos: Vector2) -> bool:
	if action_grid != null and action_grid.visible and action_grid.get_global_rect().has_point(pos):
		return true
	if hotbar_container != null and hotbar_container.visible and hotbar_container.get_global_rect().has_point(pos):
		return true
	return false

func _handle_touch(event: InputEventScreenTouch) -> void:
	if state != GameState.PLAYING:
		return
	if event.pressed:
		if _is_touch_over_ui(event.position):
			return
		var half: float = viewport_size.x * 0.5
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

func _trigger_dash() -> void:
	if state != GameState.PLAYING:
		return
	if pinned_timer > 0.0:
		_set_status("Охранник удерживает вас!", 1.2)
		return
	if dash_cooldown > 0.0:
		_set_status("Рывок перезаряжается (%.1fс)" % dash_cooldown, 1.3)
		return
	if stamina < 15.0:
		_set_status("Недостаточно выносливости для рывка", 1.5)
		return
	dash_timer = 0.24
	dash_cooldown = 1.5
	stamina = maxf(0.0, stamina - 15.0)
	camera_shake = 0.25
	_play_step()
	_set_status("РЫВОК!", 1.1)

func _toggle_sprint_button() -> void:
	sprint_pressed = not sprint_pressed
	if action_sprint != null:
		action_sprint.text = "СПРИНТ: ВКЛ" if sprint_pressed else "СПРИНТ [SHIFT]"
# ============================================================================
#  ПРИВЕТСТВИЕ И КИНЕМАТОГРАФИЧНЫЕ КАТ-СЦЕНЫ (ПОБЕДА 16с / ПОРАЖЕНИЕ 12с)
# ============================================================================
func _start_intro() -> void:
	state = GameState.INTRO
	intro_timer = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if menu_layer != null:
		menu_layer.visible = false
	if menu_world != null:
		menu_world.visible = false
	if cutscene_world != null and is_instance_valid(cutscene_world):
		cutscene_world.visible = false
	if intro_panel != null:
		intro_panel.visible = true
		intro_panel.modulate = Color(1, 1, 1, 0)
		var tw := intro_panel.create_tween()
		tw.tween_property(intro_panel, "modulate:a", 1.0, 0.7)

func _update_intro(delta: float) -> void:
	intro_timer += delta
	if intro_timer >= 3.6:
		_finish_intro()

func _finish_intro() -> void:
	if state != GameState.INTRO:
		return
	if intro_panel != null:
		intro_panel.visible = false
	_show_menu()

func _build_cutscene_scene(won: bool) -> void:
	if cutscene_world != null and is_instance_valid(cutscene_world):
		cutscene_world.queue_free()
	cutscene_sparks.clear()
	cutscene_motes.clear()
	cutscene_sparks_done = false
	cutscene_world = Node3D.new()
	cutscene_world.name = "CutsceneWorld"
	add_child(cutscene_world)
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	if won:
		env.background_color = Color(0.10, 0.16, 0.13)
		env.ambient_light_color = Color(0.85, 0.95, 0.82)
		env.ambient_light_energy = 1.7
		env.fog_light_color = Color(0.35, 0.55, 0.42)
		env.fog_density = 0.016
	else:
		env.background_color = Color(0.13, 0.04, 0.05)
		env.ambient_light_color = Color(0.85, 0.42, 0.42)
		env.ambient_light_energy = 1.05
		env.fog_light_color = Color(0.30, 0.07, 0.08)
		env.fog_density = 0.024
	_tune_env(env)
	env_node.environment = env
	cutscene_env = env
	cutscene_world.add_child(env_node)
	cutscene_key_light = DirectionalLight3D.new()
	cutscene_key_light.rotation_degrees = Vector3(-42.0, 32.0, 0.0)
	cutscene_key_light.light_energy = 3.0 if won else 1.4
	cutscene_key_light.light_color = Color(1.0, 0.97, 0.88) if won else Color(1.0, 0.62, 0.55)
	cutscene_key_light.shadow_enabled = _gfx_shadows()
	cutscene_world.add_child(cutscene_key_light)
	cutscene_rim_light = OmniLight3D.new()
	cutscene_rim_light.position = Vector3(-2.6, 2.2, 1.8)
	cutscene_rim_light.light_color = Color(0.35, 0.75, 1.0) if won else Color(1.0, 0.15, 0.2)
	cutscene_rim_light.light_energy = 2.6
	cutscene_rim_light.omni_range = 10.0
	cutscene_world.add_child(cutscene_rim_light)
	var floor_mi := MeshInstance3D.new()
	var floor_box := BoxMesh.new()
	floor_box.size = Vector3(18.0, 0.4, 18.0)
	floor_mi.mesh = floor_box
	floor_mi.position = Vector3(0.0, -0.2, -1.0)
	floor_mi.material_override = _mat_hd(Color(0.30, 0.34, 0.40), "metal_plate", 0.28, 0.65)
	cutscene_world.add_child(floor_mi)
	var wall_mat := _mat_hd(Color(0.36, 0.42, 0.52), "metal_plate", 0.45, 0.5, Color(0.95, 0.66, 0.22))
	for s in [-1.0, 1.0]:
		var wall := MeshInstance3D.new()
		var w_box := BoxMesh.new()
		w_box.size = Vector3(0.5, 4.6, 14.0)
		wall.mesh = w_box
		wall.position = Vector3(float(s) * 5.4, 2.3, -1.0)
		wall.material_override = wall_mat
		cutscene_world.add_child(wall)
		for k in range(5):
			var strip := MeshInstance3D.new()
			var s_box := BoxMesh.new()
			s_box.size = Vector3(0.08, 0.10, 1.6)
			strip.mesh = s_box
			strip.position = Vector3(float(s) * 5.12, 2.6, -5.0 + float(k) * 2.4)
			strip.material_override = _material(Color(0.35, 0.9, 0.75) if won else Color(1.0, 0.25, 0.25), true)
			cutscene_world.add_child(strip)
	var frame_mat := _mat_hd(Color(0.42, 0.48, 0.58), "metal_plate", 0.35, 0.7, Color(0.98, 0.72, 0.2))
	for s in [-1.0, 1.0]:
		var pillar := MeshInstance3D.new()
		var p_box := BoxMesh.new()
		p_box.size = Vector3(0.6, 4.0, 0.7)
		pillar.mesh = p_box
		pillar.position = Vector3(float(s) * 1.65, 2.0, -4.6)
		pillar.material_override = frame_mat
		cutscene_world.add_child(pillar)
	var lintel := MeshInstance3D.new()
	var l_box := BoxMesh.new()
	l_box.size = Vector3(3.9, 0.6, 0.7)
	lintel.mesh = l_box
	lintel.position = Vector3(0.0, 4.2, -4.6)
	lintel.material_override = frame_mat
	cutscene_world.add_child(lintel)
	cutscene_door = MeshInstance3D.new()
	var d_box := BoxMesh.new()
	d_box.size = Vector3(2.7, 3.8, 0.24)
	cutscene_door.mesh = d_box
	cutscene_door.position = Vector3(0.0, 1.9, -4.6)
	cutscene_door.material_override = _mat_hd(Color(0.50, 0.56, 0.66), "metal_plate", 0.30, 0.75, Color(0.98, 0.72, 0.2))
	cutscene_world.add_child(cutscene_door)
	cutscene_door_light = SpotLight3D.new()
	cutscene_door_light.position = Vector3(0.0, 2.4, -6.4)
	cutscene_door_light.rotation_degrees = Vector3(-8.0, 0.0, 0.0)
	cutscene_door_light.light_color = Color(0.85, 1.0, 0.85) if won else Color(1.0, 0.2, 0.2)
	cutscene_door_light.light_energy = 0.0 if won else 2.0
	cutscene_door_light.spot_range = 16.0
	cutscene_door_light.spot_angle = 62.0
	cutscene_door_light.shadow_enabled = false
	cutscene_world.add_child(cutscene_door_light)
	var beyond := OmniLight3D.new()
	beyond.position = Vector3(0.0, 2.2, -6.0)
	beyond.light_color = Color(0.75, 1.0, 0.8) if won else Color(0.9, 0.15, 0.15)
	beyond.light_energy = 4.5 if won else 1.6
	beyond.omni_range = 10.0
	cutscene_world.add_child(beyond)
	cutscene_prop = Node3D.new()
	cutscene_prop.position = Vector3(0.0, 0.0, -1.6)
	cutscene_world.add_child(cutscene_prop)
	var console_mi := MeshInstance3D.new()
	var c_box := BoxMesh.new()
	c_box.size = Vector3(1.6, 1.25, 0.95)
	console_mi.mesh = c_box
	console_mi.position = Vector3(0.0, 0.62, 0.0)
	console_mi.material_override = _mat_hd(Color(0.32, 0.38, 0.48), "metal_plate", 0.35, 0.7)
	cutscene_prop.add_child(console_mi)
	cutscene_screen_mat = _material(Color(0.95, 0.55, 0.2) if won else Color(0.95, 0.2, 0.25), true)
	var screen := MeshInstance3D.new()
	var sc_box := BoxMesh.new()
	sc_box.size = Vector3(0.7, 0.4, 0.05)
	screen.mesh = sc_box
	screen.position = Vector3(-0.25, 0.95, -0.5)
	screen.rotation_degrees = Vector3(-14.0, 0.0, 0.0)
	screen.material_override = cutscene_screen_mat
	cutscene_prop.add_child(screen)
	cutscene_holo = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.28
	torus.outer_radius = 0.36
	cutscene_holo.mesh = torus
	cutscene_holo.position = Vector3(0.0, 1.75, 0.0)
	cutscene_holo.material_override = _material(Color(0.3, 0.95, 0.8) if won else Color(1.0, 0.3, 0.3), true)
	cutscene_prop.add_child(cutscene_holo)
	cutscene_lever = Node3D.new()
	cutscene_lever.name = "Lever"
	cutscene_lever.position = Vector3(0.5, 1.26, 0.0)
	cutscene_prop.add_child(cutscene_lever)
	var lever_handle := MeshInstance3D.new()
	var h_caps := CapsuleMesh.new()
	h_caps.radius = 0.05
	h_caps.height = 0.62
	lever_handle.mesh = h_caps
	lever_handle.position = Vector3(0.0, 0.31, 0.0)
	lever_handle.material_override = _mat_hd(Color(0.70, 0.74, 0.80), "metal_plate", 0.25, 0.9)
	cutscene_lever.add_child(lever_handle)
	var knob := MeshInstance3D.new()
	var k_sph := SphereMesh.new()
	k_sph.radius = 0.10
	k_sph.height = 0.20
	knob.mesh = k_sph
	knob.position = Vector3(0.0, 0.64, 0.0)
	knob.material_override = _material(Color(0.98, 0.3, 0.25), true)
	cutscene_lever.add_child(knob)
	cutscene_lamp_mat = _material(Color(0.98, 0.6, 0.2) if won else Color(0.98, 0.22, 0.25), true)
	var lamp := MeshInstance3D.new()
	var lamp_sph := SphereMesh.new()
	lamp_sph.radius = 0.12
	lamp_sph.height = 0.24
	lamp.mesh = lamp_sph
	lamp.position = Vector3(-0.62, 1.36, 0.0)
	lamp.material_override = cutscene_lamp_mat
	cutscene_prop.add_child(lamp)
	var console_light := OmniLight3D.new()
	console_light.position = Vector3(0.0, 2.0, 0.7)
	console_light.light_color = Color(0.95, 0.95, 1.0)
	console_light.light_energy = 2.4
	console_light.omni_range = 6.5
	cutscene_prop.add_child(console_light)
	var actor_skin: Dictionary = _get_skin_by_id(selected_char_skin)
	cutscene_actor = _build_humanoid_rig(actor_skin, "character", "tall")
	cutscene_actor.position = Vector3(-2.4, 0.0, 1.9) if won else Vector3(-0.4, 0.0, 0.6)
	cutscene_actor.rotation.y = deg_to_rad(160.0) if won else deg_to_rad(20.0)
	cutscene_world.add_child(cutscene_actor)
	cutscene_monster = null
	cutscene_alarm_light = null
	if not won:
		cutscene_monster = _build_humanoid_rig(_get_skin_by_id(selected_monster_skin), "monster", "tall")
		cutscene_monster.position = Vector3(3.2, 0.0, -4.2)
		cutscene_monster.rotation.y = deg_to_rad(-140.0)
		cutscene_world.add_child(cutscene_monster)
		cutscene_alarm_light = OmniLight3D.new()
		cutscene_alarm_light.position = Vector3(0.0, 3.4, 0.0)
		cutscene_alarm_light.light_color = Color(1.0, 0.12, 0.14)
		cutscene_alarm_light.light_energy = 4.0
		cutscene_alarm_light.omni_range = 14.0
		cutscene_world.add_child(cutscene_alarm_light)
	elif _gfx_particles():
		for i in range(26):
			var mote := MeshInstance3D.new()
			var m_sph := SphereMesh.new()
			m_sph.radius = 0.02
			m_sph.height = 0.04
			mote.mesh = m_sph
			mote.material_override = _material(Color(1.0, 0.95, 0.7), true)
			var base := Vector3(rng.randf_range(-4.0, 4.0), rng.randf_range(0.4, 3.4), rng.randf_range(-5.0, 3.0))
			mote.position = base
			mote.set_meta("base", base)
			mote.set_meta("ph", rng.randf() * TAU)
			cutscene_world.add_child(mote)
			cutscene_motes.append(mote)
	cutscene_cam = Camera3D.new()
	cutscene_cam.position = Vector3(3.4, 2.2, 4.6) if won else Vector3(2.2, 1.7, 3.6)
	cutscene_cam.fov = 42.0
	cutscene_world.add_child(cutscene_cam)
	cutscene_cam.look_at(Vector3(-0.4, 1.2, -1.2), Vector3.UP)

func _begin_cutscene(won: bool) -> void:
	state = GameState.CUTSCENE
	cutscene_won = won
	cutscene_timer = 0.0
	cutscene_phase = 0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_set_gameplay_hud_visible(false)
	if level_root != null and is_instance_valid(level_root):
		level_root.visible = false
	if inv_preview_world != null and is_instance_valid(inv_preview_world):
		inv_preview_world.visible = false
	if menu_layer != null:
		menu_layer.visible = false
	if menu_world != null:
		menu_world.visible = false
	_build_cutscene_scene(won)
	if cutscene_cam != null:
		cutscene_cam.make_current()
	_layout_overlay_panels()
	if cutscene_panel != null:
		cutscene_panel.visible = true
		cutscene_panel.position.y = viewport_size.y - cutscene_panel.size.y - 96.0
	if cutscene_bar_top == null:
		cutscene_bar_top = ColorRect.new()
		cutscene_bar_top.color = Color(0, 0, 0, 1)
		cutscene_bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cutscene_bar_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
		hud_root.add_child(cutscene_bar_top)
	if cutscene_bar_bottom == null:
		cutscene_bar_bottom = ColorRect.new()
		cutscene_bar_bottom.color = Color(0, 0, 0, 1)
		cutscene_bar_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cutscene_bar_bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		hud_root.add_child(cutscene_bar_bottom)
	cutscene_bar_top.visible = true
	cutscene_bar_bottom.visible = true
	cutscene_bar_top.size = Vector2(viewport_size.x, 0.0)
	cutscene_bar_bottom.size = Vector2(viewport_size.x, 0.0)
	cutscene_bar_bottom.position = Vector2(0, 0)
	var bar_tw := create_tween()
	bar_tw.set_parallel(true)
	bar_tw.tween_property(cutscene_bar_top, "size:y", 72.0, 0.9)
	bar_tw.tween_property(cutscene_bar_bottom, "size:y", 72.0, 0.9)
	bar_tw.tween_property(cutscene_bar_bottom, "position:y", -72.0, 0.9)
	if cutscene_title == null:
		cutscene_title = Label.new()
		cutscene_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cutscene_title.add_theme_font_size_override("font_size", 46)
		cutscene_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cutscene_title.set_anchors_preset(Control.PRESET_CENTER_TOP)
		hud_root.add_child(cutscene_title)
	cutscene_title.visible = false
	cutscene_title.modulate = Color(1, 1, 1, 0)
	_set_cutscene_subtitle("Сектор обесточен. Оперативник выходит к пульту шлюза…" if won else "Тревога. Сигнал тонет в помехах…")

func _set_cutscene_subtitle(text: String) -> void:
	if cutscene_panel == null:
		return
	var lbl := cutscene_panel.get_node_or_null("Box/Text") as Label
	if lbl != null:
		lbl.text = text

func _cs_set_title(text: String, col: Color) -> void:
	if cutscene_title == null:
		return
	cutscene_title.text = text
	cutscene_title.add_theme_color_override("font_color", col)
	cutscene_title.size = Vector2(820, 80)
	cutscene_title.position = Vector2(-410, viewport_size.y * 0.30)
	cutscene_title.visible = true
	var tw := cutscene_title.create_tween()
	tw.tween_property(cutscene_title, "modulate:a", 1.0, 1.2)

func _cs_burst_sparks(pos: Vector3, count: int, col: Color) -> void:
	if cutscene_world == null or not is_instance_valid(cutscene_world):
		return
	if not _gfx_particles():
		return
	for i in range(count):
		var sp := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.03
		sph.height = 0.06
		sp.mesh = sph
		sp.material_override = _material(col, true)
		sp.position = pos
		cutscene_world.add_child(sp)
		var vel := Vector3(rng.randf_range(-2.4, 2.4), rng.randf_range(1.5, 4.5), rng.randf_range(-2.0, 2.0))
		cutscene_sparks.append({"n": sp, "v": vel, "life": rng.randf_range(0.5, 1.1)})

func _cs_update_sparks(delta: float) -> void:
	for i in range(cutscene_sparks.size() - 1, -1, -1):
		var s: Dictionary = cutscene_sparks[i]
		var n := s["n"] as Node3D
		if n == null or not is_instance_valid(n):
			cutscene_sparks.remove_at(i)
			continue
		var life: float = float(s["life"]) - delta
		if life <= 0.0:
			n.queue_free()
			cutscene_sparks.remove_at(i)
			continue
		var v: Vector3 = s["v"]
		v.y -= 9.0 * delta
		n.position += v * delta
		n.scale = Vector3.ONE * clampf(life, 0.1, 1.0)
		cutscene_sparks[i] = {"n": n, "v": v, "life": life}

func _cs_update_motes() -> void:
	for mote in cutscene_motes:
		if mote == null or not is_instance_valid(mote):
			continue
		var base: Vector3 = mote.get_meta("base", Vector3.ZERO)
		var ph: float = float(mote.get_meta("ph", 0.0))
		mote.position = base + Vector3(sin(world_clock * 0.5 + ph) * 0.3, sin(world_clock * 0.8 + ph) * 0.25, cos(world_clock * 0.4 + ph) * 0.3)

func _update_cutscene(delta: float) -> void:
	cutscene_timer += delta
	var t: float = cutscene_timer
	_cs_update_sparks(delta)
	_cs_update_motes()
	if cutscene_bar_top != null:
		cutscene_bar_top.size.x = viewport_size.x
	if cutscene_bar_bottom != null:
		cutscene_bar_bottom.size.x = viewport_size.x
	if cutscene_holo != null and is_instance_valid(cutscene_holo):
		cutscene_holo.rotation.y += delta * (2.0 if cutscene_won else 5.0)
		cutscene_holo.rotation.x = sin(t * 1.5) * 0.3
	if cutscene_actor == null or not is_instance_valid(cutscene_actor):
		if t >= 1.0:
			_finish_cutscene_now()
		return
	if cutscene_won:
		_update_cutscene_win(delta, t)
	else:
		_update_cutscene_lose(delta, t)

func _update_cutscene_win(delta: float, t: float) -> void:
	var chest := cutscene_actor.get_node_or_null("Pelvis/Torso/Chest") as Node3D
	var r_arm := chest.get_node_or_null("RightArm") as Node3D if chest != null else null
	var l_arm := chest.get_node_or_null("LeftArm") as Node3D if chest != null else null
	var start_pos := Vector3(-2.4, 0.0, 1.9)
	var console_front := Vector3(0.2, 0.0, -0.5)
	var door_front := Vector3(0.0, 0.0, -3.6)
	var beyond_pos := Vector3(0.0, 0.0, -5.6)
	var actor_pos: Vector3 = start_pos
	var anim_speed: float = 0.0
	if t < 2.2:
		actor_pos = start_pos
	elif t < 5.0:
		actor_pos = start_pos.lerp(console_front, smoothstep(0.0, 1.0, (t - 2.2) / 2.8))
		anim_speed = 2.2
	elif t < 9.6:
		actor_pos = console_front
	elif t < 12.6:
		actor_pos = console_front.lerp(door_front, smoothstep(0.0, 1.0, (t - 9.6) / 2.2))
		anim_speed = 2.0
	else:
		actor_pos = door_front.lerp(beyond_pos, smoothstep(0.0, 1.0, (t - 12.6) / 2.6))
		anim_speed = 1.6
	cutscene_actor.position = actor_pos
	var face_target: Vector3 = Vector3(0.0, 0.0, -1.6) if t < 9.6 else Vector3(0.0, 0.0, -8.0)
	var fd: Vector3 = face_target - cutscene_actor.position
	fd.y = 0.0
	if fd.length() > 0.05:
		cutscene_actor.rotation.y = lerp_angle(cutscene_actor.rotation.y, atan2(-fd.x, -fd.z), clampf(delta * 5.0, 0.0, 1.0))
	_animate_humanoid_rig(cutscene_actor, t * 2.4, anim_speed, false, false, "idle", delta)
	if t >= 5.0 and t < 9.6:
		var reach: float = smoothstep(0.0, 1.0, clampf((t - 5.0) / 1.2, 0.0, 1.0))
		if r_arm != null:
			r_arm.rotation.x = lerp_angle(r_arm.rotation.x, -1.45 * reach + sin(t * 8.0) * 0.1 * (1.0 if t < 6.4 else 0.3), clampf(delta * 8.0, 0.0, 1.0))
		if l_arm != null:
			l_arm.rotation.x = lerp_angle(l_arm.rotation.x, -1.1 * reach, clampf(delta * 8.0, 0.0, 1.0))
	if t >= 6.4 and cutscene_lever != null:
		cutscene_lever.rotation.x = lerpf(0.0, -0.95, smoothstep(0.0, 1.0, clampf((t - 6.4) / 0.8, 0.0, 1.0)))
	if t >= 6.6 and not cutscene_sparks_done:
		cutscene_sparks_done = true
		_cs_burst_sparks(Vector3(0.5, 1.6, -1.6), 26, Color(1.0, 0.85, 0.3))
		camera_shake = 0.3
	if t >= 6.8:
		if cutscene_lamp_mat != null:
			cutscene_lamp_mat.albedo_color = Color(0.2, 0.98, 0.5)
			cutscene_lamp_mat.emission = Color(0.2, 0.98, 0.5)
		if cutscene_screen_mat != null:
			cutscene_screen_mat.albedo_color = Color(0.3, 1.0, 0.7)
			cutscene_screen_mat.emission = Color(0.3, 1.0, 0.7)
	if cutscene_door != null:
		cutscene_door.position.y = lerpf(1.9, 5.9, smoothstep(0.0, 1.0, clampf((t - 7.2) / 2.4, 0.0, 1.0)))
	if cutscene_door_light != null:
		cutscene_door_light.light_energy = lerpf(0.0, 9.0, smoothstep(0.0, 1.0, clampf((t - 7.2) / 2.4, 0.0, 1.0)))
	if cutscene_env != null:
		cutscene_env.ambient_light_energy = lerpf(1.7, 2.3, clampf((t - 7.2) / 3.0, 0.0, 1.0))
	if cutscene_cam != null:
		var cam_pos: Vector3 = Vector3(3.4, 2.2, 4.6)
		var look_pos: Vector3 = Vector3(-0.6, 1.2, -0.6)
		var fov_t: float = 42.0
		if t < 2.2:
			cam_pos = Vector3(3.4, 2.2, 4.6).lerp(Vector3(2.4, 1.8, 3.2), smoothstep(0.0, 1.0, t / 2.2))
		elif t < 5.0:
			cam_pos = Vector3(2.4, 1.8, 3.2).lerp(Vector3(1.6, 1.5, 1.4), smoothstep(0.0, 1.0, (t - 2.2) / 2.8))
			look_pos = Vector3(0.0, 1.2, -1.0)
		elif t < 6.4:
			cam_pos = Vector3(1.6, 1.5, 1.4).lerp(Vector3(1.1, 1.5, -0.2), smoothstep(0.0, 1.0, (t - 5.0) / 1.4))
			look_pos = Vector3(0.5, 1.5, -1.6)
			fov_t = 34.0
		elif t < 9.6:
			var orb: float = (t - 6.4) / 3.2
			cam_pos = Vector3(1.1 + cos(orb * 1.8) * 1.4, 1.6, -0.2 + sin(orb * 1.8) * 1.6)
			look_pos = Vector3(0.1, 1.3, -1.4)
			fov_t = 40.0
		elif t < 12.6:
			cam_pos = Vector3(2.2, 1.7, 0.6).lerp(Vector3(1.6, 1.8, -1.6), smoothstep(0.0, 1.0, (t - 9.6) / 3.0))
			look_pos = cutscene_actor.position + Vector3(0.0, 1.3, -1.0)
			fov_t = 46.0
		else:
			cam_pos = Vector3(1.6, 1.8, -1.6).lerp(Vector3(0.0, 3.6, 2.6), smoothstep(0.0, 1.0, (t - 12.6) / 3.4))
			look_pos = Vector3(0.0, 2.0, -4.6)
			fov_t = 50.0
		cutscene_cam.position = cam_pos
		cutscene_cam.fov = lerpf(cutscene_cam.fov, fov_t, clampf(delta * 3.0, 0.0, 1.0))
		cutscene_cam.look_at(look_pos, Vector3.UP)
	if t >= 13.2 and cutscene_phase < 6:
		cutscene_phase = 6
		_cs_set_title("ЭВАКУАЦИЯ ПОДТВЕРЖДЕНА", Color(0.4, 1.0, 0.6))
		_set_cutscene_subtitle("DARK SIGNAL уходит в эфир. Сектор остался позади.")
	elif t >= 10.0 and cutscene_phase < 5:
		cutscene_phase = 5
		_set_cutscene_subtitle("Шаг в свет. Позади — только эхо помех.")
	elif t >= 7.6 and cutscene_phase < 4:
		cutscene_phase = 4
		_set_cutscene_subtitle("Шлюз открыт. Свет хлынул в тёмный сектор.")
	elif t >= 6.6 and cutscene_phase < 3:
		cutscene_phase = 3
		_set_cutscene_subtitle("Рычаг поддался — искры, и питание пошло по шине!")
	elif t >= 5.2 and cutscene_phase < 2:
		cutscene_phase = 2
		_set_cutscene_subtitle("Рука на рычаге. Один рывок — и всё решится.")
	elif t >= 2.4 and cutscene_phase < 1:
		cutscene_phase = 1
		_set_cutscene_subtitle("Оперативник подходит к пульту шлюза…")
	if t >= 16.0:
		_finish_cutscene_now()

func _update_cutscene_lose(delta: float, t: float) -> void:
	var pelvis := cutscene_actor.get_node_or_null("Pelvis") as Node3D
	var torso := cutscene_actor.get_node_or_null("Pelvis/Torso") as Node3D
	var chest := cutscene_actor.get_node_or_null("Pelvis/Torso/Chest") as Node3D
	var head_node := cutscene_actor.get_node_or_null("Pelvis/Torso/Chest/Neck/Head") as Node3D
	var r_arm := chest.get_node_or_null("RightArm") as Node3D if chest != null else null
	var l_arm := chest.get_node_or_null("LeftArm") as Node3D if chest != null else null
	_animate_humanoid_rig(cutscene_actor, t * 1.5, 0.0, false, false, "freeze", delta)
	var collapse: float = smoothstep(0.0, 1.0, clampf((t - 4.5) / 2.5, 0.0, 1.0))
	if pelvis != null:
		pelvis.position.y = lerpf(0.92, 0.40, collapse)
	if torso != null:
		torso.rotation.x = lerpf(0.0, 0.66, collapse)
	if head_node != null:
		head_node.rotation.x = lerpf(head_node.rotation.x, 0.4 * collapse, clampf(delta * 3.0, 0.0, 1.0))
	if r_arm != null:
		r_arm.rotation.x = lerp_angle(r_arm.rotation.x, -0.45 + 0.35 * collapse, clampf(delta * 3.0, 0.0, 1.0))
	if l_arm != null:
		l_arm.rotation.x = lerp_angle(l_arm.rotation.x, -0.35 + 0.3 * collapse, clampf(delta * 3.0, 0.0, 1.0))
	if cutscene_monster != null and is_instance_valid(cutscene_monster):
		var m_start := Vector3(3.2, 0.0, -4.2)
		var m_mid := Vector3(1.4, 0.0, -0.6)
		var m_end := Vector3(0.7, 0.0, 0.9)
		var mp: float = smoothstep(0.0, 1.0, clampf((t - 2.0) / 5.0, 0.0, 1.0))
		var mpos: Vector3 = m_start.lerp(m_mid, mp)
		if t >= 7.0:
			mpos = m_mid.lerp(m_end, smoothstep(0.0, 1.0, clampf((t - 7.0) / 2.5, 0.0, 1.0)))
		cutscene_monster.position = mpos
		var md: Vector3 = cutscene_actor.position - cutscene_monster.position
		md.y = 0.0
		if md.length() > 0.05:
			cutscene_monster.rotation.y = lerp_angle(cutscene_monster.rotation.y, atan2(-md.x, -md.z), clampf(delta * 4.0, 0.0, 1.0))
		var mspd: float = 1.6 if t < 7.0 else 0.0
		_animate_humanoid_rig(cutscene_monster, t * 1.7, mspd, true, true, "stalk" if t >= 7.0 else "", delta)
	if cutscene_alarm_light != null:
		cutscene_alarm_light.position = Vector3(cos(t * 3.4) * 2.6, 3.3, sin(t * 3.4) * 2.6 - 1.0)
		cutscene_alarm_light.light_energy = 3.0 + 3.0 * absf(sin(t * 6.5))
	if cutscene_env != null and t >= 9.5:
		var flick: float = 0.5 + 0.5 * sin(t * 22.0)
		cutscene_env.ambient_light_energy = lerpf(1.05, 0.25, clampf((t - 9.5) / 1.5, 0.0, 1.0)) * (0.6 + 0.4 * flick)
	if cutscene_key_light != null and t >= 9.5:
		cutscene_key_light.light_energy = lerpf(1.4, 0.2, clampf((t - 9.5) / 1.5, 0.0, 1.0))
	if cutscene_cam != null:
		var cam_pos: Vector3 = Vector3(2.2, 1.7, 3.6)
		var look_pos: Vector3 = Vector3(-0.2, 1.0, 0.2)
		if t < 4.5:
			cam_pos = Vector3(2.2, 1.7, 3.6).lerp(Vector3(1.4, 1.3, 2.2), smoothstep(0.0, 1.0, t / 4.5))
		elif t < 9.5:
			cam_pos = Vector3(1.4, 1.3, 2.2).lerp(Vector3(0.9, 0.8, 1.6), smoothstep(0.0, 1.0, (t - 4.5) / 5.0))
			look_pos = Vector3(0.0, 0.8, 0.4)
		else:
			cam_pos = Vector3(0.9, 0.8, 1.6).lerp(Vector3(0.5, 1.1, 1.2), smoothstep(0.0, 1.0, (t - 9.5) / 2.5))
			look_pos = Vector3(0.3, 1.2, 0.6)
		cam_pos += Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), 0.0) * 0.025
		cutscene_cam.position = cam_pos
		cutscene_cam.look_at(look_pos, Vector3.UP)
	if t >= 10.2 and cutscene_phase < 4:
		cutscene_phase = 4
		_cs_set_title("СИГНАЛ ПОТЕРЯН", Color(1.0, 0.25, 0.3))
		_set_cutscene_subtitle("…только помехи.")
	elif t >= 7.4 and cutscene_phase < 3:
		cutscene_phase = 3
		_set_cutscene_subtitle("Тень нависла. Свет мигает в последний раз.")
	elif t >= 4.8 and cutscene_phase < 2:
		cutscene_phase = 2
		_set_cutscene_subtitle("Оперативник опускается на колени. Силы уходят.")
	elif t >= 2.2 and cutscene_phase < 1:
		cutscene_phase = 1
		_set_cutscene_subtitle("Из темноты выходит силуэт. Ядро горит голодом.")
	if t >= 12.0:
		_finish_cutscene_now()

func _finish_cutscene_now() -> void:
	if state != GameState.CUTSCENE:
		return
	if cutscene_world != null and is_instance_valid(cutscene_world):
		cutscene_world.queue_free()
	cutscene_world = null
	cutscene_actor = null
	cutscene_prop = null
	cutscene_lever = null
	cutscene_door = null
	cutscene_cam = null
	cutscene_lamp_mat = null
	cutscene_alarm_light = null
	cutscene_monster = null
	cutscene_env = null
	cutscene_key_light = null
	cutscene_door_light = null
	cutscene_rim_light = null
	cutscene_holo = null
	cutscene_screen_mat = null
	cutscene_sparks.clear()
	cutscene_motes.clear()
	if cutscene_panel != null:
		cutscene_panel.visible = false
	if cutscene_bar_top != null:
		cutscene_bar_top.visible = false
	if cutscene_bar_bottom != null:
		cutscene_bar_bottom.visible = false
	if cutscene_title != null:
		cutscene_title.visible = false
	if cutscene_test_mode:
		cutscene_test_mode = false
		_show_menu()
		return
	_finish(cutscene_won)

func _test_cutscene(won: bool) -> void:
	cutscene_test_mode = true
	_begin_cutscene(won)

# ============================================================================
#  ПРОЦЕДУРНОЕ АУДИО
# ============================================================================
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

# ============================================================================
#  СОХРАНЕНИЯ, ЗАДАНИЯ ДНЯ, ДОСТИЖЕНИЯ, СКИНЫ
# ============================================================================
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
	cfg.set_value("player", "secrets_found", secrets_found)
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
	cfg.set_value("settings", "graphics", int(graphics))
	cfg.set_value("settings", "online_mode", online_mode)
	cfg.set_value("settings", "online_ip", online_ip)
	cfg.set_value("settings", "sensitivity", sensitivity)
	cfg.set_value("settings", "fov_setting", fov_setting)
	cfg.set_value("settings", "camera_shake_enabled", camera_shake_enabled)
	cfg.set_value("settings", "show_compass", show_compass)
	cfg.set_value("settings", "show_hints", show_hints)
	cfg.set_value("settings", "show_bottom_hotbar", show_bottom_hotbar)
	cfg.set_value("settings", "smart_light_saver", smart_light_saver)
	cfg.set_value("settings", "auto_rotate_preview", auto_rotate_preview)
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
	secrets_found = int(cfg.get_value("player", "secrets_found", 0))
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
	for def in ACHIEVEMENTS_DEF:
		var aid: String = str(def.get("id", ""))
		if not achievement_progress.has(aid):
			achievement_progress[aid] = 0
	daily_day = str(cfg.get_value("daily", "day", ""))
	if daily_day != _get_today_key():
		_roll_daily_task()
	else:
		daily_type = str(cfg.get_value("daily", "type", "fuses"))
		daily_progress = int(cfg.get_value("daily", "progress", 0))
		daily_target = int(cfg.get_value("daily", "target", 3))
		daily_reward = int(cfg.get_value("daily", "reward", 90))
		daily_claimed = bool(cfg.get_value("daily", "claimed", false))
	online_enabled = false
	online_mode = str(cfg.get_value("settings", "online_mode", "coop"))
	online_ip = str(cfg.get_value("settings", "online_ip", "127.0.0.1"))
	graphics = _graphics_from_int(int(cfg.get_value("settings", "graphics", 1)))
	sensitivity = float(cfg.get_value("settings", "sensitivity", 0.0028))
	fov_setting = float(cfg.get_value("settings", "fov_setting", 74.0))
	camera_shake_enabled = bool(cfg.get_value("settings", "camera_shake_enabled", true))
	show_compass = bool(cfg.get_value("settings", "show_compass", true))
	show_hints = bool(cfg.get_value("settings", "show_hints", true))
	show_bottom_hotbar = bool(cfg.get_value("settings", "show_bottom_hotbar", true))
	smart_light_saver = bool(cfg.get_value("settings", "smart_light_saver", true))
	auto_rotate_preview = bool(cfg.get_value("settings", "auto_rotate_preview", true))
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

func _biome_from_int(v: int) -> Biome:
	if v == int(Biome.DEAD_FOREST):
		return Biome.DEAD_FOREST
	return Biome.BUNKER

func _difficulty_from_int(v: int) -> Difficulty:
	if v == int(Difficulty.EASY):
		return Difficulty.EASY
	if v == int(Difficulty.NIGHTMARE):
		return Difficulty.NIGHTMARE
	return Difficulty.NORMAL

func _graphics_from_int(v: int) -> GraphicsQuality:
	if v == int(GraphicsQuality.LOW):
		return GraphicsQuality.LOW
	if v == int(GraphicsQuality.HIGH):
		return GraphicsQuality.HIGH
	return GraphicsQuality.MEDIUM

# ============================================================================
#  СОСТОЯНИЯ ИГРЫ: МЕНЮ, СТАРТ, ПАУЗА, ИНВЕНТАРЬ, ФИНАЛ
# ============================================================================
func _show_menu() -> void:
	state = GameState.MENU
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if intro_panel != null:
		intro_panel.visible = false
	if cutscene_panel != null:
		cutscene_panel.visible = false
	if cutscene_bar_top != null:
		cutscene_bar_top.visible = false
	if cutscene_bar_bottom != null:
		cutscene_bar_bottom.visible = false
	if cutscene_title != null:
		cutscene_title.visible = false
	if cutscene_world != null and is_instance_valid(cutscene_world):
		cutscene_world.visible = false
	if level_root != null and is_instance_valid(level_root):
		level_root.visible = false
	if inv_preview_world != null and is_instance_valid(inv_preview_world):
		inv_preview_world.visible = false
	if menu_world != null:
		menu_world.visible = true
	if menu_camera != null:
		menu_camera.make_current()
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
	_layout_overlay_panels()
	_animate_left_panel_entrance()

func _animate_left_panel_entrance() -> void:
	if left_panel == null:
		return
	if left_tween != null and left_tween.is_valid():
		left_tween.kill()
	left_panel.position = Vector2(-280, 20)
	left_panel.modulate = Color(1, 1, 1, 0)
	left_tween = left_panel.create_tween()
	left_tween.set_parallel(true)
	left_tween.set_trans(Tween.TRANS_BACK)
	left_tween.set_ease(Tween.EASE_OUT)
	left_tween.tween_property(left_panel, "position:x", 20.0, 0.36)
	left_tween.tween_property(left_panel, "modulate:a", 1.0, 0.28)

func _start_game() -> void:
	state = GameState.PLAYING
	has_active_run = true
	total_runs += 1
	saved_biome = int(biome)
	saved_difficulty = int(difficulty)
	_save_game()
	if menu_world != null:
		menu_world.visible = false
	if inv_preview_world != null and is_instance_valid(inv_preview_world):
		inv_preview_world.visible = false
	if cutscene_world != null and is_instance_valid(cutscene_world):
		cutscene_world.visible = false
	if menu_layer != null:
		menu_layer.visible = false
	if pause_panel != null:
		pause_panel.visible = false
	if inventory_panel != null:
		inventory_panel.visible = false
	if end_panel != null:
		end_panel.visible = false
	if cutscene_panel != null:
		cutscene_panel.visible = false
	hp = 100.0
	stamina = 100.0
	battery = 100.0
	warmth = 100.0
	noise_percent = 0.0
	run_time = 0.0
	fuses = 0
	generator_active = false
	hiding = false
	hide_timer = 0.0
	invulnerability = 0.0
	bleeding = false
	fear_level = 0.0
	blood_alpha = 0.0
	camera_shake = 0.0
	event_timer = 18.0
	blackout_timer = 0.0
	dash_cooldown = 0.0
	dash_timer = 0.0
	gas_mask_timer = 0.0
	scan_timer = 0.0
	camera_alarm = 0.0
	trap_slow_timer = 0.0
	poison_timer = 0.0
	pinned_timer = 0.0
	sector_dark = false
	valves_closed = 0
	notes_read = 0
	scent_timer = 0.0
	scent_trail.clear()
	flashlight_on = true
	sprint_pressed = false
	crouch_pressed = false
	is_sprinting_now = false
	move_axis = Vector2.ZERO
	move_touch_id = -1
	look_touch_id = -1
	net_ally_active = false
	net_ally_last_seen = -100.0
	if action_sprint != null:
		action_sprint.text = "СПРИНТ [SHIFT]"
	_build_level()
	_set_gameplay_hud_visible(true)
	if not is_mobile_device:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var mode_tag: String = ("ОНЛАЙН • " + ("КООП" if online_mode == "coop" else "4V1")) if (online_enabled and multiplayer.has_multiplayer_peer()) else "ОФЛАЙН"
	if biome == Biome.BUNKER:
		_set_status("[%s] БУНКЕР: охранник ловит сразу. Найдите %d предохранителя!" % [mode_tag, FUSE_TARGET], 4.0)
	else:
		_set_status("[%s] ЛЕС: держитесь костров, берегитесь капканов и монстра." % mode_tag, 4.0)
	_update_hud()

func _pause_game() -> void:
	if state != GameState.PLAYING:
		return
	state = GameState.PAUSED
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_layout_overlay_panels()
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
	if inv_preview_world != null and is_instance_valid(inv_preview_world):
		inv_preview_world.visible = false
	if level_root != null and is_instance_valid(level_root):
		level_root.visible = true
	if camera != null and is_instance_valid(camera):
		camera.make_current()
	if not is_mobile_device:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _open_inventory() -> void:
	if state != GameState.PLAYING:
		return
	state = GameState.INVENTORY
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_setup_inventory_preview()
	_refresh_inventory_panel()
	_layout_overlay_panels()
	if inventory_panel != null:
		inventory_panel.visible = true

func _setup_inventory_preview() -> void:
	if inv_preview_world == null:
		inv_preview_world = Node3D.new()
		inv_preview_world.name = "InventoryPreviewWorld"
		add_child(inv_preview_world)
		var env_node := WorldEnvironment.new()
		var env := Environment.new()
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.08, 0.10, 0.14)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.68, 0.74, 0.86)
		env.ambient_light_energy = 0.95
		_tune_env(env)
		env_node.environment = env
		inv_preview_world.add_child(env_node)
		var key_light := DirectionalLight3D.new()
		key_light.rotation_degrees = Vector3(-32.0, 24.0, 0.0)
		key_light.light_energy = 2.1
		key_light.shadow_enabled = _gfx_shadows()
		inv_preview_world.add_child(key_light)
		var pad := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 1.15
		cyl.bottom_radius = 1.35
		cyl.height = 0.14
		pad.mesh = cyl
		pad.position = Vector3(-1.35, -0.07, 0.0)
		pad.material_override = _mat_hd(Color(0.22, 0.27, 0.35), "metal_plate", 0.5, 0.4)
		inv_preview_world.add_child(pad)
		inv_preview_anchor = Node3D.new()
		inv_preview_anchor.position = Vector3(-1.35, 0.0, 0.0)
		inv_preview_world.add_child(inv_preview_anchor)
		inv_preview_cam = Camera3D.new()
		inv_preview_cam.position = Vector3(-0.35, 1.32, 3.15)
		inv_preview_cam.fov = 45.0
		inv_preview_world.add_child(inv_preview_cam)
		inv_preview_cam.look_at(Vector3(-0.85, 1.05, 0.0), Vector3.UP)
	if level_root != null and is_instance_valid(level_root):
		level_root.visible = false
	inv_preview_world.visible = true
	if inv_preview_cam != null:
		inv_preview_cam.make_current()
	if inv_preview_rig != null and is_instance_valid(inv_preview_rig):
		inv_preview_rig.queue_free()
	var active_skin: Dictionary = _get_skin_by_id(selected_char_skin)
	inv_preview_rig = _build_humanoid_rig(active_skin, "character", "tall")
	inv_preview_anchor.add_child(inv_preview_rig)

func _update_inventory_preview(delta: float) -> void:
	if inv_preview_anchor != null:
		inv_preview_yaw += delta * 0.45
		inv_preview_anchor.rotation.y = inv_preview_yaw
	if inv_preview_rig != null and is_instance_valid(inv_preview_rig):
		_animate_humanoid_rig(inv_preview_rig, world_clock, 0.0, false, false, "idle", delta)

func _return_to_menu_from_run() -> void:
	_save_game()
	if level_root != null and is_instance_valid(level_root):
		level_root.queue_free()
	level_root = null
	player = null
	head = null
	camera = null
	flashlight = null
	level_sun = null
	level_env = null
	level_lights.clear()
	level_rooms.clear()
	net_ally_rig = null
	gas_vents.clear()
	gas_mask_pickups.clear()
	sector_breakers.clear()
	sec_cameras.clear()
	terminals.clear()
	campfires.clear()
	traps.clear()
	forage_nodes.clear()
	notes.clear()
	scent_trail.clear()
	if inv_preview_world != null and is_instance_valid(inv_preview_world):
		inv_preview_world.queue_free()
	inv_preview_world = null
	inv_preview_rig = null
	inv_preview_anchor = null
	inv_preview_cam = null
	if cutscene_world != null and is_instance_valid(cutscene_world):
		cutscene_world.queue_free()
	cutscene_world = null
	cutscene_actor = null
	cutscene_prop = null
	cutscene_lever = null
	cutscene_door = null
	cutscene_cam = null
	cutscene_monster = null
	cutscene_alarm_light = null
	cutscene_lamp_mat = null
	monsters.clear()
	active_fuses.clear()
	fuse_positions.clear()
	locker_positions.clear()
	cache_node = null
	_show_menu()

func _finish(won: bool) -> void:
	state = GameState.WON if won else GameState.LOST
	has_active_run = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_set_gameplay_hud_visible(false)
	var net_active: bool = online_enabled and multiplayer.has_multiplayer_peer()
	var cfg: Dictionary = DIFFICULTY_CONFIG.get(difficulty, DIFFICULTY_CONFIG[Difficulty.NORMAL])
	var mul: float = float(cfg.get("reward_mul", 1.0)) * (1.15 if net_active else 1.0)
	var bonus: float = float(notes_read * 12 + valves_closed * 10)
	var earned: int = int(round((120.0 + fuses * 35.0 + bonus) * mul)) if won else int(round((25.0 + fuses * 20.0 + bonus * 0.5) * mul))
	coins += earned
	if won:
		total_wins += 1
		_add_achievement_progress("first_escape", 1)
		_add_achievement_progress("survivor_vet", 1)
		_advance_daily("escapes", 1)
	_save_game()
	_refresh_menu_header()
	if menu_world != null:
		menu_world.visible = true
	if menu_camera != null:
		menu_camera.make_current()
	_layout_overlay_panels()
	if end_panel != null:
		end_panel.visible = true
		var title_lbl := end_panel.get_node_or_null("VBox/Title") as Label
		var info_lbl := end_panel.get_node_or_null("VBox/Info") as Label
		if title_lbl != null:
			title_lbl.text = "ВЫХОД ПОДТВЕРЖДЁН" if won else "СИГНАЛ ПОТЕРЯН"
			title_lbl.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55) if won else Color(0.95, 0.25, 0.30))
		if info_lbl != null:
			info_lbl.text = "Время: %.1f с | Предохранители: %d/%d | Записки: %d | Вентили: %d | Награда: +%d (Всего: %d)" % [run_time, fuses, FUSE_TARGET, notes_read, valves_closed, earned, coins]
# ============================================================================
#  КАРТА: БУНКЕР (КОМНАТЫ+КОРИДОРЫ) / ЛЕС-ВЫЖИВАНИЕ, ЕДИНАЯ СЕТКА + A*
# ============================================================================
func _rect_center(r: Rect2i) -> Vector2i:
	return Vector2i(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)

func _carve_cell(c: Vector2i, wide: bool) -> void:
	if c.x > 0 and c.y > 0 and c.x < MAP_SIZE - 1 and c.y < MAP_SIZE - 1:
		grid[c.y][c.x] = 0
	if wide:
		var n := Vector2i(c.x, c.y + 1)
		if n.x > 0 and n.y > 0 and n.x < MAP_SIZE - 1 and n.y < MAP_SIZE - 1:
			grid[n.y][n.x] = 0

func _carve_rect(r: Rect2i) -> void:
	for y in range(r.position.y, r.position.y + r.size.y):
		for x in range(r.position.x, r.position.x + r.size.x):
			_carve_cell(Vector2i(x, y), false)

func _carve_corridor(a: Vector2i, b: Vector2i, wide: bool) -> void:
	var cur := a
	while cur.x != b.x:
		_carve_cell(cur, wide)
		cur.x += 1 if b.x > cur.x else -1
	while cur.y != b.y:
		_carve_cell(cur, wide)
		cur.y += 1 if b.y > cur.y else -1
	_carve_cell(b, wide)

func _generate_bunker_layout() -> void:
	var rooms: Array[Rect2i] = [
		Rect2i(1, 1, 3, 3), Rect2i(6, 1, 4, 3), Rect2i(11, 2, 3, 4),
		Rect2i(1, 6, 4, 3), Rect2i(6, 6, 4, 4), Rect2i(11, 8, 3, 3),
		Rect2i(2, 10, 4, 3), Rect2i(10, 11, 4, 3)
	]
	for r in rooms:
		_carve_rect(r)
		level_rooms.append(r)
	for i in range(rooms.size() - 1):
		_carve_corridor(_rect_center(rooms[i]), _rect_center(rooms[i + 1]), true)
	_carve_corridor(_rect_center(rooms[0]), _rect_center(rooms[4]), false)
	_carve_corridor(_rect_center(rooms[3]), _rect_center(rooms[6]), false)
	_carve_corridor(_rect_center(rooms[2]), _rect_center(rooms[5]), false)

func _generate_forest_layout() -> void:
	for y in range(1, MAP_SIZE - 1):
		for x in range(1, MAP_SIZE - 1):
			if (x <= 3 and y <= 3) or (x >= MAP_SIZE - 4 and y >= MAP_SIZE - 4):
				grid[y][x] = 0
			elif x % 4 == 2 and y % 4 == 2:
				grid[y][x] = 1 if rng.randf() < 0.72 else 0
			else:
				grid[y][x] = 1 if rng.randf() < 0.09 else 0
	for c in [Vector2i(4, 8), Vector2i(8, 5), Vector2i(9, 10), Vector2i(6, 12)]:
		var clearing := Rect2i(c.x - 1, c.y - 1, 3, 3)
		_carve_rect(clearing)
		level_rooms.append(clearing)

func _generate_biome_grid() -> void:
	grid.clear()
	level_rooms.clear()
	for y in range(MAP_SIZE):
		var row := PackedInt32Array()
		row.resize(MAP_SIZE)
		for x in range(MAP_SIZE):
			row[x] = 1
		grid.append(row)
	if biome == Biome.BUNKER:
		_generate_bunker_layout()
	else:
		_generate_forest_layout()

func _ensure_connectivity(start_cell: Vector2i, goal_cells: Array[Vector2i]) -> void:
	astar.region = Rect2i(0, 0, MAP_SIZE, MAP_SIZE)
	astar.cell_size = Vector2(TILE_SIZE, TILE_SIZE)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for y in range(MAP_SIZE):
		for x in range(MAP_SIZE):
			astar.set_point_solid(Vector2i(x, y), grid[y][x] == 1)
	for target in goal_cells:
		if astar.get_point_path(start_cell, target).is_empty():
			_carve_corridor(start_cell, target, false)
			var cur: Vector2i = start_cell
			while cur.x != target.x:
				astar.set_point_solid(cur, false)
				cur.x += 1 if target.x > cur.x else -1
			while cur.y != target.y:
				astar.set_point_solid(cur, false)
				cur.y += 1 if target.y > cur.y else -1
			astar.set_point_solid(target, false)

func _build_level() -> void:
	if level_root != null and is_instance_valid(level_root):
		level_root.queue_free()
	level_root = null
	monsters.clear()
	fuse_positions.clear()
	locker_positions.clear()
	active_fuses.clear()
	free_cells.clear()
	nav_free_cells.clear()
	level_lights.clear()
	gas_vents.clear()
	gas_mask_pickups.clear()
	sector_breakers.clear()
	sec_cameras.clear()
	terminals.clear()
	campfires.clear()
	traps.clear()
	forage_nodes.clear()
	notes.clear()
	scent_trail.clear()
	cache_node = null
	net_ally_rig = null
	level_root = Node3D.new()
	level_root.name = "LevelRoot"
	add_child(level_root)
	level_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	if biome == Biome.BUNKER:
		env.background_color = Color(0.05, 0.07, 0.11)
		env.ambient_light_color = Color(0.62, 0.72, 0.92)
		env.ambient_light_energy = 1.15
		env.fog_light_color = Color(0.08, 0.11, 0.18)
		env.fog_density = 0.014
	else:
		env.background_color = Color(0.04, 0.08, 0.07)
		env.ambient_light_color = Color(0.42, 0.60, 0.62)
		env.ambient_light_energy = 0.85
		env.fog_light_color = Color(0.07, 0.13, 0.12)
		env.fog_density = 0.038
	_tune_env(env)
	level_env.environment = env
	level_root.add_child(level_env)
	level_sun = DirectionalLight3D.new()
	level_sun.rotation_degrees = Vector3(-52.0, 28.0, 0.0)
	level_sun.light_energy = 0.9 if biome == Biome.BUNKER else 1.15
	level_sun.light_color = Color(0.88, 0.93, 1.0) if biome == Biome.BUNKER else Color(0.58, 0.76, 0.92)
	level_sun.shadow_enabled = _gfx_shadows()
	level_root.add_child(level_sun)
	_generate_biome_grid()
	var start_cell := Vector2i(1, 1)
	grid[start_cell.y][start_cell.x] = 0
	for y in range(MAP_SIZE):
		for x in range(MAP_SIZE):
			if grid[y][x] == 0 and Vector2i(x, y) != start_cell:
				free_cells.append(Vector2i(x, y))
	var fuse_cells: Array[Vector2i] = []
	for f_idx in range(FUSE_TARGET):
		var fc: Vector2i = _pick_free_cell()
		grid[fc.y][fc.x] = 0
		fuse_cells.append(fc)
	var gen_cell: Vector2i = _pick_free_cell()
	grid[gen_cell.y][gen_cell.x] = 0
	var exit_cell := Vector2i(MAP_SIZE - 2, MAP_SIZE - 2)
	grid[exit_cell.y][exit_cell.x] = 0
	var cache_cell: Vector2i = _pick_free_cell()
	grid[cache_cell.y][cache_cell.x] = 0
	var goals: Array[Vector2i] = [gen_cell, exit_cell, cache_cell]
	for fc in fuse_cells:
		goals.append(fc)
	_ensure_connectivity(start_cell, goals)
	free_cells.clear()
	nav_free_cells.clear()
	var reserved: Array[Vector2i] = [start_cell, exit_cell, gen_cell, cache_cell]
	for fc in fuse_cells:
		reserved.append(fc)
	for y in range(1, MAP_SIZE - 1):
		for x in range(1, MAP_SIZE - 1):
			var c_xy := Vector2i(x, y)
			if grid[y][x] == 0:
				nav_free_cells.append(c_xy)
				if not reserved.has(c_xy):
					free_cells.append(c_xy)
	var floor_mat := _mat_hd(
		Color(0.22, 0.26, 0.34) if biome == Biome.BUNKER else Color(0.15, 0.24, 0.16),
		"metal_plate" if biome == Biome.BUNKER else "cloth",
		0.52 if biome == Biome.BUNKER else 0.88,
		0.42 if biome == Biome.BUNKER else 0.03,
		Color(0.34, 0.42, 0.56) if biome == Biome.BUNKER else Color(0.22, 0.34, 0.22)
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
	_build_walls()
	if biome == Biome.BUNKER:
		_build_bunker_shell()
	else:
		_build_forest_shell()
	var locker_count: int = 6 if biome == Biome.BUNKER else 3
	for i in range(locker_count):
		var c: Vector2i = _pick_free_cell()
		var p: Vector3 = _cell_to_world(c, 0.0)
		locker_positions.append(p)
		var locker := MeshInstance3D.new()
		if biome == Biome.BUNKER:
			var l_box := BoxMesh.new()
			l_box.size = Vector3(1.1, 2.1, 1.1)
			locker.mesh = l_box
			locker.position = Vector3(p.x, 1.05, p.z)
			locker.material_override = _mat_hd(Color(0.34, 0.48, 0.64), "metal_plate", 0.42, 0.66, Color(0.95, 0.7, 0.2))
		else:
			var bush := SphereMesh.new()
			bush.radius = 1.15
			bush.height = 2.0
			locker.mesh = bush
			locker.position = Vector3(p.x, 0.9, p.z)
			locker.material_override = _mat_hd(Color(0.16, 0.30, 0.18), "cloth", 0.95, 0.0)
		level_root.add_child(locker)
	for f_idx in range(fuse_cells.size()):
		var fp: Vector3 = _cell_to_world(fuse_cells[f_idx], 0.85)
		fuse_positions.append(fp)
		var f_node := Node3D.new()
		f_node.position = fp
		var f_mesh := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.3
		cyl.bottom_radius = 0.3
		cyl.height = 0.85
		f_mesh.mesh = cyl
		f_mesh.material_override = _material(Color(0.25, 0.90, 1.0), true)
		f_node.add_child(f_mesh)
		var f_light := OmniLight3D.new()
		f_light.light_color = Color(0.25, 0.90, 1.0)
		f_light.light_energy = 2.4
		f_light.omni_range = 8.5
		f_light.shadow_enabled = false
		f_node.add_child(f_light)
		level_root.add_child(f_node)
		active_fuses.append(f_node)
	cache_pos_world = _cell_to_world(cache_cell, 0.6)
	cache_node = Node3D.new()
	cache_node.position = cache_pos_world
	var c_mesh := MeshInstance3D.new()
	var c_box := BoxMesh.new()
	c_box.size = Vector3(0.85, 0.65, 0.85)
	c_mesh.mesh = c_box
	c_mesh.material_override = _material(Color(0.98, 0.76, 0.22), true)
	cache_node.add_child(c_mesh)
	var c_light := OmniLight3D.new()
	c_light.light_color = Color(0.98, 0.76, 0.22)
	c_light.light_energy = 2.0
	c_light.omni_range = 7.0
	c_light.shadow_enabled = false
	cache_node.add_child(c_light)
	level_root.add_child(cache_node)
	generator_pos = _cell_to_world(gen_cell, 0.0)
	var gen_mesh := MeshInstance3D.new()
	var g_box := BoxMesh.new()
	g_box.size = Vector3(1.7, 1.5, 1.7)
	gen_mesh.mesh = g_box
	gen_mesh.position = Vector3(generator_pos.x, 0.75, generator_pos.z)
	generator_lamp_mat = _material(Color(0.98, 0.58, 0.14), true)
	gen_mesh.material_override = generator_lamp_mat
	var gen_light := OmniLight3D.new()
	gen_light.position = Vector3(generator_pos.x, 2.2, generator_pos.z)
	gen_light.light_color = Color(0.98, 0.58, 0.14)
	gen_light.light_energy = 2.6
	gen_light.omni_range = 10.0
	gen_light.shadow_enabled = false
	level_root.add_child(gen_light)
	level_root.add_child(gen_mesh)
	exit_pos_world = _cell_to_world(exit_cell, 0.0)
	var exit_mesh := MeshInstance3D.new()
	var e_box := BoxMesh.new()
	e_box.size = Vector3(2.2, 2.8, 0.7)
	exit_mesh.mesh = e_box
	exit_mesh.position = Vector3(exit_pos_world.x, 1.4, exit_pos_world.z)
	exit_mesh.material_override = _material(Color(0.22, 0.95, 0.48), true)
	var exit_light := OmniLight3D.new()
	exit_light.position = Vector3(exit_pos_world.x, 2.5, exit_pos_world.z)
	exit_light.light_color = Color(0.22, 0.95, 0.48)
	exit_light.light_energy = 2.8
	exit_light.omni_range = 11.0
	exit_light.shadow_enabled = false
	level_root.add_child(exit_light)
	level_root.add_child(exit_mesh)
	if biome == Biome.BUNKER:
		_spawn_bunker_features()
		_spawn_notes(2)
	else:
		_spawn_forest_features()
		_spawn_notes(4)
	_setup_level_player(start_cell)
	_spawn_level_enemies()
	if online_enabled and multiplayer.has_multiplayer_peer():
		net_ally_rig = _build_humanoid_rig(_get_skin_by_id("roofer_digger"), "character", "tall")
		net_ally_rig.visible = false
		level_root.add_child(net_ally_rig)
	_apply_graphics_settings()

func _build_walls() -> void:
	var wall_mat := _mat_hd(
		Color(0.30, 0.36, 0.46) if biome == Biome.BUNKER else Color(0.22, 0.28, 0.20),
		"metal_plate" if biome == Biome.BUNKER else "chitin",
		0.48 if biome == Biome.BUNKER else 0.86,
		0.45 if biome == Biome.BUNKER else 0.05,
		Color(0.95, 0.66, 0.22) if biome == Biome.BUNKER else Color(0.30, 0.44, 0.28)
	)
	var trim_mat := _material(Color(0.98, 0.68, 0.18) if biome == Biome.BUNKER else Color(0.40, 0.85, 0.55), true)
	for y in range(MAP_SIZE):
		for x in range(MAP_SIZE):
			if grid[y][x] != 1:
				continue
			var w_pos := _cell_to_world(Vector2i(x, y), 0.0)
			var h: float = 3.4 if biome == Biome.BUNKER else 4.2
			var wall := MeshInstance3D.new()
			var col_size := Vector3(TILE_SIZE, h, TILE_SIZE)
			if biome == Biome.BUNKER:
				var box := BoxMesh.new()
				box.size = Vector3(TILE_SIZE, h, TILE_SIZE)
				wall.mesh = box
			else:
				var trunk := CylinderMesh.new()
				trunk.top_radius = 0.55
				trunk.bottom_radius = 0.92
				trunk.height = h
				wall.mesh = trunk
				col_size = Vector3(1.5, h, 1.5)
			wall.position = Vector3(w_pos.x, h * 0.5, w_pos.z)
			wall.material_override = wall_mat
			level_root.add_child(wall)
			var sb := StaticBody3D.new()
			var col := CollisionShape3D.new()
			var shp := BoxShape3D.new()
			shp.size = col_size
			col.shape = shp
			sb.add_child(col)
			sb.position = wall.position
			level_root.add_child(sb)
			if biome == Biome.BUNKER:
				var touches_floor: bool = false
				for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nc := Vector2i(x, y) + off
					if nc.x >= 0 and nc.y >= 0 and nc.x < MAP_SIZE and nc.y < MAP_SIZE:
						if grid[nc.y][nc.x] == 0:
							touches_floor = true
				if touches_floor:
					var trim := MeshInstance3D.new()
					var t_box := BoxMesh.new()
					t_box.size = Vector3(TILE_SIZE * 0.98, 0.07, TILE_SIZE * 0.98)
					trim.mesh = t_box
					trim.position = Vector3(w_pos.x, 2.35, w_pos.z)
					trim.material_override = trim_mat
					level_root.add_child(trim)

func _build_bunker_shell() -> void:
	var ceil_mi := MeshInstance3D.new()
	var ceil_box := BoxMesh.new()
	ceil_box.size = Vector3(MAP_SIZE * TILE_SIZE, 0.3, MAP_SIZE * TILE_SIZE)
	ceil_mi.mesh = ceil_box
	ceil_mi.position = Vector3(MAP_SIZE * TILE_SIZE * 0.5, 3.55, MAP_SIZE * TILE_SIZE * 0.5)
	ceil_mi.material_override = _mat_hd(Color(0.16, 0.19, 0.25), "metal_plate", 0.7, 0.35)
	level_root.add_child(ceil_mi)
	var panel_mat := _material(Color(0.85, 0.94, 1.0), true)
	var budget: int = _gfx_light_budget()
	var used: int = 0
	for r in level_rooms:
		var rc := _rect_center(r)
		var wp := _cell_to_world(rc, 3.3)
		var panel := MeshInstance3D.new()
		var p_box := BoxMesh.new()
		p_box.size = Vector3(2.6, 0.10, 1.1)
		panel.mesh = p_box
		panel.position = wp
		panel.material_override = panel_mat
		level_root.add_child(panel)
		if used < budget:
			var pl := OmniLight3D.new()
			pl.position = Vector3(wp.x, 2.95, wp.z)
			pl.light_color = Color(0.86, 0.93, 1.0)
			pl.light_energy = 2.3
			pl.omni_range = 12.5
			pl.shadow_enabled = false
			level_root.add_child(pl)
			level_lights.append(pl)
			used += 1
	var pipe_mat := _mat_hd(Color(0.42, 0.38, 0.30), "metal_plate", 0.5, 0.65)
	var props: int = _gfx_prop_budget()
	for i in range(props):
		var pc: Vector2i = _pick_nav_cell()
		var pw := _cell_to_world(pc, 3.15)
		var pipe := MeshInstance3D.new()
		var pb := BoxMesh.new()
		pb.size = Vector3(TILE_SIZE, 0.16, 0.16) if i % 2 == 0 else Vector3(0.16, 0.16, TILE_SIZE)
		pipe.mesh = pb
		pipe.position = pw
		pipe.material_override = pipe_mat
		level_root.add_child(pipe)
	for i in range(maxi(4, props / 2)):
		var cc: Vector2i = _pick_nav_cell()
		var cw := _cell_to_world(cc, 0.0)
		var crate := MeshInstance3D.new()
		var cb := BoxMesh.new()
		cb.size = Vector3(0.9, 0.9, 0.9)
		crate.mesh = cb
		crate.position = Vector3(cw.x + rng.randf_range(-1.0, 1.0), 0.45, cw.z + rng.randf_range(-1.0, 1.0))
		crate.rotation.y = rng.randf_range(0.0, TAU)
		crate.material_override = _mat_hd(Color(0.36, 0.32, 0.24), "cloth", 0.8, 0.1)
		level_root.add_child(crate)
	var strip_mat := _material(Color(0.30, 0.85, 1.0), true)
	for k in range(1, 5):
		var marker := MeshInstance3D.new()
		var m_box := BoxMesh.new()
		m_box.size = Vector3(0.3, 0.06, 1.4)
		marker.mesh = m_box
		marker.position = _cell_to_world(Vector2i(1, 1 + k), 0.03)
		marker.material_override = strip_mat
		level_root.add_child(marker)

func _build_forest_shell() -> void:
	var rock_mat := _mat_hd(Color(0.30, 0.32, 0.33), "chitin", 0.9, 0.05)
	var moss_mat := _mat_hd(Color(0.18, 0.32, 0.20), "cloth", 0.95, 0.0)
	var props: int = _gfx_prop_budget()
	for i in range(props):
		var rc: Vector2i = _pick_nav_cell()
		var rw := _cell_to_world(rc, 0.0)
		var rock := MeshInstance3D.new()
		var rs := SphereMesh.new()
		rs.radius = rng.randf_range(0.4, 0.9)
		rs.height = rs.radius * 1.5
		rock.mesh = rs
		rock.position = Vector3(rw.x + rng.randf_range(-1.2, 1.2), rs.radius * 0.5, rw.z + rng.randf_range(-1.2, 1.2))
		rock.scale = Vector3(1.0, 0.7, 1.1)
		rock.material_override = rock_mat
		level_root.add_child(rock)
	for i in range(props):
		var mc: Vector2i = _pick_nav_cell()
		var mw := _cell_to_world(mc, 0.02)
		var moss := MeshInstance3D.new()
		var mb := BoxMesh.new()
		mb.size = Vector3(rng.randf_range(1.4, 3.0), 0.04, rng.randf_range(1.4, 3.0))
		moss.mesh = mb
		moss.position = mw
		moss.rotation.y = rng.randf_range(0.0, TAU)
		moss.material_override = moss_mat
		level_root.add_child(moss)
	for i in range(maxi(3, props / 3)):
		var lc: Vector2i = _pick_nav_cell()
		var lw := _cell_to_world(lc, 0.35)
		var log_mi := MeshInstance3D.new()
		var caps := CapsuleMesh.new()
		caps.radius = 0.32
		caps.height = 3.2
		log_mi.mesh = caps
		log_mi.position = lw
		log_mi.rotation = Vector3(0.0, rng.randf_range(0.0, TAU), PI * 0.5)
		log_mi.material_override = _mat_hd(Color(0.24, 0.20, 0.15), "chitin", 0.92, 0.02)
		level_root.add_child(log_mi)
	if _gfx_particles():
		var fly_mat := _material(Color(0.75, 1.0, 0.55), true)
		for i in range(24):
			var fc: Vector2i = _pick_nav_cell()
			var fw := _cell_to_world(fc, rng.randf_range(0.7, 2.4))
			var fly := MeshInstance3D.new()
			var fs := SphereMesh.new()
			fs.radius = 0.035
			fs.height = 0.07
			fly.mesh = fs
			fly.position = fw
			fly.material_override = fly_mat
			level_root.add_child(fly)
	var moon := OmniLight3D.new()
	moon.position = _cell_to_world(Vector2i(7, 7), 6.0)
	moon.light_color = Color(0.55, 0.72, 0.95)
	moon.light_energy = 1.5
	moon.omni_range = 34.0
	moon.shadow_enabled = false
	level_root.add_child(moon)
	level_lights.append(moon)

# ============================================================================
#  ФИЧИ БУНКЕРА: ГАЗ, МАСКИ, РУБИЛЬНИКИ, КАМЕРЫ, ТЕРМИНАЛЫ
# ============================================================================
func _spawn_bunker_features() -> void:
	for i in range(3):
		var c: Vector2i = _pick_free_cell()
		var p: Vector3 = _cell_to_world(c, 0.0)
		var root := Node3D.new()
		root.position = p
		level_root.add_child(root)
		var tank := MeshInstance3D.new()
		var tc := CapsuleMesh.new()
		tc.radius = 0.28
		tc.height = 1.3
		tank.mesh = tc
		tank.position = Vector3(0.0, 0.65, 0.0)
		tank.material_override = _mat_hd(Color(0.45, 0.52, 0.40), "metal_plate", 0.45, 0.6)
		root.add_child(tank)
		var cloud_mat := StandardMaterial3D.new()
		cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cloud_mat.albedo_color = Color(0.48, 0.95, 0.45, 0.20)
		cloud_mat.emission_enabled = true
		cloud_mat.emission = Color(0.35, 0.9, 0.4)
		cloud_mat.emission_energy_multiplier = 0.7
		cloud_mat.roughness = 0.95
		var cloud := MeshInstance3D.new()
		var cs := SphereMesh.new()
		cs.radius = 1.7
		cs.height = 3.0
		cloud.mesh = cs
		cloud.position = Vector3(0.0, 1.1, 0.0)
		cloud.material_override = cloud_mat
		root.add_child(cloud)
		var gl := OmniLight3D.new()
		gl.light_color = Color(0.45, 0.95, 0.45)
		gl.light_energy = 1.7
		gl.omni_range = 6.0
		gl.shadow_enabled = false
		gl.position = Vector3(0.0, 1.2, 0.0)
		root.add_child(gl)
		var valve := Node3D.new()
		valve.position = Vector3(0.42, 1.05, 0.0)
		root.add_child(valve)
		var wheel := MeshInstance3D.new()
		var tor := TorusMesh.new()
		tor.inner_radius = 0.12
		tor.outer_radius = 0.19
		wheel.mesh = tor
		wheel.rotation.x = PI * 0.5
		wheel.material_override = _material(Color(0.95, 0.35, 0.25), true)
		valve.add_child(wheel)
		gas_vents.append({"node": root, "pos": p, "active": true, "cloud": cloud, "light": gl, "valve": valve})
	for i in range(2):
		var mc: Vector2i = _pick_free_cell()
		var mp: Vector3 = _cell_to_world(mc, 0.7)
		var mask := Node3D.new()
		mask.position = mp
		var mm := MeshInstance3D.new()
		var mb := BoxMesh.new()
		mb.size = Vector3(0.42, 0.34, 0.3)
		mm.mesh = mb
		mm.material_override = _material(Color(0.30, 0.85, 0.95), true)
		mask.add_child(mm)
		var filt := MeshInstance3D.new()
		var fc := CylinderMesh.new()
		fc.top_radius = 0.09
		fc.bottom_radius = 0.09
		fc.height = 0.16
		filt.mesh = fc
		filt.position = Vector3(0.0, -0.05, -0.2)
		filt.rotation.x = PI * 0.5
		filt.material_override = _mat_hd(Color(0.25, 0.28, 0.32), "metal_plate", 0.5, 0.5)
		mask.add_child(filt)
		var ml := OmniLight3D.new()
		ml.light_color = Color(0.30, 0.85, 0.95)
		ml.light_energy = 1.5
		ml.omni_range = 5.0
		ml.shadow_enabled = false
		mask.add_child(ml)
		level_root.add_child(mask)
		gas_mask_pickups.append(mask)
	for i in range(2):
		var bc: Vector2i = _pick_free_cell()
		var bp: Vector3 = _cell_to_world(bc, 0.0)
		var br := Node3D.new()
		br.position = bp
		level_root.add_child(br)
		var box := MeshInstance3D.new()
		var bb := BoxMesh.new()
		bb.size = Vector3(0.6, 0.9, 0.35)
		box.mesh = bb
		box.position = Vector3(0.0, 1.1, 0.0)
		box.material_override = _mat_hd(Color(0.30, 0.34, 0.40), "metal_plate", 0.4, 0.7)
		br.add_child(box)
		var lever := MeshInstance3D.new()
		var lb := BoxMesh.new()
		lb.size = Vector3(0.09, 0.34, 0.09)
		lever.mesh = lb
		lever.position = Vector3(0.0, 1.2, -0.22)
		lever.material_override = _material(Color(0.98, 0.78, 0.2), true)
		br.add_child(lever)
		sector_breakers.append({"node": br, "pos": bp, "on": true, "lever": lever})
	for i in range(3):
		var cc: Vector2i = _pick_free_cell()
		var cp: Vector3 = _cell_to_world(cc, 0.0)
		var cam_root := Node3D.new()
		cam_root.position = Vector3(cp.x, 3.0, cp.z)
		level_root.add_child(cam_root)
		var mount := MeshInstance3D.new()
		var mb2 := BoxMesh.new()
		mb2.size = Vector3(0.14, 0.4, 0.14)
		mount.mesh = mb2
		mount.position = Vector3(0.0, 0.2, 0.0)
		mount.material_override = _mat_hd(Color(0.28, 0.30, 0.34), "metal_plate", 0.4, 0.7)
		cam_root.add_child(mount)
		var head := Node3D.new()
		cam_root.add_child(head)
		var body := MeshInstance3D.new()
		var bb2 := BoxMesh.new()
		bb2.size = Vector3(0.24, 0.2, 0.5)
		body.mesh = bb2
		body.position = Vector3(0.0, 0.0, -0.18)
		body.material_override = _mat_hd(Color(0.20, 0.22, 0.26), "metal_plate", 0.35, 0.8)
		head.add_child(body)
		var lens := MeshInstance3D.new()
		var ls := SphereMesh.new()
		ls.radius = 0.07
		ls.height = 0.14
		lens.mesh = ls
		lens.position = Vector3(0.0, 0.0, -0.44)
		var lens_mat := _material(Color(1.0, 0.25, 0.25), true)
		lens.material_override = lens_mat
		head.add_child(lens)
		sec_cameras.append({"node": cam_root, "head": head, "pos": cp, "yaw": rng.randf_range(0.0, TAU), "mat": lens_mat})
	for i in range(2):
		var tc2: Vector2i = _pick_free_cell()
		var tp: Vector3 = _cell_to_world(tc2, 0.0)
		var term := Node3D.new()
		term.position = tp
		level_root.add_child(term)
		var stand := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(0.7, 1.1, 0.5)
		stand.mesh = sb
		stand.position = Vector3(0.0, 0.55, 0.0)
		stand.material_override = _mat_hd(Color(0.26, 0.30, 0.36), "metal_plate", 0.4, 0.65)
		term.add_child(stand)
		var scr_mat := _material(Color(0.35, 0.95, 0.85), true)
		var scr := MeshInstance3D.new()
		var scb := BoxMesh.new()
		scb.size = Vector3(0.55, 0.36, 0.05)
		scr.mesh = scb
		scr.position = Vector3(0.0, 1.15, -0.2)
		scr.rotation.x = deg_to_rad(-18.0)
		scr.material_override = scr_mat
		term.add_child(scr)
		terminals.append({"node": term, "pos": tp, "used": false, "mat": scr_mat})

# ============================================================================
#  ФИЧИ ЛЕСА: КОСТРЫ, КАПКАНЫ, ЯГОДЫ + ЗАПИСКИ В ОБОИХ БИОМАХ
# ============================================================================
func _spawn_forest_features() -> void:
	for r in level_rooms:
		var c := _rect_center(r)
		var p := _cell_to_world(c, 0.0)
		var fire := Node3D.new()
		fire.position = p
		level_root.add_child(fire)
		for k in range(5):
			var stone := MeshInstance3D.new()
			var ss := SphereMesh.new()
			ss.radius = 0.16
			ss.height = 0.28
			stone.mesh = ss
			var a: float = float(k) * TAU / 5.0
			stone.position = Vector3(cos(a) * 0.55, 0.1, sin(a) * 0.55)
			stone.material_override = _mat_hd(Color(0.32, 0.33, 0.34), "chitin", 0.9, 0.04)
			fire.add_child(stone)
		var logs := MeshInstance3D.new()
		var lc := CapsuleMesh.new()
		lc.radius = 0.11
		lc.height = 0.9
		logs.mesh = lc
		logs.position = Vector3(0.0, 0.16, 0.0)
		logs.rotation = Vector3(0.0, 0.5, PI * 0.5)
		logs.material_override = _mat_hd(Color(0.22, 0.18, 0.14), "chitin", 0.9, 0.0)
		fire.add_child(logs)
		var flame := MeshInstance3D.new()
		var fs := SphereMesh.new()
		fs.radius = 0.32
		fs.height = 0.8
		flame.mesh = fs
		flame.position = Vector3(0.0, 0.5, 0.0)
		flame.material_override = _material(Color(1.0, 0.55, 0.15), true)
		flame.visible = false
		fire.add_child(flame)
		var fl := OmniLight3D.new()
		fl.light_color = Color(1.0, 0.62, 0.25)
		fl.light_energy = 3.4
		fl.omni_range = 11.0
		fl.shadow_enabled = false
		fl.position = Vector3(0.0, 0.9, 0.0)
		fl.visible = false
		fire.add_child(fl)
		campfires.append({"node": fire, "pos": p, "lit": false, "fuel": 0.0, "flame": flame, "light": fl})
	for i in range(5):
		var tc: Vector2i = _pick_free_cell()
		var tp: Vector3 = _cell_to_world(tc, 0.0)
		var trap := Node3D.new()
		trap.position = tp
		level_root.add_child(trap)
		var base := MeshInstance3D.new()
		var bb := BoxMesh.new()
		bb.size = Vector3(0.6, 0.06, 0.6)
		base.mesh = bb
		base.position = Vector3(0.0, 0.04, 0.0)
		base.material_override = _mat_hd(Color(0.34, 0.30, 0.26), "metal_plate", 0.6, 0.6)
		trap.add_child(base)
		var jaw_l := MeshInstance3D.new()
		var jb := BoxMesh.new()
		jb.size = Vector3(0.08, 0.3, 0.55)
		jaw_l.mesh = jb
		jaw_l.position = Vector3(-0.24, 0.18, 0.0)
		jaw_l.material_override = _mat_hd(Color(0.50, 0.48, 0.44), "metal_plate", 0.4, 0.8)
		trap.add_child(jaw_l)
		var jaw_r := MeshInstance3D.new()
		jaw_r.mesh = jb
		jaw_r.position = Vector3(0.24, 0.18, 0.0)
		jaw_r.material_override = jaw_l.material_override
		trap.add_child(jaw_r)
		traps.append({"node": trap, "pos": tp, "armed": true, "jl": jaw_l, "jr": jaw_r})
	for i in range(6):
		var bc: Vector2i = _pick_free_cell()
		var bp: Vector3 = _cell_to_world(bc, 0.0)
		var bush := Node3D.new()
		bush.position = bp
		level_root.add_child(bush)
		var leaves := MeshInstance3D.new()
		var ls2 := SphereMesh.new()
		ls2.radius = 0.6
		ls2.height = 1.0
		leaves.mesh = ls2
		leaves.position = Vector3(0.0, 0.5, 0.0)
		leaves.material_override = _mat_hd(Color(0.16, 0.32, 0.20), "cloth", 0.95, 0.0)
		bush.add_child(leaves)
		var safe: bool = rng.randf() < 0.6
		var berry_mat := _material(Color(0.30, 0.55, 0.95) if safe else Color(0.95, 0.25, 0.25), true)
		for k in range(4):
			var berry := MeshInstance3D.new()
			var bs := SphereMesh.new()
			bs.radius = 0.07
			bs.height = 0.14
			berry.mesh = bs
			var a2: float = float(k) * TAU / 4.0
			berry.position = Vector3(cos(a2) * 0.45, 0.62 + sin(a2) * 0.14, sin(a2) * 0.45)
			berry.material_override = berry_mat
			bush.add_child(berry)
		bush.set_meta("safe", safe)
		forage_nodes.append(bush)

func _spawn_notes(count: int) -> void:
	for i in range(count):
		var nc: Vector2i = _pick_free_cell()
		var np: Vector3 = _cell_to_world(nc, 0.0)
		var note := Node3D.new()
		note.position = np
		level_root.add_child(note)
		var paper := MeshInstance3D.new()
		var pb := BoxMesh.new()
		pb.size = Vector3(0.34, 0.02, 0.46)
		paper.mesh = pb
		paper.position = Vector3(0.0, 0.42, 0.0)
		paper.rotation = Vector3(deg_to_rad(-12.0), rng.randf_range(0.0, TAU), 0.0)
		paper.material_override = _material(Color(0.95, 0.92, 0.78), true)
		note.add_child(paper)
		var nl := OmniLight3D.new()
		nl.light_color = Color(0.95, 0.92, 0.72)
		nl.light_energy = 0.9
		nl.omni_range = 3.4
		nl.shadow_enabled = false
		nl.position = Vector3(0.0, 0.6, 0.0)
		note.add_child(nl)
		notes.append({
			"node": note, "pos": np, "read": false,
			"text": NOTE_TEXTS[rng.randi_range(0, NOTE_TEXTS.size() - 1)]
		})

# ============================================================================
#  СЕТКА, СПАВН, ИГРОК, ВРАГИ
# ============================================================================
func _cell_to_world(cell: Vector2i, y_offset: float) -> Vector3:
	return Vector3((float(cell.x) + 0.5) * TILE_SIZE, y_offset, (float(cell.y) + 0.5) * TILE_SIZE)

func _world_to_cell(pos: Vector3) -> Vector2i:
	return Vector2i(
		clampi(int(floor(pos.x / TILE_SIZE)), 0, MAP_SIZE - 1),
		clampi(int(floor(pos.z / TILE_SIZE)), 0, MAP_SIZE - 1)
	)

func _pick_free_cell() -> Vector2i:
	if free_cells.is_empty():
		for y in range(1, MAP_SIZE - 1):
			for x in range(1, MAP_SIZE - 1):
				if grid[y][x] == 0:
					return Vector2i(x, y)
		return Vector2i(1, 1)
	var idx: int = rng.randi_range(0, free_cells.size() - 1)
	var c: Vector2i = free_cells[idx]
	free_cells.remove_at(idx)
	return c

func _pick_nav_cell() -> Vector2i:
	if nav_free_cells.is_empty():
		return Vector2i(1, 1)
	return nav_free_cells[rng.randi_range(0, nav_free_cells.size() - 1)]

func _pick_enemy_spawn_cell() -> Vector2i:
	for attempt in range(24):
		if free_cells.is_empty():
			break
		var c: Vector2i = _pick_free_cell()
		if c.distance_to(Vector2i(1, 1)) >= 6.0:
			return c
	var best := Vector2i(MAP_SIZE - 2, MAP_SIZE - 2)
	var best_d: float = -1.0
	for y in range(1, MAP_SIZE - 1):
		for x in range(1, MAP_SIZE - 1):
			if grid[y][x] == 0:
				var d: float = Vector2(float(x), float(y)).distance_to(Vector2(1.0, 1.0))
				if d > best_d:
					best_d = d
					best = Vector2i(x, y)
	return best

func _setup_level_player(start_cell: Vector2i) -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = _cell_to_world(start_cell, 1.15)
	level_root.add_child(player)
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.40
	cap.height = 1.75
	col.shape = cap
	player.add_child(col)
	head = Node3D.new()
	head.position = Vector3(0.0, 0.65, 0.0)
	player.add_child(head)
	camera = Camera3D.new()
	camera.fov = fov_setting
	camera.near = 0.08
	head.add_child(camera)
	camera.make_current()
	flashlight = SpotLight3D.new()
	flashlight.position = Vector3(0.18, -0.14, -0.1)
	flashlight.spot_range = 28.0 + float(upgrades.get("flash", 1)) * 2.5
	flashlight.spot_angle = 46.0
	flashlight.light_energy = 5.5
	flashlight.light_color = Color(1.0, 0.96, 0.86)
	flashlight.shadow_enabled = _gfx_shadows()
	camera.add_child(flashlight)

func _spawn_level_enemies() -> void:
	var diff_cfg: Dictionary = DIFFICULTY_CONFIG.get(difficulty, DIFFICULTY_CONFIG[Difficulty.NORMAL])
	if biome == Biome.BUNKER:
		var guard_count: int = 1 + (1 if rng.randf() < 0.45 else 0)
		for i in range(guard_count):
			_add_enemy("guard", "tall", _get_skin_by_id(selected_guard_skin), diff_cfg)
	else:
		_add_enemy("monster", "tall", _get_skin_by_id(selected_monster_skin), diff_cfg)
		if difficulty == Difficulty.NIGHTMARE:
			_add_enemy("monster", "fast", _get_skin_by_id(selected_monster_skin), diff_cfg)

func _add_enemy(p_kind: String, p_arch: String, unit_skin: Dictionary, diff_cfg: Dictionary) -> void:
	var m := MonsterUnit.new()
	var rig: Node3D = _build_humanoid_rig(unit_skin, p_kind, p_arch)
	m.setup(p_arch, p_kind, unit_skin, rig, is_mobile_device, diff_cfg)
	var cell: Vector2i = _pick_enemy_spawn_cell()
	m.position = _cell_to_world(cell, 1.15)
	level_root.add_child(m)
	m.last_pos = m.global_position
	monsters.append(m)

# ============================================================================
#  СИСТЕМЫ БУНКЕРА: ГАЗ, КАМЕРЫ, РУБИЛЬНИКИ
# ============================================================================
func _update_bunker_systems(delta: float) -> void:
	if gas_overlay == null:
		return
	if biome != Biome.BUNKER or player == null or not is_instance_valid(player):
		gas_overlay.color.a = lerpf(gas_overlay.color.a, 0.0, clampf(delta * 3.0, 0.0, 1.0))
		return
	var in_gas: bool = false
	for v in gas_vents:
		if not bool(v.get("active", false)):
			continue
		var cloud := v.get("cloud") as MeshInstance3D
		if cloud != null and is_instance_valid(cloud):
			var s: float = 1.0 + sin(world_clock * 1.6) * 0.07
			cloud.scale = Vector3(s, 1.0 + sin(world_clock * 1.1) * 0.05, s)
		var vp: Vector3 = v["pos"]
		if player.global_position.distance_to(vp) < 3.2:
			in_gas = true
	if in_gas and gas_mask_timer <= 0.0:
		hp = maxf(0.0, hp - delta * 4.2)
		stamina = maxf(0.0, stamina - delta * 9.0)
		noise_percent = maxf(noise_percent, 48.0)
		gas_overlay.color.a = lerpf(gas_overlay.color.a, 0.30, clampf(delta * 4.0, 0.0, 1.0))
		if rng.randf() < delta * 0.7:
			_set_status("УТЕЧКА ГАЗА! Маска или вентиль [G].", 1.6)
			_alert_nearest_enemies(player.global_position, 12.0)
	else:
		gas_overlay.color.a = lerpf(gas_overlay.color.a, 0.0, clampf(delta * 3.0, 0.0, 1.0))
	for c in sec_cameras:
		var head_n := c.get("head") as Node3D
		if head_n == null or not is_instance_valid(head_n):
			continue
		var yaw: float = float(c["yaw"]) + delta * 0.55
		c["yaw"] = yaw
		head_n.rotation.y = yaw
		var cp: Vector3 = c["pos"]
		var to_p: Vector3 = player.global_position - cp
		to_p.y = 0.0
		var dist: float = to_p.length()
		var seen: bool = false
		if not hiding and dist < 13.0 and dist > 0.2:
			var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
			if fwd.dot(to_p.normalized()) > 0.72:
				seen = true
		var lm := c.get("mat") as StandardMaterial3D
		if lm != null:
			lm.emission = Color(1.0, 0.2, 0.2) if seen else Color(0.35, 0.9, 0.4)
			lm.albedo_color = lm.emission
		if seen and camera_alarm <= 0.0:
			camera_alarm = 7.0
			_set_status("КАМЕРА ЗАФИКСИРОВАЛА ВАС! Охрана поднята.", 2.6)
			scare_burst = 0.4
			for m in monsters:
				if m != null and is_instance_valid(m) and m.is_guard:
					m.last_known = player.global_position
					m.has_last_known = true
					m.alert = 100.0
					m.ai_state = MonsterUnit.ST_CHASE
					m.alarm_timer = 9.0

# ============================================================================
#  СИСТЕМЫ ЛЕСА: ХОЛОД, КОСТРЫ, КАПКАНЫ, ЗАПАХ
# ============================================================================
func _update_survival_systems(delta: float) -> void:
	if cold_overlay == null:
		return
	if biome != Biome.DEAD_FOREST or player == null or not is_instance_valid(player):
		cold_overlay.color.a = lerpf(cold_overlay.color.a, 0.0, clampf(delta * 3.0, 0.0, 1.0))
		warmth = 100.0
		return
	var near_fire: bool = false
	for f in campfires:
		var lit: bool = bool(f.get("lit", false))
		var flame := f.get("flame") as MeshInstance3D
		var fl := f.get("light") as OmniLight3D
		if lit:
			var fuel: float = float(f["fuel"]) - delta
			f["fuel"] = fuel
			if fuel <= 0.0:
				f["lit"] = false
				if flame != null and is_instance_valid(flame):
					flame.visible = false
				if fl != null and is_instance_valid(fl):
					fl.visible = false
			else:
				if flame != null and is_instance_valid(flame):
					var fs: float = 1.0 + sin(world_clock * 11.0) * 0.16
					flame.scale = Vector3(fs, 1.0 + sin(world_clock * 14.0) * 0.22, fs)
				if fl != null and is_instance_valid(fl):
					fl.light_energy = 3.0 + sin(world_clock * 13.0) * 0.7
				var fp: Vector3 = f["pos"]
				if player.global_position.distance_to(fp) < 4.6:
					near_fire = true
	if near_fire:
		warmth = minf(100.0, warmth + delta * 9.0)
		stamina = minf(100.0, stamina + delta * 4.0)
	else:
		warmth = maxf(0.0, warmth - delta * 1.7)
	if warmth < 25.0:
		hp = maxf(0.0, hp - delta * 1.15)
		cold_overlay.color.a = lerpf(cold_overlay.color.a, 0.34 * (1.0 - warmth / 25.0), clampf(delta * 2.5, 0.0, 1.0))
		if rng.randf() < delta * 0.35:
			_set_status("Вы замерзаете. Найдите костёр и разожгите его флэром.", 2.0)
	else:
		cold_overlay.color.a = lerpf(cold_overlay.color.a, 0.0, clampf(delta * 2.5, 0.0, 1.0))
	for t in traps:
		if not bool(t.get("armed", false)):
			continue
		var tp: Vector3 = t["pos"]
		if player.global_position.distance_to(tp) < 1.35 and not hiding:
			t["armed"] = false
			var jl := t.get("jl") as Node3D
			var jr := t.get("jr") as Node3D
			if jl != null and is_instance_valid(jl):
				jl.rotation.z = deg_to_rad(-72.0)
			if jr != null and is_instance_valid(jr):
				jr.rotation.z = deg_to_rad(72.0)
			hp = maxf(0.0, hp - 14.0)
			bleeding = true
			trap_slow_timer = 3.5
			blood_alpha = 0.7
			camera_shake = 0.6
			scare_burst = 0.5
			_set_status("КАПКАН! Нога повреждена, вы кровоточите.", 2.6)
			_alert_nearest_enemies(player.global_position, 22.0)
	scent_timer -= delta
	if bleeding and scent_timer <= 0.0:
		scent_timer = 1.2
		scent_trail.append(player.global_position)
		if scent_trail.size() > 24:
			scent_trail.remove_at(0)

func _update_random_events(delta: float) -> void:
	event_timer -= delta
	if event_timer <= 0.0:
		event_timer = rng.randf_range(22.0, 34.0)
		if biome == Biome.BUNKER and rng.randf() < 0.42:
			blackout_timer = 2.6
			_set_status("Скачок питания! Свет мигает.", 2.4)
		else:
			_alert_nearest_enemies(player.global_position if player != null else Vector3.ZERO, 14.0)
			_set_status("Шум в секторе! Враги насторожились.", 2.4)

# ============================================================================
#  ИГРОК
# ============================================================================
func _update_player(delta: float) -> void:
	is_sprinting_now = false
	if player == null or not is_instance_valid(player):
		return
	if hiding:
		hide_timer += delta
		player.global_position = player.global_position.lerp(hide_anchor_pos, clampf(delta * 10.0, 0.0, 1.0))
		noise_percent = 0.0
		stamina = minf(100.0, stamina + delta * 20.0)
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
	var want_sprint: bool = (sprint_pressed or Input.is_key_pressed(KEY_SHIFT)) and input_vec.length() > 0.15 and stamina > 3.0 and not crouch_pressed
	var speed: float = 4.8
	if crouch_pressed:
		speed = 2.3
	elif dash_timer > 0.0:
		speed = 12.0
		is_sprinting_now = true
	elif want_sprint:
		speed = 8.0
		is_sprinting_now = true
	if trap_slow_timer > 0.0:
		speed *= 0.55
	if biome == Biome.DEAD_FOREST and warmth < 25.0:
		speed *= 0.85
	if pinned_timer > 0.0:
		speed = 0.35
		input_vec *= 0.2
	var forward: Vector3 = -player.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right: Vector3 = player.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()
	var wish_dir: Vector3 = (forward * input_vec.y + right * input_vec.x)
	if wish_dir.length() > 1.0:
		wish_dir = wish_dir.normalized()
	player.velocity.x = lerpf(player.velocity.x, wish_dir.x * speed, clampf(delta * 14.0, 0.0, 1.0))
	player.velocity.z = lerpf(player.velocity.z, wish_dir.z * speed, clampf(delta * 14.0, 0.0, 1.0))
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()
	var adrenaline_mul: float = 1.35 if hp < 30.0 else 1.0
	if is_sprinting_now:
		stamina = maxf(0.0, stamina - delta * 21.0)
		if stamina <= 0.5:
			sprint_pressed = false
			if action_sprint != null:
				action_sprint.text = "СПРИНТ [SHIFT]"
	else:
		stamina = minf(100.0, stamina + delta * (17.0 if crouch_pressed else 13.5) * adrenaline_mul)
	var stealth_lv: int = int(upgrades.get("stealth", 1))
	var base_noise: float = wish_dir.length() * (85.0 if is_sprinting_now else (10.0 if crouch_pressed else 36.0))
	noise_percent = clampf(base_noise * maxf(0.45, 1.0 - (stealth_lv - 1) * 0.10), 0.0, 100.0)
	if wish_dir.length() > 0.15:
		step_timer -= delta * (1.65 if is_sprinting_now else (0.75 if crouch_pressed else 1.0))
		if step_timer <= 0.0:
			step_timer = 0.44
			_play_step()
			if noise_percent > 35.0:
				_alert_nearest_enemies(player.global_position, 10.0 + noise_percent * 0.06)
	if camera != null:
		var target_fov: float = fov_setting + (6.5 if is_sprinting_now else 0.0)
		camera.fov = lerpf(camera.fov, target_fov, clampf(delta * 10.0, 0.0, 1.0))
		var shake_offset := Vector3.ZERO
		if camera_shake > 0.01 and camera_shake_enabled:
			shake_offset = Vector3(
				rng.randf_range(-1.0, 1.0) * camera_shake * 0.055,
				rng.randf_range(-1.0, 1.0) * camera_shake * 0.055,
				0.0
			)
		var bob_y: float = sin(world_clock * (13.5 if is_sprinting_now else 7.2)) * (0.045 if is_sprinting_now else 0.03) * wish_dir.length()
		var target_head_y: float = 0.25 if crouch_pressed else 0.65
		head.position.y = lerpf(head.position.y, target_head_y + bob_y, clampf(delta * 11.0, 0.0, 1.0))
		camera.position = camera.position.lerp(shake_offset, clampf(delta * 16.0, 0.0, 1.0))

# ============================================================================
#  ИИ: ОХРАННИК ЛОВИТ СРАЗУ, МОНСТР ИДЁТ ПО ЗАПАХУ
# ============================================================================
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
		m.path_refresh = maxf(0.0, m.path_refresh - delta)
		if m.core_mat != null:
			var pulse_c: float = 1.6 + sin(m.anim_clock * (12.0 if m.ai_state == MonsterUnit.ST_CHASE else 4.0)) * 1.1
			m.core_mat.emission_energy_multiplier = maxf(0.5, pulse_c)
		if m.stun_timer > 0.0:
			m.stun_timer = maxf(0.0, m.stun_timer - delta)
			m.velocity.x = 0.0
			m.velocity.z = 0.0
			m.velocity.y = -22.0 * delta if not m.is_on_floor() else 0.0
			m.move_and_slide()
			_animate_humanoid_rig(m.rig, m.anim_clock, 0.0, false, m.kind == "monster", "stun", delta)
			m.update_spatial_audio(delta, sfx_enabled)
			continue
		var to_player: Vector3 = player.global_position - m.global_position
		var dist: float = to_player.length()
		closest_dist = minf(closest_dist, dist)
		var forward_cam: Vector3 = -camera.global_transform.basis.z if camera != null else Vector3.FORWARD
		var dir_from_cam: Vector3 = (m.global_position - camera.global_position).normalized() if camera != null else Vector3.FORWARD
		m.lit_by_player = flashlight_on and battery > 1.0 and dist < 14.0 and forward_cam.dot(dir_from_cam) > 0.78
		var eff_range: float = m.detect_range
		if sector_dark and not flashlight_on:
			eff_range *= 0.55
		if m.lit_by_player:
			eff_range *= 1.25
		var can_see: bool = false
		if not hiding and dist <= eff_range:
			var flat_dir: Vector3 = Vector3(to_player.x, 0.0, to_player.z).normalized()
			var m_fwd: Vector3 = -m.global_transform.basis.z
			m_fwd.y = 0.0
			m_fwd = m_fwd.normalized()
			var cone: float = VIEW_CONE_COS if dist > 3.2 else -0.35
			if m_fwd.dot(flat_dir) >= cone:
				can_see = true
		if can_see:
			m.last_known = player.global_position
			m.has_last_known = true
			if m.instant_chase:
				m.alert = 100.0
				m.ai_state = MonsterUnit.ST_CHASE
				if m.alarm_timer <= 0.0:
					m.alarm_timer = 9.0
					scare_burst = 0.45
					_set_status("ОХРАННИК ВАС УВИДЕЛ — ОН ИДЁТ НАПРЯМУЮ!", 2.4)
					_alert_nearest_enemies(player.global_position, 28.0)
			else:
				m.alert = minf(100.0, m.alert + delta * (56.0 + (1.0 - dist / maxf(1.0, eff_range)) * 65.0))
				if m.alert >= 50.0 or dist < 5.0:
					m.ai_state = MonsterUnit.ST_CHASE
				else:
					m.ai_state = MonsterUnit.ST_SUSPECT
		else:
			m.alert = maxf(0.0, m.alert - delta * (10.0 if m.instant_chase else 18.0))
			if m.ai_state == MonsterUnit.ST_CHASE:
				m.ai_state = MonsterUnit.ST_SEARCH
				m.search_timer = 8.0 if m.instant_chase else 5.0
		if m.kind == "monster" and not can_see and not scent_trail.is_empty():
			var newest: Vector3 = scent_trail[scent_trail.size() - 1]
			if m.global_position.distance_to(newest) < 26.0:
				m.last_known = newest
				m.has_last_known = true
				if m.ai_state == MonsterUnit.ST_PATROL:
					m.ai_state = MonsterUnit.ST_SEARCH
					m.search_timer = 6.0
		if m.freeze_timer > 0.0:
			m.freeze_timer = maxf(0.0, m.freeze_timer - delta)
			m.velocity = Vector3.ZERO
			m.move_and_slide()
			_animate_humanoid_rig(m.rig, m.anim_clock, 0.0, false, false, "freeze", delta)
			m.update_spatial_audio(delta, sfx_enabled)
			continue
		if m.retreat_timer > 0.0:
			m.retreat_timer = maxf(0.0, m.retreat_timer - delta)
			var away_dir: Vector3 = (m.global_position - player.global_position)
			away_dir.y = 0.0
			away_dir = away_dir.normalized()
			m.velocity.x = away_dir.x * (m.patrol_speed * 1.1)
			m.velocity.z = away_dir.z * (m.patrol_speed * 1.1)
			m.face_yaw(atan2(away_dir.x, away_dir.z), delta, 7.0)
			m.move_and_slide()
			_animate_humanoid_rig(m.rig, m.anim_clock, m.velocity.length(), false, false, "retreat", delta)
			m.update_spatial_audio(delta, sfx_enabled)
			continue
		if m.kind == "roofer" and m.lit_by_player and m.freeze_cd <= 0.0 and dist < 11.0:
			m.freeze_timer = 1.35
			m.freeze_cd = 4.5
			continue
		if m.kind == "digger" and m.lit_by_player and m.ai_state != MonsterUnit.ST_CHASE and dist < 7.5:
			m.retreat_timer = 1.6
			continue
		if (m.kind == "roofer" or m.kind == "monster") and m.ai_state == MonsterUnit.ST_CHASE and dist < 5.6 and dist > 2.0 and m.leap_cd <= 0.0:
			m.leap_time = 0.36
			m.leap_cd = 3.4
			m.velocity.y = 5.8
		if m.leap_time > 0.0:
			m.leap_time = maxf(0.0, m.leap_time - delta)
		var goal_pos: Vector3 = m.global_position
		var move_spd: float = m.patrol_speed
		match m.ai_state:
			MonsterUnit.ST_CHASE:
				goal_pos = player.global_position
				move_spd = m.chase_speed * (1.38 if m.leap_time > 0.0 else 1.0)
				var ahead: Vector3 = m.global_position + to_player.normalized() * 1.6
				var ahead_cell: Vector2i = _world_to_cell(ahead)
				var blocked: bool = grid[ahead_cell.y][ahead_cell.x] == 1
				if blocked or m.stuck_timer > 0.5:
					if m.path_refresh <= 0.0:
						_compute_monster_path(m, player.global_position)
						m.path_refresh = 0.55
					if not m.path.is_empty() and m.path_index < m.path.size():
						var cp2: Vector2 = m.path[m.path_index]
						goal_pos = Vector3(cp2.x, m.global_position.y, cp2.y)
						if Vector2(m.global_position.x, m.global_position.z).distance_to(cp2) < 1.0:
							m.path_index += 1
				else:
					m.path = PackedVector2Array()
			MonsterUnit.ST_SUSPECT, MonsterUnit.ST_SEARCH:
				move_spd = m.patrol_speed * 1.25
				if m.has_last_known:
					goal_pos = m.last_known
				if m.ai_state == MonsterUnit.ST_SEARCH:
					m.search_timer -= delta
					if m.search_timer <= 0.0 or m.global_position.distance_to(goal_pos) < 1.3:
						m.ai_state = MonsterUnit.ST_PATROL
						m.has_last_known = false
			_:
				if m.path.is_empty() or m.path_index >= m.path.size():
					_compute_monster_path(m, _cell_to_world(_pick_nav_cell(), 1.15))
				if not m.path.is_empty() and m.path_index < m.path.size():
					var p2: Vector2 = m.path[m.path_index]
					goal_pos = Vector3(p2.x, m.global_position.y, p2.y)
					if Vector2(m.global_position.x, m.global_position.z).distance_to(p2) < 1.1:
						m.path_index += 1
		var to_goal: Vector3 = goal_pos - m.global_position
		to_goal.y = 0.0
		if to_goal.length() > 0.25:
			var dir: Vector3 = to_goal.normalized()
			m.velocity.x = lerpf(m.velocity.x, dir.x * move_spd, clampf(delta * 9.0, 0.0, 1.0))
			m.velocity.z = lerpf(m.velocity.z, dir.z * move_spd, clampf(delta * 9.0, 0.0, 1.0))
			m.face_point(goal_pos, delta, 7.5)
		else:
			m.velocity.x = lerpf(m.velocity.x, 0.0, clampf(delta * 10.0, 0.0, 1.0))
			m.velocity.z = lerpf(m.velocity.z, 0.0, clampf(delta * 10.0, 0.0, 1.0))
		if not m.is_on_floor():
			m.velocity.y -= 22.0 * delta
		elif m.leap_time <= 0.0:
			m.velocity.y = 0.0
		m.move_and_slide()
		if m.global_position.distance_to(m.last_pos) < 0.15 and to_goal.length() > 0.5:
			m.stuck_timer += delta
			if m.stuck_timer > 1.2:
				m.stuck_timer = 0.0
				m.path = PackedVector2Array()
		else:
			m.stuck_timer = 0.0
		m.last_pos = m.global_position
		if not hiding and dist <= m.attack_range and m.attack_cooldown <= 0.0 and invulnerability <= 0.0:
			m.attack_cooldown = cd_base * (0.7 if m.instant_chase else 1.0)
			m.attack_anim_timer = 0.45
			hp = maxf(0.0, hp - m.damage)
			invulnerability = 0.7
			blood_alpha = 0.8
			fear_level = minf(1.0, fear_level + 0.5)
			camera_shake = 0.7
			scare_burst = 0.5
			if m.instant_chase:
				pinned_timer = 1.15
				bleeding = true
				_set_status("ОХРАННИК СХВАТИЛ ВАС! Рывок [SPACE] недоступен.", 2.0)
			else:
				if rng.randf() < 0.28:
					bleeding = true
				_set_status("Атака: %s (-%.0f HP)" % [m.display_name, m.damage], 2.0)
		var raw_h_spd: float = Vector2(m.velocity.x, m.velocity.z).length()
		m.smooth_speed = lerpf(m.smooth_speed, raw_h_spd, clampf(delta * 10.0, 0.0, 1.0))
		var pose_name: String = ""
		if m.attack_anim_timer > 0.0:
			pose_name = "attack"
		elif m.leap_time > 0.0:
			pose_name = "leap"
		elif m.kind == "monster" and m.ai_state == MonsterUnit.ST_SEARCH:
			pose_name = "stalk"
		elif m.alarm_timer > 5.5:
			pose_name = "scan"
		_animate_humanoid_rig(m.rig, m.anim_clock, m.smooth_speed, m.ai_state == MonsterUnit.ST_CHASE, m.kind == "monster", pose_name, delta)
		if m.smooth_speed > 0.5:
			m.step_timer -= delta * (m.smooth_speed / 2.8)
			if m.step_timer <= 0.0:
				m.step_timer = 0.48
				m.step_burst = 0.14
		if m.alarm_mat != null:
			var pulse: float = 0.5 + 0.5 * sin(world_clock * 14.0)
			m.alarm_mat.emission_energy_multiplier = 4.5 * pulse if m.alarm_timer > 0.0 else 0.4
		m.update_spatial_audio(delta, sfx_enabled)
	if closest_dist < 10.0:
		fear_level = maxf(fear_level, clampf(1.0 - closest_dist / 10.0, 0.0, 0.75))

func _compute_monster_path(m: MonsterUnit, target_world: Vector3) -> void:
	var start_c: Vector2i = _world_to_cell(m.global_position)
	var end_c: Vector2i = _world_to_cell(target_world)
	var offsets: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	if astar.is_point_solid(start_c):
		for off in offsets:
			var nc: Vector2i = start_c + off
			if nc.x >= 0 and nc.y >= 0 and nc.x < MAP_SIZE and nc.y < MAP_SIZE and not astar.is_point_solid(nc):
				start_c = nc
				break
	if astar.is_point_solid(end_c):
		var found: bool = false
		for off in offsets:
			var nc2: Vector2i = end_c + off
			if nc2.x >= 0 and nc2.y >= 0 and nc2.x < MAP_SIZE and nc2.y < MAP_SIZE and not astar.is_point_solid(nc2):
				end_c = nc2
				found = true
				break
		if not found:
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
				m.search_timer = 6.0
				if m.instant_chase:
					m.alert = maxf(m.alert, 70.0)
					m.ai_state = MonsterUnit.ST_CHASE
				elif m.ai_state == MonsterUnit.ST_PATROL:
					m.ai_state = MonsterUnit.ST_SUSPECT

# ============================================================================
#  ФОНАРЬ И ДЕЙСТВИЯ
# ============================================================================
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
		flashlight.light_energy = 2.5 + sin(world_clock * 28.0) * 1.1
	else:
		flashlight.light_energy = 5.5
	var dark: bool = blackout_timer > 0.0 or sector_dark
	if level_sun != null and is_instance_valid(level_sun):
		level_sun.light_energy = 0.28 if dark else (0.9 if biome == Biome.BUNKER else 1.15)
	var budget: int = _gfx_light_budget()
	for i in range(level_lights.size()):
		var pl: OmniLight3D = level_lights[i]
		if pl != null and is_instance_valid(pl):
			pl.visible = i < budget and (not dark or sin(world_clock * 30.0) > 0.55)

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
		_add_achievement_progress("ghost", 1)
		_advance_daily("hides", 1)
		_set_status("Вы спрятались (E — выйти).", 2.2)
	else:
		_set_status("Рядом нет укрытия.", 1.8)

func _collect_nearby_items() -> void:
	if state != GameState.PLAYING or player == null:
		return
	var pp: Vector3 = player.global_position
	for i in range(active_fuses.size() - 1, -1, -1):
		var fn: Node3D = active_fuses[i]
		if fn != null and is_instance_valid(fn) and pp.distance_to(fn.global_position) < 3.4:
			fn.queue_free()
			active_fuses.remove_at(i)
			fuses += 1
			_add_achievement_progress("fuse_master", 1)
			_advance_daily("fuses", 1)
			if online_enabled and multiplayer.has_multiplayer_peer():
				rpc("_rpc_sync_run_state", multiplayer.get_unique_id(), pp, fuses, generator_active)
			_set_status("Подобран предохранитель (%d/%d)!" % [fuses, FUSE_TARGET], 2.5)
			return
	if cache_node != null and is_instance_valid(cache_node) and pp.distance_to(cache_pos_world) < 3.4:
		cache_node.queue_free()
		cache_node = null
		secrets_found += 1
		coins += 35
		inventory[0] += 1
		inventory[3] += 1
		_save_game()
		_set_status("Тайник! +35 монет, шприц и батарея.", 2.8)
		return
	for i in range(gas_mask_pickups.size() - 1, -1, -1):
		var mk: Node3D = gas_mask_pickups[i]
		if mk != null and is_instance_valid(mk) and pp.distance_to(mk.global_position) < 2.8:
			mk.queue_free()
			gas_mask_pickups.remove_at(i)
			gas_mask_timer = 75.0
			_set_status("Газ-маска надета: 75 с иммунитета к газу.", 2.6)
			_update_hud()
			return
	for v in gas_vents:
		if not bool(v.get("active", false)):
			continue
		var vp: Vector3 = v["pos"]
		if pp.distance_to(vp) < 2.9:
			v["active"] = false
			var cl := v.get("cloud") as MeshInstance3D
			var gl := v.get("light") as OmniLight3D
			if cl != null and is_instance_valid(cl):
				cl.visible = false
			if gl != null and is_instance_valid(gl):
				gl.visible = false
			valves_closed += 1
			coins += 15
			_add_achievement_progress("engineer", 1)
			_save_game()
			_set_status("Вентиль перекрыт. Утечка остановлена (+15 монет).", 2.6)
			return
	for b in sector_breakers:
		var bp: Vector3 = b["pos"]
		if pp.distance_to(bp) < 2.8:
			var on: bool = not bool(b.get("on", true))
			b["on"] = on
			sector_dark = not on
			var lv := b.get("lever") as Node3D
			if lv != null and is_instance_valid(lv):
				lv.rotation.x = 0.0 if on else -0.9
			_set_status("Рубильник: свет %s. Охрана видит хуже." % ("ВКЛ" if on else "ВЫКЛ"), 2.6)
			return
	for t in terminals:
		var tp: Vector3 = t["pos"]
		if pp.distance_to(tp) < 2.8 and not bool(t.get("used", false)):
			t["used"] = true
			scan_timer = 25.0
			var sm := t.get("mat") as StandardMaterial3D
			if sm != null:
				sm.albedo_color = Color(0.95, 0.85, 0.3)
				sm.emission = Color(0.95, 0.85, 0.3)
			_set_status("Терминал: цель отмечена на компасе на 25 с.", 2.6)
			return
	for f in campfires:
		var fp: Vector3 = f["pos"]
		if pp.distance_to(fp) < 3.2:
			if int(inventory[4]) <= 0:
				_set_status("Нужен флэр [5], чтобы разжечь костёр.", 2.2)
				return
			inventory[4] -= 1
			f["lit"] = true
			f["fuel"] = float(f.get("fuel", 0.0)) + 60.0
			var fl := f.get("flame") as MeshInstance3D
			var li := f.get("light") as OmniLight3D
			if fl != null and is_instance_valid(fl):
				fl.visible = true
			if li != null and is_instance_valid(li):
				li.visible = true
			_save_game()
			_alert_nearest_enemies(fp, 18.0)
			_set_status("Костёр горит: тепло и отдых. Но свет виден далеко!", 2.8)
			_update_hud()
			return
	for t in traps:
		if not bool(t.get("armed", false)):
			continue
		var tp2: Vector3 = t["pos"]
		if pp.distance_to(tp2) < 2.2:
			t["armed"] = false
			var jl := t.get("jl") as Node3D
			var jr := t.get("jr") as Node3D
			if jl != null and is_instance_valid(jl):
				jl.rotation.z = deg_to_rad(-72.0)
			if jr != null and is_instance_valid(jr):
				jr.rotation.z = deg_to_rad(72.0)
			coins += 8
			_save_game()
			_set_status("Капкан обезврежен (+8 монет).", 2.2)
			return
	for i in range(forage_nodes.size() - 1, -1, -1):
		var bush: Node3D = forage_nodes[i]
		if bush != null and is_instance_valid(bush) and pp.distance_to(bush.global_position) < 2.4:
			var safe: bool = bool(bush.get_meta("safe", true))
			bush.queue_free()
			forage_nodes.remove_at(i)
			if safe:
				hp = minf(100.0, hp + 12.0)
				stamina = minf(100.0, stamina + 22.0)
				_set_status("Синие ягоды: +12 HP, +22 выносливости.", 2.4)
			else:
				poison_timer = 8.0
				_set_status("Красные ягоды ядовиты! Отравление 8 с.", 2.6)
			_update_hud()
			return
	for n in notes:
		if bool(n.get("read", false)):
			continue
		var np: Vector3 = n["pos"]
		if pp.distance_to(np) < 2.4:
			n["read"] = true
			notes_read += 1
			coins += 10
			_add_achievement_progress("lorekeeper", 1)
			var nn := n.get("node") as Node3D
			if nn != null and is_instance_valid(nn):
				nn.queue_free()
			_save_game()
			_set_status(str(n["text"]), 5.0)
			return
	if not generator_active and pp.distance_to(generator_pos) < 3.6:
		if fuses >= FUSE_TARGET:
			generator_active = true
			_apply_generator_visual_state()
			if online_enabled and multiplayer.has_multiplayer_peer():
				rpc("_rpc_sync_run_state", multiplayer.get_unique_id(), pp, fuses, generator_active)
			_set_status("Генератор запущен! Бегите к зелёному выходу!", 3.5)
		else:
			_set_status("Нужно %d предохранителя (сейчас %d/%d)." % [FUSE_TARGET, fuses, FUSE_TARGET], 2.2)
		return
	if pp.distance_to(exit_pos_world) < 3.6:
		if generator_active:
			_begin_cutscene(true)
		else:
			_set_status("Сначала запустите генератор!", 2.2)
		return
	_set_status("Рядом нет объектов для взаимодействия.", 1.6)

func _use_emp() -> void:
	if (state != GameState.PLAYING and state != GameState.INVENTORY) or player == null:
		return
	if int(inventory[2]) <= 0:
		_set_status("Нет EMP-импульсов!", 1.8)
		return
	inventory[2] -= 1
	camera_shake = 0.5
	pinned_timer = 0.0
	var stunned_count: int = 0
	for m in monsters:
		if m != null and is_instance_valid(m) and player.global_position.distance_to(m.global_position) <= 10.5:
			m.apply_emp(4.5)
			stunned_count += 1
	for c in sec_cameras:
		var lm := c.get("mat") as StandardMaterial3D
		if lm != null:
			lm.albedo_color = Color(0.4, 0.4, 0.45)
			lm.emission = Color(0.4, 0.4, 0.45)
	camera_alarm = 0.0
	_save_game()
	_refresh_inventory_panel()
	_update_hud()
	_set_status("EMP! Оглушено целей: %d, камеры обесточены." % stunned_count, 2.4)

func _get_current_goal_pos() -> Vector3:
	if generator_active:
		return exit_pos_world
	if fuses >= FUSE_TARGET:
		return generator_pos
	var best_p: Vector3 = generator_pos
	var best_d: float = 99999.0
	for fn in active_fuses:
		if fn != null and is_instance_valid(fn) and player != null:
			var d: float = player.global_position.distance_to(fn.global_position)
			if d < best_d:
				best_d = d
				best_p = fn.global_position
	return best_p

func _get_direction_to(target_pos: Vector3) -> String:
	if player == null:
		return ""
	var dx: float = target_pos.x - player.global_position.x
	var dz: float = target_pos.z - player.global_position.z
	if absf(dx) > absf(dz):
		return "ВОСТОК" if dx > 0.0 else "ЗАПАД"
	return "ЮГ" if dz > 0.0 else "СЕВЕР"

func _spawn_flare(pos: Vector3) -> void:
	if level_root == null or not is_instance_valid(level_root):
		return
	var flare := Node3D.new()
	flare.position = Vector3(pos.x, 0.3, pos.z)
	var fm := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.12
	sph.height = 0.24
	fm.mesh = sph
	fm.material_override = _material(Color(1.0, 0.5, 0.15), true)
	flare.add_child(fm)
	var fl := OmniLight3D.new()
	fl.light_color = Color(1.0, 0.55, 0.2)
	fl.light_energy = 3.2
	fl.omni_range = 8.5
	fl.shadow_enabled = false
	flare.add_child(fl)
	level_root.add_child(flare)
	var tw := flare.create_tween()
	tw.tween_interval(3.5)
	tw.tween_callback(flare.queue_free)

func _use_slot(slot_idx: int) -> void:
	if state != GameState.PLAYING and state != GameState.INVENTORY:
		return
	if slot_idx < 0 or slot_idx >= inventory.size():
		return
	active_slot = slot_idx
	if int(inventory[slot_idx]) <= 0:
		_set_status("Слот «%s» пуст." % SLOT_NAMES[slot_idx], 1.6)
		_refresh_inventory_panel()
		_update_hud()
		return
	match slot_idx:
		0:
			inventory[0] -= 1
			hp = minf(100.0, hp + 28.0)
			stamina = minf(100.0, stamina + 45.0)
			poison_timer = 0.0
			_set_status("Шприц: +28 HP, выносливость, токсины сняты.", 2.0)
		1:
			inventory[1] -= 1
			hp = minf(100.0, hp + 55.0)
			bleeding = false
			trap_slow_timer = 0.0
			_set_status("Аптечка: +55 HP, кровь остановлена.", 2.2)
		2:
			_use_emp()
			return
		3:
			inventory[3] -= 1
			battery = 100.0
			flashlight_on = true
			_set_status("Батарея заряжена до 100%.", 2.0)
		4:
			var lit_any: bool = false
			if biome == Biome.DEAD_FOREST and player != null:
				for f in campfires:
					var fp: Vector3 = f["pos"]
					if player.global_position.distance_to(fp) < 3.2:
						inventory[4] -= 1
						f["lit"] = true
						f["fuel"] = float(f.get("fuel", 0.0)) + 60.0
						var fl2 := f.get("flame") as MeshInstance3D
						var li2 := f.get("light") as OmniLight3D
						if fl2 != null and is_instance_valid(fl2):
							fl2.visible = true
						if li2 != null and is_instance_valid(li2):
							li2.visible = true
						_alert_nearest_enemies(fp, 18.0)
						_set_status("Костёр разожжён флэром.", 2.4)
						lit_any = true
						break
			if not lit_any:
				inventory[4] -= 1
				var flare_pos: Vector3 = player.global_position + (-player.global_transform.basis.z * 5.0) if player != null else Vector3.ZERO
				_spawn_flare(flare_pos)
				_alert_nearest_enemies(flare_pos, 16.0)
				_set_status("Флэр брошен! Враги отвлечены.", 2.2)
	_save_game()
	_refresh_inventory_panel()
	_update_hud()

# ============================================================================
#  HUD, ИНВЕНТАРЬ, ПАНЕЛИ
# ============================================================================
func _get_item_icon(slot_idx: int) -> ImageTexture:
	if _item_icon_cache.has(slot_idx):
		return _item_icon_cache[slot_idx] as ImageTexture
	var w: int = 64
	var h: int = 64
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var bg := Color(0.12, 0.14, 0.19)
	var accent := Color(0.35, 0.85, 0.55)
	match slot_idx:
		0:
			accent = Color(0.25, 0.88, 0.95)
		1:
			accent = Color(0.95, 0.25, 0.30)
		2:
			accent = Color(0.35, 0.65, 1.0)
		3:
			accent = Color(0.98, 0.78, 0.20)
		_:
			accent = Color(0.98, 0.42, 0.18)
	for y in range(h):
		for x in range(w):
			var border: bool = x < 3 or x >= w - 3 or y < 3 or y >= h - 3
			var glyph: bool = false
			match slot_idx:
				0:
					glyph = (absf(float(x) - 32.0) < 4.0 and y > 16 and y < 48) or (absf(float(y) - 20.0) < 3.0 and x > 22 and x < 42)
				1:
					glyph = (absf(float(x) - 32.0) < 5.0 and y > 18 and y < 46) or (absf(float(y) - 32.0) < 5.0 and x > 18 and x < 46)
				2:
					glyph = absf(float(x - 32)) + absf(float(y - 32)) < 16.0
				3:
					glyph = (x > 20 and x < 44 and y > 16 and y < 48) and (y > 22)
				_:
					glyph = (float(x - 32) * float(x - 32) + float(y - 32) * float(y - 32)) < 180.0
			img.set_pixel(x, y, accent if (border or glyph) else bg)
	var tex := ImageTexture.create_from_image(img)
	_item_icon_cache[slot_idx] = tex
	return tex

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
	gas_overlay = ColorRect.new()
	gas_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gas_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gas_overlay.color = Color(0.35, 0.85, 0.35, 0.0)
	hud_root.add_child(gas_overlay)
	cold_overlay = ColorRect.new()
	cold_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cold_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cold_overlay.color = Color(0.45, 0.72, 1.0, 0.0)
	hud_root.add_child(cold_overlay)
	var top_bar := VBoxContainer.new()
	top_bar.position = Vector2(18, 14)
	top_bar.size = Vector2(470, 150)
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
	warmth_bar = ProgressBar.new()
	warmth_bar.max_value = 100.0
	warmth_bar.value = 100.0
	warmth_bar.custom_minimum_size = Vector2(260, 14)
	warmth_bar.visible = false
	top_bar.add_child(warmth_bar)
	target_info_label = Label.new()
	target_info_label.add_theme_font_size_override("font_size", 15)
	top_bar.add_child(target_info_label)
	threat_label = Label.new()
	threat_label.add_theme_font_size_override("font_size", 14)
	top_bar.add_child(threat_label)
	var top_right := VBoxContainer.new()
	top_right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_right.position = Vector2(-340, 14)
	top_right.size = Vector2(320, 90)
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
	status_label.position = Vector2(-340, 22)
	status_label.size = Vector2(680, 60)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 19)
	status_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	hud_root.add_child(status_label)
	hint_label = Label.new()
	hint_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hint_label.position = Vector2(20, -108)
	hint_label.size = Vector2(760, 32)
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
		sb.custom_minimum_size = Vector2(90, 42)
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
	action_grid = GridContainer.new()
	action_grid.columns = 2
	action_grid.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	action_grid.position = Vector2(-276, -245)
	action_grid.add_theme_constant_override("separation", 6)
	hud_root.add_child(action_grid)
	action_dash = _create_menu_button("РЫВОК [SPACE]", Callable(self, "_trigger_dash"))
	action_sprint = _create_menu_button("СПРИНТ [SHIFT]", Callable(self, "_toggle_sprint_button"))
	action_pickup = _create_menu_button("ДЕЙСТВИЕ [G]", Callable(self, "_collect_nearby_items"))
	action_hide = _create_menu_button("УКРЫТИЕ [E]", Callable(self, "_toggle_hide"))
	action_flash = _create_menu_button("ФОНАРЬ [F]", Callable(self, "_toggle_flashlight"))
	action_emp = _create_menu_button("EMP [Q]", Callable(self, "_use_emp"))
	action_inv = _create_menu_button("ИНВ [I]", Callable(self, "_open_inventory"))
	action_pause = _create_menu_button("ПАУЗА", Callable(self, "_pause_game"))
	for b in [action_dash, action_sprint, action_pickup, action_hide, action_flash, action_emp, action_inv, action_pause]:
		b.custom_minimum_size = Vector2(130, 42)
		action_grid.add_child(b)
	_build_intro_panel()
	_build_cutscene_panel()
	_build_pause_panel()
	_build_inventory_panel()
	_build_end_panel()
	_layout_overlay_panels()

func _build_intro_panel() -> void:
	intro_panel = PanelContainer.new()
	intro_panel.visible = false
	intro_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_style_panel(intro_panel, Color(0.03, 0.04, 0.06, 0.98), Color(0.88, 0.24, 0.28, 0.9))
	hud_root.add_child(intro_panel)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_panel.add_child(cc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	cc.add_child(vb)
	var st_lbl := Label.new()
	st_lbl.text = STUDIO_NAME
	st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st_lbl.add_theme_font_size_override("font_size", 36)
	st_lbl.add_theme_color_override("font_color", Color(0.95, 0.26, 0.30))
	vb.add_child(st_lbl)
	var gr_lbl := Label.new()
	gr_lbl.text = "Добро пожаловать в DARK SIGNAL.\nБункер: газ, камеры и охрана, которая ловит сразу.\nЛес: холод, костры и монстр, идущий по запаху крови."
	gr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gr_lbl.add_theme_font_size_override("font_size", 17)
	vb.add_child(gr_lbl)
	var skip_btn := _create_menu_button("ПРОДОЛЖИТЬ В МЕНЮ", Callable(self, "_finish_intro"))
	skip_btn.custom_minimum_size = Vector2(260, 46)
	vb.add_child(skip_btn)

func _build_cutscene_panel() -> void:
	cutscene_panel = PanelContainer.new()
	cutscene_panel.visible = false
	_style_panel(cutscene_panel, Color(0.03, 0.04, 0.07, 0.90), Color(0.92, 0.72, 0.22, 0.9))
	hud_root.add_child(cutscene_panel)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 8)
	cutscene_panel.add_child(box)
	var txt := Label.new()
	txt.name = "Text"
	txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.add_theme_font_size_override("font_size", 20)
	box.add_child(txt)
	var skip_btn := _create_menu_button("ПРОПУСТИТЬ [SPACE]", Callable(self, "_finish_cutscene_now"))
	skip_btn.custom_minimum_size = Vector2(240, 38)
	box.add_child(skip_btn)

func _set_gameplay_hud_visible(vis: bool) -> void:
	for n in [hp_bar, stamina_bar, battery_bar, target_info_label, threat_label, timer_label, compass_label, hint_label, hotbar_container]:
		if n != null:
			n.visible = vis
	if warmth_bar != null:
		warmth_bar.visible = vis and biome == Biome.DEAD_FOREST
	if hotbar_container != null:
		hotbar_container.visible = vis and show_bottom_hotbar
	if hint_label != null:
		hint_label.visible = vis and show_hints
	if action_grid != null:
		action_grid.visible = vis
	for b in [action_dash, action_sprint, action_pickup, action_hide, action_flash, action_emp, action_inv, action_pause]:
		if b != null:
			b.visible = vis

func _update_hud() -> void:
	if hp_bar != null:
		hp_bar.value = hp
	if stamina_bar != null:
		stamina_bar.value = stamina
	if battery_bar != null:
		battery_bar.value = battery
	if warmth_bar != null:
		warmth_bar.value = warmth
		warmth_bar.visible = biome == Biome.DEAD_FOREST
	if blood_overlay != null:
		blood_overlay.color.a = blood_alpha * 0.45
	if fear_overlay != null:
		fear_overlay.color.a = fear_level * 0.25
	if status_label != null:
		status_label.visible = status_timer > 0.0 and not status_message.is_empty()
	if action_dash != null:
		action_dash.text = "РЫВОК (%.1fс)" % dash_cooldown if dash_cooldown > 0.0 else "РЫВОК [SPACE]"
	if target_info_label != null:
		var near_txt: String = _get_nearby_prompt_text()
		var is_net: bool = online_enabled and multiplayer.has_multiplayer_peer()
		var net_txt: String = ("ОНЛАЙН %d мс (%d игр)" % [online_ping_ms, online_players]) if is_net else "ОФЛАЙН"
		var extra: String = ""
		if gas_mask_timer > 0.0:
			extra += " | МАСКА %.0fс" % gas_mask_timer
		if poison_timer > 0.0:
			extra += " | ЯД %.0fс" % poison_timer
		if biome == Biome.DEAD_FOREST:
			extra += " | ТЕПЛО %.0f%%" % warmth
		target_info_label.text = "%s | Предохр.: %d/%d | Генератор: %s%s%s" % [
			net_txt, fuses, FUSE_TARGET,
			"ВКЛ" if generator_active else "ВЫКЛ", extra,
			("  |  " + near_txt) if not near_txt.is_empty() else ""
		]
	if threat_label != null:
		var alert_max: float = 0.0
		var nearest_m: float = 999.0
		for m in monsters:
			if m != null and is_instance_valid(m):
				alert_max = maxf(alert_max, m.alert)
				if player != null:
					nearest_m = minf(nearest_m, player.global_position.distance_to(m.global_position))
		var threat_txt: String = "%.0f м" % nearest_m if nearest_m < 900.0 else "—"
		var alarm_txt: String = " | КАМЕРА!" if camera_alarm > 0.0 else ""
		var dark_txt: String = " | СВЕТ ВЫКЛ" if sector_dark else ""
		threat_label.text = "Шум: %.0f%% | Тревога: %.0f%% | Угроза: %s%s%s" % [noise_percent, alert_max, threat_txt, alarm_txt, dark_txt]
	if timer_label != null:
		timer_label.text = "Время: %.1fс | Монеты: %d | Записки: %d" % [run_time, coins, notes_read]
	if compass_label != null:
		compass_label.visible = show_compass
		if show_compass and player != null:
			var goal: Vector3 = _get_current_goal_pos()
			var d_goal: float = player.global_position.distance_to(goal)
			var tag: String = "Цель"
			if scan_timer > 0.0:
				tag = "СКАН %.0fс" % scan_timer
			compass_label.text = "%s: %.0f м (%s)" % [tag, d_goal, _get_direction_to(goal)]
	if hint_label != null:
		hint_label.visible = show_hints
		if biome == Biome.BUNKER:
			hint_label.text = "G — вентиль/маска/рубильник/терминал | E — шкаф | F — фонарь | Q — EMP | Space — рывок"
		else:
			hint_label.text = "G — костёр (нужен флэр)/капкан/ягоды/записка | E — куст | F — фонарь | Space — рывок"
	if hotbar_container != null:
		hotbar_container.visible = show_bottom_hotbar
		for i in range(mini(hotbar_buttons.size(), inventory.size())):
			var prefix: String = "▶ " if i == active_slot else ""
			hotbar_buttons[i].text = "%s%s: %d" % [prefix, SLOT_SHORT[i], int(inventory[i])]

func _get_nearby_prompt_text() -> String:
	if player == null:
		return ""
	var pp: Vector3 = player.global_position
	for fn in active_fuses:
		if fn != null and is_instance_valid(fn) and pp.distance_to(fn.global_position) < 3.4:
			return "[G] Предохранитель"
	if cache_node != null and is_instance_valid(cache_node) and pp.distance_to(cache_pos_world) < 3.4:
		return "[G] Тайник"
	for mk in gas_mask_pickups:
		if mk != null and is_instance_valid(mk) and pp.distance_to(mk.global_position) < 2.8:
			return "[G] Газ-маска"
	for v in gas_vents:
		if bool(v.get("active", false)):
			var vp: Vector3 = v["pos"]
			if pp.distance_to(vp) < 2.9:
				return "[G] Перекрыть вентиль"
	for b in sector_breakers:
		var bp: Vector3 = b["pos"]
		if pp.distance_to(bp) < 2.8:
			return "[G] Рубильник света"
	for t in terminals:
		var tp: Vector3 = t["pos"]
		if pp.distance_to(tp) < 2.8 and not bool(t.get("used", false)):
			return "[G] Терминал-сканер"
	for f in campfires:
		var fp: Vector3 = f["pos"]
		if pp.distance_to(fp) < 3.2:
			return "[G] Костёр (флэр)" if not bool(f.get("lit", false)) else "Костёр горит"
	for t in traps:
		if bool(t.get("armed", false)):
			var tp2: Vector3 = t["pos"]
			if pp.distance_to(tp2) < 2.2:
				return "[G] Обезвредить капкан"
	for bs in forage_nodes:
		if bs != null and is_instance_valid(bs) and pp.distance_to(bs.global_position) < 2.4:
			return "[G] Собрать ягоды"
	for n in notes:
		if not bool(n.get("read", false)):
			var np: Vector3 = n["pos"]
			if pp.distance_to(np) < 2.4:
				return "[G] Прочитать записку"
	if pp.distance_to(generator_pos) < 3.6:
		return "[G] Генератор"
	if pp.distance_to(exit_pos_world) < 3.6:
		return "[G] Выход"
	for lp in locker_positions:
		if pp.distance_to(lp) < 3.8:
			return "[E] Укрытие"
	return ""

func _build_pause_panel() -> void:
	pause_panel = PanelContainer.new()
	pause_panel.visible = false
	pause_panel.size = Vector2(400, 340)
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
	vb.add_child(_create_menu_button("ИНВЕНТАРЬ [I]", Callable(self, "_open_inventory")))
	vb.add_child(_create_menu_button("ПЕРЕЗАПУСТИТЬ ВЫЛАЗКУ", Callable(self, "_start_game")))
	vb.add_child(_create_menu_button("ВЫЙТИ В МЕНЮ", Callable(self, "_return_to_menu_from_run")))

func _build_inventory_panel() -> void:
	inventory_panel = PanelContainer.new()
	inventory_panel.visible = false
	inventory_panel.size = Vector2(620, 670)
	_style_panel(inventory_panel, Color(0.05, 0.06, 0.09, 0.95), Color(0.35, 0.65, 0.95, 0.9))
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
	var cur_skin: Dictionary = _get_skin_by_id(selected_char_skin)
	var top_hdr := Label.new()
	top_hdr.text = "ИНВЕНТАРЬ  |  ПЕРСОНАЖ СЛЕВА: %s" % str(cur_skin.get("name", "Оперативник"))
	top_hdr.add_theme_font_size_override("font_size", 18)
	vb.add_child(top_hdr)
	var stats_lbl := Label.new()
	stats_lbl.text = "HP: %.0f  |  Выносл.: %.0f  |  Батарея: %.0f%%  |  Кровь: %s" % [hp, stamina, battery, "ДА" if bleeding else "нет"]
	stats_lbl.add_theme_font_size_override("font_size", 13)
	vb.add_child(stats_lbl)
	var extra_lbl := Label.new()
	var extra_txt: String = "Графика: %s | Записки: %d | Вентили: %d" % [_gfx_name(), notes_read, valves_closed]
	if biome == Biome.DEAD_FOREST:
		extra_txt += " | Тепло: %.0f%%" % warmth
	if gas_mask_timer > 0.0:
		extra_txt += " | Маска: %.0fс" % gas_mask_timer
	if poison_timer > 0.0:
		extra_txt += " | Яд: %.0fс" % poison_timer
	extra_lbl.text = extra_txt
	extra_lbl.add_theme_font_size_override("font_size", 12)
	extra_lbl.add_theme_color_override("font_color", Color(0.70, 0.82, 0.92))
	vb.add_child(extra_lbl)
	for i in range(SLOT_NAMES.size()):
		var row_card := PanelContainer.new()
		var is_act: bool = i == active_slot
		_style_panel(row_card, Color(0.11, 0.14, 0.20, 0.95) if is_act else Color(0.08, 0.10, 0.14, 0.92), Color(0.95, 0.75, 0.25, 0.95) if is_act else Color(0.26, 0.34, 0.45, 0.8))
		vb.add_child(row_card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row_card.add_child(row)
		var icon_rect := TextureRect.new()
		icon_rect.texture = _get_item_icon(i)
		icon_rect.custom_minimum_size = Vector2(52, 52)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_SCALE
		row.add_child(icon_rect)
		var info_box := VBoxContainer.new()
		info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info_box)
		var title_l := Label.new()
		title_l.text = "%s%d. %s — %d шт." % [("▶ " if is_act else ""), i + 1, SLOT_NAMES[i], int(inventory[i])]
		title_l.add_theme_font_size_override("font_size", 15)
		info_box.add_child(title_l)
		var desc_l := Label.new()
		desc_l.text = SLOT_DESCS[i]
		desc_l.add_theme_font_size_override("font_size", 12)
		desc_l.add_theme_color_override("font_color", Color(0.75, 0.82, 0.90))
		info_box.add_child(desc_l)
		var use_b := _create_menu_button("ИСПОЛЬЗОВАТЬ", Callable(self, "_use_slot").bind(i))
		use_b.custom_minimum_size = Vector2(130, 40)
		use_b.disabled = int(inventory[i]) <= 0
		row.add_child(use_b)
	vb.add_child(_create_menu_button("ЗАКРЫТЬ И ПРОДОЛЖИТЬ [I]", Callable(self, "_resume_game")))

func _build_end_panel() -> void:
	end_panel = PanelContainer.new()
	end_panel.visible = false
	end_panel.size = Vector2(560, 340)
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

func _layout_overlay_panels() -> void:
	var vs: Vector2 = viewport_size
	if vs.x < 10.0 or vs.y < 10.0:
		return
	if pause_panel != null:
		pause_panel.position = Vector2((vs.x - pause_panel.size.x) * 0.5, (vs.y - pause_panel.size.y) * 0.5)
	if end_panel != null:
		end_panel.position = Vector2((vs.x - end_panel.size.x) * 0.5, (vs.y - end_panel.size.y) * 0.5)
	if inventory_panel != null:
		inventory_panel.size = Vector2(clampf(vs.x * 0.46, 320.0, 620.0), clampf(vs.y - 48.0, 320.0, 720.0))
		inventory_panel.position = Vector2(vs.x - inventory_panel.size.x - 20.0, 24.0)
	if cutscene_panel != null:
		cutscene_panel.size = Vector2(clampf(vs.x - 200.0, 320.0, 1100.0), 130.0)
		cutscene_panel.position = Vector2((vs.x - cutscene_panel.size.x) * 0.5, vs.y - cutscene_panel.size.y - 24.0)
# ============================================================================
#  3D-МЕНЮ, ВКЛАДКИ, МАГАЗИН, ДОСТИЖЕНИЯ, НАСТРОЙКИ
# ============================================================================
func _build_menu_3d() -> void:
	menu_world = Node3D.new()
	menu_world.name = "Menu3DScene"
	add_child(menu_world)
	menu_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.06, 0.08, 0.11)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.75)
	env.ambient_light_energy = 0.90
	_tune_env(env)
	menu_env.environment = env
	menu_world.add_child(menu_env)
	var floor_mi := MeshInstance3D.new()
	var floor_mesh := CylinderMesh.new()
	floor_mesh.top_radius = 4.6
	floor_mesh.bottom_radius = 5.0
	floor_mesh.height = 0.25
	floor_mi.mesh = floor_mesh
	floor_mi.position = Vector3(1.15, -0.12, 0.0)
	var floor_mat := _mat_hd(Color(0.18, 0.21, 0.26), "metal_plate", 0.55, 0.32)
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
		var strip := MeshInstance3D.new()
		var sb := BoxMesh.new()
		sb.size = Vector3(0.09, 3.4, 0.09)
		strip.mesh = sb
		strip.position = Vector3(1.15 + cos(angle) * 3.28, 2.1, sin(angle) * 3.28 - 1.2)
		strip.material_override = _material(Color(0.95, 0.30, 0.28), true)
		menu_world.add_child(strip)
	menu_light = DirectionalLight3D.new()
	menu_light.rotation_degrees = Vector3(-38.0, 24.0, 0.0)
	menu_light.light_energy = 2.1
	menu_light.shadow_enabled = _gfx_shadows()
	menu_world.add_child(menu_light)
	menu_halo_light = OmniLight3D.new()
	menu_halo_light.position = Vector3(1.15, 1.8, 1.4)
	menu_halo_light.light_color = Color(0.95, 0.35, 0.30)
	menu_halo_light.light_energy = 2.2
	menu_halo_light.omni_range = 6.5
	menu_halo_light.shadow_enabled = false
	menu_world.add_child(menu_halo_light)
	var key_spot := SpotLight3D.new()
	key_spot.position = Vector3(1.65, 2.35, 2.35)
	menu_world.add_child(key_spot)
	key_spot.look_at_from_position(key_spot.position, Vector3(1.15, 1.32, 0.0), Vector3.UP)
	key_spot.spot_range = 9.0
	key_spot.spot_angle = 44.0
	key_spot.light_energy = 4.2
	key_spot.light_color = Color(1.0, 0.95, 0.88)
	key_spot.shadow_enabled = _gfx_shadows()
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
		env.background_color = Color(0.06, 0.08, 0.12)
		if menu_light != null:
			menu_light.light_color = Color(0.84, 0.90, 0.98)
	else:
		env.background_color = Color(0.05, 0.09, 0.07)
		if menu_light != null:
			menu_light.light_color = Color(0.72, 0.90, 0.80)

func _sync_bunker_guard_skin(entering_bunker: bool) -> void:
	if entering_bunker:
		if not selected_char_skin.begins_with("guard"):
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
	preview_rig.scale = Vector3(0.82, 0.82, 0.82)
	preview_anchor.add_child(preview_rig)
	var pop := preview_rig.create_tween()
	pop.set_trans(Tween.TRANS_ELASTIC)
	pop.set_ease(Tween.EASE_OUT)
	pop.tween_property(preview_rig, "scale", Vector3.ONE, 0.55)
	if showcase_toggle_btn != null:
		match showcase_role:
			"character":
				showcase_toggle_btn.text = "МОДЕЛЬ: РУФЕР / ИГРОК"
			"guard":
				showcase_toggle_btn.text = "МОДЕЛЬ: ОХРАННИК-ЛОВЧИЙ"
			"roofer":
				showcase_toggle_btn.text = "МОДЕЛЬ: РУФЕР-ТЕНЬ"
			"digger":
				showcase_toggle_btn.text = "МОДЕЛЬ: ДИГГЕР"
			_:
				showcase_toggle_btn.text = "МОДЕЛЬ: МОНСТР 10X"

func _update_menu_3d(delta: float) -> void:
	if menu_camera != null:
		var target_cam_x: float = 1.25 if current_tab == "shop" else 1.20
		var target_cam_y: float = 1.62 if close_up_camera else 1.48
		var target_cam_z: float = 1.15 if close_up_camera else 2.55
		menu_camera.position.x = lerpf(menu_camera.position.x, target_cam_x + sin(world_clock * 0.75) * 0.20, clampf(delta * 5.0, 0.0, 1.0))
		menu_camera.position.y = lerpf(menu_camera.position.y, target_cam_y + cos(world_clock * 0.65) * 0.08, clampf(delta * 5.0, 0.0, 1.0))
		menu_camera.position.z = lerpf(menu_camera.position.z, target_cam_z, clampf(delta * 5.0, 0.0, 1.0))
		var look_y: float = 1.62 if close_up_camera else 1.20
		menu_camera.look_at(Vector3(1.15, look_y, 0.0), Vector3.UP)
	if menu_halo_light != null:
		menu_halo_light.position = Vector3(1.15 + cos(world_clock * 1.3) * 1.4, 1.6 + sin(world_clock * 1.8) * 0.35, sin(world_clock * 1.3) * 1.4)
		menu_halo_light.light_energy = 2.0 + sin(world_clock * 2.5) * 0.55
	if preview_anchor != null:
		if not drag_preview and auto_rotate_preview and current_tab == "showcase":
			preview_yaw += delta * 0.36
		preview_anchor.rotation.y = lerpf(preview_anchor.rotation.y, preview_yaw, clampf(delta * 12.0, 0.0, 1.0))
	if preview_rig != null and is_instance_valid(preview_rig):
		var prev_pose: String = ""
		if showcase_role == "guard" or showcase_role == "digger":
			prev_pose = "scan"
		elif showcase_role == "roofer":
			prev_pose = "perch"
		_animate_humanoid_rig(preview_rig, world_clock, 0.0, false, showcase_role == "monster", prev_pose, delta)

func _handle_menu_preview_input(event: InputEvent) -> bool:
	if menu_layer == null or not menu_layer.visible:
		return false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.double_click and mb.position.x > viewport_size.x * 0.22 and mb.position.x < viewport_size.x * 0.85:
				preview_yaw = 0.25
				close_up_camera = false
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

func _on_toggle_showcase_clicked() -> void:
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
		biome = _biome_from_int(saved_biome)
		difficulty = _difficulty_from_int(saved_difficulty)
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
	left_panel.size = Vector2(300, 660)
	_style_panel(left_panel, Color(0.05, 0.06, 0.08, 0.88), Color(0.28, 0.34, 0.42, 0.78))
	menu_layer.add_child(left_panel)
	var left_box := VBoxContainer.new()
	left_box.add_theme_constant_override("separation", 6)
	left_panel.add_child(left_box)
	var title := Label.new()
	title.text = "DARK SIGNAL"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.92, 0.18, 0.22))
	left_box.add_child(title)
	var ver := Label.new()
	ver.text = "v" + GAME_VERSION + " • " + STUDIO_NAME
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
	showcase_toggle_btn = _create_menu_button("МОДЕЛЬ: РУФЕР / ИГРОК", Callable(self, "_on_toggle_showcase_clicked"))
	left_box.add_child(showcase_toggle_btn)
	left_box.add_child(_create_menu_button("КРУПНЫЙ ПЛАН / ОБЩИЙ", Callable(self, "_on_toggle_closeup_clicked")))
	left_box.add_child(_create_menu_button("ИГРАТЬ", Callable(self, "_open_menu_tab").bind("play_setup")))
	left_box.add_child(_create_menu_button("ОНЛАЙН", Callable(self, "_open_menu_tab").bind("online")))
	continue_btn = _create_menu_button("ПРОДОЛЖИТЬ", Callable(self, "_on_continue_clicked"))
	left_box.add_child(continue_btn)
	left_box.add_child(_create_menu_button("МАГАЗИН", Callable(self, "_open_menu_tab").bind("shop")))
	left_box.add_child(_create_menu_button("НОВОСТИ", Callable(self, "_open_menu_tab").bind("news")))
	left_box.add_child(_create_menu_button("ДОСТИЖЕНИЯ", Callable(self, "_open_menu_tab").bind("achievements")))
	left_box.add_child(_create_menu_button("НАСТРОЙКИ", Callable(self, "_open_menu_tab").bind("settings")))
	left_box.add_child(_create_menu_button("ВЫХОД", Callable(self, "_quit_game")))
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
	var vs: Vector2 = viewport_size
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
	_close_network_peer()
	_save_game()
	get_tree().quit()

func _close_right_tab() -> void:
	current_tab = "showcase"
	_rebuild_preview_model(_get_skin_by_id(selected_char_skin), "character")
	var vs: Vector2 = viewport_size
	if panel_tween != null and panel_tween.is_valid():
		panel_tween.kill()
	if right_card == null:
		return
	panel_tween = right_card.create_tween()
	panel_tween.set_parallel(true)
	panel_tween.set_trans(Tween.TRANS_CUBIC)
	panel_tween.set_ease(Tween.EASE_IN)
	panel_tween.tween_property(right_card, "position:x", vs.x + 40.0, 0.20)
	panel_tween.tween_property(right_card, "modulate:a", 0.0, 0.20)
	panel_tween.chain().tween_callback(func() -> void:
		if current_tab == "showcase" and right_card != null:
			right_card.visible = false
	)

func _open_menu_tab(tab_name: String) -> void:
	current_tab = tab_name
	_layout_menu_ui()
	if right_card == null:
		return
	var vs: Vector2 = viewport_size
	var target_x: float = vs.x - right_card.size.x - 20.0
	right_card.visible = true
	right_card.position = Vector2(vs.x + 40.0, 20.0)
	right_card.modulate = Color(1.0, 1.0, 1.0, 0.0)
	if panel_tween != null and panel_tween.is_valid():
		panel_tween.kill()
	panel_tween = right_card.create_tween()
	panel_tween.set_parallel(true)
	panel_tween.set_trans(Tween.TRANS_BACK)
	panel_tween.set_ease(Tween.EASE_OUT)
	panel_tween.tween_property(right_card, "position:x", target_x, 0.30)
	panel_tween.tween_property(right_card, "modulate:a", 1.0, 0.22)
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
		"online":
			tab_title.text = "ОНЛАЙН (ENET)"
			_build_online_content()
		"shop":
			tab_title.text = "МАГАЗИН"
			_build_shop_content()
		"news":
			tab_title.text = "НОВОСТИ"
			_build_news_content()
		"achievements":
			tab_title.text = "ДОСТИЖЕНИЯ"
			_build_achievements_content()
		"settings":
			tab_title.text = "НАСТРОЙКИ"
			_build_settings_content()

func _set_online_mode(m: String) -> void:
	online_mode = m
	_save_game()
	_populate_menu_tab()

func _on_ip_text_changed(new_text: String) -> void:
	online_ip = new_text

func _build_online_content() -> void:
	var status_card := PanelContainer.new()
	var is_net: bool = online_enabled and multiplayer.has_multiplayer_peer()
	_style_panel(status_card, Color(0.08, 0.11, 0.16, 0.94), Color(0.28, 0.85, 0.58, 0.85) if is_net else Color(0.55, 0.58, 0.65, 0.7))
	tab_list.add_child(status_card)
	var s_box := VBoxContainer.new()
	s_box.add_theme_constant_override("separation", 4)
	status_card.add_child(s_box)
	var st_lbl := Label.new()
	st_lbl.text = "СТАТУС: %s" % online_status
	st_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st_lbl.add_theme_font_size_override("font_size", 15)
	st_lbl.add_theme_color_override("font_color", Color(0.35, 0.95, 0.62) if is_net else Color(0.85, 0.85, 0.85))
	s_box.add_child(st_lbl)
	var info_lbl := Label.new()
	info_lbl.text = "Порт: %d  |  Игроков: %d/4  |  Пинг: %d мс" % [DEFAULT_PORT, online_players, online_ping_ms]
	info_lbl.add_theme_font_size_override("font_size", 13)
	s_box.add_child(info_lbl)
	var ip_edit := LineEdit.new()
	ip_edit.text = online_ip
	ip_edit.placeholder_text = "IP хоста (например 127.0.0.1)"
	ip_edit.custom_minimum_size = Vector2(0, 40)
	ip_edit.text_changed.connect(Callable(self, "_on_ip_text_changed"))
	tab_list.add_child(ip_edit)
	tab_list.add_child(_create_menu_button("СОЗДАТЬ СЕРВЕР (ХОСТ)", Callable(self, "_host_online_session")))
	tab_list.add_child(_create_menu_button("ПОДКЛЮЧИТЬСЯ К IP", Callable(self, "_join_online_session")))
	if is_net:
		tab_list.add_child(_create_menu_button("ОТКЛЮЧИТЬСЯ ОТ СЕТИ", Callable(self, "_disconnect_online_ui")))
	tab_list.add_child(_create_menu_button(
		("✓ " if online_mode == "coop" else "") + "РЕЖИМ: КООП-ВЫЛАЗКА",
		Callable(self, "_set_online_mode").bind("coop")
	))
	tab_list.add_child(_create_menu_button(
		("✓ " if online_mode == "4v1" else "") + "РЕЖИМ: АСИММЕТРИЧНЫЙ 4V1",
		Callable(self, "_set_online_mode").bind("4v1")
	))
	var quick_btn := _create_menu_button("ЗАПУСТИТЬ ВЫЛАЗКУ", Callable(self, "_start_game"))
	quick_btn.custom_minimum_size = Vector2(0, 48)
	tab_list.add_child(quick_btn)

func _disconnect_online_ui() -> void:
	_close_network_peer()
	online_enabled = false
	online_status = "Отключено"
	_save_game()
	_populate_menu_tab()

func _build_news_content() -> void:
	for item in NEWS_ITEMS:
		var card := PanelContainer.new()
		_style_panel(card, Color(0.08, 0.10, 0.14, 0.94), Color(0.32, 0.62, 0.92, 0.8))
		tab_list.add_child(card)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 4)
		card.add_child(box)
		var date_l := Label.new()
		date_l.text = str(item.get("date", ""))
		date_l.add_theme_font_size_override("font_size", 12)
		date_l.add_theme_color_override("font_color", Color(0.98, 0.78, 0.25))
		box.add_child(date_l)
		var title_l := Label.new()
		title_l.text = str(item.get("title", ""))
		title_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_l.add_theme_font_size_override("font_size", 16)
		box.add_child(title_l)
		var body_l := Label.new()
		body_l.text = str(item.get("body", ""))
		body_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body_l.add_theme_font_size_override("font_size", 13)
		body_l.add_theme_color_override("font_color", Color(0.78, 0.84, 0.90))
		box.add_child(body_l)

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
	map_lbl.text = "1. ЛОКАЦИЯ:"
	map_lbl.add_theme_font_size_override("font_size", 16)
	map_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.35))
	tab_list.add_child(map_lbl)
	tab_list.add_child(_create_menu_button(
		("✓ " if biome == Biome.BUNKER else "") + "БУНКЕР: ГАЗ, КАМЕРЫ, ОХРАНА",
		Callable(self, "_select_biome_in_setup").bind(Biome.BUNKER)
	))
	tab_list.add_child(_create_menu_button(
		("✓ " if biome == Biome.DEAD_FOREST else "") + "МЁРТВЫЙ ЛЕС: ВЫЖИВАНИЕ",
		Callable(self, "_select_biome_in_setup").bind(Biome.DEAD_FOREST)
	))
	var hint := Label.new()
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.72, 0.80, 0.90))
	if biome == Biome.BUNKER:
		hint.text = "Комнаты и коридоры, потолочные панели, газовые утечки и вентили, камеры наблюдения, рубильники света и терминалы-сканеры. Охранников 1–2: увидел — сразу погоня и захват."
	else:
		hint.text = "Холод, костры (розжиг флэром), капканы, синие и красные ягоды, записки. Монстр идёт по запаху вашей крови."
	tab_list.add_child(hint)
	var diff_lbl := Label.new()
	diff_lbl.text = "2. СЛОЖНОСТЬ:"
	diff_lbl.add_theme_font_size_override("font_size", 16)
	diff_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.35))
	tab_list.add_child(diff_lbl)
	for d_key in [Difficulty.EASY, Difficulty.NORMAL, Difficulty.NIGHTMARE]:
		var cfg: Dictionary = DIFFICULTY_CONFIG[d_key]
		var prefix: String = "✓ " if difficulty == d_key else ""
		tab_list.add_child(_create_menu_button(
			"%s%s (урон x%.2f, награда x%.2f)" % [prefix, cfg["name"], cfg["damage_mul"], cfg["reward_mul"]],
			Callable(self, "_select_difficulty_in_setup").bind(d_key)
		))
	var launch_btn := _create_menu_button("ЗАПУСТИТЬ ВЫЛАЗКУ", Callable(self, "_start_game"))
	launch_btn.custom_minimum_size = Vector2(0, 50)
	tab_list.add_child(launch_btn)

func _set_shop_filter(new_filter: String) -> void:
	shop_filter = new_filter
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

func _buy_skin_card(skin: Dictionary, role: String) -> void:
	var skin_id: String = str(skin.get("id", ""))
	var price: int = int(skin.get("price", 0))
	if coins >= price and not owned_skins.has(skin_id):
		coins -= price
		owned_skins.append(skin_id)
		_set_selected_skin_for_role(role, skin_id)
		_add_achievement_progress("collector", 1)
		_save_game()
		_rebuild_preview_model(skin, role)
		_refresh_menu_header()
		_populate_menu_tab()

func _select_skin_card(skin: Dictionary, role: String) -> void:
	var skin_id: String = str(skin.get("id", ""))
	_set_selected_skin_for_role(role, skin_id)
	_save_game()
	_rebuild_preview_model(skin, role)
	_populate_menu_tab()

func _build_shop_content() -> void:
	var filter_row := HBoxContainer.new()
	tab_list.add_child(filter_row)
	for pair in [["character", "ЛЮДИ"], ["guard", "ОХРАНА"], ["monster", "МОНСТРЫ"]]:
		var b := _create_menu_button(("✓ " if shop_filter == pair[0] else "") + str(pair[1]), Callable(self, "_set_shop_filter").bind(pair[0]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		filter_row.add_child(b)
	var upg_panel := PanelContainer.new()
	_style_panel(upg_panel, Color(0.08, 0.10, 0.13, 0.9), Color(0.3, 0.45, 0.55, 0.7))
	tab_list.add_child(upg_panel)
	var upg_box := VBoxContainer.new()
	upg_panel.add_child(upg_box)
	var upg_label := Label.new()
	upg_label.text = "УЛУЧШЕНИЯ (40 монет): Фонарь ур.%d | Батарея ур.%d | Скрытность ур.%d" % [
		int(upgrades.get("flash", 1)), int(upgrades.get("battery", 1)), int(upgrades.get("stealth", 1))
	]
	upg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	upg_box.add_child(upg_label)
	var upg_btns := HBoxContainer.new()
	upg_box.add_child(upg_btns)
	for key_pair in [["flash", "+Фонарь"], ["battery", "+Батарея"], ["stealth", "+Скрытность"]]:
		var b := _create_menu_button(str(key_pair[1]), Callable(self, "_buy_upgrade_slot").bind(key_pair[0]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		upg_btns.add_child(b)
	for skin in SKINS:
		if str(skin.get("category", "")) != shop_filter:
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
		rar_lbl.text = "[%s]" % str(RARITY_NAMES.get(rarity, "Обычный"))
		rar_lbl.add_theme_color_override("font_color", r_color)
		top_line.add_child(rar_lbl)
		var desc_lbl := Label.new()
		desc_lbl.text = str(skin.get("desc", ""))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 12)
		desc_lbl.add_theme_color_override("font_color", Color(0.72, 0.78, 0.86))
		c_box.add_child(desc_lbl)
		if not is_owned:
			var price: int = int(skin.get("price", 0))
			var buy_btn := _create_menu_button("КУПИТЬ (%d)" % price, Callable(self, "_buy_skin_card").bind(skin, shop_filter))
			buy_btn.disabled = coins < price
			c_box.add_child(buy_btn)
		else:
			var select_btn := _create_menu_button("ВЫБРАНО" if is_selected else "ВЫБРАТЬ", Callable(self, "_select_skin_card").bind(skin, shop_filter))
			select_btn.disabled = is_selected
			c_box.add_child(select_btn)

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
		t.text = "%s  (%d/%d)  +%d монет" % [str(ach.get("title", "")), mini(prog, target), target, int(ach.get("reward", 0))]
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
	if camera != null and is_instance_valid(camera):
		camera.fov = fov_setting
	_save_game()
	_populate_menu_tab()

func _toggle_shake() -> void:
	camera_shake_enabled = not camera_shake_enabled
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

func _toggle_light_saver() -> void:
	smart_light_saver = not smart_light_saver
	_save_game()
	_populate_menu_tab()

func _toggle_auto_rotate() -> void:
	auto_rotate_preview = not auto_rotate_preview
	_save_game()
	_populate_menu_tab()

func _build_settings_content() -> void:
	var gfx_card := PanelContainer.new()
	_style_panel(gfx_card, Color(0.09, 0.12, 0.17, 0.95), Color(0.35, 0.85, 0.95, 0.9))
	tab_list.add_child(gfx_card)
	var gfx_box := VBoxContainer.new()
	gfx_box.add_theme_constant_override("separation", 6)
	gfx_card.add_child(gfx_box)
	var gfx_title := Label.new()
	gfx_title.text = "ГРАФИКА"
	gfx_title.add_theme_font_size_override("font_size", 17)
	gfx_title.add_theme_color_override("font_color", Color(0.40, 0.92, 1.0))
	gfx_box.add_child(gfx_title)
	gfx_box.add_child(_create_menu_button("КАЧЕСТВО: %s" % _gfx_name().to_upper(), Callable(self, "_cycle_graphics")))
	var gfx_info := Label.new()
	gfx_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gfx_info.add_theme_font_size_override("font_size", 12)
	gfx_info.add_theme_color_override("font_color", Color(0.74, 0.82, 0.92))
	gfx_info.text = "Тени: %s | Свечение: %s | Туман: %s | Частицы: %s | Кожа SSS: %s\nИсточников света: %d | Текстуры: %d px | Реквизит: %d | Масштаб рендера: %.2f" % [
		"ДА" if _gfx_shadows() else "НЕТ",
		"ДА" if _gfx_glow() else "НЕТ",
		"ДА" if _gfx_fog() else "НЕТ",
		"ДА" if _gfx_particles() else "НЕТ",
		"ДА" if _gfx_sss() else "НЕТ",
		_gfx_light_budget(), _gfx_tex_size(), _gfx_prop_budget(), float(_gfx("scale", 1.0))
	]
	gfx_box.add_child(gfx_info)
	tab_list.add_child(_create_menu_button("ЧУВСТВИТЕЛЬНОСТЬ: %.4f" % sensitivity, Callable(self, "_toggle_sens")))
	tab_list.add_child(_create_menu_button("УГОЛ ОБЗОРА (FOV): %.0f°" % fov_setting, Callable(self, "_cycle_fov")))
	tab_list.add_child(_create_menu_button("ТРЯСКА КАМЕРЫ: %s" % ("ВКЛ" if camera_shake_enabled else "ВЫКЛ"), Callable(self, "_toggle_shake")))
	tab_list.add_child(_create_menu_button("МУЗЫКА МЕНЮ: %s" % ("ВКЛ" if music_enabled else "ВЫКЛ"), Callable(self, "_toggle_music")))
	tab_list.add_child(_create_menu_button("ЗВУКИ: %s" % ("ВКЛ" if sfx_enabled else "ВЫКЛ"), Callable(self, "_toggle_sfx")))
	tab_list.add_child(_create_menu_button("КОМПАС: %s" % ("ВКЛ" if show_compass else "ВЫКЛ"), Callable(self, "_toggle_compass")))
	tab_list.add_child(_create_menu_button("ПОДСКАЗКИ: %s" % ("ВКЛ" if show_hints else "ВЫКЛ"), Callable(self, "_toggle_hints")))
	tab_list.add_child(_create_menu_button("НИЖНИЙ ХОТБАР: %s" % ("ВКЛ" if show_bottom_hotbar else "ВЫКЛ"), Callable(self, "_toggle_hotbar")))
	tab_list.add_child(_create_menu_button("ЭКОНОМИЯ ФОНАРЯ: %s" % ("ВКЛ" if smart_light_saver else "ВЫКЛ"), Callable(self, "_toggle_light_saver")))
	tab_list.add_child(_create_menu_button("АВТОВРАЩЕНИЕ ПРЕВЬЮ: %s" % ("ВКЛ" if auto_rotate_preview else "ВЫКЛ"), Callable(self, "_toggle_auto_rotate")))
	var test_lbl := Label.new()
	test_lbl.text = "ТЕСТ КАТ-СЦЕН (без наград и прогресса):"
	test_lbl.add_theme_font_size_override("font_size", 14)
	test_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.35))
	tab_list.add_child(test_lbl)
	tab_list.add_child(_create_menu_button("КАТ-СЦЕНА: ПОБЕДА (16 с)", Callable(self, "_test_cutscene").bind(true)))
	tab_list.add_child(_create_menu_button("КАТ-СЦЕНА: ПОРАЖЕНИЕ (12 с)", Callable(self, "_test_cutscene").bind(false)))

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
	hover.bg_color = Color(0.19, 0.22, 0.30, 0.98)
	hover.border_color = Color(0.95, 0.26, 0.30, 1.0)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.mouse_entered.connect(func() -> void:
		var tw := btn.create_tween()
		tw.set_trans(Tween.TRANS_CUBIC)
		tw.set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "position:x", 6.0, 0.12)
	)
	btn.mouse_exited.connect(func() -> void:
		var tw := btn.create_tween()
		tw.set_trans(Tween.TRANS_CUBIC)
		tw.set_ease(Tween.EASE_OUT)
		tw.tween_property(btn, "position:x", 0.0, 0.12)
	)
	if callback.is_valid():
		btn.pressed.connect(func() -> void:
			click_burst = 0.06
			var press_tw := btn.create_tween()
			press_tw.tween_property(btn, "modulate", Color(1.25, 1.25, 1.25, 1.0), 0.06)
			press_tw.tween_property(btn, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.10)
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
		continue_btn.text = "ПРОДОЛЖИТЬ" if has_active_run else "ПРОДОЛЖИТЬ (НЕТ)"

# ============================================================================
#  МАТЕРИАЛЫ И ПРОЦЕДУРНЫЕ ТЕКСТУРЫ (РАЗРЕШЕНИЕ ЗАВИСИТ ОТ ГРАФИКИ)
# ============================================================================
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
	var size: int = _gfx_tex_size()
	var key: String = "%s_%d_%s_%s" % [pattern_kind, size, tint.to_html(true), stripe_tint.to_html(true)]
	if _texture_cache.has(key):
		return _texture_cache[key] as ImageTexture
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var seam_step: int = maxi(8, size / 4)
	for y in range(size):
		for x in range(size):
			var fx: float = float(x) / float(size)
			var fy: float = float(y) / float(size)
			var col: Color = tint
			match pattern_kind:
				"cloth":
					var weave: float = sin(fx * 180.0) * cos(fy * 180.0) * 0.065
					var seam: float = 0.84 if (x % seam_step == 0 or y % seam_step == 0) else 1.0
					col = Color(
						clampf((tint.r + weave) * seam, 0.0, 1.0),
						clampf((tint.g + weave) * seam, 0.0, 1.0),
						clampf((tint.b + weave) * seam, 0.0, 1.0), 1.0
					)
				"skin":
					var pore: float = sin(fx * 240.0 + cos(fy * 210.0) * 2.2) * 0.038
					var warmth: float = sin(fy * PI) * 0.028
					col = Color(
						clampf(tint.r + pore + warmth, 0.0, 1.0),
						clampf(tint.g + pore * 0.85, 0.0, 1.0),
						clampf(tint.b + pore * 0.68, 0.0, 1.0), 1.0
					)
				"chitin":
					var ridge: float = absf(sin(fy * 64.0 + sin(fx * 28.0) * 0.7))
					var crack: float = 0.58 if (x % seam_step == 0 and sin(fy * 32.0) > 0.25) else 1.0
					col = tint.lerp(stripe_tint, (1.0 - ridge) * 0.42) * crack
					col.a = 1.0
				"guard_vest":
					var mesh_pat: float = sin(fx * 140.0) * sin(fy * 140.0) * 0.055
					if absf(fy - 0.52) < 0.065:
						col = stripe_tint
					else:
						col = Color(
							clampf(tint.r + mesh_pat, 0.0, 1.0),
							clampf(tint.g + mesh_pat, 0.0, 1.0),
							clampf(tint.b + mesh_pat, 0.0, 1.0), 1.0
						)
				_:
					var grit: float = sin(fx * 110.0) * cos(fy * 110.0) * 0.055
					col = Color(
						clampf(tint.r + grit, 0.0, 1.0),
						clampf(tint.g + grit, 0.0, 1.0),
						clampf(tint.b + grit, 0.0, 1.0), 1.0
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

# ============================================================================
#  МОДЕЛИ: КАПСУЛЫ, ПАЛЬЦЫ, ОБВЯЗКА, РЕСПИРАТОР, ДВОЙНАЯ ЧЕЛЮСТЬ, ХВОСТ
# ============================================================================
func _skin_mat(tone: Color) -> StandardMaterial3D:
	var m := _mat_hd(tone, "skin", 0.42, 0.0, tone.darkened(0.2))
	if _gfx_sss():
		m.subsurf_scattering_enabled = true
		m.subsurf_scattering_strength = 0.35
		m.rim_enabled = true
		m.rim = 0.35
		m.rim_tint = 0.6
	return m

func _add_rig_capsule(parent: Node3D, part_name: String, radius: float, height: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part_name
	var caps := CapsuleMesh.new()
	caps.radius = radius
	caps.height = height
	mi.mesh = caps
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _add_rig_taper(parent: Node3D, part_name: String, r_top: float, r_bottom: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part_name
	var cyl := CylinderMesh.new()
	cyl.top_radius = r_top
	cyl.bottom_radius = r_bottom
	cyl.height = h
	mi.mesh = cyl
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _add_rig_torus(parent: Node3D, part_name: String, r_inner: float, r_outer: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part_name
	var tor := TorusMesh.new()
	tor.inner_radius = r_inner
	tor.outer_radius = r_outer
	mi.mesh = tor
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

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
	if not explicit_style.is_empty():
		return explicit_style
	var hat: String = str(skin.get("hat", ""))
	if hat == "helmet":
		return "digger"
	if hat == "guard_helmet":
		return "guard"
	return "roofer"

func _build_humanoid_rig(skin: Dictionary, role: String, archetype: String) -> Node3D:
	var style: String = _resolve_rig_style(skin, role)
	var root := Node3D.new()
	root.name = "VisualRig"
	root.set_meta("style", style)
	var is_monster: bool = style == "monster"
	var is_guard: bool = style == "guard"
	var is_roofer: bool = style == "roofer"
	var is_digger: bool = style == "digger"
	var raw_skin_tone: Color = skin.get("skin_tone", Color(0.78, 0.58, 0.45))
	var body_color: Color = skin.get("body_color", Color(0.18, 0.25, 0.33))
	var accent_color: Color = skin.get("accent_color", Color(0.92, 0.48, 0.12))
	var eye_color: Color = skin.get("eye_color", Color(0.24, 0.56, 0.84))
	var hat_type: String = str(skin.get("hat", "none"))
	var skin_m := _skin_mat(raw_skin_tone)
	var brow_m := _mat_hd(raw_skin_tone.darkened(0.3), "skin", 0.55, 0.0)
	var lid_m := _skin_mat(raw_skin_tone.darkened(0.12))
	var lip_m := _skin_mat(raw_skin_tone.darkened(0.3))
	var cloth_m := _mat_hd(body_color, "chitin" if is_monster else "cloth", 0.62, 0.14 if not is_monster else 0.3, accent_color)
	var armor_m := _mat_hd(body_color.lightened(0.14), "metal_plate", 0.32, 0.66, accent_color)
	var accent_m := _mat_hd(accent_color, "guard_vest" if is_guard else "cloth", 0.44, 0.3, Color(0.98, 0.92, 0.72))
	var joint_m := _mat_hd(body_color.darkened(0.25), "chitin" if is_monster else "metal_plate", 0.5, 0.4)
	var metal_m := _mat_hd(Color(0.72, 0.76, 0.82), "metal_plate", 0.22, 0.9)
	var rubber_m := _mat_pbr(Color(0.10, 0.11, 0.13), 0.85, 0.05)
	var glow_m := _material(accent_color, true)
	glow_m.emission_energy_multiplier = 1.7
	var sclera_m := _mat_pbr(Color(0.99, 0.98, 0.96), 0.1, 0.0)
	var iris_m := _mat_pbr(eye_color, 0.12, 0.1) if not is_monster else _material(eye_color, true)
	var pupil_m := _mat_pbr(Color(0.01, 0.01, 0.015), 0.05, 0.0)
	var highlight_m := _material(Color(1, 1, 1), true)
	var tooth_m := _mat_pbr(Color(0.96, 0.93, 0.84), 0.2, 0.05)
	var mouth_m := _mat_pbr(Color(0.14, 0.01, 0.02), 0.85, 0.0)
	var core_m := _material(accent_color, true)
	core_m.emission_energy_multiplier = 2.4
	root.set_meta("core_mat", core_m)
	var scale_h: float = 1.0
	var width_mul: float = 1.0
	var arm_len_mul: float = 1.0
	var hunch: float = 0.0
	if is_guard:
		width_mul = 1.12
		scale_h = 1.06
	elif is_roofer:
		width_mul = 0.92
		scale_h = 1.06
		arm_len_mul = 1.12
		hunch = -0.08
	elif is_digger:
		width_mul = 1.2
		scale_h = 0.97
		hunch = -0.16
	if is_monster:
		scale_h = 1.28 if archetype == "tall" else (1.22 if archetype == "heavy" else 1.1)
		width_mul = 1.42 if archetype == "heavy" else 1.08
		arm_len_mul = 1.42
		hunch = -0.32
	root.set_meta("hunch", hunch)
	var pelvis := Node3D.new()
	pelvis.name = "Pelvis"
	pelvis.position = Vector3(0.0, 0.92 * scale_h, 0.0)
	root.add_child(pelvis)
	_add_rig_capsule(pelvis, "PelvisMesh", 0.17 * width_mul, 0.34, Vector3.ZERO, cloth_m)
	if not is_monster:
		_add_rig_part(pelvis, "Belt", Vector3(0.4 * width_mul, 0.07, 0.28 * width_mul), Vector3(0.0, 0.07, 0.0), accent_m)
		_add_rig_part(pelvis, "BeltBuckle", Vector3(0.09, 0.06, 0.03), Vector3(0.0, 0.07, -0.15 * width_mul), metal_m)
		for s in [-1.0, 1.0]:
			_add_rig_part(pelvis, "Pouch", Vector3(0.09, 0.12, 0.07), Vector3(float(s) * 0.16 * width_mul, 0.0, -0.12 * width_mul), joint_m)
			_add_rig_part(pelvis, "PouchFlap", Vector3(0.095, 0.03, 0.075), Vector3(float(s) * 0.16 * width_mul, 0.06, -0.12 * width_mul), accent_m)
		_add_rig_part(pelvis, "BackPack", Vector3(0.27, 0.32, 0.13), Vector3(0.0, 0.27, 0.18), joint_m)
		_add_rig_part(pelvis, "PackStrap", Vector3(0.28, 0.04, 0.14), Vector3(0.0, 0.33, 0.18), accent_m)
		if is_roofer:
			var coil := _add_rig_torus(pelvis, "RopeCoil", 0.10, 0.16, Vector3(0.0, 0.27, 0.26), accent_m)
			coil.rotation.x = 1.2
			var coil2 := _add_rig_torus(pelvis, "RopeCoil2", 0.09, 0.14, Vector3(0.0, 0.33, 0.26), accent_m)
			coil2.rotation.x = 1.2
			var biner := _add_rig_torus(pelvis, "Carabiner", 0.03, 0.05, Vector3(0.19 * width_mul, 0.02, -0.1), metal_m)
			biner.rotation.z = 0.4
			for s in [-1.0, 1.0]:
				var loop := _add_rig_torus(pelvis, "LegLoop", 0.07, 0.10, Vector3(float(s) * 0.12 * width_mul, -0.12, 0.0), accent_m)
				loop.rotation.x = PI * 0.5
		if is_digger:
			_add_rig_capsule(pelvis, "Tank", 0.075, 0.34, Vector3(0.09, 0.28, 0.25), metal_m)
			_add_rig_capsule(pelvis, "TankValve", 0.03, 0.10, Vector3(0.09, 0.47, 0.25), accent_m)
		if is_guard:
			_add_rig_part(pelvis, "Baton", Vector3(0.035, 0.28, 0.035), Vector3(-0.21 * width_mul, -0.02, 0.06), rubber_m)
			_add_rig_part(pelvis, "BatonGrip", Vector3(0.045, 0.08, 0.045), Vector3(-0.21 * width_mul, 0.10, 0.06), accent_m)
	else:
		for sp in range(7):
			var sy: float = 0.08 + float(sp) * 0.10
			var spike := _add_rig_taper(pelvis, "Spine_%d" % sp, 0.004, 0.055, 0.18, Vector3(0.0, sy, 0.17), tooth_m)
			spike.rotation.x = -0.75
		var tail0 := Node3D.new()
		tail0.name = "Tail0"
		tail0.position = Vector3(0.0, -0.02, 0.16)
		pelvis.add_child(tail0)
		_add_rig_capsule(tail0, "TailMesh0", 0.065, 0.32, Vector3(0.0, 0.0, 0.14), joint_m).rotation.x = 1.35
		var tail1 := Node3D.new()
		tail1.name = "Tail1"
		tail1.position = Vector3(0.0, -0.02, 0.28)
		tail0.add_child(tail1)
		_add_rig_capsule(tail1, "TailMesh1", 0.05, 0.30, Vector3(0.0, 0.0, 0.13), joint_m).rotation.x = 1.3
		var tail2 := Node3D.new()
		tail2.name = "Tail2"
		tail2.position = Vector3(0.0, 0.0, 0.26)
		tail1.add_child(tail2)
		_add_rig_capsule(tail2, "TailMesh2", 0.032, 0.24, Vector3(0.0, 0.0, 0.10), joint_m).rotation.x = 1.25
		_add_rig_taper(tail2, "TailBlade", 0.003, 0.05, 0.26, Vector3(0.0, 0.02, 0.22), tooth_m).rotation.x = 1.45
	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0.0, 0.10, 0.0)
	torso.rotation.x = hunch
	pelvis.add_child(torso)
	_add_rig_capsule(torso, "Waist", 0.15 * width_mul, 0.26, Vector3(0.0, 0.07 * scale_h, 0.0), cloth_m if not is_monster else skin_m)
	_add_rig_capsule(torso, "Abdomen", 0.168 * width_mul, 0.30, Vector3(0.0, 0.2 * scale_h, 0.0), cloth_m if not is_monster else skin_m)
	var chest := Node3D.new()
	chest.name = "Chest"
	chest.position = Vector3(0.0, 0.28 * scale_h, 0.0)
	torso.add_child(chest)
	_add_rig_capsule(chest, "ChestMesh", 0.215 * width_mul, 0.52, Vector3(0.0, 0.15 * scale_h, 0.0), cloth_m)
	if not is_monster:
		_add_rig_part(chest, "ChestPlate", Vector3(0.35 * width_mul, 0.27 * scale_h, 0.06), Vector3(0.0, 0.16 * scale_h, -0.16 * width_mul), armor_m)
		_add_rig_part(chest, "PlateLower", Vector3(0.30 * width_mul, 0.10 * scale_h, 0.05), Vector3(0.0, 0.0, -0.17 * width_mul), armor_m)
		_add_rig_part(chest, "GlowTrim", Vector3(0.30 * width_mul, 0.02, 0.02), Vector3(0.0, 0.05 * scale_h, -0.20 * width_mul), glow_m)
		_add_rig_part(chest, "Collar", Vector3(0.26 * width_mul, 0.06, 0.20 * width_mul), Vector3(0.0, 0.32 * scale_h, 0.0), joint_m)
		for s in [-1.0, 1.0]:
			var strap := _add_rig_part(chest, "Strap", Vector3(0.05, 0.36 * scale_h, 0.02), Vector3(float(s) * 0.12 * width_mul, 0.16 * scale_h, -0.18 * width_mul), accent_m)
			strap.rotation.z = float(s) * 0.18
			_add_rig_part(chest, "StrapBuckle", Vector3(0.055, 0.04, 0.03), Vector3(float(s) * 0.10 * width_mul, 0.10 * scale_h, -0.19 * width_mul), metal_m)
		if is_guard:
			var siren_m := _material(Color(1.0, 0.15, 0.15), true)
			siren_m.emission_energy_multiplier = 0.5
			_add_rig_sphere(chest, "ShoulderSiren", 0.05, Vector3(-0.33, 0.40, 0.0), siren_m)
			root.set_meta("alarm_mat", siren_m)
			_add_rig_part(chest, "Radio", Vector3(0.07, 0.11, 0.05), Vector3(0.21 * width_mul, 0.30, -0.12), rubber_m)
			_add_rig_part(chest, "RadioAntenna", Vector3(0.012, 0.16, 0.012), Vector3(0.21 * width_mul, 0.42, -0.12), joint_m)
			_add_rig_part(chest, "Badge", Vector3(0.06, 0.06, 0.02), Vector3(-0.12 * width_mul, 0.24 * scale_h, -0.20 * width_mul), accent_m)
			_add_rig_part(chest, "BackPlate", Vector3(0.32 * width_mul, 0.26 * scale_h, 0.05), Vector3(0.0, 0.16 * scale_h, 0.16 * width_mul), armor_m)
		if is_digger:
			for px in [-0.11, 0.0, 0.11]:
				_add_rig_part(chest, "ChestPouch", Vector3(0.085, 0.10, 0.055), Vector3(px * width_mul, 0.02, -0.19 * width_mul), joint_m)
			_add_rig_part(chest, "LampBracket", Vector3(0.10, 0.05, 0.04), Vector3(0.0, 0.30 * scale_h, -0.18 * width_mul), metal_m)
		if is_roofer:
			_add_rig_part(chest, "ChestRig", Vector3(0.22 * width_mul, 0.05, 0.04), Vector3(0.0, 0.22 * scale_h, -0.19 * width_mul), accent_m)
			var asc := _add_rig_torus(chest, "Ascender", 0.03, 0.05, Vector3(0.10 * width_mul, 0.20 * scale_h, -0.20 * width_mul), metal_m)
			asc.rotation.y = 0.5
	else:
		_add_rig_sphere(chest, "MonsterCore", 0.095, Vector3(0.0, 0.16 * scale_h, -0.16), core_m)
		var halo := _add_rig_sphere(chest, "CoreHalo", 0.14, Vector3(0.0, 0.16 * scale_h, -0.14), core_m)
		halo.scale = Vector3(1.0, 1.0, 0.55)
		for r in range(7):
			var ry: float = 0.0 + float(r) * 0.055
			var rib := _add_rig_part(chest, "Rib_%d" % r, Vector3(0.52 * width_mul, 0.032, 0.36 * width_mul), Vector3(0.0, ry, 0.0), tooth_m if r % 2 == 0 else joint_m)
			rib.rotation.z = sin(float(r)) * 0.06
		for s in [-1.0, 1.0]:
			var sh_spike := _add_rig_taper(chest, "ShoulderSpike", 0.004, 0.065, 0.28, Vector3(float(s) * 0.31 * width_mul, 0.34, 0.02), tooth_m)
			sh_spike.rotation.z = -float(s) * 0.65
			var sh_spike2 := _add_rig_taper(chest, "ShoulderSpike2", 0.003, 0.045, 0.20, Vector3(float(s) * 0.26 * width_mul, 0.40, 0.10), tooth_m)
			sh_spike2.rotation.z = -float(s) * 0.45
		_add_rig_part(chest, "SternumVein", Vector3(0.02, 0.28 * scale_h, 0.02), Vector3(0.0, 0.14 * scale_h, -0.20 * width_mul), glow_m)
	var shoulder_span: float = 0.31 * width_mul
	for s in [-1.0, 1.0]:
		var pauldron := _add_rig_sphere(chest, "Pauldron", 0.125 * width_mul, Vector3(float(s) * shoulder_span, 0.27 * scale_h, 0.0), armor_m if not is_monster else joint_m)
		pauldron.scale = Vector3(1.12, 0.78, 1.12)
	var neck := Node3D.new()
	neck.name = "Neck"
	neck.position = Vector3(0.0, 0.31 * scale_h, -0.02 if is_monster else 0.0)
	chest.add_child(neck)
	_add_rig_capsule(neck, "NeckMesh", 0.062 * width_mul, 0.20, Vector3(0.0, 0.07 * scale_h, 0.0), skin_m)
	var head_node := Node3D.new()
	head_node.name = "Head"
	head_node.position = Vector3(0.0, 0.13 * scale_h, 0.0)
	neck.add_child(head_node)
	var cranium := MeshInstance3D.new()
	var head_sphere := SphereMesh.new()
	head_sphere.radius = 0.15 * (1.1 if archetype == "heavy" else 1.0)
	head_sphere.height = 0.34 * (1.2 if archetype == "tall" else 1.0)
	cranium.mesh = head_sphere
	cranium.position = Vector3(0.0, 0.15, 0.0)
	cranium.material_override = skin_m
	head_node.add_child(cranium)
	if not is_monster:
		_add_rig_part(head_node, "Jaw", Vector3(0.115, 0.06, 0.10), Vector3(0.0, 0.05, -0.06), skin_m)
		_add_rig_part(head_node, "Chin", Vector3(0.06, 0.03, 0.04), Vector3(0.0, 0.03, -0.11), skin_m)
		for s in [-1.0, 1.0]:
			var ear := _add_rig_sphere(head_node, "Ear", 0.032, Vector3(float(s) * 0.15, 0.15, 0.0), skin_m)
			ear.scale = Vector3(0.5, 1.0, 0.8)
		for side in [-1.0, 1.0]:
			var s: float = float(side)
			var eye_x: float = s * 0.055
			var eye_y: float = 0.165
			var eye_z: float = -0.132
			_add_rig_sphere(head_node, "EyeBall", 0.027, Vector3(eye_x, eye_y, eye_z), sclera_m)
			_add_rig_sphere(head_node, "Iris", 0.016, Vector3(eye_x, eye_y, eye_z - 0.016), iris_m)
			_add_rig_sphere(head_node, "Pupil", 0.008, Vector3(eye_x, eye_y, eye_z - 0.024), pupil_m)
			_add_rig_sphere(head_node, "EyeHighlight", 0.0042, Vector3(eye_x + 0.005, eye_y + 0.005, eye_z - 0.027), highlight_m)
			var lid_tag: String = "L" if s < 0.0 else "R"
			_add_rig_part(head_node, "UpperLid" + lid_tag, Vector3(0.056, 0.013, 0.034), Vector3(eye_x, eye_y + 0.021, eye_z - 0.008), lid_m)
			_add_rig_part(head_node, "LowerLid" + lid_tag, Vector3(0.05, 0.009, 0.03), Vector3(eye_x, eye_y - 0.021, eye_z - 0.008), lid_m)
			var brow := _add_rig_part(head_node, "Eyebrow" + lid_tag, Vector3(0.062, 0.014, 0.024), Vector3(eye_x, eye_y + 0.037, eye_z - 0.01), brow_m)
			brow.rotation.z = -s * 0.11
		_add_rig_part(head_node, "Nose", Vector3(0.026, 0.048, 0.036), Vector3(0.0, 0.12, -0.15), skin_m)
		_add_rig_part(head_node, "MouthLine", Vector3(0.068, 0.011, 0.024), Vector3(0.0, 0.075, -0.14), lip_m)
	else:
		var skull := _add_rig_part(head_node, "SkullCrest", Vector3(0.15, 0.06, 0.22), Vector3(0.0, 0.24, 0.02), joint_m)
		skull.rotation.x = -0.15
		for s in [-1.0, 1.0]:
			var crest := _add_rig_taper(head_node, "CrestSpike", 0.003, 0.035, 0.14, Vector3(float(s) * 0.06, 0.30, 0.06), tooth_m)
			crest.rotation.x = -0.4
		var jaw := Node3D.new()
		jaw.name = "Jaw"
		jaw.position = Vector3(0.0, 0.08, -0.06)
		head_node.add_child(jaw)
		_add_rig_part(jaw, "JawMesh", Vector3(0.16, 0.055, 0.18), Vector3(0.0, -0.02, -0.05), mouth_m)
		_add_rig_part(jaw, "JawBone", Vector3(0.17, 0.02, 0.19), Vector3(0.0, -0.05, -0.05), joint_m)
		for tx in range(5):
			var fx: float = (float(tx) - 2.0) * 0.032
			_add_rig_taper(jaw, "LowerTooth", 0.002, 0.013, 0.06, Vector3(fx, 0.02, -0.12), tooth_m)
		for tx in range(5):
			var fx2: float = (float(tx) - 2.0) * 0.032
			var up := _add_rig_taper(head_node, "UpperTooth", 0.002, 0.014, 0.07, Vector3(fx2, 0.09, -0.13), tooth_m)
			up.rotation.x = PI
		for side in [-1.0, 1.0]:
			var s: float = float(side)
			_add_rig_sphere(head_node, "MonsterEye", 0.033, Vector3(s * 0.058, 0.17, -0.13), iris_m)
			_add_rig_part(head_node, "SlitPupil", Vector3(0.006, 0.026, 0.01), Vector3(s * 0.058, 0.17, -0.158), pupil_m)
			_add_rig_part(head_node, "MonsterRidge", Vector3(0.08, 0.024, 0.048), Vector3(s * 0.058, 0.205, -0.14), joint_m)
			var cheek := _add_rig_taper(head_node, "CheekSpike", 0.002, 0.028, 0.12, Vector3(s * 0.14, 0.12, -0.02), tooth_m)
			cheek.rotation.z = -s * 1.1
	_build_headgear(head_node, hat_type, accent_color, iris_m, metal_m, tooth_m, cloth_m, glow_m)
	var upper_arm_len: float = 0.3 * scale_h * arm_len_mul
	var forearm_len: float = 0.28 * scale_h * arm_len_mul
	for side in [-1.0, 1.0]:
		var s: float = float(side)
		var side_name: String = "Left" if s < 0.0 else "Right"
		var arm_pivot := Node3D.new()
		arm_pivot.name = side_name + "Arm"
		arm_pivot.position = Vector3(s * shoulder_span, 0.25 * scale_h, 0.0)
		chest.add_child(arm_pivot)
		_add_rig_capsule(arm_pivot, side_name + "UpperArm", 0.062 * width_mul, upper_arm_len + 0.1, Vector3(0.0, -upper_arm_len * 0.5, 0.0), cloth_m)
		_add_rig_sphere(arm_pivot, side_name + "Elbow", 0.062 * width_mul, Vector3(0.0, -upper_arm_len, 0.0), joint_m)
		if not is_monster:
			_add_rig_part(arm_pivot, side_name + "ElbowPad", Vector3(0.08 * width_mul, 0.07, 0.05), Vector3(0.0, -upper_arm_len, -0.05 * width_mul), armor_m)
		var forearm := Node3D.new()
		forearm.name = side_name + "Forearm"
		forearm.position = Vector3(0.0, -upper_arm_len, 0.0)
		forearm.rotation.x = 0.24 if is_monster else 0.12
		arm_pivot.add_child(forearm)
		_add_rig_capsule(forearm, side_name + "ForearmMesh", 0.054 * width_mul, forearm_len + 0.08, Vector3(0.0, -forearm_len * 0.5, 0.0), joint_m if (is_guard or is_monster) else skin_m)
		if is_monster:
			_add_rig_part(forearm, "ArmVein", Vector3(0.014, forearm_len * 0.85, 0.014), Vector3(0.0, -forearm_len * 0.5, -0.055 * width_mul), glow_m)
			for sp in range(2):
				var elbow_spike := _add_rig_taper(forearm, "ForearmSpike", 0.002, 0.03, 0.14, Vector3(0.0, -forearm_len * (0.3 + float(sp) * 0.35), 0.05 * width_mul), tooth_m)
				elbow_spike.rotation.x = 1.9
		elif is_guard or is_digger:
			_add_rig_part(forearm, "Bracer", Vector3(0.078 * width_mul, 0.13, 0.078 * width_mul), Vector3(0.0, -forearm_len * 0.6, 0.0), armor_m)
		var hand := Node3D.new()
		hand.name = side_name + "Hand"
		hand.position = Vector3(0.0, -forearm_len, 0.0)
		forearm.add_child(hand)
		_add_rig_capsule(hand, side_name + "HandMesh", 0.05 * width_mul, 0.16, Vector3(0.0, -0.06, 0.0), joint_m if (is_guard or is_monster) else skin_m)
		if is_monster:
			for cl in range(4):
				var cx: float = (float(cl) - 1.5) * 0.028
				var claw := _add_rig_taper(hand, "Claw_%d" % cl, 0.002, 0.014, 0.18, Vector3(cx, -0.17, -0.02), tooth_m)
				claw.rotation.x = 0.42
		else:
			for fg in range(3):
				var fx3: float = (float(fg) - 1.0) * 0.026
				var finger := _add_rig_capsule(hand, "Finger_%d" % fg, 0.011, 0.075, Vector3(fx3, -0.14, -0.01), joint_m if is_guard else skin_m)
				finger.rotation.x = 0.25
			var thumb := _add_rig_capsule(hand, "Thumb", 0.012, 0.06, Vector3(s * 0.04, -0.10, -0.02), joint_m if is_guard else skin_m)
			thumb.rotation.z = s * 0.7
			if is_roofer:
				_add_rig_part(hand, "Glove", Vector3(0.062, 0.05, 0.062), Vector3(0.0, -0.03, 0.0), accent_m)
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
		_add_rig_capsule(leg_pivot, side_name + "Thigh", 0.077 * width_mul, thigh_len + 0.1, Vector3(0.0, -thigh_len * 0.5, 0.0), cloth_m)
		_add_rig_sphere(leg_pivot, side_name + "Knee", 0.072 * width_mul, Vector3(0.0, -thigh_len, 0.0), joint_m)
		if not is_monster:
			_add_rig_part(leg_pivot, "KneePad", Vector3(0.095 * width_mul, 0.10, 0.045), Vector3(0.0, -thigh_len, -0.062 * width_mul), armor_m)
			_add_rig_part(leg_pivot, "ThighStrap", Vector3(0.16 * width_mul, 0.035, 0.16 * width_mul), Vector3(0.0, -thigh_len * 0.35, 0.0), accent_m)
		else:
			var knee_spike := _add_rig_taper(leg_pivot, "KneeSpike", 0.002, 0.035, 0.16, Vector3(0.0, -thigh_len, -0.07 * width_mul), tooth_m)
			knee_spike.rotation.x = -1.4
		var shin := Node3D.new()
		shin.name = side_name + "Shin"
		shin.position = Vector3(0.0, -thigh_len, 0.0)
		leg_pivot.add_child(shin)
		_add_rig_capsule(shin, side_name + "ShinMesh", 0.062 * width_mul, shin_len + 0.08, Vector3(0.0, -shin_len * 0.5, 0.0), cloth_m if (is_guard or is_monster) else skin_m)
		if is_guard or is_digger:
			_add_rig_part(shin, "ShinGuard", Vector3(0.085 * width_mul, shin_len * 0.72, 0.035), Vector3(0.0, -shin_len * 0.5, -0.062 * width_mul), armor_m)
		var foot := Node3D.new()
		foot.name = side_name + "Foot"
		foot.position = Vector3(0.0, -shin_len, 0.0)
		shin.add_child(foot)
		_add_rig_part(foot, side_name + "FootMesh", Vector3(0.125 * width_mul, 0.075, 0.26), Vector3(0.0, -0.04, -0.05), joint_m)
		_add_rig_part(foot, side_name + "Sole", Vector3(0.135 * width_mul, 0.032, 0.27), Vector3(0.0, -0.085, -0.05), rubber_m if not is_monster else joint_m)
		if not is_monster:
			_add_rig_part(foot, side_name + "BootCuff", Vector3(0.13 * width_mul, 0.06, 0.14), Vector3(0.0, 0.04, 0.02), armor_m)
			for lz in range(2):
				_add_rig_part(foot, side_name + "Lace", Vector3(0.09 * width_mul, 0.012, 0.016), Vector3(0.0, 0.005, -0.04 - float(lz) * 0.05), accent_m)
		else:
			for tc in range(3):
				var tz: float = -0.10 - float(tc) * 0.05
				var toe := _add_rig_taper(foot, "ToeClaw", 0.002, 0.014, 0.10, Vector3((float(tc) - 1.0) * 0.05, -0.06, tz), tooth_m)
				toe.rotation.x = 1.35
	return root

func _build_headgear(
	head_node: Node3D,
	hat_type: String,
	accent_color: Color,
	eye_mat: StandardMaterial3D,
	metal_mat: StandardMaterial3D,
	tooth_mat: StandardMaterial3D,
	cloth_mat: StandardMaterial3D,
	glow_mat: StandardMaterial3D
) -> void:
	match hat_type:
		"roofer_rig":
			var helm := _mat_hd(accent_color, "metal_plate", 0.34, 0.55)
			var dome := _add_rig_sphere(head_node, "RooferCap", 0.156, Vector3(0.0, 0.235, 0.04), helm)
			dome.scale = Vector3(1.0, 0.66, 0.86)
			_add_rig_part(head_node, "CapBrim", Vector3(0.21, 0.022, 0.09), Vector3(0.0, 0.20, -0.12), helm)
			_add_rig_part(head_node, "CapStrap", Vector3(0.30, 0.018, 0.02), Vector3(0.0, 0.13, -0.02), cloth_mat)
			_add_rig_part(head_node, "HeadlampBody", Vector3(0.07, 0.045, 0.045), Vector3(0.0, 0.245, -0.09), metal_mat)
			_add_rig_part(head_node, "HeadlampLens", Vector3(0.05, 0.032, 0.02), Vector3(0.0, 0.245, -0.115), _material(Color(1.0, 0.94, 0.68), true))
			for s in [-1.0, 1.0]:
				var gog := _add_rig_torus(head_node, "Goggle", 0.021, 0.037, Vector3(float(s) * 0.055, 0.212, -0.128), metal_mat)
				gog.rotation.x = 1.35
				_add_rig_sphere(head_node, "GoggleLens", 0.021, Vector3(float(s) * 0.055, 0.212, -0.133), eye_mat)
			_add_rig_part(head_node, "GoggleBand", Vector3(0.31, 0.02, 0.02), Vector3(0.0, 0.212, 0.02), cloth_mat)
		"guard_helmet":
			var g_helm := _mat_hd(accent_color, "metal_plate", 0.3, 0.75)
			var dome := _add_rig_sphere(head_node, "GuardDome", 0.162, Vector3(0.0, 0.24, 0.03), g_helm)
			dome.scale = Vector3(1.0, 0.76, 0.92)
			_add_rig_part(head_node, "VisorSlit", Vector3(0.21, 0.032, 0.022), Vector3(0.0, 0.19, -0.146), glow_mat)
			_add_rig_part(head_node, "VisorFrame", Vector3(0.23, 0.055, 0.02), Vector3(0.0, 0.19, -0.14), g_helm)
			_add_rig_part(head_node, "ChinGuard", Vector3(0.15, 0.055, 0.07), Vector3(0.0, 0.05, -0.11), g_helm)
			_add_rig_part(head_node, "HelmetCrest", Vector3(0.03, 0.04, 0.24), Vector3(0.0, 0.31, 0.02), metal_mat)
			_add_rig_part(head_node, "Headlamp", Vector3(0.06, 0.04, 0.04), Vector3(0.0, 0.262, -0.10), _material(Color(1.0, 0.92, 0.55), true))
			for s in [-1.0, 1.0]:
				_add_rig_part(head_node, "EarCup", Vector3(0.04, 0.07, 0.06), Vector3(float(s) * 0.16, 0.16, 0.0), cloth_mat)
		"helmet":
			var helm_mat := _mat_hd(accent_color, "metal_plate", 0.4, 0.45)
			var dome := _add_rig_sphere(head_node, "DiggerHelmet", 0.16, Vector3(0.0, 0.236, 0.04), helm_mat)
			dome.scale = Vector3(1.0, 0.72, 0.9)
			_add_rig_part(head_node, "HelmetRidge", Vector3(0.035, 0.035, 0.26), Vector3(0.0, 0.30, 0.02), helm_mat)
			_add_rig_part(head_node, "HelmetBrim", Vector3(0.30, 0.022, 0.10), Vector3(0.0, 0.20, -0.11), helm_mat)
			_add_rig_part(head_node, "Headlamp", Vector3(0.06, 0.04, 0.04), Vector3(0.0, 0.248, -0.095), _material(Color(1.0, 0.95, 0.7), true))
			_add_rig_part(head_node, "Respirator", Vector3(0.115, 0.075, 0.06), Vector3(0.0, 0.07, -0.13), cloth_mat)
			for s in [-1.0, 1.0]:
				var filt := _add_rig_taper(head_node, "Filter", 0.028, 0.028, 0.035, Vector3(float(s) * 0.065, 0.07, -0.155), metal_mat)
				filt.rotation.x = 1.57
			var hose := _add_rig_capsule(head_node, "Hose", 0.018, 0.34, Vector3(0.09, -0.06, -0.02), cloth_mat)
			hose.rotation = Vector3(0.5, 0.0, -0.5)
		"ushanka":
			var fur := _mat_hd(Color(0.70, 0.74, 0.80), "cloth", 0.94, 0.0)
			_add_rig_part(head_node, "HatTop", Vector3(0.31, 0.12, 0.27), Vector3(0.0, 0.285, 0.03), fur)
			_add_rig_part(head_node, "HatFront", Vector3(0.28, 0.07, 0.06), Vector3(0.0, 0.26, -0.12), fur)
			for s in [-1.0, 1.0]:
				_add_rig_part(head_node, "EarFlap", Vector3(0.055, 0.14, 0.11), Vector3(float(s) * 0.165, 0.15, 0.02), fur)
			_add_rig_part(head_node, "HatBadge", Vector3(0.05, 0.05, 0.02), Vector3(0.0, 0.26, -0.15), glow_mat)
		"visor":
			_add_rig_part(head_node, "Visor", Vector3(0.23, 0.045, 0.05), Vector3(0.0, 0.20, -0.132), eye_mat)
			_add_rig_part(head_node, "VisorGlow", Vector3(0.21, 0.014, 0.022), Vector3(0.0, 0.185, -0.152), glow_mat)
			_add_rig_part(head_node, "VisorMount", Vector3(0.26, 0.03, 0.06), Vector3(0.0, 0.225, -0.10), metal_mat)
			for s in [-1.0, 1.0]:
				_add_rig_part(head_node, "VisorArm", Vector3(0.02, 0.02, 0.16), Vector3(float(s) * 0.15, 0.205, -0.03), metal_mat)
		"crown":
			var crown_m := _material(Color(1.0, 0.2, 0.3), true)
			_add_rig_part(head_node, "DevCrown", Vector3(0.25, 0.05, 0.25), Vector3(0.0, 0.31, 0.0), crown_m)
			for px in [-0.09, 0.0, 0.09]:
				_add_rig_taper(head_node, "CrownSpike", 0.002, 0.022, 0.10, Vector3(px, 0.37, -0.10), crown_m)
			_add_rig_sphere(head_node, "CrownGem", 0.025, Vector3(0.0, 0.33, -0.13), glow_mat)
		"horns":
			var horn_m := _mat_hd(Color(0.20, 0.18, 0.22), "chitin", 0.38, 0.3)
			for s in [-1.0, 1.0]:
				var sf: float = float(s)
				var horn := _add_rig_taper(head_node, "Horn", 0.005, 0.055, 0.36, Vector3(sf * 0.12, 0.33, 0.0), horn_m)
				horn.rotation.z = -sf * 0.42
				var horn2 := _add_rig_taper(head_node, "HornTip", 0.002, 0.032, 0.22, Vector3(sf * 0.21, 0.47, -0.02), horn_m)
				horn2.rotation.z = -sf * 0.85
				var horn3 := _add_rig_taper(head_node, "HornSmall", 0.002, 0.026, 0.14, Vector3(sf * 0.09, 0.28, 0.10), horn_m)
				horn3.rotation.z = -sf * 0.3
		"teeth":
			for s in [-1.0, 1.0]:
				var sf: float = float(s)
				var fang := _add_rig_taper(head_node, "Fang", 0.002, 0.022, 0.09, Vector3(sf * 0.078, 0.055, -0.15), tooth_mat)
				fang.rotation.x = PI
				var fang2 := _add_rig_taper(head_node, "FangSmall", 0.002, 0.014, 0.06, Vector3(sf * 0.045, 0.06, -0.155), tooth_mat)
				fang2.rotation.x = PI

func _animate_humanoid_rig(rig: Node3D, t: float, move_speed: float, is_chasing: bool, is_monster: bool, pose_name: String, delta: float = 0.016) -> void:
	if rig == null or not is_instance_valid(rig):
		return
	var pelvis := rig.get_node_or_null("Pelvis") as Node3D
	var torso := pelvis.get_node_or_null("Torso") as Node3D if pelvis != null else null
	var chest := torso.get_node_or_null("Chest") as Node3D if torso != null else null
	var neck := chest.get_node_or_null("Neck") as Node3D if chest != null else null
	var head_node := neck.get_node_or_null("Head") as Node3D if neck != null else null
	var l_arm := chest.get_node_or_null("LeftArm") as Node3D if chest != null else null
	var r_arm := chest.get_node_or_null("RightArm") as Node3D if chest != null else null
	var l_leg := pelvis.get_node_or_null("LeftLeg") as Node3D if pelvis != null else null
	var r_leg := pelvis.get_node_or_null("RightLeg") as Node3D if pelvis != null else null
	var smooth_k: float = clampf(delta * 10.0, 0.05, 1.0)
	var base_hunch: float = float(rig.get_meta("hunch", 0.0))
	var stride_freq: float = (11.0 if is_chasing else 6.6) if move_speed > 0.2 else 2.2
	var swing: float = clampf(move_speed / 4.2, 0.0, 1.25) * (0.72 if not is_monster else 0.95)
	var phase: float = t * stride_freq
	if pose_name == "stun":
		swing = 0.0
	if pelvis != null:
		var target_py: float = 0.92 + (absf(sin(phase)) * 0.06 * swing if move_speed > 0.2 else sin(t * 2.5) * 0.025)
		if pose_name == "stun":
			target_py = 0.78
		elif pose_name == "stalk":
			target_py = 0.80
		pelvis.position.y = lerpf(pelvis.position.y, target_py, smooth_k)
		pelvis.rotation.z = lerp_angle(pelvis.rotation.z, sin(phase) * 0.045 * swing, smooth_k)
	if torso != null:
		var extra_lean: float = -0.22 if is_chasing else 0.0
		if pose_name == "stalk":
			extra_lean = -0.34
		elif pose_name == "stun":
			extra_lean = 0.18
		var target_tx: float = base_hunch + extra_lean + sin(phase * 2.0) * 0.04 * swing + (sin(t * 1.9) * 0.025 if move_speed <= 0.2 else 0.0)
		var target_ty: float = sin(phase) * 0.09 * swing + (sin(t * 1.4) * 0.05 if move_speed <= 0.2 else 0.0)
		torso.rotation.x = lerp_angle(torso.rotation.x, target_tx, smooth_k)
		torso.rotation.y = lerp_angle(torso.rotation.y, target_ty, smooth_k)
	if chest != null:
		var breathe: float = sin(t * (4.5 if is_monster else 2.8)) * (0.055 if is_monster else 0.032)
		chest.scale = chest.scale.lerp(Vector3(1.0 + breathe, 1.0 + breathe * 0.65, 1.0 + breathe), smooth_k)
	if head_node != null:
		var target_hy: float = sin(t * 2.6) * 0.58 if pose_name == "scan" else (sin(t * 1.7) * 0.22 - sin(phase) * 0.06 * swing)
		var target_hx: float = sin(t * 2.1) * 0.08 + (-0.14 if is_monster else 0.0)
		if pose_name == "stun":
			target_hx = 0.35
			target_hy = sin(t * 3.0) * 0.1
		head_node.rotation.y = lerp_angle(head_node.rotation.y, target_hy, smooth_k)
		head_node.rotation.x = lerp_angle(head_node.rotation.x, target_hx, smooth_k)
		var blink: float = 1.0
		if not is_monster and fmod(t, 3.7) < 0.12:
			blink = 0.2
		for tag in ["L", "R"]:
			var lid := head_node.get_node_or_null("UpperLid" + tag) as Node3D
			if lid != null:
				lid.scale.y = lerpf(lid.scale.y, blink, clampf(delta * 20.0, 0.0, 1.0))
	if is_monster:
		var jaw := head_node.get_node_or_null("Jaw") as Node3D if head_node != null else null
		if jaw != null:
			var jaw_open: float = 0.12 + (0.55 if (pose_name == "attack" or pose_name == "leap") else 0.0) + sin(t * 3.0) * 0.05
			jaw.rotation.x = lerp_angle(jaw.rotation.x, jaw_open, smooth_k)
		for i in range(3):
			var tn := rig.get_node_or_null("Pelvis/Tail%d" % i) as Node3D
			if tn != null:
				tn.rotation.y = lerp_angle(tn.rotation.y, sin(t * 2.4 + float(i) * 0.7) * (0.25 + 0.18 * swing), smooth_k)
				tn.rotation.x = lerp_angle(tn.rotation.x, sin(t * 1.8 + float(i)) * 0.1, smooth_k)
	if l_leg != null and r_leg != null:
		l_leg.rotation.x = lerp_angle(l_leg.rotation.x, sin(phase) * swing, smooth_k)
		r_leg.rotation.x = lerp_angle(r_leg.rotation.x, -sin(phase) * swing, smooth_k)
		var l_knee := l_leg.get_node_or_null("LeftShin") as Node3D
		var r_knee := r_leg.get_node_or_null("RightShin") as Node3D
		if l_knee != null:
			l_knee.rotation.x = lerp_angle(l_knee.rotation.x, maxf(0.0, -cos(phase)) * 0.72 * swing, smooth_k)
		if r_knee != null:
			r_knee.rotation.x = lerp_angle(r_knee.rotation.x, maxf(0.0, cos(phase)) * 0.72 * swing, smooth_k)
	if l_arm != null and r_arm != null:
		var target_lx: float = -cos(phase) * swing * 0.78 + (-0.42 if is_monster else (sin(t * 2.2) * 0.08 if move_speed <= 0.2 else 0.0))
		var target_rx: float = cos(phase) * swing * 0.78 + (-0.42 if is_monster else (-0.35 if str(rig.get_meta("style", "")) == "guard" else (cos(t * 2.2) * 0.08 if move_speed <= 0.2 else 0.0)))
		if pose_name == "attack" or pose_name == "leap":
			target_rx = -1.55 + sin(t * 22.0) * 0.45
			target_lx = -1.35 + cos(t * 22.0) * 0.45
		elif pose_name == "freeze":
			target_lx = -0.55
			target_rx = -0.55
		elif pose_name == "perch":
			target_lx = -0.35 + sin(t * 2.6) * 0.14
			target_rx = -0.45 + cos(t * 2.6) * 0.14
		elif pose_name == "stun":
			target_lx = -0.2 + sin(t * 3.0) * 0.12
			target_rx = -0.2 + cos(t * 3.0) * 0.12
		elif pose_name == "stalk":
			target_lx = -0.65
			target_rx = -0.65
		l_arm.rotation.x = lerp_angle(l_arm.rotation.x, target_lx, smooth_k)
		r_arm.rotation.x = lerp_angle(r_arm.rotation.x, target_rx, smooth_k)
		var splay: float = (0.25 if is_monster else 0.06) + swing * 0.05
		l_arm.rotation.z = lerp_angle(l_arm.rotation.z, splay, smooth_k)
		r_arm.rotation.z = lerp_angle(r_arm.rotation.z, -splay, smooth_k)
		var l_fore := l_arm.get_node_or_null("LeftForearm") as Node3D
		var r_fore := r_arm.get_node_or_null("RightForearm") as Node3D
		if l_fore != null:
			l_fore.rotation.x = lerp_angle(l_fore.rotation.x, (0.24 if is_monster else 0.12) + maxf(0.0, sin(phase)) * 0.35 * swing, smooth_k)
		if r_fore != null:
			r_fore.rotation.x = lerp_angle(r_fore.rotation.x, (0.24 if is_monster else 0.12) + maxf(0.0, -sin(phase)) * 0.35 * swing, smooth_k)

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
