@tool
extends Node2D
## Right-side inventory: a single column of item slots, drawn only while holding items.
## @tool so the column is visible while editing; gameplay callbacks are editor-guarded.

const Pickup := preload("res://scripts/pickup.gd")

const SLOT := 64.0
const MARGIN := 16.0

var items: Array[String] = []


func add_item(id: String) -> void:
	items.append(id)
	queue_redraw()


func _draw() -> void:
	if items.is_empty():
		return
	var vs := get_viewport_rect().size
	var x := vs.x - MARGIN - SLOT
	for i in items.size():
		var r := Rect2(x, MARGIN + i * (SLOT + MARGIN), SLOT, SLOT)
		draw_rect(r, Color("#333f4b"))
		draw_rect(r, Color("#8fa3b8"), false, 2.0)
		Pickup.draw_icon(self, items[i], r.get_center(), 1.0)
