extends Node
## Temporary headless verification of language selection + localized door message.


func _ready() -> void:
	await get_tree().process_frame
	# First-launch behavior: a leftover save would skip the selection screen.
	_remove_save()
	var sel: Node2D = load("res://scenes/language_select.tscn").instantiate()
	get_tree().root.add_child(sel)
	get_tree().current_scene = sel
	await get_tree().process_frame
	var win := get_window().size
	var scale := minf(win.x / 1280.0, win.y / 720.0)
	var rects: Array = sel.call("_button_rects")
	var ru_center: Vector2 = rects[1].position + rects[1].size * 0.5
	_click(ru_center * scale)
	await get_tree().process_frame
	await get_tree().process_frame
	print("language=", Loc.language)
	print("scene=", get_tree().current_scene.scene_file_path)
	var boy: Node2D = get_tree().current_scene.get_node("Boy")
	var door: ColorRect = boy.get("door")
	_click((door.get_global_rect().position + door.size * 0.5) * scale)
	var frames := 0
	while boy.get("_message") == "" and frames < 600:
		await get_tree().process_frame
		frames += 1
	print("message=", boy.get("_message"))
	_remove_save()
	get_tree().quit()


func _remove_save() -> void:
	if FileAccess.file_exists("user://settings.cfg"):
		DirAccess.remove_absolute("user://settings.cfg")


func _click(p: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = p
	ev.global_position = p
	Input.parse_input_event(ev)
