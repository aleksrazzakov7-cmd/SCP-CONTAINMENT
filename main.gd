extends Node3D

var player: CharacterBody3D
var door: Node3D
var door_open := false
var exit_door: Node3D
var exit_door_open := false
var has_keycard := false
var flashlight_on := true
var flashlight_battery := 100.0
var health := 100.0
var damage_cooldown := 0.0
var game_over := false
var game_started := false
var paused := false
var graphics_high := true
var graphics_quality := 2
var brightness := 1.0
var master_volume := 0.8
var difficulty := 1
var world_environment: WorldEnvironment
const MODULAR_ASSET_ROOT := "res://Assets/Quaternius/Modular SciFi MegaKit[Standard]/glTF/"
var menu_layer: CanvasLayer
var menu_root: Control
var menu_alert_label: Label
var hud_layer: CanvasLayer
var map_panel: Control
var map_marker: ColorRect
var scp: Node3D
var scp_speed := 1.25
var message_label: Label
var status_label: Label
var objective_label: Label
var flashlight: SpotLight3D
var move_buttons: Dictionary = {}
var touch_icon_atlas: Texture2D
var intro_layer: Control
var intro_label: Label
var intro_sequence_running := false
var selected_faction := "СОТРУДНИК"
var selected_role := "Охранник"
var role_dialog: AcceptDialog
var role_select: OptionButton
var faction_select: OptionButton
var science_vials: int = 0
var chamber_active := false

func _ready() -> void:
	_build_facility()
	_load_game_settings()
	_build_player()
	_build_scp()
	_build_keycard()
	_build_hud()
	_build_menu()
	player.set_process(false)
	player.set_physics_process(false)
	scp.visible = false
	_show_message("СИСТЕМА ПИТАНИЯ ОТКЛЮЧЕНА. НАЙДИ КАРТУ ДОСТУПА.")

func _process(delta: float) -> void:
	if not game_started or paused or game_over or intro_sequence_running:
		return
	_update_scp(delta)
	_update_flashlight(delta)
	_update_hud(delta)
	if exit_door_open and player.global_position.z < -52.2:
		game_over = true
		player.set_move(Vector2.ZERO)
		_show_message("ОБЪЕКТ ПОКИНУЛ ЗОНУ. МИССИЯ ВЫПОЛНЕНА.")
		_show_end_screen(true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and game_started:
		_toggle_pause()
	elif event is InputEventMouseMotion and game_started and not paused and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		player.add_look_delta(event.relative)

func _build_menu() -> void:
	menu_layer = CanvasLayer.new()
	menu_layer.layer = 10
	add_child(menu_layer)
	menu_root = Control.new()
	menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(menu_root)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.004, 0.008, 0.014, 0.62)
	menu_root.add_child(shade)

	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margins.add_theme_constant_override("margin_left", 42)
	margins.add_theme_constant_override("margin_right", 42)
	margins.add_theme_constant_override("margin_top", 28)
	margins.add_theme_constant_override("margin_bottom", 28)
	menu_root.add_child(margins)

	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 42)
	margins.add_child(layout)

	var identity := VBoxContainer.new()
	identity.custom_minimum_size = Vector2(390, 0)
	identity.size_flags_vertical = Control.SIZE_EXPAND_FILL
	identity.add_theme_constant_override("separation", 12)
	layout.add_child(identity)

	var eyebrow := Label.new()
	eyebrow.text = "SCP FOUNDATION  /  SITE-19"
	eyebrow.add_theme_font_size_override("font_size", 15)
	eyebrow.add_theme_color_override("font_color", Color(0.35, 0.85, 0.88))
	identity.add_child(eyebrow)

	var logo := Label.new()
	logo.text = "SCP"
	logo.add_theme_font_size_override("font_size", 104)
	logo.add_theme_color_override("font_color", Color(0.91, 0.95, 0.96))
	identity.add_child(logo)

	var subtitle := Label.new()
	subtitle.text = "CONTAINMENT"
	subtitle.add_theme_font_size_override("font_size", 27)
	subtitle.add_theme_color_override("font_color", Color(0.24, 0.78, 0.82))
	identity.add_child(subtitle)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(250, 2)
	divider.color = Color(0.18, 0.68, 0.72, 0.9)
	identity.add_child(divider)

	menu_alert_label = Label.new()
	menu_alert_label.text = "●  CONTAINMENT BREACH"
	menu_alert_label.add_theme_font_size_override("font_size", 17)
	menu_alert_label.add_theme_color_override("font_color", Color(1.0, 0.27, 0.18))
	identity.add_child(menu_alert_label)

	var description := Label.new()
	description.text = "SITE-19  /  EMERGENCY PROTOCOL\n\nСвязь с охраной потеряна.\nСистема безопасности работает\nв аварийном режиме."
	description.add_theme_font_size_override("font_size", 18)
	description.add_theme_color_override("font_color", Color(0.70, 0.79, 0.83))
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	identity.add_child(description)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	identity.add_child(spacer)

	var footer := Label.new()
	footer.text = "AUTHORIZED PERSONNEL ONLY  •  BUILD 0.2"
	footer.add_theme_font_size_override("font_size", 11)
	footer.add_theme_color_override("font_color", Color(0.42, 0.50, 0.55))
	identity.add_child(footer)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.012, 0.025, 0.038, 0.94)
	panel_style.border_color = Color(0.12, 0.48, 0.55, 0.95)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 28
	panel_style.content_margin_right = 28
	panel_style.content_margin_top = 26
	panel_style.content_margin_bottom = 26
	panel.add_theme_stylebox_override("panel", panel_style)
	layout.add_child(panel)

	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	panel.add_child(actions)

	var menu_heading := Label.new()
	menu_heading.text = "ГЛАВНОЕ МЕНЮ"
	menu_heading.add_theme_font_size_override("font_size", 18)
	menu_heading.add_theme_color_override("font_color", Color(0.65, 0.79, 0.83))
	actions.add_child(menu_heading)

	_add_menu_button(actions, "НОВАЯ ИГРА", _show_role_select, "▶", true)
	_add_menu_button(actions, "СЕТЕВАЯ ИГРА", _show_network_menu, "◎", true)
	_add_menu_button(actions, "ПРОДОЛЖИТЬ", _continue_game, "↻", false)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	actions.add_child(grid)
	_add_menu_button(grid, "НАСТРОЙКИ", _show_settings, "⚙", false)
	_add_menu_button(grid, "УПРАВЛЕНИЕ", _show_controls, "⌖", false)
	_add_menu_button(grid, "ГРАФИКА", _toggle_graphics, "◈", false)
	_add_menu_button(grid, "СЛОЖНОСТЬ", _cycle_difficulty, "⚑", false)
	_add_menu_button(grid, "ОБ ИГРЕ", _show_about, "ⓘ", false)
	_add_menu_button(actions, "ВЫХОД", _exit_game, "⏻", false)
	_set_menu_button_label("ГРАФИКА", "ГРАФИКА: " + ["НИЗКАЯ", "СРЕДНЯЯ", "ВЫСОКАЯ", "УЛЬТРА"][graphics_quality])
	_set_menu_button_label("СЛОЖНОСТЬ", "СЛОЖНОСТЬ: " + ["ЛЁГКАЯ", "НОРМАЛЬНАЯ", "СЛОЖНАЯ"][difficulty])

	var status := Label.new()
	status.text = "SECURITY LEVEL: CRITICAL     //     ALL SECTORS LOCKED"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 10)
	status.add_theme_color_override("font_color", Color(0.42, 0.53, 0.58))
	actions.add_child(status)

