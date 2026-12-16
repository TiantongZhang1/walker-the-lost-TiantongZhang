class_name Guard
extends CharacterBody2D

## The room's first enemy, decided by a behaviour tree written from scratch.
##
## Specified in `CHANGE-BRIEF.md` §4 and §5, with revisions 9.0.1 (sight is a
## facing cone, because this room has nothing to hide behind) and 9.0.2 (R6's
## one named exception).
##
## Rules this implements, by their numbers in the brief:
##   R1  patrols POST_WEST..POST_EAST, turning within one decision tick of a
##       post and dwelling DWELL_SECONDS plus a SEEDED jitter.
##   R2  leaves Patrol for Chase within one decision tick when the player is
##       within SIGHT_PX and on the side this guard faces.
##   R3  strikes within STRIKE_PX: Attack.monitoring true for STRIKE_ACTIVE,
##       and no second strike for STRIKE_COOLDOWN.
##   R4  holds position while a trap within TRAP_LOOKAHEAD_PX ahead is
##       WARNING or FIRING. This OUTRANKS chase, and the order of the root
##       Selector's children is the only thing that says so.
##   R5  takes damage from a trap firing under it and from the player's
##       swing; at zero health it stops deciding.
##   R6  writes no player or trap PROPERTY and calls no trap method. Its one
##       write outside itself is player.take_damage(), the same public call
##       spike_trap.gd already makes. Revision 9.0.2.
##   R7  the tree is re-entered FROM THE ROOT every decision tick. Nothing
##       here remembers which branch ran last; bt_trace[0] is the assertion.
##   R8  same seed, same spawns, pinned frame rate -> identical trace.
##
## [b]The decision clock.[/b] Every DECISION_FRAMES-th physics frame, counted
## in frames and not in accumulated delta, because an accumulator drifts and
## a drifting decision interval makes R8 untestable. Movement is applied
## every physics frame from the last decision; only the decision is throttled.

signal damaged
signal died
## The same event as [signal died], seen the way the design document sees
## it. `died` is the mechanical fact -- health reached zero -- and every
## test written before A10 subscribes to it; `purified` is what that fact
## MEANS in this game, and it is the only one the ending listens to.
##
## Two signals for one moment is usually a smell. Here it is the point: the
## design document's §2 says "you do not kill the bosses, you cure them",
## and a file that emits only `died` has quietly decided otherwise.
## `run.gd` already refused to make that call for the author -- it named
## its win state CLEARED and said so in its header. This is the other half
## of that refusal.
signal purified

## A10 run 15: the same event for something that was never a person.
##
## [b]A minion falling is not a rescue and must not look like one.[/b]
## `died` is the mechanical fact and everything written before this run
## subscribes to it; `purified` is a predecessor coming back. A monster
## that was only ever a monster emits this third one, so a listener has to
## say which of the two endings it means.
signal fell

const SPEED := 56.0
const GRAVITY := 900.0

## The arena, at the east end of the floor. A10 widened the room from
## one screen to three: the guard used to patrol 128..240, which was
## the middle of the only room there was, and is now the keeper of the
## last third.
##
## **160 px wide and not wider.** `test_guard_bt.gd` section A asserts
## at least three turns in ten seconds, which at SPEED 56 px/s caps a
## leg at about 186 px. A patrol that spanned the whole arena would
## pass every other assertion in that section and quietly fail that
## one, so the arena is wider than the patrol on purpose: the guard
## has somewhere to chase you to.
const POST_WEST := 1340.0
const POST_EAST := 1500.0
const POST_EPS := 2.0
const DWELL_SECONDS := 0.60
const DWELL_JITTER := 0.20

## [b]Two thresholds, not one. A Schmitt trigger.[/b]
##
## The guard starts seeing the player at `SIGHT_PX` and stops seeing them
## at `SIGHT_RELEASE_PX`. Between the two it keeps whatever answer it gave
## last, which is what the option table means by *hysteresis where a
## boundary could flicker*.
##
## [b]`CHANGE-BRIEF.md` §6 predicted the flicker and was half right.[/b] It
## said a player held at exactly 72 px would flip `MoveToPlayer` / `Patrol`
## once per decision tick. `audit_sight_boundary.gd` walked the boundary
## and found that a player held PERFECTLY STILL flips **zero** times at all
## 51 distances — a hard threshold fed a constant answers the same way
## every tick. The flicker needs a moving input, and a person standing at
## the edge of a guard's vision is a moving input: with the player
## oscillating ±2 px at 4 Hz, the tree changed its mind **19 times in 24
## decisions**, 0.95 changes per crossing. It followed every wobble.
##
## [b]Why 12 px.[/b] The guard decides every 6th physics frame, 0.100 s,
## and the player moves `Player.SPEED` 96 px/s — **9.6 px between
## decisions**. A band narrower than that can be crossed in both directions
## inside a single decision, which is a band that does not exist. 12 px is
## that number rounded up, and it costs the player 0.125 s of extra retreat
## to break away. It is not a feel number and it was not guessed.
const SIGHT_PX := 72.0
const SIGHT_RELEASE_PX := 84.0
## §9.0.6's 12 px, named so that a per-floor acquire radius cannot lose it.
## **Derived from the player, not from the guard**: `Player.SPEED` 96 over
## a 0.100 s decision tick is 9.6 px between decisions, and a band
## narrower than that can be crossed both ways inside one decision and is
## not a band. Rounded up to 12. Nothing in that sentence mentions how far
## the guard can see, which is why it survives being made per-floor.
const SIGHT_BAND := SIGHT_RELEASE_PX - SIGHT_PX
const STRIKE_PX := 16.0
## `guard.tscn`'s own `Attack` geometry, named so `_fit_attack_to_reach`
## can scale it. +10 with a 14 px box reaches +17 against `STRIKE_PX` 16.
const ATTACK_X := 10.0
const ATTACK_W := 14.0
## What `guard.tscn`'s body box is tall. [method fit_sprite_to_texture]
## aims a picture of any height against it; nothing else may change it.
const BODY_H := 28.0

## What `guard.tscn`'s `Hurtbox` is wide, which [member bulk] scales. The
## height is not scaled: `health_pips.gd` places its row over the head and
## the body box is 28 tall, so growing a monster upward would move two
## things that have nothing to do with how big it looks.
const HURT_W := 10.0
const STRIKE_ACTIVE := 0.100
const STRIKE_COOLDOWN := 0.800
const TRAP_LOOKAHEAD_PX := 40.0
## How far behind the guard a trap may be and still count as "ahead": the
## guard standing ON a trap must hold, and its dx is then about zero.
const TRAP_BEHIND_SLACK := 8.0

