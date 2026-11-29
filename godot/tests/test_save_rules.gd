extends SceneTree
## Assignment 10 — the save rules, and the isolation that was predicted
## before the feature existed.
##
##   ./scripts/run-test.sh test_save_rules.gd 60
##
## **Section A was written before `progress.gd` was.** `CHANGE-BRIEF.md`
## §6 predicted, in writing, that `test_guard_bt.gd` section E — which
## already kills the guard — would begin writing to the player's real
## `user://` the moment a save hook existed, unless saving was behind a
## flag that is off by default. That is Module 15's failure exactly. This
## section is the check that prediction asked for, and it runs first.
##
## Every other section exercises one row of `CHANGE-BRIEF.md` §3's table:
## missing, corrupt, newer-version, unwritable, and the round trip.
##
## **No section touches the real save.** Each one builds a `SaveFile` with
## a path under `user://test-saves/`, which this file creates and deletes
## itself, and section A asserts the real path is never created at all.

const MAIN := "res://game/main.tscn"
const SANDBOX := "user://test-saves"
const REAL_SAVE := "user://the_lost_save.json"

var _checks := 0
var _failures := 0


func _check(label: String, ok: bool, detail := "") -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("PASS  " if ok else "FAIL  ", label,
		"" if detail == "" else "   [" + detail + "]")


func _sandbox(name: String) -> String:
	DirAccess.make_dir_recursive_absolute(SANDBOX)
	return "%s/%s" % [SANDBOX, name]


func _write_raw(path: String, text: String) -> void:
	var handle := FileAccess.open(path, FileAccess.WRITE)
	handle.store_string(text)
	handle.close()


func _init() -> void:
	await process_frame
	print("=== A · the real save is never touched (predicted 2026-11-28) ===")
	await _section_isolation()
	print("\n=== B · round trip ===")
	_section_round_trip()
	print("\n=== C · missing ===")
	_section_missing()
	print("\n=== D · corrupt ===")
	_section_corrupt()
	print("\n=== E · a newer file is never overwritten ===")
	_section_newer()
	print("\n=== F · unwritable ===")
	_section_unwritable()
	print("\n=== G · a temporary file, then a rename ===")
	_section_atomic()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


# ---------------------------------------------------------------- section A
#
# The prediction, checked. Kill the guard in the real room with the project
# exactly as it ships, and assert that nothing appeared at the real path.

## The real file's bytes, or "" when there is none. Compared before and
## after, because EXISTENCE is not enough: once a real save exists — and
## one does on this machine, written by a human clearing the floor in
## 26.80 s on 2026-11-29 — an assertion that the file "was not created"
## is true no matter what a test writes into it. A green check for the
## wrong reason, which is this repository's most repeated fault.
func _real_save_bytes() -> String:
	if not FileAccess.file_exists(REAL_SAVE):
		return ""
	var handle := FileAccess.open(REAL_SAVE, FileAccess.READ)
	if handle == null:
		return "<unreadable>"
	var text := handle.get_as_text()
	handle.close()
	return text


func _section_isolation() -> void:
	var existed_before := FileAccess.file_exists(REAL_SAVE)
	var bytes_before := _real_save_bytes()

	var main: Node = load(MAIN).instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var progress: Progress = main.get_node(^"Progress") as Progress
	var guard: Guard = main.get_node(^"Guard") as Guard
	var run: Run = main.get_node(^"Run") as Run

	_check("the room ships with a Progress node", progress != null)
	_check("and its save_path is empty, which means never write",
		progress != null and progress.save_path == "",
		"'%s'" % (progress.save_path if progress != null else "<none>"))

	# A10 revision 9.0.7: clearing the floor is three steps now, not one.
	# The save hook fires on CLEARED and CLEARED is the door's to give.
	var player: Player = main.get_node(^"Player") as Player
	var drop: KeyDrop = main.get_node(^"KeyDrop") as KeyDrop
	guard.take_damage(Guard.MAX_HEALTH)
	await process_frame
	drop.key.take()
	await process_frame
	player.global_position = Vector2(1860, 170)
	for i in range(30):
		await process_frame

	_check("the floor cleared, so the save hook really did fire",
		run.state == Run.State.CLEARED, "state %d" % run.state)
	_check("the best is tracked in memory", progress.best_s >= 0.0,
		"%.3f s" % progress.best_s)
	_check("and the REAL save file was not created",
		FileAccess.file_exists(REAL_SAVE) == existed_before,
		"existed before: %s, exists now: %s"
		% [existed_before, FileAccess.file_exists(REAL_SAVE)])
	# The one that actually bites once a real save exists.
	_check("nor altered — byte for byte",
		_real_save_bytes() == bytes_before,
		"%d bytes before, %d after"
		% [bytes_before.length(), _real_save_bytes().length()])

	main.queue_free()
	await process_frame


