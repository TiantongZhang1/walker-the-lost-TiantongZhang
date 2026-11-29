extends Node

## Makes a hit visible, audible and felt. Until this node existed, landing
## a sword blow on the guard produced **nothing at all**: no burst, no
## sound, no flash, no camera movement. The only way to know a swing had
## connected was to keep swinging until the guard fell over.
##
## That was not a missing feature so much as a missing wire. Everything it
## uses was already in the repository and unconnected:
##
##   * `guard.damaged` — emitted since Assignment 9, **listened to by
##     nobody**;
##   * `effects/hit_burst.tscn` — Assignment 6's Effect A, wired only to
##     the spike traps' `fired`, so it had never once marked a sword hit;
##   * `assets/sfx-slash.ogg` — generated in Assignment 2 and **never
##     played**. `room_audio.gd`'s own header says two of the four sounds
##     are wired; this is one of the two that were not.
##
## [b]It writes no game state.[/b] It reads two signals and two positions,
## and it writes three things nothing else in this project writes:
## `Guard.modulate`, `Player.modulate` and `Camera2D.offset`. One authority
## per node still holds — `guard.gd` writes its sprite's `flip_h`, this
## writes the guard node's tint, and they do not touch.
##
## [b]The shake is short on purpose.[/b] 50–200 ms with a diminishing
## amplitude; this uses 120 ms. A shake you notice as a shake is a shake
## that is too long, and a static camera over a 640 × 360 room has very
## little room to move before the walls leave the frame.
##
## [b]A10 adds the hit stop, and it is off by default.[/b] The author
## played the floor and said hitting the guard still had no weight. Burst,
## flash, sound and shake were all firing; what was missing was the thing
## none of them can fake — the game stopping for a moment. Four physics
## frames at 60 is 67 ms, inside the 50–100 ms a fighting game uses, and
## it is the only part of this node that touches anything outside itself:
## it pauses the whole tree.
##
## That is why `hit_stop_frames` ships at 0. `features/ui/overlay.gd`'s
## `pauses_on_end` established the shape in run 3 and the reason is the
## same one: **a node in the shipped scene must not impose a side effect
## on a harness.** Every suite that drives the real loop instantiates
## `main.tscn`, and a scene that paused itself four frames per sword blow
## would stall them. `game/main.gd` switches it on for a windowed run, the
## same early return that switches on the save path and the end-card
## pause.

const BURST := preload("res://effects/hit_burst.tscn")
const SLASH := preload("res://assets/sfx-slash.ogg")

## 120 ms, and an amplitude in LOGICAL pixels: this room is 640 × 360 and
## the camera is static, so 3 px is already a visible jolt.
const SHAKE_SECONDS := 0.12
const SHAKE_PIXELS := 3.0
## How long a struck actor stays lit. Six physics frames at 60 — the same
## length as the player's own hitbox window, so the flash and the window
## that caused it are the same size.
const FLASH_SECONDS := 0.1
const FLASH_TINT := Color(2.2, 2.0, 1.8)

@export var room_path: NodePath = ^".."
## Physics frames the tree is paused for on a landed blow. **0 means off**,
## which is what the scene ships; `game/main.gd` sets it for a real run.
## Counted in frames rather than seconds for the reason the guard's
## decision clock is: a duration accumulated from `delta` drifts, and four
## frames is four frames at 30, 60 and 144.
@export var hit_stop_frames: int = 0

var _room: Node2D = null
var _camera: Camera2D = null
var _guard: Node2D = null
var _player: Node2D = null
var _slash: AudioStreamPlayer = null

var _shake_left := 0.0
var _flash: Dictionary = {}     ## Node2D -> seconds remaining
var _player_health := -1
var _stop_left := 0
## Only this node may undo this node's pause. Something else may have
## paused the tree in the meantime -- the end card does exactly that -- and
## unpausing it would put the game back under a menu nobody dismissed.
var _paused_by_us := false


