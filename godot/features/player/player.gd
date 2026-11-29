class_name Player
extends CharacterBody2D

## The Lost's player.
##
## Move and jump, enough health for a spike trap to mean something, and, from
## Assignment 7, **one committing attack**. The GDD's three-hit combo, MP
## magic and dodge roll are still not here; `GDD.md:393` lists the full state
## machine and this builds five of its states.
##
## **Assignment 7 changes movement, and `CHANGE-BRIEF.md` §11 names the
## change before it happens.** Speed, jump velocity, gravity and the existing
## bindings are untouched. What is new is a SWING that cannot be cancelled,
## which is `GDD.md:198` in code: *"The combo is committed: once a swing
## starts it finishes, so holding attack is a real risk and letting go is a
## real choice."*
##
## **The lock has narrowed twice since it was written, and both times because
## the author played it.** Revision 7.0.6 let the player walk during a swing;
## revision 7.0.10 let them jump. What is left of the commitment is that the
## clip always runs to its own end and the facing cannot change -- a swing
## cannot be ABANDONED, but it no longer freezes the body.
##
## **This script owns the state machine, because committing is
## gameplay.** `player_anim.gd` reads it and plays clips; it writes nothing
## here. The one thing that crosses the other way is the clip's own clock:
## this script listens to `AnimationPlayer.animation_finished` to learn that
## the swing is over, and reads `current_animation_position` to tell startup
## and active from recovery. That is the game reading a node in its own
## scene, and it is the measurement `CHANGE-BRIEF.md` §8 is about.
##
## Scale: 16 px = 1 m, so this 28 px sprite is a 1.75 m adventurer.

signal health_changed(current: int, maximum: int)
signal died

## What the player is committed to. Presentation reads it; nothing outside
## this script writes it.
enum Action { NONE, SWING }

const MAX_HEALTH := 5
const SPEED := 96.0           # 6 m/s
const JUMP_VELOCITY := -260.0
const GRAVITY := 900.0

## Below this the player is standing still as far as the facing is
## concerned. `_physics_process` decelerates with `move_toward(..., SPEED)`,
## so x velocity lands exactly on 0 rather than drifting, and any value
## above this means input. Moved here from `player_anim.gd` in A10 together
## with the facing itself.
const MOVING_EPS := 1.0

const SWING_CLIP := "swing"
## CHANGE-BRIEF.md §6: recovery begins on frame 10 at 30 fps. A second
## attack is ignored before this and buffered after it.
const RECOVERY_START := 0.3333333

var health := MAX_HEALTH
var action := Action.NONE
## Increments on every swing that actually starts. `player_anim.gd` watches
## it to know a NEW swing began, because `AnimationPlayer.play()` called with
## the name already playing resumes instead of restarting.
var swing_count := 0
## Which way the player is aimed: `+1` right, `-1` left. The poses are drawn
## facing right, so this is the last direction actually walked.
##
## [b]A10 moved this out of `player_anim.gd`, because it turned out to be
## gameplay.[/b] It lived in presentation for three assignments and looked
## like it belonged there -- all it did was set `Rig.scale.x`, which mirrors
## the body, the legs and the sword arm. What nobody checked was the one
## node the mirror does NOT reach: `Hitbox` is a child of `Player`, not of
## `Rig`, so `Rig.scale.x = -1` never touched it and nothing else ever
## wrote `Hitbox.position`. A leftward swing put the hitbox behind the
## player's back.
##
## `audit_swing_reach.gd` measured it before the fix: facing right a swing
## connected out to **22 px**, facing left out to **2 px** -- the guard had
## to be standing inside the player. The author played the floor and said
## the sword felt too short; it was not short, it was on the wrong side
## half the time.
##
## This is the same bug `guard.gd`'s `_face()` had at Assignment 9, from
## the other direction: there the strike box was never mirrored, here it is
## the player's. A mirrored sprite and an unmirrored box look identical in
## every headless assertion, which is why both were found by playing.
var facing := 1

var _buffered_attack := false
## `Hitbox.position` as the scene author placed it. The design lives in
## `player.tscn`; this script only mirrors it.
var _hitbox_offset := Vector2.ZERO

@onready var _anim: AnimationPlayer = $AnimationPlayer
@onready var _hitbox: Area2D = $Hitbox


func _ready() -> void:
	_anim.animation_finished.connect(_on_animation_finished)
	_hitbox_offset = _hitbox.position


