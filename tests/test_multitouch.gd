extends SceneTree

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var player := CharacterBody3D.new()
	player.set_script(load("res://player.gd"))
	root.add_child(player)
	await process_frame

	var move_down := InputEventScreenTouch.new()
	move_down.index = 0
	move_down.position = Vector2(100, 500)
	move_down.pressed = true
	player._input(move_down)

	var look_down := InputEventScreenTouch.new()
	look_down.index = 1
	look_down.position = Vector2(900, 500)
	look_down.pressed = true
	player._input(look_down)

	var move_drag := InputEventScreenDrag.new()
	move_drag.index = 0
	move_drag.position = Vector2(140, 500)
	move_drag.relative = Vector2(40, 0)
	player._input(move_drag)

	var look_drag := InputEventScreenDrag.new()
	look_drag.index = 1
	look_drag.position = Vector2(940, 500)
	look_drag.relative = Vector2(40, 12)
	player._input(look_drag)

	print("MOVE_VECTOR=", player.move_input, " LOOK_DELTA=", player.look_delta)
	if player.move_input.x <= 0.5 or player.look_delta.x != 40.0:
		push_error("Multitouch regression: joystick and camera are not independent.")
		quit(1)
		return
	print("MULTITOUCH_TEST=PASS")
	quit(0)
