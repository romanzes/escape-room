@tool
extends Node2D
## A pickable item lying in the room (key, apple, sock). Clicking it sends the boy
## over to pick it up into the inventory.
## @tool so items are visible while editing; gameplay callbacks are editor-guarded.

const RECT := Rect2(-24, -12, 48, 24)
const GOLD := Color("#f1c40f")

@export var item_id := "golden_key"

var taken := false


func global_rect() -> Rect2:
	return Rect2(position + RECT.position, RECT.size)


func pick_up() -> void:
	taken = true
	queue_redraw()


func _draw() -> void:
	if not taken:
		draw_icon(self, item_id, Vector2.ZERO, 1.0)


static func draw_icon(item: CanvasItem, id: String, at: Vector2, s: float) -> void:
	match id:
		"golden_key":
			draw_key_icon(item, at, s)
		"apple":
			draw_apple_icon(item, at, s)
		"sock":
			draw_sock_icon(item, at, s)


## Icon helpers compose with the caller's draw transform instead of replacing it.
static func draw_key_icon(item: CanvasItem, at: Vector2, s: float) -> void:
	item.draw_arc(at + Vector2(-14, 0) * s, 6.0 * s, 0.0, TAU, 24, GOLD, 3.0 * s)
	item.draw_rect(Rect2(at + Vector2(-8, -2) * s, Vector2(26, 4) * s), GOLD)
	item.draw_rect(Rect2(at + Vector2(12, 2) * s, Vector2(4, 6) * s), GOLD)
	item.draw_rect(Rect2(at + Vector2(18, 2) * s, Vector2(4, 8) * s), GOLD)


static func draw_apple_icon(item: CanvasItem, at: Vector2, s: float) -> void:
	item.draw_circle(at + Vector2(0, 2) * s, 10.0 * s, Color("#e74c3c"))
	item.draw_circle(at + Vector2(-4, -2) * s, 3.0 * s, Color(1, 1, 1, 0.3))
	item.draw_rect(Rect2(at + Vector2(-1, -12) * s, Vector2(2, 6) * s), Color("#6b4423"))
	item.draw_circle(at + Vector2(4, -10) * s, 3.0 * s, Color("#27ae60"))


static func draw_sock_icon(item: CanvasItem, at: Vector2, s: float) -> void:
	item.draw_rect(Rect2(at + Vector2(-6, -12) * s, Vector2(10, 16) * s), Color("#ecf0f1"))
	item.draw_rect(Rect2(at + Vector2(-6, 2) * s, Vector2(18, 8) * s), Color("#ecf0f1"))
	item.draw_rect(Rect2(at + Vector2(-6, -12) * s, Vector2(10, 4) * s), Color("#95a5a6"))
	item.draw_rect(Rect2(at + Vector2(8, 2) * s, Vector2(4, 8) * s), Color("#95a5a6"))
