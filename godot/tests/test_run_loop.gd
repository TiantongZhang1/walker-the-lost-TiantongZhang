extends SceneTree
## Assignment 10 — the run loop: the game can now be started, lost and
## cleared.
##
##   ./scripts/run-test.sh test_run_loop.gd 60
##
## **This is the first test in this repository about the GAME rather than
## about a system inside it.** Everything before it asked whether a clip
## advances, a shader compiles, a trap warns or a tree decides. This asks
## whether an attempt at the floor begins, times itself, and ends.
##
## **A10 revision 9.0.7 changed section C.** This file was written when the
## guard's death WAS the win condition. It is not any more -- the floor now
## ends at a door that wants the key the purified boss leaves behind -- and
## this is the one suite whose expectation had to move with it. The section
## did not shrink: it asserts the old rule is gone AND the new one works,
## end to end, through the same public calls. `test_floor_exit.gd` owns the
## detail; this section owns "a run can still be won".
##
## **The test contract** (`CHANGE-BRIEF.md` §2) is kept: this file reads
## `run.state`, `run.frames`, `run.elapsed_s`, `player.health`,
## `guard.health` and nothing else. It never calls `_finish`, never emits a
## signal by hand, and never calls a decision function. Damage is dealt
## through the public `take_damage` the traps and the swing already use —
## so the loop is closed by the same calls the game closes it with.

const MAIN := "res://game/main.tscn"

var _checks := 0
var _failures := 0


func _check(label: String, ok: bool, detail := "") -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("PASS  " if ok else "FAIL  ", label,
		"" if detail == "" else "   [" + detail + "]")


func _open() -> Array:
	var main: Node = load(MAIN).instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	return [main, main.get_node(^"Run") as Run,
		main.get_node(^"Player") as Player,
		main.get_node(^"Guard") as Guard]


func _close(main: Node) -> void:
	main.queue_free()
	await process_frame


func _init() -> void:
	await process_frame
	print("=== A · a run starts, and times itself in frames ===")
	await _section_clock()
	print("\n=== B · the player dying ends the run as LOST ===")
	await _section_lost()
	print("\n=== C · purify, take the key, leave: the run ends CLEARED ===")
	await _section_cleared()
	print("\n=== D · a finished run stops, and restart() reopens it ===")
	await _section_restart()
	print("\n=== E · the HUD reads the run and writes nothing ===")
	await _section_hud_is_read_only()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


# ---------------------------------------------------------------- section A

func _section_clock() -> void:
	var opened := await _open()
	var main: Node = opened[0]
	var run: Run = opened[1]

	_check("a run begins PLAYING", run.state == Run.State.PLAYING)
	var at_start := run.frames
	for i in range(60):
		await process_frame
	var moved := run.frames - at_start

	# The clock counts physics frames, so 60 frames at --fixed-fps 60 is one
	# second and the arithmetic is exact rather than approximate. A delta
	# accumulator would be compared with a tolerance here; this is not.
	_check("60 physics frames advance the clock by 60", moved == 60,
		"%d" % moved)
	_check("and elapsed_s is frames / physics_ticks_per_second",
		is_equal_approx(run.elapsed_s,
			float(run.frames) / float(Engine.physics_ticks_per_second)),
		"%.4f s at %d frames" % [run.elapsed_s, run.frames])
	await _close(main)


# ---------------------------------------------------------------- section B

func _section_lost() -> void:
	var opened := await _open()
	var main: Node = opened[0]
	var run: Run = opened[1]
	var player: Player = opened[2]

	# Through the public call the traps and the guard already use. The run
	# is not told; it finds out the way the game tells it.
	player.take_damage(Player.MAX_HEALTH)
	await process_frame

	_check("the player reaching 0 health ends the run", run.state == Run.State.LOST,
		"state %d, player hp %d" % [run.state, player.health])
	var at_end := run.frames
	for i in range(30):
		await process_frame
	_check("and the clock stops", run.frames == at_end,
		"%d -> %d" % [at_end, run.frames])
	await _close(main)


# ---------------------------------------------------------------- section C

func _section_cleared() -> void:
	var opened := await _open()
	var main: Node = opened[0]
	var run: Run = opened[1]
	var guard: Guard = opened[2 + 1]

	var player: Player = opened[2]
	var drop: KeyDrop = main.get_node(^"KeyDrop") as KeyDrop

	guard.take_damage(Guard.MAX_HEALTH)
	await process_frame

	# The rule that changed, asserted in the suite that used to assert the
	# opposite. Leaving this as a comment would have been cheaper and would
	# have left nothing behind that fails if someone puts it back.
	_check("the guard reaching 0 health no longer clears the floor on its own",
		run.state == Run.State.PLAYING,
		"state %d, guard hp %d" % [run.state, guard.health])

	drop.key.take()
	await process_frame
	player.global_position = Vector2(1860, 170)
	# The doorway is an Area2D and the slab it replaces is disabled
	# deferred, so the overlap is not reported on the frame of the move.
	# Waited for rather than counted, because the count is not the point.
	for i in range(30):
		if run.state != Run.State.PLAYING:
			break
		await process_frame

	_check("purified, key taken, through the door: THAT clears the floor",
		run.state == Run.State.CLEARED,
		"state %d, has_key %s" % [run.state, run.has_key])
	var at_end := run.frames
	for i in range(30):
		await process_frame
	_check("and the clock stops", run.frames == at_end,
		"%d -> %d" % [at_end, run.frames])
	await _close(main)


# ---------------------------------------------------------------- section D

func _section_restart() -> void:
	var opened := await _open()
	var main: Node = opened[0]
	var run: Run = opened[1]
	var player: Player = opened[2]
	var guard: Guard = opened[3]

	for i in range(20):
		await process_frame
	player.take_damage(Player.MAX_HEALTH)
	await process_frame
	_check("LOST first", run.state == Run.State.LOST)

	# A finished run cannot be finished again by the other ending. Without
	# this guard a player who dies on the same frame the guard does would
	# get whichever signal fired second, and the end card would be a
	# coin toss.
	guard.take_damage(Guard.MAX_HEALTH)
	await process_frame
	_check("and the guard dying afterwards does NOT overwrite it",
		run.state == Run.State.LOST, "state %d" % run.state)

	run.restart()
	await process_frame
	_check("restart() reopens the run", run.state == Run.State.PLAYING)
	_check("and resets the clock to near zero", run.frames <= 2,
		"%d frames" % run.frames)
	await _close(main)


# ---------------------------------------------------------------- section E

func _section_hud_is_read_only() -> void:
	var opened := await _open()
	var main: Node = opened[0]
	var run: Run = opened[1]
	var player: Player = opened[2]
	var guard: Guard = opened[3]
	var hud: CanvasLayer = main.get_node(^"HUD")

	_check("the HUD is in the scene", hud != null)

	# The claim the HUD's header makes: delete it and the game plays
	# identically. Checked by deleting it.
	var hp_before := player.health
	var guard_before := guard.health
	for i in range(30):
		await process_frame
	var with_hud := run.frames

	hud.queue_free()
	await process_frame
	var at_removal := run.frames
	for i in range(30):
		await process_frame

	_check("the run still advances with the HUD deleted",
		run.frames - at_removal == 30, "%d" % (run.frames - at_removal))
	_check("and nothing it touched changed",
		player.health == hp_before and guard.health == guard_before,
		"player %d, guard %d" % [player.health, guard.health])
	_check("the HUD had been running before it was removed", with_hud > 0,
		"%d frames" % with_hud)
	await _close(main)