## How long a blow takes the guard out of the fight. 0.18 s is eleven
## physics frames — long enough to read as a reaction and shorter than the
## player's own 0.6 s swing, so a staggered guard is interrupted, not
## stunlocked. Before this it absorbed a sword blow without so much as
## breaking stride, which made the player's 36-frame commitment feel like
## a punishment with no payoff.
const STAGGER_SECONDS := 0.18
## It gives ground, at about a third of walking pace. 0.18 s at 0.6 x 56
## is 6 px — a flinch, not a knockback.
const STAGGER_PUSH := 0.6

const DECISION_FRAMES := 6
const MAX_HEALTH := 3

## The form underneath. A texture swap on the Sprite2D this scene already
## has -- not a second node, not a second scene, not a re-parent.
##
## `tools/make_exit_sprites.py` draws it to the armoured sprite's own
## measurements and asserts both of them: feet on row 27 and ink inside the
## 10 px collision box. The swap therefore cannot move the figure, which
## matters because this is the one frame of the game the player is going to
## be looking straight at.
const HUMAN_TEXTURE: Texture2D = preload("res://assets/sprites/guard_human.png")

## Seeded, never randomize(). R8 is untestable without this and a test that
## runs a scenario once cannot see that it is missing.
@export var rng_seed: int = 20261128
@export var start_facing: int = 1
## Turned off by the cost script and by the R6 snapshot test. The guard still
## decides to strike; it just does not open the window or call take_damage.
@export var strike_enabled: bool = true

## ------------------------------------------------- A10 runs 14 and 14b
##
## **Four floors, four of these, and every default here is floor one's.**
## The behaviour tree, the decision tick, the strike window and the
## stagger are the same on all four: §1 of `CHANGE-BRIEF.md` is [decided]
## that the tree is this assignment's AI element, and four trees would be
## four things to prove instead of one. What a floor may say is how its
## boss *uses* that tree.
##
## [b]Run 14 said the sight band could not be among them, and run 14b
## changed its mind.[/b] The reasoning then was that §9.0.6 derived the
## 12 px hysteresis from the decision tick, and that `guard_debug.gd` drew
## both radii from the constants, so a per-floor radius would make the
## derivation per-floor and the overlay a lie.
##
## **Half of that was wrong and the other half was fixable.** The 12 px is
## derived from the PLAYER's speed and the decision tick -- 96 px/s, 0.100
## s, 9.6 px between decisions, rounded up -- and the acquire radius
## appears nowhere in it. The band transfers unchanged to any radius,
## which is why [constant SIGHT_BAND] exists and why no floor is allowed
## to name a release distance: there is one number per floor and the
## second is derived from it, so the two cannot drift apart. The overlay
## was the fixable half -- it reads the instance now.
##
## **The same rule applies to reach.** `strike_px` is the decision
## threshold AND the `Attack` box is the thing that connects. Two numbers
## that must agree is this repository's recurring fault, so `_ready` sizes
## the box from `strike_px` and nothing else may set it.
## [b]Is this the one the floor is named after?[/b] A10 run 15 put small
## monsters in the approach, and they are this same class with this same
## tree -- §1 is [decided] that the behaviour tree is this assignment's AI
## element, and five trees would be five things to prove instead of one.
##
## What the flag decides is what happens at zero health, and what else in
## the room is allowed to care. A boss is purified, drops the key and ends
## the floor; a minion falls and is gone. **`run.gd` and `key_drop.gd` look
## for the boss and not for the first `Guard` they find**, which is why the
## default is `true`: every hand-built test world in this repository builds
## a bare guard and has every right to keep meaning the boss.
@export var is_boss: bool = true
@export var max_health: int = MAX_HEALTH
## The two ends of the patrol, in room coordinates.
@export var post_west: float = POST_WEST
@export var post_east: float = POST_EAST
## How fast this boss walks. Floor one's 56 is two thirds of the player's
## 96, which is what makes backing off a real option against OREN.
@export var move_speed: float = SPEED
## Where it acquires the player. The release radius is NOT settable --
## see [constant SIGHT_BAND].
@export var sight_px: float = SIGHT_PX
## How close it has to be to swing, and how far the swing reaches. One
## number: `_ready` sizes the `Attack` box from it.
@export var strike_px: float = STRIKE_PX
## Seconds between strikes.
@export var strike_cooldown: float = STRIKE_COOLDOWN
## ------------------------------------------------------- A10 run 18
## How many blows one commitment is worth. 1 is every boss before floor
## four; floor four's swings its crozier twice.
##
## [b]A chain is committed in TIME, the way the player's swing is.[/b]
## `player.gd` refuses to cancel, restart or turn a swing, and
## [method _advance_chain] gives the boss the same deal: once the first
## blow opens, the second one happens, on the clock and not on the tree.
## A player who rolls out of reach is not followed -- the blow lands
## where the boss is standing.
##
## [b]What it does NOT commit is the facing.[/b] `_face()` runs every
## physics frame from `facing`, which the tree writes, so a boss with a
## 0.100 s decision tick can turn once inside a 0.200 s gap. That is an
## asymmetry with the player's rule and it is left in rather than
## papered over: locking it would mean a second owner for a property A9
## gave to one place. §9.0.22.
@export var strike_chain: int = 1
## Seconds from one blow OPENING to the next one opening, so it has to
## clear [constant STRIKE_ACTIVE] or the two windows are one window.
##
## [b]The bound is the roll, measured as distance and not as time.[/b]
## One roll's i-frames are 0.200 s and cannot cover a chain that spans
## longer than that -- but the roll also MOVES, at `Player.ROLL_SPEED`
## 168, and the staff only reaches `strike_px`. So the question a floor
## has to answer is `ROLL_SPEED * strike_gap > strike_px`: by the time
## the second blow opens, has the roll carried the player out of the
## box? `test_chain.gd` section A asserts it and section D drives it.
@export var strike_gap: float = 0.0
## How long it stands at a post before turning around.
@export var dwell_seconds: float = DWELL_SECONDS
## This floor's pair. Null means floor one's, which is what `guard.tscn`
## and [constant HUMAN_TEXTURE] already carry.
## How much room this one's surface takes up, against floor one's guard.
## 1.0 is the shape `guard.tscn` ships; floor one's slime is 2.0.
##
## [b]It widens the HURTBOX and never the body box.[/b] See
## [method fit_hurtbox_to_bulk].
@export var bulk: float = 1.0
@export var monster_texture: Texture2D = null
@export var human_texture: Texture2D = null


