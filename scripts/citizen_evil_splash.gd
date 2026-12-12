@tool
extends Node2D
## "Citizen Evil" minigame splash, opened as a full-screen overlay when the boy
## reaches the TV in room2. Cartoon zombies, a Start Game button and a cross Exit button.
## Start Game enters the 3D hospital room; the cross, Esc or right-click closes
## the splash and returns to the room.
## @tool so the screen is visible while editing; gameplay callbacks are editor-guarded.

const BUTTON_SIZE := Vector2(380, 76)
const EXIT_SIZE := 48.0
const EXIT_MARGIN := 20.0
const TITLE_SIZE := 88

const SKIN := Color("#8bc34a")
const SKIN_SHADE := Color("#689f38")
const SHIRT := Color("#6d4c41")
const SHIRT_TEAR := Color("#3e2723")
const BLOOD := Color("#8e1b1b")
const BLOOD_HOT := Color("#c0392b")
const GUT := Color("#e57373")
const BONE := Color("#f5f0e1")
const BRAIN := Color("#f48fb1")
const INK := Color("#141a12")
const BACKDROP := Color("#1b241a")

const SPLATS := [
	Vector2(120, 150), Vector2(300, 90), Vector2(1080, 130), Vector2(1200, 260),
	Vector2(80, 430), Vector2(1180, 470), Vector2(420, 640), Vector2(880, 660),
]

var _hover := false
var _hover_exit := false
var _t := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_t += delta
	var point := get_global_mouse_position()
	var h := _button_rect().has_point(point)
	if h != _hover:
		_hover = h
	var he := _exit_rect().has_point(point)
	if he != _hover_exit:
		_hover_exit = he
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_close()
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			get_viewport().set_input_as_handled()
			_close()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			# Consume before acting: unpausing mid-propagation would otherwise let
			# the same click reach the boy and make him walk.
			get_viewport().set_input_as_handled()
			var point := get_global_mouse_position()
			if _exit_rect().has_point(point):
				_close()
			elif _button_rect().has_point(point):
				_start_game()


func _start_game() -> void:
	get_tree().paused = false
	queue_free()
	get_tree().change_scene_to_file("res://scenes/citizen_evil.tscn")


func _close() -> void:
	get_tree().paused = false
	queue_free()


func _button_rect() -> Rect2:
	var vs := get_viewport_rect().size
	return Rect2(Vector2(vs.x * 0.5 - BUTTON_SIZE.x * 0.5, vs.y - 110.0), BUTTON_SIZE)


func _exit_rect() -> Rect2:
	var vs := get_viewport_rect().size
	return Rect2(Vector2(vs.x - EXIT_MARGIN - EXIT_SIZE, EXIT_MARGIN), Vector2(EXIT_SIZE, EXIT_SIZE))


func _draw() -> void:
	var vs := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vs), BACKDROP)
	draw_rect(Rect2(0, vs.y * 0.78, vs.x, vs.y * 0.22), Color("#241a14"))
	for p in SPLATS:
		_splat(Vector2(p.x / 1280.0 * vs.x, p.y / 720.0 * vs.y), 1.0)

	_title(vs)
	var ground := vs.y * 0.78
	var s := vs.y / 720.0
	_zombie(Vector2(vs.x * 0.22, ground), 1.45 * s, 0)
	_zombie(Vector2(vs.x * 0.5, ground - 10.0 * s), 1.7 * s, 1)
	_zombie(Vector2(vs.x * 0.78, ground), 1.4 * s, 2)
	var button := _button_rect()
	_severed_head(Vector2(button.position.x - 80.0 * s, ground + 18.0 * s), s)
	_severed_arm(Vector2(button.end.x + 80.0 * s, ground + 22.0 * s), s)
	_bone(Vector2(vs.x * 0.92, ground + 24.0 * s), s)

	var r := button
	draw_rect(r, Color("#4a2c2a") if _hover else Color("#33201e"))
	draw_rect(r, BLOOD_HOT if _hover else Color("#8fa3b8"), false, 3.0)
	# Editor statics of non-tool scripts are uninitialized, so Loc.text cannot run here.
	var label := "Start Game" if Engine.is_editor_hint() else Loc.text("start_game")
	draw_string(
		ThemeDB.fallback_font,
		r.position + Vector2(0, 50),
		label,
		HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 32, Color.WHITE
	)

	# Cross-shaped Exit button, top-right.
	var e := _exit_rect()
	if _hover_exit:
		draw_rect(e, Color(1, 1, 1, 0.08))
	var cross := BLOOD_HOT if _hover_exit else Color("#d8d2c4")
	var a := e.position + Vector2(10, 10)
	var b := e.end - Vector2(10, 10)
	draw_line(a, b, cross, 5.0)
	draw_line(Vector2(b.x, a.y), Vector2(a.x, b.y), cross, 5.0)


