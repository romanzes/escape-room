extends Node3D
## Citizen Evil first screen: a hospital room seen through classic fixed cameras.
## Tank controls from the arrow keys or the on-screen pad; crossing a zone boundary
## cuts to the next fixed angle. Esc or the cross returns to the splash over room2.

const Boy := preload("res://scripts/boy.gd")

@export var officer: CharacterBody3D
@export var hud: Node2D
@export var cam_a: Camera3D
@export var cam_b: Camera3D
@export var cam_c: Camera3D
@export var flicker_light: OmniLight3D

var _current_cam: Camera3D = null
var _t := 0.0


func _ready() -> void:
	_update_camera()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_exit_minigame()


func _physics_process(delta: float) -> void:
	_t += delta
	var walk := 0.0
	var turn := 0.0
	if Input.is_key_pressed(KEY_UP):
		walk += 1.0
	if Input.is_key_pressed(KEY_DOWN):
		walk -= 1.0
	if Input.is_key_pressed(KEY_LEFT):
		turn += 1.0
	if Input.is_key_pressed(KEY_RIGHT):
		turn -= 1.0
	officer.walk_input = clampf(walk + hud.walk_held, -1.0, 1.0)
	officer.turn_input = clampf(turn + hud.turn_held, -1.0, 1.0)
	_update_camera()
	# The dying fluorescent tube over the beds stutters irregularly.
	if flicker_light != null:
		var on := fmod(_t, 3.7) > 0.25 and sin(_t * 31.0) > -0.85
		flicker_light.visible = on


func _update_camera() -> void:
	var x := officer.position.x
	var cam := cam_a if x < -1.5 else (cam_b if x < 2.0 else cam_c)
	if cam == _current_cam:
		return
	_current_cam = cam
	for c in [cam_a, cam_b, cam_c]:
		c.current = c == cam


func _exit_minigame() -> void:
	Boy.reopen_splash = true
	get_tree().change_scene_to_file("res://scenes/room2.tscn")