## ------------------------------------------------------- A10 run 16
##
## [b]The ranged half, and it is OFF unless a floor asks for it.[/b]
## `volley_px` is 0 on every floor that does not name one, and
## [method has_volley] reads that, so `PlayerInVolleyRange` answers
## FAILURE on floors one, three and four and the branch costs them one
## comparison per decision tick. **The tree is still one tree** -- §1 of
## `CHANGE-BRIEF.md` is [decided] that the behaviour tree is this
## assignment's AI element, and a tree whose SHAPE changed per floor
## would be four trees wearing one name. What differs is which branch a
## floor can reach, which is the same sentence §9.0.16 made about the
## numbers.
##
## [b]Melee outranks the volley, and that is the whole balance.[/b] The
## `engage` Selector asks `in range` first, so a boss that can reach you
## swings instead of shooting; it only shoots at a distance it cannot
## close, and when the volley is on cooldown `FireVolley` FAILS and the
## Selector falls through to `MoveToPlayer`. A boss that stood still and
## fired would be a turret, and this game has one defensive verb.
@export_group("The ranged half")
## What it fires. Null means it does not.
@export var volley_scene: PackedScene = null
## How far away it will fire. **0 means no ranged attack at all**, which
## is every floor but two. Bounded above by [member sight_px]: a boss
## that shot further than it could see would fire at nothing.
@export var volley_px: float = 0.0
@export var volley_speed: float = 150.0
@export var volley_life_s: float = 1.4
@export var volley_damage: int = 1
## Seconds between shots.
@export var volley_cooldown: float = 1.6
## Where the shot leaves, relative to this body's own origin. The x is
## mirrored by `facing` the way `Attack.position` is; the y is not, and
## at 0 it is the middle of a 28 px body -- chest height, which is what
## makes a jump an answer.
@export var volley_muzzle: Vector2 = Vector2(16.0, 0.0)


## ------------------------------------------------------- A10 run 17
##
## [b]The floor half, and it is OFF unless a floor asks for it.[/b]
##
## `pillar_px` is 0 on every floor that does not name one and
## [method has_pillar] reads that, so `PlayerInPillarRange` answers no and
## the branch falls straight through -- the same bargain the volley made
## in run 16, for the same reason: [b]one tree[/b].
##
## [b]Three verbs, three bands, and the bands do not overlap.[/b] The
## blade owns `away <= strike_px`, the bolt owns the band above it up to
## `volley_px`, and this owns the band above THAT up to `pillar_px`. A
## player walking in from the far side of the room meets all three in
## order, and §9.0.19's rule holds in each: every cooldown is longer than
## the time it takes to walk out of the band that uses it, so closing is
## always an answer to being hit from a distance.
##
## [b]A floor may have this and no volley.[/b] Then the lower bound is
## `strike_px`, because the band below is whatever the next verb in is --
## see [method _player_in_pillar_range], which asks rather than assumes.
@export_group("The floor half")
@export var pillar_scene: PackedScene = null
## How far out it will call one up. 0 means this boss cannot.
@export var pillar_px: float = 0.0
@export var pillar_cooldown: float = 2.0
@export var pillar_damage: int = 1

## ------------------------------------------------------- A10 run 18
@export_group("The barrage")
## How many projectiles one shot is worth. 1 is floor two and floor
## three; floor four's bishop throws three.
##
## [b]The same idea as [member strike_chain], deliberately.[/b] A
## commitment of N beats spaced S apart, continued by the clock rather
## than by the tree -- one shape, two verbs, so a reader who has
## understood the double swing has understood the barrage.
@export var volley_burst: int = 1
## Seconds between the shots of one burst.
##
## [b]The bound is the JUMP, and that is floor four's whole answer.[/b]
## Three shots at one height cannot be rolled: the i-frame window is
## 0.200 s and the burst is longer than that whatever the spacing. But
## the player is off the ground for `2 * |JUMP_VELOCITY| / GRAVITY`
## seconds, and the bolts pass underneath. So the floor must satisfy
## `(burst - 1) * spacing + crossing <= the airtime above the bolt`.
## `test_volley.gd` asserts it and drives a real jump against it.
@export var volley_spacing: float = 0.0

var health := MAX_HEALTH
## How many shots this boss has actually put in the room.
##
## [b]It counts projectiles, not decisions.[/b] With `strike_enabled`
## false -- the cost script and the R6 snapshot test both set it -- the
## tree still decides to fire and this does not move, because nothing
## was fired. Which of the two happened is in `bt_status["FireVolley"]`,
## where a reader can tell them apart.
var volleys_fired := 0
## How many pillars this boss has called up. A COUNT OF PILLARS, not of
## decisions -- §9.0.17's survivor was a counter read at the wrong event.
var pillars_cast := 0
## How many strike WINDOWS this boss has opened. A chain of two counts
## twice -- §9.0.17's survivor was a counter read at the wrong event,
## and a counter that counted commitments could not tell a double swing
## from a single one.
var swings_opened := 0
## Read-only outside this file, like `bt_status` and `decisions`. Named
## `is_purified` and not `purified` only because the signal has that name.
var is_purified := false
var facing := 1

## Written by BTNode.run(), read by the tests and the debug view. Cleared at
## the start of every decision, so bt_trace[0] is always the root.
var bt_trace: PackedStringArray = []
var bt_status: Dictionary = {}
var decisions := 0

var _rng := RandomNumberGenerator.new()
var _root: BTNode
var _frames_since_decision := 0
var _dwell_left := 0.0
var _stagger_left := 0.0
## The sight latch. Per-run state: a reload builds a fresh Guard, so it
## cannot leak across a restart.
var _has_player := false
var _strike_left := 0.0
var _cooldown_left := 0.0
var _volley_left := 0.0
var _pillar_left := 0.0
## The two commitments: blows still owed, and the clock until the next.
var _chain_left := 0
var _gap_left := 0.0
var _burst_left := 0
var _spacing_left := 0.0
var _move_dir := 0.0
var _traps: Array[Node] = []
var _player: Node2D = null

@onready var _hurtbox: Area2D = $Hurtbox
@onready var _attack: Area2D = $Attack
@onready var _sprite: Sprite2D = $Sprite2D

## `Attack.position` as `guard.tscn` authors it, before any mirroring. Kept
## because `_face()` writes that property every physics frame and would
## otherwise be reading back its own last answer.
var _attack_offset := Vector2.ZERO


