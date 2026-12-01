extends CanvasLayer
# ============================================================
#  МИНИ-МАГАЗИН — интерфейс
#  Деньги, время, джойстик, кнопки, подсказки и итоги дня.
# ============================================================

const GameData = preload("res://scripts/game_data.gd")

signal move_changed(value: Vector2)
signal interact_pressed
signal save_pressed
signal next_day_pressed
signal checkout_action(reg_id: int, action: String, value: int)
signal order_action(product: int, qty: int)
signal order_closed
signal staff_action(role: String)
signal staff_closed
signal price_action(product: int, delta: int)
signal price_closed
signal build_action(action: String)
signal build_closed

var camera: Camera3D
var state

var money_label: Label
var served_label: Label
var day_label: Label
var clock_label: Label
var day_bar: ProgressBar
var prompt_panel: PanelContainer
var prompt_label: Label
var toast_panel: PanelContainer
var toast_label: Label
var hint_label: Label
var summary_overlay: Control
var summary_title: Label
var summary_text: Label
var action_button: Button
var checkout_panel: PanelContainer
var checkout_title: Label
var checkout_body: Label
var checkout_grid: GridContainer
var order_panel: PanelContainer
var order_title: Label
var order_body: Label
var order_grid: GridContainer
var staff_panel: PanelContainer
var staff_title: Label
var staff_body: Label
var staff_grid: GridContainer
var price_panel: PanelContainer
var price_title: Label
var price_body: Label
var price_grid: GridContainer
var build_panel: PanelContainer
var build_title: Label
var build_body: Label
var build_grid: GridContainer
var _checkout_sig := ""
var _checkout_reg := -1
var _order_sig := ""
var _staff_sig := ""
var _price_sig := ""
var _build_sig := ""
var _crosshair_dot: ColorRect

var _joy_base: Panel
var _joy_knob: Panel
var _joy_id := -1
var _joy_mouse := false
var _toast_tween: Tween
var _hint_tween: Tween
var _crosshair: Control


func build(camera_ref: Camera3D, state_ref: RefCounted) -> void:
	camera = camera_ref
	state = state_ref
	layer = 2
	_build_root()
	_build_top_left()
	_build_top_right()
	_build_crosshair()
	_build_prompt()
	_build_joystick()
	_build_action_button()
	_build_checkout_panel()
	_build_order_panel()
	_build_staff_panel()
	_build_price_panel()
	_build_toast()
	_build_hint()
	_build_summary()
	refresh_money()
	refresh_clock()


# ------------------------------------------------------------
#  Построение элементов
# ------------------------------------------------------------
func _build_root() -> void:
	var root := Control.new()
	root.name = "HudRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_meta("hud_root", true)


func _hud_root() -> Control:
	return get_child(0) as Control


func _build_top_left() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(22.0, 18.0)
	panel.custom_minimum_size = Vector2(296.0, 96.0)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.08, 0.10, 0.14, 0.82), 18))
	_hud_root().add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	panel.add_child(box)
	var caption := _label("КАССА МАГАЗИНА", 16, Color(0.72, 0.80, 0.90))
	box.add_child(caption)
	money_label = _label("0 ₽", 38, Color(1.0, 0.90, 0.42))
	box.add_child(money_label)
	served_label = _label("Покупателей обслужено: 0", 16, Color(0.80, 0.86, 0.94))
	box.add_child(served_label)


