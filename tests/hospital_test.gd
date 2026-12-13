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

	# Observe from t~0 so the first scheduled burst is inside the window.
	var flicker: OmniLight3D = game.get_node("FlickerLight")
	var off: Array[float] = []
	for i in 2160:
		await get_tree().process_frame
		if not flicker.visible:
			off.append(i / 60.0)
	var bursts: Array = []
	for t in off:
		if bursts.is_empty() or t - bursts[-1][1] > 1.0:
			bursts.append([t, t])
		else:
			bursts[-1][1] = t
	var sparse: bool = off.size() > 0 and off[0] >= 4.9 and bursts.size() >= 3
	for b in bursts:
		if b[1] - b[0] > 0.6:
			sparse = false
	for i in range(1, bursts.size()):
		var gap: float = bursts[i][0] - bursts[i - 1][0]
		if gap < 4.75 or gap > 10.25:
			sparse = false
	print("flicker_bursts=", bursts.size())
	print("flicker_sparse=", sparse)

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
	print("wall_stops_north=", officer.position.z > -3.8 and officer.position.z < -3.5)

	officer.position = Vector3(-3.0, 0, 0.0)
	await _frames(2)
	print("cut_to_cam_a=", cam_a.current)
	officer.position = Vector3(4.0, 0, 1.8)
	await _frames(2)
	print("cut_to_cam_c=", cam_c.current)
	officer.position = Vector3(0.5, 0, 1.8)
	officer.rotation = Vector3.ZERO
	await _frames(2)
	print("back_to_cam_b=", cam_b.current)

	var covered := true
	for i in 15:
		for j in 10:
			var x := -5.6 + i * 0.8
			var z := -3.6 + j * 0.8
			if _occupied(x, z):
				continue
			var cam := _zone_cam(cam_a, cam_b, cam_c, x, z)
			for y in [0.0, 1.9]:
				if not _in_view(cam, Vector3(x, y, z)):
					covered = false
					print("uncovered=", cam.name, " ", Vector3(x, y, z))
	print("floor_fully_covered=", covered)
	# The NE corner itself is cabinet footprint; probe the empty floor beside it.
	for corner in [Vector2(-5.6, -3.6), Vector2(-5.6, 3.6), Vector2(4.0, -3.6), Vector2(5.6, -2.4), Vector2(5.6, 3.6)]:
		officer.position = Vector3(corner.x, 0, corner.y)
		await _frames(2)
		var cam := cam_a if cam_a.current else (cam_b if cam_b.current else cam_c)
		var reached := officer.position.distance_to(Vector3(corner.x, 0, corner.y)) < 0.01
		var seen := _in_view(cam, officer.position) and _in_view(cam, officer.position + Vector3(0, 1.9, 0))
		print("corner_", corner, "=", reached and seen)
	officer.position = Vector3(0.5, 0, 1.8)
	await _frames(2)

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


## Frustum test at the game's 16:9 aspect; the headless window is square, so
## Camera3D.is_position_in_frustum would use the wrong horizontal FOV.
func _in_view(cam: Camera3D, p: Vector3) -> bool:
	var local := cam.global_transform.affine_inverse() * p
	if local.z >= -0.05:
		return false
	var tv := tan(deg_to_rad(cam.fov) * 0.5)
	var th := tv * (1280.0 / 720.0)
	return absf(local.x) <= -local.z * th and absf(local.y) <= -local.z * tv


## Prop footprints grown by the officer radius: not empty floor.
func _occupied(x: float, z: float) -> bool:
	if z >= -3.6 and z <= -0.8:
		if (x >= -4.45 and x <= -2.75) or (x >= -1.75 and x <= -0.05):
			return true
	if x >= 4.35 and z <= -2.75:
		return true
	if x >= -2.7 and x <= -1.7 and z >= -3.1 and z <= -2.1:
		return true
	return false


func _zone_cam(a: Camera3D, b: Camera3D, c: Camera3D, x: float, z: float) -> Camera3D:
	if x >= 2.0:
		return c if z >= -1.0 else a
	if z >= 1.0 or x >= -1.5:
		return b
	return a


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
