extends Node
## Temporary headless verification of the Citizen Evil hospital room: tank controls
## from arrows and the on-screen pad, wall collision, fixed-camera zone cuts, and
## both exit paths (cross and Esc) returning to the splash over room2.


func _ready() -> void:
	await get_tree().process_frame
	var game: Node3D = load("res://scenes/citizen_evil.tscn").instantiate()
	get_tree().root.add_child(game)
	get_tree().current_scene = game
	await get_tree().process_frame
	await get_tree().process_frame
	var officer: CharacterBody3D = game.get_node("Officer")
	var hud: Node2D = game.get_node("HUD/Pad")
	var cam_a: Camera3D = game.get_node("CamA")
	var cam_b: Camera3D = game.get_node("CamB")
	var cam_c: Camera3D = game.get_node("CamC")
	var win := get_window().size
	var scale := minf(win.x / 1280.0, win.y / 720.0)
	print("spawn_cam_b=", cam_b.current)

	_key(KEY_UP, true)
	await _frames(60)
	_key(KEY_UP, false)
	print("walks_forward=", officer.position.z < 1.7)
	_key(KEY_LEFT, true)
	await _frames(30)
	_key(KEY_LEFT, false)
	print("turns_left=", officer.rotation.y > 0.2)
	officer.position = Vector3(0.5, 0, 1.8)
	officer.rotation = Vector3.ZERO
	await _frames(2)
	_key(KEY_UP, true)
	await _frames(240)
	_key(KEY_UP, false)
	print("wall_stops=", officer.position.z > -3.9 and officer.position.z < -3.0)

	officer.position = Vector3(-3.0, 0, 1.8)
	await _frames(2)
	print("cut_to_cam_a=", cam_a.current)
	officer.position = Vector3(4.0, 0, 1.8)
	await _frames(2)
	print("cut_to_cam_c=", cam_c.current)
	officer.position = Vector3(0.5, 0, 1.8)
	officer.rotation = Vector3.ZERO
	await _frames(2)
	print("back_to_cam_b=", cam_b.current)

	var rects: Dictionary = hud.call("_pad_rects")
	var up: Rect2 = rects["up"]
	_click((up.position + up.size * 0.5) * scale)
	await _frames(40)
	print("pad_holds=", hud.get("walk_held") == 1.0)
	var z_held := officer.position.z
	_click((up.position + up.size * 0.5) * scale, MOUSE_BUTTON_LEFT, false)
	await _frames(2)
	print("pad_moves=", z_held < 1.7)
	print("pad_releases=", hud.get("walk_held") == 0.0)

	var exit_rect: Rect2 = hud.call("_exit_rect")
	_click((exit_rect.position + exit_rect.size * 0.5) * scale)
	await _frames(10)
	print("cross_exit_scene=", get_tree().current_scene.scene_file_path)
	var splash := _splash()
	print("cross_exit_splash=", splash != null)
	print("cross_exit_paused=", get_tree().paused)
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _frames(10)
	print("splash_closed=", not is_instance_valid(splash))
	print("room_running=", not get_tree().paused)

	var game2: Node3D = load("res://scenes/citizen_evil.tscn").instantiate()
	get_tree().root.add_child(game2)
	get_tree().current_scene = game2
	await _frames(2)
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _frames(10)
	print("esc_exit_scene=", get_tree().current_scene.scene_file_path)
	print("esc_exit_splash=", _splash() != null)
	get_tree().quit()


func _splash() -> Node:
	return get_tree().root.find_child("CitizenEvilSplash", true, false)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _click(p: Vector2, button: int = MOUSE_BUTTON_LEFT, pressed: bool = true) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = pressed
	ev.position = p
	ev.global_position = p
	Input.parse_input_event(ev)


func _key(keycode: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = pressed
	Input.parse_input_event(ev)
