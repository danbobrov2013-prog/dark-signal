extends Node3D
# ============================================================
#  МИНИ-МАГАЗИН — главный модуль
#  Собирает мир, игрока, интерфейс и игровой цикл.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")
const WorldBuilder = preload("res://scripts/world_builder.gd")
const PlayerScript = preload("res://scripts/player.gd")
const HudScript = preload("res://scripts/hud.gd")
const CheckoutScript = preload("res://scripts/checkout.gd")
const CustomerScript = preload("res://scripts/customer_manager.gd")
const StateScript = preload("res://scripts/game_state.gd")
const PeopleScript = preload("res://scripts/people_manager.gd")
const TrafficScript = preload("res://scripts/traffic_manager.gd")
const OrderScript = preload("res://scripts/order_system.gd")
const StaffScript = preload("res://scripts/staff_manager.gd")
const PriceScript = preload("res://scripts/price_manager.gd")
const EventScript = preload("res://scripts/event_manager.gd")
const SoundScript = preload("res://scripts/sound_manager.gd")

var state
var player
var hud
var checkout
var customers
var people
var traffic
var orders_system
var staff_system
var price_system
var event_system
var sound
var orders_open := false
var staff_open := false
var prices_open := false
var world: Dictionary = {}
var shelves: Array = []
var registers: Array = []
var summary_open := false
var day_served := 0
var daytime := 0.0


func _ready() -> void:
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	randomize()

	state = StateScript.new()
	state.load_game()

	world = WorldBuilder.build(self)
	shelves = world["shelves"]
	registers = world["registers"]
	_apply_loaded_state()
	_setup_sound()
	_setup_prices()

	_setup_player()
	_setup_checkout()
	_setup_people()
	_setup_traffic()
	_setup_orders()
	_setup_staff()
	_setup_customers()
	_setup_events()
	_setup_hud()

	_update_sun()
	_refresh_all_shelf_labels()
	day_served = 0
	daytime = 0.0


func _setup_player() -> void:
	player = PlayerScript.new()
	add_child(player)
	player.teleport_to(GameData.PLAYER_SPAWN)
	player.focus_changed.connect(_on_focus_changed)
	player.interact_requested.connect(_on_interact_requested)


func _setup_sound() -> void:
	sound = SoundScript.new()
	sound.setup(self)


func _setup_prices() -> void:
	price_system = PriceScript.new()
	price_system.setup(state)
	price_system.price_changed.connect(_on_price_changed)


func _setup_checkout() -> void:
	checkout = CheckoutScript.new()
	checkout.setup(registers)
	checkout.sale.connect(_on_sale)
	checkout.service_failed.connect(_on_service_failed)


func _setup_people() -> void:
	people = PeopleScript.new()
	people.setup(self, registers)


func _setup_traffic() -> void:
	traffic = TrafficScript.new()
	traffic.setup(self)


func _setup_orders() -> void:
	orders_system = OrderScript.new()
	orders_system.setup(self, state)
	orders_system.delivery_arrived.connect(_on_delivery_arrived)
	orders_system.crate_collected.connect(_on_crate_collected)


func _setup_staff() -> void:
	staff_system = StaffScript.new()
	staff_system.setup(state, checkout, shelves, people)
	staff_system.shelf_restocked.connect(_on_staff_restock)


func _setup_customers() -> void:
	customers = CustomerScript.new()
	customers.setup(self, shelves, checkout, state)
	customers.stock_taken.connect(_on_stock_taken)
	customers.max_customers = mini(8, 3 + int(state.day / 2))


func _setup_events() -> void:
	event_system = EventScript.new()
	event_system.setup(state, customers, people)
	event_system.announce.connect(_on_event_announce)


