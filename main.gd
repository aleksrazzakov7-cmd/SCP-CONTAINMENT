extends Node3D

var player: CharacterBody3D
var door: Node3D
var door_open := false
var message_label: Label
var status_label: Label
var look_touch := -1
var last_touch := Vector2.ZERO
var move_vector := Vector2.ZERO
var move_buttons: Dictionary = {}

func _ready() -> void:
	_build_facility()
	_build_player()
	_build_hud()
	_show_message("СЕКТОР A • СИСТЕМА АВАРИЙНОГО ПИТАНИЯ ОТКЛЮЧЕНА")

func _build_facility() -> void:
	var floor := _box(Vector3(0, -0.15, -12), Vector3(8, 0.3, 32), Color(0.12, 0.14, 0.16))
	add_child(floor)
	for x in [-4.15, 4.15]:
		var wall := _box(Vector3(x, 1.7, -12), Vector3(0.3, 3.4, 32), Color(0.20, 0.23, 0.25))
		add_child(wall)
	for z in [3.8, -8.0, -20.0, -27.8]:
		var end_wall := _box(Vector3(0, 1.7, z), Vector3(8.3, 3.4, 0.3), Color(0.18, 0.20, 0.22))
		add_child(end_wall)
	for z in [-3.0, -15.0, -24.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(0, 3.05, z)
		lamp.light_color = Color(0.55, 0.72, 0.82)
		lamp.light_energy = 1.1
		lamp.omni_range = 9.0
		add_child(lamp)
		var panel := _box(Vector3(0, 3.36, z), Vector3(1.7, 0.08, 0.55), Color(0.55, 0.72, 0.82))
		add_child(panel)
		var mesh := panel.get_child(0) as MeshInstance3D
		var glow := StandardMaterial3D.new()
		glow.albedo_color = Color(0.48, 0.72, 0.86)
		glow.emission_enabled = true
		glow.emission = Color(0.28, 0.55, 0.72)
		mesh.material_override = glow
	_build_door()
	_build_sign(Vector3(0, 2.45, -7.65), "AUTHORIZED PERSONNEL ONLY  •  SECTOR A")

func _box(pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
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
	var panel := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.4, 2.8, 0.18)
	panel.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.22, 0.28, 0.31)
	material.metallic = 0.65
	panel.material_override = material
	panel.position.y = 1.4
	door.add_child(panel)
	var left_frame := _box(Vector3(-1.38, 1.5, -8.12), Vector3(0.18, 3.1, 0.25), Color(0.08, 0.10, 0.12))
	var right_frame := _box(Vector3(1.38, 1.5, -8.12), Vector3(0.18, 3.1, 0.25), Color(0.08, 0.10, 0.12))
	var top_frame := _box(Vector3(0, 2.98, -8.12), Vector3(2.8, 0.18, 0.25), Color(0.08, 0.10, 0.12))
	add_child(left_frame)
	add_child(right_frame)
	add_child(top_frame)
	var door_body := StaticBody3D.new()
	door_body.position.y = 1.4
	door.add_child(door_body)
	var door_collision := CollisionShape3D.new()
	var door_shape := BoxShape3D.new()
	door_shape.size = Vector3(2.4, 2.8, 0.18)
	door_collision.shape = door_shape
	door_body.add_child(door_collision)
	var label := Label3D.new()
	label.text = "A-01  /  CONTAINMENT"
	label.position = Vector3(0, 2.0, -7.78)
	label.font_size = 30
	label.modulate = Color(0.8, 0.18, 0.12)
	add_child(label)

func _build_sign(pos: Vector3, text_value: String) -> void:
	var sign := Label3D.new()
	sign.text = text_value
	sign.position = pos
	sign.font_size = 22
	sign.modulate = Color(0.68, 0.76, 0.8)
	add_child(sign)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.1, 1.0)
	player.set_script(load("res://player.gd"))
	add_child(player)

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var bg := ColorRect.new()
	bg.color = Color(0.015, 0.02, 0.025, 0.82)
	bg.position = Vector2(18, 18)
	bg.size = Vector2(390, 52)
	canvas.add_child(bg)
	status_label = Label.new()
	status_label.text = "SCP FOUNDATION  //  D-CLASS  •  HP 100"
	status_label.position = Vector2(32, 31)
	status_label.add_theme_font_size_override("font_size", 18)
	status_label.add_theme_color_override("font_color", Color(0.75, 0.82, 0.86))
	canvas.add_child(status_label)
	message_label = Label.new()
	message_label.position = Vector2(20, 85)
	message_label.size = Vector2(650, 45)
	message_label.add_theme_font_size_override("font_size", 17)
	message_label.add_theme_color_override("font_color", Color(0.9, 0.35, 0.22))
	canvas.add_child(message_label)
	_add_button(canvas, "▲", Vector2(105, -155), "forward")
	_add_button(canvas, "▼", Vector2(105, -65), "back")
	_add_button(canvas, "◀", Vector2(15, -110), "left")
	_add_button(canvas, "▶", Vector2(195, -110), "right")
	_add_action(canvas, "USE", Vector2(-175, -105), _interact)
	_add_action(canvas, "CAM", Vector2(-175, -195), _toggle_camera)

func _add_button(canvas: CanvasLayer, title: String, offset: Vector2, key: String) -> void:
	var button := Button.new()
	button.text = title
	button.size = Vector2(76, 76)
	button.position = Vector2(28, 0) + offset
	button.anchor_left = 0.0
	button.anchor_top = 1.0
	button.anchor_right = 0.0
	button.anchor_bottom = 1.0
	button.modulate = Color(0.8, 0.9, 1.0, 0.8)
	button.button_down.connect(func(): _set_move(key, true))
	button.button_up.connect(func(): _set_move(key, false))
	canvas.add_child(button)

func _set_move(key: String, pressed: bool) -> void:
	move_buttons[key] = pressed
	var x := float(move_buttons.get("right", false)) - float(move_buttons.get("left", false))
	var y := float(move_buttons.get("back", false)) - float(move_buttons.get("forward", false))
	player.set_move(Vector2(x, y))

func _add_action(canvas: CanvasLayer, title: String, offset: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = title
	button.size = Vector2(104, 70)
	button.position = Vector2(-125, 0) + offset
	button.anchor_left = 1.0
	button.anchor_top = 1.0
	button.anchor_right = 1.0
	button.anchor_bottom = 1.0
	button.modulate = Color(0.85, 0.95, 1.0, 0.85)
	button.pressed.connect(callback)
	canvas.add_child(button)

func _interact() -> void:
	if player.global_position.distance_to(Vector3(0, 0, -7.5)) < 3.5:
		door_open = not door_open
		door.rotation.y = deg_to_rad(90 if door_open else 0)
		_show_message("ДВЕРЬ ОТКРЫТА" if door_open else "ДВЕРЬ ЗАКРЫТА")
	else:
		_show_message("НЕТ ДОСТУПНЫХ ОБЪЕКТОВ РЯДОМ")

func _toggle_camera() -> void:
	player.toggle_camera()
	_show_message("КАМЕРА: ВИД СО СПИНЫ" if player.third_person else "КАМЕРА: ОТ ПЕРВОГО ЛИЦА")

func _show_message(value: String) -> void:
	if message_label:
		message_label.text = value
