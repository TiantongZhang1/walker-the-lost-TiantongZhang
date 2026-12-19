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
## The design document's four predecessors, one per floor (§2, §7.1). This
## game has floor one, so only index 0 can currently be set -- but the
## Shrine draws FOUR reserved places from the first minute, so four is what
## the file has to be able to hold and to refuse to exceed.
const PREDECESSOR_COUNT := 4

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
	## Which predecessors are home, sorted and deduplicated. Empty is the
	## honest answer for every status that is not OK.
	var rescued: Array[int] = []
	## The weapon id on disk, or `""` for "nobody has chosen yet". Empty is
	## not an error and is not a default: `player.gd` owns what a player
	## with no choice recorded carries, and this layer does not guess.
	var weapon_id := ""
	## How far down the sword line the merchant has actually handed over.
	## **Not the same question as how far down it the roster has EARNED**,
	## which `WeaponRack.tier_for` answers off `rescued` and no file holds.
	## A10 run 21 made the upgrade something you walk over and collect, so
	## "has the player been to the merchant yet" became a fact about the
	## playthrough rather than a fact derivable from one -- which is the
	## one test §9.0.14's rule sets for a new save field, and the reason
	## §9.0.24 was right to refuse the tier itself.
	var weapon_tier := 0
	var message := ""

	func _init(p_status: SaveFile.Status, p_best := -1.0, p_message := "",
			p_rescued: Array[int] = [], p_weapon := "", p_tier := 0) -> void:
		status = p_status
		best_s = p_best
		message = p_message
		rescued = p_rescued
		weapon_id = p_weapon
		weapon_tier = p_tier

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
	# **`rescued` is additive and the version did NOT move.** A file
	# written before this field existed has no key, which reads as "nobody
	# is home" and is true. A build written before this field existed reads
	# the key and ignores it, because it only ever asked for `version` and
	# `best_guard_clear_s`. Bumping to version 2 would have made every
	# older build treat this file as NEWER and refuse to write -- rule 1
	# turned against its own save for a field that costs nothing to miss.
	var roster := _read_rescued(parsed)
	if roster.message != "":
		return Result.new(Status.CORRUPT, -1.0, roster.message)

	# **The same additive argument as `rescued`, and the version did not
	# move for this one either.** A file written before weapons existed has
	# no key, which reads as "nobody has chosen" and is true; a build
	# written before weapons existed reads the key and ignores it.
	var blade := _read_weapon(parsed)
	if blade.message != "":
		return Result.new(Status.CORRUPT, -1.0, blade.message)

	# The fourth additive field at version 1, and the argument has not
	# changed since `rescued` was the first: absent reads as zero, which is
	# "the merchant has handed nothing over" and is true of every file
	# written before he could.
	var tier := _read_tier(parsed)
	if tier.message != "":
		return Result.new(Status.CORRUPT, -1.0, tier.message)

	var best: Variant = parsed.get("best_guard_clear_s")
	if best == null:
		return Result.new(Status.OK, -1.0, "no best recorded yet",
			roster.list, blade.id, tier.value)
	if typeof(best) != TYPE_FLOAT and typeof(best) != TYPE_INT:
		return Result.new(Status.CORRUPT, -1.0,
			"best_guard_clear_s is not a number")
	if float(best) < 0.0 or not is_finite(float(best)):
		return Result.new(Status.CORRUPT, -1.0,
			"best_guard_clear_s is %s" % str(best))

	return Result.new(Status.OK, float(best), "", roster.list, blade.id,
		tier.value)


