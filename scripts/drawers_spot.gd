@tool
extends Node2D
## The set of drawers against the room wall, drawn in code with a pseudo-3D
## top (front, slightly raised camera, like the close-up) so it stands out from
## the flat wall. Clicking it sends the boy over and opens the drawers close-up.
## @tool so the chest is visible while editing; gameplay callbacks are editor-guarded.

const RECT := Rect2(0, -12, 220, 102)
const DEPTH := Vector2(0, -12)

const WOOD := Color("#6d4c33")
const WOOD_LIGHT := Color("#8d6e63")
const WOOD_TOP := Color("#a1887f")
const WOOD_SIDE := Color("#4e3423")
const GOLD := Color(0.94509804, 0.76862746, 0.05882353, 1)


func global_rect() -> Rect2:
	return Rect2(position + RECT.position, RECT.size)


## Where the boy stands to search: on the floor, in front of the chest.
func approach_point() -> Vector2:
	return position + Vector2(110, 140)


func _draw() -> void:
	var f := Rect2(0, 0, 220, 90)
	draw_set_transform(Vector2(110, 92), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, 118.0, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_colored_polygon(PackedVector2Array([
		Vector2.ZERO, Vector2(f.size.x, 0),
		Vector2(f.size.x, 0) + DEPTH, DEPTH,
	]), WOOD_TOP)
	draw_rect(f, WOOD)
	draw_rect(f, WOOD_SIDE, false, 2.0)
	for i in 3:
		var r := Rect2(10, 8 + i * 28, 200, 24)
		draw_rect(r, WOOD_LIGHT)
		draw_rect(r, WOOD, false, 2.0)
		draw_rect(Rect2(r.get_center() + Vector2(-6, -3), Vector2(12, 6)), GOLD)
