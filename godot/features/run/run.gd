class_name Run
extends Node

## One attempt at the floor: it starts, it is timed, and it ends exactly
## twice as many ways as the game had before this file existed.
##
## Before this, The Lost had no beginning and no end. You could walk, jump,
## swing and be hurt, and nothing in the project was watching any of it.
## Both terminal events already existed and were connected to nothing:
## `Player.died` and `Guard.died`.
##
## [b]The win state is called CLEARED, not KILLED.[/b] `GDD.md:33` says the
## one thing that makes this game not a generic crawler is that *you do not
## kill the bosses, you cure them*. Whether reducing the guard to zero
## health is a death or a purification is a narrative decision the author
## has not made yet, so this file does not make it for them: it records
## that the floor was cleared and leaves what that MEANS to the scene that
## plays it.
##
## [b]The clock counts physics frames, not accumulated delta.[/b] Same
## reason the guard's decision interval does (`guard.gd`): an accumulator
## drifts, and a drifting clock makes a time that cannot be reproduced at a
## pinned frame rate - which matters here because this number is the one
## `CHANGE-BRIEF.md` §3 proposes to save.
##
## [b]It writes nothing to the player, the guard or the traps.[/b] It
## subscribes to two signals and reads two healths. Same rule as
## `player_anim.gd` and `guard_debug.gd`.

signal state_changed(to: State)
signal tick(elapsed_s: float)

enum State { PLAYING, CLEARED, LOST }

## Read by tests and by the HUD. Never written from outside this file.
var state: State = State.PLAYING
var frames := 0

var _player: Node = null
var _guard: Node = null


## Seconds, derived from the frame count rather than accumulated.
## `Engine.physics_ticks_per_second` rather than a literal 60, because the
## trap suites run this project at 30 and 144 as well.
var elapsed_s: float:
	get:
		return float(frames) / float(Engine.physics_ticks_per_second)


func _ready() -> void:
	_find_actors()


## The player and the guard BY TYPE, from the top of whatever scene this is
## in - not by NodePath.
##
## `guard.gd` learned this the hard way and its comment says why:
## `get_tree().current_scene` is null for a scene a test instantiated
## itself, which is how every test in this repository builds its world. The
## same trap applies here, so the same walk is used.
func _find_actors() -> void:
	var root: Node = self
	while root.get_parent() != null and root.get_parent() != get_tree().root:
		root = root.get_parent()
	for node in _descendants(root):
		if node is Player and _player == null:
			_player = node
		elif node is Guard and _guard == null:
			_guard = node
	if _player != null and not _player.died.is_connected(_on_player_died):
		_player.died.connect(_on_player_died)
	if _guard != null and not _guard.died.is_connected(_on_guard_died):
		_guard.died.connect(_on_guard_died)


func _descendants(root: Node) -> Array[Node]:
	var out: Array[Node] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		out.append(node)
		for child in node.get_children():
			stack.append(child)
	return out


func _physics_process(_delta: float) -> void:
	if state != State.PLAYING:
		return
	frames += 1
	tick.emit(elapsed_s)


func _finish(to: State) -> void:
	if state != State.PLAYING:
		return
	state = to
	state_changed.emit(state)


func _on_player_died() -> void:
	_finish(State.LOST)


func _on_guard_died() -> void:
	_finish(State.CLEARED)


## Used by the retry path and by tests. A fresh run, same scene.
func restart() -> void:
	frames = 0
	state = State.PLAYING
	state_changed.emit(state)
