extends CharacterBody3D

var move_input := Vector2.ZERO
var look_delta := Vector2.ZERO
var pitch := 0.0
var base_speed := 4.2
var speed := 4.2
var sprint_multiplier := 1.65
var gravity := 18.0
var third_person := false
var is_sprinting := false
var is_crouching := false
var stamina := 100.0
var camera_pivot: Node3D
var camera: Camera3D
var look_sensitivity := 0.0032
var touch_move_id := -1
var touch_look_id := -1
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var touch_overlay: TouchOverlay

class TouchOverlay extends Control:
	var active := false
	var origin := Vector2.ZERO
	var vector := Vector2.ZERO
	func _draw() -> void:
		if not active:
			return
		draw_circle(origin, 62.0, Color(0.08, 0.12, 0.16, 0.28))
		draw_arc(origin, 62.0, 0.0, TAU, 48, Color(0.55, 0.78, 0.84, 0.72), 2.0)
		draw_circle(origin + vector * 0.62, 25.0, Color(0.30, 0.72, 0.78, 0.58))
		draw_arc(origin + vector * 0.62, 25.0, 0.0, TAU, 32, Color(0.72, 0.92, 0.95, 0.85), 2.0)

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.current = true
	camera_pivot.add_child(camera)

	touch_overlay = TouchOverlay.new()
	touch_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_overlay.z_index = 20
	var overlay_layer := CanvasLayer.new()
	overlay_layer.layer = 5
	get_tree().root.call_deferred("add_child", overlay_layer)
	overlay_layer.call_deferred("add_child", touch_overlay)

	_load_settings()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var screen_size := get_viewport().get_visible_rect().size
		if event.pressed:
			if event.position.x < screen_size.x * 0.43 and touch_move_id == -1:
				touch_move_id = event.index
				joystick_origin = event.position
				joystick_vector = Vector2.ZERO
				_update_touch_overlay()
			elif event.position.x >= screen_size.x * 0.43 and event.position.x < screen_size.x * 0.80 and touch_look_id == -1:
				touch_look_id = event.index
		else:
			if event.index == touch_move_id:
				touch_move_id = -1
				joystick_vector = Vector2.ZERO
				move_input = Vector2.ZERO
				_update_touch_overlay()
			if event.index == touch_look_id:
				touch_look_id = -1
	elif event is InputEventScreenDrag:
		if event.index == touch_move_id:
			var offset := event.position - joystick_origin
			joystick_vector = offset.limit_length(62.0)
			move_input = Vector2(joystick_vector.x, joystick_vector.y) / 62.0
			_update_touch_overlay()
		elif event.index == touch_look_id:
			add_look_delta(event.relative)

func _physics_process(delta: float) -> void:
	var input_dir := move_input
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()
	var direction := global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)
	if is_sprinting and not is_crouching and input_dir.length() > 0.1 and stamina > 0.0:
		stamina = maxf(0.0, stamina - delta * 18.0)
		if stamina <= 0.0:
			is_sprinting = false
	else:
		stamina = minf(100.0, stamina + delta * 11.0)
	speed = base_speed * (sprint_multiplier if is_sprinting and not is_crouching and stamina > 0.0 else 1.0)
	if is_crouching:
		speed *= 0.55
		camera_pivot.position.y = move_toward(camera_pivot.position.y, 1.05, delta * 4.0)
	else:
		camera_pivot.position.y = move_toward(camera_pivot.position.y, 1.55, delta * 4.0)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	if look_delta.length() > 0.0:
		rotate_y(-look_delta.x * look_sensitivity)
		pitch = clampf(pitch - look_delta.y * look_sensitivity, -1.2, 1.2)
		camera_pivot.rotation.x = pitch
		look_delta = Vector2.ZERO
	if third_person:
		camera.position = camera.position.lerp(Vector3(0, 0.8, 3.2), minf(delta * 10.0, 1.0))
	else:
		camera.position = camera.position.lerp(Vector3.ZERO, minf(delta * 10.0, 1.0))

func _update_touch_overlay() -> void:
	if is_instance_valid(touch_overlay):
		touch_overlay.active = touch_move_id != -1
		touch_overlay.origin = joystick_origin
		touch_overlay.vector = joystick_vector
		touch_overlay.queue_redraw()

func set_move(value: Vector2) -> void:
	move_input = value

func add_look_delta(value: Vector2) -> void:
	look_delta += value

func set_sprinting(value: bool) -> void:
	is_sprinting = value

func set_crouching(value: bool) -> void:
	is_crouching = value

func set_look_sensitivity(value: float) -> void:
	look_sensitivity = clampf(value, 0.001, 0.008)
	_save_settings()

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load("user://settings.cfg") == OK:
		look_sensitivity = float(config.get_value("controls", "look_sensitivity", 0.0032))
		base_speed = float(config.get_value("controls", "movement_speed", 4.2))

func _save_settings() -> void:
	var config := ConfigFile.new()
	config.load("user://settings.cfg")
	config.set_value("controls", "look_sensitivity", look_sensitivity)
	config.set_value("controls", "movement_speed", base_speed)
	config.save("user://settings.cfg")

func toggle_camera() -> void:
	third_person = not third_person
