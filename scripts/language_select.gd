@tool
extends Node2D
## Pre-game language selection (English / Russian), drawn in code like the rest of the game.
## Shown on first launch only; later launches skip straight to the room with the
## saved language. The in-game Settings button opens it as an overlay any time.
## @tool so the screen is visible while editing; gameplay callbacks are editor-guarded.

const BUTTON_SIZE := Vector2(400, 90)

## When opened from the in-game settings button, choosing a language returns to
## the running room instead of loading it fresh.
var as_overlay := false

var _hover := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not Engine.is_editor_hint() and not as_overlay and Loc.load_language():
		await get_tree().process_frame
		get_tree().change_scene_to_file("res://scenes/room.tscn")


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var h := _hit(get_global_mouse_position())
	if h != _hover:
		_hover = h
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# Consume before choosing: unpausing mid-propagation would otherwise let
		# the same click reach the boy's _unhandled_input and make him walk.
		get_viewport().set_input_as_handled()
		var h := _hit(get_global_mouse_position())
		if h == 1:
			_choose("en")
		elif h == 2:
			_choose("ru")


func _choose(language: String) -> void:
	Loc.language = language
	Loc.save_language()
	if as_overlay:
		get_tree().paused = false
		queue_free()
	else:
		get_tree().change_scene_to_file("res://scenes/room.tscn")


func _button_rects() -> Array[Rect2]:
	var vs := get_viewport_rect().size
	var x := vs.x * 0.5 - BUTTON_SIZE.x * 0.5
	return [
		Rect2(x, vs.y * 0.5 - 30.0, BUTTON_SIZE.x, BUTTON_SIZE.y),
		Rect2(x, vs.y * 0.5 + 90.0, BUTTON_SIZE.x, BUTTON_SIZE.y),
	]


func _hit(point: Vector2) -> int:
	var rects := _button_rects()
	if rects[0].has_point(point):
		return 1
	if rects[1].has_point(point):
		return 2
	return 0


func _draw() -> void:
	var vs := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vs), Color("#2b333c"))
	draw_string(
		ThemeDB.fallback_font,
		Vector2(vs.x * 0.5 - 400.0, vs.y * 0.5 - 120.0),
		"Choose your language / Выберите язык",
		HORIZONTAL_ALIGNMENT_CENTER, 800, 34, Color.WHITE
	)
	var rects := _button_rects()
	var labels := ["English", "Русский"]
	for i in 2:
		var r: Rect2 = rects[i]
		draw_rect(r, Color("#3d4a57") if _hover == i + 1 else Color("#333f4b"))
		draw_rect(r, Color("#8fa3b8"), false, 2.0)
		draw_string(
			ThemeDB.fallback_font,
			r.position + Vector2(0, 58),
			labels[i],
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 30, Color.WHITE
		)