func _build_top_right() -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -282.0
	panel.offset_top = 18.0
	panel.offset_right = -22.0
	panel.offset_bottom = 148.0
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.08, 0.10, 0.14, 0.82), 18))
	_hud_root().add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	panel.add_child(box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	day_label = _label("День 1", 24, Color(0.92, 0.95, 1.0))
	day_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(day_label)
	clock_label = _label("08:00", 26, Color(0.65, 0.90, 1.0))
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(clock_label)
	day_bar = ProgressBar.new()
	day_bar.custom_minimum_size = Vector2(0.0, 10.0)
	day_bar.show_percentage = false
	day_bar.max_value = 1.0
	day_bar.value = 0.0
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.20, 0.24, 0.30)
	bar_bg.corner_radius_top_left = 5
	bar_bg.corner_radius_top_right = 5
	bar_bg.corner_radius_bottom_left = 5
	bar_bg.corner_radius_bottom_right = 5
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.98, 0.76, 0.30)
	bar_fill.corner_radius_top_left = 5
	bar_fill.corner_radius_top_right = 5
	bar_fill.corner_radius_bottom_left = 5
	bar_fill.corner_radius_bottom_right = 5
	day_bar.add_theme_stylebox_override("background", bar_bg)
	day_bar.add_theme_stylebox_override("fill", bar_fill)
	box.add_child(day_bar)

	var save := Button.new()
	save.text = "СОХРАНИТЬ"
	save.custom_minimum_size = Vector2(0.0, 34.0)
	save.add_theme_font_size_override("font_size", 16)
	save.add_theme_color_override("font_color", Color(0.90, 0.94, 1.0))
	save.add_theme_stylebox_override("normal", _button_style(Color(0.19, 0.32, 0.46, 0.95), 8))
	save.add_theme_stylebox_override("hover", _button_style(Color(0.24, 0.40, 0.56, 0.95), 8))
	save.add_theme_stylebox_override("pressed", _button_style(Color(0.14, 0.25, 0.36, 0.95), 8))
	save.pressed.connect(func() -> void: save_pressed.emit())
	box.add_child(save)


func _build_crosshair() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root().add_child(center)
	var dot := ColorRect.new()
	dot.custom_minimum_size = Vector2(8.0, 8.0)
	dot.color = Color(1.0, 1.0, 1.0, 0.70)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(dot)
	_crosshair_dot = dot
	_crosshair = center


func _build_prompt() -> void:
	prompt_panel = PanelContainer.new()
	prompt_panel.anchor_left = 0.5
	prompt_panel.anchor_right = 0.5
	prompt_panel.anchor_top = 1.0
	prompt_panel.anchor_bottom = 1.0
	prompt_panel.offset_left = -330.0
	prompt_panel.offset_right = 330.0
	prompt_panel.offset_top = -164.0
	prompt_panel.offset_bottom = -104.0
	prompt_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.06, 0.09, 0.12, 0.80), 14))
	prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_panel.visible = false
	_hud_root().add_child(prompt_panel)
	prompt_label = _label("", 22, Color(1.0, 0.94, 0.78))
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_panel.add_child(prompt_label)


func _build_joystick() -> void:
	_joy_base = Panel.new()
	_joy_base.anchor_top = 1.0
	_joy_base.anchor_bottom = 1.0
	_joy_base.offset_left = 38.0
	_joy_base.offset_top = -284.0
	_joy_base.offset_right = 288.0
	_joy_base.offset_bottom = -34.0
	_joy_base.add_theme_stylebox_override("panel", _circle_style(Color(0.10, 0.14, 0.18, 0.55), 125, Color(0.80, 0.88, 1.0, 0.28), 3))
	_joy_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root().add_child(_joy_base)

	_joy_knob = Panel.new()
	_joy_knob.custom_minimum_size = Vector2(104.0, 104.0)
	_joy_knob.size = Vector2(104.0, 104.0)
	_joy_knob.position = Vector2(73.0, 73.0)
	_joy_knob.add_theme_stylebox_override("panel", _circle_style(Color(0.90, 0.93, 0.98, 0.80), 52, Color(1.0, 1.0, 1.0, 0.9), 2))
	_joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_base.add_child(_joy_knob)


func _build_action_button() -> void:
	var button := Button.new()
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = -208.0
	button.offset_top = -208.0
	button.offset_right = -38.0
	button.offset_bottom = -38.0
	button.text = "ДЕЙСТВИЕ"
	button.add_theme_font_size_override("font_size", 24)
	button.add_theme_color_override("font_color", Color(1.0, 0.98, 0.92))
	button.add_theme_stylebox_override("normal", _circle_style(Color(0.24, 0.62, 0.40, 0.94), 85, Color(0.75, 1.0, 0.82, 0.75), 3))
	button.add_theme_stylebox_override("hover", _circle_style(Color(0.29, 0.70, 0.46, 0.96), 85, Color(0.85, 1.0, 0.90, 0.85), 3))
	button.add_theme_stylebox_override("pressed", _circle_style(Color(0.18, 0.50, 0.32, 0.96), 85, Color(0.70, 0.95, 0.76, 0.85), 3))
	button.pressed.connect(func() -> void: interact_pressed.emit())
	_hud_root().add_child(button)
	action_button = button


