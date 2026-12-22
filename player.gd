extends CharacterBody3D

var move_input := Vector2.ZERO
var look_delta := Vector2.ZERO
var pitch := 0.0
var speed := 4.2
var gravity := 18.0
var third_person := false
var camera_pivot: Node3D
var camera: Camera3D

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
	camera.position = Vector3.ZERO
	camera_pivot.add_child(camera)

func _physics_process(delta: float) -> void:
	var input_dir := move_input
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()
	var direction := global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	if look_delta.length() > 0.0:
		rotate_y(-look_delta.x * 0.0032)
		pitch = clampf(pitch - look_delta.y * 0.0032, -1.2, 1.2)
		camera_pivot.rotation.x = pitch
		look_delta = Vector2.ZERO
	if third_person:
		camera.position = Vector3(0, 0.8, 3.2)
	else:
		camera.position = Vector3.ZERO

func set_move(value: Vector2) -> void:
	move_input = value

func add_look_delta(value: Vector2) -> void:
	look_delta += value

func toggle_camera() -> void:
	third_person = not third_person
