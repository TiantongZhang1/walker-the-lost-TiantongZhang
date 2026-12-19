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
## A10 run 21. Emitted whenever [method equip] takes, so the HUD can draw
## what is in the hand without polling for it.
##
## [b]The player announces; the HUD listens.[/b] Same direction as
## `health_changed`, and the same rule `CLAUDE.md` states as "presentation
## and AI read game state and never write it". The hall has no HUD at all
## -- §8's fixed camera and `test_shrine.gd`'s zero-`CanvasLayer` check --
## so this signal has exactly one listener and it lives on the floor.
signal weapon_changed(weapon: Weapon)

## What the player is committed to. Presentation reads it; nothing outside
## this script writes it.
enum Action { NONE, SWING, ROLL }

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

## [b]The roll.[/b] The design document calls it the one defensive verb --
## there is no block and no parry anywhere in that design -- and says floor
## one is the floor that teaches it. Four numbers, three of them derived
## from something that already exists rather than chosen for feel.
##
## [b]`ROLL_SECONDS` 0.300[/b] is 18 physics frames at 60, the same count as
## the `swing` clip's 18 drawn frames. Both verbs commit for the same length
## of time, which is the only reason a player can learn one from the other.
##
## [b]`IFRAME_FROM` to `IFRAME_TO` is 0.200 s[/b], exactly TWICE
## `Guard.STRIKE_ACTIVE` (0.100). That is the whole derivation: a window
## narrower than the strike cannot cover one, and a window the same width
## would demand a perfect frame. Twice it leaves 0.050 s of slack each side
## -- a real timing test with a real margin. The 0.050 s of startup and
## 0.050 s of recovery OUTSIDE the window are what make a mistimed roll
## worse than standing still, which is §7.6's first player skill: [i]roll on
## the attack, not on the wind-up[/i].
##
## [b]`ROLL_SPEED` 168[/b] is 1.75 x `SPEED`, so one roll covers 50.4 px --
## three player-widths, and 10 px further than a swing reaches. You can
## leave a fight with it.
##
## [b]`ROLL_COOLDOWN` 0.250[/b] is what stops the roll being a faster walk:
## roll-then-wait covers 50.4 px per 0.550 s = 92 px/s, just under `SPEED`.
## Chaining rolls across the floor is a choice about safety, never speed.
##
## [b]All four are proposals.[/b] The author plays; the verdict goes in
## `TUNING.md` in their own words.
const ROLL_SECONDS := 0.300
const ROLL_SPEED := 168.0
const IFRAME_FROM := 0.050
const IFRAME_TO := 0.250
const ROLL_COOLDOWN := 0.250

## [b]What the player swings when nobody said otherwise.[/b] A resource,
## not a literal, so the one place the sword's numbers live is
## `features/weapon/sword.tres` -- and so a test that builds a bare player
## gets the weapon this project has had since A7 without knowing weapons
## exist.
const DEFAULT_WEAPON := preload("res://features/weapon/sword.tres")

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

## Bumped once per roll that actually starts, so `player_anim.gd` can tell
## a new roll from a continuing one. Same shape, same reason, as
## `swing_count`.
var roll_count := 0

var _buffered_attack := false
var _roll_left := 0.0
var _roll_cooldown_left := 0.0
var _roll_dir := 1
## What `collision_layer` is when the player is an ordinary target. Read
## from the scene in `_ready` rather than written here as a literal 2, so
## the one place layer 2 is declared stays `player.tscn`.
var _base_layer := 0
## `Hitbox.position` as the scene author placed it, and then as the blade
## in hand needs it. The design lives in `player.tscn`; this script mirrors
## it and, since A10 run 20, stretches it to whatever is being held.
var _hitbox_offset := Vector2.ZERO
## True once the hitbox's `RectangleShape2D` is this player's own copy
## rather than the one `player.tscn` shares between every instance of
## itself. See [method _fit_hitbox_to_blade].
var _hitbox_shape_is_mine := false

## [b]A10: a weapon changes what a swing DOES, never the swing.[/b] The
## `swing` clip is A7's and this revision does not touch it -- 18 frames at
## 30 fps, the same active window, the same recovery, the same commitment.
## What the weapon decides is what happens on the frame that window opens:
## a BLADE lets `Hitbox` connect, a BOLT sends something flying instead.
##
## [b]Null means the sword.[/b] `_ready` equips [constant DEFAULT_WEAPON]
## when nobody handed one over, so every suite written before this
## revision -- all of which build a player and swing it -- keeps the
## weapon it was written against without saying so.
var weapon: Weapon = null

## Bolts this player has actually sent out. Read-only state for tests, the
## same shape as `swing_count` and `roll_count`, and the only way to ask
## "did the staff fire?" without reaching into the room.
var bolts_fired := 0

