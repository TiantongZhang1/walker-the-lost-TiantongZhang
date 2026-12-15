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
## The player picked the floor's key up. The door listens to this; nothing
## else needs to.
signal key_taken
## Gold changed. The HUD listens to this; nothing else needs to.
signal gold_changed(total: int)

enum State { PLAYING, CLEARED, LOST }

## [b]Which of the design document's four predecessors this floor's boss
## is.[/b] §2: four lost adventurers, one per floor; §7.1: the Shrine shows
## four reserved places from the first minute. `main.tscn` is floor one, so
## this is 0 there, and it is exported rather than assumed because the
## whole point of the Shrine is that the OTHER three places stay empty.
##
## It is on `Run` because clearing the floor is what rescues them, and
## `Run` is the file that owns what clearing the floor means.
@export var predecessor_index: int = 0

## Read by tests and by the HUD. Never written from outside this file.
var state: State = State.PLAYING
var frames := 0
## Read by the HUD and the door. Written by [method take_key] only.
var has_key := false
## [b]Gold has nothing to spend it on yet, and that is said rather than
## hidden.[/b] §7.2 of the design document makes gold one of three
## resources and says it "is only earned in the dungeon and only spent in
## the Shrine", and the Shrine does not exist. So this counter is the
## earning half of a loop whose other half is not built: it goes up, it
## survives a floor, and `restart()` zeroes it. Written by
## [method add_gold] only.
var gold := 0

var _player: Node = null
var _guard: Node = null
var _door: Node = null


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
		# **The BOSS, not the first `Guard` in tree order.** A10 run 15
		# put minions in the approach and they are the same class; a
		# floor that ended when the first small one fell would end
		# about four seconds in. `is_boss` defaults to true, so every
		# hand-built world in this repository still means what it meant.
		elif node is Guard and (node as Guard).is_boss and _guard == null:
			_guard = node
		elif node is FloorDoor and _door == null:
			_door = node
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


## [b]A10: the guard falling is no longer the end of the floor, when the
## floor has a way out of it.[/b]
##
## The design document's flow is `boss fight -> drops the KEY -> player
## returns`, so the reward is the key and the key is for the door. Clearing
## on the last hit skipped both: the card came up over the body and the
## east third of the room was never entered.
##
## [b]Why this is asked of the SCENE and not of a flag.[/b] Every test
## world in this repository is hand-built, and none of them has a door --
## `test_guard_bt.gd` section E kills the guard in a room containing a
## guard, a player and a floor, and has every right to expect that to end
## the run. A boolean would have to be set correctly in each of them. The
## scene already answers the question: a floor with an exit is cleared by
## LEAVING it, and a floor with no exit is cleared when the thing standing
## in it falls. `main.tscn` is the only scene with a door, and it is the
## only scene whose ending changed.
func _on_guard_died() -> void:
	if _door != null:
		return                      # `FloorDoor` owns the ending now
	_finish(State.CLEARED)


## The player walked over the key. Called by `key_drop.gd`, which brokers
## it, so that neither the key nor this file has to know the other exists.
func take_key() -> void:
	if has_key or state != State.PLAYING:
		return
	has_key = true
	key_taken.emit()


## The player walked over a coin. Called by `chest.gd`, which brokers it,
## so that neither the coin nor this file has to know the other exists --
## the same arrangement `key_drop.gd` makes for the key.
func add_gold(amount: int) -> void:
	if amount <= 0 or state != State.PLAYING:
		return
	gold += amount
	gold_changed.emit(gold)


## The player walked through the open door. Called by `floor_door.gd`.
##
## It re-checks the key rather than trusting the door, because "the run
## ends when the player holds the key and reaches the exit" is a rule about
## the run and this is the file that owns the run's rules.
func exit_floor() -> void:
	if not has_key:
		return
	_finish(State.CLEARED)


## Used by the retry path and by tests. A fresh run, same scene.
##
## [b]It re-locks the door.[/b] The shipped retry path is
## `Overlay.retry()`, which reloads the scene and so rebuilds the door
## locked anyway -- but this method exists for the paths that do NOT, and a
## restarted run that still holds a key is a run that can be cleared by
## walking twelve pixels east.
func restart() -> void:
	frames = 0
	state = State.PLAYING
	has_key = false
	# **Gold goes back to zero, and that is the design document's rule, not
	# a convenience.** §10: "Death handler -- zeroes gold, keeps everything
	# else." A retry is the only kind of death this game has.
	gold = 0
	if _door != null:
		_door.relock()
	gold_changed.emit(gold)
	state_changed.emit(state)
