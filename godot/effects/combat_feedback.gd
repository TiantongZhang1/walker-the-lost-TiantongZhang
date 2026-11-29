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

var _room: Node2D = null
var _camera: Camera2D = null
var _guard: Node2D = null
var _player: Node2D = null
var _slash: AudioStreamPlayer = null

var _shake_left := 0.0
var _flash: Dictionary = {}     ## Node2D -> seconds remaining
var _player_health := -1


func _ready() -> void:
	_room = get_node_or_null(room_path) as Node2D
	if _room == null:
		return
	_camera = _room.get_node_or_null(^"Camera2D") as Camera2D
	_guard = _room.get_node_or_null(^"Guard") as Node2D
	_player = _room.get_node_or_null(^"Player") as Node2D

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


## The player's signal fires on any change, so the direction is checked.
## A heal would not be a hit.
func _on_player_health_changed(current: int, _maximum: int) -> void:
	var hurt := _player_health >= 0 and current < _player_health
	_player_health = current
	if hurt:
		_hit(_player, false)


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


func _process(delta: float) -> void:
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
