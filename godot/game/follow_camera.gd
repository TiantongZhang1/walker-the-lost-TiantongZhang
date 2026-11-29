extends Camera2D

## The camera stops being a picture frame.
##
## For five assignments this room was 640 × 360 — exactly one screen — so a
## `Camera2D` parked at (320, 180) showed all of it and "camera work" was a
## question nobody had to answer. Assignment 10 made the floor three
## screens long, and a static camera over a three-screen room shows the
## player walking off the edge of it.
##
## [b]Follow, with look-ahead, clamped.[/b] The three choices and why:
##
##   * **Follow the player horizontally only.** The floor is flat at
##     y 200 and the whole jump is 37.6 px; a camera that chased y would
##     bob on every hop for no information.
##   * **Look ahead in the direction of travel.** 40 px, which is about
##     0.4 s of walking at SPEED 96 — enough to see a trap's warning
##     before you are standing on it, which is the whole point of a trap
##     that announces itself.
##   * **Clamp to the room.** `limit_left`/`limit_right` are set in the
##     scene, so the walls never leave the frame and the player can see
##     they are at the end of the floor.
##
## [b]It reads the player and writes only its own position.[/b] Same rule
## every presentation node here follows. Delete it and the camera stops
## moving; nothing else changes.

## Seconds to close the gap, roughly. Low enough that the player never
## outruns the frame at SPEED 96, high enough that it is not welded on.
const FOLLOW_LAG := 0.12
const LOOK_AHEAD_PX := 40.0
## Below this the player is standing still and the look-ahead should not
## twitch between left and right. `player.gd` decelerates with
## `move_toward(..., SPEED)`, so x velocity lands exactly on 0.
const MOVING_EPS := 1.0

var _player: Node2D = null
var _ahead := 0.0


func _ready() -> void:
	_player = get_parent().get_node_or_null(^"Player") as Node2D
	if _player != null:
		global_position.x = _player.global_position.x
	# The room is three screens wide and one screen tall; vertical stays
	# exactly where five assignments of look checks put it.
	position_smoothing_enabled = false


func _physics_process(delta: float) -> void:
	if _player == null:
		return
	var vx: float = _player.velocity.x if "velocity" in _player else 0.0
	if absf(vx) > MOVING_EPS:
		_ahead = signf(vx) * LOOK_AHEAD_PX
	var want: float = _player.global_position.x + _ahead
	var t: float = clampf(delta / FOLLOW_LAG, 0.0, 1.0)
	global_position.x = lerpf(global_position.x, want, t)
