extends Node3D
# DARK SIGNAL 2.0. Корень — Node3D, сцена = Main Scene.
# Бункер 15x15 «настоящий»: трубы, щиты, знаки, противогазы, записки, верстак.
# Лес 21x21: погода/снегопад, костры, капканы, ягоды, жетоны, верстак.
# 10 новых механик + новости + новогодние и студийные скины + графика.

enum GameState { MENU, PLAYING, PAUSED, INVENTORY, CUTSCENE, WON, LOST }
enum Biome { BUNKER, FOREST }
enum Difficulty { EASY, NORMAL, HARD }
enum Graphics { LOW, MEDIUM, HIGH }
enum Rarity { COMMON, RARE, EPIC, LEGENDARY }

const TILE: float = 4.0
const SAVE_PATH: String = "user://save.cfg"
const PORT: int = 24567
const FUSE_GOAL: int = 3
const VERSION: String = "2.0"
const EVAC_TIME: float = 90.0
const RANKS: Array[String] = ["Рядовой", "Ефрейтор", "Сержант", "Лейтенант", "Капитан", "Ветеран", "Легенда"]
const SLOT_NAME: Array[String] = ["Шприц", "Аптечка", "EMP", "Батарея", "Флэр"]
const SLOT_DESC: Array[String] = [
	"+28 HP, +45 выносливости, снимает яд",
	"+55 HP, останавливает кровь и хромоту",
	"Оглушает врагов рядом на 4.5 с",
	"Заряжает фонарь до 100%",
	"Приманка; в лесу разжигает костёр"
]
const GFX: Dictionary = {
	Graphics.LOW: {"name": "Низкая", "shadow": false, "glow": false, "fog": false, "lights": 5, "tex": 64, "props": 6, "scale": 0.75},
	Graphics.MEDIUM: {"name": "Средняя", "shadow": false, "glow": true, "fog": true, "lights": 9, "tex": 96, "props": 14, "scale": 1.0},
	Graphics.HIGH: {"name": "Высокая", "shadow": true, "glow": true, "fog": true, "lights": 16, "tex": 128, "props": 24, "scale": 1.0}
}
const DIFF: Dictionary = {
	Difficulty.EASY: {"name": "Лёгкая", "dmg": 0.45, "spd": 0.85, "det": 0.8, "cd": 2.3, "reward": 0.85},
	Difficulty.NORMAL: {"name": "Средняя", "dmg": 0.7, "spd": 1.0, "det": 1.0, "cd": 1.8, "reward": 1.0},
	Difficulty.HARD: {"name": "Кошмар", "dmg": 1.0, "spd": 1.18, "det": 1.25, "cd": 1.35, "reward": 1.4}
}
const RARITY_NAME: Dictionary = {
	Rarity.COMMON: "Обычный", Rarity.RARE: "Редкий",
	Rarity.EPIC: "Эпический", Rarity.LEGENDARY: "Легендарный"
}
const RARITY_COLOR: Dictionary = {
	Rarity.COMMON: Color(0.7, 0.74, 0.78), Rarity.RARE: Color(0.25, 0.6, 0.96),
	Rarity.EPIC: Color(0.7, 0.3, 0.94), Rarity.LEGENDARY: Color(0.98, 0.74, 0.18)
}
const NEWS_ITEMS: Array[Dictionary] = [
	{"date": "29.11.2026", "title": "Обновление 2.0: большой лес, настоящий бункер, новости и новые скины",
		"body": "Лес расширен до 21x21 со снегопадом и погодой. Бункер получил трубы, щитовые, знаки опасности, противогазы и верстаки. Возвращена вкладка НОВОСТИ. Добавлены новогодние скины и бесплатные студийные. Десять новых механик: ранги, лом и крафт, кольца шума, таймер эвакуации, адреналин, жетоны, глобальная тревога и FPS-метр."},
	{"date": "25.11.2026", "title": "Кат-сцены и модели",
		"body": "Кинематографичные кат-сцены победы (16 с) и поражения (12 с), леттербокс, искры и свет из шлюза. Модели собраны из капсул со слоями снаряжения."}
]
const SKINS: Array[Dictionary] = [
	{"id": "roofer", "name": "Руфер-Высотник", "cat": "char", "rar": Rarity.RARE, "price": 0,
		"desc": "Обвязка, карабины, очки и налобный свет.",
		"skin": Color(0.78, 0.58, 0.45), "body": Color(0.18, 0.25, 0.33),
		"accent": Color(0.92, 0.48, 0.12), "eye": Color(0.24, 0.56, 0.84), "hat": "roofer"},
	{"id": "digger", "name": "Проходчик Глубин", "cat": "char", "rar": Rarity.COMMON, "price": 90,
		"desc": "Каска, респиратор, баллон и разгрузка.",
		"skin": Color(0.74, 0.54, 0.42), "body": Color(0.24, 0.29, 0.25),
		"accent": Color(0.76, 0.54, 0.16), "eye": Color(0.3, 0.68, 0.46), "hat": "helmet"},
	{"id": "winter", "name": "Арктический Руфер", "cat": "char", "rar": Rarity.EPIC, "price": 200,
		"desc": "Ушанка с мехом и зимняя обвязка.",
		"skin": Color(0.82, 0.64, 0.52), "body": Color(0.8, 0.85, 0.9),
		"accent": Color(0.24, 0.36, 0.5), "eye": Color(0.28, 0.64, 0.9), "hat": "ushanka"},
	{"id": "ny_scout", "name": "Новогодний Скаут", "cat": "char", "rar": Rarity.EPIC, "price": 250,
		"desc": "Ушанка, мишура и гирлянда на груди. Пахнет мандаринами.",
		"skin": Color(0.85, 0.68, 0.55), "body": Color(0.72, 0.12, 0.16),
		"accent": Color(0.98, 0.85, 0.3), "eye": Color(0.3, 0.8, 0.6), "hat": "ushanka"},
	{"id": "dev_gift", "name": "Подарок Студии", "cat": "char", "rar": Rarity.LEGENDARY, "price": 0,
		"desc": "Бесплатный комплект от команды DARK SIGNAL. Корона и подсветка.",
		"skin": Color(0.76, 0.56, 0.43), "body": Color(0.12, 0.12, 0.16),
		"accent": Color(0.96, 0.16, 0.26), "eye": Color(1.0, 0.22, 0.28), "hat": "crown"},
	{"id": "guard", "name": "Охранник-Ловчий", "cat": "guard", "rar": Rarity.RARE, "price": 0,
		"desc": "Шлем со щелью-визором, броня, рация, дубинка.",
		"skin": Color(0.74, 0.55, 0.42), "body": Color(0.15, 0.2, 0.28),
		"accent": Color(0.88, 0.66, 0.14), "eye": Color(0.95, 0.24, 0.24), "hat": "guard"},
	{"id": "ny_guard", "name": "Дед-Охранник", "cat": "guard", "rar": Rarity.EPIC, "price": 220,
		"desc": "Броня поверх новогоднего свитера, колпак и борода из инея.",
		"skin": Color(0.88, 0.72, 0.6), "body": Color(0.7, 0.1, 0.14),
		"accent": Color(0.95, 0.95, 0.98), "eye": Color(0.4, 0.85, 1.0), "hat": "guard"},
	{"id": "stalker", "name": "Сталкер 10X", "cat": "monster", "rar": Rarity.COMMON, "price": 0,
		"desc": "Челюсть, шипы, хвост-лезвие, когти и ядро.",
		"skin": Color(0.18, 0.1, 0.13), "body": Color(0.18, 0.1, 0.13),
		"accent": Color(0.88, 0.12, 0.18), "eye": Color(1.0, 0.14, 0.16), "hat": "teeth"},
	{"id": "wendigo", "name": "Ледяной Вендиго", "cat": "monster", "rar": Rarity.LEGENDARY, "price": 400,
		"desc": "Рога, ледяное ядро и длинные когти.",
		"skin": Color(0.26, 0.48, 0.66), "body": Color(0.26, 0.48, 0.66),
		"accent": Color(0.55, 0.92, 1.0), "eye": Color(0.25, 0.9, 1.0), "hat": "horns"},
	{"id": "ny_yeti", "name": "Йети-Мороз", "cat": "monster", "rar": Rarity.EPIC, "price": 300,
		"desc": "Белая шерсть, гирлянда на рогах и ледяные клыки.",
		"skin": Color(0.9, 0.94, 0.98), "body": Color(0.85, 0.9, 0.96),
		"accent": Color(0.4, 0.8, 1.0), "eye": Color(0.2, 0.9, 1.0), "hat": "horns"},
	{"id": "dev_mascot", "name": "Талисман Студии", "cat": "monster", "rar": Rarity.LEGENDARY, "price": 0,
		"desc": "Бесплатный маскот команды: багровое ядро и корона из клыков.",
		"skin": Color(0.12, 0.06, 0.16), "body": Color(0.12, 0.06, 0.16),
		"accent": Color(0.86, 0.14, 0.95), "eye": Color(0.98, 0.3, 1.0), "hat": "teeth"}
]
const NOTES: Array[String] = [
	"«Давление падает. Без маски в газ не ходи.»",
	"«Охранник не спрашивает. Увидел — берёт.»",
	"«Генератор ест три предохранителя.»",
	"«Костёр греет, но свет виден далеко.»",
	"«Синие ягоды можно. Красные — нет.»",
	"«Он идёт по запаху крови.»",
	"«Жетоны погибших всё ещё в секторе. Собери их.»",
	"«Верстак в щитовой. Лом -> аптечка.»"
]
const ACH: Array[Dictionary] = [
	{"id": "escape", "title": "Первый выход", "desc": "Эвакуируйтесь.", "reward": 60, "target": 1},
	{"id": "fuse", "title": "Мастер щитовой", "desc": "Соберите 9 предохранителей.", "reward": 80, "target": 9},
	{"id": "vet", "title": "Ветеран", "desc": "5 успешных выходов.", "reward": 150, "target": 5},
	{"id": "shop", "title": "Коллекционер", "desc": "Купите 3 скина.", "reward": 120, "target": 3},
	{"id": "ghost", "title": "Невидимка", "desc": "10 раз спрячьтесь.", "reward": 70, "target": 10},
	{"id": "eng", "title": "Инженер", "desc": "Перекройте 3 вентиля.", "reward": 90, "target": 3},
	{"id": "lore", "title": "Архивариус", "desc": "Прочитайте 5 записок.", "reward": 85, "target": 5},
	{"id": "tags", "title": "Собиратель жетонов", "desc": "Найдите 5 жетонов.", "reward": 100, "target": 5},
	{"id": "craft", "title": "Самоделкин", "desc": "Создайте 3 предмета на верстаке.", "reward": 90, "target": 3}
]

class Enemy extends CharacterBody3D:
	var kind: String = "guard"
	var title: String = "Охранник"
	var hunter: bool = false
	var walk_spd: float = 2.4
	var run_spd: float = 5.0
	var dmg: float = 18.0
	var sight: float = 18.0
	var reach: float = 1.8
	var alert: float = 0.0
	var mode: int = 0
	var target: Vector3 = Vector3.ZERO
	var has_target: bool = false
	var search_t: float = 0.0
	var stun_t: float = 0.0
	var atk_cd: float = 0.0
	var atk_anim: float = 0.0
	var leap_t: float = 0.0
	var leap_cd: float = 0.0
	var alarm_t: float = 0.0
	var stuck_t: float = 0.0
	var refresh_t: float = 0.0
	var anim_t: float = 0.0
	var spd: float = 0.0
	var last_pos: Vector3 = Vector3.ZERO
	var lit: bool = false
	var path: PackedVector2Array = PackedVector2Array()
	var pi: int = 0
	var rig: Node3D = null
	var core: StandardMaterial3D = null
	var siren: StandardMaterial3D = null
	var beacon: OmniLight3D = null

	func build(p_kind: String, p_rig: Node3D, d: Dictionary, mobile: bool) -> void:
		kind = p_kind
		hunter = kind == "guard"
		var sm: float = float(d.get("spd", 1.0))
		var dm: float = float(d.get("dmg", 0.7))
		var tm: float = float(d.get("det", 1.0))
		if hunter:
			title = "Охранник-ловчий"
			walk_spd = 2.7 * sm
			run_spd = 6.4 * sm
			dmg = 22.0 * dm
			sight = 21.0 * tm
			reach = 1.95
		else:
			title = "Сталкер 10X"
			walk_spd = 2.5 * sm
			run_spd = 5.4 * sm
			dmg = 19.0 * dm
			sight = 19.0 * tm
			reach = 1.75
		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.4
		cap.height = 1.9
		col.shape = cap
		add_child(col)
		rig = p_rig
		rig.position = Vector3(0.0, -0.95, 0.0)
		add_child(rig)
		core = rig.get_meta("core", null)
		siren = rig.get_meta("siren", null)
		if not mobile:
			beacon = OmniLight3D.new()
			beacon.light_color = Color(1.0, 0.2, 0.2)
			beacon.light_energy = 1.4
			beacon.omni_range = 6.0
			beacon.shadow_enabled = false
			beacon.position = Vector3(0.0, 1.1, -0.4)
			add_child(beacon)

	func stun(sec: float) -> void:
		stun_t = sec
		alert = 0.0
		mode = 0
		has_target = false
		leap_t = 0.0
		path = PackedVector2Array()
		velocity = Vector3.ZERO

	func face(p: Vector3, delta: float) -> void:
		var d: Vector3 = p - global_position
		d.y = 0.0
		if d.length() < 0.05:
			return
		var want: float = atan2(-d.x, -d.z)
		rotation.y = lerp_angle(rotation.y, want, clampf(delta * 8.0, 0.0, 1.0))

var state: int = GameState.MENU
var biome: int = Biome.BUNKER
var difficulty: int = Difficulty.NORMAL
var graphics: int = Graphics.MEDIUM
var MS: int = 15
var coins: int = 150
var runs: int = 0
var wins: int = 0
var secrets: int = 0
var sens: float = 0.0028
var fov: float = 74.0
var shake_on: bool = true
var show_compass: bool = true
var show_hints: bool = true
var show_fps: bool = false
var music_on: bool = true
var sfx_on: bool = true
var upgrades: Dictionary = {"flash": 1, "battery": 1, "stealth": 1}
var inv: Array[int] = [2, 2, 1, 2, 2]
var slot: int = 0
var owned: Array[String] = ["roofer", "guard", "stalker", "dev_gift", "dev_mascot"]
var sel_char: String = "roofer"
var sel_guard: String = "guard"
var sel_monster: String = "stalker"
var ach_prog: Dictionary = {}
var ach_done: Dictionary = {}
var daily_type: String = "fuse"
var daily_prog: int = 0
var daily_goal: int = 3
var daily_reward: int = 90
var daily_done: bool = false
var daily_day: String = ""
var has_run: bool = false
var saved_biome: int = 0
var saved_diff: int = 1
var online: bool = false
var online_ip: String = "127.0.0.1"
var online_status: String = "Локальный режим"
var online_players: int = 1
var ping: int = 20
var sync_t: float = 0.0
var peer: ENetMultiplayerPeer = null
var level_root: Node3D = null
var level_env: WorldEnvironment = null
var level_sun: DirectionalLight3D = null
var lights: Array[OmniLight3D] = []
var rooms: Array[Rect2i] = []
var player: CharacterBody3D = null
var head: Node3D = null
var cam: Camera3D = null
var flash: SpotLight3D = null
var gen_mat: StandardMaterial3D = null
var gen_pos: Vector3 = Vector3.ZERO
var exit_pos: Vector3 = Vector3.ZERO
var cache_pos: Vector3 = Vector3.ZERO
var cache_node: Node3D = null
var fuse_nodes: Array[Node3D] = []
var lockers: Array[Vector3] = []
var enemies: Array[Enemy] = []
var astar: AStarGrid2D = AStarGrid2D.new()
var grid: Array[PackedInt32Array] = []
var free_cells: Array[Vector2i] = []
var nav_cells: Array[Vector2i] = []
var vents: Array[Dictionary] = []
var masks: Array[Node3D] = []
var breakers: Array[Dictionary] = []
var sec_cams: Array[Dictionary] = []
var terms: Array[Dictionary] = []
var benches: Array[Dictionary] = []
var tags: Array[Dictionary] = []
var dark: bool = false
var cam_alarm: float = 0.0
var mask_t: float = 0.0
var scan_t: float = 0.0
var valves: int = 0
var scrap: int = 0
var tags_found: int = 0
var alarm_level: float = 0.0
var evac_on: bool = false
var evac_t: float = 0.0
var adre_t: float = 0.0
var adre_cd: float = 0.0
var rings: Array[Dictionary] = []
var weather_t: float = 0.0
var snow: Array[Node3D] = []
var warmth: float = 100.0
var fires: Array[Dictionary] = []
var traps: Array[Dictionary] = []
var berries: Array[Node3D] = []
var notes: Array[Dictionary] = []
var notes_read: int = 0
var scent: Array[Vector3] = []
var scent_t: float = 0.0
var slow_t: float = 0.0
var poison_t: float = 0.0
var pin_t: float = 0.0
var hp: float = 100.0
var stam: float = 100.0
var batt: float = 100.0
var noise: float = 0.0
var run_t: float = 0.0
var status_t: float = 0.0
var status_msg: String = ""
var flash_on: bool = true
var hiding: bool = false
var hide_pos: Vector3 = Vector3.ZERO
var invuln: float = 0.0
var bleed: bool = false
var fuses: int = 0
var gen_on: bool = false
var fear: float = 0.0
var blood: float = 0.0
var shake: float = 0.0
var event_t: float = 20.0
var blackout: float = 0.0
var dash_cd: float = 0.0
var dash_t: float = 0.0
var cs_world: Node3D = null
var cs_actor: Node3D = null
var cs_cam: Camera3D = null
var cs_lever: Node3D = null
var cs_door: MeshInstance3D = null
var cs_lamp: StandardMaterial3D = null
var cs_env: Environment = null
var cs_key: DirectionalLight3D = null
var cs_beam: SpotLight3D = null
var cs_monster: Node3D = null
var cs_alarm: OmniLight3D = null
var cs_t: float = 0.0
var cs_won: bool = false
var cs_phase: int = 0
var cs_test: bool = false
var cs_bar_a: ColorRect = null
var cs_bar_b: ColorRect = null
var cs_title: Label = null
var move_axis: Vector2 = Vector2.ZERO
var sprint: bool = false
var crouch: bool = false
var sprinting: bool = false
var move_id: int = -1
var look_id: int = -1
var move_origin: Vector2 = Vector2.ZERO
var vp: Vector2 = Vector2(1280, 720)
var mobile: bool = false
var fps_val: float = 60.0
var hud: CanvasLayer = null
var hud_root: Control = null
var blood_rect: ColorRect = null
var fear_rect: ColorRect = null
var gas_rect: ColorRect = null
var cold_rect: ColorRect = null
var hp_bar: ProgressBar = null
var stam_bar: ProgressBar = null
var batt_bar: ProgressBar = null
var warm_bar: ProgressBar = null
var info_lbl: Label = null
var threat_lbl: Label = null
var status_lbl: Label = null
var hint_lbl: Label = null
var time_lbl: Label = null
var compass_lbl: Label = null
var hotbar: HBoxContainer = null
var hot_btns: Array[Button] = []
var joy: Control = null
var joy_knob: ColorRect = null
var act_grid: GridContainer = null
var btn_dash: Button = null
var btn_sprint: Button = null
var pause_panel: PanelContainer = null
var inv_panel: PanelContainer = null
var end_panel: PanelContainer = null
var cs_panel: PanelContainer = null
var menu_layer: Control = null
var menu_world: Node3D = null
var menu_cam: Camera3D = null
var menu_env: WorldEnvironment = null
var menu_light: DirectionalLight3D = null
var menu_halo: OmniLight3D = null
var pv_anchor: Node3D = null
var pv_rig: Node3D = null
var pv_role: String = "char"
var pv_yaw: float = 0.3
var pv_drag: bool = false
var pv_last_x: float = 0.0
var pv_close: bool = false
var left_panel: PanelContainer = null
var right_card: PanelContainer = null
var tab_title: Label = null
var tab_list: VBoxContainer = null
var coins_lbl: Label = null
var daily_lbl: Label = null
var cont_btn: Button = null
var cur_tab: String = "show"
var shop_filter: String = "char"
var tex_cache: Dictionary = {}
var icon_cache: Dictionary = {}
var audio: AudioStreamPlayer = null
var audio_pb: AudioStreamGeneratorPlayback = null
var a_phase: float = 0.0
var a_amb: float = 0.0
var click_t: float = 0.0
var scare_t: float = 0.0
var hb_t: float = 0.0
var step_t: float = 0.0
var clock: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	mobile = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
	vp = get_viewport().get_visible_rect().size
	if vp.x < 10.0:
		vp = Vector2(1280, 720)
	rng.randomize()
	for a in ACH:
		ach_prog[str(a["id"])] = 0
	_net_signals()
	_load()
	_audio_setup()
	_build_hud()
	_build_menu3d()
	_build_menu_ui()
	_apply_gfx()
	_rebuild_preview(_skin(sel_char), "char")
	_layout_panels()
	_show_menu()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_net_close()
		_save()

func _rank() -> String:
	var idx: int = clampi(wins / 2, 0, RANKS.size() - 1)
	return RANKS[idx]

func _gfx(k: String, d: Variant) -> Variant:
	var p: Dictionary = GFX.get(graphics, GFX[Graphics.MEDIUM])
	return p.get(k, d)

func _tune(env: Environment) -> void:
	if env == null:
		return
	env.glow_enabled = bool(_gfx("glow", true))
	env.glow_intensity = 0.9
	env.glow_bloom = 0.2
	env.fog_enabled = bool(_gfx("fog", true))
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC

func _apply_gfx() -> void:
	var v := get_viewport()
	if v != null:
		v.scaling_3d_scale = float(_gfx("scale", 1.0))
		if graphics == Graphics.HIGH:
			v.msaa_3d = Viewport.MSAA_2X
			v.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		elif graphics == Graphics.MEDIUM:
			v.msaa_3d = Viewport.MSAA_DISABLED
			v.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		else:
			v.msaa_3d = Viewport.MSAA_DISABLED
			v.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	tex_cache.clear()
	if menu_env != null and menu_env.environment != null:
		_tune(menu_env.environment)
	if menu_light != null:
		menu_light.shadow_enabled = bool(_gfx("shadow", false))
	if level_env != null and level_env.environment != null:
		_tune(level_env.environment)
	if level_sun != null:
		level_sun.shadow_enabled = bool(_gfx("shadow", false))
	var budget: int = int(_gfx("lights", 9))
	for i in range(lights.size()):
		var l: OmniLight3D = lights[i]
		if is_instance_valid(l):
			l.visible = i < budget

func _cycle_gfx() -> void:
	graphics = (graphics + 1) % 3
	_apply_gfx()
	_save()
	_msg("Графика: %s" % str(_gfx("name", "Средняя")), 2.0)
	_fill_tab()

func _process(delta: float) -> void:
	clock += delta
	if delta > 0.0:
		fps_val = lerpf(fps_val, 1.0 / delta, 0.08)
	var s: Vector2 = get_viewport().get_visible_rect().size
	if s.x > 10.0 and s != vp:
		vp = s
		_layout_menu()
		_layout_panels()
	_audio_tick(delta)
	_net_tick(delta)
	if state == GameState.MENU:
		_menu_tick(delta)
		return
	if state == GameState.CUTSCENE:
		_cs_tick(delta)
		return
	if state != GameState.PLAYING:
		return
	run_t += delta
	invuln = maxf(0.0, invuln - delta)
	status_t = maxf(0.0, status_t - delta)
	blackout = maxf(0.0, blackout - delta)
	dash_cd = maxf(0.0, dash_cd - delta)
	dash_t = maxf(0.0, dash_t - delta)
	mask_t = maxf(0.0, mask_t - delta)
	scan_t = maxf(0.0, scan_t - delta)
	cam_alarm = maxf(0.0, cam_alarm - delta)
	slow_t = maxf(0.0, slow_t - delta)
	poison_t = maxf(0.0, poison_t - delta)
	pin_t = maxf(0.0, pin_t - delta)
	adre_t = maxf(0.0, adre_t - delta)
	adre_cd = maxf(0.0, adre_cd - delta)
	alarm_level = maxf(0.0, alarm_level - delta * 0.6)
	blood = maxf(0.0, blood - delta * 0.55)
	fear = maxf(0.0, fear - delta * 0.45)
	shake = maxf(0.0, shake - delta * 2.4)
	if bleed:
		hp = maxf(0.0, hp - delta * 0.85)
		blood = maxf(blood, 0.24)
	if poison_t > 0.0:
		hp = maxf(0.0, hp - delta * 1.4)
	if hp < 20.0 and adre_cd <= 0.0 and adre_t <= 0.0:
		adre_t = 4.0
		adre_cd = 20.0
		_msg("АДРЕНАЛИН! Второе дыхание 4 с.", 2.0)
	if adre_t > 0.0:
		hp = minf(100.0, hp + delta * 1.5)
	if evac_on:
		evac_t -= delta
		if evac_t <= 0.0:
			evac_on = false
			_msg("СЕКТОР ЗАТОПЛЕН ГАЗОМ! БЕГИТЕ!", 3.0)
		elif fmod(evac_t, 15.0) < delta:
			_msg("Эвакуация через %.0f с!" % evac_t, 1.6)
	if evac_on and not gen_on:
		hp = maxf(0.0, hp - delta * 6.0)
	if hp <= 0.0:
		_cs_begin(false)
		return
	_events(delta)
	_player_tick(delta)
	_bunker_tick(delta)
	_forest_tick(delta)
	_weather_tick(delta)
	_rings_tick(delta)
	_enemy_tick(delta)
	_flash_tick(delta)
	_hud_tick()

func _input(event: InputEvent) -> void:
	if state == GameState.MENU:
		if _menu_input(event):
			return
	if event is InputEventKey:
		var k := event as InputEventKey
		if not k.pressed or k.echo:
			return
		var code: int = k.keycode
		if code == KEY_SPACE:
			if state == GameState.CUTSCENE:
				_cs_end()
			elif state == GameState.PLAYING:
				_dash()
		elif code == KEY_ESCAPE:
			if state == GameState.PLAYING:
				_pause()
			elif state == GameState.PAUSED or state == GameState.INVENTORY:
				_resume()
			elif state == GameState.CUTSCENE:
				_cs_end()
		elif code == KEY_E and state == GameState.PLAYING:
			_hide_toggle()
		elif code == KEY_F and state == GameState.PLAYING:
			_flash_toggle()
		elif code == KEY_G and state == GameState.PLAYING:
			_interact()
		elif code == KEY_Q:
			_use_emp()
		elif code == KEY_C or code == KEY_CTRL:
			if state == GameState.PLAYING:
				crouch = not crouch
		elif code == KEY_I:
			if state == GameState.INVENTORY:
				_resume()
			elif state == GameState.PLAYING:
				_open_inv()
		elif code >= KEY_1 and code <= KEY_5:
			_use_slot(code - KEY_1)
	if event is InputEventScreenTouch:
		_touch(event as InputEventScreenTouch)
	elif event is InputEventScreenDrag:
		_drag(event as InputEventScreenDrag)
	elif event is InputEventMouseMotion:
		if state == GameState.PLAYING and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_look((event as InputEventMouseMotion).relative)

func _today() -> String:
	var d := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(d.get("year", 2026)), int(d.get("month", 1)), int(d.get("day", 1))]

