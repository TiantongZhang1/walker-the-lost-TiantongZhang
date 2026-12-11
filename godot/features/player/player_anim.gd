extends Node
## Picks the player's clip from state the player already has, and plays it.
##
## **It replaces `pose_driver.gd`**, which wrote `Sprite2D.texture` every
## `_process`. That node was the player sprite's authority; this one writes
## **no animated property at all**. `CHANGE-BRIEF.md` §5: exactly one node
## writes to each animated node, and that node is the `AnimationPlayer`.
##
## What this script does write is `Rig.scale.x`, the mirror. **No clip keys
## it**, so there is still one writer per property — and it is `Rig.scale.x`
## rather than `Body.flip_h` because the cut-out legs are separate nodes:
## flipping only the body would leave the legs swinging the wrong way.
## Revision 7.0.1 records the change from `flip_h`.
##
## **A10 took the FACING away from this script and left the mirror.** The
## two are not the same thing, and believing they were cost the player a
## working leftward swing for three assignments: `Rig.scale.x` mirrors
## everything under `Rig`, and `Hitbox` is not under `Rig`. The direction
## is now `player.gd`'s `facing`, decided where the hitbox is decided; this
## reads it. See `player.gd`'s comment on `facing` for the measurement.
##
## **`play()` called with the clip already playing RESUMES, it does not
## restart.** Chapter 10 states it and `CHANGE-BRIEF.md` H6 predicts the bug
## it causes: a second swing buffered during recovery would silently not
## happen. So this watches `player.swing_count`, which the player increments
## on every swing that actually starts, and seeks to 0 when it changes.
##
## It reads `velocity`, `is_on_floor()`, `health` and `action`. It writes
## none of them. Presentation reads game state and never writes it.

@onready var _body: Player = get_parent() as Player
@onready var _anim: AnimationPlayer = _body.get_node_or_null(^"AnimationPlayer")
## **The legs have their own authority.** Revision 7.0.9: `LegAnim` owns
## `Rig/LegFront` and `Rig/LegBack` and nothing else; `_anim` owns the
## body, the sword arm and the hitbox and never touches a leg. No node is
## written by both, which is the rule as stated -- one authority per
## NODE, not one player per scene.
@onready var _leg_anim: AnimationPlayer = _body.get_node_or_null(^"LegAnim")
@onready var _rig: Node2D = _body.get_node_or_null(^"Rig")

var _last_swing := -1

## [b]The roll is drawn, not animated, and that is a deliberate limit.[/b]
##
## `CLAUDE.md` says clips are resources in `godot/animations/` and are never
## built in code, and the poses in `godot/assets/poses/` are the author's.
## So the roll gets no new clip: it is the idle body, the planted legs, and
## one revolution of the rig. A tuck-and-roll IS a rotation, so this is a
## smaller lie than it sounds, and at 32 px in a 640 x 360 room a figure
## turning over is unmistakable.
##
## [b]What this node may write, and why these two are allowed.[/b] The
## partition in `CLAUDE.md` is per PROPERTY, not per node: `LegAnim` owns
## `Rig/LegFront` and `Rig/LegBack`, `AnimationPlayer` owns
## `Rig:position:y`, `Rig/Body:frame`, `Rig/SwordArm`, `Blade:visible` and
## `Hitbox:monitoring`. No clip in either library keys `Rig:rotation` or
## `Rig:modulate` -- `test_player_clips.gd` asserts the full track list both
## ways -- so these join `Rig.scale.x` as properties this node owns
## outright. Both are reset every frame the roll is not running, so there is
## no state here to leak.
const IFRAME_TINT := Color(0.62, 0.86, 0.92, 0.75)