func _add_menu_button(parent: Control, caption: String, action: Callable, symbol := "•", primary := false) -> void:
	var button := Button.new()
	button.name = "MenuButton_" + str(_menu_icon_index(caption))
	button.set_meta("menu_caption", caption)
	button.custom_minimum_size = Vector2(0, 64 if primary else 58)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 17 if primary else 14)
	button.add_theme_color_override("font_color", Color(0.92, 0.97, 0.98))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.035, 0.19, 0.22, 0.96) if primary else Color(0.035, 0.075, 0.09, 0.92)
	normal.border_color = Color(0.18, 0.78, 0.82, 0.95) if primary else Color(0.14, 0.30, 0.35, 0.9)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.06, 0.27, 0.30, 1.0) if primary else Color(0.055, 0.13, 0.15, 1.0)
	hover.border_color = Color(0.30, 0.95, 0.98, 1.0)
	button.add_theme_stylebox_override("hover", hover)
	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.02, 0.13, 0.16, 1.0)
	button.add_theme_stylebox_override("pressed", pressed)

	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(30, 30)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var atlas := load("res://Assets/UI/menu_icons.svg") as Texture2D
	if atlas:
		var frame := AtlasTexture.new()
		frame.atlas = atlas
		frame.region = Rect2(float(_menu_icon_index(caption) * 64), 0, 64, 64)
		icon.texture = frame
	row.add_child(icon)
	var label := Label.new()
	label.name = "MenuLabel"
	label.text = caption
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 17 if primary else 14)
	label.add_theme_color_override("font_color", Color(0.92, 0.97, 0.98))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	button.add_child(row)
	button.pressed.connect(action)
	parent.add_child(button)

func _menu_icon_index(caption: String) -> int:
	match caption:
		"НОВАЯ ИГРА": return 0
		"ПРОДОЛЖИТЬ": return 1
		"НАСТРОЙКИ": return 2
		"УПРАВЛЕНИЕ": return 3
		"ГРАФИКА": return 4
		"СЛОЖНОСТЬ": return 5
		"ОБ ИГРЕ": return 6
		"ВЫХОД": return 7
		"СЕТЕВАЯ ИГРА": return 8
	return 0

func _set_menu_button_label(caption: String, value: String) -> void:
	for item in menu_root.find_children("*", "Button", true, false):
		if item is Button and item.get_meta("menu_caption", "") == caption:
			var label := item.find_child("MenuLabel", true, false) as Label
			if label:
				label.text = value

func _continue_game() -> void:
	var save := ConfigFile.new()
	if save.load("user://savegame.cfg") != OK:
		_start_game()
		_show_message("СОХРАНЕНИЕ НЕ НАЙДЕНО. НАЧАТА НОВАЯ СМЕНА.")
		return
	_start_game()
	player.global_position = save.get_value("run", "player_position", Vector3(0, 0.1, 1.0))
	health = float(save.get_value("run", "health", 100.0))
	has_keycard = bool(save.get_value("run", "has_keycard", false))
	door_open = bool(save.get_value("run", "door_open", false))
	exit_door_open = bool(save.get_value("run", "exit_door_open", false))
	flashlight_battery = float(save.get_value("run", "flashlight_battery", 100.0))
	flashlight_on = bool(save.get_value("run", "flashlight_on", true))
	door.rotation.y = PI * 0.5 + deg_to_rad(90.0 if door_open else 0.0)
	exit_door.rotation.y = deg_to_rad(90.0 if exit_door_open else 0.0)
	flashlight.visible = flashlight_on
	_show_message("ПРОГРЕСС ВОССТАНОВЛЕН")

func _cycle_difficulty() -> void:
	difficulty = (difficulty + 1) % 3
	var labels := ["ЛЁГКАЯ", "НОРМАЛЬНАЯ", "СЛОЖНАЯ"]
	scp_speed = [0.85, 1.25, 1.75][difficulty]
	_set_menu_button_label("СЛОЖНОСТЬ", "СЛОЖНОСТЬ: " + labels[difficulty])
	var config := ConfigFile.new()
	config.load("user://settings.cfg")
	config.set_value("game", "difficulty", difficulty)
	config.save("user://settings.cfg")

func _show_about() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "ОБ ИГРЕ"
	dialog.dialog_text = "SCP: CONTAINMENT\nSITE-19 / SINGLE PLAYER SURVIVAL HORROR\n\nПроект находится в активной разработке.\nМодульное окружение: Quaternius, CC0 1.0."
	menu_root.add_child(dialog)
	dialog.popup_centered(Vector2i(460, 220))

func _exit_game() -> void:
	get_tree().quit()

func _start_game() -> void:
	game_started = true
	paused = false
	game_over = false
	health = [120.0, 100.0, 80.0][difficulty]
	scp_speed = [0.85, 1.25, 1.75][difficulty]
	damage_cooldown = 0.0
	has_keycard = false
	door_open = false
	exit_door_open = false
	flashlight_on = true
	flashlight_battery = 100.0
	player.global_position = Vector3(0, 0.1, 1.0)
	player.stamina = 100.0
	door.rotation.y = 0.0
	exit_door.rotation.y = 0.0
	scp.global_position = Vector3(0, 0, -17.0)
	flashlight.visible = true
	menu_layer.hide()
	hud_layer.show()
	player.visible = true
	player.set_process(true)
	player.set_physics_process(true)
	scp.visible = false
	_play_intro()

func _show_role_select() -> void:
	if is_instance_valid(role_dialog):
		role_dialog.queue_free()
	role_dialog = AcceptDialog.new()
	role_dialog.title = "ВЫБОР СТОРОНЫ / РОЛИ"
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 10)
	role_dialog.add_child(stack)
	var faction_label := Label.new()
	faction_label.text = "СТОРОНА"
	stack.add_child(faction_label)
	faction_select = OptionButton.new()
	faction_select.add_item("Сотрудник Фонда")
	faction_select.add_item("SCP")
	faction_select.add_item("D-класс")
	faction_select.item_selected.connect(_refresh_role_options)
	stack.add_child(faction_select)
	var role_caption := Label.new()
	role_caption.text = "РОЛЬ"
	stack.add_child(role_caption)
	role_select = OptionButton.new()
	stack.add_child(role_select)
	_refresh_role_options(0)
	var start := Button.new()
	start.text = "НАЧАТЬ СМЕНУ"
	start.custom_minimum_size = Vector2(0, 54)
	start.pressed.connect(func():
		var faction_index := faction_select.selected
		selected_faction = ["СОТРУДНИК", "SCP", "D-КЛАСС"][faction_index]
		selected_role = role_select.get_item_text(role_select.selected)
		if faction_index == 1:
			var scp_choices := ["SCP-173", "SCP-096", "SCP-049", "SCP-939"]
			selected_role = scp_choices[randi() % scp_choices.size()]
		elif faction_index == 2:
			selected_role = ["D-9341", "D-1123", "D-2048", "D-5090"][randi() % 4]
		role_dialog.hide()
		_start_game()
		_apply_selected_role()
	)
	stack.add_child(start)
	menu_root.add_child(role_dialog)
	role_dialog.popup_centered(Vector2i(520, 360))

func _refresh_role_options(index: int) -> void:
	if not is_instance_valid(role_select):
		return
	role_select.clear()
	var choices: Array[String]
	match index:
		0:
			choices = ["Охранник", "Доктор", "Учёный", "Исследователь D-класса", "Техник"]
		1:
			choices = ["Случайный SCP (173 / 096 / 049 / 939)"]
		2:
			choices = ["Случайный D-класс"]
	for choice in choices:
		role_select.add_item(choice)