# ---------------------------------------------------------------- section B

func _section_round_trip() -> void:
	var path := _sandbox("round_trip.json")
	DirAccess.remove_absolute(path)
	var file := SaveFile.new(path)

	var wrote := file.save_best(12.5)
	_check("a best writes", wrote.ok(), wrote.message)

	var read := SaveFile.new(path).load_best()
	_check("and reads back", read.ok() and is_equal_approx(read.best_s, 12.5),
		"%.3f" % read.best_s)
	DirAccess.remove_absolute(path)


# ---------------------------------------------------------------- section C

func _section_missing() -> void:
	var path := _sandbox("not_here.json")
	DirAccess.remove_absolute(path)
	var result := SaveFile.new(path).load_best()
	_check("a missing file is MISSING, not an error",
		result.status == SaveFile.Status.MISSING, result.message)
	_check("and reports no best", result.best_s < 0.0, "%.1f" % result.best_s)


# ---------------------------------------------------------------- section D

func _section_corrupt() -> void:
	var cases := {
		"not json at all {{{": "unparseable",
		"[1, 2, 3]": "a JSON array, not an object",
		'{"best_guard_clear_s": 3.0}': "no version field",
		'{"version": 1, "best_guard_clear_s": "fast"}': "best is a string",
		'{"version": 1, "best_guard_clear_s": -4.0}': "best is negative",
	}
	for text in cases:
		var path := _sandbox("corrupt.json")
		_write_raw(path, text)
		var result := SaveFile.new(path).load_best()
		_check("CORRUPT: %s" % cases[text],
			result.status == SaveFile.Status.CORRUPT,
			"got status %d — %s" % [result.status, result.message])
		DirAccess.remove_absolute(path)


# ---------------------------------------------------------------- section E
#
# Rule 1, in both directions. Module 15's agent read `level` before
# `version` and destroyed a newer save; this asserts the refusal on the way
# in AND on the way out, because "whatever else changed" includes a caller
# that is sure it should write.

func _section_newer() -> void:
	var path := _sandbox("newer.json")
	var future := '{"version": %d, "best_guard_clear_s": 1.0}' % (
		SaveFile.CURRENT_VERSION + 1)
	_write_raw(path, future)

	var read := SaveFile.new(path).load_best()
	_check("reading a newer file reports NEWER",
		read.status == SaveFile.Status.NEWER, read.message)
	_check("and hands back no best", read.best_s < 0.0)

	var wrote := SaveFile.new(path).save_best(0.5)
	_check("and writing over it REFUSES",
		wrote.status == SaveFile.Status.NEWER, wrote.message)

	var after := FileAccess.open(path, FileAccess.READ).get_as_text()
	_check("the newer file is byte-identical afterwards", after == future)
	DirAccess.remove_absolute(path)


# ---------------------------------------------------------------- section F

func _section_unwritable() -> void:
	# A directory that does not exist and is not created for us.
	var path := "user://test-saves/no-such-dir/deeper/save.json"
	var result := SaveFile.new(path).save_best(1.0)
	_check("an unwritable path reports UNWRITABLE, not a crash",
		result.status == SaveFile.Status.UNWRITABLE, result.message)

	var no_path := SaveFile.new("").save_best(1.0)
	_check("and no path at all writes nothing",
		no_path.status == SaveFile.Status.NO_PATH, no_path.message)


# ---------------------------------------------------------------- section G
#
# Rule 4. The point of the temporary file is that the real one is never
# half-written, so the check is that the temporary is gone afterwards --
# a leftover `.tmp` means the rename did not happen and the next crash
# leaves two files.

func _section_atomic() -> void:
	var path := _sandbox("atomic.json")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + SaveFile.TMP_SUFFIX)

	var result := SaveFile.new(path).save_best(7.25)
	_check("the write succeeded", result.ok(), result.message)
	_check("the real file exists", FileAccess.file_exists(path))
	_check("and no .tmp was left behind",
		not FileAccess.file_exists(path + SaveFile.TMP_SUFFIX))
	DirAccess.remove_absolute(path)