func _ready() -> void:
	_rng.seed = rng_seed
	# Before anything reads it. A floor that asks for a tougher boss is
	# asking for one that starts tougher, not one that heals into it.
	health = max_health
	if monster_texture != null:
		_sprite.texture = monster_texture
	fit_sprite_to_texture()
	facing = signi(start_facing) if start_facing != 0 else 1
	_root = _build_tree()
	_attack.monitoring = false
	_attack.body_entered.connect(_on_attack_body_entered)
	# Sets `_attack_offset` as its last act, so there is no second place
	# that decides where the box lives.
	fit_attack_to_reach()
	fit_hurtbox_to_bulk()
	_face()
	_find_world()


## Size the strike box from `strike_px`, so the distance the tree decides
## at and the distance the box connects at are one number.
##
## Floor one's shipped geometry is the ratio: the `Attack` node sits at
## x +10 with a 14 px box, so it reaches +17 against a `STRIKE_PX` of 16.
## Both are kept proportional, which means floor one rebuilds its own
## scene values exactly and a longer-reaching boss gets a box that
## actually arrives where its decision says it will.
##
## **The shape is duplicated first.** A `SubResource` in a `PackedScene`
## is shared by every instance of that scene, so resizing it in place
## would resize it on every guard in the run -- including the one a test
## built two lines earlier.
## [b]Public, and it has to be.[/b] A floor re-tunes its boss after
## `_ready` has already run, so this is called twice on floors two to
## four. It reads nothing it wrote, so calling it any number of times
## lands in the same place.
##
## [b]It owns `_attack_offset`.[/b] `_face()` mirrors the box every
## physics frame from that cached offset, so a version of this that moved
## the box and left the cache alone would have the next frame put it
## straight back -- ISOLDE's 28 px reach would have lasted one frame and
## the suite would have shown her striking at 16.
func fit_attack_to_reach() -> void:
	var shape := _attack.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if shape == null or shape.shape == null:
		return
	var box := (shape.shape as RectangleShape2D).duplicate() as RectangleShape2D
	var k: float = strike_px / STRIKE_PX
	box.size = Vector2(ATTACK_W * k, box.size.y)
	shape.shape = box
	_attack.position = Vector2(ATTACK_X * k, _attack.position.y)
	_attack_offset = _attack.position


## Widen what the player can cut, to match a monster drawn wider.
##
## [b]The body box is deliberately left alone.[/b] A slime twice as wide
## still pushes through the world exactly as a guard does -- same floor,
## same walls, same ledges, same 10 px of standing room -- because every
## number `audit_jump_reach.gd` measured and every ledge
## `FloorSpec.blocking_ledges()` judges was measured against that box.
## Growing it would quietly re-ask whether four floors are still
## crossable. What grows is the SURFACE: hitting the edge of the blob
## counts, which is the only thing "it is bigger" has to mean to a player.
##
## [b]The shape is duplicated first, and here that matters twice over.[/b]
## §9.0.16 learned it for `Attack`, where a shared `SubResource` would
## have resized every guard in the run. `guard.tscn` goes one worse:
## `CollisionShape2D` and `Hurtbox/CollisionShape2D` point at the SAME
## `RectangleShape2D_body`, so resizing it in place would widen the
## physics body as well -- the exact thing the paragraph above says must
## not happen, arrived at by accident.
##
## Public and idempotent, for [method fit_attack_to_reach]'s reason: a
## floor re-dresses its boss after `_ready` has already run.
## Put the drawn figure's feet on the body box's floor, whatever size the
## picture is.
##
## [b]`guard.tscn` centres `Sprite2D` and sets no offset[/b], so a texture
## 28 rows tall lands with its bottom row exactly on the bottom of the
## 10 x 28 body box -- by arithmetic, not by decision. That arithmetic is
## why every monster in this game has been 28 rows tall and therefore
## exactly as tall as the player, and why floor two's "very large robot"
## was first drawn two pixels wider than floor one's slime: height was
## not free, it was simply never aimed.
##
## It is aimed here. The bottom row stays on the floor for any height, and
## the `HealthPips` row rises with the picture so a taller boss does not
## wear its own health bar. [b]The body box does not move[/b] -- §9.0.18's
## rule, which `bulk` obeys from the other side: a boss may be drawn
## larger and may be harder to miss, and still walks the floor every
## number in `audit_jump_reach.gd` was measured against.
func fit_sprite_to_texture() -> void:
	if _sprite == null:
		return
	var tex := _sprite.texture
	var tall: float = float(tex.get_height()) if tex != null else BODY_H
	var lift: float = (BODY_H - tall) * 0.5
	_sprite.offset = Vector2(_sprite.offset.x, lift)
	# **The row moves by the whole growth, not by half of it.** `offset`
	# is half the difference because a centred sprite grows in both
	# directions; its TOP edge moves by the whole of it, and the health
	# row is placed against the top edge. Half left the row one pixel
	# inside a 44-row robot, which is the kind of wrong that looks right
	# until somebody renders it.
	var pips := get_node_or_null(^"HealthPips") as Node2D
	if pips != null:
		pips.position = Vector2(pips.position.x, minf(BODY_H - tall, 0.0))


func fit_hurtbox_to_bulk() -> void:
	var shape := _hurtbox.get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if shape == null or shape.shape == null:
		return
	var box := (shape.shape as RectangleShape2D).duplicate() as RectangleShape2D
	box.size = Vector2(HURT_W * bulk, box.size.y)
	shape.shape = box


