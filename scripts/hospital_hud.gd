extends Node2D
## On-screen tank-control pad (bottom-left) and cross exit (top-right) for the 3D
## minigame, drawn in code like the rest of the game's UI. Hold a direction with
## mouse or touch; the director reads walk_held / turn_held.

const PAD := 76.0
const MARGIN := 24.0
const EXIT_SIZE := 48.0
const EXIT_MARGIN := 20.0

@export var game: Node3D

var walk_held := 0.0
var turn_held := 0.0

var _held := ""
var _hover_exit := false


func _input(event: InputEvent) -> void:
	var point := Vector2.ZERO
	var down := false
	var up := false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		point = get_global_mouse_position()
		down = event.pressed
		up = not event.pressed
	elif event is InputEventScreenTouch:
		point = event.position
		down = event.pressed
		up = not event.pressed
	elif event is InputEventMouseMotion:
		var h := _exit_rect().has_point(get_global_mouse_position())
		if h != _hover_exit:
			_hover_exit = h
			queue_redraw()
		return
	else:
		return
	if down:
		if _exit_rect().has_point(point):
			get_viewport().set_input_as_handled()
			game._exit_minigame()
			return
		var hit := _pad_hit(point)
		if hit != "":
			get_viewport().set_input_as_handled()
			_set_held(hit)
	elif up and _held != "":
		get_viewport().set_input_as_handled()
		_set_held("")


func _set_held(h: String) -> void:
	_held = h
	walk_held = 1.0 if h == "up" else (-1.0 if h == "down" else 0.0)
	turn_held = 1.0 if h == "left" else (-1.0 if h == "right" else 0.0)
	queue_redraw()


func _pad_rects() -> Dictionary:
	var vs := get_viewport_rect().size
	var c := Vector2(MARGIN + PAD * 1.5, vs.y - MARGIN - PAD * 1.5)
	return {
		"up": Rect2(c + Vector2(-PAD * 0.5, -PAD * 1.5), Vector2(PAD, PAD)),
		"down": Rect2(c + Vector2(-PAD * 0.5, PAD * 0.5), Vector2(PAD, PAD)),
		"left": Rect2(c + Vector2(-PAD * 1.5, -PAD * 0.5), Vector2(PAD, PAD)),
		"right": Rect2(c + Vector2(PAD * 0.5, -PAD * 0.5), Vector2(PAD, PAD)),
	}


func _pad_hit(point: Vector2) -> String:
	var rects := _pad_rects()
	for key in rects:
		if rects[key].has_point(point):
			return key
	return ""


func _exit_rect() -> Rect2:
	var vs := get_viewport_rect().size
	return Rect2(Vector2(vs.x - EXIT_MARGIN - EXIT_SIZE, EXIT_MARGIN), Vector2(EXIT_SIZE, EXIT_SIZE))


func _draw() -> void:
	var rects := _pad_rects()
	for key in rects:
		var r: Rect2 = rects[key]
		draw_rect(r, Color("#4a2c2a") if _held == key else Color(0.1, 0.12, 0.1, 0.55))
		draw_rect(r, Color("#8fa3b8"), false, 2.0)
		_arrow(r.get_center(), key, Color.WHITE if _held == key else Color("#b9c4cf"))
	var e := _exit_rect()
	if _hover_exit:
		draw_rect(e, Color(1, 1, 1, 0.08))
	var cross := Color("#c0392b") if _hover_exit else Color("#d8d2c4")
	var a := e.position + Vector2(10, 10)
	var b := e.end - Vector2(10, 10)
	draw_line(a, b, cross, 5.0)
	draw_line(Vector2(b.x, a.y), Vector2(a.x, b.y), cross, 5.0)


func _arrow(c: Vector2, dir: String, color: Color) -> void:
	var s := PAD * 0.22
	var points := PackedVector2Array()
	match dir:
		"up":
			points = PackedVector2Array([c + Vector2(0, -s), c + Vector2(s, s), c + Vector2(-s, s)])
		"down":
			points = PackedVector2Array([c + Vector2(0, s), c + Vector2(s, -s), c + Vector2(-s, -s)])
		"left":
			points = PackedVector2Array([c + Vector2(-s, 0), c + Vector2(s, -s), c + Vector2(s, s)])
		"right":
			points = PackedVector2Array([c + Vector2(s, 0), c + Vector2(-s, -s), c + Vector2(-s, s)])
	draw_colored_polygon(points, color)
