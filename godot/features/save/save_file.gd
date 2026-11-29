class_name SaveFile
extends RefCounted

## The save file, and the five rules `CHANGE-BRIEF.md` §3 wrote before this
## file existed.
##
## [b]It is a RefCounted with a path, not a singleton.[/b] There is no
## autoload and no hard-coded `user://` anywhere in it. A caller supplies
## the path; a caller that supplies nothing gets a loader that reads
## nothing and a saver that writes nothing. That is the primary defence the
## course asks for — *"the save path is injectable, a test-mode session
## saves nothing unless the test sets a path"* — and it is in the code
## rather than in an environment variable, because an environment variable
## is a thing somebody has to remember.
##
## The five rules, each with the failure it exists to prevent:
##
## 1. [b]Read `version` before any other field.[/b] A file whose version is
##    greater than ours is never overwritten, whatever else changed.
##    Module 15's agent read `level` first and destroyed a newer save.
## 2. [b]Validate the whole file before changing live state.[/b] Parse,
##    check the version, check every field's type, and only then hand back
##    a value. A half-read file never half-updates the game.
## 3. [b]Warn and stay playable on any failure.[/b] Every path below
##    returns a `Result`; none of them pushes an error that stops a scene.
## 4. [b]Write a temporary file, then rename it over the old one.[/b] A
##    crash mid-write leaves the previous file intact.
## 5. [b]Never touch the player's real save from a test.[/b] Rule 1 of this
##    class — no path, no write — is what enforces it.

const CURRENT_VERSION := 1
const TMP_SUFFIX := ".tmp"

enum Status {
	OK,          ## read and valid, or written
	MISSING,     ## no file; not an error, just a first run
	CORRUPT,     ## unparseable, or a field of the wrong type
	NEWER,       ## written by a later version of the game
	UNWRITABLE,  ## the path cannot be opened for writing
	NO_PATH,     ## nobody supplied one. Reads nothing, writes nothing.
}


class Result:
	extends RefCounted
	var status: SaveFile.Status
	var best_s: float = -1.0   ## -1.0 means "no best recorded"
	var message := ""

	func _init(p_status: SaveFile.Status, p_best := -1.0, p_message := "") -> void:
		status = p_status
		best_s = p_best
		message = p_message

	func ok() -> bool:
		return status == SaveFile.Status.OK


var path := ""


func _init(p_path := "") -> void:
	path = p_path


## Rule 1 and rule 2. Returns a Result and never raises; the caller decides
## what to do with a status that is not OK, and every one of them is
## survivable.
func load_best() -> Result:
	if path == "":
		return Result.new(Status.NO_PATH, -1.0,
			"no save path was set, so nothing was read")
	if not FileAccess.file_exists(path):
		return Result.new(Status.MISSING, -1.0, "no save file yet")

	var handle := FileAccess.open(path, FileAccess.READ)
	if handle == null:
		return Result.new(Status.CORRUPT, -1.0,
			"could not open %s for reading" % path)
	var text := handle.get_as_text()
	handle.close()

	# `JSON.parse_string` PUSHES an engine error on malformed input, which
	# lands in the wrapper's log as `ERROR: Parse JSON failed` on a test
	# whose whole purpose is to feed it malformed input. Assignment 10 asks
	# that any other ERROR: line be listed and explained; the better answer
	# is for a handled, expected condition not to print one at all.
	# `JSON.new().parse()` returns the code instead of raising it.
	var reader := JSON.new()
	if reader.parse(text) != OK:
		return Result.new(Status.CORRUPT, -1.0,
			"line %d: %s" % [reader.get_error_line(), reader.get_error_message()])
	var parsed: Variant = reader.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return Result.new(Status.CORRUPT, -1.0, "not a JSON object")

	# RULE 1, and it is the first thing that happens to the parsed data.
	var version: Variant = parsed.get("version")
	if typeof(version) != TYPE_FLOAT and typeof(version) != TYPE_INT:
		return Result.new(Status.CORRUPT, -1.0, "no usable version field")
	if int(version) > CURRENT_VERSION:
		return Result.new(Status.NEWER, -1.0,
			"save is version %d, this build understands %d"
			% [int(version), CURRENT_VERSION])

	# RULE 2: everything else is checked before anything is handed back.
	var best: Variant = parsed.get("best_guard_clear_s")
	if best == null:
		return Result.new(Status.OK, -1.0, "no best recorded yet")
	if typeof(best) != TYPE_FLOAT and typeof(best) != TYPE_INT:
		return Result.new(Status.CORRUPT, -1.0,
			"best_guard_clear_s is not a number")
	if float(best) < 0.0 or not is_finite(float(best)):
		return Result.new(Status.CORRUPT, -1.0,
			"best_guard_clear_s is %s" % str(best))

	return Result.new(Status.OK, float(best))


## Rules 1, 3 and 4. Refuses to write over a newer file even though the
## caller asked, because "whatever else changed" includes the caller being
## sure.
func save_best(best_s: float) -> Result:
	if path == "":
		return Result.new(Status.NO_PATH, -1.0,
			"no save path was set, so nothing was written")

	# RULE 1 again, on the way OUT. A file that appeared since the game
	# started -- a second copy of the game, a cloud sync -- is still newer.
	if FileAccess.file_exists(path):
		var existing := load_best()
		if existing.status == Status.NEWER:
			return Result.new(Status.NEWER, -1.0, existing.message)

	var payload := {
		"version": CURRENT_VERSION,
		"best_guard_clear_s": best_s,
		"written_at": Time.get_datetime_string_from_system(true),
	}

	# RULE 4: temporary file first.
	var tmp := path + TMP_SUFFIX
	var handle := FileAccess.open(tmp, FileAccess.WRITE)
	if handle == null:
		return Result.new(Status.UNWRITABLE, -1.0,
			"could not open %s for writing (error %d)"
			% [tmp, FileAccess.get_open_error()])
	handle.store_string(JSON.stringify(payload, "  "))
	handle.close()

	var err := DirAccess.rename_absolute(tmp, path)
	if err != OK:
		return Result.new(Status.UNWRITABLE, -1.0,
			"wrote %s but could not rename it over %s (error %d)"
			% [tmp, path, err])
	return Result.new(Status.OK, best_s)
