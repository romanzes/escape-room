@tool
extends Node2D
## A golden key lying on the floor. Clicking it sends the boy over to pick it up.
## @tool so the key is visible while editing; gameplay callbacks are editor-guarded.

const RECT := Rect2(-24, -12, 48, 24)
const GOLD := Color("#f1c40f")

var taken := false


func global_rect() -> Rect2:
	return Rect2(position + RECT.position, RECT.size)


func pick_up() -> void:
	taken = true
	queue_redraw()


func _draw() -> void:
	if not taken:
		draw_key_icon(self, Vector2.ZERO, 1.0)


## Shared by the floor key, the inventory slot and the boy's hand; composes with
## the caller's draw transform instead of replacing it.
static func draw_key_icon(item: CanvasItem, at: Vector2, s: float) -> void:
	item.draw_arc(at + Vector2(-14, 0) * s, 6.0 * s, 0.0, TAU, 24, GOLD, 3.0 * s)
	item.draw_rect(Rect2(at + Vector2(-8, -2) * s, Vector2(26, 4) * s), GOLD)
	item.draw_rect(Rect2(at + Vector2(12, 2) * s, Vector2(4, 6) * s), GOLD)
	item.draw_rect(Rect2(at + Vector2(18, 2) * s, Vector2(4, 8) * s), GOLD)
