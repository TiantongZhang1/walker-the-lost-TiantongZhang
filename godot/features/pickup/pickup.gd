class_name Pickup
extends Area2D

## A thing that is thrown into the world, lands, waits, and is taken by
## walking over it.
##
## [b]This is `floor_key.gd` from run 9, with the key taken out of it.[/b]
## The design document decides the same behaviour twice -- §4: chest
## "contents eject automatically on open -- the player never opens a menu
## to take them", and §7.2: "Chests open on interact and spit their
## contents out as physical objects the player walks over. No inventory
## screen interrupts a run." The key already worked this way, so when the
## chest needed it the choice was a second copy of the arc or one base
## class. [b]`FloorKey` keeps every public name it had[/b], which is how
## `test_floor_exit.gd`'s 48 checks could stay untouched and still be the
## thing that says this extraction did not change behaviour.
##
## [b]Why it is not a RigidBody2D.[/b] Unchanged from run 9, and the
## reasons are worth keeping where the code is. A rigid body resolved
## against the floor's collider gives a different resting position at 30,
## 60 and 144 fps, and this project runs suites at all three. It would need
## its own layer against a floor that is one flat box, for a bounce nobody
## sees at 640 x 360. And the arc is six lines. So a pickup integrates its
## own gravity and stops at [member rest_y] -- a number the thing that
## threw it knows and the pickup does not have to discover.
##
## [b]The landing is frame-rate independent even though the arc is not.[/b]
## A delta-integrated parabola samples at different points at different
## tick rates, so a pickup is at slightly different heights mid-flight --
## but it stops at exactly `rest_y` in every case, because landing is a
## clamp and not a collision. Tests assert the landed state. Nothing
## asserts the arc, and nothing should.

signal taken

## Down is positive. Lighter than the player's 900 so a throw reads as a
## toss rather than a drop.
const GRAVITY := 420.0
const BOB_PX := 1.5
const BOB_HZ := 0.8

## Where this comes to rest, in global y. Whoever spawns it sets this.
var rest_y := 0.0
var velocity := Vector2.ZERO
var landed := false
var is_taken := false
## The body that walked over it, for whoever is brokering the consequence.
## Null when a test called [method take] directly.
var taker: Node = null

var _bob_s := 0.0
var _home_y := 0.0


func _ready() -> void:
	_home_y = rest_y


func _physics_process(delta: float) -> void:
	if is_taken:
		return
	if landed:
		_bob_s += delta
		position.y = _home_y + sin(_bob_s * TAU * BOB_HZ) * BOB_PX
	else:
		velocity.y += GRAVITY * delta
		position += velocity * delta
		if position.y >= rest_y:
			position.y = rest_y
			_home_y = rest_y
			velocity = Vector2.ZERO
			landed = true
	_check_pickup()


## Polled rather than driven by `body_entered`, and that is deliberate.
##
## A pickup is thrown from the body of something the player was standing
## next to -- the guard they just purified, the chest they are touching to
## open -- so the player is frequently ALREADY inside the area when it
## spawns and when it lands. `body_entered` fires on a transition; there is
## no transition to fire on, and the pickup would sit there untakeable
## under the player's feet until they stepped off and back on.
func _check_pickup() -> void:
	for body in get_overlapping_bodies():
		if body is Player and body.health > 0:
			take(body)
			return


## Public so a test can take this without steering a player into it.
func take(by: Node = null) -> void:
	if is_taken:
		return
	is_taken = true
	taker = by
	visible = false
	set_deferred("monitoring", false)
	taken.emit()
