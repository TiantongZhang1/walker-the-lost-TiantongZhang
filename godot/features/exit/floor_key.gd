class_name FloorKey
extends Area2D

## The thing the boss was carrying. It is thrown, it lands, it waits.
##
## [b]Why it is thrown and not placed.[/b] The design document decides this
## twice. §4: chest "contents eject automatically on open -- the player
## never opens a menu to take them." §7.2: "Chests open on interact and
## spit their contents out as physical objects the player walks over. No
## inventory screen interrupts a run." A key that simply appears under the
## body is the menu, drawn differently: the player still has to be told
## they got it. A key that is thrown is something they SAW leave him.
##
## [b]Why it is not a RigidBody2D.[/b] Three reasons, in order of how much
## they cost. A rigid body resolved against the floor's collider gives a
## different resting position at 30, 60 and 144 fps, and three of this
## project's suites run at all three. It would also need its own collision
## layer against a floor that is one flat box, for a bounce nobody would
## see at 640 x 360. And the arc is six lines. So the key integrates its
## own gravity and stops at [member rest_y], which is a number the thing
## that threw it knows and the key does not have to discover.
##
## [b]The landing is frame-rate independent even though the arc is not.[/b]
## A delta-integrated parabola samples at different points at different
## tick rates, so the key is at slightly different heights mid-flight -- but
## it stops at exactly `rest_y` in every case, because landing is a clamp
## and not a collision. Tests assert the landed state. Nothing asserts the
## arc, and nothing should.

signal taken

## Down is positive. Lighter than the player's 900 so the throw reads as a
## toss rather than a drop.
const GRAVITY := 420.0
const BOB_PX := 1.5
const BOB_HZ := 0.8

## Where the key comes to rest, in global y. Whoever spawns it sets this;
## see `key_drop.gd`, which is the only thing that does.
var rest_y := 0.0
var velocity := Vector2.ZERO
var landed := false
var is_taken := false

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
## The key is thrown from the body of something the player was standing
## next to, so the player is frequently ALREADY inside the area when it
## spawns and when it lands. `body_entered` fires on a transition; there is
## no transition to fire on, and the key would sit there untakeable under
## the player's feet until they stepped off and back on.
func _check_pickup() -> void:
	for body in get_overlapping_bodies():
		if body is Player and body.health > 0:
			take()
			return


## Public so a test can take the key without steering a player into it.
func take() -> void:
	if is_taken:
		return
	is_taken = true
	visible = false
	set_deferred("monitoring", false)
	taken.emit()