func _title(vs: Vector2) -> void:
	var text := "CITIZEN EVIL"
	var left := Vector2(vs.x * 0.5 - 500.0, vs.y * 0.2)
	var width := ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x
	var x0 := vs.x * 0.5 - width * 0.5
	draw_string_outline(ThemeDB.fallback_font, left, text, HORIZONTAL_ALIGNMENT_CENTER, 1000, TITLE_SIZE, 10, INK)
	draw_string(ThemeDB.fallback_font, left, text, HORIZONTAL_ALIGNMENT_CENTER, 1000, TITLE_SIZE, BLOOD_HOT)
	# Blood running off the letters.
	for i in 9:
		var fx := x0 + width * (0.06 + 0.11 * i)
		var len := 14.0 + fmod(float(i) * 7.0, 22.0) + sin(_t * 1.2 + i) * 4.0
		draw_rect(Rect2(fx, left.y - 6.0, 5.0, len), BLOOD)
		draw_circle(Vector2(fx + 2.5, left.y - 6.0 + len), 4.0, BLOOD)


func _splat(at: Vector2, s: float) -> void:
	draw_circle(at, 16.0 * s, BLOOD)
	draw_circle(at + Vector2(18, -8) * s, 7.0 * s, BLOOD)
	draw_circle(at + Vector2(-20, 6) * s, 5.0 * s, BLOOD)
	draw_circle(at + Vector2(8, 20) * s, 4.0 * s, BLOOD)
	draw_circle(at + Vector2(-12, -18) * s, 3.0 * s, BLOOD)


func _zombie(at: Vector2, s: float, variant: int) -> void:
	var sway := sin(_t * 1.5 + at.x * 0.01) * 3.0 * s
	var head := at + Vector2(sway, -128) * s
	# Blood pool under the feet.
	draw_circle(at + Vector2(-14, 2) * s, 22.0 * s, BLOOD)
	draw_circle(at + Vector2(16, 4) * s, 16.0 * s, BLOOD)
	draw_circle(at + Vector2(0, 8) * s, 18.0 * s, BLOOD)
	# Legs and shoes.
	draw_rect(Rect2(at + Vector2(-16, -48) * s, Vector2(12, 44) * s), SKIN_SHADE)
	draw_rect(Rect2(at + Vector2(4, -48) * s, Vector2(12, 44) * s), SKIN)
	draw_rect(Rect2(at + Vector2(-22, -8) * s, Vector2(20, 8) * s), INK)
	draw_rect(Rect2(at + Vector2(2, -8) * s, Vector2(20, 8) * s), INK)
	# Torso with a torn-open belly.
	draw_rect(Rect2(at + Vector2(-22, -106) * s, Vector2(44, 60) * s), SHIRT)
	draw_rect(Rect2(at + Vector2(-12, -86) * s, Vector2(26, 32) * s), SHIRT_TEAR)
	for i in 3:
		draw_rect(Rect2(at + Vector2(-10, -84 + i * 7) * s, Vector2(22, 3) * s), BONE)
	_guts(at + Vector2(2, -56) * s, s)
	# Arms: one outstretched, one hanging (or worse).
	draw_rect(Rect2(at + Vector2(20, -102) * s, Vector2(42, 12) * s), SKIN)
	draw_circle(at + Vector2(64, -96) * s, 8.0 * s, SKIN)
	if variant == 2:
		draw_rect(Rect2(at + Vector2(-32, -102) * s, Vector2(12, 20) * s), SKIN_SHADE)
		draw_rect(Rect2(at + Vector2(-30, -84) * s, Vector2(8, 12) * s), BONE)
		_spray(at + Vector2(-26, -78) * s, s)
	else:
		draw_rect(Rect2(at + Vector2(-34, -102) * s, Vector2(12, 44) * s), SKIN_SHADE)
		draw_circle(at + Vector2(-28, -56) * s, 8.0 * s, SKIN_SHADE)
	# Head.
	draw_circle(head, 26.0 * s, SKIN)
	draw_circle(head + Vector2(-8, 6) * s, 18.0 * s, SKIN_SHADE)
	draw_circle(head, 24.0 * s, SKIN)
	_face(head, s, variant)
	match variant:
		0:
			_brain(head, s)
			_dangling_eye(head, s)
		1:
			_sign(at, s)
			_bite(head, s)
		2:
			_half_head(head, s)