func _ready() -> void:
	_room = get_node_or_null(room_path) as Node2D
	if _room == null:
		return
	_camera = _room.get_node_or_null(^"Camera2D") as Camera2D
	_guard = _room.get_node_or_null(^"Guard") as Node2D
	_player = _room.get_node_or_null(^"Player") as Node2D

	# The hit stop pauses the tree, so this node has to keep running while
	# it is paused or nothing would ever unpause it.
	process_mode = Node.PROCESS_MODE_ALWAYS

	_slash = AudioStreamPlayer.new()
	_slash.stream = SLASH
	_slash.bus = "Master"
	add_child(_slash)

	if _guard != null and _guard.has_signal(&"damaged"):
		_guard.damaged.connect(_on_guard_damaged)
	if _player != null and _player.has_signal(&"health_changed"):
		_player_health = _player.health
		_player.health_changed.connect(_on_player_health_changed)


## The guard has no `health_changed`, only `damaged`, and that is all this
## needs: the signal fires once per blow that landed.
func _on_guard_damaged() -> void:
	_hit(_guard, true)
	# **Not on the killing blow.** That hit ends the run, `run.gd` goes to
	# CLEARED and the overlay pauses for the end card. A hit stop running
	# underneath would count its four frames out and unpause the end card.
	# Checked here rather than defended against later, because the two
	# pauses are indistinguishable once both are set.
	if _guard != null and int(_guard.get(&"health")) > 0:
		_begin_hit_stop()


## The player's signal fires on any change, so the direction is checked.
## A heal would not be a hit.
func _on_player_health_changed(current: int, _maximum: int) -> void:
	var hurt := _player_health >= 0 and current < _player_health
	_player_health = current
	if hurt:
		_hit(_player, false)
		if current > 0:
			_begin_hit_stop()


func _hit(who: Node2D, with_steel: bool) -> void:
	if who == null or _room == null:
		return
	var burst := BURST.instantiate() as Node2D
	_room.add_child(burst)
	burst.global_position = who.global_position
	burst.call(&"fire")

	_flash[who] = FLASH_SECONDS
	who.modulate = FLASH_TINT
	_shake_left = SHAKE_SECONDS
	if with_steel and _slash != null:
		_slash.play()


## Pause the tree for `hit_stop_frames` physics frames.
##
## Refused if the stop is already running, if the tree is already paused by
## something else, or if the feature is off. Each refusal is a case that
## happened or could: two blows in one frame, and a blow landed while the
## pause menu is up.
func _begin_hit_stop() -> void:
	if hit_stop_frames <= 0 or _stop_left > 0:
		return
	var tree := get_tree()
	if tree == null or tree.paused:
		return
	tree.paused = true
	_paused_by_us = true
	_stop_left = hit_stop_frames


## Frame-counted, and on the physics tick so the count means the same thing
## at 30, 60 and 144.
func _physics_process(_delta: float) -> void:
	if _stop_left <= 0:
		return
	_stop_left -= 1
	if _stop_left > 0:
		return
	if _paused_by_us:
		_paused_by_us = false
		var tree := get_tree()
		if tree != null:
			tree.paused = false


func _process(delta: float) -> void:
	# A freeze frame that kept decaying its own flash would not be a freeze
	# frame. The tint, the burst and the shake all hold where they are.
	if _stop_left > 0:
		return
	for who in _flash.keys():
		var left: float = _flash[who] - delta
		if left <= 0.0:
			if is_instance_valid(who):
				who.modulate = Color.WHITE
			_flash.erase(who)
		else:
			_flash[who] = left

	if _camera == null:
		return
	if _shake_left <= 0.0:
		_camera.offset = Vector2.ZERO
		return
	_shake_left = maxf(_shake_left - delta, 0.0)
	# Diminishing: the amplitude is scaled by what is left, so the last
	# frame of a shake is a pixel rather than a lurch.
	var amount := SHAKE_PIXELS * (_shake_left / SHAKE_SECONDS)
	_camera.offset = Vector2(randf_range(-amount, amount),
		randf_range(-amount, amount))
