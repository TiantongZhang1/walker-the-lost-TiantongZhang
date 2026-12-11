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

## **Section A changed on 2026-12-11 and `CHANGE-BRIEF.md` §9.0.13 says
## why.** The author asked for two options on the title screen -- new game
## and continue -- so the menu has three buttons where it had two, and a
## section asserting a two-button menu was asserting the old menu. The
## focus assertion is kept and widened; nothing was deleted.
##
## **Section E writes, so it writes somewhere else.** The menu's
## `save_path` is a variable now: until NEW GAME existed this scene only
## ever read the save, and §3 rule 5 stops being a formality the moment a
## button on the title screen can erase a roster.

const MAIN := "res://game/main.tscn"
const MENU := "res://game/menu.tscn"
## A path of this suite's own. Never `the_lost_save.json`.
const TEST_SAVE := "user://test_menu_save.json"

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
	if path == MENU:
		scene.save_path = TEST_SAVE
	root.add_child(scene)
	await process_frame
	await process_frame
	return scene


func _wipe() -> void:
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))



func _close(scene: Node) -> void:
	paused = false
	scene.queue_free()
	await process_frame


func _init() -> void:
	await process_frame
	_wipe()
	print("=== A · the menu opens with focus on the right button ===")
	await _section_menu_focus()
	print("\n=== B · pause stops the guard deciding (predicted 2026-11-28) ===")
	await _section_pause_stops_the_world()
	print("\n=== C · a finished run pauses the world behind its card ===")
	await _section_end_card()
	print("\n=== D · every control carries an accessible name ===")
	await _section_accessible_names()
	print("\n=== E · NEW GAME empties the hall and asks first ===")
	await _section_new_game()
	_wipe()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


# ---------------------------------------------------------------- section A

func _section_menu_focus() -> void:
	_wipe()
	SaveFile.new(TEST_SAVE).save_rescued([0] as Array[int])
	var menu: Node = await _open(MENU)
	# grab_focus is deferred, so the frame it lands on is the one after the
	# two _open already waited. One more.
	await process_frame

	var cont: Button = menu.get_node(^"Rows/Continue")
	var new_game: Button = menu.get_node(^"Rows/NewGame")
	var quit_button: Button = menu.get_node(^"Rows/Quit")

	_check("the project's main scene IS the menu",
		ProjectSettings.get_setting("application/run/main_scene") == MENU,
		str(ProjectSettings.get_setting("application/run/main_scene")))
	_check("with something to continue, CONTINUE has focus at the start",
		cont.has_focus(),
		"focus owner: %s" % str(menu.get_viewport().gui_get_focus_owner()))
	_check("and the three buttons are a ring, downward",
		cont.focus_neighbor_bottom == NodePath("../NewGame")
			and new_game.focus_neighbor_bottom == NodePath("../Quit")
			and quit_button.focus_neighbor_bottom == NodePath("../Continue"))
	_check("and a ring upward, which is the same ring read backwards",
		quit_button.focus_neighbor_top == NodePath("../NewGame")
			and new_game.focus_neighbor_top == NodePath("../Continue")
			and cont.focus_neighbor_top == NodePath("../Quit"))
	_check("the menu reads the save and says something about it",
		not (menu.get_node(^"Rows/Best") as Label).text.is_empty(),
		(menu.get_node(^"Rows/Best") as Label).text)
	await _close(menu)

	# **The default action on an untouched file is not "erase it".** A
	# title screen that opens with CONTINUE focused and nothing to
	# continue teaches the player that the top button is the one to press,
	# and that is the wrong lesson to have learned the first time they
	# come back to a save they care about.
	_wipe()
	var fresh: Node = await _open(MENU)
	await process_frame
	_check("with nothing to continue, NEW GAME has focus instead",
		(fresh.get_node(^"Rows/NewGame") as Button).has_focus(),
		"focus owner: %s" % str(fresh.get_viewport().gui_get_focus_owner()))
	_check("and the menu says there is no clear yet",
		(fresh.get_node(^"Rows/Best") as Label).text == "no clear yet",
		(fresh.get_node(^"Rows/Best") as Label).text)
	await _close(fresh)
	_wipe()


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
	for path in [^"Rows/Continue", ^"Rows/NewGame", ^"Rows/Quit"]:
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


