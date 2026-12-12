extends Node
## Temporary headless verification of the TV minigame flow: clicking the TV walks
## the boy over and opens the splash; Start Game enters the 3D hospital room; Esc
## there returns to the splash with the boy where he stood; the cross, Esc and
## right-click close the splash and leave the room running.


func _ready() -> void:
	await get_tree().process_frame
	var room: Node2D = load("res://scenes/room2.tscn").instantiate()
	get_tree().root.add_child(room)
	get_tree().current_scene = room
	await get_tree().process_frame
	var boy: Node2D = room.get_node("Boy")
	var tv: Node2D = room.get_node("TV")
	var win := get_window().size
	var scale := minf(win.x / 1280.0, win.y / 720.0)
	print("tv_wired=", boy.get("tv") != null)
	print("label=", Loc.text("start_game"))

	_click(tv.call("global_rect").get_center() * scale)
	var frames := 0
	while frames < 600:
		if boy.position.distance_to(tv.call("approach_point")) <= 4.0:
			break
		await get_tree().process_frame
		frames += 1
	await get_tree().process_frame
	var splash := _splash()
	print("boy_at=", boy.position)
	print("splash_open=", splash != null)
	print("paused=", get_tree().paused)
	if splash == null:
		get_tree().quit()
		return
	var rect: Rect2 = splash.call("_button_rect")
	_move_mouse((rect.position + rect.size * 0.5) * scale)
	frames = 0
	while not splash.get("_hover") and frames < 60:
		await get_tree().process_frame
		frames += 1
	print("hover_on_button=", splash.get("_hover"))
	_click((rect.position + rect.size * 0.5) * scale)
	frames = 0
	while frames < 120:
		var cs := get_tree().current_scene
		if cs != null and cs.scene_file_path == "res://scenes/citizen_evil.tscn":
			break
		await get_tree().process_frame
		frames += 1
	print("entered_game=", get_tree().current_scene.scene_file_path)
	_key(KEY_ESCAPE)
	frames = 0
	while frames < 120:
		var cs2 := get_tree().current_scene
		if cs2 != null and cs2.scene_file_path == "res://scenes/room2.tscn" and _splash() != null:
			break
		await get_tree().process_frame
		frames += 1
	await get_tree().process_frame
	var splash2 := _splash()
	print("returned_splash=", splash2 != null)
	print("returned_paused=", get_tree().paused)
	var boy2: Node2D = get_tree().current_scene.get_node("Boy")
	var tv2: Node2D = get_tree().current_scene.get_node("TV")
	print("boy_carried=", boy2.position)
	_key(KEY_ESCAPE)
	frames = 0
	while is_instance_valid(splash2) and frames < 120:
		await get_tree().process_frame
		frames += 1
	print("esc_closed=", not is_instance_valid(splash2))
	print("unpaused=", not get_tree().paused)

	_click(Vector2(300, 600) * scale)
	frames = 0
	while boy2.position.distance_to(Vector2(300, 600)) > 4.0 and frames < 600:
		await get_tree().process_frame
		frames += 1
	print("walks_after_close=", boy2.position.distance_to(Vector2(300, 600)) <= 4.0)
	_click(tv2.call("global_rect").get_center() * scale)
	frames = 0
	while _splash() == null and frames < 600:
		await get_tree().process_frame
		frames += 1
	var again := _splash()
	print("reopened=", again != null)
	var exit_rect: Rect2 = again.call("_exit_rect")
	_click((exit_rect.position + exit_rect.size * 0.5) * scale)
	frames = 0
	while is_instance_valid(again) and frames < 120:
		await get_tree().process_frame
		frames += 1
	print("cross_closed=", not is_instance_valid(again))
	print("unpaused_cross=", not get_tree().paused)
	_click(tv2.call("global_rect").get_center() * scale)
	frames = 0
	while _splash() == null and frames < 600:
		await get_tree().process_frame
		frames += 1
	var third := _splash()
	_click(Vector2(640, 360) * scale, MOUSE_BUTTON_RIGHT)
	frames = 0
	while is_instance_valid(third) and frames < 120:
		await get_tree().process_frame
		frames += 1
	print("right_click_closed=", not is_instance_valid(third))
	print("unpaused_again=", not get_tree().paused)
	get_tree().quit()


func _splash() -> Node:
	return get_tree().root.find_child("CitizenEvilSplash", true, false)


func _click(p: Vector2, button: int = MOUSE_BUTTON_LEFT) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = true
	ev.position = p
	ev.global_position = p
	Input.parse_input_event(ev)


func _key(keycode: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = true
	Input.parse_input_event(ev)


func _move_mouse(p: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = p
	ev.global_position = p
	Input.parse_input_event(ev)