func _build_checkout_panel() -> void:
	checkout_panel = PanelContainer.new()
	checkout_panel.anchor_left = 0.5
	checkout_panel.anchor_right = 0.5
	checkout_panel.anchor_top = 1.0
	checkout_panel.anchor_bottom = 1.0
	checkout_panel.offset_left = -350.0
	checkout_panel.offset_right = 350.0
	checkout_panel.offset_top = -510.0
	checkout_panel.offset_bottom = -206.0
	checkout_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.06, 0.09, 0.12, 0.92), 16))
	checkout_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	checkout_panel.visible = false
	_hud_root().add_child(checkout_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	checkout_panel.add_child(box)
	checkout_title = _label("КАССА", 24, Color(1.0, 0.86, 0.42))
	box.add_child(checkout_title)
	checkout_body = _label("", 19, Color(0.92, 0.95, 1.0))
	checkout_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(checkout_body)
	checkout_grid = GridContainer.new()
	checkout_grid.columns = 3
	checkout_grid.add_theme_constant_override("h_separation", 8)
	checkout_grid.add_theme_constant_override("v_separation", 8)
	box.add_child(checkout_grid)


func _build_order_panel() -> void:
	order_panel = PanelContainer.new()
	order_panel.anchor_left = 0.5
	order_panel.anchor_right = 0.5
	order_panel.anchor_top = 1.0
	order_panel.anchor_bottom = 1.0
	order_panel.offset_left = -350.0
	order_panel.offset_right = 350.0
	order_panel.offset_top = -530.0
	order_panel.offset_bottom = -206.0
	order_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.07, 0.10, 0.13, 0.94), 16))
	order_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	order_panel.visible = false
	_hud_root().add_child(order_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	order_panel.add_child(box)
	order_title = _label("ТЕРМИНАЛ ЗАКАЗОВ", 24, Color(0.58, 0.90, 1.0))
	box.add_child(order_title)
	order_body = _label("", 19, Color(0.92, 0.95, 1.0))
	order_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(order_body)
	order_grid = GridContainer.new()
	order_grid.columns = 3
	order_grid.add_theme_constant_override("h_separation", 8)
	order_grid.add_theme_constant_override("v_separation", 8)
	box.add_child(order_grid)


func _build_staff_panel() -> void:
	staff_panel = PanelContainer.new()
	staff_panel.anchor_left = 0.5
	staff_panel.anchor_right = 0.5
	staff_panel.anchor_top = 1.0
	staff_panel.anchor_bottom = 1.0
	staff_panel.offset_left = -350.0
	staff_panel.offset_right = 350.0
	staff_panel.offset_top = -520.0
	staff_panel.offset_bottom = -206.0
	staff_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.06, 0.10, 0.09, 0.94), 16))
	staff_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	staff_panel.visible = false
	_hud_root().add_child(staff_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	staff_panel.add_child(box)
	staff_title = _label("ПЕРСОНАЛ", 24, Color(0.72, 1.0, 0.82))
	box.add_child(staff_title)
	staff_body = _label("", 19, Color(0.92, 0.95, 1.0))
	staff_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(staff_body)
	staff_grid = GridContainer.new()
	staff_grid.columns = 2
	staff_grid.add_theme_constant_override("h_separation", 8)
	staff_grid.add_theme_constant_override("v_separation", 8)
	box.add_child(staff_grid)


func _build_price_panel() -> void:
	price_panel = PanelContainer.new()
	price_panel.anchor_left = 0.5
	price_panel.anchor_right = 0.5
	price_panel.anchor_top = 1.0
	price_panel.anchor_bottom = 1.0
	price_panel.offset_left = -360.0
	price_panel.offset_right = 360.0
	price_panel.offset_top = -600.0
	price_panel.offset_bottom = -206.0
	price_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.08, 0.06, 0.94), 16))
	price_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	price_panel.visible = false
	_hud_root().add_child(price_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	price_panel.add_child(box)
	price_title = _label("ЦЕНЫ", 24, Color(1.0, 0.86, 0.48))
	box.add_child(price_title)
	price_body = _label("", 18, Color(0.94, 0.95, 1.0))
	price_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(price_body)
	price_grid = GridContainer.new()
	price_grid.columns = 2
	price_grid.add_theme_constant_override("h_separation", 8)
	price_grid.add_theme_constant_override("v_separation", 7)
	box.add_child(price_grid)


func _build_toast() -> void:
	toast_panel = PanelContainer.new()
	toast_panel.anchor_left = 0.5
	toast_panel.anchor_right = 0.5
	toast_panel.offset_left = -330.0
	toast_panel.offset_right = 330.0
	toast_panel.offset_top = 138.0
	toast_panel.offset_bottom = 198.0
	toast_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.08, 0.11, 0.15, 0.88), 14))
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_panel.modulate.a = 0.0
	_hud_root().add_child(toast_panel)
	toast_label = _label("", 21, Color(1.0, 0.95, 0.80))
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_panel.add_child(toast_label)


