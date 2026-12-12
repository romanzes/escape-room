@tool
extends Node2D
## In-game settings button on the wall. Opens the language screen as an overlay;
## choosing a language there returns to this room with the game state intact.
## @tool so the button is visible while editing; gameplay callbacks are editor-guarded.

const BUTTON_RECT := Rect2(20, 20, 160, 48)

var _hover := false


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var h := BUTTON_RECT.has_point(get_global_mouse_position())
	if h != _hover:
		_hover = h
		queue_redraw()


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if BUTTON_RECT.has_point(get_global_mouse_position()):
			get_viewport().set_input_as_handled()
			_open_language_select()


func _open_language_select() -> void:
	var overlay: Node = load("res://scenes/language_select.tscn").instantiate()
	overlay.set("as_overlay", true)
	get_tree().root.add_child(overlay)
	get_tree().paused = true


func _draw() -> void:
	draw_rect(BUTTON_RECT, Color("#3d4a57") if _hover else Color("#333f4b"))
	draw_rect(BUTTON_RECT, Color("#8fa3b8"), false, 2.0)
	# Editor statics of non-tool scripts are uninitialized, so Loc.text cannot run here.
	var label := "Settings" if Engine.is_editor_hint() else Loc.text("settings")
	draw_string(
		ThemeDB.fallback_font,
		BUTTON_RECT.position + Vector2(0, 32),
		label,
		HORIZONTAL_ALIGNMENT_CENTER, BUTTON_RECT.size.x, 24, Color.WHITE
	)
