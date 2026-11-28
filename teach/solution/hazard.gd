class_name Hazard
extends Node2D

## A floor hazard that announces itself before it fires. Greybox: one
## ColorRect and a timer.
##
## It is the teaching project's stand-in for The Lost's spike trap, and it
## keeps the one property that makes the trap interesting: **the TARGET arms
## it, not the agent.** So the hazard the agent has to wait out is one the
## thing it is chasing just walked over, and the interesting behaviour is
## not scripted anywhere.

signal fired

enum State { IDLE, WARNING, FIRING, COOLDOWN }

const WARN_SECONDS := 0.40
const FIRE_SECONDS := 0.18
const COOLDOWN_SECONDS := 0.60
const HALF_WIDTH := 10.0
const DETECT_HALF_WIDTH := 26.0

var state := State.IDLE

var _elapsed := 0.0

@onready var _plate: ColorRect = $Plate


func _process(delta: float) -> void:
	_elapsed += delta
	match state:
		State.WARNING:
			_plate.color = Color(0.85, 0.45, 0.2)
			if _elapsed >= WARN_SECONDS:
				_enter(State.FIRING)
		State.FIRING:
			_plate.color = Color(0.9, 0.2, 0.15)
			if _elapsed >= FIRE_SECONDS:
				_enter(State.COOLDOWN)
		State.COOLDOWN:
			_plate.color = Color(0.35, 0.35, 0.38)
			if _elapsed >= COOLDOWN_SECONDS:
				_enter(State.IDLE)
		State.IDLE:
			_plate.color = Color(0.5, 0.5, 0.54)


func _enter(next: State) -> void:
	state = next
	_elapsed = 0.0
	if next == State.FIRING:
		fired.emit()


## Called by the arena every frame with the target's x. The hazard arms when
## the TARGET is over it and is already busy otherwise.
func notice(target_x: float) -> void:
	if state != State.IDLE:
		return
	if absf(target_x - global_position.x) <= DETECT_HALF_WIDTH:
		_enter(State.WARNING)


## True while standing here hurts.
func is_lethal_at(x: float) -> bool:
	return state == State.FIRING and absf(x - global_position.x) <= HALF_WIDTH
