extends Node
## Temporary headless verification of pickable items: the key hidden in the
## drawers close-up (open/close, take, Back), walk to the floor items, the
## inventory column gains the items in order, and only a selected slot puts
## an item in the boy's hand.


func _ready() -> void:
	await get_tree().process_frame
	var room: Node2D = load("res://scenes/room.tscn").instantiate()
	get_tree().root.add_child(room)
	get_tree().current_scene = room
	await get_tree().process_frame
	var boy: Node2D = room.get_node("Boy")
	var inv: Node2D = room.get_node("Inventory")
	var win := get_window().size
	var scale := minf(win.x / 1280.0, win.y / 720.0)
	print("items_before=", inv.get("items").size())
	var chest: Node2D = room.get_node("Drawers")
	_click(chest.call("global_rect").get_center() * scale)
	var frames := 0
	while frames < 600:
		var cs := get_tree().current_scene
		if cs != null and cs.scene_file_path == "res://scenes/drawers.tscn":
			break
		await get_tree().process_frame
		frames += 1
	print("drawers_scene=", get_tree().current_scene.scene_file_path)
	var ds: Node2D = get_tree().current_scene
	var D := preload("res://scripts/drawers.gd")
	_click(ds.call("front_rect", 0).get_center() * scale)
	for i in 5:
		await get_tree().process_frame
	var mid: float = ds.get("_slide")[0]
	print("drawer_slides=", mid > 0.0 and mid < 1.0)
	for i in 30:
		await get_tree().process_frame
	print("slide_settles_open=", ds.get("_slide")[0] == 1.0)
	var open0: bool = D.drawer_open[0]
	_click(ds.call("front_rect", 0).get_center() * scale)
	await get_tree().process_frame
	print("drawer_toggles=", open0 and not D.drawer_open[0])
	for i in 30:
		await get_tree().process_frame
	print("slide_settles_closed=", ds.get("_slide")[0] == 0.0)
	_click(ds.call("key_rect").get_center() * scale)
	for i in 5:
		await get_tree().process_frame
	print("key_hidden_while_closed=", not D.key_taken and D.drawer_open[1])
	print("key_rides_hidden_mid=", not ds.call("_key_visible"))
	for i in 25:
		await get_tree().process_frame
	print("key_rides_visible=", ds.call("_key_visible"))
	_click(ds.call("key_rect").get_center() * scale)
	await get_tree().process_frame
	print("key_taken=", D.key_taken)
	var dinv: Node2D = ds.get_node("Inventory")
	print("drawers_inventory=", dinv.get("items").has("golden_key"))
	var drects: Array = dinv.call("slot_rects")
	_click(drects[0].get_center() * scale)
	await get_tree().process_frame
	print("drawers_select=", dinv.get("selected") == 0)
	_click(drects[0].get_center() * scale)
	await get_tree().process_frame
	print("drawers_deselect=", dinv.get("selected") == -1)
	_click(ds.call("front_rect", 1).get_center() * scale)
	await get_tree().process_frame
	print("drawer_closes=", not D.drawer_open[1])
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
	print("back_to_room=", room.scene_file_path)
	var chest2: Node2D = room.get_node("Drawers")
	print("boy_at_drawers=", boy.position.distance_to(chest2.call("approach_point")) < 1.0)
	print("key_in_inventory=", inv.get("items").has("golden_key"))
	for name in ["Apple", "Sock"]:
		var item: Node2D = room.get_node(name)
		_click(item.position * scale)
		var wframes := 0
		while not item.get("taken") and wframes < 600:
			await get_tree().process_frame
			wframes += 1
		print(name, "_taken=", item.get("taken"))
	print("held_item=", boy.get("held_item"))
	print("items_after=", inv.get("items"))
	var rects: Array = inv.call("slot_rects")
	var apple_center: Vector2 = rects[1].position + rects[1].size * 0.5
	_click(apple_center * scale)
	await get_tree().process_frame
	print("held_after_select=", boy.get("held_item"))
	_click(apple_center * scale)
	await get_tree().process_frame
	print("held_after_toggle=", boy.get("held_item"))
	_click((rects[0].position + rects[0].size * 0.5) * scale)
	await get_tree().process_frame
	print("held_after_key=", boy.get("held_item"))
	var door: ColorRect = room.get_node("Door")
	_click((door.get_global_rect().position + door.size * 0.5) * scale)
	var dframes := 0
	while not door.get("is_open") and dframes < 600:
		await get_tree().process_frame
		dframes += 1
	for i in 45:
		await get_tree().process_frame
	print("door_open=", door.get("is_open"))
	print("door_scale=", door.scale)
	get_tree().quit()


func _click(p: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = p
	ev.global_position = p
	Input.parse_input_event(ev)
