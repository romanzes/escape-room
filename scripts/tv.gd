@tool
extends Node2D
## A TV set on a table with a gaming console beside it, drawn in code.
## The screen shows colour bars; the console LED blinks while playing.
## Clicking the set sends the boy over to play the "Citizen Evil" minigame.
## @tool so the set is visible while editing; gameplay callbacks are editor-guarded.

const RECT := Rect2(-110, -130, 310, 130)
const BODY := Color("#2c3e50")
const CASE := Color("#34495e")
const BARS := [
	Color("#bdc3c7"), Color("#f1c40f"), Color("#1abc9c"), Color("#27ae60"),
	Color("#9b59b6"), Color("#e74c3c"), Color("#2980b9"),
]

var _t := 0.0


func global_rect() -> Rect2:
	return Rect2(position + RECT.position, RECT.size)


## Where the boy stands to play: on the floor, in front of the table.
func approach_point() -> Vector2:
	return position + Vector2(40, 120)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_t += delta
	queue_redraw()


func _draw() -> void:
	# TV body and screen, sitting on the table top (origin).
	draw_rect(Rect2(-110, -130, 220, 130), BODY)
	draw_rect(Rect2(-98, -118, 196, 106), Color("#11151a"))
	var bw := 196.0 / BARS.size()
	for i in BARS.size():
		draw_rect(Rect2(-98 + i * bw, -118, bw, 106), BARS[i])
	if fmod(_t, 1.0) < 0.5:
		draw_rect(Rect2(-98, -118, 196, 106), Color(1, 1, 1, 0.06))
	draw_rect(Rect2(-20, 0, 40, 6), BODY)
	# Console beside the TV, with a blinking LED and a cartridge slot.
	draw_rect(Rect2(130, -22, 70, 22), CASE)
	draw_rect(Rect2(140, -16, 34, 4), Color("#22303c"))
	draw_circle(Vector2(188, -11), 3.0, Color("#2ecc71") if fmod(_t, 1.0) < 0.5 else Color("#145a32"))