## The tree, in the shape CHANGE-BRIEF.md §5 draws.
##
## Read it top to bottom: the root Selector asks `survive` first, and only
## asks `fight` if `survive` FAILED. That order is the guard's priority and
## there is nothing else in this file that encodes it.
func _build_tree() -> BTNode:
	return BTSelector.new(&"root", [
		BTSequence.new(&"survive", [
			BTCondition.new(&"ArmedTrapAhead", _armed_trap_ahead),
			BTAction.new(&"KeepClear", _keep_clear),
		]),
		# **Between `survive` and `fight`, and the order is the point.**
		# A struck guard reels — but a struck guard standing on a trap
		# that is about to fire still steps off first, because `survive`
		# is above this. That is the same sentence `bt_selector.gd` makes
		# about child order, now with four branches instead of three.
		BTSequence.new(&"reel", [
			BTCondition.new(&"Staggered", _staggered),
			BTAction.new(&"Reel", _reel),
		]),
		BTSequence.new(&"fight", [
			BTCondition.new(&"PlayerInSight", _player_in_sight),
			BTSelector.new(&"engage", [
				BTSequence.new(&"in range", [
					BTCondition.new(&"PlayerInStrikeRange", _player_in_strike_range),
					BTAction.new(&"Strike", _strike),
				]),
				# **Below melee and above closing.** A boss that can
				# reach you swings; one that cannot, and has something
				# to shoot with, shoots; one whose shot is on cooldown
				# walks. Floors with no volley fail the condition and
				# fall straight through to `MoveToPlayer`, which is
				# exactly the tree they had before this branch existed.
				BTSequence.new(&"volley", [
					BTCondition.new(&"PlayerInVolleyRange", _player_in_volley_range),
					BTAction.new(&"FireVolley", _fire_volley),
				]),
				# **Furthest out, so it is the first thing a floor-three
				# player meets.** It is below the volley because the
				# bands do not overlap and reading top to bottom should
				# read near to far; the ORDER is not what keeps them
				# apart, the bounds are. §9.0.19 proved that by swapping
				# two of them and watching nothing change.
				BTSequence.new(&"pillar", [
					BTCondition.new(&"PlayerInPillarRange", _player_in_pillar_range),
					BTAction.new(&"CastPillar", _cast_pillar),
				]),
				BTAction.new(&"MoveToPlayer", _move_to_player),
			]),
		]),
		BTAction.new(&"Patrol", _patrol),
	])


## Find the player and the traps BY TYPE, from the scene this guard is in.
##
## Not by group: neither `player.tscn` nor `spike_trap.tscn` is in one, and
## adding a group to them would be editing scenes this assignment's
## boundaries leave alone. Not by `NodePath` either: a scenario scene with
## one trap and a guard has a different shape from the room, and the same
## guard scene has to work in both.
## The top node of whatever scene this guard is in.
##
## [b]Not `get_tree().current_scene`.[/b] That is null for a scene a test
## instantiated itself and parented to `root`, which is how every test in
## this repository builds its world — so the first version of `_find_world`
## found no player and no traps, and the guard ran a tree whose every
## condition answered FAILURE. In the editor it worked perfectly. Eleven
## checks failed for one reason and none of the messages said so.
func _scene_root() -> Node:
	var node: Node = self
	while node.get_parent() != null and node.get_parent() != get_tree().root:
		node = node.get_parent()
	return node


func _find_world() -> void:
	_traps.clear()
	_player = null
	for node in _all_descendants(_scene_root()):
		if node is SpikeTrap:
			_traps.append(node)
		elif node is Player and _player == null:
			_player = node
	for trap in _traps:
		if not trap.fired.is_connected(_on_trap_fired):
			trap.fired.connect(_on_trap_fired.bind(trap))
	_connect_player_hitbox()


func _all_descendants(root: Node) -> Array[Node]:
	var out: Array[Node] = []
	if root == null:
		return out
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		out.append(node)
		for child in node.get_children():
			stack.append(child)
	return out


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	_strike_left = maxf(_strike_left - delta, 0.0)
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_dwell_left = maxf(_dwell_left - delta, 0.0)
	_stagger_left = maxf(_stagger_left - delta, 0.0)
	_volley_left = maxf(_volley_left - delta, 0.0)
	_pillar_left = maxf(_pillar_left - delta, 0.0)
	_gap_left = maxf(_gap_left - delta, 0.0)
	_spacing_left = maxf(_spacing_left - delta, 0.0)
	# **Both commitments are finished HERE and not in the tree.** A
	# chain the tree had to come back for would stop the moment the
	# player left reach, which is a combo you can walk out of halfway.
	_advance_chain()
	_advance_burst()

	if health > 0:
		_frames_since_decision += 1
		if _frames_since_decision >= DECISION_FRAMES:
			_decide()
	else:
		_move_dir = 0.0

	velocity.x = _move_dir * move_speed
	_face()
	_attack.monitoring = strike_enabled and _strike_left > 0.0
	move_and_slide()


## Point the strike box and the sprite the way `facing` says.
##
## [b]Both of these were missing and the suite could not see it.[/b]
## `guard.tscn` gives `Attack` a fixed `position` of (10, -2) -- east,
## always -- and every strike assertion in `test_guard_bt.gd` pinned
## `guard.facing = 1` before it looked. So twenty-nine checks agreed about a
## window that had never once been opened by a guard facing west, where it
## covered empty floor behind the player and did nothing.
##
## It was found by reading `guard_debug.gd`, which draws that box at
## `attack.position * Vector2(signf(facing), 1)`. The overlay was mirrored
## and the Area2D was not, so the debug view the assignment requires was
## drawing a hitbox that did not exist -- and the film's Show segment runs
## with it on. Section G of the suite is the assertion that was missing; it
## fails on the version of this file without `_face()`.
##
## The sprite is the same defect wearing presentation clothes:
## `tools/make_guard_sprite.py` puts the single red eye at x = 11 and
## comments it "facing right", and nothing ever flipped it. A guard whose eye
## points east while it walks west is the HUMAN row "does it read as a
## guard" failing in 4K.
##
## [b]Not a separate presentation node.[/b] The player's facing lives in
## `player_anim.gd` because TWO AnimationPlayers would otherwise write
## `Rig.scale.x`; the guard has no clips and no second writer, so a node for
## one boolean would be ceremony rather than the partition that rule is for.
func _face() -> void:
	_attack.position = Vector2(absf(_attack_offset.x) * signf(float(facing)),
		_attack_offset.y)
	_sprite.flip_h = facing < 0


## One decision. R7: the trace is cleared here, so its first entry is the
## root on every single tick, and nothing survives between ticks except the
## guard's own timers.
func _decide() -> void:
	_frames_since_decision = 0
	bt_trace.clear()
	bt_status.clear()
	_root.run(self)
	decisions += 1


# ---------------------------------------------------------------- conditions
# Each of these READS. If one of them ever writes, R6's snapshot test fails
# and exercise E2's check fails with a message saying so.

func _armed_trap_ahead(_ctx) -> bool:
	for trap in _traps:
		var dx: float = trap.global_position.x - global_position.x
		if dx * float(facing) < -TRAP_BEHIND_SLACK:
			continue
		if absf(dx) > TRAP_LOOKAHEAD_PX:
			continue
		if trap.state == SpikeTrap.State.WARNING or trap.state == SpikeTrap.State.FIRING:
			return true
	return false


func _staggered(_ctx) -> bool:
	return _stagger_left > 0.0