## `Hitbox.collision_mask` as the scene author placed it, so the one place
## layer 4 is declared stays `player.tscn` -- `_base_layer`'s own rule.
var _base_hitbox_mask := 0

## [b]Last frame's `Hitbox.monitoring`, so the rising edge can be seen.[/b]
## The `swing` clip owns that property -- A7's one exception to
## "presentation never writes game state" -- and this only watches it.
var _hitbox_was_open := false

@onready var _anim: AnimationPlayer = $AnimationPlayer
@onready var _hitbox: Area2D = $Hitbox
@onready var _blade: Sprite2D = $Rig/SwordArm/Blade


func _ready() -> void:
	_anim.animation_finished.connect(_on_animation_finished)
	_hitbox_offset = _hitbox.position
	_base_layer = collision_layer
	_base_hitbox_mask = _hitbox.collision_mask
	equip(weapon if weapon != null else DEFAULT_WEAPON)


## True while the swing owns the player. Read by `_physics_process` every
## physics tick, which is the tick the active window is read on.
## Committed to something: the facing is frozen and no new verb starts.
##
## [b]A10: a roll is a commitment too[/b], so this covers both. Callers that
## mean the SWING specifically -- the clip, the recovery buffer -- ask
## [method is_swinging], which is why that method now exists. Every caller
## outside this file was checked when the roll landed; the ones that meant
## "a swing is in progress" were moved, the ones that meant "do not take
## input" were left.
func is_locked() -> bool:
	return action == Action.SWING or action == Action.ROLL


func is_swinging() -> bool:
	return action == Action.SWING


func is_rolling() -> bool:
	return action == Action.ROLL


## 0.0 on the frame the roll starts, 1.0 at its end; -1.0 when not rolling.
## `player_anim.gd` turns this into one revolution of the rig.
func roll_progress() -> float:
	if action != Action.ROLL:
		return -1.0
	return clampf(1.0 - _roll_left / ROLL_SECONDS, 0.0, 1.0)


## Seconds since this roll began, or -1.0 when not rolling.
func roll_elapsed() -> float:
	if action != Action.ROLL:
		return -1.0
	return ROLL_SECONDS - _roll_left


## [b]The i-frame window, and why it is derived rather than stored.[/b]
##
## §10 of the design document: "The roll state owns the i-frame timer, so
## invulnerability cannot leak into another state." A boolean that one place
## sets true and another sets false can leak -- through an early return,
## through a death mid-roll, through a state changed from outside. This
## cannot. It is computed from the roll's own clock every time it is read,
## and its first line is the state check: there is no frame on which
## `action` is not `ROLL` and this is true.
var invulnerable: bool:
	get:
		if action != Action.ROLL:
			return false
		var t := ROLL_SECONDS - _roll_left
		return t >= IFRAME_FROM and t < IFRAME_TO


## Grounded only, and that is a design decision rather than a limitation.
## The document says floor one teaches the roll; a verb that also works in
## the air is two verbs to teach, and the air already has the jump.
func can_roll() -> bool:
	return health > 0 and not is_locked() and is_on_floor() \
		and _roll_cooldown_left <= 0.0


func _physics_process(delta: float) -> void:
	# **The frame the window opens is the frame the bolt leaves.** The clip
	# writes `Hitbox.monitoring` on the `AnimationPlayer`'s own physics
	# update, and tree order puts that AFTER this node's, so what is read
	# here is last frame's value. That is not a frame of lag against the
	# sword -- it is the same frame the sword first connects on, because an
	# `Area2D` publishes its overlaps at the end of a physics step
	# (§9.0.8's measured fact). Neither weapon is the faster one by
	# accident, and `test_weapon.gd` section D measures it rather than
	# trusting this paragraph.
	var window_open: bool = _hitbox != null and _hitbox.monitoring
	# **`has_bolt()`, not `not uses_hitbox()`.** Until A10 run 20 those two
	# were the same question asked backwards; the keen sword is a BLADE
	# that also throws a cut, so the steel connects AND something leaves
	# it on the same frame. The staff's behaviour is unchanged, which is
	# what `test_weapon.gd` section D is still measuring.
	if window_open and not _hitbox_was_open and health > 0 \
			and weapon != null and weapon.has_bolt():
		_fire_bolt()
	_hitbox_was_open = window_open

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# **A10: the roll's clock, ticked before anything reads it.** Everything
	# that asks about the roll this frame -- `invulnerable`, the velocity
	# branch, `player_anim.gd` -- sees the same number.
	_roll_cooldown_left = maxf(_roll_cooldown_left - delta, 0.0)
	if action == Action.ROLL:
		_roll_left -= delta
		if _roll_left <= 0.0:
			_end_roll()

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
	#
	# **A10 adds the one exception: a ROLL cannot be jumped out of.** The
	# swing's rule above is unchanged and `test_swing_edges.gd` section D
	# still asserts it. The roll is different because its whole value is the
	# i-frame window, and a verb you can leave early is a window you can
	# leave early -- the player would jump the moment the danger passed and
	# never learn the recovery they are supposed to be afraid of.
	if Input.is_action_just_pressed("jump") and is_on_floor() \
			and not is_rolling():
		velocity.y = JUMP_VELOCITY

	# Read before the attack branch, so that on a frame where both keys land
	# the defensive verb wins. Nothing can interrupt a roll, so this only
	# ever matters on the frame one STARTS.
	if Input.is_action_just_pressed("roll") and can_roll():
		_start_roll()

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

	if action == Action.ROLL:
		# Fixed when the roll began. The axis is not read: a roll is a
		# committed direction as well as a committed length, which is what
		# makes rolling INTO something a decision rather than a correction.
		velocity.x = float(_roll_dir) * ROLL_SPEED
	else:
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
	_apply_invulnerability()

	move_and_slide()