func _setup_hud() -> void:
	hud = HudScript.new()
	add_child(hud)
	hud.build(player.camera, state)
	hud.move_changed.connect(_on_move_changed)
	hud.interact_pressed.connect(_on_action_pressed)
	hud.save_pressed.connect(_on_save_pressed)
	hud.next_day_pressed.connect(_on_next_day)
	hud.checkout_action.connect(_on_checkout_action)
	hud.order_action.connect(_on_order_action)
	hud.order_closed.connect(_on_order_closed)
	hud.staff_action.connect(_on_staff_action)
	hud.staff_closed.connect(_on_staff_closed)
	hud.price_action.connect(_on_price_action)
	hud.price_closed.connect(_on_price_closed)


# ------------------------------------------------------------
#  Игровой цикл
# ------------------------------------------------------------
func _process(delta: float) -> void:
	if state == null or hud == null:
		return
	if sound != null:
		sound.update(delta)
	if summary_open:
		return
	state.day_time = minf(GameData.DAY_LENGTH, float(state.day_time) + delta)
	daytime = float(state.day_time)
	checkout.update(delta)
	customers.update(delta)
	if staff_system != null:
		staff_system.update(delta)
	if event_system != null:
		event_system.update(delta)
	if people != null:
		people.update(delta)
	if traffic != null:
		var night := float(state.day_time) > GameData.DAY_LENGTH * 0.62
		var player_pos := Vector3.ZERO
		if player != null:
			player_pos = player.global_position
		traffic.update(delta, night, player_pos)
	if orders_system != null:
		orders_system.update(delta)
	_update_checkout_panel()
	_update_orders_panel()
	_update_staff_panel()
	_update_price_panel()
	_update_sun()
	hud.refresh_clock()
	if float(state.day_time) >= GameData.DAY_LENGTH:
		_end_day()


func _update_sun() -> void:
	var sun: Variant = world.get("sun")
	if not (sun is DirectionalLight3D):
		return
	var t: float = clampf(float(state.day_time) / GameData.DAY_LENGTH, 0.0, 1.0)
	var light := sun as DirectionalLight3D
	light.rotation_degrees = Vector3(lerpf(-24.0, -74.0, t), lerpf(-38.0, -12.0, t), 0.0)
	light.light_energy = lerpf(1.25, 0.30, smoothstep(0.58, 1.0, t))
	light.light_color = Color(1.0, lerpf(0.96, 0.75, t), lerpf(0.88, 0.55, t))

	var sunset := smoothstep(0.55, 1.0, t)
	var sky: Variant = world.get("sky")
	if sky is ProceduralSkyMaterial:
		var sky_mat := sky as ProceduralSkyMaterial
		sky_mat.sky_top_color = Color(0.33, 0.56, 0.86).lerp(Color(0.14, 0.18, 0.38), sunset)
		sky_mat.sky_horizon_color = Color(0.78, 0.87, 0.96).lerp(Color(0.96, 0.58, 0.38), sunset)
		sky_mat.ground_horizon_color = Color(0.72, 0.78, 0.72).lerp(Color(0.55, 0.42, 0.34), sunset)
	var env: Variant = world.get("env")
	if env is Environment:
		(env as Environment).ambient_light_energy = lerpf(0.70, 0.42, sunset)


func _end_day() -> void:
	if summary_open:
		return
	summary_open = true
	customers.paused = true
	if staff_system != null:
		var wages: Dictionary = staff_system.pay_wages(state)
		var wage_message := String(wages.get("message", ""))
		if not wage_message.is_empty():
			hud.show_toast(wage_message, Color(1.0, 0.88, 0.60))
	if event_system != null:
		event_system.reset()
	hud.set_prompt("")
	hud.set_focus_active(false)
	hud.hide_checkout()
	orders_open = false
	hud.hide_orders()
	staff_open = false
	hud.hide_staff()
	prices_open = false
	hud.hide_prices()
	hud.show_summary(int(state.day), int(state.daily_earned), int(state.daily_spent), day_served)
	_quiet_save()


