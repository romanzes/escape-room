@tool
extends Node2D
## Right-side inventory: a single column of item slots, drawn only while holding items.
## Clicking a slot selects it and the boy holds that item; clicking it again deselects.
## @tool so the column is visible while editing; gameplay callbacks are editor-guarded.

const Pickup := preload("res://scripts/pickup.gd")

const SLOT := 64.0
const MARGIN := 16.0

@export var boy: Node2D

var items: Array[String] = []
var selected := -1


func add_item(id: String) -> void:
	items.append(id)
	queue_redraw()


func slot_rects() -> Array[Rect2]:
	var vs := get_viewport_rect().size
	var x := vs.x - MARGIN - SLOT
	var rects: Array[Rect2] = []
	for i in items.size():
		rects.append(Rect2(x, MARGIN + i * (SLOT + MARGIN), SLOT, SLOT))
	return rects


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point := get_global_mouse_position()
		var rects := slot_rects()
		for i in rects.size():
			if rects[i].has_point(point):
				get_viewport().set_input_as_handled()
				selected = -1 if selected == i else i
				queue_redraw()
				if boy != null:
					boy.set_held_item("" if selected < 0 else items[selected])
				return


func _draw() -> void:
	if items.is_empty():
		return
	var rects := slot_rects()
	for i in rects.size():
		var r := rects[i]
		draw_rect(r, Color("#3d4a57") if i == selected else Color("#333f4b"))
		draw_rect(r, Pickup.GOLD if i == selected else Color("#8fa3b8"), false, 2.0)
		Pickup.draw_icon(self, items[i], r.get_center(), 1.0)
