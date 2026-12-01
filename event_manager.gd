extends RefCounted
# ============================================================
#  МИНИ-МАГАЗИН — случайные события дня
#  Наплыв покупателей, скидка поставщика, беспорядок и вор.
#  События объявляются через сигнал, эффект снимается таймером.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")

signal announce(text: String, color: Color)

const MIN_GAP := 20.0
const MAX_GAP := 38.0

var state
var customers
var people
var timer := 24.0
var active: Dictionary = {}
var last_event := ""


func setup(state_ref: RefCounted, customers_ref: RefCounted, people_ref: RefCounted) -> void:
	state = state_ref
	customers = customers_ref
	people = people_ref
	timer = randf_range(14.0, 24.0)
	active = {}
	last_event = ""


func update(delta: float) -> void:
	if state == null:
		return
	if not active.is_empty():
		active["time"] = float(active["time"]) - delta
		if float(active["time"]) <= 0.0:
			_finish()
	if float(state.day_time) > GameData.DAY_LENGTH * 0.88:
		return
	timer -= delta
	if timer <= 0.0:
		timer = randf_range(MIN_GAP, MAX_GAP)
		_trigger()


func reset() -> void:
	_finish()
	timer = randf_range(14.0, 24.0)
	last_event = ""
	GameData.buy_discount = 1.0


func _trigger() -> void:
	var options: Array[String] = ["rush", "discount", "mess", "thief"]
	if not last_event.is_empty():
		options.erase(last_event)
	var pick := options[randi() % options.size()]
	last_event = pick
	match pick:
		"rush":
			if customers == null:
				return
			customers.max_customers = int(customers.max_customers) + 3
			active = {"kind": "rush", "time": 32.0, "add": 3}
			announce.emit("Наплыв покупателей! Людей больше обычного", Color(1.0, 0.88, 0.52))
		"discount":
			GameData.buy_discount = 0.75
			active = {"kind": "discount", "time": 28.0}
			announce.emit("Скидка поставщика: заказы дешевле на 25%", Color(0.62, 0.95, 1.0))
		"mess":
			state.cleanliness = maxf(0.0, float(state.cleanliness) - 22.0)
			active = {"kind": "mess", "time": 1.0}
			announce.emit("В зале появился беспорядок. Нужен уборщик", Color(1.0, 0.78, 0.55))
		"thief":
			active = {"kind": "thief", "time": 1.0}
			if people != null:
				people.spawn_thief_now()
			announce.emit("Подозрительный посетитель в зале!", Color(1.0, 0.62, 0.52))


func _finish() -> void:
	if active.is_empty():
		return
	var kind := String(active.get("kind", ""))
	match kind:
		"rush":
			if customers != null:
				customers.max_customers = maxi(1, int(customers.max_customers) - int(active.get("add", 0)))
		"discount":
			GameData.buy_discount = 1.0
	active = {}