## Put a weapon in the player's hands. Safe before `_ready` -- the node
## references are `@onready`, so the real work is repeated there.
##
## [b]Nothing else may write `weapon`.[/b] Equipping has three consequences
## and they must not come apart: what the hitbox masks, what the blade
## looks like, and what a swing spawns.
func equip(w: Weapon) -> void:
	weapon = w
	_apply_weapon()


## [b]A bolt weapon zeroes the hitbox's mask, and that is the roll's own
## shape -- one property on one node.[/b]
##
## It kills BOTH damage paths this repository has at once. The guard
## listens to this area's `body_entered` (`guard.gd::_connect_player_hitbox`)
## and an area that masks nothing never enters anything; and `Hitbox` is
## what the guard's own hurt check reads. So a staff cannot cut, without
## a single `if weapon ==` written into any enemy.
##
## `monitoring` is left alone deliberately. The clip owns it, the clip is
## A7's, and the rising edge it produces is how the bolt knows when to go.
func _apply_weapon() -> void:
	if weapon == null:
		return
	if _hitbox != null:
		_hitbox.collision_mask = _base_hitbox_mask if weapon.uses_hitbox() else 0
		_fit_hitbox_to_blade()
	if _blade != null and weapon.texture != null:
		_blade.texture = weapon.texture
		# **The hilt sits on the pivot**, which is what `Blade.offset.y`
		# being `-LEN/2` has meant since the sword came back in A7. A
		# longer picture with the shipped offset would have hung the grip
		# in mid-air and swung the blade about its middle.
		_blade.offset.y = -weapon.blade_px / 2.0
	# Last, so that anything listening is told about a weapon that is
	# already wearing all three of its consequences.
	weapon_changed.emit(weapon)


## [b]The drawn blade's length sizes the box, and nothing else may.[/b]
##
## `Weapon.blade_px` is one number with two consumers — the picture and the
## reach — and `Guard.fit_attack_to_reach()` is this same function on the
## other side of the fight. §9.0.5 fixed both ends of the box and they are
## still fixed: the near edge does not move, so the swing gains nothing
## behind it, and the far edge follows the blade **by ratio**, which at 26
## px reproduces `player.tscn`'s shipped +3 .. +35 exactly. That is how
## this change is proved harmless rather than argued harmless, and it is
## why `test_swing_edges.gd` is untouched and green.
##
## Two things this function had to be taught, both of which this repository
## has already paid for once:
##
## 1. [b]The shape is duplicated first.[/b] A `SubResource` in a
##    `PackedScene` is shared by every instance of that scene, so resizing
##    it in place resizes the hall's player the moment the floor's player
##    equips — §9.0.16 for the guard's `Attack`, §9.0.18 one worse for the
##    body and hurtbox sharing one shape.
## 2. [b]It owns `_hitbox_offset`.[/b] [method _face] rebuilds
##    `Hitbox.position` from that cache every physics frame, so a version
##    that moved the box and left the cache alone would have had the next
##    frame put it straight back. A longer sword would have lasted exactly
##    one frame, which is ISOLDE's reach in §9.0.16, word for word.
func _fit_hitbox_to_blade() -> void:
	var shape := _hitbox.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if shape == null:
		return
	var box := shape.shape as RectangleShape2D
	if box == null:
		return
	if not _hitbox_shape_is_mine:
		box = box.duplicate() as RectangleShape2D
		shape.shape = box
		_hitbox_shape_is_mine = true
	var far := weapon.box_far()
	box.size.x = far - Weapon.BOX_NEAR
	_hitbox_offset.x = (Weapon.BOX_NEAR + far) * 0.5
	_face()