func _build_hint() -> void:
	hint_label = _label("Джойстик — ходьба · свайп — обзор · у кассы — ручное обслуживание", 20, Color(0.92, 0.96, 1.0))
	hint_label.anchor_left = 0.5
	hint_label.anchor_right = 0.5
	hint_label.anchor_top = 1.0
	hint_label.anchor_bottom = 1.0
	hint_label.offset_left = -420.0
	hint_label.offset_right = 420.0
	hint_label.offset_top = -304.0
	hint_label.offset_bottom = -272.0
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_label.modulate = Color(1, 1, 1, 0.9)
	_hud_root().add_child(hint_label)
	_hint_tween = create_tween()
	_hint_tween.tween_interval(7.0)
	_hint_tween.tween_property(hint_label, "modulate:a", 0.0, 1.0)


func _build_summary() -> void:
	summary_overlay = Control.new()
	summary_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	summary_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	summary_overlay.visible = false
	_hud_root().add_child(summary_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.03, 0.05, 0.72)
	summary_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	summary_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560.0, 380.0)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.10, 0.13, 0.17, 0.98), 22))
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	summary_title = _label("Итоги дня", 38, Color(1.0, 0.87, 0.40))
	summary_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(summary_title)
	summary_text = _label("", 24, Color(0.92, 0.95, 1.0))
	summary_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(summary_text)
	var next := Button.new()
	next.text = "НОВЫЙ ДЕНЬ"
	next.custom_minimum_size = Vector2(0.0, 64.0)
	next.add_theme_font_size_override("font_size", 26)
	next.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	next.add_theme_stylebox_override("normal", _button_style(Color(0.22, 0.55, 0.34), 12))
	next.add_theme_stylebox_override("hover", _button_style(Color(0.28, 0.66, 0.41), 12))
	next.add_theme_stylebox_override("pressed", _button_style(Color(0.16, 0.42, 0.26), 12))
	next.pressed.connect(func() -> void: next_day_pressed.emit())
	box.add_child(next)


# ------------------------------------------------------------
#  Обновление данных
# ------------------------------------------------------------
func refresh_money() -> void:
	if state == null:
		return
	money_label.text = GameData.money_text(int(state.money))
	served_label.text = "Покупателей обслужено: %d" % int(state.customers_served)


func refresh_clock() -> void:
	if state == null:
		return
	day_label.text = "День %d" % int(state.day)
	clock_label.text = String(state.clock_text())
	var ratio: float = clampf(float(state.day_time) / GameData.DAY_LENGTH, 0.0, 1.0)
	day_bar.value = ratio


func set_action_text(text: String) -> void:
	if action_button != null and action_button.text != text:
		action_button.text = text


func show_checkout(info: Dictionary) -> void:
	if checkout_panel == null:
		return
	if not bool(info.get("visible", false)):
		hide_checkout()
		return
	checkout_panel.visible = true
	if hint_label != null and hint_label.visible:
		hint_label.visible = false
	_checkout_reg = int(info.get("reg_id", -1))
	var title := String(info.get("title", "КАССА"))
	if checkout_title.text != title:
		checkout_title.text = title
	var body := String(info.get("body", ""))
	if checkout_body.text != body:
		checkout_body.text = body
	var sig := "%d|%s|%d|%d|%s" % [
		_checkout_reg,
		String(info.get("stage", "")),
		int(info.get("item_index", 0)),
		int(info.get("cash", 0)),
		str(bool(info.get("waiting", false))),
	]
	if sig == _checkout_sig:
		return
	_checkout_sig = sig
	for child in checkout_grid.get_children():
		checkout_grid.remove_child(child)
		child.queue_free()
	var buttons: Array = info.get("buttons", [])
	for entry in buttons:
		var data: Dictionary = entry
		var button := Button.new()
		button.text = String(data.get("label", ""))
		button.custom_minimum_size = Vector2(210.0, 46.0)
		button.add_theme_font_size_override("font_size", 19)
		button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		button.add_theme_stylebox_override("normal", _button_style(Color(0.20, 0.46, 0.32), 10))
		button.add_theme_stylebox_override("hover", _button_style(Color(0.25, 0.56, 0.39), 10))
		button.add_theme_stylebox_override("pressed", _button_style(Color(0.14, 0.34, 0.24), 10))
		button.pressed.connect(_on_checkout_button.bind(String(data.get("action", "")), int(data.get("value", 0))))
		checkout_grid.add_child(button)


