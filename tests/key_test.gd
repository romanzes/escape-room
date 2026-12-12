extends Node
## Temporary headless verification of pickable items: walk to each, pick it up,
## the inventory column gains the items in order, and only a selected slot puts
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
	for name in ["Key", "Apple", "Sock"]:
		var item: Node2D = room.get_node(name)
		_click(item.position * scale)
		var frames := 0
		while not item.get("taken") and frames < 600:
			await get_tree().process_frame
			frames += 1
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