## True while the swing owns the player. Read by `_physics_process` every
## physics tick, which is the tick the active window is read on.
func is_locked() -> bool:
	return action == Action.SWING


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# **Revision 7.0.6: a swing no longer locks movement.** The author asked
	# to be able to walk while swinging, so the movement block below now runs
	# whether or not a swing owns the player. Revision 7.0.5's ground-plant /
	# air-carry split goes with it: there is nothing left to plant or to carry
	# once the axis is read every tick either way.
	#
	# **What a commitment still means here, and it is not nothing:**
	#   * it cannot be CANCELLED -- no input sets `action` back to NONE;
	#   * it cannot be RESTARTED -- a second attack is ignored in startup and
	#     active and buffered in recovery, the phase coming from the clip's
	#     own playhead rather than from a timer kept here;
	#   * it always plays ALL 18 FRAMES; `animation_finished` is the only way
	#     out of it, and death;
	#   * **no turn.** `player_anim.gd` freezes `Rig.scale.x` while locked, so
	#     you may walk backwards out of your own swing but you may not change
	#     which way the blade is going. Direction is the commitment that
	#     survives, and it is the one the blade's arc actually depends on.
	#
	# What is lost is the movement COST -- the half of `GDD.md:198` that made
	# holding attack a risk. CHANGE-BRIEF.md revision 7.0.6 argues that trade
	# instead of hiding it.
	#
	# **Revision 7.0.10: the jump is read on every tick, locked or not.** The
	# author asked to be able to jump mid-swing *without interrupting it*, and
	# the two halves of that sentence are different claims:
	#
	#   * *jumping works* is this branch moving out of the `else`;
	#   * *it does not interrupt* is the fact that the jump writes **one
	#     field, `velocity.y`, and nothing else**. It does not touch `action`,
	#     `swing_count`, `_buffered_attack`, or any AnimationPlayer. There is
	#     no code path from a jump to the swing's clock, so the swing cannot
	#     notice. `player_anim.gd` ranks `is_locked()` above its airborne
	#     branch, so leaving the floor does not change the clip either.
	#
	# `is_on_floor()` stays, and it is now the ONLY gate: you may jump out of
	# a ground swing, and you may not jump during an air swing, for the same
	# reason you may not jump twice without a swing -- there is no double
	# jump in this game. The lock stopped being the reason.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if is_locked():
		if Input.is_action_just_pressed("attack") \
				and _anim.current_animation == SWING_CLIP \
				and _anim.current_animation_position >= RECOVERY_START:
			_buffered_attack = true
	# No `is_on_floor()` on the attack since revision 7.0.5: the swing works
	# in the air. `player_anim.gd` ranks `is_locked()` above the airborne
	# branch, so `swing` wins over `rising` / `falling`.
	elif Input.is_action_just_pressed("attack") and health > 0:
		_start_swing()

	var direction := Input.get_axis("move_left", "move_right")
	if is_zero_approx(direction):
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
	else:
		velocity.x = direction * SPEED

	# **The facing, and the hitbox that follows it.** Read after the
	# velocity block so it sees this tick's input, which is where
	# `player_anim.gd` read it from before A10 -- the behaviour is
	# unchanged, only the owner is. `is_locked()` freezes it, which is what
	# makes a swing uncancellable in direction as well as in time.
	#
	# Tree order puts this node ahead of `AnimationPlayer`, so the hitbox
	# has already moved on the frame the clip opens the window.
	if not is_locked() and absf(velocity.x) > MOVING_EPS:
		facing = int(signf(velocity.x))
	_face()

	move_and_slide()


## Mirrors the hitbox onto the side the player is aimed at. The only writer
## of `Hitbox.position` in this project.
func _face() -> void:
	if _hitbox == null:
		return
	_hitbox.position = Vector2(absf(_hitbox_offset.x) * float(facing),
		_hitbox_offset.y)


func _start_swing() -> void:
	action = Action.SWING
	swing_count += 1
	# Revision 7.0.6: this no longer touches velocity at all. A swing
	# that planted the player on its first frame and let them walk on
	# the second would read as a stutter, and the movement block runs
	# on this frame too now.


func _on_animation_finished(name: StringName) -> void:
	if name != SWING_CLIP:
		return
	action = Action.NONE
	# The buffered swing no longer needs the floor either -- otherwise a
	# swing buffered during an airborne recovery would be silently dropped,
	# which is H6's failure wearing a different hat.
	if _buffered_attack and health > 0:
		_buffered_attack = false
		_start_swing()
	else:
		_buffered_attack = false


func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	health_changed.emit(health, MAX_HEALTH)
	if health == 0:
		# Death aborts the swing. Committed means committed to the swing, not
		# to finishing it after dying -- CHANGE-BRIEF.md §7's interrupt table.
		action = Action.NONE
		_buffered_attack = false
		died.emit()
