class_name EnemyBolt
extends Area2D

## A straight-flying thing a boss fired. Floor two's EMP wave and floor
## three's ice shard are the same node with two pictures and two boxes.
##
## [b]It was `EmpWave` for one run and the rename is the point.[/b] Run 16
## wrote it for one floor and gave it that floor's word for it; run 17
## needed exactly the same behaviour with a different sprite, and a class
## called `EmpWave` carrying an ice shard would have been this repository
## telling the next reader something untrue. Nothing about the FLIGHT is
## per-floor -- speed, life, direction, what stops it -- so nothing about
## it is named per-floor either. The two scenes are
## `emp_wave.tscn` and `ice_bolt.tscn`; the script is one.
##
## [b]It is the mirror of `magic_bolt.gd`, deliberately.[/b] The staff gave
## the PLAYER a thing that flies, dies on the first body it meets and is
## stopped by the world; this gives a boss the same deal with the same
## rules, so the two read as one mechanic seen from both sides. The code is
## separate rather than shared because the one thing they do not share is
## the only thing that matters -- who they are allowed to touch -- and a
## base class with a layer mask argument would hide that behind a
## parameter.
##
## [b]Chest height is load-bearing.[/b] Floor two's box is 14 x 10 and its
## muzzle sits on the guard's own y, so the pulse spans roughly y 181..191 in a
## room whose floor surface is y 200. That is inside a standing player
## (28 tall, centred on 186) and clear of a jumping one: `JUMP_VELOCITY`
## carries the player 39 px up, which puts them at y 133..161 at the apex.
## [b]So the two answers are jump it or roll it[/b], and the roll works
## without this file knowing the roll exists -- i-frames are
## `collision_layer = 0` on the player, so a rolling body is in no area's
## overlap list. That is §10's sentence for the third time.
##
## [b]It masks World, so a ledge stops it.[/b] `magic_bolt.gd` says the
## same thing about the staff and gives the reason: a projectile that
## passed through stone would be strictly better than the alternative.
## Here the alternative is the boss's own blade.

## Set by `guard.gd` from its own exports before the node enters the tree.
var speed := 150.0
var life_s := 1.4
var damage := 1
## +1 east, -1 west. Written once, at spawn.
var direction := 1

## How far it has actually gone, and why it stopped. Public for
## `magic_bolt.gd`'s reason: "it is gone" is three different events and a
## test that cannot tell them apart passes on the wrong one.
var travelled := 0.0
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


## Attacker calls victim, which is the direction `guard.gd`'s own `Attack`
## already works in.
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		ended = "hit"
	else:
		ended = "stopped"
	queue_free()
