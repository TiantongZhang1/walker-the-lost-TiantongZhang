class_name ShrineBoot
extends Node

## Hands the hall its save path, and only in a real windowed run.
##
## [b]Fourth use of the shape this project has settled on[/b], after
## `Progress.save_path`, `Overlay.pauses_on_end` and
## `CombatFeedback.hit_stop_frames`: the scene ships inert and one node
## switches it on. `game/main.gd` is the same three lines for the room.
##
## [b]Why the Shrine may not switch itself on.[/b] It READS the save, and
## reading is safe anywhere -- so the argument is not the one
## `CHANGE-BRIEF.md` §6 makes about writing. It is a different one, and it
## is about tests: `test_shrine.gd` asserts that an untouched hall has four
## empty places, and a Shrine that reached for `user://` by itself would
## pass or fail that depending on whether the person running the suite had
## rescued anybody in the game. A test whose result depends on the author's
## own save file is not a test.
##
## So: empty path by default, four outlines, and the one session that
## should see the real hall is the one with a window.

const SAVE_PATH := "user://the_lost_save.json"


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var shrine := get_parent() as Shrine
	if shrine == null:
		return
	# **Setting the path is all this does, and that is deliberate.**
	#
	# Children get `_ready` before their parent, so this function runs
	# BEFORE `Shrine._ready()` and before the hall's `@onready` references
	# to `Places`, `Stair` and `Prompt` exist. The first version of this
	# file also called `shrine.reload()`, which walked straight into a null
	# `Places` -- and it did it only in a windowed run, because the line
	# above returns early when headless. Sixty-five green checks and a game
	# that crashed on launch.
	#
	# Setting the path is enough: the hall's own `_ready` runs next and
	# reads it. That is also exactly the order `test_shrine.gd` builds
	# every hall in -- `save_path` assigned, then `add_child` -- so the
	# path this takes in a real run is the one the suite exercises.
	# **Only if nobody has already pointed this hall somewhere.** A
	# windowed session is not always the player's session:
	# `capture_shrine.gd` runs windowed on purpose -- a dummy renderer
	# would photograph nothing -- and hands the hall a roster of its own.
	# The first version of this line overwrote that path, so the "after"
	# frame of the design document's own before/after figure quietly
	# photographed the author's real save and came out identical to the
	# "before". Inert by default means inert for anyone holding the switch,
	# not just for tests.
	if shrine.save_path != "":
		return
	shrine.save_path = SAVE_PATH
	_report.call_deferred(shrine)


func _report(shrine: Shrine) -> void:
	# An OK read with a best and no roster leaves `last_message` empty,
	# which printed as a blank line that looked like a failure.
	var what := shrine.last_message if shrine.last_message != "" \
		else "save read"
	print("[shrine] ", what,
		"  (", shrine.people_home(), " of ", shrine.place_count(), " home)")