## **On the PHYSICS tick, not `_process`.**
##
## `player.gd` writes `velocity`, `action` and `health` in
## `_physics_process`. Reading them from `_process` meant this node saw last
## tick's state: the structure test caught `run` still playing one frame
## after the key was released, and `idle` still playing on the frame the
## swing started. One frame at 60 fps is 16.7 ms, which is exactly the
## disagreement `CHANGE-BRIEF.md` §8 predicts for two nodes on two clocks --
## found here by a test rather than by watching the game.
##
## The AnimationPlayer is already on physics (`callback_mode_process = 0`),
## so writer, reader and mixer now share one tick.
func _physics_process(_delta: float) -> void:
	if _body == null or _anim == null or _rig == null or _leg_anim == null:
		return

	_rig.scale.x = float(_body.facing)
	_draw_roll()

	var want := _clip_for_state()
	var restart := want == "swing" and _body.swing_count != _last_swing
	if restart:
		_last_swing = _body.swing_count
	var legs := _leg_clip()
	if legs != _leg_anim.current_animation:
		# No seek. Going run -> moving swing -> run does not change the name,
		# so no call is made at all and the gait keeps its phase across the
		# swing. That is the whole point of the split: the legs do not know
		# the sword exists.
		_leg_anim.play(legs)

	if want != _anim.current_animation or restart:
		_anim.play(want)
		if restart:
			# play() alone would resume a swing already running. Seeking with
			# `update` true applies frame 0's keys on this tick rather than
			# on the next one.
			_anim.seek(0.0, true)


## Which leg clip, read from the same state the body clip is read from.
##
## **`legs_hidden` is not "no legs".** Five of the eight sheet cells still
## carry their own painted legs -- idle, rising, falling, dead -- so the rig's
## legs are switched OFF under them or the character grows a second pair. The
## three cells the rig drives are the run torso and the two swing torsos,
## which revision 7.0.9 cut legless for exactly this reason.
## One full turn over the roll, and the i-frame window shown on the body.
##
## [b]The turn goes the way the player is going.[/b] `Node2D` builds its
## transform as translate x rotate x scale, so the mirror is applied INSIDE
## the rotation and does not reverse it: a positive angle is clockwise on
## screen whichever way `scale.x` points. Multiplying by `facing` is what
## makes a leftward roll turn leftward.
##
## [b]The tint is the window, and it is a proposal.[/b] §7.6 of the design
## document makes roll timing the whole defensive skill, and a timing window
## nobody can see is a timing window nobody can learn. Showing it is a
## teaching decision for floor one, not a rule -- deleting these two lines
## removes it and changes no behaviour. The author decides.
func _draw_roll() -> void:
	if not _body.is_rolling():
		_rig.rotation = 0.0
		_rig.modulate = Color.WHITE
		return
	_rig.rotation = _body.roll_progress() * TAU * float(_body.facing)
	_rig.modulate = IFRAME_TINT if _body.invulnerable else Color.WHITE


func _leg_clip() -> StringName:
	if _body.health <= 0:
		return &"legs_hidden"
	if _body.is_rolling():
		# `legs_planted` rather than `legs_hidden`, which is what `idle`
		# would otherwise give: a figure whose legs vanish for 18 frames
		# reads as a bug, and a tucked figure needs legs to be tucked.
		return &"legs_planted"
	var body := _clip_for_state()
	if body == &"run":
		return &"legs_run"
	if body == &"swing":
		# A swing that is going somewhere gets the gait; a swing standing
		# still gets a braced stance. This is what stops a moving swing
		# sliding, which is what the author rejected on 2026-11-20.
		return (&"legs_run" if absf(_body.velocity.x) > Player.MOVING_EPS
			else &"legs_planted")
	return &"legs_hidden"


func _clip_for_state() -> StringName:
	if _body.health <= 0:
		return &"dead"
	# `is_swinging()`, not `is_locked()`: since A10 the lock also covers the
	# roll, and a roll is not a swing. This is the line the roll would have
	# broken silently -- the blade would have appeared, because
	# `Blade:visible` is keyed by the `swing` clip.
	if _body.is_swinging():
		return &"swing"
	if _body.is_rolling():
		return &"idle"
	if not _body.is_on_floor():
		return &"rising" if _body.velocity.y < 0.0 else &"falling"
	if absf(_body.velocity.x) > Player.MOVING_EPS:
		return &"run"
	return &"idle"