func _roll_daily() -> void:
	daily_day = _today()
	var pool: Array = [["fuse", 3, 90], ["escape", 1, 110], ["hide", 4, 75]]
	var p: Array = pool[rng.randi_range(0, pool.size() - 1)]
	daily_type = str(p[0])
	daily_goal = int(p[1])
	daily_reward = int(p[2])
	daily_prog = 0
	daily_done = false

func _daily_text() -> String:
	var t: String = "Задание дня: "
	if daily_type == "fuse":
		t += "предохранители %d/%d" % [mini(daily_prog, daily_goal), daily_goal]
	elif daily_type == "escape":
		t += "побег %d/%d" % [mini(daily_prog, daily_goal), daily_goal]
	else:
		t += "укрытия %d/%d" % [mini(daily_prog, daily_goal), daily_goal]
	if daily_done:
		t += " [ПОЛУЧЕНО]"
	else:
		t += " (+%d)" % daily_reward
	return t

func _daily(kind: String, amount: int) -> void:
	if daily_day != _today():
		_roll_daily()
	if daily_type == kind and not daily_done:
		daily_prog += amount
		if daily_prog >= daily_goal:
			daily_prog = daily_goal
			daily_done = true
			coins += daily_reward
			_msg("Задание дня выполнено! +%d монет" % daily_reward, 3.0)
		_header()

func _ach(id: String, amount: int) -> void:
	var prev: int = int(ach_prog.get(id, 0))
	var goal: int = 1
	var reward: int = 50
	for a in ACH:
		if str(a["id"]) == id:
			goal = int(a["target"])
			reward = int(a["reward"])
	var now: int = prev + amount
	ach_prog[id] = now
	if prev < goal and now >= goal and not bool(ach_done.get(id, false)):
		ach_done[id] = true
		coins += reward
		_msg("Достижение! +%d монет" % reward, 3.0)
		_header()

func _save() -> void:
	var c := ConfigFile.new()
	c.set_value("p", "coins", coins)
	c.set_value("p", "runs", runs)
	c.set_value("p", "wins", wins)
	c.set_value("p", "secrets", secrets)
	c.set_value("p", "owned", owned)
	c.set_value("p", "sel_char", sel_char)
	c.set_value("p", "sel_guard", sel_guard)
	c.set_value("p", "sel_monster", sel_monster)
	c.set_value("p", "upgrades", upgrades)
	c.set_value("p", "inv", inv)
	c.set_value("p", "ach_prog", ach_prog)
	c.set_value("p", "ach_done", ach_done)
	c.set_value("p", "scrap", scrap)
	c.set_value("p", "tags", tags_found)
	c.set_value("r", "has_run", has_run)
	c.set_value("r", "biome", saved_biome)
	c.set_value("r", "diff", saved_diff)
	c.set_value("d", "day", daily_day)
	c.set_value("d", "type", daily_type)
	c.set_value("d", "prog", daily_prog)
	c.set_value("d", "goal", daily_goal)
	c.set_value("d", "reward", daily_reward)
	c.set_value("d", "done", daily_done)
	c.set_value("s", "gfx", graphics)
	c.set_value("s", "sens", sens)
	c.set_value("s", "fov", fov)
	c.set_value("s", "shake", shake_on)
	c.set_value("s", "compass", show_compass)
	c.set_value("s", "hints", show_hints)
	c.set_value("s", "fps", show_fps)
	c.set_value("s", "music", music_on)
	c.set_value("s", "sfx", sfx_on)
	c.set_value("s", "ip", online_ip)
	c.save(SAVE_PATH)

func _load() -> void:
	var c := ConfigFile.new()
	if c.load(SAVE_PATH) != OK:
		_roll_daily()
		return
	coins = int(c.get_value("p", "coins", 150))
	runs = int(c.get_value("p", "runs", 0))
	wins = int(c.get_value("p", "wins", 0))
	secrets = int(c.get_value("p", "secrets", 0))
	var o: Variant = c.get_value("p", "owned", owned)
	if o is Array:
		owned.clear()
		for it in o:
			owned.append(str(it))
	for need in ["roofer", "guard", "stalker", "dev_gift", "dev_mascot"]:
		if not owned.has(need):
			owned.append(need)
	sel_char = str(c.get_value("p", "sel_char", "roofer"))
	sel_guard = str(c.get_value("p", "sel_guard", "guard"))
	sel_monster = str(c.get_value("p", "sel_monster", "stalker"))
	upgrades = c.get_value("p", "upgrades", upgrades)
	var iv: Variant = c.get_value("p", "inv", inv)
	if iv is Array and iv.size() >= 5:
		for i in range(5):
			inv[i] = int(iv[i])
	var ap: Variant = c.get_value("p", "ach_prog", {})
	if ap is Dictionary:
		for k in ap.keys():
			ach_prog[str(k)] = int(ap[k])
	ach_done = c.get_value("p", "ach_done", ach_done)
	scrap = int(c.get_value("p", "scrap", 0))
	tags_found = int(c.get_value("p", "tags", 0))
	has_run = bool(c.get_value("r", "has_run", false))
	saved_biome = int(c.get_value("r", "biome", 0))
	saved_diff = int(c.get_value("r", "diff", 1))
	daily_day = str(c.get_value("d", "day", ""))
	if daily_day != _today():
		_roll_daily()
	else:
		daily_type = str(c.get_value("d", "type", "fuse"))
		daily_prog = int(c.get_value("d", "prog", 0))
		daily_goal = int(c.get_value("d", "goal", 3))
		daily_reward = int(c.get_value("d", "reward", 90))
		daily_done = bool(c.get_value("d", "done", false))
	graphics = clampi(int(c.get_value("s", "gfx", 1)), 0, 2)
	sens = float(c.get_value("s", "sens", 0.0028))
	fov = float(c.get_value("s", "fov", 74.0))
	shake_on = bool(c.get_value("s", "shake", true))
	show_compass = bool(c.get_value("s", "compass", true))
	show_hints = bool(c.get_value("s", "hints", true))
	show_fps = bool(c.get_value("s", "fps", false))
	music_on = bool(c.get_value("s", "music", true))
	sfx_on = bool(c.get_value("s", "sfx", true))
	online_ip = str(c.get_value("s", "ip", "127.0.0.1"))

func _skin(id: String) -> Dictionary:
	for s in SKINS:
		if str(s["id"]) == id:
			return s
	return SKINS[0]

func _msg(text: String, sec: float) -> void:
	status_msg = text
	status_t = sec
	if status_lbl != null:
		status_lbl.text = text

func _show_menu() -> void:
	state = GameState.MENU
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if cs_panel != null:
		cs_panel.visible = false
	if cs_bar_a != null:
		cs_bar_a.visible = false
	if cs_bar_b != null:
		cs_bar_b.visible = false
	if cs_title != null:
		cs_title.visible = false
	if cs_world != null and is_instance_valid(cs_world):
		cs_world.visible = false
	if level_root != null and is_instance_valid(level_root):
		level_root.visible = false
	if menu_world != null:
		menu_world.visible = true
	if menu_cam != null:
		menu_cam.make_current()
	if menu_layer != null:
		menu_layer.visible = true
	if pause_panel != null:
		pause_panel.visible = false
	if inv_panel != null:
		inv_panel.visible = false
	if end_panel != null:
		end_panel.visible = false
	_hud_visible(false)
	_header()
	_layout_menu()
	_layout_panels()

func _start() -> void:
	state = GameState.PLAYING
	has_run = true
	runs += 1
	saved_biome = biome
	saved_diff = difficulty
	_save()
	if menu_world != null:
		menu_world.visible = false
	if menu_layer != null:
		menu_layer.visible = false
	if pause_panel != null:
		pause_panel.visible = false
	if inv_panel != null:
		inv_panel.visible = false
	if end_panel != null:
		end_panel.visible = false
	if cs_panel != null:
		cs_panel.visible = false
	hp = 100.0
	stam = 100.0
	batt = 100.0
	warmth = 100.0
	noise = 0.0
	run_t = 0.0
	fuses = 0
	gen_on = false
	hiding = false
	invuln = 0.0
	bleed = false
	fear = 0.0
	blood = 0.0
	shake = 0.0
	event_t = 18.0
	blackout = 0.0
	dash_cd = 0.0
	dash_t = 0.0
	mask_t = 0.0
	scan_t = 0.0
	cam_alarm = 0.0
	slow_t = 0.0
	poison_t = 0.0
	pin_t = 0.0
	adre_t = 0.0
	adre_cd = 0.0
	alarm_level = 0.0
	evac_on = false
	evac_t = 0.0
	dark = false
	valves = 0
	notes_read = 0
	scent_t = 0.0
	scent.clear()
	rings.clear()
	flash_on = true
	sprint = false
	crouch = false
	move_axis = Vector2.ZERO
	move_id = -1
	look_id = -1
	if btn_sprint != null:
		btn_sprint.text = "СПРИНТ"
	_build_level()
	_hud_visible(true)
	if not mobile:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if biome == Biome.BUNKER:
		_msg("БУНКЕР: охранник ловит сразу. Соберите %d предохранителя." % FUSE_GOAL, 4.0)
	else:
		_msg("ЛЕС 21x21: холод, снегопад, костры и монстр по запаху.", 4.0)
	_hud_tick()

func _pause() -> void:
	if state != GameState.PLAYING:
		return
	state = GameState.PAUSED
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_layout_panels()
	if pause_panel != null:
		pause_panel.visible = true

func _resume() -> void:
	if state != GameState.PAUSED and state != GameState.INVENTORY:
		return
	state = GameState.PLAYING
	if pause_panel != null:
		pause_panel.visible = false
	if inv_panel != null:
		inv_panel.visible = false
	if level_root != null and is_instance_valid(level_root):
		level_root.visible = true
	if cam != null and is_instance_valid(cam):
		cam.make_current()
	if not mobile:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _open_inv() -> void:
	if state != GameState.PLAYING:
		return
	state = GameState.INVENTORY
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_fill_inv()
	_layout_panels()
	if inv_panel != null:
		inv_panel.visible = true

func _to_menu() -> void:
	_save()
	if level_root != null and is_instance_valid(level_root):
		level_root.queue_free()
	level_root = null
	player = null
	head = null
	cam = null
	flash = null
	level_sun = null
	level_env = null
	lights.clear()
	rooms.clear()
	enemies.clear()
	fuse_nodes.clear()
	lockers.clear()
	vents.clear()
	masks.clear()
	breakers.clear()
	sec_cams.clear()
	terms.clear()
	benches.clear()
	tags.clear()
	fires.clear()
	traps.clear()
	berries.clear()
	notes.clear()
	snow.clear()
	rings.clear()
	scent.clear()
	cache_node = null
	if cs_world != null and is_instance_valid(cs_world):
		cs_world.queue_free()
	cs_world = null
	cs_actor = null
	cs_cam = null
	cs_monster = null
	_show_menu()

func _finish(won: bool) -> void:
	if won:
		state = GameState.WON
	else:
		state = GameState.LOST
	has_run = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_hud_visible(false)
	var d: Dictionary = DIFF.get(difficulty, DIFF[Difficulty.NORMAL])
	var mul: float = float(d.get("reward", 1.0))
	var bonus: float = float(notes_read * 12 + valves * 10 + tags_found * 8)
	var earned: int = 0
	if won:
		earned = int(round((120.0 + fuses * 35.0 + bonus) * mul))
	else:
		earned = int(round((25.0 + fuses * 20.0 + bonus * 0.5) * mul))
	coins += earned
	if won:
		wins += 1
		_ach("escape", 1)
		_ach("vet", 1)
		_daily("escape", 1)
	_save()
	_header()
	if menu_world != null:
		menu_world.visible = true
	if menu_cam != null:
		menu_cam.make_current()
	_layout_panels()
	if end_panel != null:
		end_panel.visible = true
		var t := end_panel.get_node_or_null("V/Title") as Label
		var i := end_panel.get_node_or_null("V/Info") as Label
		if t != null:
			if won:
				t.text = "ВЫХОД ПОДТВЕРЖДЁН"
				t.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55))
			else:
				t.text = "СИГНАЛ ПОТЕРЯН"
				t.add_theme_color_override("font_color", Color(0.95, 0.25, 0.3))
		if i != null:
			i.text = "Звание: %s | Время %.1f с | Предохр. %d/%d\nЗаписки %d | Жетоны %d | Награда +%d (всего %d)" % [_rank(), run_t, fuses, FUSE_GOAL, notes_read, tags_found, earned, coins]