func hide_checkout() -> void:
	if checkout_panel != null:
		checkout_panel.visible = false
	_checkout_sig = ""
	_checkout_reg = -1


func _on_checkout_button(action: String, value: int) -> void:
	if _checkout_reg >= 0:
		checkout_action.emit(_checkout_reg, action, value)


func show_orders(info: Dictionary) -> void:
	if order_panel == null:
		return
	order_panel.visible = true
	if hint_label != null and hint_label.visible:
		hint_label.visible = false
	var title := String(info.get("title", "ТЕРМИНАЛ ЗАКАЗОВ"))
	if order_title.text != title:
		order_title.text = title
	var body := String(info.get("body", ""))
	if order_body.text != body:
		order_body.text = body
	var sig := String(info.get("signature", ""))
	if sig == _order_sig:
		return
	_order_sig = sig
	for child in order_grid.get_children():
		order_grid.remove_child(child)
		child.queue_free()
	var buttons: Array = info.get("buttons", [])
	for entry in buttons:
		var data: Dictionary = entry
		var button := Button.new()
		button.text = String(data.get("label", ""))
		button.custom_minimum_size = Vector2(210.0, 44.0)
		button.add_theme_font_size_override("font_size", 17)
		button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		button.add_theme_stylebox_override("normal", _button_style(Color(0.20, 0.40, 0.54), 10))
		button.add_theme_stylebox_override("hover", _button_style(Color(0.25, 0.50, 0.66), 10))
		button.add_theme_stylebox_override("pressed", _button_style(Color(0.14, 0.30, 0.42), 10))
		button.pressed.connect(_on_order_button.bind(int(data.get("product", -1)), int(data.get("qty", 0))))
		order_grid.add_child(button)
	var close := Button.new()
	close.text = "ЗАКРЫТЬ"
	close.custom_minimum_size = Vector2(210.0, 44.0)
	close.add_theme_font_size_override("font_size", 17)
	close.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	close.add_theme_stylebox_override("normal", _button_style(Color(0.46, 0.24, 0.22), 10))
	close.add_theme_stylebox_override("hover", _button_style(Color(0.58, 0.30, 0.27), 10))
	close.add_theme_stylebox_override("pressed", _button_style(Color(0.34, 0.17, 0.15), 10))
	close.pressed.connect(func() -> void: order_closed.emit())
	order_grid.add_child(close)


func hide_orders() -> void:
	if order_panel != null:
		order_panel.visible = false
	_order_sig = ""


