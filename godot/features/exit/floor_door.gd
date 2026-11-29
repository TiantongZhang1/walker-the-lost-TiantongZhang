class_name FloorDoor
extends Node2D

## The way down, and the only thing in this game that ends a run well.
##
## [b]What it changed.[/b] Before this node, the floor was cleared by the
## guard's health reaching zero: the last hit landed and a card appeared
## over the body. That is a win condition for a boss rush, and the design
## document does not describe a boss rush -- its flow is "combat rooms ->
## treasure room -> locked boss door -> BOSS FIGHT -> drops the KEY to
## floor n+1". The key is the reward and the door is what the reward is
## for. With the fight itself as the ending, neither existed and the east
## third of the room was decoration.
##
## [b]Locked is a collider, not a message.[/b] The slab is a StaticBody2D
## on layer 1 World, the same layer as the floor and the walls, so a player
## without the key is stopped by the door in exactly the way they are
## stopped by a wall -- no prompt, no refusal text, no state to explain.
## Unlocking disables that one shape. The door does not open; the wall
## stops being a wall.
##
## [b]The sprite's two states cannot move the doorway.[/b]
## `tools/make_exit_sprites.py` draws both from one frame and asserts
## column by column that they differ only inside the opening.

signal unlocked

const LOCKED_TEXTURE: Texture2D = preload("res://assets/sprites/door_locked.png")
const OPEN_TEXTURE: Texture2D = preload("res://assets/sprites/door_open.png")

## Read by the HUD and by tests. Only [method unlock] writes it.
var locked := true

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _slab: CollisionShape2D = $Slab/CollisionShape2D
@onready var _sense: Area2D = $Sense

var _run: Run = null


func _ready() -> void:
	_find_run()
	_apply()
	_sense.body_entered.connect(_on_sense_body_entered)
	if _run == null:
		return
	if not _run.key_taken.is_connected(unlock):
		_run.key_taken.connect(unlock)
	# A run that already holds the key -- a test that set it up, or a
	# restart that kept it -- gets an open door on the frame it starts,
	# not on the next key pickup that is never coming.
	if _run.has_key:
		unlock()


func _find_run() -> void:
	var root: Node = self
	while root.get_parent() != null and root.get_parent() != get_tree().root:
		root = root.get_parent()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Run:
			_run = node
			return
		for child in node.get_children():
			stack.append(child)


## Public, and takes no argument, so `Run.key_taken` can connect straight
## to it and so a test can open the door without a key.
func unlock() -> void:
	if not locked:
		return
	locked = false
	_apply()
	unlocked.emit()


## The other direction, for [method Run.restart] -- the retry path that
## does not reload the scene. Nothing in the shipped game calls it.
func relock() -> void:
	if locked:
		return
	locked = true
	_apply()


func _apply() -> void:
	_sprite.texture = OPEN_TEXTURE if not locked else LOCKED_TEXTURE
	# Deferred because a collision shape cannot be toggled from inside the
	# physics callback that is reporting on it, and `unlock` is reached
	# from a key pickup that happens in one.
	_slab.set_deferred("disabled", not locked)


## Walking into the doorway with it open is leaving the floor.
##
## It checks `locked` as well as relying on the slab, because the slab is
## disabled deferred: for one frame after the key lands there is an open
## door with a wall still in it, and the opposite ordering would be worse.
func _on_sense_body_entered(body: Node2D) -> void:
	if locked or _run == null:
		return
	if body is Player and body.health > 0:
		_run.exit_floor()
