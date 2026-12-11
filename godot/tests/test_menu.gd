extends SceneTree
## Assignment 10 — the front door, and the pause that `CHANGE-BRIEF.md` §6
## predicted would not work.
##
##   ./scripts/run-test.sh test_menu.gd 60
##
## A10 asks for *"start, play, pause and quit by keyboard alone, with focus
## set on start"* and *"controls that carry accessible names"*. Sections A
## and D are those two sentences.
##
## **Section B is the predicted failure.** `CHANGE-BRIEF.md` §6, written
## before any of this existed:
##
##   > *The guard keeps deciding while the game is paused. `process_mode`
##   > has never been set on anything in this project. Check: pause, step
##   > 60 physics frames, assert `guard.decisions` did not move; unpause,
##   > assert it resumes.*
##
## That is section B, verbatim, including the unpause half — a pause that
## never ends is not a pause.
##
## **Nothing here changes scene.** `change_scene_to_file` inside a
## `SceneTree` test tears down the tree the test is standing in. The two
## scene-changing doors (`retry`, `to_menu`) are asserted to EXIST and to
## be reachable from the focused button; that they land on the right scene
## is a HUMAN CHECK and is listed as one.

const MAIN := "res://game/main.tscn"
const MENU := "res://game/menu.tscn"

var _checks := 0
var _failures := 0


func _check(label: String, ok: bool, detail := "") -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("PASS  " if ok else "FAIL  ", label,
		"" if detail == "" else "   [" + detail + "]")


func _open(path: String) -> Node:
	var scene: Node = load(path).instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	return scene


func _close(scene: Node) -> void:
	paused = false
	scene.queue_free()
	await process_frame


func _init() -> void:
	await process_frame
	print("=== A · the menu opens with focus on START ===")
	await _section_menu_focus()
	print("\n=== B · pause stops the guard deciding (predicted 2026-11-28) ===")
	await _section_pause_stops_the_world()
	print("\n=== C · a finished run pauses the world behind its card ===")
	await _section_end_card()
	print("\n=== D · every control carries an accessible name ===")
	await _section_accessible_names()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


# ---------------------------------------------------------------- section A

func _section_menu_focus() -> void:
	var menu: Node = await _open(MENU)
	# grab_focus is deferred, so the frame it lands on is the one after the
	# two _open already waited. One more.
	await process_frame

	var start: Button = menu.get_node(^"Rows/Start")
	var quit_button: Button = menu.get_node(^"Rows/Quit")

	_check("the project's main scene IS the menu",
		ProjectSettings.get_setting("application/run/main_scene") == MENU,
		str(ProjectSettings.get_setting("application/run/main_scene")))
	_check("START has focus when the scene starts", start.has_focus(),
		"focus owner: %s" % str(menu.get_viewport().gui_get_focus_owner()))
	_check("and the two buttons are each other's up/down neighbours",
		start.focus_neighbor_bottom == NodePath("../Quit")
			and quit_button.focus_neighbor_top == NodePath("../Start"))
	_check("the menu reads the save and says something about it",
		not (menu.get_node(^"Rows/Best") as Label).text.is_empty(),
		(menu.get_node(^"Rows/Best") as Label).text)
	await _close(menu)


# ---------------------------------------------------------------- section B
#
# The prediction, verbatim.