func _apply_selected_role() -> void:
	if selected_faction == "SCP":
		scp.visible = false
		player.base_speed = 4.8
		objective_label.text = "РОЛЬ: " + selected_role + "  //  ПОКИНЬ КАМЕРУ СОДЕРЖАНИЯ"
		_show_message("ТЫ ИГРАЕШЬ ЗА " + selected_role + ". ИЩИ ВЫХОД И ИЗБЕГАЙ ОХРАНЫ.")
	elif selected_faction == "D-КЛАСС":
		player.base_speed = 4.4
		objective_label.text = "РОЛЬ: " + selected_role + "  //  ВЫЖИВИ И НАЙДИ ВЫХОД"
		_show_message("D-КЛАСС: ТЫ ОЧНУЛСЯ В ЗАКРЫТОМ СЕКТОРЕ. НАЙДИ СПОСОБ ВЫБРАТЬСЯ.")
	else:
		player.base_speed = 4.2
		objective_label.text = "РОЛЬ: " + selected_role + "  //  ВЫПОЛНЯЙ ПРОТОКОЛ ФОНДА"
		_show_message("РОЛЬ: " + selected_role + ". ПРОВЕРЬ ЗАДАНИЯ СЕКТОРА.")

func _show_network_menu() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "СЕТЕВАЯ ИГРА"
	dialog.dialog_text = "СЕТЕВОЙ РЕЖИМ ЕЩЁ НЕ ПОДКЛЮЧЁН К ПУБЛИЧНОМУ СЕРВЕРУ. Сейчас здесь нет настоящего списка серверов и синхронизации игроков. Кнопку оставил как отдельный пункт меню, но не буду притворяться, что онлайн уже работает."
	menu_root.add_child(dialog)
	dialog.popup_centered(Vector2i(600, 260))

func _show_settings() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "НАСТРОЙКИ"
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 14)
	dialog.add_child(stack)

	_add_setting_slider(stack, "ЧУВСТВИТЕЛЬНОСТЬ КАМЕРЫ", 0.001, 0.008, 0.0002, player.look_sensitivity, func(value: float): player.set_look_sensitivity(value))
	_add_setting_slider(stack, "ЯРКОСТЬ", 0.65, 1.4, 0.05, brightness, func(value: float):
		brightness = value
		_apply_game_settings()
		_save_game_settings()
	)
	_add_setting_slider(stack, "ГРОМКОСТЬ", 0.0, 1.0, 0.05, master_volume, func(value: float):
		master_volume = value
		_apply_game_settings()
		_save_game_settings()
	)

	var quality_label := Label.new()
	quality_label.text = "КАЧЕСТВО ГРАФИКИ"
	stack.add_child(quality_label)
	var quality := OptionButton.new()
	quality.add_item("НИЗКОЕ", 0)
	quality.add_item("СРЕДНЕЕ", 1)
	quality.add_item("ВЫСОКОЕ", 2)
	quality.add_item("УЛЬТРА", 3)
	quality.select(graphics_quality)
	quality.item_selected.connect(_set_graphics_quality)
	stack.add_child(quality)

	menu_root.add_child(dialog)
	dialog.popup_centered(Vector2i(500, 430))

func _add_setting_slider(parent: Control, caption: String, minimum: float, maximum: float, step: float, current: float, callback: Callable) -> void:
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation", 4)
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", 13)
	group.add_child(label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = current
	slider.custom_minimum_size = Vector2(400, 30)
	slider.value_changed.connect(callback)
	group.add_child(slider)
	parent.add_child(group)

func _load_game_settings() -> void:
	var config := ConfigFile.new()
	if config.load("user://settings.cfg") == OK:
		brightness = float(config.get_value("display", "brightness", 1.0))
		master_volume = float(config.get_value("audio", "master_volume", 0.8))
		graphics_quality = int(config.get_value("display", "graphics_quality", 2))
		difficulty = clampi(int(config.get_value("game", "difficulty", 1)), 0, 2)
	_apply_game_settings()

func _save_game_settings() -> void:
	var config := ConfigFile.new()
	config.load("user://settings.cfg")
	config.set_value("display", "brightness", brightness)
	config.set_value("display", "graphics_quality", graphics_quality)
	config.set_value("audio", "master_volume", master_volume)
	config.save("user://settings.cfg")

func _apply_game_settings() -> void:
	if is_instance_valid(world_environment) and world_environment.environment:
		world_environment.environment.adjustment_enabled = true
		world_environment.environment.adjustment_brightness = brightness
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(master_volume, 0.001)))
	var scales := [0.60, 0.75, 0.90, 1.0]
	get_viewport().scaling_3d_scale = scales[clampi(graphics_quality, 0, 3)]

func _set_graphics_quality(value: int) -> void:
	graphics_quality = clampi(value, 0, 3)
	graphics_high = graphics_quality >= 2
	_apply_game_settings()
	_save_game_settings()

func _toggle_graphics() -> void:
	graphics_quality = (graphics_quality + 1) % 4
	graphics_high = graphics_quality >= 2
	_apply_game_settings()
	_save_game_settings()
	var labels := ["НИЗКАЯ", "СРЕДНЯЯ", "ВЫСОКАЯ", "УЛЬТРА"]
	_set_menu_button_label("ГРАФИКА", "ГРАФИКА: " + labels[graphics_quality])

func _show_controls() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "УПРАВЛЕНИЕ"
	dialog.dialog_text = "ЛЕВАЯ СТОРОНА: ДВИЖЕНИЕ\nПРАВАЯ СТОРОНА: ПОВОРОТ КАМЕРЫ\nUSE: ПОДОБРАТЬ КАРТУ / ОТКРЫТЬ ДВЕРЬ\nLIGHT: ФОНАРИК\nCAM: ПЕРВОЕ / ТРЕТЬЕ ЛИЦО\nPAUSE: ПАУЗА"
	menu_root.add_child(dialog)
	dialog.popup_centered()

func _toggle_pause() -> void:
	if not game_started or game_over:
		return
	paused = not paused
	player.set_physics_process(not paused)
	if paused:
		_save_game()
		menu_layer.show()
		hud_layer.hide()
		_show_message("ПАУЗА")
	else:
		menu_layer.hide()
		hud_layer.show()

func _save_game() -> void:
	if not is_instance_valid(player):
		return
	var save := ConfigFile.new()
	save.set_value("run", "player_position", player.global_position)
	save.set_value("run", "health", health)
	save.set_value("run", "has_keycard", has_keycard)
	save.set_value("run", "door_open", door_open)
	save.set_value("run", "exit_door_open", exit_door_open)
	save.set_value("run", "flashlight_battery", flashlight_battery)
	save.set_value("run", "flashlight_on", flashlight_on)
	save.save("user://savegame.cfg")

func _return_to_menu() -> void:
	if not game_started:
		return
	_save_game()
	paused = true
	player.set_physics_process(false)
	player.set_move(Vector2.ZERO)
	menu_layer.show()
	hud_layer.hide()

func _show_end_screen(won: bool) -> void:
	menu_layer.show()
	hud_layer.hide()
	if is_instance_valid(menu_alert_label):
		menu_alert_label.text = "●  МИССИЯ ВЫПОЛНЕНА" if won else "●  СВЯЗЬ С ПЕРСОНАЛОМ ПОТЕРЯНА"
		menu_alert_label.add_theme_color_override("font_color", Color(0.25, 0.95, 0.55) if won else Color(1.0, 0.27, 0.18))
	for item in menu_root.find_children("*", "Button", true, false):
		if item is Button and item.get_meta("menu_caption", "") == "НОВАЯ ИГРА":
			_set_menu_button_label("НОВАЯ ИГРА", "ПОВТОРИТЬ МИССИЮ")
			item.set_meta("menu_caption", "ПОВТОРИТЬ МИССИЮ")
			for connection in item.pressed.get_connections():
				item.pressed.disconnect(connection.callable)
			item.pressed.connect(_restart_game)

