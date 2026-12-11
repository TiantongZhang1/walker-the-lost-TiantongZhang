class_name Chest
extends Node2D

## A chest. You press [b]interact[/b] next to it, the lid goes back, and
## what was inside comes out onto the floor.
##
## The design document decides all of this and leaves nothing to taste:
##
## > §4, Objects: "Chest (closed / opening / open). Contents eject
## > automatically on open -- the player never opens a menu to take them."
## > [decided]
## >
## > §7.2: "Chests open on interact and spit their contents out as
## > physical objects the player walks over. No inventory screen
## > interrupts a run." [decided]
##
## [b]So the thing this file must NOT have is an inventory.[/b] The ledger
## in `CHANGE-BRIEF.md` §5 dropped the chest with the reason "no inventory
## exists to eject into", which read the requirement backwards: the chest
## ejects INTO THE ROOM, and the absence of an inventory is the design, not
## the blocker. There is no array of held items anywhere in this feature.
## What the chest held becomes [Loot] nodes standing on the floor, and what
## the player has is `Run.gold` and `Player.health` -- two numbers that
## already existed.
##
## [b]Three states, two pictures.[/b] `CLOSED`, `OPENING` and `OPEN` are
## the document's own names. The lid changes once, at the START of
## `OPENING`, and the contents come out at the END of it -- so `OPENING` is
## the beat where the chest is open and still full, which is the only
## moment the player is looking at it. A third sprite would be a third
## picture of a lid at an angle nobody sees for 12 frames.
##
## [b]It writes to nothing directly.[/b] `Loot` emits that it was taken,
## this node applies the consequence through `Run.add_gold()` and
## `Player.heal()` -- their own public methods. Same rule as `key_drop.gd`,
## which is the file this one is shaped after.

## The lid went back. The contents are still inside.
signal opened
## One item was walked over, after its effect was applied.
signal looted(item: Loot)

enum State { CLOSED, OPENING, OPEN }

## [b]Chosen, not derived, and that is said out loud.[/b] Two bounds fix
## it: it must be long enough that the lid changing is a thing the player
## SEES rather than a frame they miss, which at 60 fps means several
## frames; and it must be shorter than [constant Player.ROLL_SECONDS] 0.300
## so that opening a chest is never a bigger commitment than the game's one
## defensive move. 0.200 s -- 12 frames at 60 -- sits between them. The
## author may move it; nothing else is derived from it.
const OPENING_SECONDS := 0.200

## The same throw the key uses, for the same reason: the player has to see
## the thing leave the box. `key_drop.gd` owns the other copy of these two
## numbers and its comment explains them.
const EJECT_UP := -160.0
## Half-width of the fan. One item goes straight up; several spread across
## `-EJECT_SIDE .. +EJECT_SIDE` so they do not land in a stack.
const EJECT_SIDE := 34.0

const CLOSED_TEXTURE: Texture2D = preload("res://assets/sprites/chest_closed.png")
const OPEN_TEXTURE: Texture2D = preload("res://assets/sprites/chest_open.png")
const COIN_SCENE: PackedScene = preload("res://features/chest/coin.tscn")
const FLASK_SCENE: PackedScene = preload("res://features/chest/flask.tscn")

## What is in it. Exported because the design document's own test list asks
## for "that every chest has contents" -- which is only a question you can
## ask if the contents are readable while the chest is still shut.
@export var coins: int = 2
@export var gold_per_coin: int = 5
@export var flasks: int = 1
@export var health_per_flask: int = 2

## Global y the contents settle at. The floor's surface is 200, so 194 puts
## them on the stone rather than in it -- the same number `key_drop.gd`
## carries, and level geometry, so it lives in the level.
@export var rest_y: float = 194.0
## Off lets a hand-built test world hold a chest that cannot be opened.
@export var enabled: bool = true

## Read by tests and by anything that wants to know. Never written from
## outside this file.
var state: State = State.CLOSED
## The nodes this chest put in the room, in the order it threw them.
var ejected: Array[Loot] = []