func _section_pause_stops_the_world() -> void:
	var main: Node = await _open(MAIN)
	var guard: Guard = main.get_node(^"Guard") as Guard
	var run: Run = main.get_node(^"Run") as Run
	var overlay: CanvasLayer = main.get_node(^"Overlay") as CanvasLayer

	# Let it get going, so "did not move" means something.
	for i in range(30):
		await process_frame
	_check("the guard is deciding before the pause", guard.decisions > 0,
		"%d decisions" % guard.decisions)

	overlay.call("pause")
	await process_frame
	var decisions_at_pause := guard.decisions
	var frames_at_pause := run.frames
	for i in range(60):
		await process_frame

	_check("the guard does not decide while paused",
		guard.decisions == decisions_at_pause,
		"%d -> %d over 60 frames" % [decisions_at_pause, guard.decisions])
	_check("and the run clock does not advance either",
		run.frames == frames_at_pause,
		"%d -> %d" % [frames_at_pause, run.frames])
	_check("the overlay itself keeps processing while paused",
		overlay.process_mode == Node.PROCESS_MODE_ALWAYS)

	overlay.call("resume")
	for i in range(30):
		await process_frame
	_check("unpausing resumes the guard",
		guard.decisions > decisions_at_pause,
		"%d -> %d" % [decisions_at_pause, guard.decisions])
	_check("and the clock", run.frames > frames_at_pause,
		"%d -> %d" % [frames_at_pause, run.frames])
	await _close(main)


# ---------------------------------------------------------------- section C

func _section_end_card() -> void:
	var main: Node = await _open(MAIN)
	var guard: Guard = main.get_node(^"Guard") as Guard
	var overlay: CanvasLayer = main.get_node(^"Overlay") as CanvasLayer
	var panel: PanelContainer = overlay.get_node(^"Panel")
	var primary: Button = overlay.get_node(^"Panel/Rows/Primary")

	# The room ships inert; `main.gd` turns this on in a real run and so
	# does this section, because it is the thing being checked.
	overlay.set("pauses_on_end", true)

	_check("no panel while playing", not panel.visible)

	# A10 revision 9.0.7: the card comes up when the RUN ends, and the run
	# now ends at the door. The three lines are the floor's whole ending.
	var player: Player = main.get_node(^"Player") as Player
	var drop: KeyDrop = main.get_node(^"KeyDrop") as KeyDrop
	guard.take_damage(Guard.MAX_HEALTH)
	await process_frame
	drop.key.take()
	await process_frame
	player.global_position = Vector2(1860, 170)
	for i in range(30):
		if panel.visible:
			break
		await process_frame

	_check("clearing the floor shows the card", panel.visible)
	_check("the world is paused behind it", paused)
	# **A10 revision 9.0.10, and the second time this suite's expectation
	# has moved with the game.** This is the CLEARED card, and it used to
	# offer "TRY AGAIN" -- the card arguing with the floor you just beat.
	# The design document's flow chart gives a cleared floor exactly one
	# arrow and it goes home: "player returns to the Shrine; the hall has
	# one more person." The retry still exists and is still asserted; it
	# is what the LOST card leads with, which is the branch of the same
	# chart that says "floor resets".
	_check("a cleared floor leads home", primary.text == "TO THE SHRINE",
		primary.text)
	_check("the retry door still exists", overlay.has_method("retry"))
	_check("as does the way back to the menu", overlay.has_method("to_menu"))
	_check("and the way to the hall", overlay.has_method("to_shrine"))
	_check("the card took focus", primary.has_focus(),
		"focus owner: %s" % str(main.get_viewport().gui_get_focus_owner()))
	await _close(main)


# ---------------------------------------------------------------- section D
#
# `draw_string` has no accessible name; a Button does. A10 gives this three
# points of its own, so it is asserted rather than assumed.

func _section_accessible_names() -> void:
	var menu: Node = await _open(MENU)
	for path in [^"Rows/Start", ^"Rows/Quit"]:
		var button: Button = menu.get_node(path)
		_check("menu %s has an accessible name" % str(path),
			not button.accessibility_name.is_empty(),
			button.accessibility_name)
	await _close(menu)

	var main: Node = await _open(MAIN)
	var overlay: CanvasLayer = main.get_node(^"Overlay") as CanvasLayer
	overlay.call("pause")
	await process_frame
	for path in [^"Panel/Rows/Primary", ^"Panel/Rows/Secondary"]:
		var button: Button = overlay.get_node(path)
		_check("overlay %s has an accessible name" % str(path),
			not button.accessibility_name.is_empty(),
			button.accessibility_name)
	await _close(main)