func _on_next_day() -> void:
	if not summary_open:
		return
	summary_open = false
	customers.paused = false
	customers.clear_all()
	if people != null:
		people.clear_thief()
	checkout.reset()
	state.start_new_day()
	day_served = 0
	daytime = 0.0
	customers.max_customers = mini(8, 3 + int(state.day / 2))
	hud.hide_summary()
	hud.set_focus_active(false)
	hud.refresh_clock()
	hud.refresh_money()
	hud.show_toast("День %d начался. Хорошей торговли!" % int(state.day), Color(0.78, 1.0, 0.82))
	_quiet_save()


# ------------------------------------------------------------
#  Продажи и товар
# ------------------------------------------------------------
func _on_sale(amount: int, customer: Dictionary, world_position: Vector3) -> void:
	if amount <= 0:
		customers.release(customer)
		return
	state.earn(amount)
	state.customers_served = int(state.customers_served) + 1
	day_served += 1
	customers.release(customer)
	if sound != null:
		sound.play("cash")
	hud.refresh_money()
	hud.float_at(world_position, "+%s" % GameData.money_text(amount), Color(1.0, 0.86, 0.35))


func _on_service_failed(customer: Dictionary, reason: String) -> void:
	customers.release(customer)
	state.reputation = clampf(float(state.reputation) - 6.0, 0.0, 100.0)
	if sound != null:
		sound.play("error")
	hud.show_toast("%s • −6 репутации" % reason, Color(1.0, 0.62, 0.55))


# ------------------------------------------------------------
#  Ручная касса: панель рядом с игроком
# ------------------------------------------------------------
func _near_register() -> int:
	if player == null or registers.is_empty():
		return -1
	var p: Vector3 = player.global_position
	var best := -1
	var best_distance := 3.4
	for i in range(registers.size()):
		var pos: Vector3 = registers[i]["pos"]
		var distance := Vector2(p.x - pos.x, p.z - pos.z).length()
		if distance < best_distance:
			best_distance = distance
			best = i
	return best


func _update_checkout_panel() -> void:
	if hud == null:
		return
	if summary_open or orders_open or staff_open or prices_open:
		hud.hide_checkout()
		return
	var reg_id := _near_register()
	if reg_id < 0:
		hud.hide_checkout()
		return
	hud.show_checkout(checkout.get_ui(reg_id))


func _on_checkout_action(reg_id: int, action: String, value: int) -> void:
	if summary_open or checkout == null:
		return
	var result: Dictionary = checkout.action(reg_id, action, value)
	var message := String(result.get("message", ""))
	var ok := bool(result.get("ok", false))
	if sound != null:
		if not ok:
			sound.play("error")
		elif action == "scan":
			sound.play("scan")
		elif action == "cash" or action == "card" or action == "change":
			sound.play("cash")
		else:
			sound.play("ok")
	if not message.is_empty():
		var color := Color(0.72, 0.92, 1.0)
		if not ok:
			color = Color(1.0, 0.72, 0.62)
		hud.show_toast(message, color)
	if ok and result.has("position"):
		hud.float_at(result["position"], "✓", Color(0.62, 0.92, 1.0))
	hud.refresh_money()
	_refresh_prompt()
	_update_checkout_panel()


func _near_terminal() -> bool:
	if player == null:
		return false
	var pos: Vector3 = world.get("terminal_pos", Vector3(-8.2, 0.0, -11.0))
	var p: Vector3 = player.global_position
	return Vector2(p.x - pos.x, p.z - pos.z).length() < 4.5


func _update_orders_panel() -> void:
	if hud == null:
		return
	if summary_open or not orders_open or staff_open or prices_open:
		hud.hide_orders()
		return
	if not _near_terminal():
		orders_open = false
		hud.hide_orders()
		return
	hud.show_orders(orders_system.get_ui())


func _on_order_action(product: int, qty: int) -> void:
	if summary_open or orders_system == null:
		return
	var result: Dictionary = orders_system.place_order(product, qty)
	var message := String(result.get("message", ""))
	if sound != null:
		sound.play("ok" if bool(result.get("ok", false)) else "error")
	if not message.is_empty():
		var color := Color(0.72, 0.94, 1.0)
		if not bool(result.get("ok", false)):
			color = Color(1.0, 0.72, 0.62)
		hud.show_toast(message, color)
	hud.refresh_money()
	_update_orders_panel()