## Which radius is live right now: `SIGHT_PX` while the guard has not got
## the player, `SIGHT_RELEASE_PX` while it has.
##
## [b]Public because the overlay has to tell the truth.[/b] `guard_debug.gd`
## draws the sight radius, and a debug overlay that drew one circle while
## the tree used two would be the Assignment 9 failure again: the film
## points at that overlay while claiming what the tree decided. It is also
## the read-only state the option table asks for, next to `bt_trace`.
func sight_limit_px() -> float:
	return (sight_px + SIGHT_BAND) if _has_player else sight_px


## Does the guard have the player? [b]A latch, and the hysteresis lives in
## it.[/b]
##
## [b]It is only updated when this condition is actually evaluated.[/b] The
## root Selector stops at the first branch that does not FAIL, so on a tick
## where `survive` or `reel` wins, `fight` is never reached and this never
## runs: a guard stepping off a trap keeps whatever it last knew. That is
## the behaviour worth having — it did not get a chance to look — and it is
## written down because the alternative, polling sight every tick whether
## the tree asked or not, would be a second decision clock running beside
## the one `CHANGE-BRIEF.md` §4.4 specifies.
func _player_in_sight(_ctx) -> bool:
	if _player == null or _player.health <= 0:
		_has_player = false
		return false
	# The threshold DEPENDS on the current answer. Outside the band both
	# values agree, so everything `test_guard_bt.gd` section B asserted at
	# 71 px and 73 px from a cold start still holds.
	var reach := sight_limit_px()
	if global_position.distance_to(_player.global_position) > reach:
		_has_player = false
		return false
	# Revision 9.0.1: a facing cone, not a raycast. This room has no interior
	# geometry, so a raycast could never be blocked and its test would pass
	# for a reason unrelated to what it claims to check.
	#
	# **The cone has no hysteresis and does not need one here.** The only
	# way to cross it is to pass through the guard's own x, and the guard
	# turns to face the player the moment it has them (`_move_to_player`
	# writes `facing`), so the two sides are not a boundary anything hovers
	# on. `audit_sight_boundary.gd` measures the DISTANCE boundary only and
	# says so.
	if (_player.global_position.x - global_position.x) * float(facing) < 0.0:
		_has_player = false
		return false
	_has_player = true
	return true


func _player_in_strike_range(_ctx) -> bool:
	if _player == null or _player.health <= 0:
		return false
	return global_position.distance_to(_player.global_position) <= strike_px


## Does this boss have a ranged attack at all?
##
## [b]Public, and the floor builder is not the one who decides.[/b] A
## floor sets `volley_scene` and `volley_px`; this is the one place that
## says what the pair of them MEANS, so a test and the tree cannot
## disagree about whether a boss is armed.
func has_volley() -> bool:
	return volley_scene != null and volley_px > 0.0


func _player_in_volley_range(_ctx) -> bool:
	if not has_volley():
		return false
	if _player == null or _player.health <= 0:
		return false
	# It fires straight ahead, so a player behind is not a target even
	# though `_player_in_sight` has already said the same thing. The
	# condition is true on its own terms, because a condition that leans
	# on its neighbour breaks the moment the tree is reordered.
	if (_player.global_position.x - global_position.x) * float(facing) <= 0.0:
		return false
	# **The band the BLADE cannot reach, and nothing nearer.**
	#
	# The Selector above already asks `in range` first, so a boss standing
	# over you swings. That is not enough on its own: `_strike` FAILS
	# while its cooldown runs, and without the lower bound here the next
	# branch down would fire a wave point-blank into a player who is
	# already inside the blade -- spawned at the muzzle, 20 px away, with
	# none of the travel time that makes a wave something you can answer.
	# Each verb owns a distance, and this is the half of that sentence the
	# tree's own order does not say.
	var away := global_position.distance_to(_player.global_position)
	return away > strike_px and away <= volley_px


## Does this boss have the floor spell at all?
##
## [method has_volley]'s sentence, for the second pair of fields: the
## floor sets a scene and a range, and this is the one place that says
## what the pair of them MEANS.
func has_pillar() -> bool:
	return pillar_scene != null and pillar_px > 0.0


func _player_in_pillar_range(_ctx) -> bool:
	if not has_pillar():
		return false
	if _player == null or _player.health <= 0:
		return false
	if (_player.global_position.x - global_position.x) * float(facing) <= 0.0:
		return false
	# **The band above whatever the next verb in is.** A boss with a bolt
	# hands the near edge to the bolt; a boss with only a blade hands it
	# to the blade. Asked rather than assumed, so a floor that names a
	# pillar and no bolt is a floor that works instead of a floor with a
	# hole between 16 px and wherever somebody remembered to type.
	var near: float = volley_px if has_volley() else strike_px
	var away := global_position.distance_to(_player.global_position)
	return away > near and away <= pillar_px


# ------------------------------------------------------------------- actions

## Stand still -- unless standing still is the problem.
##
## [b]This was `HoldPosition` and it was wrong.[/b] The trap cycles: 0.40 s
## warning, 0.18 s firing, 0.22 s retracting, 0.60 s cooldown. During the
## cooldown nothing is live, so the guard advances; 0.60 s at 56 px/s is
## 33 px, which is enough to put it on the plate before the trap re-arms.
## Then the trap warns, this branch wins, and the guard holds **on the
## spikes** and is hit by the thing the branch exists to avoid.
##
## `teach/solution`'s own E3 check found it: the exercise is about priority
## order, the order was right, and the agent still ended on 1 health.
##
## So: step off, then stand. The step is away from the hazard, one frame of
## movement per decision tick, and the clear width is read from the trap's
## OWN collision shape rather than copied into a constant here -- three
## copies of one number is this repository's recurring fault.
func _keep_clear(_ctx) -> BTNode.Status:
	for trap in _traps:
		if trap.state != SpikeTrap.State.WARNING \
				and trap.state != SpikeTrap.State.FIRING:
			continue
		var dx: float = global_position.x - trap.global_position.x
		if absf(dx) <= _lethal_half_width(trap) + 2.0:
			_move_dir = signf(dx) if not is_zero_approx(dx) else -float(facing)
			return BTNode.Status.RUNNING
	_move_dir = 0.0
	return BTNode.Status.RUNNING


## Half the width of a trap's own hurt cell, read from its shape.
func _lethal_half_width(trap: Node) -> float:
	var shape: CollisionShape2D = trap.get_node_or_null(
		^"HurtArea/CollisionShape2D")
	if shape == null or shape.shape == null:
		return 8.0
	return (shape.shape as RectangleShape2D).size.x * 0.5


