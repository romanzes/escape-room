extends Node
## Temporary headless verification of the golden key: walk to it, pick it up,
## and the inventory column gains the item.


func _ready() -> void:
	await get_tree().process_frame
	var room: Node2D = load("res://scenes/room.tscn").instantiate()
	get_tree().root.add_child(room)
	get_tree().current_scene = room
	await get_tree().process_frame
	var boy: Node2D = room.get_node("Boy")
	var key: Node2D = room.get_node("Key")
	var inv: Node2D = room.get_node("Inventory")
	var win := get_window().size
	var scale := minf(win.x / 1280.0, win.y / 720.0)
	print("items_before=", inv.get("items").size())
	_click(key.position * scale)
	var frames := 0
	while not key.get("taken") and frames < 600:
		await get_tree().process_frame
		frames += 1
	print("taken=", key.get("taken"))
	print("has_key=", boy.get("has_key"))
	print("items_after=", inv.get("items"))
	get_tree().quit()


func _click(p: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = p
	ev.global_position = p
	Input.parse_input_event(ev)