func _build_facility() -> void:
	world_environment = WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.012, 0.019, 0.028)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.34, 0.43, 0.52)
	environment.ambient_light_energy = 0.58
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.12, 0.17, 0.22)
	environment.fog_density = 0.012
	world_environment.environment = environment
	add_child(world_environment)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-38, -28, 0)
	key_light.light_color = Color(0.66, 0.76, 0.86)
	key_light.light_energy = 0.32
	key_light.shadow_enabled = true
	add_child(key_light)
	var floor_mat := Color(0.10, 0.12, 0.14)
	add_child(_box(Vector3(0, -0.15, -24), Vector3(8, 0.3, 56), floor_mat))
	add_child(_visual_box(Vector3(0, 3.55, -24), Vector3(8.3, 0.2, 56), Color(0.055, 0.07, 0.085)))
	for z_mark in range(1, 13):
		add_child(_visual_box(Vector3(0, 0.012, -float(z_mark) * 4.0), Vector3(0.12, 0.025, 2.0), Color(0.20, 0.25, 0.28)))
	for side in [-1.0, 1.0]:
		add_child(_visual_box(Vector3(side * 3.98, 0.35, -25.0), Vector3(0.08, 0.12, 52.0), Color(0.12, 0.38, 0.42), true))
	add_child(_box(Vector3(4.15, 1.7, -2.5), Vector3(0.3, 3.4, 11.0), Color(0.17, 0.20, 0.22), false))
	add_child(_box(Vector3(4.15, 1.7, -22.0), Vector3(0.3, 3.4, 22.0), Color(0.17, 0.20, 0.22), false))
	add_child(_box(Vector3(4.15, 1.7, -42.0), Vector3(0.3, 3.4, 14.0), Color(0.17, 0.20, 0.22), false))
	add_child(_box(Vector3(-4.15, 1.7, -7.5), Vector3(0.3, 3.4, 17.0), Color(0.17, 0.20, 0.22), false))
	add_child(_box(Vector3(-4.15, 1.7, -26.0), Vector3(0.3, 3.4, 14.0), Color(0.17, 0.20, 0.22), false))
	add_child(_box(Vector3(-4.15, 1.7, -42.0), Vector3(0.3, 3.4, 14.0), Color(0.17, 0.20, 0.22), false))
	add_child(_box(Vector3(0, 1.7, 3.8), Vector3(8.3, 3.4, 0.3), Color(0.15, 0.18, 0.20), false))
	add_child(_box(Vector3(-2.85, 1.7, -20.0), Vector3(2.6, 3.4, 0.3), Color(0.15, 0.18, 0.20), false))
	add_child(_box(Vector3(2.85, 1.7, -20.0), Vector3(2.6, 3.4, 0.3), Color(0.15, 0.18, 0.20), false))
	add_child(_box(Vector3(-2.85, 1.7, -50.0), Vector3(2.6, 3.4, 0.3), Color(0.15, 0.18, 0.20), false))
	add_child(_box(Vector3(2.85, 1.7, -50.0), Vector3(2.6, 3.4, 0.3), Color(0.15, 0.18, 0.20), false))
	for z in [-3.0, -15.0, -24.0, -35.0, -45.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0, 3.05, z)
		lamp.light_color = Color(0.48, 0.65, 0.76)
		lamp.light_energy = 0.65
		lamp.omni_range = 7.0
		add_child(lamp)
		add_child(_visual_box(Vector3(0, 3.36, z), Vector3(1.7, 0.08, 0.55), Color(0.35, 0.55, 0.68), true))
		var alarm := OmniLight3D.new()
		alarm.position = Vector3(3.65, 2.8, z - 1.2)
		alarm.light_color = Color(0.8, 0.08, 0.035)
		alarm.light_energy = 0.45
		alarm.omni_range = 3.5
		add_child(alarm)
		add_child(_visual_box(Vector3(3.98, 2.8, z - 1.2), Vector3(0.08, 0.25, 0.45), Color(0.75, 0.04, 0.02), true))
	_build_side_room(1, "SECURITY CONTROL", Vector3(8.5, 0, -10.5), Color(0.10, 0.22, 0.25))
	_build_side_room(-1, "MEDICAL WING", Vector3(-8.5, 0, -18.0), Color(0.24, 0.12, 0.13))
	_build_side_room(1, "HEAVY CONTAINMENT", Vector3(8.5, 0, -38.5), Color(0.34, 0.12, 0.08))
	_build_side_room(-1, "POWER GENERATION", Vector3(-8.5, 0, -38.5), Color(0.10, 0.22, 0.34))
	_build_storage_room()
	_build_experiment_lab()
	_build_door()
	_build_exit()
	add_child(_box(Vector3(0, -0.15, -53.0), Vector3(8, 0.3, 6.5), Color(0.07, 0.09, 0.11)))
	_build_sign(Vector3(0, 2.45, -7.65), "AUTHORIZED PERSONNEL ONLY  •  SECTOR A")
	_build_sign(Vector3(0, 2.35, -19.65), "WARNING  •  CONTAINMENT BREACH")
	_build_sign(Vector3(0, 2.4, 2.0), "SITE-19  /  ADMINISTRATION BLOCK")
	_build_sign(Vector3(0, 2.4, -23.0), "CONTAINMENT ZONE  •  KEEP SILENT")
	_build_sign(Vector3(0, 2.4, -45.0), "EVACUATION ACCESS  •  AUTHORIZED PERSONNEL ONLY")
	_build_modular_dressing()

func _build_modular_dressing() -> void:
	if not ResourceLoader.exists(MODULAR_ASSET_ROOT + "Platforms/Platform_Metal.gltf"):
		push_warning("Quaternius modular asset pack is not installed; using fallback facility geometry.")
		return
	for z in [2.0, -2.0, -6.0, -10.0, -14.0, -18.0, -22.0, -26.0, -30.0, -34.0, -38.0, -42.0, -46.0, -50.0]:
		for x in [-2.0, 2.0]:
			_spawn_modular_asset("Platforms/Platform_Metal.gltf", Vector3(x, 0.018, z))
	for z in [1.0, -3.0, -7.0, -15.0, -19.0, -23.0, -27.0, -31.0, -39.0, -43.0, -47.0]:
		_spawn_modular_asset("Walls/WallAstra_Straight.gltf", Vector3(4.15, 0.0, z))
	for z in [1.0, -3.0, -7.0, -11.0, -15.0, -23.0, -27.0, -31.0, -39.0, -43.0, -47.0]:
		_spawn_modular_asset("Walls/WallAstra_Straight.gltf", Vector3(-4.15, 0.0, z))
	for x in [-10.0, 10.0]:
		for z in [-8.0, -12.0, -16.0, -20.0, -24.0, -28.0, -32.0, -36.0, -40.0, -44.0, -48.0]:
			_spawn_modular_asset("Platforms/Platform_Metal.gltf", Vector3(x, 0.018, z))
	_spawn_modular_asset("Props/Prop_Light_Wide.gltf", Vector3(8.5, 3.25, -10.5), 90.0)
	_spawn_modular_asset("Props/Prop_Vent_Big.gltf", Vector3(0.0, 3.15, -14.0))
	_spawn_modular_asset("Columns/Column_Pipes.gltf", Vector3(11.5, 0.0, -12.5), 0.0, 0.62)
	_spawn_modular_asset("Props/Prop_Light_Wide.gltf", Vector3(-8.5, 3.25, -18.0), 90.0)
	_spawn_modular_asset("Props/Prop_Vent_Big.gltf", Vector3(-8.5, 2.8, -20.0), 90.0)
	_spawn_modular_asset("Props/Prop_Crate3.gltf", Vector3(2.7, 0.0, -24.0))
	_spawn_modular_asset("Props/Prop_Crate4.gltf", Vector3(-2.7, 0.0, -24.0))
	_spawn_modular_asset("Props/Prop_Computer.gltf", Vector3(8.2, 0.0, -37.5), 180.0)
	_spawn_modular_asset("Props/Prop_Light_Wide.gltf", Vector3(8.5, 3.25, -38.5), 90.0)
	_spawn_modular_asset("Columns/Column_Pipes.gltf", Vector3(11.5, 0.0, -40.0), 0.0, 0.62)
	_spawn_modular_asset("Props/Prop_Crate3.gltf", Vector3(-8.5, 0.0, -37.5))
	_spawn_modular_asset("Props/Prop_Vent_Big.gltf", Vector3(-8.5, 2.8, -39.0), 90.0)

