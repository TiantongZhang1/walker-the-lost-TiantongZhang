class_name FirePillar
extends Node2D

## Floor three's boss calls these up: a column of fire out of the ground,
## under wherever the player was standing.
##
## [b]It is the first attack in this game that does not come from the
## attacker.[/b] A blade reaches, a bolt flies, and both start where the
## enemy is; this one starts where YOU are, so backing away from the boss
## is not an answer to it. That is the whole reason it exists -- §9.0.19
## gave floor two a boss you answer by walking at it, and a boss with only
## that has a single correct line through every fight.
##
## [b]The answer is to move, and that is three different answers in three
## attacks.[/b] The numbers are chosen to make each one false for this:
##
## * [b]Jumping does not work.[/b] The column is [constant HEIGHT] 48 px
##   tall and `audit_jump_reach.gd` measured the apex at 39, so a player
##   at the top of a jump is still inside it. §9.0.15's number, used as a
##   bound instead of as a budget for once.
## * [b]Rolling once it has lit does not work[/b] -- and the reason is
##   not the one this comment claimed in its first draft, which said the
##   burn outlasts the roll's 0.200 s of i-frames. `test_pillar.gd`
##   section E drove it and the real mechanism is at the other end:
##   `IFRAME_FROM` is 0.050 s into the roll, and at `ROLL_SPEED` 168
##   that is [b]8.4 px of travel before the player stops being solid[/b],
##   against the 15 px that separates their edge from this column's. A
##   roll begun on the frame the fire lights is caught standing in it.
##   Rolling DURING the warning works, because that is moving.
## * [b]Walking does.[/b] [constant WARN_SECONDS] 0.50 s at `Player.SPEED`
##   96 is 48 px, against the 15 px that separates a standing player's
##   edge from this thing's edge. There is room to be slow about it.
##
## [b]It is a hazard, not an attacker.[/b] Layer 4 Hazard masking the
## player, which is `spike_trap.tscn`'s own pair -- so a rolling player is
## invisible to it for the same reason and without this file knowing the
## roll exists, and nothing else in the room can be burned by it. The trap
## was the model for the shape of this too: [b]a texture swap, not a
## moving node[/b].
##
## [b]Its state machine is its own and it is not the trap's.[/b] The trap
## is `ARMED -> WARNING -> FIRING -> RETRACTING -> COOLDOWN` and cycles
## forever on a plate that is part of the room; this is summoned, burns
## once and is gone. `CLAUDE.md` puts the trap's timings out of scope and
## nothing here touches them.

## Warning, then fire. `warn_amount` runs 0 -> 1 across the first and the
## hurt box is closed for all of it.
enum State { WARN, BURN, DONE }

## 0.50 s of warning: 48 px of walking at `Player.SPEED`, against the
## 15 px (this column's half-width plus the player's) that getting clear
## actually costs.
const WARN_SECONDS := 0.50
## 0.35 s of fire, which is longer than the roll's 0.200 s of i-frames on
## purpose. Rolling in place is not an answer to standing in a fire.
const BURN_SECONDS := 0.35
## The column's own box, and `make_undead_sprites.py` draws it at exactly
## this size and asserts the height against the measured jump.
const WIDTH := 20.0
const HEIGHT := 48.0

## Set by `guard.gd` before the node enters the tree.
var damage := 1

## Read-only, for tests and for the drawing: which phase, how far through
## the warning, and whether it ever actually caught anybody. **A test that
## only knows the node is gone cannot tell a pillar that burned somebody
## from one that burned empty floor.**
var state := State.WARN
var warn_amount := 0.0
var burned := false

var _elapsed := 0.0

@onready var _warn_art: Sprite2D = $WarnArt
@onready var _column: Sprite2D = $Column
@onready var _hurt: Area2D = $Hurt


func _ready() -> void:
	_warn_art.visible = true
	_column.visible = false
	# **Monitoring is on for the whole life and the STATE is what gates
	# the damage.** Turning it on at the start of the burn looks tidier
	# and does not work: an `Area2D` builds its overlap list over a
	# physics step, so a box that has just started monitoring knows about
	# nobody, and `body_entered` only fires on a crossing. The one player
	# this attack is aimed at is the one who was already standing there,
	# and both of those would have let them walk away unburned.
	_hurt.monitoring = true
	_hurt.body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_elapsed += delta
	match state:
		State.WARN:
			warn_amount = clampf(_elapsed / WARN_SECONDS, 0.0, 1.0)
			# It draws itself from its own state, which is not the thing
			# CLAUDE.md's one-authority rule is about: no other node
			# writes here and this one writes nowhere else.
			_warn_art.modulate.a = 0.35 + 0.65 * warn_amount
			if _elapsed >= WARN_SECONDS:
				_begin_burn()
		State.BURN:
			if _elapsed >= WARN_SECONDS + BURN_SECONDS:
				state = State.DONE
				queue_free()
		State.DONE:
			pass


func _begin_burn() -> void:
	state = State.BURN
	warn_amount = 1.0
	_warn_art.visible = false
	_column.visible = true
	# Whoever is standing in it when it lights, burns. §9.0.8 measured
	# that an overlap list is published at the end of a physics step, so
	# this asks rather than waits to be told.
	for body in _hurt.get_overlapping_bodies():
		_burn(body)


## Attacker calls victim, which is the direction `guard.gd`'s own `Attack`
## and `enemy_bolt.gd` both already work in.
func _on_body_entered(body: Node2D) -> void:
	_burn(body)


func _burn(body: Node) -> void:
	if state != State.BURN:
		return
	if body.has_method("take_damage"):
		body.take_damage(damage)
		burned = true