func _face(head: Vector2, s: float, variant: int) -> void:
	# Googly eyes, never quite aligned.
	draw_circle(head + Vector2(-9, -4) * s, 7.0 * s, Color.WHITE)
	draw_circle(head + Vector2(9, -6) * s, 5.0 * s, Color.WHITE)
	draw_circle(head + Vector2(-7, -2) * s, 2.6 * s, INK)
	draw_circle(head + Vector2(11, -7) * s, 2.0 * s, INK)
	# Grinning, toothy mouth with a blood drip.
	draw_rect(Rect2(head + Vector2(-12, 8) * s, Vector2(24, 10) * s), INK)
	for i in 4:
		draw_rect(Rect2(head + Vector2(-10 + i * 6, 8) * s, Vector2(3, 4) * s), BONE)
	draw_rect(Rect2(head + Vector2(-4, 18) * s, Vector2(4, 12) * s), BLOOD)
	draw_circle(head + Vector2(-2, 32) * s, 3.0 * s, BLOOD)
	if variant == 0:
		# Jaw hanging off by a thread.
		draw_rect(Rect2(head + Vector2(-14, 22) * s, Vector2(26, 8) * s), SKIN_SHADE)
		draw_rect(Rect2(head + Vector2(10, 18) * s, Vector2(2, 6) * s), BLOOD)


func _brain(head: Vector2, s: float) -> void:
	draw_circle(head + Vector2(0, -20) * s, 16.0 * s, SHIRT_TEAR)
	draw_circle(head + Vector2(-7, -22) * s, 8.0 * s, BRAIN)
	draw_circle(head + Vector2(6, -24) * s, 7.0 * s, BRAIN)
	draw_circle(head + Vector2(0, -16) * s, 7.0 * s, BRAIN)
	draw_arc(head + Vector2(-7, -22) * s, 5.0 * s, 0.0, TAU, 12, Color("#c2185b"), 1.5 * s)
	draw_arc(head + Vector2(6, -24) * s, 4.0 * s, 0.0, TAU, 12, Color("#c2185b"), 1.5 * s)


func _dangling_eye(head: Vector2, s: float) -> void:
	var drop := 22.0 + sin(_t * 2.0) * 3.0
	draw_rect(Rect2(head + Vector2(14, -4) * s, Vector2(2, drop) * s), BLOOD)
	draw_circle(head + Vector2(15, -4 + drop) * s, 7.0 * s, Color.WHITE)
	draw_circle(head + Vector2(16, -3 + drop) * s, 2.8 * s, INK)


func _bite(head: Vector2, s: float) -> void:
	draw_circle(head + Vector2(-20, -14) * s, 10.0 * s, BACKDROP)
	draw_circle(head + Vector2(-24, -6) * s, 5.0 * s, BLOOD)


func _half_head(head: Vector2, s: float) -> void:
	# The top of the skull is bitten clean off; the brain spills out.
	draw_rect(Rect2(head + Vector2(-28, -34) * s, Vector2(56, 18) * s), BACKDROP)
	draw_circle(head + Vector2(-6, -16) * s, 8.0 * s, BRAIN)
	draw_circle(head + Vector2(8, -18) * s, 7.0 * s, BRAIN)
	draw_rect(Rect2(head + Vector2(-2, -14) * s, Vector2(4, 16) * s), BLOOD)
	draw_rect(Rect2(head + Vector2(-26, -18) * s, Vector2(24, 4) * s), BONE)


