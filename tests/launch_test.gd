extends Node
## Temporary headless verification of the language screen lifecycle: shown on
## first launch, skipped on later launches with the saved language, and still
## opened as an overlay by the in-game Settings button.


func _ready() -> void:
	await get_tree().process_frame
	_remove_save()
	var boot: Node2D = load("res://scenes/language_select.tscn").instantiate()
	get_tree().root.add_child(boot)
	get_tree().current_scene = boot
	await get_tree().process_frame
	await get_tree().process_frame
	print("first_launch_stays=", get_tree().current_scene.scene_file_path == "res://scenes/language_select.tscn")
	var win := get_window().size
	var scale := minf(win.x / 1280.0, win.y / 720.0)
	var rects: Array = boot.call("_button_rects")
	_click((rects[0].position + rects[0].size * 0.5) * scale)
	var frames := 0
	while frames < 600:
		var cs := get_tree().current_scene
		if cs != null and cs.scene_file_path == "res://scenes/room.tscn":
			break
		await get_tree().process_frame
		frames += 1
	print("choose_enters_room=", get_tree().current_scene.scene_file_path == "res://scenes/room.tscn")
	print("language_saved=", Loc.language == "en" and _saved_choice() == "en")
	get_tree().change_scene_to_file("res://scenes/language_select.tscn")
	frames = 0
	while frames < 600:
		var cs2 := get_tree().current_scene
		if cs2 != null and cs2.scene_file_path == "res://scenes/room.tscn":
			break
		await get_tree().process_frame
		frames += 1
	print("second_launch_skips=", get_tree().current_scene.scene_file_path == "res://scenes/room.tscn")
	print("language_restored=", Loc.language == "en")
	_click(Vector2(100, 44) * scale)
	await get_tree().process_frame
	await get_tree().process_frame
	var overlay := get_tree().root.find_child("LanguageSelect", true, false)
	print("settings_overlay=", overlay != null and get_tree().paused)
	if overlay != null:
		var orects: Array = overlay.call("_button_rects")
		_click((orects[1].position + orects[1].size * 0.5) * scale)
		await get_tree().process_frame
		await get_tree().process_frame
	print("overlay_changes_language=", Loc.language == "ru" and _saved_choice() == "ru")
	print("overlay_unpaused=", not get_tree().paused)
	print("overlay_gone=", get_tree().root.find_child("LanguageSelect", true, false) == null)
	_remove_save()
	get_tree().quit()


func _saved_choice() -> String:
	var cf := ConfigFile.new()
	if cf.load("user://settings.cfg") != OK:
		return ""
	return cf.get_value("language", "choice", "")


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