func _on_order_closed() -> void:
	orders_open = false
	if hud != null:
		hud.hide_orders()


func _near_staff_board() -> bool:
	if player == null:
		return false
	var pos: Vector3 = world.get("staff_pos", Vector3(8.2, 0.0, -11.0))
	var p: Vector3 = player.global_position
	return Vector2(p.x - pos.x, p.z - pos.z).length() < 4.5


func _update_staff_panel() -> void:
	if hud == null:
		return
	if summary_open or not staff_open or prices_open:
		hud.hide_staff()
		return
	if not _near_staff_board():
		staff_open = false
		hud.hide_staff()
		return
	hud.show_staff(staff_system.get_ui())


func _on_staff_action(role: String) -> void:
	if summary_open or staff_system == null:
		return
	var was_hired: bool = bool(staff_system.is_hired(role))
	var result: Dictionary
	if was_hired:
		result = staff_system.fire(role)
	else:
		result = staff_system.hire(role)
	if sound != null:
		if bool(result.get("ok", false)):
			sound.play("ok" if was_hired else "hire")
		else:
			sound.play("error")
	var message := String(result.get("message", ""))
	if not message.is_empty():
		var color := Color(0.76, 1.0, 0.84)
		if not bool(result.get("ok", false)):
			color = Color(1.0, 0.72, 0.62)
		hud.show_toast(message, color)
	hud.refresh_money()
	_update_staff_panel()


func _on_staff_closed() -> void:
	staff_open = false
	if hud != null:
		hud.hide_staff()


func _on_staff_restock(shelf_id: int) -> void:
	_refresh_shelf_label(shelf_id)


func _near_price_board() -> bool:
	if player == null:
		return false
	var pos: Vector3 = world.get("prices_pos", Vector3(0.0, 0.0, -11.0))
	var p: Vector3 = player.global_position
	return Vector2(p.x - pos.x, p.z - pos.z).length() < 4.5


func _update_price_panel() -> void:
	if hud == null:
		return
	if summary_open or not prices_open:
		hud.hide_prices()
		return
	if not _near_price_board():
		prices_open = false
		hud.hide_prices()
		return
	hud.show_prices(price_system.get_ui())


func _on_price_action(product: int, delta: int) -> void:
	if summary_open or price_system == null:
		return
	var result: Dictionary = price_system.change(product, delta)
	var message := String(result.get("message", ""))
	if not message.is_empty():
		var color := Color(0.82, 1.0, 0.86)
		if not bool(result.get("ok", false)):
			color = Color(1.0, 0.78, 0.60)
		hud.show_toast(message, color)
	if sound != null:
		sound.play("ok" if bool(result.get("ok", false)) else "error")
	_update_price_panel()


func _on_price_closed() -> void:
	prices_open = false
	if hud != null:
		hud.hide_prices()


func _on_price_changed(_product: int, _price: int) -> void:
	_refresh_all_shelf_labels()


func _on_event_announce(text: String, color: Color) -> void:
	if hud == null:
		return
	hud.show_toast(text, color)
	if sound != null:
		sound.play("event")


func _on_delivery_arrived(product: int, qty: int) -> void:
	if hud == null:
		return
	if sound != null:
		sound.play("delivery")
	hud.show_toast("Доставка: %s +%d шт. Разгрузите ящики у входа" % [
		GameData.product_name(product),
		qty,
	], Color(0.62, 0.95, 0.72))


func _on_crate_collected(product: int, qty: int) -> void:
	if hud == null:
		return
	if sound != null:
		sound.play("ok")
	hud.show_toast("На склад: %s +%d шт." % [GameData.product_name(product), qty], Color(0.72, 0.95, 0.80))
	hud.refresh_money()
	_update_orders_panel()