func _spawn_modular_asset(relative_path: String, target: Vector3, yaw_degrees := 0.0, uniform_scale := 1.0) -> Node3D:
	var resource_path := MODULAR_ASSET_ROOT + relative_path
	var packed := load(resource_path) as PackedScene
	if packed == null:
		push_warning("Could not load modular asset: " + resource_path)
		return null
	var holder := Node3D.new()
	var instance := packed.instantiate()
	holder.add_child(instance)
	add_child(holder)
	holder.rotation.y = deg_to_rad(yaw_degrees)
	holder.scale = Vector3.ONE * uniform_scale
	var bounds_state: Array = [false, AABB()]
	_collect_modular_bounds(instance, Transform3D.IDENTITY, bounds_state)
	if bool(bounds_state[0]):
		var bounds: AABB = bounds_state[1]
		var local_floor_center := Vector3(bounds.position.x + bounds.size.x * 0.5, bounds.position.y, bounds.position.z + bounds.size.z * 0.5)
		holder.position = target - holder.basis * local_floor_center
	else:
		holder.position = target
	return holder

func _collect_modular_bounds(node: Node, parent_transform: Transform3D, state: Array) -> void:
	var current_transform := parent_transform
	if node is Node3D:
		current_transform = parent_transform * (node as Node3D).transform
	if node is MeshInstance3D:
		var mesh_bounds: AABB = current_transform * (node as MeshInstance3D).get_aabb()
		if not bool(state[0]):
			state[0] = true
			state[1] = mesh_bounds
		else:
			var current_bounds: AABB = state[1]
			state[1] = current_bounds.merge(mesh_bounds)
	for child in node.get_children():
		_collect_modular_bounds(child, current_transform, state)

func _build_side_room(side: int, room_name: String, center: Vector3, accent: Color) -> void:
	var x := center.x
	var z := center.z
	add_child(_box(Vector3(x, -0.14, z), Vector3(7.8, 0.28, 8.0), Color(0.08, 0.10, 0.12), false))
	add_child(_box(Vector3(x + side * 3.9, 1.65, z), Vector3(0.25, 3.3, 8.0), Color(0.16, 0.19, 0.21), false))
	add_child(_box(Vector3(x, 1.65, z - 4.0), Vector3(7.8, 3.3, 0.25), Color(0.16, 0.19, 0.21), false))
	add_child(_box(Vector3(x, 1.65, z + 4.0), Vector3(7.8, 3.3, 0.25), Color(0.16, 0.19, 0.21), false))
	for wall_offset in [-2.0, 2.0]:
		_spawn_modular_asset("Walls/WallAstra_Straight.gltf", Vector3(x + side * 3.9, 0.0, z + wall_offset))
		_spawn_modular_asset("Walls/WallAstra_Straight.gltf", Vector3(x + wall_offset, 0.0, z - 4.0), 90.0)
		_spawn_modular_asset("Walls/WallAstra_Straight.gltf", Vector3(x + wall_offset, 0.0, z + 4.0), 90.0)
	var back_light := OmniLight3D.new()
	back_light.position = Vector3(x, 2.8, z)
	back_light.light_color = accent
	back_light.light_energy = 0.85
	back_light.omni_range = 8.0
	add_child(back_light)
	add_child(_visual_box(Vector3(x, 3.25, z), Vector3(2.0, 0.08, 0.7), accent, true))
	_build_sign(Vector3(x, 2.4, z - 3.65), room_name)
	if room_name.contains("SECURITY") or room_name.contains("POWER") or room_name.contains("HEAVY"):
		for i in range(3):
			_spawn_modular_asset("Props/Prop_Computer.gltf", Vector3(x - 1.8 + float(i) * 1.8, 0.0, z + 1.0), 180.0 if side > 0 else 0.0)
	else:
		_spawn_modular_asset("Props/Prop_Crate3.gltf", Vector3(x - 1.4, 0.0, z + 1.0))
		_spawn_modular_asset("Props/Prop_Crate4.gltf", Vector3(x + 1.4, 0.0, z + 1.0))

func _build_experiment_lab() -> void:
	# Sealed research chamber inside the medical wing, with a reinforced observation window.
	var center := Vector3(-8.5, 0.0, -18.0)
	add_child(_box(center + Vector3(0, 0.0, -1.5), Vector3(4.8, 0.24, 4.6), Color(0.07, 0.10, 0.12), false))
	add_child(_box(center + Vector3(0, 1.55, -3.55), Vector3(4.8, 3.1, 0.18), Color(0.12, 0.18, 0.22), false))
	add_child(_box(center + Vector3(-2.3, 1.55, -1.5), Vector3(0.18, 3.1, 4.2), Color(0.12, 0.18, 0.22), false))
	add_child(_box(center + Vector3(2.3, 1.55, -1.5), Vector3(0.18, 3.1, 4.2), Color(0.12, 0.18, 0.22), false))
	add_child(_visual_box(center + Vector3(0, 1.55, 0.58), Vector3(4.4, 2.55, 0.06), Color(0.12, 0.42, 0.48, 0.28), true))
	var glass := _visual_box(center + Vector3(0, 1.55, 0.52), Vector3(4.2, 2.45, 0.045), Color(0.12, 0.35, 0.42, 0.30), true)
	var glass_mat := glass.material_override as StandardMaterial3D
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	add_child(glass)
	add_child(_visual_box(center + Vector3(-1.3, 0.95, 2.0), Vector3(2.0, 0.12, 0.7), Color(0.16, 0.20, 0.23)))
	for i in range(3):
		var vial := _visual_box(center + Vector3(-1.8 + float(i) * 0.48, 1.22, 1.95), Vector3(0.18, 0.42, 0.18), [Color(0.15, 0.75, 0.85), Color(0.48, 0.85, 0.24), Color(0.72, 0.18, 0.22)][i], true)
		add_child(vial)
	var sign := Label3D.new()
	sign.text = "BIOHAZARD  /  SEALED TEST CHAMBER"
	sign.position = center + Vector3(0, 2.95, 0.68)
	sign.font_size = 18
	sign.modulate = Color(0.35, 0.9, 0.75)
	add_child(sign)
	var warning := Label3D.new()
	warning.text = "AIRLOCK  •  LEVEL 2"
	warning.position = center + Vector3(0, 2.25, 2.45)
	warning.font_size = 15
	warning.modulate = Color(0.9, 0.55, 0.2)
	add_child(warning)

func _build_storage_room() -> void:
	var x := 0.0
	var z := -24.0
	add_child(_box(Vector3(x, 0.0, z), Vector3(7.8, 0.3, 5.0), Color(0.09, 0.10, 0.11)))
	for side in [-1.0, 1.0]:
		for row in range(2):
			add_child(_visual_box(Vector3(side * 2.6, 0.8 + float(row) * 1.0, z + 0.5), Vector3(1.2, 0.9, 1.1), Color(0.25, 0.20, 0.14)))
	add_child(_visual_box(Vector3(0, 1.0, z + 1.0), Vector3(1.4, 1.8, 0.12), Color(0.16, 0.19, 0.21)))

func _visual_box(pos: Vector3, size: Vector3, color: Color, emissive := false) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.position = pos
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.7
	if emissive:
		material.emission_enabled = true
		material.emission = color * 0.6
	mesh_instance.material_override = material
	return mesh_instance