func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = size
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _orb(parent: Node3D, radius: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _cyl(parent: Node3D, rt: float, rb: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = rt
	m.bottom_radius = rb
	m.height = h
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _caps(parent: Node3D, r: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = h
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _torus(parent: Node3D, ri: float, ro: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := TorusMesh.new()
	m.inner_radius = ri
	m.outer_radius = ro
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _glow(parent: Node3D, col: Color, energy: float, rad: float, pos: Vector3) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rad
	l.shadow_enabled = false
	l.position = pos
	parent.add_child(l)
	return l

func _carve(c: Vector2i, wide: bool) -> void:
	if c.x > 0 and c.y > 0 and c.x < MS - 1 and c.y < MS - 1:
		grid[c.y][c.x] = 0
	if wide:
		var n := Vector2i(c.x, c.y + 1)
		if n.x > 0 and n.y > 0 and n.x < MS - 1 and n.y < MS - 1:
			grid[n.y][n.x] = 0

func _carve_rect(r: Rect2i) -> void:
	for y in range(r.position.y, r.position.y + r.size.y):
		for x in range(r.position.x, r.position.x + r.size.x):
			_carve(Vector2i(x, y), false)

func _center(r: Rect2i) -> Vector2i:
	return Vector2i(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)

func _corridor(a: Vector2i, b: Vector2i, wide: bool) -> void:
	var cur := a
	while cur.x != b.x:
		_carve(cur, wide)
		if b.x > cur.x:
			cur.x += 1
		else:
			cur.x -= 1
	while cur.y != b.y:
		_carve(cur, wide)
		if b.y > cur.y:
			cur.y += 1
		else:
			cur.y -= 1
	_carve(b, wide)

func _gen_grid() -> void:
	grid.clear()
	rooms.clear()
	for y in range(MS):
		var row := PackedInt32Array()
		row.resize(MS)
		for x in range(MS):
			row[x] = 1
		grid.append(row)
	if biome == Biome.BUNKER:
		var rs: Array[Rect2i] = [
			Rect2i(1, 1, 3, 3), Rect2i(6, 1, 4, 3), Rect2i(11, 2, 3, 4),
			Rect2i(1, 6, 4, 3), Rect2i(6, 6, 4, 4), Rect2i(11, 8, 3, 3),
			Rect2i(2, 10, 4, 3), Rect2i(10, 11, 4, 3)
		]
		for r in rs:
			_carve_rect(r)
			rooms.append(r)
		for i in range(rs.size() - 1):
			_corridor(_center(rs[i]), _center(rs[i + 1]), true)
		_corridor(_center(rs[0]), _center(rs[4]), false)
		_corridor(_center(rs[3]), _center(rs[6]), false)
		_corridor(_center(rs[2]), _center(rs[5]), false)
	else:
		for y in range(1, MS - 1):
			for x in range(1, MS - 1):
				if (x <= 4 and y <= 4) or (x >= MS - 5 and y >= MS - 5):
					grid[y][x] = 0
				elif x % 4 == 2 and y % 4 == 2:
					if rng.randf() < 0.7:
						grid[y][x] = 1
					else:
						grid[y][x] = 0
				else:
					if rng.randf() < 0.08:
						grid[y][x] = 1
					else:
						grid[y][x] = 0
		var cs: Array[Vector2i] = [Vector2i(5, 10), Vector2i(10, 6), Vector2i(13, 13), Vector2i(8, 16), Vector2i(16, 9)]
		for c in cs:
			var r2 := Rect2i(c.x - 1, c.y - 1, 3, 3)
			_carve_rect(r2)
			rooms.append(r2)

func _connect(start: Vector2i, goals: Array[Vector2i]) -> void:
	astar.region = Rect2i(0, 0, MS, MS)
	astar.cell_size = Vector2(TILE, TILE)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for y in range(MS):
		for x in range(MS):
			astar.set_point_solid(Vector2i(x, y), grid[y][x] == 1)
	for g in goals:
		var p: PackedVector2Array = astar.get_point_path(start, g)
		if p.is_empty():
			_corridor(start, g, false)
			var cur := start
			while cur.x != g.x:
				astar.set_point_solid(cur, false)
				if g.x > cur.x:
					cur.x += 1
				else:
					cur.x -= 1
			while cur.y != g.y:
				astar.set_point_solid(cur, false)
				if g.y > cur.y:
					cur.y += 1
				else:
					cur.y -= 1
			astar.set_point_solid(g, false)

func _c2w(c: Vector2i, y: float) -> Vector3:
	return Vector3((float(c.x) + 0.5) * TILE, y, (float(c.y) + 0.5) * TILE)

func _w2c(p: Vector3) -> Vector2i:
	var cx: int = clampi(int(floor(p.x / TILE)), 0, MS - 1)
	var cy: int = clampi(int(floor(p.z / TILE)), 0, MS - 1)
	return Vector2i(cx, cy)

func _pick_free() -> Vector2i:
	if free_cells.is_empty():
		for y in range(1, MS - 1):
			for x in range(1, MS - 1):
				if grid[y][x] == 0:
					return Vector2i(x, y)
		return Vector2i(1, 1)
	var i: int = rng.randi_range(0, free_cells.size() - 1)
	var c: Vector2i = free_cells[i]
	free_cells.remove_at(i)
	return c

func _pick_nav() -> Vector2i:
	if nav_cells.is_empty():
		return Vector2i(1, 1)
	return nav_cells[rng.randi_range(0, nav_cells.size() - 1)]

func _spawn_cell() -> Vector2i:
	for i in range(24):
		if free_cells.is_empty():
			break
		var c: Vector2i = _pick_free()
		if c.distance_to(Vector2i(1, 1)) >= 6.0:
			return c
	var best := Vector2i(MS - 2, MS - 2)
	var bd: float = -1.0
	for y in range(1, MS - 1):
		for x in range(1, MS - 1):
			if grid[y][x] == 0:
				var d: float = Vector2(float(x), float(y)).distance_to(Vector2(1.0, 1.0))
				if d > bd:
					bd = d
					best = Vector2i(x, y)
	return best

func _build_level() -> void:
	MS = 15 if biome == Biome.BUNKER else 21
	if level_root != null and is_instance_valid(level_root):
		level_root.queue_free()
	level_root = null
	enemies.clear()
	fuse_nodes.clear()
	lockers.clear()
	lights.clear()
	free_cells.clear()
	nav_cells.clear()
	vents.clear()
	masks.clear()
	breakers.clear()
	sec_cams.clear()
	terms.clear()
	benches.clear()
	tags.clear()
	fires.clear()
	traps.clear()
	berries.clear()
	notes.clear()
	snow.clear()
	rings.clear()
	scent.clear()
	cache_node = null
	level_root = Node3D.new()
	level_root.name = "Level"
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
		env.ambient_light_color = Color(0.42, 0.6, 0.62)
		env.ambient_light_energy = 0.85
		env.fog_light_color = Color(0.07, 0.13, 0.12)
		env.fog_density = 0.038
	_tune(env)
	level_env.environment = env
	level_root.add_child(level_env)
	level_sun = DirectionalLight3D.new()
	level_sun.rotation_degrees = Vector3(-52.0, 28.0, 0.0)
	if biome == Biome.BUNKER:
		level_sun.light_energy = 0.9
		level_sun.light_color = Color(0.88, 0.93, 1.0)
	else:
		level_sun.light_energy = 1.15
		level_sun.light_color = Color(0.58, 0.76, 0.92)
	level_sun.shadow_enabled = bool(_gfx("shadow", false))
	level_root.add_child(level_sun)
	_gen_grid()
	var start := Vector2i(1, 1)
	grid[start.y][start.x] = 0
	for y in range(MS):
		for x in range(MS):
			if grid[y][x] == 0 and Vector2i(x, y) != start:
				free_cells.append(Vector2i(x, y))
	var fcells: Array[Vector2i] = []
	for i in range(FUSE_GOAL):
		var fc: Vector2i = _pick_free()
		grid[fc.y][fc.x] = 0
		fcells.append(fc)
	var gcell: Vector2i = _pick_free()
	grid[gcell.y][gcell.x] = 0
	var ecell := Vector2i(MS - 2, MS - 2)
	grid[ecell.y][ecell.x] = 0
	var ccell: Vector2i = _pick_free()
	grid[ccell.y][ccell.x] = 0
	var goals: Array[Vector2i] = [gcell, ecell, ccell]
	for fc in fcells:
		goals.append(fc)
	_connect(start, goals)
	free_cells.clear()
	nav_cells.clear()
	var reserved: Array[Vector2i] = [start, ecell, gcell, ccell]
	for fc in fcells:
		reserved.append(fc)
	for y in range(1, MS - 1):
		for x in range(1, MS - 1):
			var c := Vector2i(x, y)
			if grid[y][x] == 0:
				nav_cells.append(c)
				if not reserved.has(c):
					free_cells.append(c)
	var floor_col := Color(0.22, 0.26, 0.34)
	var floor_pat := "metal"
	if biome == Biome.FOREST:
		floor_col = Color(0.15, 0.24, 0.16)
		floor_pat = "cloth"
	var fsize := Vector3(MS * TILE, 0.5, MS * TILE)
	var fpos := Vector3(MS * TILE * 0.5, -0.25, MS * TILE * 0.5)
	_box(level_root, fsize, fpos, _tex_mat(floor_col, floor_pat, 0.6, 0.35))
	var fb := StaticBody3D.new()
	var fcol := CollisionShape3D.new()
	var fshape := BoxShape3D.new()
	fshape.size = fsize
	fcol.shape = fshape
	fb.add_child(fcol)
	fb.position = fpos
	level_root.add_child(fb)
	_walls()
	if biome == Biome.BUNKER:
		_bunker_shell()
		_spawn_bunker()
		_spawn_notes(4)
		_spawn_tags(3, 4)
		_spawn_bench(1)
	else:
		_forest_shell()
		_spawn_forest()
		_spawn_notes(4)
		_spawn_tags(3, 4)
		_spawn_bench(1)
	var locker_n: int = 6 if biome == Biome.BUNKER else 4
	for i in range(locker_n):
		var lc: Vector2i = _pick_free()
		var lp := _c2w(lc, 0.0)
		lockers.append(lp)
		if biome == Biome.BUNKER:
			_box(level_root, Vector3(1.1, 2.1, 1.1), Vector3(lp.x, 1.05, lp.z), _tex_mat(Color(0.34, 0.48, 0.64), "metal", 0.42, 0.66, Color(0.95, 0.7, 0.2)))
		else:
			var bush := _orb(level_root, 1.15, Vector3(lp.x, 0.9, lp.z), _tex_mat(Color(0.16, 0.3, 0.18), "cloth", 0.95, 0.0))
			bush.scale = Vector3(1.0, 0.85, 1.0)
	for fc in fcells:
		var fp := _c2w(fc, 0.85)
		var fn := Node3D.new()
		fn.position = fp
		level_root.add_child(fn)
		_cyl(fn, 0.3, 0.3, 0.85, Vector3.ZERO, _mat(Color(0.25, 0.9, 1.0), true))
		_glow(fn, Color(0.25, 0.9, 1.0), 2.4, 8.5, Vector3.ZERO)
		fuse_nodes.append(fn)
	cache_pos = _c2w(ccell, 0.6)
	cache_node = Node3D.new()
	cache_node.position = cache_pos
	level_root.add_child(cache_node)
	_box(cache_node, Vector3(0.85, 0.65, 0.85), Vector3.ZERO, _mat(Color(0.98, 0.76, 0.22), true))
	_glow(cache_node, Color(0.98, 0.76, 0.22), 2.0, 7.0, Vector3.ZERO)
	gen_pos = _c2w(gcell, 0.0)
	gen_mat = _mat(Color(0.98, 0.58, 0.14), true)
	_box(level_root, Vector3(1.7, 1.5, 1.7), Vector3(gen_pos.x, 0.75, gen_pos.z), gen_mat)
	_glow(level_root, Color(0.98, 0.58, 0.14), 2.6, 10.0, Vector3(gen_pos.x, 2.2, gen_pos.z))
	exit_pos = _c2w(ecell, 0.0)
	_box(level_root, Vector3(2.2, 2.8, 0.7), Vector3(exit_pos.x, 1.4, exit_pos.z), _mat(Color(0.22, 0.95, 0.48), true))
	_glow(level_root, Color(0.22, 0.95, 0.48), 2.8, 11.0, Vector3(exit_pos.x, 2.5, exit_pos.z))
	var sign_m := _mat(Color(0.22, 0.95, 0.48), true)
	var exit_sign := _box(level_root, Vector3(1.4, 0.35, 0.1), Vector3(exit_pos.x, 3.0, exit_pos.z - 0.6), sign_m)
	exit_sign.rotation.x = 0.0
	_setup_player(start)
	_spawn_enemies()
	_apply_gfx()

func _walls() -> void:
	var wcol := Color(0.30, 0.36, 0.46)
	var wpat := "metal"
	var h: float = 3.4
	if biome == Biome.FOREST:
		wcol = Color(0.22, 0.28, 0.20)
		wpat = "chitin"
		h = 4.2
	var wmat := _tex_mat(wcol, wpat, 0.6, 0.3, Color(0.95, 0.66, 0.22))
	var trim := _mat(Color(0.98, 0.68, 0.18), true)
	for y in range(MS):
		for x in range(MS):
			if grid[y][x] != 1:
				continue
			var p := _c2w(Vector2i(x, y), 0.0)
			var size := Vector3(TILE, h, TILE)
			if biome == Biome.BUNKER:
				_box(level_root, size, Vector3(p.x, h * 0.5, p.z), wmat)
			else:
				_cyl(level_root, 0.55, 0.92, h, Vector3(p.x, h * 0.5, p.z), wmat)
				size = Vector3(1.5, h, 1.5)
			var sb := StaticBody3D.new()
			var col := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = size
			col.shape = sh
			sb.add_child(col)
			sb.position = Vector3(p.x, h * 0.5, p.z)
			level_root.add_child(sb)
			if biome == Biome.BUNKER:
				var near_floor: bool = false
				var offs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
				for o in offs:
					var n := Vector2i(x, y) + o
					if n.x >= 0 and n.y >= 0 and n.x < MS and n.y < MS:
						if grid[n.y][n.x] == 0:
							near_floor = true
				if near_floor:
					_box(level_root, Vector3(TILE * 0.98, 0.07, TILE * 0.98), Vector3(p.x, 2.35, p.z), trim)

func _bunker_shell() -> void:
	_box(level_root, Vector3(MS * TILE, 0.3, MS * TILE), Vector3(MS * TILE * 0.5, 3.55, MS * TILE * 0.5), _tex_mat(Color(0.16, 0.19, 0.25), "metal", 0.7, 0.35))
	var panel := _mat(Color(0.85, 0.94, 1.0), true)
	var budget: int = int(_gfx("lights", 9))
	var used: int = 0
	for r in rooms:
		var wp := _c2w(_center(r), 3.3)
		_box(level_root, Vector3(2.6, 0.1, 1.1), wp, panel)
		if used < budget:
			lights.append(_glow(level_root, Color(0.86, 0.93, 1.0), 2.3, 12.5, Vector3(wp.x, 2.95, wp.z)))
			used += 1
		var colm := _box(level_root, Vector3(0.4, 3.4, 0.4), Vector3(wp.x, 1.7, wp.z + 1.2), _tex_mat(Color(0.28, 0.32, 0.4), "metal", 0.5, 0.5))
		colm.visible = r.size.x >= 3
		var grate := _box(level_root, Vector3(0.8, 0.06, 0.5), Vector3(wp.x - 1.2, 3.45, wp.z), _tex_mat(Color(0.2, 0.22, 0.26), "metal", 0.6, 0.7))
		grate.rotation.x = 0.0
	var props: int = int(_gfx("props", 14))
	var pipe := _tex_mat(Color(0.42, 0.38, 0.30), "metal", 0.5, 0.65)
	var pipe2 := _tex_mat(Color(0.3, 0.34, 0.4), "metal", 0.5, 0.65)
	for i in range(props):
		var pc := _pick_nav()
		var pw := _c2w(pc, 3.15)
		if i % 3 == 0:
			_box(level_root, Vector3(TILE, 0.16, 0.16), pw, pipe)
		elif i % 3 == 1:
			_box(level_root, Vector3(0.16, 0.16, TILE), pw, pipe2)
		else:
			_box(level_root, Vector3(TILE, 0.1, 0.3), Vector3(pw.x, 3.3, pw.z), pipe)
	var crate := _tex_mat(Color(0.36, 0.32, 0.24), "cloth", 0.8, 0.1)
	var rack := _tex_mat(Color(0.2, 0.24, 0.3), "metal", 0.4, 0.7)
	for i in range(maxi(4, props / 2)):
		var cc := _pick_nav()
		var cw := _c2w(cc, 0.0)
		if i % 3 == 0:
			var rk := _box(level_root, Vector3(0.9, 2.0, 0.6), Vector3(cw.x, 1.0, cw.z), rack)
			rk.rotation.y = rng.randf_range(0.0, TAU)
			for k in range(3):
				_box(level_root, Vector3(0.1, 0.06, 0.5), Vector3(cw.x - 0.46, 0.5 + float(k) * 0.5, cw.z), _mat(Color(0.3, 0.9, 0.5), true))
		else:
			var b := _box(level_root, Vector3(0.9, 0.9, 0.9), Vector3(cw.x, 0.45, cw.z), crate)
			b.rotation.y = rng.randf_range(0.0, TAU)
	var strip := _mat(Color(0.3, 0.85, 1.0), true)
	for k in range(1, 5):
		_box(level_root, Vector3(0.3, 0.06, 1.4), _c2w(Vector2i(1, 1 + k), 0.03), strip)
	var arrow := _mat(Color(0.95, 0.8, 0.2), true)
	for r in rooms:
		var ac := _center(r)
		var aw := _c2w(ac, 0.02)
		var ch := _box(level_root, Vector3(0.5, 0.04, 0.9), aw, arrow)
		ch.rotation.y = rng.randf_range(0.0, TAU)

func _forest_shell() -> void:
	var props: int = int(_gfx("props", 14))
	var rock := _tex_mat(Color(0.30, 0.32, 0.33), "chitin", 0.9, 0.05)
	var moss := _tex_mat(Color(0.18, 0.32, 0.20), "cloth", 0.95, 0.0)
	for i in range(props):
		var rc := _pick_nav()
		var rw := _c2w(rc, 0.0)
		var rr: float = rng.randf_range(0.4, 0.9)
		var s := _orb(level_root, rr, Vector3(rw.x, rr * 0.4, rw.z), rock)
		s.scale = Vector3(1.0, 0.7, 1.1)
	for i in range(props):
		var mc := _pick_nav()
		var mw := _c2w(mc, 0.02)
		var m := _box(level_root, Vector3(rng.randf_range(1.4, 3.0), 0.04, rng.randf_range(1.4, 3.0)), mw, moss)
		m.rotation.y = rng.randf_range(0.0, TAU)
	var logm := _tex_mat(Color(0.24, 0.20, 0.15), "chitin", 0.92, 0.02)
	for i in range(maxi(3, props / 3)):
		var lc := _pick_nav()
		var lw := _c2w(lc, 0.35)
		var lg := _caps(level_root, 0.32, 3.2, lw, logm)
		lg.rotation = Vector3(0.0, rng.randf_range(0.0, TAU), PI * 0.5)
	lights.append(_glow(level_root, Color(0.55, 0.72, 0.95), 1.5, 40.0, _c2w(Vector2i(MS / 2, MS / 2), 7.0)))
	if bool(_gfx("fog", true)):
		var snow_m := _mat(Color(0.95, 0.97, 1.0), true)
		snow_m.emission_energy_multiplier = 0.4
		var count: int = 60 if graphics == Graphics.HIGH else 30
		for i in range(count):
			var sc := _pick_nav()
			var sw := _c2w(sc, rng.randf_range(1.0, 6.0))
			var fl := _orb(level_root, 0.035, sw, snow_m)
			fl.set_meta("vx", rng.randf_range(-0.3, 0.3))
			fl.set_meta("vz", rng.randf_range(-0.3, 0.3))
			snow.append(fl)

func _spawn_bunker() -> void:
	for i in range(3):
		var c := _pick_free()
		var p := _c2w(c, 0.0)
		var root := Node3D.new()
		root.position = p
		level_root.add_child(root)
		_caps(root, 0.28, 1.3, Vector3(0.0, 0.65, 0.0), _tex_mat(Color(0.45, 0.52, 0.4), "metal", 0.45, 0.6))
		var cm := StandardMaterial3D.new()
		cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cm.albedo_color = Color(0.48, 0.95, 0.45, 0.2)
		cm.emission_enabled = true
		cm.emission = Color(0.35, 0.9, 0.4)
		cm.emission_energy_multiplier = 0.7
		cm.roughness = 0.95
		var cloud := _orb(root, 1.7, Vector3(0.0, 1.1, 0.0), cm)
		cloud.scale = Vector3(1.0, 0.9, 1.0)
		var gl := _glow(root, Color(0.45, 0.95, 0.45), 1.7, 6.0, Vector3(0.0, 1.2, 0.0))
		var wheel := _torus(root, 0.12, 0.19, Vector3(0.42, 1.05, 0.0), _mat(Color(0.95, 0.35, 0.25), true))
		wheel.rotation.x = PI * 0.5
		var hz := _box(root, Vector3(0.7, 0.5, 0.06), Vector3(0.0, 1.6, -0.5), _tex_mat(Color(0.9, 0.8, 0.1), "vest", 0.6, 0.2, Color(0.1, 0.1, 0.1)))
		hz.rotation.x = 0.0
		vents.append({"pos": p, "on": true, "cloud": cloud, "light": gl})
	for i in range(3):
		var mc := _pick_free()
		var mp := _c2w(mc, 0.0)
		var stand := Node3D.new()
		stand.position = mp
		level_root.add_child(stand)
		_box(stand, Vector3(0.5, 1.4, 0.3), Vector3(0.0, 0.7, 0.0), _tex_mat(Color(0.3, 0.34, 0.4), "metal", 0.4, 0.7))
		var mask := Node3D.new()
		mask.position = Vector3(0.0, 1.25, -0.22)
		stand.add_child(mask)
		_box(mask, Vector3(0.3, 0.28, 0.22), Vector3.ZERO, _mat(Color(0.3, 0.85, 0.95), true))
		var f := _cyl(mask, 0.07, 0.07, 0.12, Vector3(0.0, -0.04, -0.14), _tex_mat(Color(0.25, 0.28, 0.32), "metal", 0.5, 0.5))
		f.rotation.x = PI * 0.5
		_glow(mask, Color(0.3, 0.85, 0.95), 1.2, 4.0, Vector3.ZERO)
		masks.append(mask)
	for i in range(2):
		var bc := _pick_free()
		var bp := _c2w(bc, 0.0)
		var br := Node3D.new()
		br.position = bp
		level_root.add_child(br)
		_box(br, Vector3(0.6, 0.9, 0.35), Vector3(0.0, 1.1, 0.0), _tex_mat(Color(0.3, 0.34, 0.4), "metal", 0.4, 0.7))
		var lever := _box(br, Vector3(0.09, 0.34, 0.09), Vector3(0.0, 1.2, -0.22), _mat(Color(0.98, 0.78, 0.2), true))
		breakers.append({"pos": bp, "on": true, "lever": lever})
	for i in range(3):
		var cc := _pick_free()
		var cp := _c2w(cc, 0.0)
		var cr := Node3D.new()
		cr.position = Vector3(cp.x, 3.0, cp.z)
		level_root.add_child(cr)
		_box(cr, Vector3(0.14, 0.4, 0.14), Vector3(0.0, 0.2, 0.0), _tex_mat(Color(0.28, 0.3, 0.34), "metal", 0.4, 0.7))
		var hd := Node3D.new()
		cr.add_child(hd)
		_box(hd, Vector3(0.24, 0.2, 0.5), Vector3(0.0, 0.0, -0.18), _tex_mat(Color(0.2, 0.22, 0.26), "metal", 0.35, 0.8))
		var lm := _mat(Color(0.35, 0.9, 0.4), true)
		_orb(hd, 0.07, Vector3(0.0, 0.0, -0.44), lm)
		sec_cams.append({"head": hd, "pos": cp, "yaw": rng.randf_range(0.0, TAU), "mat": lm})
	for i in range(2):
		var tc := _pick_free()
		var tp := _c2w(tc, 0.0)
		var tm := Node3D.new()
		tm.position = tp
		level_root.add_child(tm)
		_box(tm, Vector3(0.7, 1.1, 0.5), Vector3(0.0, 0.55, 0.0), _tex_mat(Color(0.26, 0.3, 0.36), "metal", 0.4, 0.65))
		var sm := _mat(Color(0.35, 0.95, 0.85), true)
		var scr := _box(tm, Vector3(0.55, 0.36, 0.05), Vector3(0.0, 1.15, -0.2), sm)
		scr.rotation.x = deg_to_rad(-18.0)
		terms.append({"pos": tp, "used": false, "mat": sm})

func _spawn_forest() -> void:
	for r in rooms:
		var p := _c2w(_center(r), 0.0)
		var fire := Node3D.new()
		fire.position = p
		level_root.add_child(fire)
		var stone := _tex_mat(Color(0.32, 0.33, 0.34), "chitin", 0.9, 0.04)
		for k in range(5):
			var a: float = float(k) * TAU / 5.0
			_orb(fire, 0.16, Vector3(cos(a) * 0.55, 0.1, sin(a) * 0.55), stone)
		var lg := _caps(fire, 0.11, 0.9, Vector3(0.0, 0.16, 0.0), _tex_mat(Color(0.22, 0.18, 0.14), "chitin", 0.9, 0.0))
		lg.rotation = Vector3(0.0, 0.5, PI * 0.5)
		var flame := _orb(fire, 0.32, Vector3(0.0, 0.5, 0.0), _mat(Color(1.0, 0.55, 0.15), true))
		flame.scale = Vector3(1.0, 1.3, 1.0)
		flame.visible = false
		var fl := _glow(fire, Color(1.0, 0.62, 0.25), 3.4, 11.0, Vector3(0.0, 0.9, 0.0))
		fl.visible = false
		fires.append({"pos": p, "lit": false, "fuel": 0.0, "flame": flame, "light": fl})
	for i in range(6):
		var tc := _pick_free()
		var tp := _c2w(tc, 0.0)
		var trap := Node3D.new()
		trap.position = tp
		level_root.add_child(trap)
		_box(trap, Vector3(0.6, 0.06, 0.6), Vector3(0.0, 0.04, 0.0), _tex_mat(Color(0.34, 0.3, 0.26), "metal", 0.6, 0.6))
		var jm := _tex_mat(Color(0.5, 0.48, 0.44), "metal", 0.4, 0.8)
		var jl := _box(trap, Vector3(0.08, 0.3, 0.55), Vector3(-0.24, 0.18, 0.0), jm)
		var jr := _box(trap, Vector3(0.08, 0.3, 0.55), Vector3(0.24, 0.18, 0.0), jm)
		traps.append({"pos": tp, "armed": true, "jl": jl, "jr": jr})
	for i in range(7):
		var bc := _pick_free()
		var bp := _c2w(bc, 0.0)
		var bush := Node3D.new()
		bush.position = bp
		level_root.add_child(bush)
		_orb(bush, 0.6, Vector3(0.0, 0.5, 0.0), _tex_mat(Color(0.16, 0.32, 0.2), "cloth", 0.95, 0.0))
		var safe: bool = rng.randf() < 0.6
		var bcol := Color(0.95, 0.25, 0.25)
		if safe:
			bcol = Color(0.3, 0.55, 0.95)
		var bm := _mat(bcol, true)
		for k in range(4):
			var a2: float = float(k) * TAU / 4.0
			_orb(bush, 0.07, Vector3(cos(a2) * 0.45, 0.62 + sin(a2) * 0.14, sin(a2) * 0.45), bm)
		bush.set_meta("safe", safe)
		berries.append(bush)

func _spawn_notes(count: int) -> void:
	for i in range(count):
		var nc := _pick_free()
		var np := _c2w(nc, 0.0)
		var note := Node3D.new()
		note.position = np
		level_root.add_child(note)
		var paper := _box(note, Vector3(0.34, 0.02, 0.46), Vector3(0.0, 0.42, 0.0), _mat(Color(0.95, 0.92, 0.78), true))
		paper.rotation = Vector3(deg_to_rad(-12.0), rng.randf_range(0.0, TAU), 0.0)
		_glow(note, Color(0.95, 0.92, 0.72), 0.9, 3.4, Vector3(0.0, 0.6, 0.0))
		notes.append({"node": note, "pos": np, "read": false, "text": NOTES[rng.randi_range(0, NOTES.size() - 1)]})

func _spawn_tags(n_tags: int, n_scrap: int) -> void:
	for i in range(n_tags):
		var c := _pick_free()
		var p := _c2w(c, 0.0)
		var n := Node3D.new()
		n.position = p
		level_root.add_child(n)
		var t := _cyl(n, 0.09, 0.09, 0.02, Vector3(0.0, 0.3, 0.0), _mat(Color(0.9, 0.85, 0.5), true))
		t.rotation.x = PI * 0.5
		_glow(n, Color(0.9, 0.85, 0.5), 0.8, 3.0, Vector3(0.0, 0.4, 0.0))
		tags.append({"node": n, "pos": p, "kind": "tag"})
	for i in range(n_scrap):
		var c := _pick_free()
		var p := _c2w(c, 0.0)
		var n := Node3D.new()
		n.position = p
		level_root.add_child(n)
		_box(n, Vector3(0.4, 0.12, 0.3), Vector3(0.0, 0.2, 0.0), _tex_mat(Color(0.45, 0.42, 0.4), "metal", 0.5, 0.8))
		_box(n, Vector3(0.12, 0.3, 0.12), Vector3(0.15, 0.35, 0.0), _tex_mat(Color(0.4, 0.38, 0.36), "metal", 0.5, 0.8))
		tags.append({"node": n, "pos": p, "kind": "scrap"})

func _spawn_bench(count: int) -> void:
	for i in range(count):
		var c := _pick_free()
		var p := _c2w(c, 0.0)
		var b := Node3D.new()
		b.position = p
		level_root.add_child(b)
		_box(b, Vector3(1.4, 0.12, 0.8), Vector3(0.0, 0.95, 0.0), _tex_mat(Color(0.4, 0.34, 0.26), "cloth", 0.8, 0.1))
		for s in [-1.0, 1.0]:
			_box(b, Vector3(0.12, 0.95, 0.7), Vector3(s * 0.6, 0.47, 0.0), _tex_mat(Color(0.3, 0.3, 0.32), "metal", 0.5, 0.6))
		_box(b, Vector3(0.3, 0.25, 0.25), Vector3(0.3, 1.13, 0.0), _tex_mat(Color(0.5, 0.45, 0.4), "metal", 0.4, 0.7))
		var vm := _mat(Color(0.4, 0.9, 1.0), true)
		_box(b, Vector3(0.5, 0.3, 0.04), Vector3(-0.3, 1.3, -0.2), vm)
		benches.append({"pos": p, "mat": vm})

func _setup_player(start: Vector2i) -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = _c2w(start, 1.15)
	level_root.add_child(player)
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.75
	col.shape = cap
	player.add_child(col)
	head = Node3D.new()
	head.position = Vector3(0.0, 0.65, 0.0)
	player.add_child(head)
	cam = Camera3D.new()
	cam.fov = fov
	cam.near = 0.08
	head.add_child(cam)
	cam.make_current()
	flash = SpotLight3D.new()
	flash.position = Vector3(0.18, -0.14, -0.1)
	flash.spot_range = 28.0 + float(upgrades.get("flash", 1)) * 2.5
	flash.spot_angle = 46.0
	flash.light_energy = 5.5
	flash.light_color = Color(1.0, 0.96, 0.86)
	flash.shadow_enabled = bool(_gfx("shadow", false))
	cam.add_child(flash)

func _spawn_enemies() -> void:
	var d: Dictionary = DIFF.get(difficulty, DIFF[Difficulty.NORMAL])
	if biome == Biome.BUNKER:
		var n: int = 1
		if rng.randf() < 0.45:
			n = 2
		for i in range(n):
			_add_enemy("guard", _skin(sel_guard), d)
	else:
		_add_enemy("monster", _skin(sel_monster), d)
		if difficulty == Difficulty.HARD:
			_add_enemy("monster", _skin(sel_monster), d)

func _add_enemy(kind: String, sk: Dictionary, d: Dictionary) -> void:
	var e := Enemy.new()
	var rig := _build_rig(sk, kind)
	e.build(kind, rig, d, mobile)
	var c := _spawn_cell()
	e.position = _c2w(c, 1.15)
	level_root.add_child(e)
	e.last_pos = e.global_position
	enemies.append(e)

func _events(delta: float) -> void:
	event_t -= delta
	if event_t > 0.0:
		return
	event_t = rng.randf_range(22.0, 34.0)
	if biome == Biome.BUNKER and rng.randf() < 0.42:
		blackout = 2.6
		_msg("Скачок питания! Свет мигает.", 2.4)
	else:
		var p := Vector3.ZERO
		if player != null:
			p = player.global_position
		_alert(p, 14.0)
		_msg("Шум в секторе! Враги насторожились.", 2.4)

func _player_tick(delta: float) -> void:
	sprinting = false
	if player == null or not is_instance_valid(player):
		return
	if hiding:
		player.global_position = player.global_position.lerp(hide_pos, clampf(delta * 10.0, 0.0, 1.0))
		noise = 0.0
		stam = minf(100.0, stam + delta * 20.0)
		return
	var iv := Vector2.ZERO
	if Input.is_key_pressed(KEY_D) or Input.is_action_pressed("ui_right"):
		iv.x += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_action_pressed("ui_left"):
		iv.x -= 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		iv.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		iv.y -= 1.0
	if move_axis.length() > 0.05:
		iv += move_axis
	if iv.length() > 1.0:
		iv = iv.normalized()
	var want: bool = (sprint or Input.is_key_pressed(KEY_SHIFT)) and iv.length() > 0.15 and stam > 3.0 and not crouch
	var speed: float = 4.8
	if crouch:
		speed = 2.3
	elif dash_t > 0.0:
		speed = 12.0
		sprinting = true
	elif want:
		speed = 8.0
		sprinting = true
	if adre_t > 0.0:
		speed *= 1.25
	if slow_t > 0.0:
		speed *= 0.55
	if biome == Biome.FOREST and warmth < 25.0:
		speed *= 0.85
	if pin_t > 0.0:
		speed = 0.35
		iv *= 0.2
	var fwd: Vector3 = -player.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var rgt: Vector3 = player.global_transform.basis.x
	rgt.y = 0.0
	rgt = rgt.normalized()
	var wish: Vector3 = fwd * iv.y + rgt * iv.x
	if wish.length() > 1.0:
		wish = wish.normalized()
	player.velocity.x = lerpf(player.velocity.x, wish.x * speed, clampf(delta * 14.0, 0.0, 1.0))
	player.velocity.z = lerpf(player.velocity.z, wish.z * speed, clampf(delta * 14.0, 0.0, 1.0))
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()
	var adr: float = 1.0
	if hp < 30.0:
		adr = 1.35
	if sprinting:
		stam = maxf(0.0, stam - delta * 21.0)
		if stam <= 0.5:
			sprint = false
			if btn_sprint != null:
				btn_sprint.text = "СПРИНТ"
	else:
		var rec: float = 13.5
		if crouch:
			rec = 17.0
		stam = minf(100.0, stam + delta * rec * adr)
	var stl: int = int(upgrades.get("stealth", 1))
	var base: float = wish.length() * 36.0
	if sprinting:
		base = wish.length() * 85.0
	elif crouch:
		base = wish.length() * 10.0
	noise = clampf(base * maxf(0.45, 1.0 - (stl - 1) * 0.1), 0.0, 100.0)
	if wish.length() > 0.15:
		var rate: float = 1.0
		if sprinting:
			rate = 1.65
		elif crouch:
			rate = 0.75
		step_t -= delta * rate
		if step_t <= 0.0:
			step_t = 0.44
			_step_sound()
			if noise > 35.0:
				_alert(player.global_position, 10.0 + noise * 0.06)
			if noise > 60.0:
				alarm_level = minf(100.0, alarm_level + 4.0)
				_ring_spawn(player.global_position, Color(1.0, 0.7, 0.3), 6.0)
	if cam != null:
		var tf: float = fov
		if sprinting:
			tf = fov + 6.5
		cam.fov = lerpf(cam.fov, tf, clampf(delta * 10.0, 0.0, 1.0))
		var off := Vector3.ZERO
		if shake > 0.01 and shake_on:
			off = Vector3(rng.randf_range(-1.0, 1.0) * shake * 0.055, rng.randf_range(-1.0, 1.0) * shake * 0.055, 0.0)
		var bob: float = sin(clock * 7.2) * 0.03 * wish.length()
		if sprinting:
			bob = sin(clock * 13.5) * 0.045 * wish.length()
		var hy: float = 0.65
		if crouch:
			hy = 0.25
		head.position.y = lerpf(head.position.y, hy + bob, clampf(delta * 11.0, 0.0, 1.0))
		cam.position = cam.position.lerp(off, clampf(delta * 16.0, 0.0, 1.0))

func _bunker_tick(delta: float) -> void:
	if gas_rect == null:
		return
	if biome != Biome.BUNKER or player == null:
		gas_rect.color.a = lerpf(gas_rect.color.a, 0.0, clampf(delta * 3.0, 0.0, 1.0))
		return
	var in_gas: bool = false
	for v in vents:
		if not bool(v["on"]):
			continue
		var cl := v["cloud"] as MeshInstance3D
		if is_instance_valid(cl):
			var s: float = 1.0 + sin(clock * 1.6) * 0.07
			cl.scale = Vector3(s, 0.9, s)
		var vp3: Vector3 = v["pos"]
		if player.global_position.distance_to(vp3) < 3.2:
			in_gas = true
	if in_gas and mask_t <= 0.0:
		hp = maxf(0.0, hp - delta * 4.2)
		stam = maxf(0.0, stam - delta * 9.0)
		noise = maxf(noise, 48.0)
		gas_rect.color.a = lerpf(gas_rect.color.a, 0.3, clampf(delta * 4.0, 0.0, 1.0))
		if rng.randf() < delta * 0.7:
			_msg("УТЕЧКА ГАЗА! Противогаз или вентиль [G].", 1.6)
			_alert(player.global_position, 12.0)
	else:
		gas_rect.color.a = lerpf(gas_rect.color.a, 0.0, clampf(delta * 3.0, 0.0, 1.0))
	for c in sec_cams:
		var hd := c["head"] as Node3D
		if not is_instance_valid(hd):
			continue
		var yaw: float = float(c["yaw"]) + delta * 0.55
		c["yaw"] = yaw
		hd.rotation.y = yaw
		var cp: Vector3 = c["pos"]
		var tp: Vector3 = player.global_position - cp
		tp.y = 0.0
		var dist: float = tp.length()
		var seen: bool = false
		if not hiding and dist < 13.0 and dist > 0.2:
			var f := Vector3(-sin(yaw), 0.0, -cos(yaw))
			if f.dot(tp.normalized()) > 0.72:
				seen = true
		var lm := c["mat"] as StandardMaterial3D
		if lm != null:
			if seen:
				lm.albedo_color = Color(1.0, 0.2, 0.2)
			else:
				lm.albedo_color = Color(0.35, 0.9, 0.4)
			lm.emission = lm.albedo_color
		if seen and cam_alarm <= 0.0:
			cam_alarm = 7.0
			alarm_level = minf(100.0, alarm_level + 25.0)
			scare_t = 0.4
			_msg("КАМЕРА ЗАФИКСИРОВАЛА ВАС! Тревога растёт.", 2.6)
			_ring_spawn(player.global_position, Color(1.0, 0.3, 0.3), 10.0)
			for e in enemies:
				if is_instance_valid(e) and e.hunter:
					e.target = player.global_position
					e.has_target = true
					e.alert = 100.0
					e.mode = 2
					e.alarm_t = 9.0

func _forest_tick(delta: float) -> void:
	if cold_rect == null:
		return
	if biome != Biome.FOREST or player == null:
		cold_rect.color.a = lerpf(cold_rect.color.a, 0.0, clampf(delta * 3.0, 0.0, 1.0))
		warmth = 100.0
		return
	var inten: float = 0.5 + 0.5 * sin(clock * 0.15)
	var near: bool = false
	for f in fires:
		var flame := f["flame"] as MeshInstance3D
		var fl := f["light"] as OmniLight3D
		if not bool(f["lit"]):
			continue
		var fuel: float = float(f["fuel"]) - delta
		f["fuel"] = fuel
		if fuel <= 0.0:
			f["lit"] = false
			if is_instance_valid(flame):
				flame.visible = false
			if is_instance_valid(fl):
				fl.visible = false
			continue
		if is_instance_valid(flame):
			var fs: float = 1.0 + sin(clock * 11.0) * 0.16
			flame.scale = Vector3(fs, 1.3 + sin(clock * 14.0) * 0.22, fs)
		if is_instance_valid(fl):
			fl.light_energy = 3.0 + sin(clock * 13.0) * 0.7
		var fp: Vector3 = f["pos"]
		if player.global_position.distance_to(fp) < 4.6:
			near = true
	if near:
		warmth = minf(100.0, warmth + delta * 9.0)
		stam = minf(100.0, stam + delta * 4.0)
	else:
		warmth = maxf(0.0, warmth - delta * (1.4 + inten * 0.8))
	if warmth < 25.0:
		hp = maxf(0.0, hp - delta * 1.15)
		cold_rect.color.a = lerpf(cold_rect.color.a, 0.34 * (1.0 - warmth / 25.0), clampf(delta * 2.5, 0.0, 1.0))
		if rng.randf() < delta * 0.35:
			_msg("Вы замерзаете. Разожгите костёр флэром.", 2.0)
	else:
		cold_rect.color.a = lerpf(cold_rect.color.a, 0.0, clampf(delta * 2.5, 0.0, 1.0))
	for t in traps:
		if not bool(t["armed"]):
			continue
		var tp: Vector3 = t["pos"]
		if player.global_position.distance_to(tp) < 1.35 and not hiding:
			t["armed"] = false
			_close_trap(t)
			hp = maxf(0.0, hp - 14.0)
			bleed = true
			slow_t = 3.5
			blood = 0.7
			shake = 0.6
			scare_t = 0.5
			_msg("КАПКАН! Нога повреждена, вы кровоточите.", 2.6)
			_alert(player.global_position, 22.0)
			_ring_spawn(player.global_position, Color(1.0, 0.2, 0.2), 12.0)
	scent_t -= delta
	if bleed and scent_t <= 0.0:
		scent_t = 1.2
		scent.append(player.global_position)
		if scent.size() > 24:
			scent.remove_at(0)

func _weather_tick(delta: float) -> void:
	if biome != Biome.FOREST:
		return
	weather_t += delta
	var inten: float = 0.5 + 0.5 * sin(clock * 0.15)
	if level_env != null and level_env.environment != null and bool(_gfx("fog", true)):
		level_env.environment.fog_density = 0.03 + inten * 0.03
	for s in snow:
		if not is_instance_valid(s):
			continue
		s.position.y -= delta * (1.2 + inten)
		s.position.x += float(s.get_meta("vx", 0.0)) * delta
		s.position.z += float(s.get_meta("vz", 0.0)) * delta
		if s.position.y < 0.05:
			s.position.y = rng.randf_range(4.0, 6.0)

func _ring_spawn(pos: Vector3, col: Color, radius: float) -> void:
	if level_root == null or not is_instance_valid(level_root):
		return
	if not bool(_gfx("fog", true)) and graphics == Graphics.LOW:
		return
	var m := _mat(col, true)
	var ring := _torus(level_root, 0.4, 0.5, Vector3(pos.x, 0.15, pos.z), m)
	ring.rotation.x = PI * 0.5
	ring.scale = Vector3(0.5, 0.5, 0.5)
	rings.append({"node": ring, "mat": m, "life": 0.8, "max": radius})

func _rings_tick(delta: float) -> void:
	for i in range(rings.size() - 1, -1, -1):
		var r: Dictionary = rings[i]
		var n := r["node"] as MeshInstance3D
		if not is_instance_valid(n):
			rings.remove_at(i)
			continue
		var life: float = float(r["life"]) - delta
		if life <= 0.0:
			n.queue_free()
			rings.remove_at(i)
			continue
		r["life"] = life
		var prog: float = 1.0 - life / 0.8
		var sc: float = 0.5 + prog * float(r["max"])
		n.scale = Vector3(sc, sc, sc)
		var m := r["mat"] as StandardMaterial3D
		if m != null:
			m.emission_energy_multiplier = life * 2.0
		rings[i] = r

func _enemy_tick(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	var d: Dictionary = DIFF.get(difficulty, DIFF[Difficulty.NORMAL])
	var cd: float = float(d.get("cd", 1.8))
	var boost: float = 1.0 + alarm_level / 150.0
	var closest: float = 999.0
	for e in enemies:
		if not is_instance_valid(e):
			continue
		e.anim_t += delta
		e.atk_cd = maxf(0.0, e.atk_cd - delta)
		e.atk_anim = maxf(0.0, e.atk_anim - delta)
		e.leap_cd = maxf(0.0, e.leap_cd - delta)
		e.alarm_t = maxf(0.0, e.alarm_t - delta)
		e.refresh_t = maxf(0.0, e.refresh_t - delta)
		if e.core != null:
			var rate: float = 4.0
			if e.mode == 2:
				rate = 12.0
			e.core.emission_energy_multiplier = maxf(0.5, 1.6 + sin(e.anim_t * rate) * 1.1)
		if e.stun_t > 0.0:
			e.stun_t = maxf(0.0, e.stun_t - delta)
			e.velocity.x = 0.0
			e.velocity.z = 0.0
			if not e.is_on_floor():
				e.velocity.y = -22.0 * delta
			else:
				e.velocity.y = 0.0
			e.move_and_slide()
			_anim_rig(e.rig, e.anim_t, 0.0, false, not e.hunter, "stun", delta)
			continue
		var to_p: Vector3 = player.global_position - e.global_position
		var dist: float = to_p.length()
		closest = minf(closest, dist)
		var fcam := Vector3.FORWARD
		var dcam := Vector3.FORWARD
		if cam != null:
			fcam = -cam.global_transform.basis.z
			dcam = (e.global_position - cam.global_position).normalized()
		e.lit = flash_on and batt > 1.0 and dist < 14.0 and fcam.dot(dcam) > 0.78
		var rng_eff: float = e.sight * boost
		if dark and not flash_on:
			rng_eff *= 0.55
		if e.lit:
			rng_eff *= 1.25
		if biome == Biome.FOREST:
			rng_eff *= (1.0 - (0.5 + 0.5 * sin(clock * 0.15)) * 0.15)
		var seen: bool = false
		if not hiding and dist <= rng_eff:
			var flat := Vector3(to_p.x, 0.0, to_p.z).normalized()
			var mf: Vector3 = -e.global_transform.basis.z
			mf.y = 0.0
			mf = mf.normalized()
			var cone: float = 0.62
			if dist <= 3.2:
				cone = -0.35
			if mf.dot(flat) >= cone:
				seen = true
		if seen:
			e.target = player.global_position
			e.has_target = true
			if e.hunter:
				if e.mode != 2:
					_ring_spawn(player.global_position, Color(1.0, 0.2, 0.2), 8.0)
					alarm_level = minf(100.0, alarm_level + 15.0)
				e.alert = 100.0
				e.mode = 2
				if e.alarm_t <= 0.0:
					e.alarm_t = 9.0
					scare_t = 0.45
					_msg("ОХРАННИК ВАС УВИДЕЛ — ОН ИДЁТ НАПРЯМУЮ!", 2.4)
					_alert(player.global_position, 28.0)
			else:
				e.alert = minf(100.0, e.alert + delta * 70.0)
				if e.alert >= 50.0 or dist < 5.0:
					e.mode = 2
				else:
					e.mode = 1
		else:
			var decay: float = 18.0
			if e.hunter:
				decay = 10.0
			e.alert = maxf(0.0, e.alert - delta * decay)
			if e.mode == 2:
				e.mode = 3
				e.search_t = 5.0
				if e.hunter:
					e.search_t = 8.0
		if not e.hunter and not seen and not scent.is_empty():
			var newest: Vector3 = scent[scent.size() - 1]
			if e.global_position.distance_to(newest) < 26.0:
				e.target = newest
				e.has_target = true
				if e.mode == 0:
					e.mode = 3
					e.search_t = 6.0
		if not e.hunter and e.mode == 2 and dist < 5.6 and dist > 2.0 and e.leap_cd <= 0.0:
			e.leap_t = 0.36
			e.leap_cd = 3.4
			e.velocity.y = 5.8
		if e.leap_t > 0.0:
			e.leap_t = maxf(0.0, e.leap_t - delta)
		var goal: Vector3 = e.global_position
		var ms: float = e.walk_spd * boost
		if e.mode == 2:
			goal = player.global_position
			ms = e.run_spd * boost
			if e.leap_t > 0.0:
				ms *= 1.38
			var ahead: Vector3 = e.global_position + to_p.normalized() * 1.6
			var ac := _w2c(ahead)
			var blocked: bool = grid[ac.y][ac.x] == 1
			if blocked or e.stuck_t > 0.5:
				if e.refresh_t <= 0.0:
					_path(e, player.global_position)
					e.refresh_t = 0.55
				if not e.path.is_empty() and e.pi < e.path.size():
					var cp: Vector2 = e.path[e.pi]
					goal = Vector3(cp.x, e.global_position.y, cp.y)
					if Vector2(e.global_position.x, e.global_position.z).distance_to(cp) < 1.0:
						e.pi += 1
			else:
				e.path = PackedVector2Array()
		elif e.mode == 1 or e.mode == 3:
			ms = e.walk_spd * 1.25 * boost
			if e.has_target:
				goal = e.target
			if e.mode == 3:
				e.search_t -= delta
				if e.search_t <= 0.0 or e.global_position.distance_to(goal) < 1.3:
					e.mode = 0
					e.has_target = false
		else:
			if e.path.is_empty() or e.pi >= e.path.size():
				_path(e, _c2w(_pick_nav(), 1.15))
			if not e.path.is_empty() and e.pi < e.path.size():
				var p2: Vector2 = e.path[e.pi]
				goal = Vector3(p2.x, e.global_position.y, p2.y)
				if Vector2(e.global_position.x, e.global_position.z).distance_to(p2) < 1.1:
					e.pi += 1
		var tg: Vector3 = goal - e.global_position
		tg.y = 0.0
		if tg.length() > 0.25:
			var dir: Vector3 = tg.normalized()
			e.velocity.x = lerpf(e.velocity.x, dir.x * ms, clampf(delta * 9.0, 0.0, 1.0))
			e.velocity.z = lerpf(e.velocity.z, dir.z * ms, clampf(delta * 9.0, 0.0, 1.0))
			e.face(goal, delta)
		else:
			e.velocity.x = lerpf(e.velocity.x, 0.0, clampf(delta * 10.0, 0.0, 1.0))
			e.velocity.z = lerpf(e.velocity.z, 0.0, clampf(delta * 10.0, 0.0, 1.0))
		if not e.is_on_floor():
			e.velocity.y -= 22.0 * delta
		elif e.leap_t <= 0.0:
			e.velocity.y = 0.0
		e.move_and_slide()
		if e.global_position.distance_to(e.last_pos) < 0.15 and tg.length() > 0.5:
			e.stuck_t += delta
			if e.stuck_t > 1.2:
				e.stuck_t = 0.0
				e.path = PackedVector2Array()
		else:
			e.stuck_t = 0.0
		e.last_pos = e.global_position
		if not hiding and dist <= e.reach and e.atk_cd <= 0.0 and invuln <= 0.0:
			e.atk_cd = cd
			if e.hunter:
				e.atk_cd = cd * 0.7
			e.atk_anim = 0.45
			hp = maxf(0.0, hp - e.dmg)
			invuln = 0.7
			blood = 0.8
			fear = minf(1.0, fear + 0.5)
			shake = 0.7
			scare_t = 0.5
			if e.hunter:
				pin_t = 1.15
				bleed = true
				_msg("ОХРАННИК СХВАТИЛ ВАС! Рывок недоступен.", 2.0)
			else:
				if rng.randf() < 0.28:
					bleed = true
				_msg("Атака: %s (-%.0f HP)" % [e.title, e.dmg], 2.0)
		var hs: float = Vector2(e.velocity.x, e.velocity.z).length()
		e.spd = lerpf(e.spd, hs, clampf(delta * 10.0, 0.0, 1.0))
		var pose: String = ""
		if e.atk_anim > 0.0:
			pose = "attack"
		elif e.leap_t > 0.0:
			pose = "leap"
		elif not e.hunter and e.mode == 3:
			pose = "stalk"
		elif e.alarm_t > 5.5:
			pose = "scan"
		_anim_rig(e.rig, e.anim_t, e.spd, e.mode == 2, not e.hunter, pose, delta)
		if e.siren != null:
			var pulse: float = 0.5 + 0.5 * sin(clock * 14.0)
			if e.alarm_t > 0.0:
				e.siren.emission_energy_multiplier = 4.5 * pulse
			else:
				e.siren.emission_energy_multiplier = 0.4
	if closest < 10.0:
		fear = maxf(fear, clampf(1.0 - closest / 10.0, 0.0, 0.75))

func _path(e: Enemy, world: Vector3) -> void:
	var sc := _w2c(e.global_position)
	var ec := _w2c(world)
	var offs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	if astar.is_point_solid(sc):
		for o in offs:
			var n: Vector2i = sc + o
			if n.x >= 0 and n.y >= 0 and n.x < MS and n.y < MS and not astar.is_point_solid(n):
				sc = n
				break
	if astar.is_point_solid(ec):
		var found: bool = false
		for o in offs:
			var n2: Vector2i = ec + o
			if n2.x >= 0 and n2.y >= 0 and n2.x < MS and n2.y < MS and not astar.is_point_solid(n2):
				ec = n2
				found = true
				break
		if not found:
			ec = sc
	var pts: PackedVector2Array = astar.get_point_path(sc, ec)
	e.path.clear()
	for p in pts:
		var wp := _c2w(Vector2i(int(p.x), int(p.y)), 0.0)
		e.path.append(Vector2(wp.x, wp.z))
	e.pi = 0

func _alert(pos: Vector3, radius: float) -> void:
	for e in enemies:
		if not is_instance_valid(e) or e.stun_t > 0.0:
			continue
		if e.global_position.distance_to(pos) > radius:
			continue
		e.target = pos
		e.has_target = true
		e.search_t = 6.0
		if e.hunter:
			e.alert = maxf(e.alert, 70.0)
			e.mode = 2
		elif e.mode == 0:
			e.mode = 1

func _flash_tick(delta: float) -> void:
	if flash == null:
		return
	var bl: int = int(upgrades.get("battery", 1))
	var drain: float = 1.15
	if not flash_on:
		drain = -1.8
	drain /= (1.0 + (bl - 1) * 0.22)
	if flash_on and batt > 0.0:
		batt = maxf(0.0, batt - drain * delta)
		if batt <= 0.0:
			flash_on = false
			_msg("Батарея фонаря разряжена!", 2.2)
	else:
		batt = minf(100.0, batt + absf(drain) * delta * 0.65)
	var active: bool = flash_on and batt > 0.0 and blackout <= 0.0
	flash.visible = active
	if active and batt < 15.0:
		flash.light_energy = 2.5 + sin(clock * 28.0) * 1.1
	else:
		flash.light_energy = 5.5
	var off: bool = blackout > 0.0 or dark
	if level_sun != null and is_instance_valid(level_sun):
		if off:
			level_sun.light_energy = 0.28
		elif biome == Biome.BUNKER:
			level_sun.light_energy = 0.9
		else:
			level_sun.light_energy = 1.15
	var budget: int = int(_gfx("lights", 9))
	for i in range(lights.size()):
		var l: OmniLight3D = lights[i]
		if is_instance_valid(l):
			l.visible = i < budget and (not off or sin(clock * 30.0) > 0.55)
	if gen_on and not evac_on and evac_t < 0.0:
		hp = maxf(0.0, hp - delta * 6.0)
		if gas_rect != null:
			gas_rect.color.a = lerpf(gas_rect.color.a, 0.4, clampf(delta * 2.0, 0.0, 1.0))

func _flash_toggle() -> void:
	if state != GameState.PLAYING:
		return
	if not flash_on and batt <= 1.0:
		_msg("Нет заряда батареи!", 1.8)
		return
	flash_on = not flash_on
	if flash_on:
		_msg("Фонарь: ВКЛ", 1.5)
	else:
		_msg("Фонарь: ВЫКЛ", 1.5)

func _hide_toggle() -> void:
	if state != GameState.PLAYING or player == null:
		return
	if hiding:
		hiding = false
		_msg("Вы вышли из укрытия.", 1.8)
		return
	var best := Vector3.ZERO
	var bd: float = 3.8
	for lp in lockers:
		var dd: float = player.global_position.distance_to(lp)
		if dd <= bd:
			bd = dd
			best = lp
	if bd <= 3.8:
		hiding = true
		hide_pos = Vector3(best.x, player.global_position.y, best.z)
		_ach("ghost", 1)
		_daily("hide", 1)
		_msg("Вы спрятались (E — выйти).", 2.2)
	else:
		_msg("Рядом нет укрытия.", 1.8)

func _dash() -> void:
	if state != GameState.PLAYING:
		return
	if pin_t > 0.0:
		_msg("Охранник удерживает вас!", 1.2)
		return
	if dash_cd > 0.0:
		_msg("Рывок перезаряжается (%.1fс)" % dash_cd, 1.3)
		return
	if stam < 15.0:
		_msg("Мало выносливости для рывка.", 1.5)
		return
	dash_t = 0.24
	dash_cd = 1.5
	stam = maxf(0.0, stam - 15.0)
	shake = 0.25
	_step_sound()
	_ring_spawn(player.global_position, Color(0.5, 0.8, 1.0), 4.0)
	_msg("РЫВОК!", 1.1)

func _close_trap(t: Dictionary) -> void:
	var jl := t["jl"] as Node3D
	var jr := t["jr"] as Node3D
	if is_instance_valid(jl):
		jl.rotation.z = deg_to_rad(-72.0)
	if is_instance_valid(jr):
		jr.rotation.z = deg_to_rad(72.0)

func _light_fire(f: Dictionary) -> void:
	f["lit"] = true
	f["fuel"] = float(f["fuel"]) + 60.0
	var fl := f["flame"] as MeshInstance3D
	var li := f["light"] as OmniLight3D
	if is_instance_valid(fl):
		fl.visible = true
	if is_instance_valid(li):
		li.visible = true
	var fp: Vector3 = f["pos"]
	_alert(fp, 18.0)
	_ring_spawn(fp, Color(1.0, 0.6, 0.2), 8.0)

func _craft() -> void:
	if scrap >= 3 and inv[2] < 3:
		scrap -= 3
		inv[2] += 1
		_ach("craft", 1)
		_msg("Скрафчено: EMP из лома (-3 лома).", 2.4)
	elif scrap >= 2:
		scrap -= 2
		inv[1] += 1
		_ach("craft", 1)
		_msg("Скрафчено: аптечка (-2 лома).", 2.4)
	else:
		_msg("Нужен лом: 2 = аптечка, 3 = EMP. Лом в кучах и капканах.", 2.6)
	_save()
	_fill_inv()

func _interact() -> void:
	if state != GameState.PLAYING or player == null:
		return
	var pp: Vector3 = player.global_position
	for i in range(fuse_nodes.size() - 1, -1, -1):
		var fn: Node3D = fuse_nodes[i]
		if is_instance_valid(fn) and pp.distance_to(fn.global_position) < 3.4:
			fn.queue_free()
			fuse_nodes.remove_at(i)
			fuses += 1
			_ach("fuse", 1)
			_daily("fuse", 1)
			_net_share()
			_msg("Предохранитель (%d/%d)!" % [fuses, FUSE_GOAL], 2.5)
			return
	if cache_node != null and is_instance_valid(cache_node) and pp.distance_to(cache_pos) < 3.4:
		cache_node.queue_free()
		cache_node = null
		secrets += 1
		coins += 35
		scrap += 2
		inv[0] += 1
		inv[3] += 1
		_save()
		_msg("Тайник! +35 монет, +2 лома, шприц и батарея.", 2.8)
		return
	for i in range(masks.size() - 1, -1, -1):
		var mk: Node3D = masks[i]
		if is_instance_valid(mk) and pp.distance_to(mk.global_position) < 2.8:
			mk.queue_free()
			masks.remove_at(i)
			mask_t = 75.0
			_msg("Противогаз надет: 75 с иммунитета к газу.", 2.6)
			return
	for v in vents:
		if not bool(v["on"]):
			continue
		var vp3: Vector3 = v["pos"]
		if pp.distance_to(vp3) < 2.9:
			v["on"] = false
			var cl := v["cloud"] as MeshInstance3D
			var gl := v["light"] as OmniLight3D
			if is_instance_valid(cl):
				cl.visible = false
			if is_instance_valid(gl):
				gl.visible = false
			valves += 1
			scrap += 1
			coins += 15
			_ach("eng", 1)
			_save()
			_msg("Вентиль перекрыт (+15 монет, +1 лом).", 2.6)
			return
	for b in breakers:
		var bp: Vector3 = b["pos"]
		if pp.distance_to(bp) < 2.8:
			var on: bool = not bool(b["on"])
			b["on"] = on
			dark = not on
			var lv := b["lever"] as Node3D
			if is_instance_valid(lv):
				if on:
					lv.rotation.x = 0.0
				else:
					lv.rotation.x = -0.9
			if on:
				_msg("Рубильник: свет ВКЛ.", 2.4)
			else:
				_msg("Рубильник: свет ВЫКЛ. Охрана видит хуже.", 2.6)
			return
	for t in terms:
		var tp: Vector3 = t["pos"]
		if pp.distance_to(tp) < 2.8 and not bool(t["used"]):
			t["used"] = true
			scan_t = 25.0
			var sm := t["mat"] as StandardMaterial3D
			if sm != null:
				sm.albedo_color = Color(0.95, 0.85, 0.3)
				sm.emission = sm.albedo_color
			_msg("Терминал: цель на компасе 25 с.", 2.6)
			return
	for b in benches:
		var bp: Vector3 = b["pos"]
		if pp.distance_to(bp) < 3.0:
			_craft()
			return
	for i in range(tags.size() - 1, -1, -1):
		var tg: Dictionary = tags[i]
		var tp2: Vector3 = tg["pos"]
		if pp.distance_to(tp2) < 2.4:
			var nn := tg["node"] as Node3D
			if is_instance_valid(nn):
				nn.queue_free()
			tags.remove_at(i)
			if str(tg["kind"]) == "tag":
				tags_found += 1
				coins += 10
				_ach("tags", 1)
				_msg("Найден жетон погибшего (+10 монет). Всего: %d" % tags_found, 2.6)
			else:
				scrap += 2
				_msg("Собран лом (+2). Всего лома: %d" % scrap, 2.0)
			_save()
			return
	for f in fires:
		var fp: Vector3 = f["pos"]
		if pp.distance_to(fp) < 3.2:
			if inv[4] <= 0:
				_msg("Нужен флэр [5], чтобы разжечь костёр.", 2.2)
				return
			inv[4] -= 1
			_light_fire(f)
			_save()
			_msg("Костёр горит: тепло и отдых.", 2.8)
			return
	for t in traps:
		if not bool(t["armed"]):
			continue
		var tp3: Vector3 = t["pos"]
		if pp.distance_to(tp3) < 2.2:
			t["armed"] = false
			_close_trap(t)
			scrap += 2
			coins += 8
			_save()
			_msg("Капкан обезврежен (+8 монет, +2 лома).", 2.2)
			return
	for i in range(berries.size() - 1, -1, -1):
		var bs: Node3D = berries[i]
		if is_instance_valid(bs) and pp.distance_to(bs.global_position) < 2.4:
			var safe: bool = bool(bs.get_meta("safe", true))
			bs.queue_free()
			berries.remove_at(i)
			if safe:
				hp = minf(100.0, hp + 12.0)
				stam = minf(100.0, stam + 22.0)
				warmth = minf(100.0, warmth + 6.0)
				_msg("Синие ягоды: +12 HP, +22 выносл., +6 тепла.", 2.4)
			else:
				poison_t = 8.0
				_msg("Красные ягоды ядовиты! Отравление 8 с.", 2.6)
			return
	for n in notes:
		if bool(n["read"]):
			continue
		var np: Vector3 = n["pos"]
		if pp.distance_to(np) < 2.4:
			n["read"] = true
			notes_read += 1
			coins += 10
			_ach("lore", 1)
			var nn2 := n["node"] as Node3D
			if is_instance_valid(nn2):
				nn2.queue_free()
			_save()
			_msg(str(n["text"]), 5.0)
			return
	if not gen_on and pp.distance_to(gen_pos) < 3.6:
		if fuses >= FUSE_GOAL:
			gen_on = true
			evac_on = true
			evac_t = EVAC_TIME
			if gen_mat != null:
				gen_mat.albedo_color = Color(0.2, 0.95, 0.45)
				gen_mat.emission = gen_mat.albedo_color
			_net_share()
			_msg("Генератор запущен! Эвакуация %0.f с — бегите к выходу!" % evac_t, 4.0)
		else:
			_msg("Нужно %d предохранителя (сейчас %d)." % [FUSE_GOAL, fuses], 2.2)
		return
	if pp.distance_to(exit_pos) < 3.6:
		if gen_on:
			_cs_begin(true)
		else:
			_msg("Сначала запустите генератор!", 2.2)
		return
	_msg("Рядом нет объектов для взаимодействия.", 1.6)

func _use_emp() -> void:
	if state != GameState.PLAYING and state != GameState.INVENTORY:
		return
	if player == null:
		return
	if inv[2] <= 0:
		_msg("Нет EMP-импульсов!", 1.8)
		return
	inv[2] -= 1
	shake = 0.5
	pin_t = 0.0
	alarm_level = minf(100.0, alarm_level + 15.0)
	var n: int = 0
	for e in enemies:
		if is_instance_valid(e) and player.global_position.distance_to(e.global_position) <= 10.5:
			e.stun(4.5)
			n += 1
	for c in sec_cams:
		var lm := c["mat"] as StandardMaterial3D
		if lm != null:
			lm.albedo_color = Color(0.4, 0.4, 0.45)
			lm.emission = lm.albedo_color
	cam_alarm = 0.0
	_ring_spawn(player.global_position, Color(0.3, 0.6, 1.0), 11.0)
	_save()
	_fill_inv()
	_msg("EMP! Оглушено: %d, камеры обесточены." % n, 2.4)

func _use_slot(i: int) -> void:
	if state != GameState.PLAYING and state != GameState.INVENTORY:
		return
	if i < 0 or i >= inv.size():
		return
	slot = i
	if inv[i] <= 0:
		_msg("Слот «%s» пуст." % SLOT_NAME[i], 1.6)
		_fill_inv()
		return
	if i == 0:
		inv[0] -= 1
		hp = minf(100.0, hp + 28.0)
		stam = minf(100.0, stam + 45.0)
		poison_t = 0.0
		_msg("Шприц: +28 HP, выносливость, яд снят.", 2.0)
	elif i == 1:
		inv[1] -= 1
		hp = minf(100.0, hp + 55.0)
		bleed = false
		slow_t = 0.0
		_msg("Аптечка: +55 HP, кровь остановлена.", 2.2)
	elif i == 2:
		_use_emp()
		return
	elif i == 3:
		inv[3] -= 1
		batt = 100.0
		flash_on = true
		_msg("Батарея заряжена до 100%.", 2.0)
	elif i == 4:
		var lit: bool = false
		if biome == Biome.FOREST and player != null:
			for f in fires:
				var fp: Vector3 = f["pos"]
				if player.global_position.distance_to(fp) < 3.2:
					inv[4] -= 1
					_light_fire(f)
					_msg("Костёр разожжён флэром.", 2.4)
					lit = true
					break
		if not lit:
			inv[4] -= 1
			var pos := Vector3.ZERO
			if player != null:
				pos = player.global_position + (-player.global_transform.basis.z * 5.0)
			_flare(pos)
			_alert(pos, 16.0)
			_ring_spawn(pos, Color(1.0, 0.5, 0.2), 9.0)
			_msg("Флэр брошен! Враги отвлечены.", 2.2)
	_save()
	_fill_inv()

func _flare(pos: Vector3) -> void:
	if level_root == null or not is_instance_valid(level_root):
		return
	var f := Node3D.new()
	f.position = Vector3(pos.x, 0.3, pos.z)
	level_root.add_child(f)
	_orb(f, 0.12, Vector3.ZERO, _mat(Color(1.0, 0.5, 0.15), true))
	_glow(f, Color(1.0, 0.55, 0.2), 3.2, 8.5, Vector3.ZERO)
	var tw := f.create_tween()
	tw.tween_interval(3.5)
	tw.tween_callback(f.queue_free)

func _goal() -> Vector3:
	if gen_on:
		return exit_pos
	if fuses >= FUSE_GOAL:
		return gen_pos
	var best: Vector3 = gen_pos
	var bd: float = 99999.0
	for fn in fuse_nodes:
		if is_instance_valid(fn) and player != null:
			var dd: float = player.global_position.distance_to(fn.global_position)
			if dd < bd:
				bd = dd
				best = fn.global_position
	return best

func _dir(p: Vector3) -> String:
	if player == null:
		return ""
	var dx: float = p.x - player.global_position.x
	var dz: float = p.z - player.global_position.z
	if absf(dx) > absf(dz):
		if dx > 0.0:
			return "ВОСТОК"
		return "ЗАПАД"
	if dz > 0.0:
		return "ЮГ"
	return "СЕВЕР"

func _prompt() -> String:
	if player == null:
		return ""
	var pp: Vector3 = player.global_position
	for fn in fuse_nodes:
		if is_instance_valid(fn) and pp.distance_to(fn.global_position) < 3.4:
			return "[G] Предохранитель"
	if cache_node != null and is_instance_valid(cache_node) and pp.distance_to(cache_pos) < 3.4:
		return "[G] Тайник"
	for mk in masks:
		if is_instance_valid(mk) and pp.distance_to(mk.global_position) < 2.8:
			return "[G] Противогаз"
	for v in vents:
		if bool(v["on"]):
			var vp3: Vector3 = v["pos"]
			if pp.distance_to(vp3) < 2.9:
				return "[G] Перекрыть вентиль"
	for b in breakers:
		var bp: Vector3 = b["pos"]
		if pp.distance_to(bp) < 2.8:
			return "[G] Рубильник света"
	for t in terms:
		var tp: Vector3 = t["pos"]
		if pp.distance_to(tp) < 2.8 and not bool(t["used"]):
			return "[G] Терминал-сканер"
	for b in benches:
		var bp: Vector3 = b["pos"]
		if pp.distance_to(bp) < 3.0:
			return "[G] Верстак (крафт)"
	for tg in tags:
		var tp2: Vector3 = tg["pos"]
		if pp.distance_to(tp2) < 2.4:
			if str(tg["kind"]) == "tag":
				return "[G] Жетон"
			return "[G] Лом"
	for f in fires:
		var fp: Vector3 = f["pos"]
		if pp.distance_to(fp) < 3.2:
			if bool(f["lit"]):
				return "Костёр горит"
			return "[G] Костёр (флэр)"
	for t in traps:
		if bool(t["armed"]):
			var tp3: Vector3 = t["pos"]
			if pp.distance_to(tp3) < 2.2:
				return "[G] Обезвредить капкан"
	for bs in berries:
		if is_instance_valid(bs) and pp.distance_to(bs.global_position) < 2.4:
			return "[G] Собрать ягоды"
	for n in notes:
		if not bool(n["read"]):
			var np: Vector3 = n["pos"]
			if pp.distance_to(np) < 2.4:
				return "[G] Прочитать записку"
	if pp.distance_to(gen_pos) < 3.6:
		return "[G] Генератор"
	if pp.distance_to(exit_pos) < 3.6:
		return "[G] Выход"
	for lp in lockers:
		if pp.distance_to(lp) < 3.8:
			return "[E] Укрытие"
	return ""

func _look(rel: Vector2) -> void:
	if cam == null or player == null:
		return
	player.rotate_y(-rel.x * sens)
	cam.rotation.x = clampf(cam.rotation.x - rel.y * sens, deg_to_rad(-82.0), deg_to_rad(82.0))

func _touch(e: InputEventScreenTouch) -> void:
	if state != GameState.PLAYING:
		return
	if e.pressed:
		if _over_ui(e.position):
			return
		var half: float = vp.x * 0.5
		if e.position.x < half and move_id == -1:
			move_id = e.index
			move_origin = e.position
			if joy != null:
				joy.visible = true
				joy.position = e.position - joy.size * 0.5
			_joy_update(e.position)
		elif e.position.x >= half and look_id == -1:
			look_id = e.index
	else:
		if e.index == move_id:
			move_id = -1
			move_axis = Vector2.ZERO
			if joy != null:
				joy.visible = false
			if joy_knob != null and joy != null:
				joy_knob.position = joy.size * 0.5 - joy_knob.size * 0.5
		if e.index == look_id:
			look_id = -1

func _drag(e: InputEventScreenDrag) -> void:
	if state != GameState.PLAYING:
		return
	if e.index == move_id:
		_joy_update(e.position)
	elif e.index == look_id:
		_look(e.relative)

func _joy_update(pos: Vector2) -> void:
	var off: Vector2 = pos - move_origin
	if off.length() > 72.0:
		off = off.normalized() * 72.0
	move_axis = Vector2(off.x, -off.y) / 72.0
	if joy != null and joy_knob != null:
		joy_knob.position = joy.size * 0.5 + off - joy_knob.size * 0.5

func _over_ui(pos: Vector2) -> bool:
	if act_grid != null and act_grid.visible and act_grid.get_global_rect().has_point(pos):
		return true
	if hotbar != null and hotbar.visible and hotbar.get_global_rect().has_point(pos):
		return true
	return false
func _click_sound() -> void:
	click_t = 0.06

func _btn(caption: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(0, 42)
	b.add_theme_font_size_override("font_size", 15)
	var n := StyleBoxFlat.new()
	n.bg_color = Color(0.11, 0.13, 0.17, 0.94)
	n.border_color = Color(0.32, 0.36, 0.44, 0.9)
	n.set_border_width_all(1)
	n.set_corner_radius_all(6)
	var h := StyleBoxFlat.new()
	h.bg_color = Color(0.19, 0.22, 0.30, 0.98)
	h.border_color = Color(0.95, 0.26, 0.30, 1.0)
	h.set_border_width_all(1)
	h.set_corner_radius_all(6)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("focus", h)
	b.pressed.connect(_click_sound)
	if cb.is_valid():
		b.pressed.connect(cb)
	return b

func _panel(p: PanelContainer, bg: Color, border: Color) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(8)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", s)

func _header() -> void:
	if coins_lbl != null:
		coins_lbl.text = "МОНЕТЫ: %d | РАНГ: %s | ПОБЕД: %d/%d" % [coins, _rank(), wins, runs]
	if daily_lbl != null:
		daily_lbl.text = _daily_text()
	if cont_btn != null:
		cont_btn.disabled = not has_run
		if has_run:
			cont_btn.text = "ПРОДОЛЖИТЬ"
		else:
			cont_btn.text = "ПРОДОЛЖИТЬ (НЕТ)"

func _icon(i: int) -> ImageTexture:
	if icon_cache.has(i):
		return icon_cache[i]
	var s: int = 64
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var bg := Color(0.12, 0.14, 0.19)
	var ac := Color(0.35, 0.85, 0.55)
	if i == 0:
		ac = Color(0.25, 0.88, 0.95)
	elif i == 1:
		ac = Color(0.95, 0.25, 0.3)
	elif i == 2:
		ac = Color(0.35, 0.65, 1.0)
	elif i == 3:
		ac = Color(0.98, 0.78, 0.2)
	else:
		ac = Color(0.98, 0.42, 0.18)
	for y in range(s):
		for x in range(s):
			var border: bool = x < 3 or x >= s - 3 or y < 3 or y >= s - 3
			var glyph: bool = false
			if i == 0:
				glyph = (absf(float(x) - 32.0) < 4.0 and y > 16 and y < 48) or (absf(float(y) - 20.0) < 3.0 and x > 22 and x < 42)
			elif i == 1:
				glyph = (absf(float(x) - 32.0) < 5.0 and y > 18 and y < 46) or (absf(float(y) - 32.0) < 5.0 and x > 18 and x < 46)
			elif i == 2:
				glyph = absf(float(x - 32)) + absf(float(y - 32)) < 16.0
			elif i == 3:
				glyph = x > 20 and x < 44 and y > 22 and y < 48
			else:
				glyph = (float(x - 32) * float(x - 32) + float(y - 32) * float(y - 32)) < 180.0
			if border or glyph:
				img.set_pixel(x, y, ac)
			else:
				img.set_pixel(x, y, bg)
	var t := ImageTexture.create_from_image(img)
	icon_cache[i] = t
	return t

func _build_hud() -> void:
	hud = CanvasLayer.new()
	hud.name = "HUD"
	add_child(hud)
	hud_root = Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hud_root)
	blood_rect = ColorRect.new()
	blood_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blood_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blood_rect.color = Color(0.65, 0.04, 0.06, 0.0)
	hud_root.add_child(blood_rect)
	fear_rect = ColorRect.new()
	fear_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fear_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fear_rect.color = Color(0.05, 0.02, 0.12, 0.0)
	hud_root.add_child(fear_rect)
	gas_rect = ColorRect.new()
	gas_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gas_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gas_rect.color = Color(0.35, 0.85, 0.35, 0.0)
	hud_root.add_child(gas_rect)
	cold_rect = ColorRect.new()
	cold_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cold_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cold_rect.color = Color(0.45, 0.72, 1.0, 0.0)
	hud_root.add_child(cold_rect)
	var top := VBoxContainer.new()
	top.position = Vector2(18, 14)
	top.size = Vector2(480, 160)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(top)
	hp_bar = ProgressBar.new()
	hp_bar.max_value = 100.0
	hp_bar.value = 100.0
	hp_bar.custom_minimum_size = Vector2(260, 18)
	top.add_child(hp_bar)
	stam_bar = ProgressBar.new()
	stam_bar.max_value = 100.0
	stam_bar.value = 100.0
	stam_bar.custom_minimum_size = Vector2(260, 14)
	top.add_child(stam_bar)
	batt_bar = ProgressBar.new()
	batt_bar.max_value = 100.0
	batt_bar.value = 100.0
	batt_bar.custom_minimum_size = Vector2(260, 14)
	top.add_child(batt_bar)
	warm_bar = ProgressBar.new()
	warm_bar.max_value = 100.0
	warm_bar.value = 100.0
	warm_bar.custom_minimum_size = Vector2(260, 14)
	warm_bar.visible = false
	top.add_child(warm_bar)
	info_lbl = Label.new()
	info_lbl.add_theme_font_size_override("font_size", 15)
	top.add_child(info_lbl)
	threat_lbl = Label.new()
	threat_lbl.add_theme_font_size_override("font_size", 14)
	top.add_child(threat_lbl)
	var tr := VBoxContainer.new()
	tr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr.position = Vector2(-360, 14)
	tr.size = Vector2(340, 90)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(tr)
	time_lbl = Label.new()
	time_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_lbl.add_theme_font_size_override("font_size", 16)
	tr.add_child(time_lbl)
	compass_lbl = Label.new()
	compass_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	compass_lbl.add_theme_font_size_override("font_size", 14)
	tr.add_child(compass_lbl)
	status_lbl = Label.new()
	status_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	status_lbl.position = Vector2(-340, 22)
	status_lbl.size = Vector2(680, 60)
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_size_override("font_size", 19)
	status_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	hud_root.add_child(status_lbl)
	hint_lbl = Label.new()
	hint_lbl.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hint_lbl.position = Vector2(20, -108)
	hint_lbl.size = Vector2(780, 32)
	hint_lbl.add_theme_font_size_override("font_size", 13)
	hud_root.add_child(hint_lbl)
	hotbar = HBoxContainer.new()
	hotbar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hotbar.position = Vector2(20, -68)
	hotbar.add_theme_constant_override("separation", 6)
	hud_root.add_child(hotbar)
	hot_btns.clear()
	for i in range(5):
		var b := _btn("%s: %d" % [SLOT_NAME[i], inv[i]], Callable(self, "_use_slot").bind(i))
		b.custom_minimum_size = Vector2(96, 42)
		hotbar.add_child(b)
		hot_btns.append(b)
	joy = Control.new()
	joy.size = Vector2(144, 144)
	joy.visible = false
	joy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(joy)
	var jbg := ColorRect.new()
	jbg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	jbg.color = Color(0.15, 0.18, 0.24, 0.35)
	jbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy.add_child(jbg)
	joy_knob = ColorRect.new()
	joy_knob.size = Vector2(44, 44)
	joy_knob.position = Vector2(50, 50)
	joy_knob.color = Color(0.9, 0.72, 0.25, 0.85)
	joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy.add_child(joy_knob)
	act_grid = GridContainer.new()
	act_grid.columns = 2
	act_grid.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	act_grid.position = Vector2(-276, -245)
	act_grid.add_theme_constant_override("separation", 6)
	hud_root.add_child(act_grid)
	btn_dash = _btn("РЫВОК", Callable(self, "_dash"))
	btn_sprint = _btn("СПРИНТ", Callable(self, "_sprint_toggle"))
	var b_act := _btn("ДЕЙСТВИЕ [G]", Callable(self, "_interact"))
	var b_hide := _btn("УКРЫТИЕ [E]", Callable(self, "_hide_toggle"))
	var b_flash := _btn("ФОНАРЬ [F]", Callable(self, "_flash_toggle"))
	var b_emp := _btn("EMP [Q]", Callable(self, "_use_emp"))
	var b_inv := _btn("ИНВ [I]", Callable(self, "_open_inv"))
	var b_pause := _btn("ПАУЗА", Callable(self, "_pause"))
	for b in [btn_dash, btn_sprint, b_act, b_hide, b_flash, b_emp, b_inv, b_pause]:
		b.custom_minimum_size = Vector2(130, 42)
		act_grid.add_child(b)
	pause_panel = PanelContainer.new()
	pause_panel.visible = false
	pause_panel.size = Vector2(400, 330)
	_panel(pause_panel, Color(0.05, 0.06, 0.09, 0.96), Color(0.85, 0.25, 0.3, 0.9))
	hud_root.add_child(pause_panel)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	pause_panel.add_child(pv)
	var pl := Label.new()
	pl.text = "ПАУЗА"
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pl.add_theme_font_size_override("font_size", 24)
	pv.add_child(pl)
	pv.add_child(_btn("ПРОДОЛЖИТЬ", Callable(self, "_resume")))
	pv.add_child(_btn("ИНВЕНТАРЬ", Callable(self, "_open_inv")))
	pv.add_child(_btn("ПЕРЕЗАПУСТИТЬ", Callable(self, "_start")))
	pv.add_child(_btn("В МЕНЮ", Callable(self, "_to_menu")))
	inv_panel = PanelContainer.new()
	inv_panel.visible = false
	inv_panel.size = Vector2(600, 660)
	_panel(inv_panel, Color(0.05, 0.06, 0.09, 0.95), Color(0.35, 0.65, 0.95, 0.9))
	hud_root.add_child(inv_panel)
	var iv := VBoxContainer.new()
	iv.name = "V"
	iv.add_theme_constant_override("separation", 8)
	inv_panel.add_child(iv)
	end_panel = PanelContainer.new()
	end_panel.visible = false
	end_panel.size = Vector2(580, 340)
	_panel(end_panel, Color(0.05, 0.06, 0.09, 0.97), Color(0.92, 0.72, 0.2, 0.95))
	hud_root.add_child(end_panel)
	var ev := VBoxContainer.new()
	ev.name = "V"
	ev.add_theme_constant_override("separation", 12)
	end_panel.add_child(ev)
	var et := Label.new()
	et.name = "Title"
	et.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	et.add_theme_font_size_override("font_size", 26)
	ev.add_child(et)
	var ei := Label.new()
	ei.name = "Info"
	ei.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ei.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ei.add_theme_font_size_override("font_size", 16)
	ev.add_child(ei)
	ev.add_child(_btn("ИГРАТЬ СНОВА", Callable(self, "_start")))
	ev.add_child(_btn("В МЕНЮ", Callable(self, "_to_menu")))
	cs_panel = PanelContainer.new()
	cs_panel.visible = false
	_panel(cs_panel, Color(0.03, 0.04, 0.07, 0.9), Color(0.92, 0.72, 0.22, 0.9))
	hud_root.add_child(cs_panel)
	var cv := VBoxContainer.new()
	cv.name = "V"
	cv.add_theme_constant_override("separation", 8)
	cs_panel.add_child(cv)
	var ct := Label.new()
	ct.name = "Text"
	ct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ct.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ct.add_theme_font_size_override("font_size", 20)
	cv.add_child(ct)
	var cb := _btn("ПРОПУСТИТЬ [SPACE]", Callable(self, "_cs_end"))
	cb.custom_minimum_size = Vector2(240, 38)
	cv.add_child(cb)

func _sprint_toggle() -> void:
	sprint = not sprint
	if btn_sprint != null:
		if sprint:
			btn_sprint.text = "СПРИНТ: ВКЛ"
		else:
			btn_sprint.text = "СПРИНТ"

func _hud_visible(v: bool) -> void:
	for n in [hp_bar, stam_bar, batt_bar, info_lbl, threat_lbl, time_lbl, compass_lbl, hint_lbl, hotbar, act_grid]:
		if n != null:
			n.visible = v
	if warm_bar != null:
		warm_bar.visible = v and biome == Biome.FOREST
	if hint_lbl != null:
		hint_lbl.visible = v and show_hints
	if compass_lbl != null:
		compass_lbl.visible = v and show_compass

func _hud_tick() -> void:
	if hp_bar != null:
		hp_bar.value = hp
	if stam_bar != null:
		stam_bar.value = stam
	if batt_bar != null:
		batt_bar.value = batt
	if warm_bar != null:
		warm_bar.value = warmth
		warm_bar.visible = biome == Biome.FOREST
	if blood_rect != null:
		blood_rect.color.a = blood * 0.45
	if fear_rect != null:
		fear_rect.color.a = fear * 0.25
	if status_lbl != null:
		status_lbl.visible = status_t > 0.0 and not status_msg.is_empty()
	if btn_dash != null:
		if dash_cd > 0.0:
			btn_dash.text = "РЫВОК %.1f" % dash_cd
		else:
			btn_dash.text = "РЫВОК"
	if info_lbl != null:
		var near: String = _prompt()
		var extra: String = ""
		if mask_t > 0.0:
			extra += " | МАСКА %.0f" % mask_t
		if poison_t > 0.0:
			extra += " | ЯД %.0ф" % poison_t
		if adre_t > 0.0:
			extra += " | АДРЕНАЛИН"
		if biome == Biome.FOREST:
			extra += " | ТЕПЛО %.0f%%" % warmth
		extra += " | ЛОМ %d" % scrap
		var net_txt: String = "ОФЛАЙН"
		if online and multiplayer.has_multiplayer_peer():
			net_txt = "ОНЛАЙН %dмс (%d)" % [ping, online_players]
		var gen_txt: String = "ВЫКЛ"
		if gen_on:
			gen_txt = "ВКЛ"
		info_lbl.text = "%s | Предохр. %d/%d | Ген. %s%s" % [net_txt, fuses, FUSE_GOAL, gen_txt, extra]
		if not near.is_empty():
			info_lbl.text += "  |  " + near
	if threat_lbl != null:
		var amax: float = 0.0
		var nm: float = 999.0
		for e in enemies:
			if is_instance_valid(e):
				amax = maxf(amax, e.alert)
				if player != null:
					nm = minf(nm, player.global_position.distance_to(e.global_position))
		var nt: String = "—"
		if nm < 900.0:
			nt = "%.0f м" % nm
		var at: String = ""
		if cam_alarm > 0.0:
			at = " | КАМЕРА!"
		if dark:
			at += " | СВЕТ ВЫКЛ"
		at += " | ТРЕВОГА %.0f%%" % alarm_level
		threat_lbl.text = "Шум %.0f%% | Тревога %.0f%% | Угроза %s%s" % [noise, amax, nt, at]
	if time_lbl != null:
		var ft: String = ""
		if show_fps:
			ft = " | FPS %.0f" % fps_val
		var ev_t: String = ""
		if evac_on:
			ev_t = " | ЭВАК %.0fс" % evac_t
		time_lbl.text = "Время %.1fс | Монеты %d | Записки %d | %s%s%s" % [run_t, coins, notes_read, _rank(), ev_t, ft]
	if compass_lbl != null and player != null:
		var g: Vector3 = _goal()
		var tag: String = "Цель"
		if scan_t > 0.0:
			tag = "СКАН %.0f" % scan_t
		compass_lbl.text = "%s: %.0f м (%s)" % [tag, player.global_position.distance_to(g), _dir(g)]
	if hint_lbl != null:
		if biome == Biome.BUNKER:
			hint_lbl.text = "G — вентиль/противогаз/рубильник/терминал/верстак/жетон | E — шкаф | F — фонарь | Q — EMP"
		else:
			hint_lbl.text = "G — костёр(флэр)/капкан/ягоды/записка/верстак/жетон | E — куст | F — фонарь | Space — рывок"
	if hotbar != null:
		for i in range(mini(hot_btns.size(), inv.size())):
			var pre: String = ""
			if i == slot:
				pre = "▶ "
			hot_btns[i].text = "%s%s: %d" % [pre, SLOT_NAME[i], inv[i]]

func _fill_inv() -> void:
	if inv_panel == null:
		return
	var v := inv_panel.get_node_or_null("V") as VBoxContainer
	if v == null:
		return
	for c in v.get_children():
		c.queue_free()
	var sk: Dictionary = _skin(sel_char)
	var h := Label.new()
	h.text = "ИНВЕНТАРЬ  |  %s  |  Ранг: %s" % [str(sk["name"]), _rank()]
	h.add_theme_font_size_override("font_size", 18)
	v.add_child(h)
	var s := Label.new()
	s.text = "HP %.0f | Выносл. %.0f | Батарея %.0f%% | Кровь: %s" % [hp, stam, batt, "ДА" if bleed else "нет"]
	s.add_theme_font_size_override("font_size", 13)
	v.add_child(s)
	var x := Label.new()
	var xt: String = "Графика: %s | Записки %d | Жетоны %d | Вентили %d | Лом %d" % [str(_gfx("name", "Средняя")), notes_read, tags_found, valves, scrap]
	if biome == Biome.FOREST:
		xt += " | Тепло %.0f%%" % warmth
	if mask_t > 0.0:
		xt += " | Маска %.0fс" % mask_t
	x.text = xt
	x.add_theme_font_size_override("font_size", 12)
	x.add_theme_color_override("font_color", Color(0.7, 0.82, 0.92))
	v.add_child(x)
	for i in range(SLOT_NAME.size()):
		var card := PanelContainer.new()
		var act: bool = i == slot
		var bg := Color(0.08, 0.1, 0.14, 0.92)
		var bd := Color(0.26, 0.34, 0.45, 0.8)
		if act:
			bg = Color(0.11, 0.14, 0.2, 0.95)
			bd = Color(0.95, 0.75, 0.25, 0.95)
		_panel(card, bg, bd)
		v.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)
		var ic := TextureRect.new()
		ic.texture = _icon(i)
		ic.custom_minimum_size = Vector2(52, 52)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_SCALE
		row.add_child(ic)
		var ib := VBoxContainer.new()
		ib.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(ib)
		var tl := Label.new()
		var pre2: String = ""
		if act:
			pre2 = "▶ "
		tl.text = "%s%d. %s — %d шт." % [pre2, i + 1, SLOT_NAME[i], inv[i]]
		tl.add_theme_font_size_override("font_size", 15)
		ib.add_child(tl)
		var dl := Label.new()
		dl.text = SLOT_DESC[i]
		dl.add_theme_font_size_override("font_size", 12)
		dl.add_theme_color_override("font_color", Color(0.75, 0.82, 0.9))
		ib.add_child(dl)
		var ub := _btn("ИСПОЛЬЗОВАТЬ", Callable(self, "_use_slot").bind(i))
		ub.custom_minimum_size = Vector2(130, 40)
		ub.disabled = inv[i] <= 0
		row.add_child(ub)
	v.add_child(_btn("ЗАКРЫТЬ [I]", Callable(self, "_resume")))

func _layout_panels() -> void:
	if vp.x < 10.0 or vp.y < 10.0:
		return
	if pause_panel != null:
		pause_panel.position = Vector2((vp.x - pause_panel.size.x) * 0.5, (vp.y - pause_panel.size.y) * 0.5)
	if end_panel != null:
		end_panel.position = Vector2((vp.x - end_panel.size.x) * 0.5, (vp.y - end_panel.size.y) * 0.5)
	if inv_panel != null:
		inv_panel.size = Vector2(clampf(vp.x * 0.46, 320.0, 600.0), clampf(vp.y - 48.0, 320.0, 700.0))
		inv_panel.position = Vector2(vp.x - inv_panel.size.x - 20.0, 24.0)
	if cs_panel != null:
		cs_panel.size = Vector2(clampf(vp.x - 200.0, 320.0, 1100.0), 130.0)
		cs_panel.position = Vector2((vp.x - cs_panel.size.x) * 0.5, vp.y - cs_panel.size.y - 96.0)

func _build_menu3d() -> void:
	menu_world = Node3D.new()
	menu_world.name = "Menu3D"
	add_child(menu_world)
	menu_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.06, 0.08, 0.11)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.75)
	env.ambient_light_energy = 0.95
	_tune(env)
	menu_env.environment = env
	menu_world.add_child(menu_env)
	var fm := _tex_mat(Color(0.18, 0.21, 0.26), "metal", 0.55, 0.32)
	_cyl(menu_world, 4.6, 5.0, 0.25, Vector3(1.15, -0.12, 0.0), fm)
	for i in range(6):
		var a: float = float(i) * TAU / 6.0 + 0.3
		var px: float = 1.15 + cos(a) * 3.5
		var pz: float = sin(a) * 3.5 - 1.2
		_box(menu_world, Vector3(0.45, 4.5, 0.45), Vector3(px, 2.1, pz), fm)
		_box(menu_world, Vector3(0.09, 3.4, 0.09), Vector3(1.15 + cos(a) * 3.28, 2.1, sin(a) * 3.28 - 1.2), _mat(Color(0.95, 0.3, 0.28), true))
	menu_light = DirectionalLight3D.new()
	menu_light.rotation_degrees = Vector3(-38.0, 24.0, 0.0)
	menu_light.light_energy = 2.1
	menu_light.shadow_enabled = bool(_gfx("shadow", false))
	menu_world.add_child(menu_light)
	menu_halo = _glow(menu_world, Color(0.95, 0.35, 0.3), 2.2, 6.5, Vector3(1.15, 1.8, 1.4))
	var spot := SpotLight3D.new()
	spot.position = Vector3(1.65, 2.35, 2.35)
	menu_world.add_child(spot)
	spot.look_at_from_position(spot.position, Vector3(1.15, 1.32, 0.0), Vector3.UP)
	spot.spot_range = 9.0
	spot.spot_angle = 44.0
	spot.light_energy = 4.2
	spot.light_color = Color(1.0, 0.95, 0.88)
	spot.shadow_enabled = false
	pv_anchor = Node3D.new()
	pv_anchor.position = Vector3(1.15, 0.0, 0.0)
	menu_world.add_child(pv_anchor)
	menu_cam = Camera3D.new()
	menu_cam.position = Vector3(1.22, 1.48, 2.55)
	menu_cam.fov = 48.0
	menu_world.add_child(menu_cam)

func _rebuild_preview(sk: Dictionary, role: String) -> void:
	if pv_anchor == null:
		return
	pv_role = role
	if pv_rig != null and is_instance_valid(pv_rig):
		pv_rig.queue_free()
	pv_rig = _build_rig(sk, role)
	pv_anchor.add_child(pv_rig)

func _menu_tick(delta: float) -> void:
	if menu_cam != null:
		var tz: float = 2.55
		var ty: float = 1.48
		if pv_close:
			tz = 1.15
			ty = 1.62
		menu_cam.position.x = lerpf(menu_cam.position.x, 1.2 + sin(clock * 0.75) * 0.2, clampf(delta * 5.0, 0.0, 1.0))
		menu_cam.position.y = lerpf(menu_cam.position.y, ty + cos(clock * 0.65) * 0.08, clampf(delta * 5.0, 0.0, 1.0))
		menu_cam.position.z = lerpf(menu_cam.position.z, tz, clampf(delta * 5.0, 0.0, 1.0))
		var ly: float = 1.2
		if pv_close:
			ly = 1.62
		menu_cam.look_at(Vector3(1.15, ly, 0.0), Vector3.UP)
	if menu_halo != null:
		menu_halo.position = Vector3(1.15 + cos(clock * 1.3) * 1.4, 1.6 + sin(clock * 1.8) * 0.35, sin(clock * 1.3) * 1.4)
		menu_halo.light_energy = 2.0 + sin(clock * 2.5) * 0.55
	if pv_anchor != null:
		if not pv_drag and cur_tab == "show":
			pv_yaw += delta * 0.36
		pv_anchor.rotation.y = lerpf(pv_anchor.rotation.y, pv_yaw, clampf(delta * 12.0, 0.0, 1.0))
	if pv_rig != null and is_instance_valid(pv_rig):
		var pose: String = ""
		if pv_role == "guard":
			pose = "scan"
		_anim_rig(pv_rig, clock, 0.0, false, pv_role == "monster", pose, delta)

func _menu_input(event: InputEvent) -> bool:
	if menu_layer == null or not menu_layer.visible:
		return false
	var lo: float = vp.x * 0.22
	var hi: float = vp.x * 0.85
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and mb.position.x > lo and mb.position.x < hi:
				pv_drag = true
				pv_last_x = mb.position.x
			else:
				pv_drag = false
	elif event is InputEventMouseMotion and pv_drag:
		var mm := event as InputEventMouseMotion
		pv_yaw += (mm.position.x - pv_last_x) * 0.012
		pv_last_x = mm.position.x
		return true
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and st.position.x > lo and st.position.x < hi:
			pv_drag = true
			pv_last_x = st.position.x
		else:
			pv_drag = false
	elif event is InputEventScreenDrag and pv_drag:
		var sd := event as InputEventScreenDrag
		pv_yaw += (sd.position.x - pv_last_x) * 0.014
		pv_last_x = sd.position.x
		return true
	return false

func _build_menu_ui() -> void:
	menu_layer = Control.new()
	menu_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	hud_root.add_child(menu_layer)
	left_panel = PanelContainer.new()
	left_panel.position = Vector2(20, 20)
	left_panel.size = Vector2(300, 660)
	_panel(left_panel, Color(0.05, 0.06, 0.08, 0.9), Color(0.28, 0.34, 0.42, 0.8))
	menu_layer.add_child(left_panel)
	var lb := VBoxContainer.new()
	lb.add_theme_constant_override("separation", 6)
	left_panel.add_child(lb)
	var t := Label.new()
	t.text = "DARK SIGNAL"
	t.add_theme_font_size_override("font_size", 28)
	t.add_theme_color_override("font_color", Color(0.92, 0.18, 0.22))
	lb.add_child(t)
	var ver := Label.new()
	ver.text = "v" + VERSION + " • студия DARK SIGNAL"
	ver.add_theme_font_size_override("font_size", 11)
	lb.add_child(ver)
	coins_lbl = Label.new()
	coins_lbl.add_theme_font_size_override("font_size", 14)
	coins_lbl.add_theme_color_override("font_color", Color(0.98, 0.78, 0.22))
	lb.add_child(coins_lbl)
	daily_lbl = Label.new()
	daily_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	daily_lbl.add_theme_font_size_override("font_size", 12)
	daily_lbl.add_theme_color_override("font_color", Color(0.55, 0.88, 0.65))
	lb.add_child(daily_lbl)
	lb.add_child(_btn("СМЕНИТЬ МОДЕЛЬ", Callable(self, "_cycle_preview")))
	lb.add_child(_btn("КРУПНЫЙ ПЛАН", Callable(self, "_toggle_close")))
	lb.add_child(_btn("ИГРАТЬ", Callable(self, "_open_tab").bind("play")))
	cont_btn = _btn("ПРОДОЛЖИТЬ", Callable(self, "_continue"))
	lb.add_child(cont_btn)
	lb.add_child(_btn("МАГАЗИН", Callable(self, "_open_tab").bind("shop")))
	lb.add_child(_btn("НОВОСТИ", Callable(self, "_open_tab").bind("news")))
	lb.add_child(_btn("ДОСТИЖЕНИЯ", Callable(self, "_open_tab").bind("ach")))
	lb.add_child(_btn("ОНЛАЙН", Callable(self, "_open_tab").bind("net")))
	lb.add_child(_btn("НАСТРОЙКИ", Callable(self, "_open_tab").bind("set")))
	lb.add_child(_btn("ВЫХОД", Callable(self, "_quit")))
	right_card = PanelContainer.new()
	right_card.position = Vector2(820, 20)
	right_card.size = Vector2(440, 660)
	right_card.visible = false
	_panel(right_card, Color(0.05, 0.06, 0.09, 0.95), Color(0.36, 0.44, 0.56, 0.92))
	menu_layer.add_child(right_card)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 10)
	right_card.add_child(rv)
	var hr := HBoxContainer.new()
	rv.add_child(hr)
	tab_title = Label.new()
	tab_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_title.add_theme_font_size_override("font_size", 20)
	hr.add_child(tab_title)
	var cl := _btn("X", Callable(self, "_close_tab"))
	cl.custom_minimum_size = Vector2(46, 42)
	hr.add_child(cl)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(sc)
	tab_list = VBoxContainer.new()
	tab_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_list.add_theme_constant_override("separation", 10)
	sc.add_child(tab_list)
	_layout_menu()

func _layout_menu() -> void:
	if menu_layer == null or right_card == null:
		return
	if vp.x < 10.0 or vp.y < 10.0:
		return
	var w: float = clampf(vp.x * 0.34, 340.0, 460.0)
	var h: float = clampf(vp.y - 40.0, 360.0, 720.0)
	right_card.size = Vector2(w, h)
	right_card.position.y = 20.0
	if right_card.visible:
		right_card.position.x = vp.x - w - 20.0
	if left_panel != null:
		left_panel.size.y = clampf(vp.y - 40.0, 360.0, 720.0)

func _cycle_preview() -> void:
	if pv_role == "char":
		_rebuild_preview(_skin(sel_guard), "guard")
	elif pv_role == "guard":
		_rebuild_preview(_skin(sel_monster), "monster")
	else:
		_rebuild_preview(_skin(sel_char), "char")

func _toggle_close() -> void:
	pv_close = not pv_close

func _continue() -> void:
	if has_run:
		biome = clampi(saved_biome, 0, 1)
		difficulty = clampi(saved_diff, 0, 2)
		_start()

func _quit() -> void:
	_net_close()
	_save()
	get_tree().quit()

func _open_tab(name: String) -> void:
	cur_tab = name
	_layout_menu()
	if right_card != null:
		right_card.visible = true
		right_card.modulate = Color(1, 1, 1, 1)
	_fill_tab()

func _close_tab() -> void:
	cur_tab = "show"
	if right_card != null:
		right_card.visible = false
	_rebuild_preview(_skin(sel_char), "char")

func _fill_tab() -> void:
	if tab_list == null or tab_title == null:
		return
	for c in tab_list.get_children():
		c.queue_free()
	if cur_tab == "play":
		tab_title.text = "ВЫБОР ВЫЛАЗКИ"
		_tab_play()
	elif cur_tab == "shop":
		tab_title.text = "МАГАЗИН"
		_tab_shop()
	elif cur_tab == "news":
		tab_title.text = "НОВОСТИ"
		_tab_news()
	elif cur_tab == "ach":
		tab_title.text = "ДОСТИЖЕНИЯ"
		_tab_ach()
	elif cur_tab == "net":
		tab_title.text = "ОНЛАЙН (ENET)"
		_tab_net()
	elif cur_tab == "set":
		tab_title.text = "НАСТРОЙКИ"
		_tab_set()

func _tab_play() -> void:
	var l := Label.new()
	l.text = "1. ЛОКАЦИЯ:"
	l.add_theme_font_size_override("font_size", 16)
	tab_list.add_child(l)
	var p1: String = ""
	if biome == Biome.BUNKER:
		p1 = "✓ "
	var p2s: String = ""
	if biome == Biome.FOREST:
		p2s = "✓ "
	tab_list.add_child(_btn(p1 + "БУНКЕР 15x15: газ, камеры, охрана", Callable(self, "_set_biome").bind(0)))
	tab_list.add_child(_btn(p2s + "ЛЕС 21x21: холод, снегопад, монстр", Callable(self, "_set_biome").bind(1)))
	var hint := Label.new()
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 12)
	if biome == Biome.BUNKER:
		hint.text = "Настоящий бункер: комнаты, трубы, щитовые, знаки опасности, противогазы на стойках, записки, верстаки и жетоны. Охранников 1–2: увидел — сразу погоня и захват."
	else:
		hint.text = "Большой лес: снегопад и туман волнами, костры (розжиг флэром), капканы, ягоды, записки, жетоны и верстак. Монстр идёт по запаху крови."
	tab_list.add_child(hint)
	var l2 := Label.new()
	l2.text = "2. СЛОЖНОСТЬ:"
	l2.add_theme_font_size_override("font_size", 16)
	tab_list.add_child(l2)
	for d in [Difficulty.EASY, Difficulty.NORMAL, Difficulty.HARD]:
		var cfg: Dictionary = DIFF[d]
		var pre: String = ""
		if difficulty == d:
			pre = "✓ "
		tab_list.add_child(_btn("%s%s (урон x%.2f)" % [pre, str(cfg["name"]), float(cfg["dmg"])], Callable(self, "_set_diff").bind(d)))
	var go := _btn("ЗАПУСТИТЬ ВЫЛАЗКУ", Callable(self, "_start"))
	go.custom_minimum_size = Vector2(0, 50)
	tab_list.add_child(go)

