@tool
extends Node2D
## A 12-year-old boy drawn in code. Click anywhere on the floor and he walks there.
## Clicking the door sends him to it and reports that it is locked.
## Clicking a pickable item sends him to it and picks it up into the inventory.
## Clicking the drawers sends him to them and opens the drawers close-up.
## Clicking the TV sends him to it and opens the minigame splash.
## @tool so the character is visible while editing; gameplay callbacks are editor-guarded.

const SPEED := 240.0
const FLOOR_MIN := Vector2(40, 260)
const FLOOR_MAX := Vector2(1240, 700)
const MESSAGE_SECONDS := 3.0

const SKIN := Color("#f1c27d")
const HAIR := Color("#6b4423")
const SHIRT := Color("#c0392b")
const SHORTS := Color("#3b6ea5")
const SHOES := Color("#2c3e50")

const Pickup := preload("res://scripts/pickup.gd")

## Survive the trip into the minigame and back, like the inventory's carried state.
static var carried_position := Vector2.ZERO
static var has_carried_position := false
static var reopen_splash := false

@export var door: ColorRect
@export var drawers: ColorRect
@export var tv: Node2D
@export var inventory: Node2D
@export var next_room := "res://scenes/room2.tscn"

var _target := Vector2.ZERO
var _walking := false
var _phase := 0.0
var _facing := 1.0
var _pending_door := false
var _pending_drawers := false
var _pending_tv := false
var _pending_pickup: Node2D = null
var _exiting := false
var _message := ""
var _message_left := 0.0
var held_item := ""


func _ready() -> void:
	if has_carried_position:
		position = carried_position
	_target = position
	if reopen_splash:
		reopen_splash = false
		_open_minigame()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point := get_global_mouse_position()
		if door != null and door.get_global_rect().has_point(point):
			_pending_pickup = null
			_pending_drawers = false
			_pending_tv = false
			if door.is_open:
				_exit_through_door()
			else:
				_pending_door = true
				walk_to(_door_approach())
		elif drawers != null and drawers.get_global_rect().has_point(point):
			_pending_door = false
			_pending_pickup = null
			_pending_tv = false
			_pending_drawers = true
			walk_to(_drawers_approach())
		elif tv != null and tv.global_rect().has_point(point):
			_pending_door = false
			_pending_drawers = false
			_pending_pickup = null
			_pending_tv = true
			walk_to(tv.approach_point())
		else:
			_pending_door = false
			_pending_drawers = false
			_pending_tv = false
			_pending_pickup = _pickup_at(point)
			if _pending_pickup != null:
				walk_to(_pending_pickup.position)
			else:
				walk_to(point)


func _door_approach() -> Vector2:
	return Vector2(door.global_position.x + door.size.x * 0.5, FLOOR_MIN.y + 20.0)


func _drawers_approach() -> Vector2:
	return Vector2(drawers.global_position.x + drawers.size.x * 0.5, FLOOR_MIN.y + 20.0)


## Walks into the doorway (off the floor clamp); arriving loads the next room.
func _exit_through_door() -> void:
	_message = ""
	_message_left = 0.0
	_pending_tv = false
	_exiting = true
	_walking = true
	_target = Vector2(door.global_position.x + door.size.x * 0.5, door.global_position.y + door.size.y * 0.5)
	queue_redraw()


func _pickup_at(point: Vector2) -> Node2D:
	for p in get_tree().get_nodes_in_group("pickup"):
		if not p.taken and p.global_rect().has_point(point):
			return p
	return null


## Called by the inventory when a slot is selected (or deselected with "").
func set_held_item(id: String) -> void:
	held_item = id
	queue_redraw()


func _open_minigame() -> void:
	carried_position = position
	has_carried_position = true
	var splash: Node = load("res://scenes/citizen_evil_splash.tscn").instantiate()
	get_tree().root.add_child(splash)
	get_tree().paused = true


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
		if _pending_pickup != null:
			var p := _pending_pickup
			_pending_pickup = null
			if not p.taken:
				p.pick_up()
				if inventory != null:
					inventory.add_item(p.item_id)
		if _exiting:
			_exiting = false
			if next_room != "":
				get_tree().change_scene_to_file(next_room)
			return
		if _pending_tv:
			_pending_tv = false
			_open_minigame()
			queue_redraw()
			return
		if _pending_drawers:
			_pending_drawers = false
			carried_position = position
			has_carried_position = true
			get_tree().change_scene_to_file("res://scenes/drawers.tscn")
			return
		if door != null and (_pending_door or position.distance_to(_door_approach()) <= 30.0):
			_pending_door = false
			if door.is_open:
				_exit_through_door()
			elif held_item == "golden_key":
				door.open()
				_message = Loc.text("door_open")
				_message_left = MESSAGE_SECONDS
			else:
				_message = Loc.text("door_locked")
				_message_left = MESSAGE_SECONDS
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
	if held_item != "":
		Pickup.draw_icon(self, held_item, Vector2(20, -58), 0.5)

	if _message != "":
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var vs := get_viewport_rect().size
		var left := Vector2(vs.x * 0.5 - 320.0, vs.y - 60.0) - position
		draw_string_outline(ThemeDB.fallback_font, left, _message, HORIZONTAL_ALIGNMENT_CENTER, 640, 30, 8, Color.BLACK)
		draw_string(ThemeDB.fallback_font, left, _message, HORIZONTAL_ALIGNMENT_CENTER, 640, 30, Color.WHITE)
