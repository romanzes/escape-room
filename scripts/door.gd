@tool
extends ColorRect
## The room door. Swings open on its left hinge when the boy arrives holding the key.
## Panels and knob are children so they swing with it; the Doorway rect behind shows through.
## @tool so the door is visible while editing; gameplay callbacks are editor-guarded.

var is_open := false


func open() -> void:
	if is_open:
		return
	is_open = true
	create_tween().tween_property(self, "scale:x", 0.12, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