func _on_stock_taken(shelf_id: int, _product: int, stock_left: int) -> void:
	_refresh_shelf_label(shelf_id)
	if stock_left == 0:
		var shelf: Dictionary = shelves[shelf_id]
		var pos: Vector3 = shelf["pos"]
		hud.float_at(pos + Vector3(0.0, 2.4, 0.0), "Товар закончился!", Color(1.0, 0.55, 0.45))
	_refresh_prompt()


# ------------------------------------------------------------
#  Взаимодействие
# ------------------------------------------------------------
func _on_focus_changed(_info: Dictionary) -> void:
	_refresh_prompt()


func _refresh_prompt() -> void:
	if hud == null or player == null:
		return
	var info: Dictionary = player.last_focus
	hud.set_focus_active(not info.is_empty())
	if info.is_empty():
		hud.set_prompt("")
		hud.set_action_text("ДЕЙСТВИЕ")
		return
	var type_name := String(info.get("type", ""))
	var id := int(info.get("id", -1))
	if type_name == "shelf":
		hud.set_action_text("ПОПОЛНИТЬ")
	elif type_name == "register":
		hud.set_action_text("КАССА")
	elif type_name == "terminal":
		hud.set_action_text("ЗАКАЗ")
	elif type_name == "delivery":
		hud.set_action_text("РАЗГРУЗИТЬ")
	elif type_name == "staff":
		hud.set_action_text("ПЕРСОНАЛ")
	elif type_name == "prices":
		hud.set_action_text("ЦЕНЫ")
	else:
		hud.set_action_text("ДЕЙСТВИЕ")
	if type_name == "shelf":
		if id < 0 or id >= shelves.size():
			hud.set_prompt("")
			return
		var product := int(shelves[id]["product"])
		var stock := int(state.shelf_stocks[id])
		var have: int = int(state.warehouse_count(product))
		if stock >= GameData.SHELF_MAX_STOCK:
			hud.set_prompt("Полка «%s» — заполнена" % GameData.product_name(product))
		elif have <= 0:
			hud.set_prompt("Полка «%s» — склад пуст. Закажите товар у терминала" % GameData.product_name(product))
		else:
			var need := mini(GameData.RESTOCK_UNITS, mini(GameData.SHELF_MAX_STOCK - stock, have))
			hud.set_prompt("Полка «%s» — +%d шт. со склада (осталось %d)" % [
				GameData.product_name(product),
				need,
				have,
			])
	elif type_name == "register":
		hud.set_prompt(checkout.status_text(id))
	elif type_name == "terminal":
		hud.set_prompt("Терминал поставок — заказать товар на склад")
	elif type_name == "delivery":
		hud.set_prompt("Ящик доставки — разгрузить на склад")
	elif type_name == "staff":
		hud.set_prompt("Доска персонала — наём и увольнение")
	elif type_name == "prices":
		hud.set_prompt("Доска цен — назначить цену продажи")
	else:
		hud.set_prompt("")


func _on_interact_requested(info: Dictionary) -> void:
	if summary_open:
		return
	var type_name := String(info.get("type", ""))
	var id := int(info.get("id", -1))
	if type_name == "shelf":
		_interact_shelf(id)
	elif type_name == "register":
		_interact_register(id)
	elif type_name == "terminal":
		orders_open = true
		staff_open = false
		prices_open = false
		hud.hide_staff()
		hud.hide_prices()
		_update_orders_panel()
	elif type_name == "staff":
		staff_open = true
		orders_open = false
		prices_open = false
		hud.hide_orders()
		hud.hide_prices()
		_update_staff_panel()
	elif type_name == "prices":
		prices_open = true
		orders_open = false
		staff_open = false
		hud.hide_orders()
		hud.hide_staff()
		_update_price_panel()
	elif type_name == "delivery":
		var result: Dictionary = orders_system.collect(id)
		var message := String(result.get("message", ""))
		if not message.is_empty():
			hud.show_toast(message, Color(0.74, 0.95, 0.78))
		if bool(result.get("ok", false)) and result.has("position"):
			hud.float_at(result["position"], "+%d" % int(result.get("qty", 0)), Color(0.65, 0.95, 0.70))
		hud.refresh_money()


