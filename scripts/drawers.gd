@tool
extends Node2D
## Close-up of the room's set of drawers: three drawers open and close on click,
## the middle one hides the golden key. No boy here; the Back button returns to
## the room with his position restored. Open drawers and the taken key survive
## the trip back via static carried state, like the inventory.
## @tool so the close-up is visible while editing; gameplay callbacks are editor-guarded.

const Pickup := preload("res://scripts/pickup.gd")
const Inv := preload("res://scripts/inventory.gd")

const KEY_DRAWER := 1
const BODY := Rect2(340, 120, 600, 460)
const SLOT := Vector2(560, 120)
const CAVITY_H := 78.0
const BACK := Rect2(24, 24, 120, 48)

const WOOD := Color("#6d4c33")
const WOOD_LIGHT := Color("#8d6e63")
const INTERIOR := Color("#2b1d16")
const WALL := Color(0.3647059, 0.42745098, 0.49411765, 1)
const FLOOR := Color(0.5411765, 0.3529412, 0.2, 1)

static var drawer_open: Array[bool] = [false, false, false]
static var key_taken := false

@export var inventory: Node2D


func slot_rect(i: int) -> Rect2:
	return Rect2(Vector2(360, 150 + i * 140), SLOT)


func cavity_rect(i: int) -> Rect2:
	var s := slot_rect(i)
	return Rect2(s.position, Vector2(s.size.x, CAVITY_H))


## The pulled-out front panel of an open drawer; the whole slot when closed.
func front_rect(i: int) -> Rect2:
	var s := slot_rect(i)
	if drawer_open[i]:
		return Rect2(s.position + Vector2(0, CAVITY_H), Vector2(s.size.x, s.size.y - CAVITY_H))
	return s


func key_rect() -> Rect2:
	return Rect2(cavity_rect(KEY_DRAWER).get_center() + Vector2(-26, -12), Vector2(52, 26))


func back_rect() -> Rect2:
	return BACK


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point := get_global_mouse_position()
		if BACK.has_point(point):
			get_viewport().set_input_as_handled()
			get_tree().change_scene_to_file("res://scenes/room.tscn")
			return
		if not key_taken and drawer_open[KEY_DRAWER] and key_rect().has_point(point):
			get_viewport().set_input_as_handled()
			key_taken = true
			if inventory != null:
				inventory.add_item("golden_key")
			else:
				Inv.carried.append("golden_key")
			queue_redraw()
			return
		for i in 3:
			if front_rect(i).has_point(point):
				get_viewport().set_input_as_handled()
				drawer_open[i] = not drawer_open[i]
				queue_redraw()
				return


func _draw() -> void:
	var vs := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, Vector2(vs.x, 560)), WALL)
	draw_rect(Rect2(0, 548, vs.x, 14), Color(0.24313726, 0.2901961, 0.3372549, 1))
	draw_rect(Rect2(0, 560, vs.x, vs.y - 560), FLOOR)
	draw_rect(Rect2(BODY.position - Vector2(10, 12), Vector2(BODY.size.x + 20, 18)), WOOD_LIGHT)
	draw_rect(BODY, WOOD)
	for i in 3:
		var s := slot_rect(i)
		if drawer_open[i]:
			draw_rect(cavity_rect(i), INTERIOR)
			if i == KEY_DRAWER and not key_taken:
				Pickup.draw_key_icon(self, cavity_rect(i).get_center(), 1.2)
		var f := front_rect(i)
		draw_rect(f, WOOD_LIGHT)
		draw_rect(f, WOOD, false, 3.0)
		draw_rect(Rect2(f.get_center() + Vector2(-30, -6), Vector2(60, 12)), Color(0.94509804, 0.76862746, 0.05882353, 1))
	draw_rect(BACK, Color("#333f4b"))
	draw_rect(BACK, Color("#8fa3b8"), false, 2.0)
	var label := "Back" if Engine.is_editor_hint() else Loc.text("back")
	draw_string(ThemeDB.fallback_font, BACK.position + Vector2(0, 32), label, HORIZONTAL_ALIGNMENT_CENTER, BACK.size.x, 22, Color.WHITE)
