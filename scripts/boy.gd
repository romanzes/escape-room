@tool
extends Node2D
## A 12-year-old boy drawn in code. Click anywhere on the floor and he walks there.
## Clicking the door sends him to it and reports that it is locked.
## @tool so the character is visible while editing; gameplay callbacks are editor-guarded.

const SPEED := 240.0
const FLOOR_MIN := Vector2(40, 260)
const FLOOR_MAX := Vector2(1240, 700)
const LOCKED_MESSAGE := "The door is locked."
const MESSAGE_SECONDS := 3.0

const SKIN := Color("#f1c27d")
const HAIR := Color("#6b4423")
const SHIRT := Color("#c0392b")
const SHORTS := Color("#3b6ea5")
const SHOES := Color("#2c3e50")

@export var door: ColorRect

var _target := Vector2.ZERO
var _walking := false
var _phase := 0.0
var _facing := 1.0
var _pending_message := ""
var _message := ""
var _message_left := 0.0


func _ready() -> void:
	_target = position


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point := get_global_mouse_position()
		if door.get_global_rect().has_point(point):
			_pending_message = LOCKED_MESSAGE
			walk_to(Vector2(door.global_position.x + door.size.x * 0.5, FLOOR_MIN.y + 20.0))
		else:
			_pending_message = ""
			walk_to(point)


func walk_to(point: Vector2) -> void:
	_message = ""
	_message_left = 0.0
	_target = Vector2(
		clampf(point.x, FLOOR_MIN.x, FLOOR_MAX.x),
		clampf(point.y, FLOOR_MIN.y, FLOOR_MAX.y)
	)
	_walking = true
	queue_redraw()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _message_left > 0.0:
		_message_left -= delta
		if _message_left <= 0.0:
			_message = ""
			queue_redraw()
	if not _walking:
		return
	var to_target := _target - position
	if to_target.length() <= 4.0:
		position = _target
		_walking = false
		if _pending_message != "":
			_message = _pending_message
			_message_left = MESSAGE_SECONDS
			_pending_message = ""
		queue_redraw()
		return
	var step := to_target.normalized() * SPEED * delta
	if step.length() > to_target.length():
		step = to_target
	position += step
	if absf(to_target.x) > 4.0:
		_facing = 1.0 if to_target.x > 0.0 else -1.0
	_phase += delta * 10.0
	queue_redraw()


func _draw() -> void:
	var swing := sin(_phase) * 5.0 if _walking else 0.0
	var bob := -absf(sin(_phase)) * 2.0 if _walking else 0.0

	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 20.0, Color(0, 0, 0, 0.25))

	draw_set_transform(Vector2(0, bob), 0.0, Vector2(_facing, 1.0))
	draw_rect(Rect2(-12 + swing, -32, 8, 26), SKIN)
	draw_rect(Rect2(4 - swing, -32, 8, 26), SKIN)
	draw_rect(Rect2(-15 + swing, -8, 13, 8), SHOES)
	draw_rect(Rect2(2 - swing, -8, 13, 8), SHOES)
	draw_rect(Rect2(-14, -54, 28, 24), SHORTS)
	draw_rect(Rect2(-16, -86, 32, 34), SHIRT)
	draw_rect(Rect2(-21 - swing * 0.6, -82, 6, 26), SKIN)
	draw_rect(Rect2(15 + swing * 0.6, -82, 6, 26), SKIN)
	draw_rect(Rect2(-4, -92, 8, 8), SKIN)
	draw_circle(Vector2(-11, -101), 3.0, SKIN)
	draw_circle(Vector2(0, -106), 14.5, HAIR)
	draw_circle(Vector2(0, -101), 12.0, SKIN)
	draw_rect(Rect2(-12, -114, 24, 7), HAIR)
	draw_circle(Vector2(3, -102), 1.8, Color("#2c3e50"))
	draw_circle(Vector2(9, -102), 1.8, Color("#2c3e50"))
	draw_rect(Rect2(4, -95, 5, 1.5), Color("#c08552"))

	if _message != "":
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var vs := get_viewport_rect().size
		var left := Vector2(vs.x * 0.5 - 320.0, vs.y - 60.0) - position
		draw_string_outline(ThemeDB.fallback_font, left, _message, HORIZONTAL_ALIGNMENT_CENTER, 640, 30, 8, Color.BLACK)
		draw_string(ThemeDB.fallback_font, left, _message, HORIZONTAL_ALIGNMENT_CENTER, 640, 30, Color.WHITE)