func _on_action_pressed() -> void:
	if summary_open or player == null:
		return
	player.interact_focus()


func _interact_shelf(id: int) -> void:
	if id < 0 or id >= shelves.size():
		return
	var product := int(shelves[id]["product"])
	var stock := int(state.shelf_stocks[id])
	if stock >= GameData.SHELF_MAX_STOCK:
		hud.show_toast("Полка «%s» уже заполнена" % GameData.product_name(product), Color(0.82, 0.90, 1.0))
		return
	var have: int = int(state.warehouse_count(product))
	if have <= 0:
		hud.show_toast("Склад пуст. Закажите «%s» у терминала поставок" % GameData.product_name(product), Color(1.0, 0.78, 0.58))
		return
	var need := mini(GameData.RESTOCK_UNITS, mini(GameData.SHELF_MAX_STOCK - stock, have))
	var taken: int = int(state.take_warehouse(product, need))
	if taken <= 0:
		hud.show_toast("На складе нет товара", Color(1.0, 0.62, 0.55))
		return
	state.shelf_stocks[id] = stock + taken
	_refresh_shelf_label(id)
	var shelf: Dictionary = shelves[id]
	var pos: Vector3 = shelf["pos"]
	hud.float_at(pos + Vector3(0.0, 2.5, 0.0), "+%d шт." % taken, Color(0.65, 0.95, 0.70))
	hud.show_toast("Полка пополнена со склада: %s" % GameData.product_name(product), Color(0.74, 0.95, 0.78))
	hud.refresh_money()
	_refresh_prompt()


func _interact_register(id: int) -> void:
	var result: Dictionary = checkout.interact(id)
	var message := String(result.get("message", ""))
	if not message.is_empty():
		var color := Color(0.72, 0.92, 1.0)
		if not bool(result.get("ok", false)):
			color = Color(0.86, 0.90, 0.96)
		hud.show_toast(message, color)
	if bool(result.get("ok", false)) and result.has("position"):
		hud.float_at(result["position"], "быстрее!", Color(0.62, 0.92, 1.0))
	_refresh_prompt()


# ------------------------------------------------------------
#  Полки и сохранение
# ------------------------------------------------------------
func _apply_loaded_state() -> void:
	if state.shelf_products.size() != shelves.size():
		state.shelf_products.resize(shelves.size())
	if state.shelf_stocks.size() != shelves.size():
		state.shelf_stocks.resize(shelves.size())
	for i in range(shelves.size()):
		var product := clampi(int(state.shelf_products[i]), 0, GameData.PRODUCTS.size() - 1)
		state.shelf_products[i] = product
		state.shelf_stocks[i] = clampi(int(state.shelf_stocks[i]), 0, GameData.SHELF_MAX_STOCK)
		WorldBuilder.apply_shelf_product(shelves[i], product)


func _refresh_all_shelf_labels() -> void:
	for i in range(shelves.size()):
		_refresh_shelf_label(i)


func _refresh_shelf_label(index: int) -> void:
	if index < 0 or index >= shelves.size():
		return
	var shelf: Dictionary = shelves[index]
	var product := int(shelf["product"])
	var stock := int(state.shelf_stocks[index])
	var label: Label3D = shelf["label"]
	label.text = "%s\n%d шт." % [GameData.product_name(product), stock]
	if stock <= 0:
		label.modulate = Color(1.0, 0.55, 0.50)
	elif stock <= 2:
		label.modulate = Color(1.0, 0.82, 0.45)
	else:
		label.modulate = Color(1.0, 1.0, 1.0)


func _on_move_changed(value: Vector2) -> void:
	if player != null:
		player.set_move_input(value)


func _on_save_pressed() -> void:
	if state.save_game():
		hud.show_toast("Игра сохранена", Color(0.70, 0.95, 0.76))
	else:
		hud.show_toast("Не удалось сохранить игру", Color(1.0, 0.62, 0.55))


func _quiet_save() -> void:
	if state != null:
		state.save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if state != null:
			_quiet_save()