func show_staff(info: Dictionary) -> void:
	if staff_panel == null:
		return
	staff_panel.visible = true
	if hint_label != null and hint_label.visible:
		hint_label.visible = false
	var title := String(info.get("title", "ПЕРСОНАЛ"))
	if staff_title.text != title:
		staff_title.text = title
	var body := String(info.get("body", ""))
	if staff_body.text != body:
		staff_body.text = body
	var sig := String(info.get("signature", ""))
	if sig == _staff_sig:
		return
	_staff_sig = sig
	for child in staff_grid.get_children():
		staff_grid.remove_child(child)
		child.queue_free()
	var buttons: Array = info.get("buttons", [])
	for entry in buttons:
		var data: Dictionary = entry
		var button := Button.new()
		button.text = String(data.get("label", ""))
		button.custom_minimum_size = Vector2(318.0, 46.0)
		button.add_theme_font_size_override("font_size", 17)
		button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		var hired := bool(data.get("hired", false))
		if hired:
			button.add_theme_stylebox_override("normal", _button_style(Color(0.46, 0.24, 0.22), 10))
			button.add_theme_stylebox_override("hover", _button_style(Color(0.58, 0.30, 0.27), 10))
			button.add_theme_stylebox_override("pressed", _button_style(Color(0.34, 0.17, 0.15), 10))
		else:
			button.add_theme_stylebox_override("normal", _button_style(Color(0.20, 0.44, 0.30), 10))
			button.add_theme_stylebox_override("hover", _button_style(Color(0.25, 0.54, 0.37), 10))
			button.add_theme_stylebox_override("pressed", _button_style(Color(0.14, 0.32, 0.22), 10))
		button.pressed.connect(_on_staff_button.bind(String(data.get("role", ""))))
		staff_grid.add_child(button)
	var close := Button.new()
	close.text = "ЗАКРЫТЬ"
	close.custom_minimum_size = Vector2(318.0, 44.0)
	close.add_theme_font_size_override("font_size", 17)
	close.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	close.add_theme_stylebox_override("normal", _button_style(Color(0.24, 0.28, 0.34), 10))
	close.add_theme_stylebox_override("hover", _button_style(Color(0.31, 0.36, 0.43), 10))
	close.add_theme_stylebox_override("pressed", _button_style(Color(0.17, 0.20, 0.25), 10))
	close.pressed.connect(func() -> void: staff_closed.emit())
	staff_grid.add_child(close)


func hide_staff() -> void:
	if staff_panel != null:
		staff_panel.visible = false
	_staff_sig = ""


func _on_staff_button(role: String) -> void:
	if role.is_empty():
		staff_closed.emit()
		return
	staff_action.emit(role)


func show_prices(info: Dictionary) -> void:
	if price_panel == null:
		return
	price_panel.visible = true
	if hint_label != null and hint_label.visible:
		hint_label.visible = false
	var title := String(info.get("title", "ЦЕНЫ"))
	if price_title.text != title:
		price_title.text = title
	var body := String(info.get("body", ""))
	if price_body.text != body:
		price_body.text = body
	var sig := String(info.get("signature", ""))
	if sig == _price_sig:
		return
	_price_sig = sig
	for child in price_grid.get_children():
		price_grid.remove_child(child)
		child.queue_free()
	var buttons: Array = info.get("buttons", [])
	for entry in buttons:
		var data: Dictionary = entry
		var button := Button.new()
		button.text = String(data.get("label", ""))
		button.custom_minimum_size = Vector2(338.0, 40.0)
		button.add_theme_font_size_override("font_size", 16)
		button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		var delta := int(data.get("delta", 0))
		if delta > 0:
			button.add_theme_stylebox_override("normal", _button_style(Color(0.22, 0.42, 0.26), 9))
			button.add_theme_stylebox_override("hover", _button_style(Color(0.28, 0.52, 0.32), 9))
			button.add_theme_stylebox_override("pressed", _button_style(Color(0.15, 0.30, 0.18), 9))
		else:
			button.add_theme_stylebox_override("normal", _button_style(Color(0.46, 0.32, 0.20), 9))
			button.add_theme_stylebox_override("hover", _button_style(Color(0.58, 0.40, 0.25), 9))
			button.add_theme_stylebox_override("pressed", _button_style(Color(0.34, 0.23, 0.14), 9))
		button.pressed.connect(_on_price_button.bind(int(data.get("product", -1)), delta))
		price_grid.add_child(button)
	var close := Button.new()
	close.text = "ЗАКРЫТЬ"
	close.custom_minimum_size = Vector2(338.0, 40.0)
	close.add_theme_font_size_override("font_size", 16)
	close.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	close.add_theme_stylebox_override("normal", _button_style(Color(0.28, 0.30, 0.34), 9))
	close.add_theme_stylebox_override("hover", _button_style(Color(0.36, 0.38, 0.43), 9))
	close.add_theme_stylebox_override("pressed", _button_style(Color(0.19, 0.21, 0.24), 9))
	close.pressed.connect(func() -> void: price_closed.emit())
	price_grid.add_child(close)


func hide_prices() -> void:
	if price_panel != null:
		price_panel.visible = false
	_price_sig = ""


func _on_price_button(product: int, delta: int) -> void:
	if product < 0:
		price_closed.emit()
		return
	price_action.emit(product, delta)


func _on_order_button(product: int, qty: int) -> void:
	if product < 0:
		order_closed.emit()
		return
	order_action.emit(product, qty)