## [b]The bolt is added to the ROOM, not to the player.[/b] A child of the
## player would be carried along by them, which is the one thing a
## projectile must not do -- and it is the same reason `chest.gd` ejects
## its loot into the room rather than parenting it.
func _fire_bolt() -> void:
	if weapon == null or weapon.bolt_scene == null:
		return
	var room := get_parent()
	if room == null:
		return
	var bolt := weapon.bolt_scene.instantiate()
	# Set BEFORE `add_child`, because `add_child` runs `_ready`, and
	# `MagicBolt._ready` reads `direction` to decide which way it points.
	# A bolt configured afterwards flies right and faces left.
	if bolt is MagicBolt:
		var shot := bolt as MagicBolt
		shot.direction = facing
		shot.speed = weapon.bolt_speed
		shot.life_s = weapon.bolt_life_s
		shot.damage = weapon.bolt_damage
	room.add_child(bolt)
	# After `add_child`: a node outside the tree has no global space.
	if bolt is Node2D:
		(bolt as Node2D).global_position = global_position \
			+ Vector2(weapon.muzzle.x * float(facing), weapon.muzzle.y)
	bolts_fired += 1


## [b]I-frames are one property on one node.[/b]
##
## §10 of the design document asks for exactly this: "attacker and victim
## never share a collision layer, so i-frames are one property on one node
## and not a special case written into every enemy." This project already
## has that shape -- `spike_trap.gd`'s `HurtArea` and `guard.gd`'s `Attack`
## both mask layer 2 and reach the player through its BODY -- so taking the
## player off layer 2 makes every attack in the game miss, including ones
## written after this line.
##
## [b]`take_damage` deliberately does NOT also check `invulnerable`.[/b] Two
## nets mean a test passes with either one broken and the broken one is
## invisible. There is one mechanism: section C of `test_roll.gd` asserts
## the layer itself, and D and E drive a real trap and a real guard strike
## through the window. If a damage source is ever added that does not go
## through collision, this comment is where to come back to.
##
## `collision_mask` is untouched, so a rolling player still falls on the
## floor and is still stopped by a locked door.
func _apply_invulnerability() -> void:
	collision_layer = 0 if invulnerable else _base_layer


## Mirrors the hitbox onto the side the player is aimed at. The only writer
## of `Hitbox.position` in this project.
func _face() -> void:
	if _hitbox == null:
		return
	_hitbox.position = Vector2(absf(_hitbox_offset.x) * float(facing),
		_hitbox_offset.y)


## [b]You roll where you are holding, or where you are facing.[/b] §7.6 of
## the design document wants a player "comfortable rolling toward a boss",
## so a held direction wins and the facing follows it. Otherwise escaping
## past something you are facing would need a turn first, and the turn costs
## the frames the roll was supposed to buy.
func _start_roll() -> void:
	var held := Input.get_axis("move_left", "move_right")
	_roll_dir = int(signf(held)) if not is_zero_approx(held) else facing
	facing = _roll_dir
	action = Action.ROLL
	_roll_left = ROLL_SECONDS
	roll_count += 1


## The only way out of a roll other than death. `_apply_invulnerability` is
## called here as well as in `_physics_process` so the layer is restored on
## the same frame the state leaves ROLL, not on the next one.
func _end_roll() -> void:
	_roll_left = 0.0
	action = Action.NONE
	_roll_cooldown_left = ROLL_COOLDOWN
	_apply_invulnerability()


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


## Put health back, up to [constant MAX_HEALTH]. Called by `chest.gd`
## when the player walks over a flask.
##
## [b]A flask at full health is spent.[/b] This returns without emitting,
## so the HUD does not flicker, but it does NOT refuse the pickup -- §7.2
## of the design document is [decided] that there is no inventory, so there
## is nowhere to put an unused flask back. `chest.gd`'s comment carries the
## decision; this is the half of it that is code.
func heal(amount: int) -> void:
	if amount <= 0 or health <= 0 or health >= MAX_HEALTH:
		return
	health = mini(health + amount, MAX_HEALTH)
	health_changed.emit(health, MAX_HEALTH)


func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	health_changed.emit(health, MAX_HEALTH)
	if health == 0:
		# Death aborts the swing. Committed means committed to the swing, not
		# to finishing it after dying -- CHANGE-BRIEF.md §7's interrupt table.
		action = Action.NONE
		# A10: and the roll with it, so the i-frame window cannot outlive
		# the player who was inside it.
		_roll_left = 0.0
		_buffered_attack = false
		_apply_invulnerability()
		died.emit()
