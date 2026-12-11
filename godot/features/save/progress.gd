class_name Progress
extends Node

## What survives a restart, and the node that decides when to write it.
##
## [b]`save_path` is empty by default, and empty means never write.[/b]
## This node sits in `main.tscn`, so every test in this repository that
## instantiates the room gets one — including `test_guard_bt.gd` section E,
## which kills the guard. `CHANGE-BRIEF.md` §6 predicted in writing that
## that section would start writing to the player's real `user://` the
## moment a save hook existed. It does not, because the hook is off until
## somebody names a path, and the only thing that names one is a real
## windowed run (`main.gd`).
##
## That prediction is the whole reason this node is shaped this way, and
## `test_save_rules.gd` section A is the check that was written before the
## feature.
##
## [b]The second guard is the renderer.[/b] Even with a path set, a
## headless session refuses to write. `main.gd` already distinguishes the
## two — it has since Assignment 5, for the renderer check — and every
## test in this project is headless. This is a backstop, not the rule; the
## rule is the empty path.
##
## [b]It writes nothing to the game.[/b] It listens to `Run.state_changed`
## and reads `Run.elapsed_s`. Delete it and the floor still clears.

signal best_changed(best_s: float)
## One more person is standing in the Shrine. The hall listens to the save
## file rather than to this, because it is a different scene -- but a test
## and a future in-floor cue can listen here.
signal rescued_changed(rescued: Array[int])

## Set by `main.gd` in a real windowed run, and by a test that wants to
## write somewhere of its own. Empty means: read nothing, write nothing.
var save_path := "":
	set(value):
		save_path = value
		_file = SaveFile.new(value)
		_reload()

## -1.0 means "no best recorded". Read by the HUD and by tests.
var best_s := -1.0
## Which predecessors are home. Read by tests; the Shrine reads the FILE,
## because it is a scene this node has never been in.
var rescued: Array[int] = []
## The last thing the save layer said, verbatim. Shown in the menu and read
## by tests, so a failure is visible rather than swallowed.
var last_message := "no save path set"

var _file: SaveFile = SaveFile.new("")
var _run: Run = null


func _ready() -> void:
	_run = _find_run()
	if _run != null and not _run.state_changed.is_connected(_on_state_changed):
		_run.state_changed.connect(_on_state_changed)


func _find_run() -> Run:
	var root: Node = self
	while root.get_parent() != null and root.get_parent() != get_tree().root:
		root = root.get_parent()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Run:
			return node
		for child in node.get_children():
			stack.append(child)
	return null


## RULE 3: a failure warns and leaves the game playable. Every branch here
## ends with the game running.
func _reload() -> void:
	var result := _file.load_best()
	last_message = result.message
	best_s = result.best_s if result.status == SaveFile.Status.OK else -1.0
	rescued = result.rescued.duplicate()
	rescued_changed.emit(rescued)
	if result.status not in [SaveFile.Status.OK, SaveFile.Status.MISSING,
			SaveFile.Status.NO_PATH]:
		push_warning("[save] %s" % result.message)
	best_changed.emit(best_s)


func _on_state_changed(to: Run.State) -> void:
	if to != Run.State.CLEARED:
		return
	# **The rescue is recorded before the time is.** They are two writes to
	# one file and either can fail; the one that matters is the person. A
	# best time is a number on a menu, and the document is explicit that
	# the real progress bar is "how many people are standing in the room
	# you come home to" -- so if only one write survives, it is that one.
	record_rescue(_run.predecessor_index)
	record_clear(_run.elapsed_s)


## This floor's predecessor is home. Permanent: the document says
## "Purified bosses stay purified; nobody has to be rescued twice."
##
## Same two guards as [method record_clear], in the same order and for the
## same reasons: an empty path writes nothing, and a headless session
## writes nothing even with one. `CHANGE-BRIEF.md` §6 predicted a suite
## quietly writing to the player's real `user://` the moment a save hook
## existed; this is a second hook and it gets the same treatment rather
## than a new argument.
func record_rescue(index: int) -> void:
	if index < 0 or index >= SaveFile.PREDECESSOR_COUNT or index in rescued:
		return
	rescued.append(index)
	rescued.sort()
	rescued_changed.emit(rescued)
	if save_path == "" or DisplayServer.get_name() == "headless":
		return
	var result := _file.save_rescued(rescued)
	last_message = result.message
	if not result.ok():
		push_warning("[save] %s" % result.message)


## Public so the retry path and the tests can use the same door.
func record_clear(seconds: float) -> void:
	if best_s >= 0.0 and seconds >= best_s:
		return                                  # not a best; nothing to do
	if save_path == "":
		# The primary rule. A run with no path still TRACKS the best in
		# memory, so the end card can say "new best" in a session that
		# never persists; it simply does not reach a disk.
		best_s = seconds
		best_changed.emit(best_s)
		return
	if DisplayServer.get_name() == "headless":
		last_message = "headless session; nothing written"
		best_s = seconds
		best_changed.emit(best_s)
		return

	var result := _file.save_best(seconds)
	last_message = result.message
	if result.ok():
		best_s = seconds
	else:
		push_warning("[save] %s" % result.message)
	best_changed.emit(best_s)
