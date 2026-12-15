class_name MagicBolt
extends Area2D

## The staff's shot: horizontal, constant speed, dies on the first thing
## it touches.
##
## [b]It masks World as well as Enemy.[/b] A bolt that passed through the
## stone would make the staff strictly better than the sword at every
## range, and §7.3 is [decided] that the two are options. Floor three's
## climb is full of ledges at exactly the height this flies, which is the
## cost CALDER's long sight is paid for with.
##
## [b]Facing is `scale.x`, and the art is drawn once.[/b] `CHANGE-BRIEF.md`
## §9.0.2 is the whole reason that sentence is here: the player's hitbox
## did not follow the sprite's mirror for three assignments and a leftward
## swing reached 2 px. A circle-free horizontal mover has no such box --
## the Area2D is symmetric about its own origin, so there is nothing for a
## mirror to miss -- and section D of `test_weapon.gd` asserts the
## westward shot travels exactly as far as the eastward one.

## Set by `player.gd` from the `Weapon` before the node enters the tree.
var speed := 180.0
var life_s := 1.2
var damage := 1
## +1 east, -1 west. Written once, at spawn.
var direction := 1

## How far it has actually gone. Public so a test reads distance rather
## than inferring it from a position and a spawn point it has to remember.
var travelled := 0.0
## Why it stopped, for the same reason: "it is gone" is three different
## events and a test that cannot tell them apart passes on the wrong one.
var ended := ""

var _left := 0.0


func _ready() -> void:
	_left = life_s
	scale.x = 1.0 if direction >= 0 else -1.0
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	var step := float(direction) * speed * delta
	position.x += step
	travelled += absf(step)
	_left -= delta
	if _left <= 0.0:
		ended = "spent"
		queue_free()


## [b]Attacker calls victim.[/b] That is the direction `guard.gd`'s own
## `Attack` already works in -- `if body.has_method("take_damage")` -- so
## this follows the pattern the game has rather than the other one, where
## `guard.gd` reaches into the player's tree for a node called `Hitbox`.
## A bolt is not a node on the player, so the second pattern could not
## have reached it anyway.
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		ended = "hit"
	else:
		ended = "stopped"
	queue_free()
