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
var scp: Node3D
var scp_speed := 1.25
var message_label: Label
var status_label: Label
var objective_label: Label
var flashlight: SpotLight3D
var move_buttons: Dictionary = {}

func _ready() -> void:
	_build_facility()
	_build_player()
	_build_scp()
	_build_keycard()
	_build_hud()
	_show_message("СИСТЕМА ПИТАНИЯ ОТКЛЮЧЕНА. НАЙДИ КАРТУ ДОСТУПА.")

func _process(delta: float) -> void:
	if game_over:
		return
	_update_scp(delta)
	_update_flashlight(delta)
	_update_hud(delta)
	if exit_door_open and player.global_position.z < -30.2:
		game_over = true
		player.set_move(Vector2.ZERO)
		_show_message("ОБЪЕКТ ПОКИНУЛ ЗОНУ. МИССИЯ ВЫПОЛНЕНА.")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		player.add_look_delta(event.relative)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		player.add_look_delta(event.relative)

func _build_facility() -> void:
	add_child(_box(Vector3(0, -0.15, -12), Vector3(8, 0.3, 32), Color(0.10, 0.12, 0.14)))
	for x in [-4.15, 4.15]:
		add_child(_box(Vector3(x, 1.7, -14.5), Vector3(0.3, 3.4, 38), Color(0.17, 0.20, 0.22)))
	for z in [3.8, -8.0, -20.0]:
		add_child(_box(Vector3(0, 1.7, z), Vector3(8.3, 3.4, 0.3), Color(0.15, 0.18, 0.20)))
	for z in [-3.0, -15.0, -24.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0, 3.05, z)
		lamp.light_color = Color(0.48, 0.65, 0.76)
		lamp.light_energy = 0.65
		lamp.omni_range = 7.0
		add_child(lamp)
		var panel := _visual_box(Vector3(0, 3.36, z), Vector3(1.7, 0.08, 0.55), Color(0.35, 0.55, 0.68), true)
		add_child(panel)
	_build_door()
	_build_exit()
	add_child(_box(Vector3(0, -0.15, -31.0), Vector3(8, 0.3, 6.5), Color(0.07, 0.09, 0.11)))
	_build_sign(Vector3(0, 2.45, -7.65), "AUTHORIZED PERSONNEL ONLY  •  SECTOR A")
	_build_sign(Vector3(0, 2.35, -19.65), "WARNING  •  CONTAINMENT BREACH")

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

func _box(pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.add_child(_visual_box(Vector3.ZERO, size, color))
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	return body

func _build_door() -> void:
	door = Node3D.new()
	door.position = Vector3(0, 0, -8.0)
	add_child(door)
	var panel := _visual_box(Vector3(0, 1.4, 0), Vector3(2.4, 2.8, 0.18), Color(0.20, 0.26, 0.29))
	var mat := panel.material_override as StandardMaterial3D
	mat.metallic = 0.7
	door.add_child(panel)
	var frame_color := Color(0.06, 0.08, 0.10)
	add_child(_box(Vector3(-1.38, 1.5, -8.12), Vector3(0.18, 3.1, 0.25), frame_color))
	add_child(_box(Vector3(1.38, 1.5, -8.12), Vector3(0.18, 3.1, 0.25), frame_color))
	add_child(_box(Vector3(0, 2.98, -8.12), Vector3(2.8, 0.18, 0.25), frame_color))
	var door_body := StaticBody3D.new()
	door_body.position.y = 1.4
	door.add_child(door_body)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.4, 2.8, 0.18)
	collision.shape = shape
	door_body.add_child(collision)
	var label := Label3D.new()
	label.text = "A-01  /  KEYCARD REQUIRED"
	label.position = Vector3(0, 2.0, 0.22)
	label.font_size = 30
	label.modulate = Color(0.9, 0.18, 0.12)
	door.add_child(label)

