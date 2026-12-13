extends Node
## Temporary headless verification of leaving through the open door: the boy
## walks into the doorway and arrives in room2 with the inventory carried over.


func _ready() -> void:
	await get_tree().process_frame
	var room: Node2D = load("res://scenes/room.tscn").instantiate()
	get_tree().root.add_child(room)
	get_tree().current_scene = room
	await get_tree().process_frame
	var boy: Node2D = room.get_node("Boy")
	var inv: Node2D = room.get_node("Inventory")
	var door: ColorRect = room.get_node("Door")
	var win := get_window().size
	var scale := minf(win.x / 1280.0, win.y / 720.0)
	var chest: ColorRect = room.get_node("Drawers")
	_click((chest.get_global_rect().position + chest.size * 0.5) * scale)
	var frames := 0
	while frames < 600:
		var cs := get_tree().current_scene
		if cs != null and cs.scene_file_path == "res://scenes/drawers.tscn":
			break
		await get_tree().process_frame
		frames += 1
	var ds: Node2D = get_tree().current_scene
	_click(ds.call("front_rect", 1).get_center() * scale)
	await get_tree().process_frame
	_click(ds.call("key_rect").get_center() * scale)
	await get_tree().process_frame
	_click(ds.call("back_rect").get_center() * scale)
	frames = 0
	while frames < 600:
		var cs2 := get_tree().current_scene
		if cs2 != null and cs2.scene_file_path == "res://scenes/room.tscn":
			break
		await get_tree().process_frame
		frames += 1
	room = get_tree().current_scene
	boy = room.get_node("Boy")
	inv = room.get_node("Inventory")
	door = room.get_node("Door")
	var rects: Array = inv.call("slot_rects")
	_click((rects[0].position + rects[0].size * 0.5) * scale)
	await get_tree().process_frame
	var door_center: Vector2 = door.get_global_rect().position + door.size * 0.5
	_click(door_center * scale)
	frames = 0
	while not door.get("is_open") and frames < 600:
		await get_tree().process_frame
		frames += 1
	print("door_open=", door.get("is_open"))
	_click(door_center * scale)
	frames = 0
	while frames < 600:
		var cs := get_tree().current_scene
		if cs != null and cs.scene_file_path == "res://scenes/room2.tscn":
			break
		await get_tree().process_frame
		frames += 1
	print("scene=", get_tree().current_scene.scene_file_path)
	var room2: Node2D = get_tree().current_scene
	print("tv=", room2.has_node("TV"))
	var inv2: Node2D = room2.get_node("Inventory")
	print("items_carried=", inv2.get("items"))
	print("held_carried=", room2.get_node("Boy").get("held_item"))
	get_tree().quit()


func _click(p: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = p
	ev.global_position = p
	Input.parse_input_event(ev)