func _set_biome(b: int) -> void:
	biome = clampi(b, 0, 1)
	if biome == Biome.BUNKER:
		_rebuild_preview(_skin(sel_guard), "guard")
	else:
		_rebuild_preview(_skin(sel_monster), "monster")
	_fill_tab()

func _set_diff(d: int) -> void:
	difficulty = clampi(d, 0, 2)
	_fill_tab()

func _tab_news() -> void:
	for item in NEWS_ITEMS:
		var card := PanelContainer.new()
		_panel(card, Color(0.08, 0.10, 0.14, 0.94), Color(0.32, 0.62, 0.92, 0.8))
		tab_list.add_child(card)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 4)
		card.add_child(box)
		var dl := Label.new()
		dl.text = str(item.get("date", ""))
		dl.add_theme_font_size_override("font_size", 12)
		dl.add_theme_color_override("font_color", Color(0.98, 0.78, 0.25))
		box.add_child(dl)
		var tl := Label.new()
		tl.text = str(item.get("title", ""))
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.add_theme_font_size_override("font_size", 16)
		box.add_child(tl)
		var bl := Label.new()
		bl.text = str(item.get("body", ""))
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.add_theme_font_size_override("font_size", 13)
		bl.add_theme_color_override("font_color", Color(0.78, 0.84, 0.90))
		box.add_child(bl)