func _build_exit() -> void:
	exit_door = Node3D.new()
	exit_door.name = "ExitDoor"
	exit_door.position = Vector3(0, 0, -27.8)
	add_child(exit_door)
	var panel := _visual_box(Vector3(0, 1.4, 0), Vector3(2.4, 2.8, 0.18), Color(0.16, 0.22, 0.20))
	var material := panel.material_override as StandardMaterial3D
	material.metallic = 0.75
	exit_door.add_child(panel)
	add_child(_box(Vector3(-1.38, 1.5, -27.92), Vector3(0.18, 3.1, 0.25), Color(0.05, 0.07, 0.06)))
	add_child(_box(Vector3(1.38, 1.5, -27.92), Vector3(0.18, 3.1, 0.25), Color(0.05, 0.07, 0.06)))
	add_child(_box(Vector3(0, 2.98, -27.92), Vector3(2.8, 0.18, 0.25), Color(0.05, 0.07, 0.06)))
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
	status_label.text = "SCP FOUNDATION  //  HP %d  //  %s  //  %s" % [int(health), card_text, light_text]
	objective_label.text = "ЦЕЛЬ: ДОЙДИ ДО ВЫХОДА" if door_open else ("ЦЕЛЬ: ОТКРОЙ ДВЕРЬ A-01" if has_keycard else "ЦЕЛЬ: НАЙДИ ГОЛУБУЮ КАРТУ")

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var bg := ColorRect.new()
	bg.color = Color(0.015, 0.02, 0.025, 0.88)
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
	_add_button(canvas, "▲", Vector2(105, -155), "forward")
	_add_button(canvas, "▼", Vector2(105, -65), "back")
	_add_button(canvas, "◀", Vector2(15, -110), "left")
	_add_button(canvas, "▶", Vector2(195, -110), "right")
	_add_action(canvas, "USE", Vector2(-175, -105), _interact)
	_add_action(canvas, "LIGHT", Vector2(-175, -190), _toggle_flashlight)
	_add_action(canvas, "CAM", Vector2(-175, -275), _toggle_camera)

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

func _set_move(key: String, pressed: bool) -> void:
	move_buttons[key] = pressed
	var x := float(move_buttons.get("right", false)) - float(move_buttons.get("left", false))
	var y := float(move_buttons.get("back", false)) - float(move_buttons.get("forward", false))
	if is_instance_valid(player):
		player.set_move(Vector2(x, y))

func _add_action(canvas: CanvasLayer, title: String, offset: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = title
	button.size = Vector2(105, 64)
	button.position = Vector2(-125, 0) + offset
	button.anchor_left = 1.0
	button.anchor_top = 1.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.modulate = Color(0.85, 0.95, 1.0, 0.88)
	button.pressed.connect(callback)
	canvas.add_child(button)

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
	if player.global_position.distance_to(Vector3(0, 0, -7.5)) < 3.5:
		if not has_keycard:
			_show_message("ДОСТУП ЗАПРЕЩЁН. НУЖНА КАРТА УРОВНЯ 1.")
			return
		door_open = not door_open
		door.rotation.y = deg_to_rad(90 if door_open else 0)
		_show_message("ДВЕРЬ A-01 ОТКРЫТА" if door_open else "ДВЕРЬ A-01 ЗАКРЫТА")
	elif player.global_position.distance_to(Vector3(0, 0, -26.5)) < 3.5:
		if not door_open:
			_show_message("СНАЧАЛА ОТКРОЙ ВНУТРЕННЮЮ ДВЕРЬ A-01")
			return
		exit_door_open = not exit_door_open
		exit_door.rotation.y = deg_to_rad(90 if exit_door_open else 0)
		_show_message("ВЫХОД ОТКРЫТ. БЕГИ НАРУЖУ!" if exit_door_open else "ВЫХОД ЗАКРЫТ")
	else:
		_show_message("ПОДОЙДИ БЛИЖЕ К КАРТЕ ИЛИ ДВЕРИ")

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