## RULE 2 again: the roster is checked completely before anything is handed
## back. Returns `{list, message}`; a non-empty message means CORRUPT.
##
## Duplicates and order are NOT errors -- they are normalised. "Rescued
## twice" is not a contradiction about the world, and the document says so
## itself: "Purified bosses stay purified; nobody has to be rescued twice."
## An index that does not name one of the four IS an error, because
## something wrote a predecessor this game does not have.
## RULE 2 for the weapon. Returns `{id, message}`; a non-empty message
## means CORRUPT.
##
## [b]An id naming no weapon is an error, for `_read_rescued`'s own
## reason:[/b] "something wrote a predecessor this game does not have."
## Silently falling back to the sword would turn a file somebody else's
## build wrote into a file this one quietly rewrites, and rule 1 exists
## precisely so that does not happen. The list comes from `WeaponRack` --
## one list, not a second copy kept in step by hand.
static func _read_weapon(parsed: Dictionary) -> Dictionary:
	var raw: Variant = parsed.get("weapon")
	if raw == null:
		return {"id": "", "message": ""}
	if typeof(raw) != TYPE_STRING:
		return {"id": "", "message": "weapon is not a string"}
	var id := String(raw)
	if id not in WeaponRack.ids():
		return {"id": "",
			"message": "weapon is %s, which this build does not have" % id}
	return {"id": id, "message": ""}


## RULE 2 for the tier. Returns `{value, message}`; a non-empty message
## means CORRUPT.
##
## [b]A tier this build does not have is an error[/b], for `_read_weapon`'s
## own reason: something wrote a blade this game cannot forge, and quietly
## clamping it would be this build rewriting another build's file. The
## ceiling comes from `WeaponRack` -- one list, not a number kept in step
## with it by hand.
static func _read_tier(parsed: Dictionary) -> Dictionary:
	var raw: Variant = parsed.get("weapon_tier")
	if raw == null:
		return {"value": 0, "message": ""}
	if typeof(raw) != TYPE_FLOAT and typeof(raw) != TYPE_INT:
		return {"value": 0, "message": "weapon_tier is not a number"}
	var tier := int(raw)
	if tier < 0 or tier > WeaponRack.top_tier():
		return {"value": 0,
			"message": "weapon_tier is %d; this build forges up to %d"
				% [tier, WeaponRack.top_tier()]}
	return {"value": tier, "message": ""}


func _read_rescued(parsed: Dictionary) -> Dictionary:
	var raw: Variant = parsed.get("rescued")
	if raw == null:
		return {"list": [] as Array[int], "message": ""}
	if typeof(raw) != TYPE_ARRAY:
		return {"list": [] as Array[int], "message": "rescued is not a list"}
	var out: Array[int] = []
	for entry: Variant in (raw as Array):
		if typeof(entry) != TYPE_FLOAT and typeof(entry) != TYPE_INT:
			return {"list": [] as Array[int],
				"message": "rescued holds %s, which is not a number"
					% str(entry)}
		var index := int(entry)
		if index < 0 or index >= PREDECESSOR_COUNT:
			return {"list": [] as Array[int],
				"message": "rescued holds predecessor %d; there are %d"
					% [index, PREDECESSOR_COUNT]}
		if index not in out:
			out.append(index)
	out.sort()
	return {"list": out, "message": ""}


## Rules 1, 3 and 4. Refuses to write over a newer file even though the
## caller asked, because "whatever else changed" includes the caller being
## sure.
func save_best(best_s: float) -> Result:
	return _write(best_s, null)


## The other half of the same file. A rescue is permanent -- "Purified
## bosses stay purified" -- so this never removes anyone; it merges.
##
## [b]Neither door may wipe the other's field.[/b] `save_best` preserves
## the roster and `save_rescued` preserves the best, both by reading the
## file first. That is the whole reason there is one private writer and not
## two public ones: a second payload literal somewhere else in this file is
## how a field gets dropped on a Tuesday.
func save_rescued(rescued: Array[int]) -> Result:
	return _write(null, rescued)


## Send everybody back down. The one door that REMOVES from the roster,
## and it exists because the merge above is right for exactly one caller.
##
## §7.5 is [decided] that "purified bosses stay purified; nobody has to be
## rescued twice" -- which is a rule about dying, not a rule about the
## file. `Progress.record_rescue()` must never be able to lose somebody,
## so it goes through `save_rescued`, which merges. A new game is the
## other thing entirely: the player is asking for the hall they saw the
## first time.
##
## [b]The best clear survives.[/b] §3 makes the best time the one value
## this game persists, and it is a record rather than progress -- the hall
## is the progress. Erasing a personal best because somebody wanted to see
## the opening again would be the menu overreaching.
##
## Rule 1 still holds on the way out: a file from a newer build is not
## erased, it is refused, and the caller is told.
func erase_rescued() -> Result:
	return _write(null, [] as Array[int], true)


