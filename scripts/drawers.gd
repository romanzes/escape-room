@tool
extends Node2D
## Close-up of the room's set of drawers from a front, slightly raised camera:
## the top shows but no side, and drawers slide straight out toward the viewer
## on click. The middle drawer hides the golden key. No boy here; the Back button
## returns to the room with his position restored. Open drawers and the taken key
## survive the trip back via static carried state, like the inventory.
## @tool so the close-up is visible while editing; gameplay callbacks are editor-guarded.

const Pickup := preload("res://scripts/pickup.gd")
const Inv := preload("res://scripts/inventory.gd")

const KEY_DRAWER := 1
const FRONT := Rect2(330, 300, 560, 300)
const DEPTH := Vector2(0, -160)
const SLIDE := Vector2(0, 60)
## The key rests this far behind the drawer front and rides the slide; the chest
## front occludes it until the slide brings it out into the opening.
const KEY_DEPTH := 30.0
const BACK := Rect2(24, 24, 120, 48)

const WOOD := Color("#6d4c33")
const WOOD_LIGHT := Color("#8d6e63")
const WOOD_TOP := Color("#a1887f")
const WOOD_SIDE := Color("#4e3423")
const INTERIOR := Color("#2b1d16")
const INNER_FLOOR := Color("#5d4037")
const WALL := Color(0.3647059, 0.42745098, 0.49411765, 1)
const FLOOR := Color(0.5411765, 0.3529412, 0.2, 1)
const GOLD := Color(0.94509804, 0.76862746, 0.05882353, 1)

static var drawer_open: Array[bool] = [false, false, false]
static var key_taken := false

@export var inventory: Node2D

var _slide: Array[float] = [0.0, 0.0, 0.0]


func _ready() -> void:
	for i in 3:
		_slide[i] = 1.0 if drawer_open[i] else 0.0


func slot_rect(i: int) -> Rect2:
	return Rect2(Vector2(350, 315 + i * 95), Vector2(520, 80))


## The drawer front at its current slide position; the whole slot when closed.
func front_rect(i: int) -> Rect2:
	var s := slot_rect(i)
	return Rect2(s.position + SLIDE * _slide[i], s.size)


## Click target at the key's resting place in the fully open drawer.
func key_rect() -> Rect2:
	var s := slot_rect(KEY_DRAWER)
	var c := s.position + Vector2(260, SLIDE.y - KEY_DEPTH)
	return Rect2(c + Vector2(-26, -13), Vector2(52, 26))


func _key_visible() -> bool:
	return drawer_open[KEY_DRAWER] and SLIDE.y * _slide[KEY_DRAWER] >= KEY_DEPTH + 13.0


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
		if not key_taken and _key_visible() and key_rect().has_point(point):
			get_viewport().set_input_as_handled()
			key_taken = true
			if inventory != null:
				inventory.add_item("golden_key")
			else:
				Inv.carried.append("golden_key")
			queue_redraw()
			return
		# Pulled-out panels draw over the fronts below them, so they win clicks.
		for i in [2, 1, 0]:
			if _slide[i] > 0.01 and front_rect(i).has_point(point):
				get_viewport().set_input_as_handled()
				drawer_open[i] = not drawer_open[i]
				return
		for i in [2, 1, 0]:
			if _slide[i] <= 0.01 and front_rect(i).has_point(point):
				get_viewport().set_input_as_handled()
				drawer_open[i] = not drawer_open[i]
				return


func _process(delta: float) -> void:
	var changed := false
	for i in 3:
		var target := 1.0 if drawer_open[i] else 0.0
		if _slide[i] == target:
			continue
		if Engine.is_editor_hint():
			_slide[i] = target
		else:
			_slide[i] = move_toward(_slide[i], target, delta * 3.5)
		changed = true
	if changed:
		queue_redraw()


func _quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([a, b, c, d]), color)


func _panel(r: Rect2) -> void:
	draw_rect(r, WOOD_LIGHT)
	draw_rect(Rect2(r.position, Vector2(r.size.x, 6)), WOOD_TOP)
	draw_rect(r, WOOD, false, 3.0)
	draw_rect(Rect2(r.get_center() + Vector2(-30, -6), Vector2(60, 12)), GOLD)


func _draw() -> void:
	var vs := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, Vector2(vs.x, 560)), WALL)
	draw_rect(Rect2(0, 548, vs.x, 14), Color(0.24313726, 0.2901961, 0.3372549, 1))
	draw_rect(Rect2(0, 560, vs.x, vs.y - 560), FLOOR)
	draw_rect(Rect2(330, 600, 560, 16), Color(0, 0, 0, 0.25))
	var tl := FRONT.position
	var tr := FRONT.position + Vector2(FRONT.size.x, 0)
	_quad(tl, tr, tr + DEPTH, tl + DEPTH, WOOD_TOP)
	draw_rect(FRONT, WOOD)
	for i in 3:
		if _slide[i] <= 0.01:
			continue
		var s := slot_rect(i)
		var p := SLIDE * _slide[i]
		draw_rect(s, INTERIOR)
		_quad(s.position, s.position + Vector2(s.size.x, 0), s.position + Vector2(s.size.x, 0) + p, s.position + p, INNER_FLOOR)
	# The key rides the drawer floor from the start of the slide; the front's
	# margins and the panels above, redrawn after it, occlude whatever is still
	# inside the chest, so it emerges instead of popping in.
	if not key_taken and _slide[KEY_DRAWER] > 0.0:
		var ks := slot_rect(KEY_DRAWER)
		Pickup.draw_key_icon(self, ks.position + Vector2(260, SLIDE.y * _slide[KEY_DRAWER] - KEY_DEPTH), 1.2)
	for m in [
		Rect2(330, 300, 20, 300), Rect2(870, 300, 20, 300),
		Rect2(350, 300, 520, 15), Rect2(350, 395, 520, 15),
		Rect2(350, 490, 520, 15), Rect2(350, 585, 520, 15),
	]:
		draw_rect(m, WOOD)
	draw_rect(FRONT, WOOD_SIDE, false, 3.0)
	for i in 3:
		if _slide[i] <= 0.01:
			_panel(front_rect(i))
	for i in [2, 1, 0]:
		if _slide[i] > 0.01:
			_panel(front_rect(i))
	draw_rect(BACK, Color("#333f4b"))
	draw_rect(BACK, Color("#8fa3b8"), false, 2.0)
	var label := "Back" if Engine.is_editor_hint() else Loc.text("back")
	draw_string(ThemeDB.fallback_font, BACK.position + Vector2(0, 32), label, HORIZONTAL_ALIGNMENT_CENTER, BACK.size.x, 22, Color.WHITE)