func _box(pos: Vector3, size: Vector3, color: Color, visible_mesh := true) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	if visible_mesh:
		body.add_child(_visual_box(Vector3.ZERO, size, color))
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	return body

func _build_door() -> void:
	# The main corridor is kept clear. The A-01 door belongs to the Security Control side bay.
	door = Node3D.new()
	door.name = "Door_Security_A01"
	door.position = Vector3(4.18, 0.0, -9.3)
	door.rotation.y = PI * 0.5
	add_child(door)
	var frame_color := Color(0.035, 0.055, 0.065)
	add_child(_box(Vector3(4.12, 1.5, -11.7), Vector3(0.30, 3.1, 0.18), frame_color))
	add_child(_box(Vector3(4.12, 1.5, -9.3), Vector3(0.30, 3.1, 0.18), frame_color))
	add_child(_box(Vector3(4.12, 3.02, -10.5), Vector3(0.30, 0.18, 2.95), frame_color))
	var panel := _visual_box(Vector3(1.2, 1.4, 0), Vector3(2.4, 2.8, 0.16), Color(0.16, 0.23, 0.27))
	var mat := panel.material_override as StandardMaterial3D
	mat.metallic = 0.78
	mat.roughness = 0.34
	door.add_child(panel)
	door.add_child(_visual_box(Vector3(1.2, 1.35, -0.095), Vector3(1.95, 0.10, 0.025), Color(0.12, 0.72, 0.78), true))
	var door_body := StaticBody3D.new()
	door_body.position = Vector3(1.2, 1.4, 0)
	door.add_child(door_body)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.4, 2.8, 0.18)
	collision.shape = shape
	door_body.add_child(collision)
	var label := Label3D.new()
	label.text = "SECURITY  /  A-01"
	label.position = Vector3(4.0, 2.45, -10.5)
	label.font_size = 24
	label.modulate = Color(0.25, 0.86, 0.92)
	add_child(label)

func _build_exit() -> void:
	exit_door = Node3D.new()
	exit_door.name = "ExitDoor"
	exit_door.position = Vector3(0, 0, -50.0)
	add_child(exit_door)
	var panel := _visual_box(Vector3(0, 1.4, 0), Vector3(2.4, 2.8, 0.18), Color(0.16, 0.22, 0.20))
	var material := panel.material_override as StandardMaterial3D
	material.metallic = 0.75
	exit_door.add_child(panel)
	add_child(_box(Vector3(-1.38, 1.5, -50.12), Vector3(0.18, 3.1, 0.25), Color(0.05, 0.07, 0.06)))
	add_child(_box(Vector3(1.38, 1.5, -50.12), Vector3(0.18, 3.1, 0.25), Color(0.05, 0.07, 0.06)))
	add_child(_box(Vector3(0, 2.98, -50.12), Vector3(2.8, 0.18, 0.25), Color(0.05, 0.07, 0.06)))
	var door_body := StaticBody3D.new()
	door_body.position.y = 1.4
	exit_door.add_child(door_body)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.4, 2.8, 0.18)
	collision.shape = shape
	door_body.add_child(collision)
	var label := Label3D.new()
	label.text = "EXIT  /  CONTAINMENT GATE"
	label.position = Vector3(0, 2.0, 0.22)
	label.font_size = 28
	label.modulate = Color(0.25, 0.9, 0.55)
	exit_door.add_child(label)

func _build_sign(pos: Vector3, value: String) -> void:
	var sign := Label3D.new()
	sign.text = value
	sign.position = pos
	sign.font_size = 22
	sign.modulate = Color(0.62, 0.72, 0.78)
	add_child(sign)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.1, 1.0)
	player.set_script(load("res://player.gd"))
	add_child(player)
	flashlight = SpotLight3D.new()
	flashlight.position = Vector3(0, 0, -0.12)
	flashlight.light_color = Color(0.78, 0.88, 1.0)
	flashlight.light_energy = 2.4
	flashlight.spot_range = 17.0
	flashlight.spot_angle = 34.0
	player.camera.add_child(flashlight)

func _build_keycard() -> void:
	var card := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.55, 0.035, 0.85)
	card.mesh = mesh
	card.position = Vector3(1.4, 0.12, -4.6)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.05, 0.65, 0.78)
	material.metallic = 0.35
	material.emission_enabled = true
	material.emission = Color(0.02, 0.18, 0.22)
	card.material_override = material
	card.name = "Keycard"
	add_child(card)
	var text_3d := Label3D.new()
	text_3d.text = "LEVEL 1"
	text_3d.position = Vector3(1.4, 0.3, -4.6)
	text_3d.font_size = 24
	text_3d.modulate = Color(0.3, 0.9, 1.0)
	add_child(text_3d)

func _build_scp() -> void:
	scp = Node3D.new()
	scp.name = "SCP_173"
	scp.position = Vector3(0, 0, -17.0)
	add_child(scp)
	var body := _visual_box(Vector3(0, 1.05, 0), Vector3(0.72, 1.25, 0.48), Color(0.55, 0.48, 0.38))
	scp.add_child(body)
	var head := _visual_box(Vector3(0, 1.92, 0), Vector3(0.58, 0.62, 0.55), Color(0.68, 0.59, 0.48))
	scp.add_child(head)
	var face := _visual_box(Vector3(0, 1.98, -0.29), Vector3(0.32, 0.12, 0.035), Color(0.55, 0.04, 0.025, 1.0), true)
	scp.add_child(face)
	for side in [-1.0, 1.0]:
		scp.add_child(_visual_box(Vector3(side * 0.48, 0.95, 0), Vector3(0.2, 0.95, 0.22), Color(0.48, 0.41, 0.34)))
		scp.add_child(_visual_box(Vector3(side * 0.2, 0.32, 0), Vector3(0.23, 0.65, 0.25), Color(0.42, 0.36, 0.31)))
	var collision := StaticBody3D.new()
	var shape_node := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 2.1
	shape_node.shape = shape
	shape_node.position.y = 1.05
	collision.add_child(shape_node)
	scp.add_child(collision)

func _update_scp(delta: float) -> void:
	var to_player := player.global_position - scp.global_position
	var distance := to_player.length()
	var camera_forward: Vector3 = -player.camera.global_transform.basis.z
	var to_scp: Vector3 = (scp.global_position + Vector3.UP - player.camera.global_position).normalized()
	var watched: bool = camera_forward.dot(to_scp) > 0.52 and distance < 18.0
	if not watched and distance > 1.8:
		var direction := Vector3(to_player.x, 0, to_player.z).normalized()
		scp.global_position += direction * scp_speed * delta
		scp.look_at(Vector3(player.global_position.x, scp.global_position.y, player.global_position.z), Vector3.UP)
	if distance < 2.0:
		damage_cooldown -= delta
		if damage_cooldown <= 0.0:
			health = maxf(0.0, health - 18.0)
			damage_cooldown = 1.0
			_show_message("SCP-173 СЛИШКОМ БЛИЗКО!")
	if health <= 0.0:
		game_over = true
		player.set_move(Vector2.ZERO)
		_show_message("ТЫ ПОГИБ. SCP-173 ДОБРАЛСЯ ДО ТЕБЯ.")
		_show_end_screen(false)

func _update_flashlight(delta: float) -> void:
	if flashlight_on and flashlight_battery > 0.0:
		flashlight_battery = maxf(0.0, flashlight_battery - delta * 2.2)
		if flashlight_battery <= 0.0:
			flashlight_on = false
			flashlight.visible = false
			_show_message("БАТАРЕЯ ФОНАРИКА РАЗРЯЖЕНА")

