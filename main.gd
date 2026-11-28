Node3D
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
==================== ИГРОВОЙ HUD, НИЖНИЙ ХОТБАР 1-5 И МОБИЛЬНОЕ УПРАВЛЕНИЕ ====================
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
get_viewport().size_changed.connect(_on_viewport_resized)
func _build_bottom_hotbar() -> void:
hotbar_container = HBoxContainer.new()
hotbar_container.add_theme_constant_override("separation", 8)
hud_root.add_child(hotbar_container)
hotbar_buttons.clear()
for i in range(5):
var slot_btn := Button.new()
slot_btn.custom_minimum_size = Vector2(96, 56)
slot_btn.add_theme_font_size_override("font_size", 12)
slot_btn.pressed.connect(func() -> void:
click_burst = 0.06
active_slot = i
_use_slot(i)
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
==================== БУНКЕР ДИГГЕРА + ПЛОЩАДКИ РУФЕРА ====================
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
==================== МАТЕРИАЛЫ, ДОСТИЖЕНИЯ, ДЕЙЛИКИ И СОХРАНЕНИЯ ====================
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

