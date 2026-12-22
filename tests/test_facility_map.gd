extends SceneTree

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var game: Variant = load("res://Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.call("_start_game")
	game.call("_toggle_map")
	if not game.map_panel.visible:
		push_error("Facility map did not open.")
		quit(1)
		return

	game.player.global_position = Vector3(8.5, 0.1, -10.5)
	game.call("_update_map_marker")
	var security_marker: Vector2 = game.map_marker.position
	if security_marker.x < 380.0 or security_marker.x > 620.0 or security_marker.y < 80.0 or security_marker.y > 225.0:
		push_error("Security wing marker is outside its map area: " + str(security_marker))
		quit(1)
		return

	game.player.global_position = Vector3(-8.5, 0.1, -18.0)
	game.call("_update_map_marker")
	var medical_marker: Vector2 = game.map_marker.position
	if medical_marker.x < 50.0 or medical_marker.x > 285.0 or medical_marker.y < 220.0 or medical_marker.y > 300.0:
		push_error("Medical wing marker is outside its map area: " + str(medical_marker))
		quit(1)
		return

	if not is_equal_approx(game.exit_door.position.z, -50.0):
		push_error("Exit gate is not at the extended evacuation sector.")
		quit(1)
		return

	print("FACILITY_MAP_TEST=PASS")
	quit(0)