func _update_hud(_delta: float) -> void:
	var card_text := "КАРТА: ЕСТЬ" if has_keycard else "КАРТА: НЕТ"
	var light_text := "ФОНАРЬ: %d%%" % int(flashlight_battery)
	status_label.text = "SCP FOUNDATION  //  HP %d  //  STAMINA %d%%  //  %s  //  %s" % [int(health), int(player.stamina), card_text, light_text]
	_update_map_marker()
	objective_label.text = "ЦЕЛЬ: ДОЙДИ ДО ВЫХОДА" if door_open else ("ЦЕЛЬ: ОТКРОЙ ДВЕРЬ A-01" if has_keycard else "ЦЕЛЬ: НАЙДИ ГОЛУБУЮ КАРТУ")

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 2
	add_child(canvas)
	hud_layer = canvas
	touch_icon_atlas = load("res://Assets/UI/touch_icons.svg") as Texture2D

	var bg := ColorRect.new()
	bg.color = Color(0.015, 0.02, 0.025, 0.82)
	bg.position = Vector2(12, 12)
	bg.size = Vector2(650, 42)
	canvas.add_child(bg)
	status_label = Label.new()
	status_label.position = Vector2(22, 21)
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color(0.75, 0.85, 0.9))
	canvas.add_child(status_label)
	objective_label = Label.new()
	objective_label.position = Vector2(20, 62)
	objective_label.add_theme_font_size_override("font_size", 17)
	objective_label.add_theme_color_override("font_color", Color(0.3, 0.85, 0.95))
	canvas.add_child(objective_label)
	message_label = Label.new()
	message_label.position = Vector2(20, 94)
	message_label.size = Vector2(700, 42)
	message_label.add_theme_font_size_override("font_size", 16)
	message_label.add_theme_color_override("font_color", Color(0.95, 0.35, 0.22))
	canvas.add_child(message_label)

	# Right-side circular action cluster. The left half stays free for the joystick.
	_add_action(canvas, "USE", Vector2(-105, -125), _interact, 0)
	_add_hold_action(canvas, "RUN", Vector2(-185, -72), true, 5)
	_add_hold_action(canvas, "CROUCH", Vector2(-185, -166), false, 6)
	_add_action(canvas, "LIGHT", Vector2(-105, -220), _toggle_flashlight, 1)
	_add_action(canvas, "CAM", Vector2(-25, -125), _toggle_camera, 2)
	_add_corner_action(canvas, "MAP", Vector2(-96, 14), _toggle_map, 3)
	_add_corner_action(canvas, "PAUSE", Vector2(-18, 14), _toggle_pause, 4)
	_build_map(canvas)
	_build_intro_overlay(canvas)

func _build_intro_overlay(canvas: CanvasLayer) -> void:
	intro_layer = Control.new()
	intro_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_layer.visible = false
	intro_layer.z_index = 80
	canvas.add_child(intro_layer)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.005, 0.009, 0.014, 0.96)
	intro_layer.add_child(shade)
	intro_label = Label.new()
	intro_label.anchor_left = 0.10
	intro_label.anchor_top = 0.25
	intro_label.anchor_right = 0.90
	intro_label.anchor_bottom = 0.75
	intro_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	intro_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_label.add_theme_font_size_override("font_size", 28)
	intro_label.add_theme_color_override("font_color", Color(0.78, 0.90, 0.94))
	intro_layer.add_child(intro_label)
	var skip := Button.new()
	skip.text = "ПРОПУСТИТЬ  »"
	skip.anchor_left = 1.0
	skip.anchor_right = 1.0
	skip.offset_left = -190
	skip.offset_right = -24
	skip.offset_top = 24
	skip.offset_bottom = 78
	skip.pressed.connect(_skip_intro)
	intro_layer.add_child(skip)

func _play_intro() -> void:
	intro_sequence_running = true
	player.set_physics_process(false)
	intro_layer.show()
	var scenes := [
		"03:17  /  SITE-19\n\nТы выходишь на ночную смену. Внутренний сектор должен быть пуст.",
		"ТРЕВОГА  /  СЕКТОР A\n\nПитание пропало. Камеры погасли. По внутренней связи слышен неизвестный голос.",
		"ПРОТОКОЛ ЭВАКУАЦИИ\n\nНайди карту доступа, восстанови питание и доберись до эвакуационного шлюза. Не смотри в темноту слишком долго."
	]
	for scene_text in scenes:
		if not intro_sequence_running:
			break
		intro_label.text = scene_text
		await get_tree().create_timer(2.8).timeout
	if intro_sequence_running:
		_skip_intro()

func _skip_intro() -> void:
	intro_sequence_running = false
	if is_instance_valid(intro_layer):
		intro_layer.hide()
	if is_instance_valid(player):
		player.set_physics_process(true)
	if is_instance_valid(scp):
		scp.visible = true
	_show_message("СИСТЕМА ПИТАНИЯ ОТКЛЮЧЕНА. НАЙДИ КАРТУ ДОСТУПА.")

func _build_map(canvas: CanvasLayer) -> void:
	map_panel = PanelContainer.new()
	map_panel.anchor_left = 0.5
	map_panel.anchor_top = 0.5
	map_panel.anchor_right = 0.5
	map_panel.anchor_bottom = 0.5
	map_panel.offset_left = -350
	map_panel.offset_top = -285
	map_panel.offset_right = 350
	map_panel.offset_bottom = 285
	map_panel.visible = false
	canvas.add_child(map_panel)
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color(0.015, 0.025, 0.035, 0.96)
	frame.border_color = Color(0.15, 0.62, 0.68)
	frame.set_border_width_all(2)
	frame.content_margin_left = 8
	frame.content_margin_right = 8
	frame.content_margin_top = 8
	frame.content_margin_bottom = 8
	map_panel.add_theme_stylebox_override("panel", frame)
	var map := Control.new()
	map.custom_minimum_size = Vector2(680, 550)
	map_panel.add_child(map)
	var title := Label.new()
	title.text = "SITE-19  /  MAP"
	title.position = Vector2(8, 4)
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.25, 0.85, 0.9))
	map.add_child(title)
	# Expanded Site-19 schematic with connected sectors and side wings.
	_add_map_block(map, Vector2(300, 58), Vector2(72, 430), Color(0.18, 0.25, 0.29))
	_add_map_block(map, Vector2(385, 82), Vector2(235, 145), Color(0.10, 0.27, 0.31))
	_add_map_block(map, Vector2(52, 150), Vector2(235, 145), Color(0.28, 0.15, 0.17))
	_add_map_block(map, Vector2(145, 315), Vector2(142, 135), Color(0.28, 0.22, 0.12))
	_add_map_block(map, Vector2(385, 345), Vector2(235, 145), Color(0.30, 0.13, 0.09))
	_add_map_block(map, Vector2(52, 345), Vector2(235, 145), Color(0.10, 0.20, 0.31))
	_add_map_block(map, Vector2(300, 110), Vector2(85, 26), Color(0.18, 0.25, 0.29))
	_add_map_block(map, Vector2(287, 200), Vector2(98, 26), Color(0.18, 0.25, 0.29))
	_add_map_block(map, Vector2(287, 390), Vector2(98, 26), Color(0.18, 0.25, 0.29))
	_add_map_block(map, Vector2(300, 488), Vector2(72, 38), Color(0.12, 0.48, 0.27))
	var legend := Label.new()
	legend.text = "SITE-19  //  SCHEMATIC     GREEN: YOU     RED: RESTRICTED"
	legend.position = Vector2(14, 520)
	legend.add_theme_font_size_override("font_size", 11)
	legend.add_theme_color_override("font_color", Color(0.65, 0.75, 0.78))
	map.add_child(legend)
	_add_map_label(map, "SECURITY CONTROL", Vector2(410, 145))
	_add_map_label(map, "MEDICAL / LAB", Vector2(72, 210))
	_add_map_label(map, "STORAGE", Vector2(170, 375))
	_add_map_label(map, "HEAVY CONTAINMENT", Vector2(410, 410))
	_add_map_label(map, "POWER", Vector2(85, 410))
	map_marker = ColorRect.new()
	map_marker.size = Vector2(10, 10)
	map_marker.color = Color(0.25, 1.0, 0.65)
	map.add_child(map_marker)