## The third door onto the one private writer. Preserves the best time and
## the roster, for `save_best` and `save_rescued`'s shared reason.
##
## [b]A new game does NOT take the weapon away.[/b] `erase_rescued` empties
## the hall and keeps the best clear, because the hall is progress and the
## record is not; the weapon is neither. It is the player having been shown
## that the blacksmith does something, and making them find that out again
## is the menu overreaching in the same way §9.0.13 refused.
func save_weapon(weapon_id: String) -> Result:
	return _write(null, null, false, weapon_id)


## The fourth door onto the same private writer. Written when the merchant
## actually hands the reforged blade over and at no other moment, which is
## what makes the marker over his head mean something: the file is the
## record of what he has done, not of what he could do.
##
## **A new game does not take it away either**, for `save_weapon`'s reason
## -- the hall is the progress and this is not the hall.
func save_weapon_tier(tier: int) -> Result:
	return _write(null, null, false, null, tier)


## `best_s` or `rescued` may be null, meaning "keep whatever is on disk".
## `replace` turns the roster merge into an assignment; only
## [method erase_rescued] passes it.
func _write(best_s: Variant, rescued: Variant, replace := false,
		weapon_id: Variant = null, weapon_tier: Variant = null) -> Result:
	if path == "":
		return Result.new(Status.NO_PATH, -1.0,
			"no save path was set, so nothing was written")

	# RULE 1 again, on the way OUT. A file that appeared since the game
	# started -- a second copy of the game, a cloud sync -- is still newer.
	var existing := load_best()
	if existing.status == Status.NEWER:
		return Result.new(Status.NEWER, -1.0, existing.message)

	var keep_weapon: String = existing.weapon_id if weapon_id == null \
		else String(weapon_id)
	# **A new game takes the reforged blade back, and that is the one place
	# this field parts company with `weapon`.** §9.0.13 kept the weapon
	# because "the hall is progress and the record is not; the weapon is
	# neither -- it is the player having been shown that the blacksmith
	# does something." A TIER is not neither. It is earned by the hall
	# filling up and by nothing else, so a player who empties the hall and
	# keeps the last blade walks into floor one carrying floor four's
	# sword. `replace` is passed by `erase_rescued` and by nothing else.
	var keep_tier: int = 0 if replace \
		else (existing.weapon_tier if weapon_tier == null
			else int(weapon_tier))
	var keep_best: float = existing.best_s if best_s == null else float(best_s)
	var keep_roster: Array[int] = ([] as Array[int]) if replace \
		else existing.rescued.duplicate()
	if rescued != null:
		for index: int in (rescued as Array[int]):
			if index >= 0 and index < PREDECESSOR_COUNT and index not in keep_roster:
				keep_roster.append(index)
		keep_roster.sort()

	# **`null`, not -1.0.** "No best recorded" is -1.0 in memory and `null`
	# on disk, and the loader rejects a negative number as corrupt -- so a
	# roster saved before the floor was ever cleared would have written a
	# file this build then refuses to read. Found by writing the rescue
	# path before the clear path, which is the order the game plays in only
	# if the player dies first.
	var payload := {
		"version": CURRENT_VERSION,
		"best_guard_clear_s": null if keep_best < 0.0 else keep_best,
		"rescued": keep_roster,
		"written_at": Time.get_datetime_string_from_system(true),
	}
	# **The key is ABSENT, not null, until somebody chooses.** A file this
	# build writes before the blacksmith is ever visited is then the same
	# file a build without weapons would have written, which is what makes
	# "additive at version 1" true rather than merely intended.
	if keep_weapon != "":
		payload["weapon"] = keep_weapon
	# Absent at zero, for the weapon key's reason exactly: a file written
	# before the merchant has reforged anything is the same file a build
	# without upgrades would have written.
	if keep_tier > 0:
		payload["weapon_tier"] = keep_tier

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
	return Result.new(Status.OK, keep_best, "", keep_roster, keep_weapon,
		keep_tier)