## Give ground, away from whatever just hit it. There is no attacker on
## the context object — the tree has never known who dealt damage and does
## not need to — so it backs off the way it is facing, which is where the
## blow came from whenever the player landed it.
func _reel(_ctx) -> BTNode.Status:
	_move_dir = -float(facing) * STAGGER_PUSH
	return BTNode.Status.RUNNING


func _strike(_ctx) -> BTNode.Status:
	_move_dir = 0.0
	if _strike_left > 0.0 or _chain_left > 0:
		return BTNode.Status.RUNNING
	if _cooldown_left > 0.0:
		# Not yet. FAILURE, so the Selector above falls through to
		# MoveToPlayer and the guard closes instead of standing still.
		return BTNode.Status.FAILURE
	# `strike_chain` 1 is every boss before floor four and this is then
	# exactly the two lines it used to be: open a window, start the
	# cooldown. `maxi` because a floor that writes 0 means one blow,
	# not none.
	_chain_left = maxi(strike_chain, 1)
	_open_strike_window()
	return BTNode.Status.RUNNING


## One blow: the window opens, and whatever comes next starts counting.
##
## The cooldown begins on the LAST blow of a chain, not the first, so
## `strike_cooldown` means the same thing on a boss that swings twice as
## on one that swings once -- the gap between flurries, not a number a
## chain quietly eats into.
func _open_strike_window() -> void:
	_strike_left = STRIKE_ACTIVE
	swings_opened += 1
	_chain_left -= 1
	if _chain_left > 0:
		_gap_left = maxf(strike_gap, STRIKE_ACTIVE)
	else:
		_cooldown_left = strike_cooldown


func _advance_chain() -> void:
	if _chain_left <= 0:
		return
	# **Being hit breaks the chain, and that is the reward for hitting
	# it.** A combo that finishes through a stagger would make the
	# player's own swing worth nothing on the one floor where trading
	# blows is the question. Dying breaks it too, for the obvious
	# reason: `_purify()` has already closed the box.
	if health <= 0 or _stagger_left > 0.0:
		_chain_left = 0
		_gap_left = 0.0
		# **And the cooldown starts HERE.** It normally starts on the last
		# blow, so a chain that is cut short had never set it — and the
		# boss, free of both the chain and the wait, simply swung again at
		# the next decision tick, 0.100 s later. Hitting it between blows
		# bought the player six frames and a worse rhythm than not hitting
		# it at all. A broken commitment is a finished one.
		_cooldown_left = strike_cooldown
		return
	if _gap_left > 0.0 or _strike_left > 0.0:
		return
	_open_strike_window()


## Fire, or FAIL so the Selector below closes the distance instead.
##
## The same shape as [method _strike], and for the same reason: a boss
## that returned RUNNING on cooldown would stand in the open doing
## nothing for `volley_cooldown` seconds.
func _fire_volley(_ctx) -> BTNode.Status:
	_move_dir = 0.0
	if _volley_left > 0.0 or _burst_left > 0:
		return BTNode.Status.FAILURE
	# `_burst_left` is what holds the branch shut while the barrage is in
	# the air; the cooldown starts on the LAST shot, the same place the
	# chain's does. Starting it here instead would make `volley_cooldown`
	# the period between barrage STARTS, so a floor that fired one more
	# shot would silently shorten the rest -- and the two commitments
	# would mean two different things while reading as one idea.
	_burst_left = maxi(volley_burst, 1)
	# `strike_enabled` is the cost script's and R6's switch, and it means
	# "decide, but do not touch anything outside yourself". It covers both
	# attacks, because a ranged attack is the one that reaches furthest
	# outside and would be the odd exemption.
	_release_one_shot()
	return BTNode.Status.RUNNING


## One projectile of a burst, and the clock to the next.
func _release_one_shot() -> void:
	_burst_left -= 1
	if _burst_left > 0:
		_spacing_left = maxf(volley_spacing, 0.0)
	else:
		_volley_left = volley_cooldown
	if strike_enabled:
		_spawn_volley()


func _advance_burst() -> void:
	if _burst_left <= 0:
		return
	# A burst outlives a stagger, unlike a chain. The shots have left
	# the crozier's head as far as the fiction goes -- three verses
	# already spoken -- and more usefully: a ranged attack the player
	# can cancel by hitting the caster is a ranged attack that never
	# happens, because being in range to hit is being past the bolts.
	if health <= 0:
		_burst_left = 0
		_volley_left = volley_cooldown
		return
	if _spacing_left > 0.0:
		return
	_release_one_shot()


## Put a wave in the ROOM, not under the guard.
##
## [b]Parented to `get_parent()`.[/b] A projectile that is a child of the
## thing that fired it inherits that thing's transform, so a boss that
## turns would drag its own shot around behind it. `player.gd::_fire_bolt`
## learned this first and the comment is there too.
##
## [b]Configured before `add_child`.[/b] `_ready` runs on the frame a node
## enters the tree and `enemy_bolt.gd` reads `life_s` and `direction` in it,
## so a version that set them afterwards would fire one wave with the
## defaults every time.
func _spawn_volley() -> void:
	var host := get_parent()
	if volley_scene == null or host == null:
		return
	var wave := volley_scene.instantiate()
	wave.set("speed", volley_speed)
	wave.set("life_s", volley_life_s)
	wave.set("damage", volley_damage)
	wave.set("direction", facing)
	host.add_child(wave)
	(wave as Node2D).global_position = global_position + Vector2(
		absf(volley_muzzle.x) * signf(float(facing)), volley_muzzle.y)
	volleys_fired += 1


## Call a column of fire up under the player, then nothing for
## `pillar_cooldown` seconds.
##
## [method _fire_volley]'s shape, including the FAILURE on cooldown that
## lets the Selector fall through to closing -- a boss that stood still
## waiting for its own clock would be a boss you could walk away from.
func _cast_pillar(_ctx) -> BTNode.Status:
	_move_dir = 0.0
	if _pillar_left > 0.0:
		return BTNode.Status.FAILURE
	_pillar_left = pillar_cooldown
	if strike_enabled:
		_spawn_pillar()
	return BTNode.Status.RUNNING