func _guts(at: Vector2, s: float) -> void:
	draw_arc(at, 10.0 * s, 0.0, TAU, 16, GUT, 5.0 * s)
	draw_arc(at + Vector2(10, 8) * s, 8.0 * s, 0.0, TAU, 16, GUT, 4.0 * s)
	draw_arc(at + Vector2(-6, 14) * s, 7.0 * s, 0.0, TAU, 16, Color("#ef9a9a"), 4.0 * s)
	draw_rect(Rect2(at + Vector2(-2, 18) * s, Vector2(4, 14) * s), BLOOD)


func _spray(at: Vector2, s: float) -> void:
	for i in 5:
		draw_circle(at + Vector2(-6 - i * 7, -4 + i * 5) * s, (4.0 - i * 0.5) * s, BLOOD_HOT)


func _sign(at: Vector2, s: float) -> void:
	# A protest sign: the zombie wants brains, politely.
	var board := Rect2(at + Vector2(46, -190) * s, Vector2(96, 52) * s)
	draw_rect(Rect2(at + Vector2(60, -140) * s, Vector2(6, 46) * s), Color("#8d6e63"))
	draw_rect(board, Color("#d7ccc8"))
	draw_rect(board, Color("#5d4037"), false, 2.0 * s)
	draw_string(
		ThemeDB.fallback_font,
		board.position + Vector2(0, 34 * s),
		"BRAINS",
		HORIZONTAL_ALIGNMENT_CENTER, board.size.x, int(24 * s), BLOOD
	)
	draw_rect(Rect2(board.position + Vector2(10, 40) * s, Vector2(6, 12) * s), BLOOD)


func _severed_head(at: Vector2, s: float) -> void:
	draw_circle(at + Vector2(0, 6) * s, 20.0 * s, BLOOD)
	draw_circle(at, 18.0 * s, SKIN_SHADE)
	draw_circle(at + Vector2(-6, -4) * s, 5.0 * s, Color.WHITE)
	draw_circle(at + Vector2(7, -4) * s, 5.0 * s, Color.WHITE)
	draw_circle(at + Vector2(-5, -3) * s, 2.0 * s, INK)
	draw_circle(at + Vector2(8, -3) * s, 2.0 * s, INK)
	draw_rect(Rect2(at + Vector2(-9, 6) * s, Vector2(18, 6) * s), INK)
	for i in 3:
		draw_rect(Rect2(at + Vector2(-7 + i * 6, 6) * s, Vector2(3, 3) * s), BONE)
	draw_rect(Rect2(at + Vector2(-3, -22) * s, Vector2(6, 8) * s), BLOOD)


func _severed_arm(at: Vector2, s: float) -> void:
	draw_circle(at + Vector2(0, 8) * s, 18.0 * s, BLOOD)
	draw_rect(Rect2(at + Vector2(-26, -6) * s, Vector2(40, 12) * s), SKIN_SHADE)
	draw_circle(at + Vector2(18, 0) * s, 8.0 * s, SKIN)
	draw_rect(Rect2(at + Vector2(-34, -4) * s, Vector2(10, 8) * s), BONE)
	draw_rect(Rect2(at + Vector2(-24, -2) * s, Vector2(8, 4) * s), BLOOD)


func _bone(at: Vector2, s: float) -> void:
	draw_rect(Rect2(at + Vector2(-18, -4) * s, Vector2(36, 8) * s), BONE)
	draw_circle(at + Vector2(-18, -4) * s, 6.0 * s, BONE)
	draw_circle(at + Vector2(-18, 4) * s, 6.0 * s, BONE)
	draw_circle(at + Vector2(18, -4) * s, 6.0 * s, BONE)
	draw_circle(at + Vector2(18, 4) * s, 6.0 * s, BONE)
	draw_circle(at + Vector2(0, 10) * s, 10.0 * s, BLOOD)