func set_prompt(text: String) -> void:
	if prompt_label == null:
		return
	if text.is_empty():
		prompt_panel.visible = false
		return
	if prompt_label.text != text:
		prompt_label.text = text
	prompt_panel.visible = true


func set_focus_active(active: bool) -> void:
	if _crosshair_dot == null:
		return
	if active:
		_crosshair_dot.color = Color(1.0, 0.85, 0.32, 0.98)
	else:
		_crosshair_dot.color = Color(1.0, 1.0, 1.0, 0.70)


func show_toast(text: String, color := Color(1.0, 0.95, 0.80)) -> void:
	if toast_label == null:
		return
	toast_label.text = text
	toast_label.add_theme_color_override("font_color", color)
	toast_panel.modulate.a = 1.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.4)
	_toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.6)


func float_at(world_pos: Vector3, text: String, color := Color(1.0, 0.92, 0.52)) -> void:
	if camera == null:
		return
	if camera.is_position_behind(world_pos):
		return
	var screen := camera.unproject_position(world_pos)
	var label := _label(text, 26, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08))
	label.add_theme_constant_override("outline_size", 6)
	_hud_root().add_child(label)
	label.position = screen - Vector2(90.0, 20.0)
	label.size = Vector2(180.0, 40.0)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 62.0, 1.1)
	tween.tween_property(label, "modulate:a", 0.0, 1.1).set_delay(0.35)
	tween.chain().tween_callback(label.queue_free)


func show_summary(day_number: int, earned: int, spent: int, served: int) -> void:
	if summary_overlay == null:
		return
	summary_title.text = "Итоги дня %d" % day_number
	var profit := earned - spent
	var profit_text := GameData.money_text(profit)
	summary_text.text = "Заработано: %s\nПотрачено: %s\nПрибыль: %s\n\nПокупателей обслужено: %d" % [
		GameData.money_text(earned),
		GameData.money_text(spent),
		profit_text,
		served,
	]
	summary_overlay.visible = true
	summary_overlay.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(summary_overlay, "modulate:a", 1.0, 0.25)


func hide_summary() -> void:
	if summary_overlay != null:
		summary_overlay.visible = false


# ------------------------------------------------------------
#  Джойстик
# ------------------------------------------------------------
func _input(event: InputEvent) -> void:
	if _joy_base == null:
		return
	if summary_overlay != null and summary_overlay.visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if _joy_id == -1 and _joy_base.get_global_rect().grow(24.0).has_point(event.position):
				_joy_id = event.index
				_joy_mouse = false
				_update_knob(event.position)
				get_viewport().set_input_as_handled()
		elif event.index == _joy_id:
			_release_joystick()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		if event.index == _joy_id:
			_update_knob(event.position)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if _joy_id == -1 and _joy_base.get_global_rect().grow(24.0).has_point(event.position):
					_joy_mouse = true
					_joy_id = -2
					_update_knob(event.position)
					get_viewport().set_input_as_handled()
			elif _joy_mouse:
				_release_joystick()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		if _joy_mouse:
			_update_knob(event.position)


func _update_knob(screen_pos: Vector2) -> void:
	var center := _joy_base.size * 0.5
	var local := screen_pos - _joy_base.global_position
	var offset := local - center
	var radius := _joy_base.size.x * 0.5 - 22.0
	if offset.length() > radius:
		offset = offset.normalized() * radius
	_joy_knob.position = center + offset - _joy_knob.size * 0.5
	var value := offset / radius
	move_changed.emit(value)


func _release_joystick() -> void:
	_joy_id = -1
	_joy_mouse = false
	_joy_knob.position = _joy_base.size * 0.5 - _joy_knob.size * 0.5
	move_changed.emit(Vector2.ZERO)


# ------------------------------------------------------------
#  Стили
# ------------------------------------------------------------
func _label(text: String, size_px: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	return label


func _panel_style(bg: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	return style


func _circle_style(bg: Color, radius: int, border: Color, border_width: int) -> StyleBoxFlat:
	var style := _panel_style(bg, radius)
	style.border_color = border
	style.border_width_left = border_width
	style.border_width_right = border_width
	style.border_width_top = border_width
	style.border_width_bottom = border_width
	style.content_margin_left = 4.0
	style.content_margin_right = 4.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style


func _button_style(bg: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	return style