var _open_left := 0.0
var _run: Run = null
var _player: Node = null

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _sense: Area2D = $Sense


## How many things come out. The design document's test list names this
## one: "that every chest has contents".
func content_count() -> int:
	return maxi(coins, 0) + maxi(flasks, 0)


func _ready() -> void:
	_sprite.texture = CLOSED_TEXTURE
	_find()


## Same walk as `run.gd`, `hud.gd` and `key_drop.gd`, and for the same
## reason those three give: `get_tree().current_scene` is null for a scene
## a test instantiated itself, which is how every test world here is built.
func _find() -> void:
	var root: Node = self
	while root.get_parent() != null and root.get_parent() != get_tree().root:
		root = root.get_parent()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Run and _run == null:
			_run = node
		elif node is Player and _player == null:
			_player = node
		for child in node.get_children():
			stack.append(child)


func _physics_process(delta: float) -> void:
	match state:
		State.CLOSED:
			if Input.is_action_just_pressed("interact") and player_in_reach():
				open()
		State.OPENING:
			_open_left -= delta
			if _open_left <= 0.0:
				state = State.OPEN
				_eject()


## [b]A rolling player cannot open a chest, and nobody wrote that rule.[/b]
## The roll's i-frames are `collision_layer = 0`, so a rolling player is
## not in anyone's overlap list -- this `Sense` area included. It falls out
## of the one mechanism the design document asked for in §10 and it is the
## second place it has shown up, after the trap's detector.
func player_in_reach() -> bool:
	for body in _sense.get_overlapping_bodies():
		if body is Player and body.health > 0:
			return true
	return false


## Public so a test can open the chest without pressing a key, and so that
## something else -- a boss, a script, a cutscene -- could later.
func open() -> void:
	if state != State.CLOSED or not enabled:
		return
	state = State.OPENING
	_sprite.texture = OPEN_TEXTURE
	_open_left = OPENING_SECONDS
	opened.emit()


func _eject() -> void:
	var plan := _manifest()
	for i in plan.size():
		var entry: Dictionary = plan[i]
		var item: Loot = (entry["scene"] as PackedScene).instantiate()
		item.amount = int(entry["amount"])
		# `rest_y` and `velocity` before `add_child`, because `add_child`
		# runs `_ready`; `global_position` after it, because a node with no
		# parent has no global frame. `key_drop.gd` learned this first.
		item.rest_y = rest_y
		item.velocity = Vector2(_side_for(i, plan.size()), EJECT_UP)
		item.taken.connect(_on_loot_taken.bind(item))
		get_parent().add_child(item)
		item.global_position = global_position
		ejected.append(item)


## What comes out, in order. Separate from [method _eject] so a test can
## ask what a chest WOULD produce without opening it.
func _manifest() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for _i in maxi(coins, 0):
		out.append({"scene": COIN_SCENE, "amount": gold_per_coin})
	for _i in maxi(flasks, 0):
		out.append({"scene": FLASK_SCENE, "amount": health_per_flask})
	return out


## Item `i` of `n`, fanned evenly. One item goes straight up rather than
## off to the left, which is what `lerp` would do at i = 0 of 1.
func _side_for(i: int, n: int) -> float:
	if n <= 1:
		return 0.0
	return lerpf(-EJECT_SIDE, EJECT_SIDE, float(i) / float(n - 1))


## [b]A flask taken at full health is spent.[/b] There is no inventory to
## put it back into -- that is §7.2 and it is [decided] -- so the only two
## designs available are "it heals nothing" and "it cannot be picked up".
## The second one leaves an object lying in the room forever that the
## player has no way to clear, so: spent. Asserted, so that it is a
## decision rather than an accident.
func _on_loot_taken(item: Loot) -> void:
	match item.kind:
		Loot.Kind.GOLD:
			if _run != null:
				_run.add_gold(item.amount)
		Loot.Kind.FLASK:
			var who: Node = item.taker if item.taker != null else _player
			if who is Player:
				(who as Player).heal(item.amount)
	looted.emit(item)