# ---------------------------------------------------------------- section E
#
# The author's instruction for this run: two options on the title screen,
# new game and continue. NEW GAME is the only destructive button in this
# project, so it asks once, and what it erases is named rather than
# implied.
#
# **Nothing here changes scene**, for the reason the header gives:
# `new_game()` ends in `change_scene_to_file`, which would tear down the
# tree this test is standing in. The arming half is driven through the
# real method; the erasing half is checked through the FILE.

func _section_new_game() -> void:
	_wipe()
	var file := SaveFile.new(TEST_SAVE)
	file.save_best(12.5)
	file.save_rescued([0] as Array[int])
	var before := file.load_best()
	_check("the test save has a best and somebody home",
		before.best_s > 0.0 and before.rescued.size() == 1,
		"%.2f s, %s" % [before.best_s, str(before.rescued)])

	var menu: Node = await _open(MENU)
	await process_frame
	var button: Button = menu.get_node(^"Rows/NewGame")
	var note: Label = menu.get_node(^"Rows/Note")

	_check("NEW GAME starts unarmed", not menu.confirming())
	_check("and its note is hidden", not note.visible)
	_check("and it reads NEW GAME", button.text == menu.NEW_GAME_TEXT,
		button.text)

	menu.new_game()
	_check("one press arms it instead of erasing anything",
		menu.confirming())
	_check("the button asks", button.text == menu.CONFIRM_TEXT, button.text)
	_check("and the note says what goes and what stays",
		note.visible and note.text == menu.CONFIRM_NOTE, note.text)
	var armed := SaveFile.new(TEST_SAVE).load_best()
	_check("THE FILE IS UNTOUCHED BY THE FIRST PRESS",
		armed.rescued == before.rescued and armed.best_s == before.best_s,
		"%.2f s, %s" % [armed.best_s, str(armed.rescued)])

	# Pushed at the viewport rather than through `Input.parse_input_event`.
	# Both reach `_unhandled_input` in a real game; only one of them does
	# so inside a `SceneTree` script, and this suite found out which.
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	root.get_viewport().push_input(esc)
	await process_frame
	_check("ESC backs out of the question", not menu.confirming())
	_check("and the button goes back to reading NEW GAME",
		button.text == menu.NEW_GAME_TEXT, button.text)
	_check("and the note goes away", not note.visible)

	# Arrowing away backs out too. `focus_exited` is wired to the same
	# disarm, so a player who changes their mind does not have to know
	# that ESC was the way to.
	button.grab_focus()
	await process_frame
	menu.new_game()
	_check("armed again, with the button focused", menu.confirming())
	(menu.get_node(^"Rows/Quit") as Button).grab_focus()
	await process_frame
	_check("arrowing off the button also backs out", not menu.confirming())
	await _close(menu)

	# The erase itself, through the door the second press uses.
	var wrote := SaveFile.new(TEST_SAVE).erase_rescued()
	_check("the erase door reports OK", wrote.status == SaveFile.Status.OK,
		wrote.message)
	var after := SaveFile.new(TEST_SAVE).load_best()
	_check("THE HALL IS EMPTY", after.rescued.is_empty(), str(after.rescued))
	_check("AND THE BEST CLEAR SURVIVED IT",
		absf(after.best_s - before.best_s) < 0.001, "%.2f s" % after.best_s)
	_check("the file is still readable", after.status == SaveFile.Status.OK,
		after.message)

	# The other door must still MERGE, or `Progress.record_rescue` could
	# lose somebody. One file, two doors, opposite jobs -- §7.5 is
	# [decided] that "purified bosses stay purified", which is a rule
	# about dying and not a rule about starting over.
	SaveFile.new(TEST_SAVE).save_rescued([1] as Array[int])
	SaveFile.new(TEST_SAVE).save_rescued([2] as Array[int])
	var merged := SaveFile.new(TEST_SAVE).load_best()
	var want: Array[int] = [1, 2]
	_check("save_rescued still merges and never removes",
		merged.rescued == want, str(merged.rescued))
	_check("while erase_rescued replaces",
		SaveFile.new(TEST_SAVE).erase_rescued().rescued.is_empty())
	_wipe()
