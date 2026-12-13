extends Node3D
## Citizen Evil first screen: a hospital room seen through classic fixed cameras.
## Tank controls from the arrow keys or the on-screen pad; crossing a floor-zone
## boundary cuts to the next fixed angle. Esc or the cross returns to the splash
## over room2.

const Boy := preload("res://scripts/boy.gd")

@export var officer: CharacterBody3D
@export var hud: Node2D
@export var cam_a: Camera3D
@export var cam_b: Camera3D
@export var cam_c: Camera3D
@export var flicker_light: OmniLight3D

var _current_cam: Camera3D = null
var _t := 0.0
var _flicker_at := 0.0
var _flicker_until := -1.0


func _ready() -> void:
	_flicker_at = randf_range(5.0, 10.0)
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
	# The dying fluorescent tube over the beds stays lit, then stutters in a
	# short burst once every 5-10 s.
	if flicker_light != null:
		if _flicker_until < 0.0 and _t >= _flicker_at:
			_flicker_until = _t + 0.45
			_flicker_at = _t + randf_range(5.0, 10.0)
		elif _flicker_until >= 0.0 and _t >= _flicker_until:
			_flicker_until = -1.0
		flicker_light.visible = _flicker_until < 0.0 or sin(_t * 31.0) > -0.85


func _update_camera() -> void:
	# Five floor zones; each lies wholly inside its camera's frustum, so every
	# empty floor point stays in view. The east-north zone looks back across the
	# room from CamA because CamC's own corner is blind below it.
	var p := officer.position
	var cam: Camera3D
	if p.x >= 2.0:
		cam = cam_c if p.z >= -1.0 else cam_a
	elif p.z >= 1.0 or p.x >= -1.5:
		cam = cam_b
	else:
		cam = cam_a
	if cam == _current_cam:
		return
	_current_cam = cam
	for c in [cam_a, cam_b, cam_c]:
		c.current = c == cam


func _exit_minigame() -> void:
	Boy.reopen_splash = true
	get_tree().change_scene_to_file("res://scenes/room2.tscn")