func _tab_shop() -> void:
	var fr := HBoxContainer.new()
	tab_list.add_child(fr)
	for pair in [["char", "ЛЮДИ"], ["guard", "ОХРАНА"], ["monster", "МОНСТРЫ"]]:
		var pre: String = ""
		if shop_filter == str(pair[0]):
			pre = "✓ "
		var b := _btn(pre + str(pair[1]), Callable(self, "_set_filter").bind(str(pair[0])))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fr.add_child(b)
	var up := PanelContainer.new()
	_panel(up, Color(0.08, 0.1, 0.13, 0.9), Color(0.3, 0.45, 0.55, 0.7))
	tab_list.add_child(up)
	var ub := VBoxContainer.new()
	up.add_child(ub)
	var ul := Label.new()
	ul.text = "УЛУЧШЕНИЯ (40): Фонарь %d | Батарея %d | Скрытность %d" % [int(upgrades.get("flash", 1)), int(upgrades.get("battery", 1)), int(upgrades.get("stealth", 1))]
	ul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ub.add_child(ul)
	var ur := HBoxContainer.new()
	ub.add_child(ur)
	for kp in [["flash", "+Фонарь"], ["battery", "+Батарея"], ["stealth", "+Тихо"]]:
		var b2 := _btn(str(kp[1]), Callable(self, "_buy_upg").bind(str(kp[0])))
		b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ur.add_child(b2)
	var ny := Label.new()
	ny.text = "НОВОГОДНЯЯ КОЛЛЕКЦИЯ + ПОДАРКИ СТУДИИ (бесплатные уже у вас):"
	ny.add_theme_font_size_override("font_size", 13)
	ny.add_theme_color_override("font_color", Color(0.6, 0.9, 1.0))
	tab_list.add_child(ny)
	for sk in SKINS:
		if str(sk["cat"]) != shop_filter:
			continue
		var id: String = str(sk["id"])
		var rar: int = int(sk["rar"])
		var rc: Color = RARITY_COLOR.get(rar, Color.WHITE)
		var have: bool = owned.has(id)
		var chosen: bool = _sel_for(shop_filter) == id
		var card := PanelContainer.new()
		_panel(card, Color(0.07, 0.08, 0.11, 0.95), rc)
		tab_list.add_child(card)
		var cb := VBoxContainer.new()
		card.add_child(cb)
		var tl := HBoxContainer.new()
		cb.add_child(tl)
		var nl := Label.new()
		nl.text = str(sk["name"])
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.add_theme_font_size_override("font_size", 17)
		tl.add_child(nl)
		var rl := Label.new()
		rl.text = "[%s]" % str(RARITY_NAME.get(rar, "Обычный"))
		rl.add_theme_color_override("font_color", rc)
		tl.add_child(rl)
		var dl := Label.new()
		dl.text = str(sk["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_size_override("font_size", 12)
		cb.add_child(dl)
		if have:
			var sb := _btn("ВЫБРАНО" if chosen else "ВЫБРАТЬ", Callable(self, "_pick_skin").bind(sk, shop_filter))
			sb.disabled = chosen
			cb.add_child(sb)
		else:
			var price: int = int(sk["price"])
			var bb := _btn("КУПИТЬ (%d)" % price, Callable(self, "_buy_skin").bind(sk, shop_filter))
			bb.disabled = coins < price
			cb.add_child(bb)

func _set_filter(f: String) -> void:
	shop_filter = f
	if f == "guard":
		_rebuild_preview(_skin(sel_guard), "guard")
	elif f == "monster":
		_rebuild_preview(_skin(sel_monster), "monster")
	else:
		_rebuild_preview(_skin(sel_char), "char")
	_fill_tab()

func _buy_upg(k: String) -> void:
	if not upgrades.has(k):
		return
	if coins >= 40 and int(upgrades[k]) < 5:
		coins -= 40
		upgrades[k] = int(upgrades[k]) + 1
		_save()
		_header()
		_fill_tab()

func _sel_for(role: String) -> String:
	if role == "guard":
		return sel_guard
	if role == "monster":
		return sel_monster
	return sel_char

func _set_sel(role: String, id: String) -> void:
	if role == "guard":
		sel_guard = id
	elif role == "monster":
		sel_monster = id
	else:
		sel_char = id

func _buy_skin(sk: Dictionary, role: String) -> void:
	var id: String = str(sk["id"])
	var price: int = int(sk["price"])
	if coins < price or owned.has(id):
		return
	coins -= price
	owned.append(id)
	_set_sel(role, id)
	_ach("shop", 1)
	_save()
	_rebuild_preview(sk, role)
	_header()
	_fill_tab()

func _pick_skin(sk: Dictionary, role: String) -> void:
	_set_sel(role, str(sk["id"]))
	_save()
	_rebuild_preview(sk, role)
	_fill_tab()

func _tab_ach() -> void:
	for a in ACH:
		var id: String = str(a["id"])
		var pr: int = int(ach_prog.get(id, 0))
		var tg: int = int(a["target"])
		var done: bool = pr >= tg
		var card := PanelContainer.new()
		var bd := Color(0.3, 0.34, 0.4)
		if done:
			bd = Color(0.98, 0.76, 0.2)
		_panel(card, Color(0.07, 0.08, 0.11, 0.94), bd)
		tab_list.add_child(card)
		var vb := VBoxContainer.new()
		card.add_child(vb)
		var tl := Label.new()
		tl.text = "%s (%d/%d) +%d" % [str(a["title"]), mini(pr, tg), tg, int(a["reward"])]
		tl.add_theme_font_size_override("font_size", 16)
		vb.add_child(tl)
		var dl := Label.new()
		dl.text = str(a["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_size_override("font_size", 13)
		vb.add_child(dl)

func _tab_net() -> void:
	var card := PanelContainer.new()
	var live: bool = online and multiplayer.has_multiplayer_peer()
	var bd := Color(0.55, 0.58, 0.65, 0.7)
	if live:
		bd = Color(0.28, 0.85, 0.58, 0.85)
	_panel(card, Color(0.08, 0.11, 0.16, 0.94), bd)
	tab_list.add_child(card)
	var vb := VBoxContainer.new()
	card.add_child(vb)
	var sl := Label.new()
	sl.text = "СТАТУС: %s" % online_status
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(sl)
	var il := Label.new()
	il.text = "Порт %d | Игроков %d/4 | Пинг %d мс" % [PORT, online_players, ping]
	il.add_theme_font_size_override("font_size", 13)
	vb.add_child(il)
	var ip := LineEdit.new()
	ip.text = online_ip
	ip.placeholder_text = "IP хоста"
	ip.custom_minimum_size = Vector2(0, 40)
	ip.text_changed.connect(Callable(self, "_ip_changed"))
	tab_list.add_child(ip)
	tab_list.add_child(_btn("СОЗДАТЬ СЕРВЕР", Callable(self, "_host")))
	tab_list.add_child(_btn("ПОДКЛЮЧИТЬСЯ", Callable(self, "_join")))
	if live:
		tab_list.add_child(_btn("ОТКЛЮЧИТЬСЯ", Callable(self, "_net_off")))
	var go := _btn("ЗАПУСТИТЬ ВЫЛАЗКУ", Callable(self, "_start"))
	go.custom_minimum_size = Vector2(0, 48)
	tab_list.add_child(go)

func _ip_changed(t: String) -> void:
	online_ip = t

func _tab_set() -> void:
	var card := PanelContainer.new()
	_panel(card, Color(0.09, 0.12, 0.17, 0.95), Color(0.35, 0.85, 0.95, 0.9))
	tab_list.add_child(card)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	card.add_child(vb)
	var tl := Label.new()
	tl.text = "ГРАФИКА"
	tl.add_theme_font_size_override("font_size", 17)
	tl.add_theme_color_override("font_color", Color(0.4, 0.92, 1.0))
	vb.add_child(tl)
	vb.add_child(_btn("КАЧЕСТВО: %s" % str(_gfx("name", "Средняя")).to_upper(), Callable(self, "_cycle_gfx")))
	var il := Label.new()
	il.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	il.add_theme_font_size_override("font_size", 12)
	il.text = "Тени %s | Свечение %s | Туман %s | Свет %d | Текстуры %dpx | Реквизит %d | Масштаб %.2f" % [
		"ДА" if bool(_gfx("shadow", false)) else "НЕТ",
		"ДА" if bool(_gfx("glow", true)) else "НЕТ",
		"ДА" if bool(_gfx("fog", true)) else "НЕТ",
		int(_gfx("lights", 9)), int(_gfx("tex", 96)), int(_gfx("props", 14)), float(_gfx("scale", 1.0))
	]
	vb.add_child(il)
	tab_list.add_child(_btn("ЧУВСТВИТЕЛЬНОСТЬ: %.4f" % sens, Callable(self, "_t_sens")))
	tab_list.add_child(_btn("FOV: %.0f" % fov, Callable(self, "_t_fov")))
	tab_list.add_child(_btn("ТРЯСКА: %s" % ("ВКЛ" if shake_on else "ВЫКЛ"), Callable(self, "_t_shake")))
	tab_list.add_child(_btn("КОМПАС: %s" % ("ВКЛ" if show_compass else "ВЫКЛ"), Callable(self, "_t_compass")))
	tab_list.add_child(_btn("ПОДСКАЗКИ: %s" % ("ВКЛ" if show_hints else "ВЫКЛ"), Callable(self, "_t_hints")))
	tab_list.add_child(_btn("FPS-МЕТР: %s" % ("ВКЛ" if show_fps else "ВЫКЛ"), Callable(self, "_t_fps")))
	tab_list.add_child(_btn("МУЗЫКА: %s" % ("ВКЛ" if music_on else "ВЫКЛ"), Callable(self, "_t_music")))
	tab_list.add_child(_btn("ЗВУКИ: %s" % ("ВКЛ" if sfx_on else "ВЫКЛ"), Callable(self, "_t_sfx")))
	var cl := Label.new()
	cl.text = "ТЕСТ КАТ-СЦЕН (без наград):"
	tab_list.add_child(cl)
	tab_list.add_child(_btn("ПОБЕДА (16 с)", Callable(self, "_cs_test_run").bind(true)))
	tab_list.add_child(_btn("ПОРАЖЕНИЕ (12 с)", Callable(self, "_cs_test_run").bind(false)))

func _t_sens() -> void:
	if sens >= 0.004:
		sens = 0.0018
	else:
		sens += 0.0006
	_save()
	_fill_tab()

func _t_fov() -> void:
	if fov >= 88.0:
		fov = 68.0
	else:
		fov += 6.0
	if cam != null and is_instance_valid(cam):
		cam.fov = fov
	_save()
	_fill_tab()

func _t_shake() -> void:
	shake_on = not shake_on
	_save()
	_fill_tab()

func _t_compass() -> void:
	show_compass = not show_compass
	_save()
	_fill_tab()

func _t_hints() -> void:
	show_hints = not show_hints
	_save()
	_fill_tab()

func _t_fps() -> void:
	show_fps = not show_fps
	_save()
	_fill_tab()

func _t_music() -> void:
	music_on = not music_on
	_save()
	_fill_tab()

func _t_sfx() -> void:
	sfx_on = not sfx_on
	_save()
	_fill_tab()

func _cs_test_run(won: bool) -> void:
	cs_test = true
	_cs_begin(won)

func _cs_sub(text: String) -> void:
	if cs_panel == null:
		return
	var l := cs_panel.get_node_or_null("V/Text") as Label
	if l != null:
		l.text = text

func _cs_title_show(text: String, col: Color) -> void:
	if cs_title == null:
		return
	cs_title.text = text
	cs_title.add_theme_color_override("font_color", col)
	cs_title.size = Vector2(820, 80)
	cs_title.position = Vector2(-410, vp.y * 0.3)
	cs_title.visible = true

func _cs_begin(won: bool) -> void:
	state = GameState.CUTSCENE
	cs_won = won
	cs_t = 0.0
	cs_phase = 0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_hud_visible(false)
	if level_root != null and is_instance_valid(level_root):
		level_root.visible = false
	if menu_layer != null:
		menu_layer.visible = false
	if menu_world != null:
		menu_world.visible = false
	if cs_world != null and is_instance_valid(cs_world):
		cs_world.queue_free()
	cs_world = Node3D.new()
	add_child(cs_world)
	var we := WorldEnvironment.new()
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
		env.fog_light_color = Color(0.3, 0.07, 0.08)
		env.fog_density = 0.024
	_tune(env)
	cs_env = env
	we.environment = env
	cs_world.add_child(we)
	cs_key = DirectionalLight3D.new()
	cs_key.rotation_degrees = Vector3(-42.0, 32.0, 0.0)
	if won:
		cs_key.light_energy = 3.0
		cs_key.light_color = Color(1.0, 0.97, 0.88)
	else:
		cs_key.light_energy = 1.4
		cs_key.light_color = Color(1.0, 0.62, 0.55)
	cs_key.shadow_enabled = bool(_gfx("shadow", false))
	cs_world.add_child(cs_key)
	_glow(cs_world, Color(0.35, 0.75, 1.0) if won else Color(1.0, 0.15, 0.2), 2.6, 10.0, Vector3(-2.6, 2.2, 1.8))
	_box(cs_world, Vector3(18.0, 0.4, 18.0), Vector3(0.0, -0.2, -1.0), _tex_mat(Color(0.30, 0.34, 0.40), "metal", 0.3, 0.65))
	var wm := _tex_mat(Color(0.36, 0.42, 0.52), "metal", 0.45, 0.5, Color(0.95, 0.66, 0.22))
	for s in [-1.0, 1.0]:
		_box(cs_world, Vector3(0.5, 4.6, 14.0), Vector3(s * 5.4, 2.3, -1.0), wm)
		for k in range(5):
			var sc := Color(1.0, 0.25, 0.25)
			if won:
				sc = Color(0.35, 0.9, 0.75)
			_box(cs_world, Vector3(0.08, 0.1, 1.6), Vector3(s * 5.12, 2.6, -5.0 + float(k) * 2.4), _mat(sc, true))
	var fm := _tex_mat(Color(0.42, 0.48, 0.58), "metal", 0.35, 0.7, Color(0.98, 0.72, 0.2))
	for s in [-1.0, 1.0]:
		_box(cs_world, Vector3(0.6, 4.0, 0.7), Vector3(s * 1.65, 2.0, -4.6), fm)
	_box(cs_world, Vector3(3.9, 0.6, 0.7), Vector3(0.0, 4.2, -4.6), fm)
	cs_door = _box(cs_world, Vector3(2.7, 3.8, 0.24), Vector3(0.0, 1.9, -4.6), _tex_mat(Color(0.5, 0.56, 0.66), "metal", 0.3, 0.75, Color(0.98, 0.72, 0.2)))
	cs_beam = SpotLight3D.new()
	cs_beam.position = Vector3(0.0, 2.4, -6.4)
	cs_beam.rotation_degrees = Vector3(-8.0, 0.0, 0.0)
	cs_beam.spot_range = 16.0
	cs_beam.spot_angle = 62.0
	cs_beam.shadow_enabled = false
	if won:
		cs_beam.light_color = Color(0.85, 1.0, 0.85)
		cs_beam.light_energy = 0.0
	else:
		cs_beam.light_color = Color(1.0, 0.2, 0.2)
		cs_beam.light_energy = 2.0
	cs_world.add_child(cs_beam)
	_glow(cs_world, Color(0.75, 1.0, 0.8) if won else Color(0.9, 0.15, 0.15), 4.0, 10.0, Vector3(0.0, 2.2, -6.0))
	var prop := Node3D.new()
	prop.position = Vector3(0.0, 0.0, -1.6)
	cs_world.add_child(prop)
	_box(prop, Vector3(1.6, 1.25, 0.95), Vector3(0.0, 0.62, 0.0), _tex_mat(Color(0.32, 0.38, 0.48), "metal", 0.35, 0.7))
	cs_lamp = _mat(Color(0.98, 0.6, 0.2) if won else Color(0.98, 0.22, 0.25), true)
	_orb(prop, 0.12, Vector3(-0.62, 1.36, 0.0), cs_lamp)
	_glow(prop, Color(0.95, 0.95, 1.0), 2.4, 6.5, Vector3(0.0, 2.0, 0.7))
	cs_lever = Node3D.new()
	cs_lever.position = Vector3(0.5, 1.26, 0.0)
	prop.add_child(cs_lever)
	_caps(cs_lever, 0.05, 0.62, Vector3(0.0, 0.31, 0.0), _tex_mat(Color(0.7, 0.74, 0.8), "metal", 0.25, 0.9))
	_orb(cs_lever, 0.1, Vector3(0.0, 0.64, 0.0), _mat(Color(0.98, 0.3, 0.25), true))
	cs_actor = _build_rig(_skin(sel_char), "char")
	if won:
		cs_actor.position = Vector3(-2.4, 0.0, 1.9)
		cs_actor.rotation.y = deg_to_rad(160.0)
	else:
		cs_actor.position = Vector3(-0.4, 0.0, 0.6)
		cs_actor.rotation.y = deg_to_rad(20.0)
	cs_world.add_child(cs_actor)
	cs_monster = null
	cs_alarm = null
	if not won:
		cs_monster = _build_rig(_skin(sel_monster), "monster")
		cs_monster.position = Vector3(3.2, 0.0, -4.2)
		cs_monster.rotation.y = deg_to_rad(-140.0)
		cs_world.add_child(cs_monster)
		cs_alarm = _glow(cs_world, Color(1.0, 0.12, 0.14), 4.0, 14.0, Vector3(0.0, 3.4, 0.0))
	cs_cam = Camera3D.new()
	if won:
		cs_cam.position = Vector3(3.4, 2.2, 4.6)
	else:
		cs_cam.position = Vector3(2.2, 1.7, 3.6)
	cs_cam.fov = 42.0
	cs_world.add_child(cs_cam)
	cs_cam.look_at(Vector3(-0.4, 1.2, -1.2), Vector3.UP)
	cs_cam.make_current()
	if cs_bar_a == null:
		cs_bar_a = ColorRect.new()
		cs_bar_a.color = Color(0, 0, 0, 1)
		cs_bar_a.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cs_bar_a.set_anchors_preset(Control.PRESET_TOP_WIDE)
		hud_root.add_child(cs_bar_a)
	if cs_bar_b == null:
		cs_bar_b = ColorRect.new()
		cs_bar_b.color = Color(0, 0, 0, 1)
		cs_bar_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cs_bar_b.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		hud_root.add_child(cs_bar_b)
	cs_bar_a.visible = true
	cs_bar_b.visible = true
	cs_bar_a.size = Vector2(vp.x, 72.0)
	cs_bar_b.size = Vector2(vp.x, 72.0)
	cs_bar_b.position = Vector2(0, -72.0)
	if cs_title == null:
		cs_title = Label.new()
		cs_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cs_title.add_theme_font_size_override("font_size", 46)
		cs_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cs_title.set_anchors_preset(Control.PRESET_CENTER_TOP)
		hud_root.add_child(cs_title)
	cs_title.visible = false
	_layout_panels()
	if cs_panel != null:
		cs_panel.visible = true
	if won:
		_cs_sub("Сектор обесточен. Оперативник выходит к пульту шлюза…")
	else:
		_cs_sub("Тревога. Сигнал тонет в помехах…")

func _cs_tick(delta: float) -> void:
	cs_t += delta
	var t: float = cs_t
	if cs_bar_a != null:
		cs_bar_a.size.x = vp.x
	if cs_bar_b != null:
		cs_bar_b.size.x = vp.x
	if cs_actor == null or not is_instance_valid(cs_actor):
		if t >= 1.0:
			_cs_end()
		return
	if cs_won:
		_cs_win(delta, t)
	else:
		_cs_lose(delta, t)

func _cs_win(delta: float, t: float) -> void:
	var chest := cs_actor.get_node_or_null("Pelvis/Torso/Chest") as Node3D
	var ra: Node3D = null
	var la: Node3D = null
	if chest != null:
		ra = chest.get_node_or_null("RightArm") as Node3D
		la = chest.get_node_or_null("LeftArm") as Node3D
	var a := Vector3(-2.4, 0.0, 1.9)
	var b := Vector3(0.2, 0.0, -0.5)
	var c := Vector3(0.0, 0.0, -3.6)
	var d := Vector3(0.0, 0.0, -5.6)
	var pos: Vector3 = a
	var spd: float = 0.0
	if t < 2.2:
		pos = a
	elif t < 5.0:
		pos = a.lerp(b, smoothstep(0.0, 1.0, (t - 2.2) / 2.8))
		spd = 2.2
	elif t < 9.6:
		pos = b
	elif t < 12.6:
		pos = b.lerp(c, smoothstep(0.0, 1.0, (t - 9.6) / 3.0))
		spd = 2.0
	else:
		pos = c.lerp(d, smoothstep(0.0, 1.0, (t - 12.6) / 3.4))
		spd = 1.6
	cs_actor.position = pos
	var ft := Vector3(0.0, 0.0, -1.6)
	if t >= 9.6:
		ft = Vector3(0.0, 0.0, -8.0)
	var fd: Vector3 = ft - cs_actor.position
	fd.y = 0.0
	if fd.length() > 0.05:
		cs_actor.rotation.y = lerp_angle(cs_actor.rotation.y, atan2(-fd.x, -fd.z), clampf(delta * 5.0, 0.0, 1.0))
	_anim_rig(cs_actor, t * 2.4, spd, false, false, "idle", delta)
	if t >= 5.0 and t < 9.6:
		var reach: float = smoothstep(0.0, 1.0, clampf((t - 5.0) / 1.2, 0.0, 1.0))
		if ra != null:
			ra.rotation.x = lerp_angle(ra.rotation.x, -1.45 * reach, clampf(delta * 8.0, 0.0, 1.0))
		if la != null:
			la.rotation.x = lerp_angle(la.rotation.x, -1.1 * reach, clampf(delta * 8.0, 0.0, 1.0))
	if t >= 6.4 and cs_lever != null:
		cs_lever.rotation.x = lerpf(0.0, -0.95, smoothstep(0.0, 1.0, clampf((t - 6.4) / 0.8, 0.0, 1.0)))
	if t >= 6.8 and cs_lamp != null:
		cs_lamp.albedo_color = Color(0.2, 0.98, 0.5)
		cs_lamp.emission = cs_lamp.albedo_color
	if cs_door != null:
		cs_door.position.y = lerpf(1.9, 5.9, smoothstep(0.0, 1.0, clampf((t - 7.2) / 2.4, 0.0, 1.0)))
	if cs_beam != null:
		cs_beam.light_energy = lerpf(0.0, 9.0, smoothstep(0.0, 1.0, clampf((t - 7.2) / 2.4, 0.0, 1.0)))
	if cs_env != null:
		cs_env.ambient_light_energy = lerpf(1.7, 2.3, clampf((t - 7.2) / 3.0, 0.0, 1.0))
	if cs_cam != null:
		var cp := Vector3(3.4, 2.2, 4.6)
		var lp := Vector3(-0.6, 1.2, -0.6)
		if t < 2.2:
			cp = Vector3(3.4, 2.2, 4.6).lerp(Vector3(2.4, 1.8, 3.2), smoothstep(0.0, 1.0, t / 2.2))
		elif t < 5.0:
			cp = Vector3(2.4, 1.8, 3.2).lerp(Vector3(1.6, 1.5, 1.4), smoothstep(0.0, 1.0, (t - 2.2) / 2.8))
			lp = Vector3(0.0, 1.2, -1.0)
		elif t < 9.6:
			cp = Vector3(1.6, 1.5, 1.4).lerp(Vector3(1.2, 1.6, -0.2), smoothstep(0.0, 1.0, (t - 5.0) / 4.6))
			lp = Vector3(0.4, 1.4, -1.6)
		elif t < 12.6:
			cp = Vector3(2.2, 1.7, 0.6).lerp(Vector3(1.6, 1.8, -1.6), smoothstep(0.0, 1.0, (t - 9.6) / 3.0))
			lp = cs_actor.position + Vector3(0.0, 1.3, -1.0)
		else:
			cp = Vector3(1.6, 1.8, -1.6).lerp(Vector3(0.0, 3.6, 2.6), smoothstep(0.0, 1.0, (t - 12.6) / 3.4))
			lp = Vector3(0.0, 2.0, -4.6)
		cs_cam.position = cp
		cs_cam.look_at(lp, Vector3.UP)
	if t >= 13.2 and cs_phase < 5:
		cs_phase = 5
		_cs_title_show("ЭВАКУАЦИЯ ПОДТВЕРЖДЕНА", Color(0.4, 1.0, 0.6))
		_cs_sub("DARK SIGNAL уходит в эфир.")
	elif t >= 10.0 and cs_phase < 4:
		cs_phase = 4
		_cs_sub("Шаг в свет. Позади — только эхо помех.")
	elif t >= 7.6 and cs_phase < 3:
		cs_phase = 3
		_cs_sub("Шлюз открыт. Свет хлынул в тёмный сектор.")
	elif t >= 6.6 and cs_phase < 2:
		cs_phase = 2
		_cs_sub("Рычаг поддался — питание пошло по шине!")
	elif t >= 2.4 and cs_phase < 1:
		cs_phase = 1
		_cs_sub("Оперативник подходит к пульту шлюза…")
	if t >= 16.0:
		_cs_end()

func _cs_lose(delta: float, t: float) -> void:
	var pelvis := cs_actor.get_node_or_null("Pelvis") as Node3D
	var torso := cs_actor.get_node_or_null("Pelvis/Torso") as Node3D
	var chest := cs_actor.get_node_or_null("Pelvis/Torso/Chest") as Node3D
	var hn := cs_actor.get_node_or_null("Pelvis/Torso/Chest/Neck/Head") as Node3D
	_anim_rig(cs_actor, t * 1.5, 0.0, false, false, "freeze", delta)
	var col: float = smoothstep(0.0, 1.0, clampf((t - 4.5) / 2.5, 0.0, 1.0))
	if pelvis != null:
		pelvis.position.y = lerpf(0.92, 0.4, col)
	if torso != null:
		torso.rotation.x = lerpf(0.0, 0.66, col)
	if hn != null:
		hn.rotation.x = lerpf(hn.rotation.x, 0.4 * col, clampf(delta * 3.0, 0.0, 1.0))
	if chest != null:
		var ra := chest.get_node_or_null("RightArm") as Node3D
		var la := chest.get_node_or_null("LeftArm") as Node3D
		if ra != null:
			ra.rotation.x = lerp_angle(ra.rotation.x, -0.45 + 0.35 * col, clampf(delta * 3.0, 0.0, 1.0))
		if la != null:
			la.rotation.x = lerp_angle(la.rotation.x, -0.35 + 0.3 * col, clampf(delta * 3.0, 0.0, 1.0))
	if cs_monster != null and is_instance_valid(cs_monster):
		var m1 := Vector3(3.2, 0.0, -4.2)
		var m2 := Vector3(1.4, 0.0, -0.6)
		var m3 := Vector3(0.7, 0.0, 0.9)
		var mp: float = smoothstep(0.0, 1.0, clampf((t - 2.0) / 5.0, 0.0, 1.0))
		var pos: Vector3 = m1.lerp(m2, mp)
		if t >= 7.0:
			pos = m2.lerp(m3, smoothstep(0.0, 1.0, clampf((t - 7.0) / 2.5, 0.0, 1.0)))
		cs_monster.position = pos
		var md: Vector3 = cs_actor.position - cs_monster.position
		md.y = 0.0
		if md.length() > 0.05:
			cs_monster.rotation.y = lerp_angle(cs_monster.rotation.y, atan2(-md.x, -md.z), clampf(delta * 4.0, 0.0, 1.0))
		var ms: float = 1.6
		var pose: String = ""
		if t >= 7.0:
			ms = 0.0
			pose = "stalk"
		_anim_rig(cs_monster, t * 1.7, ms, true, true, pose, delta)
	if cs_alarm != null:
		cs_alarm.position = Vector3(cos(t * 3.4) * 2.6, 3.3, sin(t * 3.4) * 2.6 - 1.0)
		cs_alarm.light_energy = 3.0 + 3.0 * absf(sin(t * 6.5))
	if t >= 9.5:
		var fl: float = 0.6 + 0.4 * (0.5 + 0.5 * sin(t * 22.0))
		if cs_env != null:
			cs_env.ambient_light_energy = lerpf(1.05, 0.25, clampf((t - 9.5) / 1.5, 0.0, 1.0)) * fl
		if cs_key != null:
			cs_key.light_energy = lerpf(1.4, 0.2, clampf((t - 9.5) / 1.5, 0.0, 1.0))
	if cs_cam != null:
		var cp := Vector3(2.2, 1.7, 3.6)
		var lp := Vector3(-0.2, 1.0, 0.2)
		if t < 4.5:
			cp = Vector3(2.2, 1.7, 3.6).lerp(Vector3(1.4, 1.3, 2.2), smoothstep(0.0, 1.0, t / 4.5))
		elif t < 9.5:
			cp = Vector3(1.4, 1.3, 2.2).lerp(Vector3(0.9, 0.8, 1.6), smoothstep(0.0, 1.0, (t - 4.5) / 5.0))
			lp = Vector3(0.0, 0.8, 0.4)
		else:
			cp = Vector3(0.9, 0.8, 1.6).lerp(Vector3(0.5, 1.1, 1.2), smoothstep(0.0, 1.0, (t - 9.5) / 2.5))
			lp = Vector3(0.3, 1.2, 0.6)
		cp += Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), 0.0) * 0.025
		cs_cam.position = cp
		cs_cam.look_at(lp, Vector3.UP)
	if t >= 10.2 and cs_phase < 4:
		cs_phase = 4
		_cs_title_show("СИГНАЛ ПОТЕРЯН", Color(1.0, 0.25, 0.3))
		_cs_sub("…только помехи.")
	elif t >= 7.4 and cs_phase < 3:
		cs_phase = 3
		_cs_sub("Тень нависла. Свет мигает в последний раз.")
	elif t >= 4.8 and cs_phase < 2:
		cs_phase = 2
		_cs_sub("Оперативник опускается на колени.")
	elif t >= 2.2 and cs_phase < 1:
		cs_phase = 1
		_cs_sub("Из темноты выходит силуэт. Ядро горит голодом.")
	if t >= 12.0:
		_cs_end()

func _cs_end() -> void:
	if state != GameState.CUTSCENE:
		return
	if cs_world != null and is_instance_valid(cs_world):
		cs_world.queue_free()
	cs_world = null
	cs_actor = null
	cs_cam = null
	cs_lever = null
	cs_door = null
	cs_lamp = null
	cs_env = null
	cs_key = null
	cs_beam = null
	cs_monster = null
	cs_alarm = null
	if cs_panel != null:
		cs_panel.visible = false
	if cs_bar_a != null:
		cs_bar_a.visible = false
	if cs_bar_b != null:
		cs_bar_b.visible = false
	if cs_title != null:
		cs_title.visible = false
	if cs_test:
		cs_test = false
		_show_menu()
		return
	_finish(cs_won)

func _audio_setup() -> void:
	audio = AudioStreamPlayer.new()
	var g := AudioStreamGenerator.new()
	g.mix_rate = 22050.0
	g.buffer_length = 0.2
	audio.stream = g
	audio.volume_db = -10.0
	add_child(audio)
	audio.play()
	audio_pb = audio.get_stream_playback()

func _audio_tick(delta: float) -> void:
	if audio_pb == null:
		return
	hb_t -= delta
	click_t = maxf(0.0, click_t - delta)
	scare_t = maxf(0.0, scare_t - delta)
	var danger: float = 0.0
	if state == GameState.PLAYING and player != null and is_instance_valid(player):
		for e in enemies:
			if is_instance_valid(e):
				danger = maxf(danger, clampf(1.0 - player.global_position.distance_to(e.global_position) / 18.0, 0.0, 1.0))
	if hb_t <= 0.0 and danger > 0.05:
		hb_t = lerpf(0.95, 0.28, danger)
		a_phase = 0.0
	var frames: int = audio_pb.get_frames_available()
	for i in range(frames):
		var s: float = 0.0
		if sfx_on and click_t > 0.0:
			s += sin(a_amb * TAU * 14.0) * 0.14
		if sfx_on and scare_t > 0.0:
			s += sin(a_amb * TAU * 4.5) * 0.28 * (scare_t / 0.55)
		if state == GameState.MENU and music_on:
			s += sin(a_amb * TAU) * 0.04 + sin(a_amb * TAU * 1.5) * 0.025
		elif state == GameState.PLAYING and sfx_on:
			s += sin(a_amb * TAU * 0.65) * 0.022
			if danger > 0.05 and hb_t > 0.0:
				s += sin(a_phase * TAU) * 0.13 * danger
				a_phase = fmod(a_phase + (48.0 + danger * 28.0) / 22050.0, 1.0)
		a_amb = fmod(a_amb + 55.0 / 22050.0, 1.0)
		audio_pb.push_frame(Vector2(s, s))

func _step_sound() -> void:
	if audio_pb == null or not sfx_on:
		return
	var frames: int = audio_pb.get_frames_available()
	for i in range(mini(frames, 1800)):
		var v: float = sin(float(i) * 0.11) * 0.035 * (1.0 - float(i) / 1800.0)
		audio_pb.push_frame(Vector2(v, v))

func _net_signals() -> void:
	if not multiplayer.peer_connected.is_connected(_peer_in):
		multiplayer.peer_connected.connect(_peer_in)
	if not multiplayer.peer_disconnected.is_connected(_peer_out):
		multiplayer.peer_disconnected.connect(_peer_out)
	if not multiplayer.connected_to_server.is_connected(_conn_ok):
		multiplayer.connected_to_server.connect(_conn_ok)
	if not multiplayer.connection_failed.is_connected(_conn_fail):
		multiplayer.connection_failed.connect(_conn_fail)
	if not multiplayer.server_disconnected.is_connected(_srv_lost):
		multiplayer.server_disconnected.connect(_srv_lost)

func _peer_in(id: int) -> void:
	online_players = maxi(1, multiplayer.get_peers().size() + 1)
	online_status = "Подключён игрок #%d" % id
	_msg("Игрок #%d вошёл в сессию" % id, 2.5)
	if cur_tab == "net":
		_fill_tab()

func _peer_out(id: int) -> void:
	online_players = maxi(1, multiplayer.get_peers().size() + 1)
	online_status = "Игрок #%d вышел" % id
	if cur_tab == "net":
		_fill_tab()

func _conn_ok() -> void:
	online = true
	online_players = maxi(1, multiplayer.get_peers().size() + 1)
	online_status = "Подключено к %s:%d" % [online_ip, PORT]
	_msg("Подключение успешно!", 2.5)
	if cur_tab == "net":
		_fill_tab()

func _conn_fail() -> void:
	online_status = "Ошибка подключения"
	_msg("Не удалось подключиться к хосту", 2.5)
	_net_close()
	online = false
	if cur_tab == "net":
		_fill_tab()

func _srv_lost() -> void:
	online_status = "Хост закрыл сессию"
	_net_close()
	online = false
	if cur_tab == "net":
		_fill_tab()

func _host() -> void:
	_net_close()
	var p := ENetMultiplayerPeer.new()
	var err: int = p.create_server(PORT, 4)
	if err != OK:
		online_status = "Ошибка сервера (%d)" % err
		_fill_tab()
		return
	peer = p
	multiplayer.multiplayer_peer = peer
	online = true
	online_players = 1
	online_status = "Хост активен (порт %d)" % PORT
	_save()
	_msg("Комната открыта на порту %d" % PORT, 2.5)
	_fill_tab()

func _join() -> void:
	_net_close()
	var p := ENetMultiplayerPeer.new()
	var ip: String = online_ip.strip_edges()
	if ip.is_empty():
		ip = "127.0.0.1"
	online_ip = ip
	var err: int = p.create_client(ip, PORT)
	if err != OK:
		online_status = "Ошибка клиента (%d)" % err
		_fill_tab()
		return
	peer = p
	multiplayer.multiplayer_peer = peer
	online = true
	online_status = "Подключение к %s..." % ip
	_save()
	_fill_tab()

func _net_close() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer = null
	if peer != null:
		peer.close()
		peer = null
	online_players = 1

func _net_off() -> void:
	_net_close()
	online = false
	online_status = "Отключено"
	_save()
	_fill_tab()

func _net_tick(delta: float) -> void:
	if online and multiplayer.has_multiplayer_peer():
		sync_t += delta
		online_players = maxi(1, multiplayer.get_peers().size() + 1)
		if sync_t >= 0.45:
			sync_t = 0.0
			ping = rng.randi_range(16, 48)
			if peer != null:
				var tid: int = 1
				if multiplayer.is_server():
					var ps: PackedInt32Array = multiplayer.get_peers()
					if not ps.is_empty():
						tid = ps[0]
				var ep: ENetPacketPeer = peer.get_peer(tid)
				if ep != null:
					ping = maxi(1, int(ep.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)))
			_net_share()
	else:
		online_players = 1

func _net_share() -> void:
	if not online or not multiplayer.has_multiplayer_peer():
		return
	if state != GameState.PLAYING or player == null or not is_instance_valid(player):
		return
	rpc("_rpc_sync", multiplayer.get_unique_id(), fuses, gen_on)

@rpc("any_peer", "unreliable")
func _rpc_sync(pid: int, sf: int, sg: bool) -> void:
	var sender: int = multiplayer.get_remote_sender_id()
	if pid == multiplayer.get_unique_id():
		return
	if multiplayer.is_server():
		if sender != pid:
			return
		for other in multiplayer.get_peers():
			if other != sender:
				rpc_id(other, "_rpc_sync", pid, sf, sg)
	elif sender != 1:
		return
	if sf > fuses:
		while fuses < sf:
			fuses += 1
			if not fuse_nodes.is_empty():
				var fn: Node3D = fuse_nodes[0]
				if is_instance_valid(fn):
					fn.queue_free()
				fuse_nodes.remove_at(0)
		_msg("Союзник нашёл предохранитель (%d/%d)" % [fuses, FUSE_GOAL], 2.0)
	if sg and not gen_on:
		gen_on = true
		if gen_mat != null:
			gen_mat.albedo_color = Color(0.2, 0.95, 0.45)
			gen_mat.emission = gen_mat.albedo_color
		_msg("Союзник запустил генератор!", 2.5)
func _mat(col: Color, emissive: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.55
	if emissive:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 2.0
	return m

func _tex(pattern: String, tint: Color, stripe: Color) -> ImageTexture:
	var size: int = int(_gfx("tex", 96))
	var key: String = "%s_%d_%s_%s" % [pattern, size, tint.to_html(true), stripe.to_html(true)]
	if tex_cache.has(key):
		return tex_cache[key]
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var step: int = maxi(8, size / 4)
	for y in range(size):
		for x in range(size):
			var fx: float = float(x) / float(size)
			var fy: float = float(y) / float(size)
			var c: Color = tint
			if pattern == "cloth":
				var w: float = sin(fx * 180.0) * cos(fy * 180.0) * 0.065
				var sm: float = 1.0
				if x % step == 0 or y % step == 0:
					sm = 0.84
				c = Color(clampf((tint.r + w) * sm, 0.0, 1.0), clampf((tint.g + w) * sm, 0.0, 1.0), clampf((tint.b + w) * sm, 0.0, 1.0), 1.0)
			elif pattern == "skin":
				var p: float = sin(fx * 240.0 + cos(fy * 210.0) * 2.2) * 0.038
				var wm: float = sin(fy * PI) * 0.028
				c = Color(clampf(tint.r + p + wm, 0.0, 1.0), clampf(tint.g + p * 0.85, 0.0, 1.0), clampf(tint.b + p * 0.68, 0.0, 1.0), 1.0)
			elif pattern == "chitin":
				var r: float = absf(sin(fy * 64.0 + sin(fx * 28.0) * 0.7))
				var cr: float = 1.0
				if x % step == 0 and sin(fy * 32.0) > 0.25:
					cr = 0.58
				c = tint.lerp(stripe, (1.0 - r) * 0.42) * cr
				c.a = 1.0
			elif pattern == "vest":
				var mp: float = sin(fx * 140.0) * sin(fy * 140.0) * 0.055
				if absf(fy - 0.52) < 0.065:
					c = stripe
				else:
					c = Color(clampf(tint.r + mp, 0.0, 1.0), clampf(tint.g + mp, 0.0, 1.0), clampf(tint.b + mp, 0.0, 1.0), 1.0)
			else:
				var g: float = sin(fx * 110.0) * cos(fy * 110.0) * 0.055
				c = Color(clampf(tint.r + g, 0.0, 1.0), clampf(tint.g + g, 0.0, 1.0), clampf(tint.b + g, 0.0, 1.0), 1.0)
			img.set_pixel(x, y, c)
	var t := ImageTexture.create_from_image(img)
	tex_cache[key] = t
	return t

func _tex_mat(col: Color, pattern: String, rough: float, metal: float, stripe: Color = Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex(pattern, col, stripe)
	m.roughness = rough
	m.metallic = metal
	return m

func _skin_mat(tone: Color) -> StandardMaterial3D:
	var m := _tex_mat(tone, "skin", 0.42, 0.0, tone.darkened(0.2))
	if graphics == Graphics.HIGH:
		m.subsurf_scattering_enabled = true
		m.subsurf_scattering_strength = 0.35
		m.rim_enabled = true
		m.rim = 0.35
		m.rim_tint = 0.6
	return m

func _rig_style(skin: Dictionary, role: String) -> String:
	if role == "monster":
		return "monster"
	if role == "guard":
		return "guard"
	var hat: String = str(skin.get("hat", "roofer"))
	if hat == "helmet":
		return "digger"
	return "roofer"

func _build_rig(skin: Dictionary, role: String) -> Node3D:
	var style: String = _rig_style(skin, role)
	var root := Node3D.new()
	root.name = "Rig"
	root.set_meta("style", style)
	var is_monster: bool = style == "monster"
	var is_guard: bool = style == "guard"
	var is_digger: bool = style == "digger"
	var is_roofer: bool = style == "roofer"
	var tone: Color = skin.get("skin", Color(0.78, 0.58, 0.45))
	var body: Color = skin.get("body", Color(0.18, 0.25, 0.33))
	var accent: Color = skin.get("accent", Color(0.92, 0.48, 0.12))
	var eye: Color = skin.get("eye", Color(0.24, 0.56, 0.84))
	var hat: String = str(skin.get("hat", "roofer"))
	var skin_m := _skin_mat(tone)
	var brow_m := _tex_mat(tone.darkened(0.3), "skin", 0.55, 0.0)
	var lid_m := _skin_mat(tone.darkened(0.12))
	var lip_m := _skin_mat(tone.darkened(0.3))
	var cloth := _tex_mat(body, "chitin" if is_monster else "cloth", 0.62, 0.14 if not is_monster else 0.3, accent)
	var armor := _tex_mat(body.lightened(0.14), "metal", 0.32, 0.66, accent)
	var acc := _tex_mat(accent, "vest" if is_guard else "cloth", 0.44, 0.3, Color(0.98, 0.92, 0.72))
	var joint := _tex_mat(body.darkened(0.25), "chitin" if is_monster else "metal", 0.5, 0.4)
	var metal := _tex_mat(Color(0.72, 0.76, 0.82), "metal", 0.22, 0.9)
	var rubber := _mat(Color(0.10, 0.11, 0.13))
	var glow := _mat(accent, true)
	glow.emission_energy_multiplier = 1.7
	var sclera := _mat(Color(0.99, 0.98, 0.96))
	var iris := _mat(eye, true) if is_monster else _mat(eye)
	var pupil := _mat(Color(0.01, 0.01, 0.015))
	var tooth := _mat(Color(0.96, 0.93, 0.84))
	var mouth := _mat(Color(0.14, 0.01, 0.02))
	var core := _mat(accent, true)
	core.emission_energy_multiplier = 2.4
	root.set_meta("core", core)
	var w: float = 1.0
	var hs: float = 1.0
	var hunch: float = 0.0
	if is_guard:
		w = 1.12
		hs = 1.06
	elif is_digger:
		w = 1.2
		hs = 0.97
		hunch = -0.16
	elif is_roofer:
		w = 0.92
		hs = 1.06
		hunch = -0.08
	if is_monster:
		w = 1.1
		hs = 1.28
		hunch = -0.32
	root.set_meta("hunch", hunch)
	var pelvis := Node3D.new()
	pelvis.name = "Pelvis"
	pelvis.position = Vector3(0.0, 0.92 * hs, 0.0)
	root.add_child(pelvis)
	_caps(pelvis, 0.17 * w, 0.34, Vector3.ZERO, cloth)
	if is_monster:
		for i in range(6):
			var sp := _cyl(pelvis, 0.004, 0.055, 0.18, Vector3(0.0, 0.08 + float(i) * 0.1, 0.17), tooth)
			sp.rotation.x = -0.75
		var t0 := Node3D.new()
		t0.name = "Tail0"
		t0.position = Vector3(0.0, -0.02, 0.16)
		pelvis.add_child(t0)
		var tm0 := _caps(t0, 0.065, 0.32, Vector3(0.0, 0.0, 0.14), joint)
		tm0.rotation.x = 1.35
		var t1 := Node3D.new()
		t1.name = "Tail1"
		t1.position = Vector3(0.0, -0.02, 0.28)
		t0.add_child(t1)
		var tm1 := _caps(t1, 0.05, 0.3, Vector3(0.0, 0.0, 0.13), joint)
		tm1.rotation.x = 1.3
		var t2 := Node3D.new()
		t2.name = "Tail2"
		t2.position = Vector3(0.0, 0.0, 0.26)
		t1.add_child(t2)
		_caps(t2, 0.032, 0.24, Vector3(0.0, 0.0, 0.1), joint).rotation.x = 1.25
		var bl := _cyl(t2, 0.003, 0.05, 0.26, Vector3(0.0, 0.02, 0.22), tooth)
		bl.rotation.x = 1.45
	else:
		_box(pelvis, Vector3(0.4 * w, 0.07, 0.28 * w), Vector3(0.0, 0.07, 0.0), acc)
		_box(pelvis, Vector3(0.09, 0.06, 0.03), Vector3(0.0, 0.07, -0.15 * w), metal)
		_box(pelvis, Vector3(0.27, 0.32, 0.13), Vector3(0.0, 0.27, 0.18), joint)
		for s in [-1.0, 1.0]:
			_box(pelvis, Vector3(0.09, 0.12, 0.07), Vector3(s * 0.16 * w, 0.0, -0.12 * w), joint)
		if is_roofer:
			var coil := _torus(pelvis, 0.10, 0.16, Vector3(0.0, 0.27, 0.26), acc)
			coil.rotation.x = 1.2
			var bin := _torus(pelvis, 0.03, 0.05, Vector3(0.19 * w, 0.02, -0.1), metal)
			bin.rotation.z = 0.4
			for s in [-1.0, 1.0]:
				var lp := _torus(pelvis, 0.07, 0.10, Vector3(s * 0.12 * w, -0.12, 0.0), acc)
				lp.rotation.x = PI * 0.5
		if is_digger:
			_caps(pelvis, 0.075, 0.34, Vector3(0.09, 0.28, 0.25), metal)
			_caps(pelvis, 0.03, 0.1, Vector3(0.09, 0.47, 0.25), acc)
		if is_guard:
			_box(pelvis, Vector3(0.035, 0.28, 0.035), Vector3(-0.21 * w, -0.02, 0.06), rubber)
			_box(pelvis, Vector3(0.045, 0.08, 0.045), Vector3(-0.21 * w, 0.10, 0.06), acc)
	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0.0, 0.1, 0.0)
	torso.rotation.x = hunch
	pelvis.add_child(torso)
	_caps(torso, 0.15 * w, 0.26, Vector3(0.0, 0.07 * hs, 0.0), cloth if not is_monster else skin_m)
	_caps(torso, 0.168 * w, 0.3, Vector3(0.0, 0.2 * hs, 0.0), cloth if not is_monster else skin_m)
	var chest := Node3D.new()
	chest.name = "Chest"
	chest.position = Vector3(0.0, 0.28 * hs, 0.0)
	torso.add_child(chest)
	_caps(chest, 0.215 * w, 0.52, Vector3(0.0, 0.15 * hs, 0.0), cloth)
	if is_monster:
		_orb(chest, 0.095, Vector3(0.0, 0.16 * hs, -0.16), core)
		var halo := _orb(chest, 0.14, Vector3(0.0, 0.16 * hs, -0.14), core)
		halo.scale = Vector3(1.0, 1.0, 0.55)
		for i in range(6):
			var rib := _box(chest, Vector3(0.52 * w, 0.032, 0.36 * w), Vector3(0.0, float(i) * 0.055, 0.0), tooth if i % 2 == 0 else joint)
			rib.rotation.z = sin(float(i)) * 0.06
		for s in [-1.0, 1.0]:
			var ss := _cyl(chest, 0.004, 0.065, 0.28, Vector3(s * 0.31 * w, 0.34, 0.02), tooth)
			ss.rotation.z = -s * 0.65
		_box(chest, Vector3(0.02, 0.28 * hs, 0.02), Vector3(0.0, 0.14 * hs, -0.2 * w), glow)
	else:
		_box(chest, Vector3(0.35 * w, 0.27 * hs, 0.06), Vector3(0.0, 0.16 * hs, -0.16 * w), armor)
		_box(chest, Vector3(0.3 * w, 0.02, 0.02), Vector3(0.0, 0.05 * hs, -0.2 * w), glow)
		_box(chest, Vector3(0.26 * w, 0.06, 0.2 * w), Vector3(0.0, 0.32 * hs, 0.0), joint)
		for s in [-1.0, 1.0]:
			var st := _box(chest, Vector3(0.05, 0.36 * hs, 0.02), Vector3(s * 0.12 * w, 0.16 * hs, -0.18 * w), acc)
			st.rotation.z = s * 0.18
			_box(chest, Vector3(0.055, 0.04, 0.03), Vector3(s * 0.10 * w, 0.10 * hs, -0.19 * w), metal)
		if is_guard:
			var sir := _mat(Color(1.0, 0.15, 0.15), true)
			sir.emission_energy_multiplier = 0.5
			_orb(chest, 0.05, Vector3(-0.33, 0.4, 0.0), sir)
			root.set_meta("siren", sir)
			_box(chest, Vector3(0.07, 0.11, 0.05), Vector3(0.21 * w, 0.3, -0.12), rubber)
			_box(chest, Vector3(0.012, 0.16, 0.012), Vector3(0.21 * w, 0.42, -0.12), joint)
			_box(chest, Vector3(0.06, 0.06, 0.02), Vector3(-0.12 * w, 0.24 * hs, -0.2 * w), acc)
			_box(chest, Vector3(0.32 * w, 0.26 * hs, 0.05), Vector3(0.0, 0.16 * hs, 0.16 * w), armor)
		if is_digger:
			for px in [-0.11, 0.0, 0.11]:
				_box(chest, Vector3(0.085, 0.1, 0.055), Vector3(px * w, 0.02, -0.19 * w), joint)
			_box(chest, Vector3(0.1, 0.05, 0.04), Vector3(0.0, 0.3 * hs, -0.18 * w), metal)
		if is_roofer:
			_box(chest, Vector3(0.22 * w, 0.05, 0.04), Vector3(0.0, 0.22 * hs, -0.19 * w), acc)
			var asc := _torus(chest, 0.03, 0.05, Vector3(0.10 * w, 0.20 * hs, -0.20 * w), metal)
			asc.rotation.y = 0.5
	var span: float = 0.31 * w
	for s in [-1.0, 1.0]:
		var pa := _orb(chest, 0.125 * w, Vector3(s * span, 0.27 * hs, 0.0), armor if not is_monster else joint)
		pa.scale = Vector3(1.12, 0.78, 1.12)
	var neck := Node3D.new()
	neck.name = "Neck"
	neck.position = Vector3(0.0, 0.31 * hs, 0.0)
	chest.add_child(neck)
	_caps(neck, 0.062 * w, 0.2, Vector3(0.0, 0.07 * hs, 0.0), skin_m)
	var hn := Node3D.new()
	hn.name = "Head"
	hn.position = Vector3(0.0, 0.13 * hs, 0.0)
	neck.add_child(hn)
	_orb(hn, 0.15, Vector3(0.0, 0.15, 0.0), skin_m)
	if is_monster:
		var sk2 := _box(hn, Vector3(0.15, 0.06, 0.22), Vector3(0.0, 0.24, 0.02), joint)
		sk2.rotation.x = -0.15
		for s in [-1.0, 1.0]:
			var cr2 := _cyl(hn, 0.003, 0.035, 0.14, Vector3(s * 0.06, 0.3, 0.06), tooth)
			cr2.rotation.x = -0.4
		var jaw := Node3D.new()
		jaw.name = "Jaw"
		jaw.position = Vector3(0.0, 0.08, -0.06)
		hn.add_child(jaw)
		_box(jaw, Vector3(0.16, 0.055, 0.18), Vector3(0.0, -0.02, -0.05), mouth)
		_box(jaw, Vector3(0.17, 0.02, 0.19), Vector3(0.0, -0.05, -0.05), joint)
		for i in range(5):
			_cyl(jaw, 0.002, 0.013, 0.06, Vector3((float(i) - 2.0) * 0.032, 0.02, -0.12), tooth)
		for i in range(5):
			var ut := _cyl(hn, 0.002, 0.014, 0.07, Vector3((float(i) - 2.0) * 0.032, 0.09, -0.13), tooth)
			ut.rotation.x = PI
		for s in [-1.0, 1.0]:
			_orb(hn, 0.033, Vector3(s * 0.058, 0.17, -0.13), iris)
			_box(hn, Vector3(0.006, 0.026, 0.01), Vector3(s * 0.058, 0.17, -0.158), pupil)
			_box(hn, Vector3(0.08, 0.024, 0.048), Vector3(s * 0.058, 0.205, -0.14), joint)
			var ck := _cyl(hn, 0.002, 0.028, 0.12, Vector3(s * 0.14, 0.12, -0.02), tooth)
			ck.rotation.z = -s * 1.1
	else:
		_box(hn, Vector3(0.115, 0.06, 0.1), Vector3(0.0, 0.05, -0.06), skin_m)
		_box(hn, Vector3(0.06, 0.03, 0.04), Vector3(0.0, 0.03, -0.11), skin_m)
		for s in [-1.0, 1.0]:
			var ear := _orb(hn, 0.032, Vector3(s * 0.15, 0.15, 0.0), skin_m)
			ear.scale = Vector3(0.5, 1.0, 0.8)
		for side in [-1.0, 1.0]:
			var s: float = float(side)
			var ex: float = s * 0.055
			_orb(hn, 0.027, Vector3(ex, 0.165, -0.132), sclera)
			_orb(hn, 0.016, Vector3(ex, 0.165, -0.148), iris)
			_orb(hn, 0.008, Vector3(ex, 0.165, -0.156), pupil)
			_orb(hn, 0.0042, Vector3(ex + 0.005, 0.17, -0.159), _mat(Color(1, 1, 1), true))
			var tag: String = "L" if s < 0.0 else "R"
			var lid := _box(hn, Vector3(0.056, 0.013, 0.034), Vector3(ex, 0.186, -0.14), lid_m)
			lid.name = "UpperLid" + tag
			_box(hn, Vector3(0.05, 0.009, 0.03), Vector3(ex, 0.144, -0.14), lid_m)
			var br := _box(hn, Vector3(0.062, 0.014, 0.024), Vector3(ex, 0.201, -0.142), brow_m)
			br.rotation.z = -s * 0.11
		_box(hn, Vector3(0.026, 0.048, 0.036), Vector3(0.0, 0.12, -0.15), skin_m)
		_box(hn, Vector3(0.068, 0.011, 0.024), Vector3(0.0, 0.075, -0.14), lip_m)
	_headgear(hn, hat, accent, iris, metal, tooth, cloth, glow)
	var ua: float = 0.3 * hs
	var fa: float = 0.28 * hs
	if is_monster:
		ua *= 1.4
		fa *= 1.4
	for side in [-1.0, 1.0]:
		var s: float = float(side)
		var nm: String = "Left" if s < 0.0 else "Right"
		var arm := Node3D.new()
		arm.name = nm + "Arm"
		arm.position = Vector3(s * span, 0.25 * hs, 0.0)
		chest.add_child(arm)
		_caps(arm, 0.062 * w, ua + 0.1, Vector3(0.0, -ua * 0.5, 0.0), cloth)
		_orb(arm, 0.062 * w, Vector3(0.0, -ua, 0.0), joint)
		if not is_monster:
			_box(arm, Vector3(0.08 * w, 0.07, 0.05), Vector3(0.0, -ua, -0.05 * w), armor)
		var fore := Node3D.new()
		fore.name = nm + "Forearm"
		fore.position = Vector3(0.0, -ua, 0.0)
		fore.rotation.x = 0.24 if is_monster else 0.12
		arm.add_child(fore)
		_caps(fore, 0.054 * w, fa + 0.08, Vector3(0.0, -fa * 0.5, 0.0), joint if (is_guard or is_monster) else skin_m)
		if is_monster:
			_box(fore, Vector3(0.014, fa * 0.85, 0.014), Vector3(0.0, -fa * 0.5, -0.055 * w), glow)
			for i in range(2):
				var fs2 := _cyl(fore, 0.002, 0.03, 0.14, Vector3(0.0, -fa * (0.3 + float(i) * 0.35), 0.05 * w), tooth)
				fs2.rotation.x = 1.9
		elif is_guard or is_digger:
			_box(fore, Vector3(0.078 * w, 0.13, 0.078 * w), Vector3(0.0, -fa * 0.6, 0.0), armor)
		var hand := Node3D.new()
		hand.name = nm + "Hand"
		hand.position = Vector3(0.0, -fa, 0.0)
		fore.add_child(hand)
		_caps(hand, 0.05 * w, 0.16, Vector3(0.0, -0.06, 0.0), joint if (is_guard or is_monster) else skin_m)
		if is_monster:
			for i in range(4):
				var cw := _cyl(hand, 0.002, 0.014, 0.18, Vector3((float(i) - 1.5) * 0.028, -0.17, -0.02), tooth)
				cw.rotation.x = 0.42
		else:
			for i in range(3):
				var fg := _caps(hand, 0.011, 0.075, Vector3((float(i) - 1.0) * 0.026, -0.14, -0.01), joint if is_guard else skin_m)
				fg.rotation.x = 0.25
			var th := _caps(hand, 0.012, 0.06, Vector3(s * 0.04, -0.10, -0.02), joint if is_guard else skin_m)
			th.rotation.z = s * 0.7
			if is_roofer:
				_box(hand, Vector3(0.062, 0.05, 0.062), Vector3(0.0, -0.03, 0.0), acc)
	var th_l: float = 0.42 * hs
	var sh_l: float = 0.42 * hs
	for side in [-1.0, 1.0]:
		var s: float = float(side)
		var nm2: String = "Left" if s < 0.0 else "Right"
		var leg := Node3D.new()
		leg.name = nm2 + "Leg"
		leg.position = Vector3(s * 0.118 * w, -0.06, 0.0)
		pelvis.add_child(leg)
		_caps(leg, 0.077 * w, th_l + 0.1, Vector3(0.0, -th_l * 0.5, 0.0), cloth)
		_orb(leg, 0.072 * w, Vector3(0.0, -th_l, 0.0), joint)
		if not is_monster:
			_box(leg, Vector3(0.095 * w, 0.1, 0.045), Vector3(0.0, -th_l, -0.062 * w), armor)
			_box(leg, Vector3(0.16 * w, 0.035, 0.16 * w), Vector3(0.0, -th_l * 0.35, 0.0), acc)
		else:
			var ks := _cyl(leg, 0.002, 0.035, 0.16, Vector3(0.0, -th_l, -0.07 * w), tooth)
			ks.rotation.x = -1.4
		var shin := Node3D.new()
		shin.name = nm2 + "Shin"
		shin.position = Vector3(0.0, -th_l, 0.0)
		leg.add_child(shin)
		_caps(shin, 0.062 * w, sh_l + 0.08, Vector3(0.0, -sh_l * 0.5, 0.0), cloth if (is_guard or is_monster) else skin_m)
		if is_guard or is_digger:
			_box(shin, Vector3(0.085 * w, sh_l * 0.72, 0.035), Vector3(0.0, -sh_l * 0.5, -0.062 * w), armor)
		var foot := Node3D.new()
		foot.name = nm2 + "Foot"
		foot.position = Vector3(0.0, -sh_l, 0.0)
		shin.add_child(foot)
		_box(foot, Vector3(0.125 * w, 0.075, 0.26), Vector3(0.0, -0.04, -0.05), joint)
		_box(foot, Vector3(0.135 * w, 0.032, 0.27), Vector3(0.0, -0.085, -0.05), rubber if not is_monster else joint)
		if not is_monster:
			_box(foot, Vector3(0.13 * w, 0.06, 0.14), Vector3(0.0, 0.04, 0.02), armor)
			for i in range(2):
				_box(foot, Vector3(0.09 * w, 0.012, 0.016), Vector3(0.0, 0.005, -0.04 - float(i) * 0.05), acc)
		else:
			for i in range(3):
				var tc := _cyl(foot, 0.002, 0.014, 0.1, Vector3((float(i) - 1.0) * 0.05, -0.06, -0.1 - float(i) * 0.05), tooth)
				tc.rotation.x = 1.35
	return root

func _headgear(hn: Node3D, hat: String, accent: Color, iris: StandardMaterial3D, metal: StandardMaterial3D, tooth: StandardMaterial3D, cloth: StandardMaterial3D, glow: StandardMaterial3D) -> void:
	if hat == "roofer":
		var hm := _tex_mat(accent, "metal", 0.34, 0.55)
		var d := _orb(hn, 0.156, Vector3(0.0, 0.235, 0.04), hm)
		d.scale = Vector3(1.0, 0.66, 0.86)
		_box(hn, Vector3(0.21, 0.022, 0.09), Vector3(0.0, 0.2, -0.12), hm)
		_box(hn, Vector3(0.30, 0.018, 0.02), Vector3(0.0, 0.13, -0.02), cloth)
		_box(hn, Vector3(0.07, 0.045, 0.045), Vector3(0.0, 0.245, -0.09), metal)
		_box(hn, Vector3(0.05, 0.032, 0.02), Vector3(0.0, 0.245, -0.115), _mat(Color(1.0, 0.94, 0.68), true))
		for s in [-1.0, 1.0]:
			var g := _torus(hn, 0.021, 0.037, Vector3(s * 0.055, 0.212, -0.128), metal)
			g.rotation.x = 1.35
			_orb(hn, 0.021, Vector3(s * 0.055, 0.212, -0.133), iris)
		_box(hn, Vector3(0.31, 0.02, 0.02), Vector3(0.0, 0.212, 0.02), cloth)
	elif hat == "guard":
		var gm := _tex_mat(accent, "metal", 0.3, 0.75)
		var d2 := _orb(hn, 0.162, Vector3(0.0, 0.24, 0.03), gm)
		d2.scale = Vector3(1.0, 0.76, 0.92)
		_box(hn, Vector3(0.21, 0.032, 0.022), Vector3(0.0, 0.19, -0.146), glow)
		_box(hn, Vector3(0.23, 0.055, 0.02), Vector3(0.0, 0.19, -0.14), gm)
		_box(hn, Vector3(0.15, 0.055, 0.07), Vector3(0.0, 0.05, -0.11), gm)
		_box(hn, Vector3(0.03, 0.04, 0.24), Vector3(0.0, 0.31, 0.02), metal)
		_box(hn, Vector3(0.06, 0.04, 0.04), Vector3(0.0, 0.262, -0.1), _mat(Color(1.0, 0.92, 0.55), true))
		for s in [-1.0, 1.0]:
			_box(hn, Vector3(0.04, 0.07, 0.06), Vector3(s * 0.16, 0.16, 0.0), cloth)
	elif hat == "helmet":
		var dm := _tex_mat(accent, "metal", 0.4, 0.45)
		var d3 := _orb(hn, 0.16, Vector3(0.0, 0.236, 0.04), dm)
		d3.scale = Vector3(1.0, 0.72, 0.9)
		_box(hn, Vector3(0.035, 0.035, 0.26), Vector3(0.0, 0.3, 0.02), dm)
		_box(hn, Vector3(0.3, 0.022, 0.1), Vector3(0.0, 0.2, -0.11), dm)
		_box(hn, Vector3(0.06, 0.04, 0.04), Vector3(0.0, 0.248, -0.095), _mat(Color(1.0, 0.95, 0.7), true))
		_box(hn, Vector3(0.115, 0.075, 0.06), Vector3(0.0, 0.07, -0.13), cloth)
		for s in [-1.0, 1.0]:
			var f := _cyl(hn, 0.028, 0.028, 0.035, Vector3(s * 0.065, 0.07, -0.155), metal)
			f.rotation.x = 1.57
		var hose := _caps(hn, 0.018, 0.34, Vector3(0.09, -0.06, -0.02), cloth)
		hose.rotation = Vector3(0.5, 0.0, -0.5)
	elif hat == "ushanka":
		var fur := _tex_mat(Color(0.7, 0.74, 0.8), "cloth", 0.94, 0.0)
		_box(hn, Vector3(0.31, 0.12, 0.27), Vector3(0.0, 0.285, 0.03), fur)
		_box(hn, Vector3(0.28, 0.07, 0.06), Vector3(0.0, 0.26, -0.12), fur)
		for s in [-1.0, 1.0]:
			_box(hn, Vector3(0.055, 0.14, 0.11), Vector3(s * 0.165, 0.15, 0.02), fur)
		_box(hn, Vector3(0.05, 0.05, 0.02), Vector3(0.0, 0.26, -0.15), glow)
	elif hat == "crown":
		var cm := _mat(Color(1.0, 0.2, 0.3), true)
		_box(hn, Vector3(0.25, 0.05, 0.25), Vector3(0.0, 0.31, 0.0), cm)
		for px in [-0.09, 0.0, 0.09]:
			_cyl(hn, 0.002, 0.022, 0.1, Vector3(px, 0.37, -0.1), cm)
		_orb(hn, 0.025, Vector3(0.0, 0.33, -0.13), glow)
	elif hat == "horns":
		var hm2 := _tex_mat(Color(0.2, 0.18, 0.22), "chitin", 0.38, 0.3)
		for s in [-1.0, 1.0]:
			var h1 := _cyl(hn, 0.005, 0.055, 0.36, Vector3(s * 0.12, 0.33, 0.0), hm2)
			h1.rotation.z = -s * 0.42
			var h2 := _cyl(hn, 0.002, 0.032, 0.22, Vector3(s * 0.21, 0.47, -0.02), hm2)
			h2.rotation.z = -s * 0.85
			var h3 := _cyl(hn, 0.002, 0.026, 0.14, Vector3(s * 0.09, 0.28, 0.1), hm2)
			h3.rotation.z = -s * 0.3
	elif hat == "teeth":
		for s in [-1.0, 1.0]:
			var f2 := _cyl(hn, 0.002, 0.022, 0.09, Vector3(s * 0.078, 0.055, -0.15), tooth)
			f2.rotation.x = PI
			var f3 := _cyl(hn, 0.002, 0.014, 0.06, Vector3(s * 0.045, 0.06, -0.155), tooth)
			f3.rotation.x = PI

func _anim_rig(rig: Node3D, t: float, spd: float, chasing: bool, monster: bool, pose: String, delta: float) -> void:
	if rig == null or not is_instance_valid(rig):
		return
	var pelvis := rig.get_node_or_null("Pelvis") as Node3D
	if pelvis == null:
		return
	var torso := pelvis.get_node_or_null("Torso") as Node3D
	var chest: Node3D = null
	if torso != null:
		chest = torso.get_node_or_null("Chest") as Node3D
	var neck: Node3D = null
	if chest != null:
		neck = chest.get_node_or_null("Neck") as Node3D
	var hn: Node3D = null
	if neck != null:
		hn = neck.get_node_or_null("Head") as Node3D
	var k: float = clampf(delta * 10.0, 0.05, 1.0)
	var hunch: float = float(rig.get_meta("hunch", 0.0))
	var freq: float = 2.2
	if spd > 0.2:
		freq = 6.6
		if chasing:
			freq = 11.0
	var swing: float = clampf(spd / 4.2, 0.0, 1.25) * 0.8
	if pose == "stun":
		swing = 0.0
	var ph: float = t * freq
	var py: float = 0.92 + sin(t * 2.5) * 0.025
	if spd > 0.2:
		py = 0.92 + absf(sin(ph)) * 0.06 * swing
	if pose == "stalk":
		py = 0.8
	pelvis.position.y = lerpf(pelvis.position.y, py, k)
	pelvis.rotation.z = lerp_angle(pelvis.rotation.z, sin(ph) * 0.045 * swing, k)
	if torso != null:
		var lean: float = 0.0
		if chasing:
			lean = -0.22
		if pose == "stalk":
			lean = -0.34
		elif pose == "stun":
			lean = 0.18
		torso.rotation.x = lerp_angle(torso.rotation.x, hunch + lean + sin(ph * 2.0) * 0.04 * swing, k)
		torso.rotation.y = lerp_angle(torso.rotation.y, sin(ph) * 0.09 * swing, k)
	if chest != null:
		var br: float = sin(t * 3.0) * 0.035
		chest.scale = chest.scale.lerp(Vector3(1.0 + br, 1.0 + br * 0.65, 1.0 + br), k)
	if hn != null:
		var hy: float = sin(t * 1.7) * 0.22
		if pose == "scan":
			hy = sin(t * 2.6) * 0.58
		var hx: float = sin(t * 2.1) * 0.08
		if monster:
			hx -= 0.14
		if pose == "stun":
			hx = 0.35
		hn.rotation.y = lerp_angle(hn.rotation.y, hy, k)
		hn.rotation.x = lerp_angle(hn.rotation.x, hx, k)
		if not monster:
			var blink: float = 1.0
			if fmod(t, 3.7) < 0.12:
				blink = 0.2
			for tag in ["L", "R"]:
				var lid := hn.get_node_or_null("UpperLid" + tag) as Node3D
				if lid != null:
					lid.scale.y = lerpf(lid.scale.y, blink, clampf(delta * 20.0, 0.0, 1.0))
		else:
			var jaw := hn.get_node_or_null("Jaw") as Node3D
			if jaw != null:
				var op: float = 0.12 + sin(t * 3.0) * 0.05
				if pose == "attack" or pose == "leap":
					op += 0.55
				jaw.rotation.x = lerp_angle(jaw.rotation.x, op, k)
	if monster:
		for i in range(3):
			var tn := pelvis.get_node_or_null("Tail%d" % i) as Node3D
			if tn != null:
				tn.rotation.y = lerp_angle(tn.rotation.y, sin(t * 2.4 + float(i) * 0.7) * (0.25 + 0.18 * swing), k)
				tn.rotation.x = lerp_angle(tn.rotation.x, sin(t * 1.8 + float(i)) * 0.1, k)
	for side in ["Left", "Right"]:
		var sgn: float = 1.0
		if side == "Right":
			sgn = -1.0
		var leg := pelvis.get_node_or_null(side + "Leg") as Node3D
		if leg != null:
			leg.rotation.x = lerp_angle(leg.rotation.x, sin(ph) * swing * sgn, k)
			var shin := leg.get_node_or_null(side + "Shin") as Node3D
			if shin != null:
				shin.rotation.x = lerp_angle(shin.rotation.x, maxf(0.0, -cos(ph) * sgn) * 0.72 * swing, k)
		if chest == null:
			continue
		var arm := chest.get_node_or_null(side + "Arm") as Node3D
		if arm == null:
			continue
		var ax: float = -cos(ph) * swing * 0.78 * sgn
		if monster:
			ax -= 0.42
		elif spd <= 0.2:
			ax += sin(t * 2.2) * 0.08
		if pose == "attack" or pose == "leap":
			ax = -1.5 + sin(t * 22.0) * 0.4
		elif pose == "freeze":
			ax = -0.55
		elif pose == "stalk":
			ax = -0.65
		elif pose == "stun":
			ax = -0.2 + sin(t * 3.0) * 0.12
		arm.rotation.x = lerp_angle(arm.rotation.x, ax, k)
		var splay: float = 0.06
		if monster:
			splay = 0.25
		arm.rotation.z = lerp_angle(arm.rotation.z, -sgn * (splay + swing * 0.05), k)
		var fore := arm.get_node_or_null(side + "Forearm") as Node3D
		if fore != null:
			var base: float = 0.12
			if monster:
				base = 0.24
			fore.rotation.x = lerp_angle(fore.rotation.x, base + maxf(0.0, sin(ph) * sgn) * 0.35 * swing, k)
