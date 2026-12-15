class_name KeyDrop
extends Node

## Puts the floor's key into the world when the boss stops being a monster,
## and tells the run when the player picks it up.
##
## [b]Why this is a separate node and not four lines in `guard.gd`.[/b] The
## guard would have to know what it is carrying, which makes it this
## floor's guard rather than a guard. The design document's §4 says there
## are four keys, "one per boss, visually distinct per floor", and the same
## enemy body is meant to be "reskinned and re-tuned across floors". An
## enemy that preloads a key scene cannot be either of those things.
##
## It is the shape `combat_feedback.gd` already uses: a node in the scene
## that subscribes to an actor's signal and does the consequence, while the
## actor stays ignorant. The difference is that this one is not
## presentation -- it moves real game state -- so it does the moving
## through `Run`'s own public methods rather than writing its fields.
##
## [b]It is also the broker between the key and the run.[/b] The key emits
## [signal FloorKey.taken] and knows nothing else; this node turns that
## into [method Run.take_key]. Two files that never have to import each
## other, which is what lets `test_floor_exit.gd` drive either one alone.

## Straight up, hard enough to clear the body. Negative is up.
const EJECT_UP := -160.0
## And away from the side the purified man is facing, so it lands in front
## of him rather than inside him.
const EJECT_SIDE := 34.0

## Global y the key settles at: the floor's surface is 200 and the sprite
## is 7 px tall, so 194 puts it on the stone rather than in it. Exported
## because it is level geometry, and level geometry belongs in the level.
@export var rest_y: float = 194.0
## Off by default for the same reason `Overlay.pauses_on_end` is: a test
## that kills the guard should not silently gain a spawned node. `main.gd`
## is not involved here -- the room's own `KeyDrop` node sets it true in
## `main.tscn`, because unlike pausing the tree this is a thing the GAME
## wants and only hand-built test worlds want to opt out of.
@export var enabled: bool = true
## §4: "Floor key -- one per boss, visually distinct." One sprite tinted
## four ways rather than four sprites, because the shape is the same lock
## on four floors and only the metal it was cut from changes. White is
## floor one's teal key, untouched -- A10 run 9 drew it against floor
## one's own palette and that is still the floor it is on.
@export var key_tint: Color = Color.WHITE

const KEY_SCENE: PackedScene = preload("res://features/exit/floor_key.tscn")

## The key once it exists, for tests and for the HUD. Null before the drop.
var key: FloorKey = null

var _guard: Node = null
var _run: Run = null


func _ready() -> void:
	_find()
	if _guard != null and not _guard.purified.is_connected(_on_purified):
		_guard.purified.connect(_on_purified)


func _find() -> void:
	var root: Node = self
	while root.get_parent() != null and root.get_parent() != get_tree().root:
		root = root.get_parent()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		# The boss carries the key. A minion carries nothing, and
		# `is_boss` defaults to true so a bare guard still does.
		if node is Guard and (node as Guard).is_boss and _guard == null:
			_guard = node
		elif node is Run and _run == null:
			_run = node
		for child in node.get_children():
			stack.append(child)


func _on_purified() -> void:
	drop()


## Public so a test can drop the key without fighting the guard, and so a
## chest could call the same throw later.
func drop() -> void:
	if not enabled or key != null or _guard == null:
		return
	var spawned: FloorKey = KEY_SCENE.instantiate()
	var away := float(_guard.facing)
	# rest_y before add_child, because add_child runs `_ready`; the global
	# position after it, because a node with no parent has no global frame.
	spawned.rest_y = rest_y
	spawned.modulate = key_tint
	spawned.velocity = Vector2(EJECT_SIDE * away, EJECT_UP)
	spawned.taken.connect(_on_taken)
	(_guard as Node).get_parent().add_child(spawned)
	spawned.global_position = (_guard as Node2D).global_position
	key = spawned


func _on_taken() -> void:
	if _run != null:
		_run.take_key()
