class_name HealthPips
extends Node2D

## The guard's health, above its head, in pips.
##
## [b]Why this exists.[/b] The author played the three-screen floor on
## 2026-11-29 and said they could not see the guard's health. They were
## right, and not because it was hard to read: **this game had never drawn
## it anywhere.** `Guard.MAX_HEALTH` has been 3 since Assignment 9 and
## `guard.health` has been public the whole time, read by six test
## sections and by nothing the player can see. The only way to learn that a
## blow had landed was to keep swinging until the guard fell over — the
## same sentence `effects/combat_feedback.gd`'s header had to write about
## hit feedback, one layer up.
##
## [b]Pips, not a bar.[/b] Max health is 3. A continuous bar would turn
## three discrete states into a length the player has to estimate, and
## would read as "a bit hurt" when the truth is "one of three gone". The
## trap deals 1, the sword deals 1; everything in this game is counted in
## whole hits, so the display counts in whole hits too.
##
## [b]It reads `health` and writes nothing.[/b] Same rule as
## `guard_debug.gd` and `player_anim.gd`. Delete this node and the guard
## behaves identically — `test_guard_bt.gd` instantiates `guard.tscn`
## whether or not it is here.
##
## [b]It does not mirror.[/b] `guard.gd` writes `Sprite2D.flip_h`, not a
## scale on the guard node, so nothing under the guard is mirrored for it
## and the pips sit over the same spot facing either way. That is lucky
## rather than designed, so it is written down: if the guard ever flips by
## scaling, this node needs `scale.x = 1.0 / parent.scale.x` or the pips
## will mirror with it.

## One pip per point of `Guard.MAX_HEALTH`. Three 4 px pips with 1 px
## between them is 14 px, and the 1 px frame makes 16 -- exactly the width
## of the guard sprite it sits over, so the row reads as part of the
## character rather than as a label floating near it.
const PIP_W := 4.0
const PIP_H := 3.0
const PIP_GAP := 1.0
## Above the head. The guard sprite is 16 x 28 centred, so its top edge is
## y -14; this clears it by 6 px.
const PIP_Y := -20.0
## The border drawn around the whole row, in px.
const FRAME_PAD := 1.0

const FULL := Color(0.84, 0.31, 0.27)
const EMPTY := Color(0.13, 0.14, 0.18)
const FRAME := Color(0.05, 0.05, 0.07, 0.75)
const FLASH := Color(1.0, 0.97, 0.92)

## How long the row stays lit after the count changes. 0.1 s, the same
## length as `combat_feedback.gd`'s tint and as the player's own hitbox
## window, so the three agree about how long "just now" is.
const FLASH_SECONDS := 0.1

var _guard: Guard = null
var _last_health := -1
var _flash_left := 0.0


func _ready() -> void:
	_guard = get_parent() as Guard
	if _guard == null:
		set_process(false)
		return
	_last_health = _guard.health
	# Above the sprite but below `guard_debug.gd`'s overlay, which is 100.
	z_index = 10


func _process(delta: float) -> void:
	if _guard == null:
		return
	if _guard.health != _last_health:
		_last_health = _guard.health
		_flash_left = FLASH_SECONDS
		queue_redraw()
	elif _flash_left > 0.0:
		_flash_left = maxf(_flash_left - delta, 0.0)
		if _flash_left == 0.0:
			queue_redraw()


## How many pips there are. Derived, never typed: if `Guard.MAX_HEALTH`
## ever changes, a display that disagreed with it would be worse than no
## display at all.
## **A10 run 14: the default is the class, the argument is the floor.**
## Each floor's boss now carries its own `max_health`, and a row derived
## from the constant would draw three pips over a four-health boss --
## which is this function's own failure mode, one level up. `_draw` passes
## the guard it is standing on; every other caller gets floor one.
static func pip_count(max_health := Guard.MAX_HEALTH) -> int:
	return max_health


## Where pip [param i] is, in this node's own space.
##
## [b]Extracted from `_draw` on purpose.[/b] `guard_debug.gd` learnt this
## the hard way at A9: two geometry decisions lived inside `_draw`, both
## were drawn on the wrong side of a west-facing guard, and nothing could
## assert either because nothing could reach them. A headless run cannot
## see this node draw. It can read this.
static func pip_rect(i: int, max_health := Guard.MAX_HEALTH) -> Rect2:
	var count := pip_count(max_health)
	var row_w := float(count) * PIP_W + float(count - 1) * PIP_GAP
	return Rect2(-row_w * 0.5 + float(i) * (PIP_W + PIP_GAP), PIP_Y,
		PIP_W, PIP_H)


## The frame behind the whole row.
static func row_rect(max_health := Guard.MAX_HEALTH) -> Rect2:
	return pip_rect(0, max_health) \
		.merge(pip_rect(pip_count(max_health) - 1, max_health)) \
		.grow(FRAME_PAD)


func _draw() -> void:
	if _guard == null or _guard.health <= 0:
		# A dead guard has no health to show. The end card says the rest.
		return
	var cap := _guard.max_health
	var border := row_rect(cap)
	draw_rect(border, FRAME, true)
	if _guard.is_boss:
		draw_rect(Rect2(border.position, Vector2(border.size.x, 1)), Color("c58954"))
		for x in [border.position.x - 2, border.end.x]:
			draw_rect(Rect2(x, border.position.y + 1, 2, 3), Color("f6c67b"))
	var lit := _flash_left > 0.0
	for i in range(pip_count(cap)):
		var colour := EMPTY
		if i < _guard.health:
			colour = FLASH if lit else FULL
		var cell := pip_rect(i, cap)
		draw_rect(cell, colour, true)
		if i < _guard.health and not lit:
			draw_rect(Rect2(cell.position, Vector2(PIP_W, 1)), Color("ffa078"))
