extends Node
## Temporary headless verification of the settings button: opens the language
## overlay, and choosing a language returns to the same room, unpaused.


func _ready() -> void:
	await get_tree().process_frame
	var room: Node2D = load("res://scenes/room.tscn").instantiate()
	get_tree().root.add_child(room)
	get_tree().current_scene = room
	await get_tree().process_frame
	var boy: Node2D = room.get_node("Boy")
	var win := get_window().size
	var scale := minf(win.x / 1280.0, win.y / 720.0)
	var start_pos: Vector2 = boy.position
	_click(Vector2(100, 44) * scale)
	await get_tree().process_frame
	await get_tree().process_frame
	var overlay: Node = get_tree().root.get_node_or_null("LanguageSelect")
	print("overlay=", overlay != null)
	print("paused=", get_tree().paused)
	var rects: Array = overlay.call("_button_rects")
	var en_center: Vector2 = rects[0].position + rects[0].size * 0.5
	_click(en_center * scale)
	await get_tree().process_frame
	await get_tree().process_frame
	print("language=", Loc.language)
	print("overlay_gone=", get_tree().root.get_node_or_null("LanguageSelect") == null)
	print("paused=", get_tree().paused)
	print("same_boy=", is_instance_valid(boy) and boy.get_parent() == room)
	print("pos_kept=", boy.position == start_pos)
	var door: ColorRect = boy.get("door")
	_click((door.get_global_rect().position + door.size * 0.5) * scale)
	var frames := 0
	while boy.get("_message") == "" and frames < 600:
		await get_tree().process_frame
		frames += 1
	print("message=", boy.get("_message"))
	get_tree().quit()


func _click(p: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = p
	ev.global_position = p
	Input.parse_input_event(ev)
