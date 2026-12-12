extends CharacterBody3D
## Citizen Evil hero: a police officer driven with tank controls.
## walk_input and turn_input (-1..1) are fed by the game director each frame.

const SPEED := 2.4
const TURN := 2.6

var walk_input := 0.0
var turn_input := 0.0

var _phase := 0.0

@onready var _arm_l: Node3D = $Body/ArmL
@onready var _arm_r: Node3D = $Body/ArmR
@onready var _leg_l: Node3D = $Body/LegL
@onready var _leg_r: Node3D = $Body/LegR


func _physics_process(delta: float) -> void:
	rotation.y += turn_input * TURN * delta
	velocity = -transform.basis.z * walk_input * SPEED
	move_and_slide()
	var moving := absf(walk_input) > 0.01
	if moving:
		_phase += delta * 9.0
	var swing := sin(_phase) * 0.55 if moving else 0.0
	_arm_l.rotation.x = swing
	_arm_r.rotation.x = -swing
	_leg_l.rotation.x = -swing
	_leg_r.rotation.x = swing