func _add_map_label(parent: Control, value: String, position: Vector2) -> void:
	var label := Label.new()
	label.text = value
	label.position = position
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", Color(0.76, 0.84, 0.87))
	parent.add_child(label)

func _add_map_block(parent: Control, pos: Vector2, block_size: Vector2, color: Color) -> void:
	var block := ColorRect.new()
	block.position = pos
	block.size = block_size
	block.color = color
	parent.add_child(block)

func _update_map_marker() -> void:
	if not is_instance_valid(map_marker) or not is_instance_valid(player):
		return
	var px := clampf(336.0 + player.global_position.x * 25.0, 20.0, 650.0)
	var py := clampf(70.0 + (3.0 - player.global_position.z) * 8.0, 60.0, 505.0)
	map_marker.position = Vector2(px - 5.0, py - 5.0)

func _toggle_map() -> void:
	if is_instance_valid(map_panel):
		map_panel.visible = not map_panel.visible

func _add_button(canvas: CanvasLayer, title: String, offset: Vector2, key: String) -> void:
	var button := Button.new()
	button.text = title
	button.size = Vector2(70, 70)
	button.position = Vector2(20, 0) + offset
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.modulate = Color(0.8, 0.9, 1.0, 0.82)
	button.button_down.connect(func(): _set_move(key, true))
	button.button_up.connect(func(): _set_move(key, false))
	canvas.add_child(button)

func _style_touch_button(button: Button, icon_index: int) -> void:
	button.text = ""
	button.size = Vector2(70, 70)
	button.custom_minimum_size = Vector2(70, 70)
	button.focus_mode = Control.FOCUS_NONE
	button.modulate = Color(0.82, 0.94, 1.0, 0.94)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.015, 0.055, 0.075, 0.78)
	normal.border_color = Color(0.16, 0.68, 0.76, 0.95)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(35)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.04, 0.25, 0.29, 0.95)
	pressed.border_color = Color(0.40, 0.95, 1.0, 1.0)
	button.add_theme_stylebox_override("pressed", pressed)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.025, 0.12, 0.15, 0.95)
	button.add_theme_stylebox_override("hover", hover)
	if touch_icon_atlas:
		var frame := AtlasTexture.new()
		frame.atlas = touch_icon_atlas
		frame.region = Rect2(float(icon_index) * 64.0, 0.0, 64.0, 64.0)
		var icon := TextureRect.new()
		icon.texture = frame
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 13
		icon.offset_top = 13
		icon.offset_right = -13
		icon.offset_bottom = -13
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(icon)

func _add_hold_action(canvas: CanvasLayer, title: String, offset: Vector2, sprint: bool, icon_index: int) -> void:
	var button := Button.new()
	button.name = "Touch_" + title
	button.anchor_left = 1.0
	button.anchor_top = 1.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	_style_touch_button(button, icon_index)
	if sprint:
		button.button_down.connect(func(): player.set_sprinting(true))
		button.button_up.connect(func(): player.set_sprinting(false))
	else:
		button.button_down.connect(func(): player.set_crouching(true))
		button.button_up.connect(func(): player.set_crouching(false))
	canvas.add_child(button)

func _add_corner_action(canvas: CanvasLayer, title: String, offset: Vector2, callback: Callable, icon_index: int) -> void:
	var button := Button.new()
	button.name = "Touch_" + title
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 0.0
	button.anchor_bottom = 0.0
	button.position = offset
	button.size = Vector2(58, 58)
	button.custom_minimum_size = Vector2(58, 58)
	_style_touch_button(button, icon_index)
	button.pressed.connect(callback)
	canvas.add_child(button)

func _add_action(canvas: CanvasLayer, title: String, offset: Vector2, callback: Callable, icon_index: int) -> void:
	var button := Button.new()
	button.name = "Touch_" + title
	button.anchor_left = 1.0
	button.anchor_top = 1.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	_style_touch_button(button, icon_index)
	button.pressed.connect(callback)
	canvas.add_child(button)

func _set_move(key: String, pressed: bool) -> void:
	move_buttons[key] = pressed
	var x := float(move_buttons.get("right", false)) - float(move_buttons.get("left", false))
	var y := float(move_buttons.get("back", false)) - float(move_buttons.get("forward", false))
	if is_instance_valid(player):
		player.set_move(Vector2(x, y))

func _interact() -> void:
	if game_over:
		return
	if not has_keycard and player.global_position.distance_to(Vector3(1.4, 0, -4.6)) < 2.0:
		has_keycard = true
		var card := get_node_or_null("Keycard")
		if card:
			card.queue_free()
		for node in get_children():
			if node is Label3D and node.text == "LEVEL 1":
				node.queue_free()
		_show_message("КАРТА УРОВНЯ 1 ПОЛУЧЕНА")
		return
	if player.global_position.distance_to(Vector3(4.35, 0, -10.5)) < 3.2:
		if not has_keycard:
			_show_message("ДОСТУП ЗАПРЕЩЁН. НУЖНА КАРТА УРОВНЯ 1.")
			return
		door_open = not door_open
		door.rotation.y = PI * 0.5 + deg_to_rad(90 if door_open else 0)
		_show_message("ДВЕРЬ A-01 ОТКРЫТА" if door_open else "ДВЕРЬ A-01 ЗАКРЫТА")
	elif player.global_position.distance_to(Vector3(0, 0, -48.5)) < 3.5:
		if not door_open:
			_show_message("СНАЧАЛА ОТКРОЙ ВНУТРЕННЮЮ ДВЕРЬ A-01")
			return
		exit_door_open = not exit_door_open
		exit_door.rotation.y = deg_to_rad(90 if exit_door_open else 0)
		_show_message("ВЫХОД ОТКРЫТ. БЕГИ НАРУЖУ!" if exit_door_open else "ВЫХОД ЗАКРЫТ")
	elif player.global_position.distance_to(Vector3(-8.5, 0, -18.0)) < 4.0:
		if selected_faction == "СОТРУДНИК" and selected_role == "Учёный":
			chamber_active = not chamber_active
			science_vials += 1
			_show_message("КАМЕРА: " + ("ТЕСТ ЗАПУЩЕН" if chamber_active else "ТЕСТ ОСТАНОВЛЕН") + "  //  ОБРАЗЦОВ: " + str(science_vials))
		elif selected_faction == "D-КЛАСС":
			_show_message("ГЕРМОКАМЕРА: ДОЖДИСЬ РАЗРЕШЕНИЯ ИССЛЕДОВАТЕЛЯ.")
		else:
			_show_message("ЛАБОРАТОРИЯ: НУЖЕН ДОПУСК ИССЛЕДОВАТЕЛЯ УРОВНЯ 2.")
	else:
		_show_message("ПОДОЙДИ К КАРТЕ, ДВЕРИ ИЛИ ЛАБОРАТОРИИ")

func _toggle_flashlight() -> void:
	if flashlight_battery <= 0.0:
		_show_message("БАТАРЕЯ РАЗРЯЖЕНА")
		return
	flashlight_on = not flashlight_on
	flashlight.visible = flashlight_on
	_show_message("ФОНАРИК ВКЛЮЧЁН" if flashlight_on else "ФОНАРИК ВЫКЛЮЧЕН")

func _toggle_camera() -> void:
	player.toggle_camera()
	_show_message("КАМЕРА: ВИД СО СПИНЫ" if player.third_person else "КАМЕРА: ОТ ПЕРВОГО ЛИЦА")

func _show_message(value: String) -> void:
	if is_instance_valid(message_label):
		message_label.text = value

func _restart_game() -> void:
	get_tree().reload_current_scene()