## Put it on the floor under the player, in the ROOM.
##
## [b]The floor is derived, not 200.[/b] This guard is standing on it and
## its body box is [constant BODY_H] tall, so the surface is half a body
## below its own origin. A literal would have been right on every floor
## this game has and wrong on the first one that is not flat.
func _spawn_pillar() -> void:
	var host := get_parent()
	if pillar_scene == null or host == null or _player == null:
		return
	var fire := pillar_scene.instantiate()
	fire.set("damage", pillar_damage)
	host.add_child(fire)
	(fire as Node2D).global_position = Vector2(
		_player.global_position.x, global_position.y + BODY_H * 0.5)
	pillars_cast += 1


func _move_to_player(_ctx) -> BTNode.Status:
	if _player == null:
		return BTNode.Status.FAILURE
	var dx: float = _player.global_position.x - global_position.x
	if absf(dx) <= strike_px:
		_move_dir = 0.0
		return BTNode.Status.SUCCESS
	facing = signi(int(signf(dx))) if not is_zero_approx(dx) else facing
	_move_dir = float(facing)
	return BTNode.Status.RUNNING


func _patrol(_ctx) -> BTNode.Status:
	if _dwell_left > 0.0:
		_move_dir = 0.0
		return BTNode.Status.RUNNING
	var target: float = post_east if facing > 0 else post_west
	var to_target: float = target - global_position.x
	if absf(to_target) <= POST_EPS:
		facing = -facing
		_dwell_left = dwell_seconds + _rng.randf_range(-DWELL_JITTER, DWELL_JITTER)
		_move_dir = 0.0
		return BTNode.Status.RUNNING
	# Walk TOWARD the post, not in the direction we happen to face.
	#
	# The first version was `_move_dir = float(facing)`, which is identical
	# inside the patrol and wrong everywhere else: a guard placed east of
	# POST_EAST while facing east walks east forever, away from a post it
	# will never reach. test_guard_bt.gd found it — section E put the guard
	# at x = 300 to be hit by the sword and it had left the room's middle
	# before the swing landed.
	_move_dir = signf(to_target)
	facing = int(_move_dir)
	return BTNode.Status.RUNNING


# -------------------------------------------------------------------- damage

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	_stagger_left = STAGGER_SECONDS
	damaged.emit()
	if health == 0:
		_move_dir = 0.0
		velocity.x = 0.0
		_attack.monitoring = false
		died.emit()
		if is_boss:
			_purify()
		else:
			_fall()


## What the last hit actually did, as opposed to what it subtracted.
##
## Three things happen and none of them is a death animation:
##
## 1. The texture becomes the person. See [constant HUMAN_TEXTURE].
## 2. He turns to face whoever is standing there. He has been down here
##    aware for a long time (§6 of the design document) and the first thing
##    a person does on coming back is look at you. It is one assignment to
##    `facing` and it is the cheapest characterisation in the project.
## 3. The hurtbox stops monitoring. You cannot hit him any more. The design
##    document does not say this anywhere -- it is the obvious consequence
##    of there no longer being a monster, and leaving it out would let a
##    player keep swinging at a man and have the game respond.
##
## [b]It does not drop the key.[/b] `key_drop.gd` does, from outside, the
## same way `combat_feedback.gd` reacts to [signal damaged] from outside.
## An enemy that knows what item it carries is an enemy that cannot be
## reused on floor two with a different one.
func _purify() -> void:
	if is_purified:
		return
	is_purified = true
	_sprite.texture = human_texture if human_texture != null else HUMAN_TEXTURE
	# The person is 28 rows again, so the aim has to come back with them.
	fit_sprite_to_texture()
	_hurtbox.monitoring = false
	if _player != null:
		var dx: float = _player.global_position.x - global_position.x
		if not is_zero_approx(dx):
			facing = int(signf(dx))
	_face()
	purified.emit()


## What happens to something that was never a person.
##
## [b]No fade and no death clip, and that is a decision.[/b] The hit stop
## freezes the tree for four physics frames on a landed blow
## (`combat_feedback.gd`) and `HitBurstSpawner` throws a burst at the same
## moment, so the frame a minion vanishes on is already the loudest frame
## in the exchange. A quarter-second fade on top of that is a second
## animation playing over the first. If it reads badly in play, this is
## the one function to change.
##
## `queue_free` is deferred, which is why it is safe to call from inside a
## damage signal: the body is still in the tree for the rest of this
## physics step and the engine does not complain about state changing
## while queries are flushing.
func _fall() -> void:
	_hurtbox.monitoring = false
	fell.emit()
	queue_free()


## R5, first source. The trap's HurtArea masks layer 2 only, so it cannot
## reach the guard — and widening that mask is one number CLAUDE.md forbids.
## So the guard asks ITS OWN area whether it is standing in the hurt cell at
## the moment that trap says it fired. Same outcome, and the damage rule
## lives with the thing being damaged.
func _on_trap_fired(trap: Node) -> void:
	if health <= 0:
		return
	var cell: Area2D = trap.get_node_or_null(^"HurtArea")
	if cell != null and _hurtbox.overlaps_area(cell):
		take_damage(1)


## R5, second source: the swing Assignment 7 measured, finally hitting
## something.
##
## [b]It arrives as `body_entered`, and that is forced.[/b] The first version
## put a mask for layer 6 `PlayerAttack` on the guard's own `Hurtbox` and
## waited for `area_entered`. It can never fire: `player.tscn`'s `Hitbox`
## carries `monitorable = false`, so no area in this game can see it. The
## hitbox is a one-way instrument — it detects and is not detected — and
## changing that is a line in the player's scene, which the boundaries
## forbid and which nothing here needs.
##
## So the detection runs the way the hitbox was built to run: `Hitbox` masks
## layer 3 `Enemy`, the guard's BODY is on layer 3, and the guard subscribes
## to the hitbox's own `body_entered`. Subscribing to another node's signal
## is a read — the same thing `trap_warning_driver.gd` does to the trap — and
## no player file changes.
func _connect_player_hitbox() -> void:
	if _player == null:
		return
	var hitbox: Area2D = _player.get_node_or_null(^"Hitbox")
	if hitbox == null:
		return
	if not hitbox.body_entered.is_connected(_on_player_hitbox_body_entered):
		hitbox.body_entered.connect(_on_player_hitbox_body_entered)


func _on_player_hitbox_body_entered(body: Node2D) -> void:
	if health <= 0 or body != self:
		return
	take_damage(1)


## R6's one exception, named in revision 9.0.2: the player's own public
## damage method, the same call spike_trap.gd makes.
func _on_attack_body_entered(body: Node2D) -> void:
	if health <= 0 or not strike_enabled:
		return
	if body.has_method("take_damage"):
		body.take_damage(1)
