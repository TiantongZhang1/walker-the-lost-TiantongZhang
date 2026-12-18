extends SceneTree
## Assignment 10 — the ending: four of four are home, the goddess spends
## the rest of herself, and everybody but her goes up.
##
##   ./scripts/run-test.sh test_ending.gd 60
##
## **Where this beat comes from.** §3's flow chart has one arrow out of a
## purification and it goes home; §2 is [decided] that "the invisible
## progress bar is how many people are standing in the room you come home
## to". So the last thing that happens in this game happens in the hall,
## with all of them in it, and not on a card over floor four's body.
##
## | Section | What it asks |
## |---|---|
## | A | the four curves, with no hall in the tree at all |
## | B | three of four home: the hall is still a hub and the stair works |
## | C | four of four home: the stair is shut, and the seal is a real refusal |
## | D | reading the goddess's last script is the trigger, and nothing else is |
## | E | the ascent itself: who goes up, who stays, and where it ends |
## | F | while it runs, the hall answers nobody |
##
## **The test contract is kept.** This file reads `Shrine.rescued`,
## `is_last_hall()`, `can_descend()`, `risers()`, `ascension()`,
## `left_to`, `leaves`, the scene's own nodes, and the save file's bytes
## at a path it chose. The only methods it calls are public ones the game
## calls: `Shrine.descend`, `Shrine.talk_to`, `Ascension.begin`,
## `SaveFile.save_rescued`. Input goes through `Input.parse_input_event`.
##
## **Both doors out of the hall are pointed somewhere that is not a
## scene.** `Shrine._leave_to` records the attempt and refuses a path that
## does not exist, so this suite drives the real stair and the real ending
## and reads the attempt, instead of watching `change_scene_to_file` take
## the suite's own tree with it. `test_shrine.gd` section G is the check
## that the SHIPPED strings name scenes that are really there.

const SHRINE := "res://features/shrine/shrine.tscn"
const TEST_SAVE := "user://test_ending_roster.json"

## Two paths that are deliberately not scenes, and are not each other.
const NOWHERE_FLOOR := "res://tests/nowhere_floor.tscn"
const NOWHERE_MENU := "res://tests/nowhere_menu.tscn"

## The hall's floor surface and the people's x, from `shrine.tscn`.
## Written out rather than read, for the reason every suite in this
## repository gives: a test that derives its expectation from the thing
## under test asserts nothing.
const STAND_Y := 246.0
const GODDESS_X := 300.0
const BLACKSMITH_X := 150.0
## Two residents who can leave, four reserved places, and the player.
const EXPECTED_RISERS := 7
## The design document's four.
const ALL_FOUR: Array[int] = [0, 1, 2, 3]
const THREE: Array[int] = [0, 1, 2]

var _checks := 0
var _failures := 0


func _check(label: String, ok: bool, detail := "") -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("PASS  " if ok else "FAIL  ", label,
		"" if detail == "" else "   [" + detail + "]")


func _note(label: String) -> void:
	print("NOTE  ", label)


func _wipe() -> void:
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))


func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## Physics frames, not main-loop iterations. `--fixed-fps 30` carries two
## physics frames per `process_frame` and `--fixed-fps 144` carries less
## than one, and the hall reads input in `_physics_process`. §9.0.15's
## rule, and the third suite to be written to it from the start.
func _advance(frames := 1) -> void:
	var target := Engine.get_physics_frames() + frames
	while Engine.get_physics_frames() < target:
		await process_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _advance(1)
	_key(code, false)
	await _advance(1)


## A hall with [param roster] already on disk and both doors pointed
## nowhere.
func _open(roster: Array[int]) -> Shrine:
	_wipe()
	if not roster.is_empty():
		SaveFile.new(TEST_SAVE).save_rescued(roster)
	var hall: Shrine = load(SHRINE).instantiate()
	hall.save_path = TEST_SAVE if not roster.is_empty() else ""
	hall.floor_scene = NOWHERE_FLOOR
	hall.menu_scene = NOWHERE_MENU
	root.add_child(hall)
	await _advance(2)
	return hall


func _close(hall: Node) -> void:
	hall.queue_free()
	await process_frame


## Pin the fixture beside somebody and hold it there. Re-pinned every
## frame because gravity is still running, and an `Area2D` publishes its
## overlap list at the END of a physics step.
func _stand(hall: Shrine, x: float) -> void:
	var p: Player = hall.get_node(^"Player")
	for _i in 3:
		p.global_position = Vector2(x, STAND_Y)
		await _advance(1)
	print("      fixture pinned at (%.1f, %.1f)" % [x, STAND_Y])


func _talker(hall: Shrine, id: String) -> Talker:
	for t in hall.talkers():
		if t.speaker_id == id:
			return t
	return null


## Read whatever is open to its end, through the real key. Bounded, and
## the bound is a check: §9.0.11 lost a run to a `while` that walked a
## state machine with no ceiling on it.
func _read_to_the_end(hall: Shrine, bound := 16) -> int:
	var taps := 0
	while hall.dialogue().is_open() and taps < bound:
		await _tap(KEY_E)
		taps += 1
	return taps


func _digits(text: String) -> int:
	var n := 0
	for ch in text:
		if ch >= "0" and ch <= "9":
			n += 1
	return n


func _init() -> void:
	await process_frame
	_wipe()
	print("=== A · the four curves, with nothing in the tree ===")
	_section_curves()
	print("\n=== B · three of four home: still a hub ===")
	await _section_hub()
	print("\n=== C · four of four home: the stair is shut ===")
	await _section_sealed()
	print("\n=== D · her last conversation is the trigger ===")
	await _section_trigger()
	print("\n=== E · the ascent ===")
	await _section_ascent()
	print("\n=== F · while it runs, the hall answers nobody ===")
	await _section_deaf()
	_wipe()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## -------------------------------------------------------------- A
## `CLAUDE.md`: a dummy renderer draws nothing, so geometry that lives
## inside a `_draw` or a `Tween` is geometry no headless check can read.
## These four are static functions for that reason, and this section is
## the proof: there is no hall in the tree while it runs.
func _section_curves() -> void:
	var rise := Ascension.RISE_SECONDS
	var total := Ascension.TOTAL_SECONDS
	_check("the climb takes time", rise > 0.0, "%.2f s" % rise)
	_check("and the white holds after it",
		Ascension.WHITE_SECONDS > 0.0, "%.2f s" % Ascension.WHITE_SECONDS)
	# An ending nobody can skip has to be short, and an ending nobody can
	# see has to be long. The bound is stated rather than the value.
	_check("THE WHOLE ENDING FITS BETWEEN THREE SECONDS AND TEN",
		total >= 3.0 and total <= 10.0, "%.2f s" % total)

	_check("nobody has moved on the first frame",
		is_equal_approx(Ascension.rise_offset(0.0), 0.0),
		"%.3f" % Ascension.rise_offset(0.0))
	_check("and they are a whole room up by the end",
		is_equal_approx(Ascension.rise_offset(rise), -Ascension.RISE_PX),
		"%.3f against %.3f" % [Ascension.rise_offset(rise), -Ascension.RISE_PX])
	var climbing := true
	var last := 1.0
	for i in 48:
		var y := Ascension.rise_offset(rise * float(i) / 47.0)
		if y > last:
			climbing = false
		last = y
	_check("the climb never comes back down", climbing)
	# `u * u`: the light takes a moment to take hold. Half the time is a
	# quarter of the distance, and the claim is that it is less than half.
	_check("IT IS SLOW TO START AND NOT A CONSTANT DRIFT",
		absf(Ascension.rise_offset(rise * 0.5)) < Ascension.RISE_PX * 0.5,
		"%.1f px of %.1f at half time"
			% [absf(Ascension.rise_offset(rise * 0.5)), Ascension.RISE_PX])

	_check("they are solid when it starts",
		is_equal_approx(Ascension.figure_alpha(0.0), 1.0))
	_check("and gone when it ends",
		is_equal_approx(Ascension.figure_alpha(rise), 0.0),
		"%.3f" % Ascension.figure_alpha(rise))
	var fading := true
	last = 2.0
	for i in 48:
		var a := Ascension.figure_alpha(rise * float(i) / 47.0)
		if a > last:
			fading = false
		last = a
	_check("and they never come back", fading)

	# The one number in that file that is about reading rather than
	# arithmetic: a figure that dissolves where it stood has died, and a
	# figure that lifts first and then thins out has gone somewhere.
	var hold := rise * Ascension.FADE_FROM
	_check("THEY LEAVE THE FLOOR BEFORE THEY START TO FADE",
		is_equal_approx(Ascension.figure_alpha(hold), 1.0)
		and absf(Ascension.rise_offset(hold)) >= 8.0,
		"%.1f px up and still at %.2f"
			% [absf(Ascension.rise_offset(hold)), Ascension.figure_alpha(hold)])

	_check("the room is not white when it starts",
		is_equal_approx(Ascension.veil_alpha(0.0), 0.0))
	_check("the white is full exactly when the climb ends",
		is_equal_approx(Ascension.veil_alpha(rise), 1.0)
		and Ascension.veil_alpha(rise - 1.0 / 60.0) < 1.0,
		"%.3f one frame earlier" % Ascension.veil_alpha(rise - 1.0 / 60.0))
	# **The order of the two fades is the whole staging.** The figures
	# start to thin at `FADE_FROM` and the room does not start to go until
	# `VEIL_FROM`, so the player watches people leave rather than watching
	# a screen wipe take them. Without this, a veil that ramps from the
	# first frame passes every other check in this section.
	_check("THE ROOM DOES NOT START TO WHITE OUT UNTIL THEY ARE WELL UP",
		is_equal_approx(Ascension.veil_alpha(hold), 0.0)
		and Ascension.VEIL_FROM >= Ascension.FADE_FROM,
		"%.3f white where they begin to thin" % Ascension.veil_alpha(hold))
	var whitening := true
	last = -1.0
	for i in 48:
		var a := Ascension.veil_alpha(rise * float(i) / 47.0)
		if a < last:
			whitening = false
		last = a
	_check("and it only ever comes up", whitening)
	_check("the people are gone before the room is",
		is_equal_approx(Ascension.figure_alpha(rise), 0.0))

	# A title fading up through a room that is still visible is a title
	# over a game that has not finished.
	_check("THE CARD IS NOT ON SCREEN WHILE THE ROOM STILL IS",
		is_equal_approx(Ascension.card_alpha(rise * 0.99), 0.0)
		and is_equal_approx(Ascension.card_alpha(rise), 0.0),
		"%.3f" % Ascension.card_alpha(rise * 0.99))
	_check("and it is fully up at the end",
		is_equal_approx(Ascension.card_alpha(total), 1.0))
	_check("it is readable for longer than it takes to arrive",
		Ascension.WHITE_SECONDS - Ascension.CARD_SECONDS
			>= Ascension.CARD_SECONDS,
		"%.2f s held against %.2f s arriving"
			% [Ascension.WHITE_SECONDS - Ascension.CARD_SECONDS,
				Ascension.CARD_SECONDS])

	_check("it starts rising", Ascension.phase_at(0.0) == Ascension.Phase.RISING)
	_check("then it is white", Ascension.phase_at(rise) == Ascension.Phase.WHITE)
	_check("then it is over", Ascension.phase_at(total) == Ascension.Phase.DONE)
	_check("and it stays over",
		Ascension.phase_at(total + 5.0) == Ascension.Phase.DONE)
	_note("no hall was built for any of the above")


## -------------------------------------------------------------- B
func _section_hub() -> void:
	var hall := await _open(THREE)
	_check("three of the four are home",
		hall.rescued == THREE, str(hall.rescued))
	_check("so this is not the last room", not hall.is_last_hall())
	_check("and the stair still goes somewhere", hall.can_descend())
	var prompt: Label = hall.get_node(^"Stair/Prompt")
	_check("which is what the stair says", prompt.text == Shrine.DESCEND_PROMPT,
		prompt.text)
	_check("the ending has not started",
		hall.ascension().phase == Ascension.Phase.IDLE)

	# Her full-hall script is the ending; with one of them still down
	# there, she is not giving it, and reading her out does nothing.
	hall.talk_to(_talker(hall, "goddess"))
	var taps := await _read_to_the_end(hall)
	_check("the goddess can be read out without ending anything",
		taps < 16 and not hall.dialogue().is_open(), "%d taps" % taps)
	_check("AND THE ENDING IS STILL ASLEEP",
		hall.ascension().phase == Ascension.Phase.IDLE)

	# The real stair, through the real key.
	var stair: Area2D = hall.get_node(^"Stair")
	var player: Player = hall.get_node(^"Player")
	for _i in 3:
		player.global_position = stair.global_position
		await _advance(1)
	_check("the player is at the stair", hall.player_at_stair())
	_check("and the prompt is lit", prompt.visible)
	await _tap(KEY_E)
	_check("THE STAIR TAKES THEM DOWN", hall.leaves == 1, "%d" % hall.leaves)
	_check("to the floor and not to the title",
		hall.left_to == hall.floor_scene, hall.left_to)
	await _close(hall)


## -------------------------------------------------------------- C
func _section_sealed() -> void:
	var hall := await _open(ALL_FOUR)
	_check("all four are home", hall.rescued == ALL_FOUR, str(hall.rescued))
	_check("THIS IS THE LAST ROOM THE GAME HAS", hall.is_last_hall())
	_check("and there is nothing under it", not hall.can_descend())
	var prompt: Label = hall.get_node(^"Stair/Prompt")
	_check("which is what the stair says now",
		prompt.text == Shrine.SEALED_PROMPT, prompt.text)
	for text in [Shrine.DESCEND_PROMPT, Shrine.SEALED_PROMPT]:
		_check("'%s' states no number" % text, _digits(text) == 0)

	# **The seal is not decoration.** `floor_build.gd` picks a spec with
	# `mini(rescued.size(), SPECS.size() - 1)`, so a player who walked
	# down from a full hall would have been sent to fight the fourth
	# predecessor a second time, in a floor whose clear writes nothing.
	var stair: Area2D = hall.get_node(^"Stair")
	var player: Player = hall.get_node(^"Player")
	for _i in 3:
		player.global_position = stair.global_position
		await _advance(1)
	_check("the player is standing on the stair", hall.player_at_stair())
	await _tap(KEY_E)
	_check("AND THE KEY DOES NOTHING", hall.leaves == 0, "%d" % hall.leaves)
	hall.descend()
	_check("and so does asking for it directly", hall.leaves == 0,
		"%d" % hall.leaves)
	_check("the ending did not start by itself either",
		hall.ascension().phase == Ascension.Phase.IDLE)
	await _close(hall)


## -------------------------------------------------------------- D
func _section_trigger() -> void:
	# Somebody else's full-hall script is not the ending.
	var hall := await _open(ALL_FOUR)
	hall.talk_to(_talker(hall, "blacksmith"))
	var taps := await _read_to_the_end(hall)
	_check("the blacksmith has a full-hall script of his own too",
		taps > 0 and taps < 16, "%d taps" % taps)
	_check("AND READING IT TO THE END ENDS NOTHING",
		hall.ascension().phase == Ascension.Phase.IDLE)

	# Backing out of hers leaves the hall yours.
	hall.talk_to(_talker(hall, "goddess"))
	_check("her last conversation opens",
		hall.dialogue().is_open()
		and hall.dialogue().speaker() == DialogueLines.display_name("goddess"),
		hall.dialogue().speaker())
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	root.get_viewport().push_input(cancel)
	await _advance(2)
	_check("ESC closes it", not hall.dialogue().is_open())
	_check("AND LEAVING HER EARLY DOES NOT END THE GAME",
		hall.ascension().phase == Ascension.Phase.IDLE)
	_check("nor does it quit to the title", hall.leaves == 0,
		"%d" % hall.leaves)
	await _close(hall)

	# The real path: walk up to her and read it out.
	hall = await _open(ALL_FOUR)
	await _stand(hall, GODDESS_X)
	var voice := _talker(hall, "goddess")
	_check("she is in reach", voice.player_in_reach())
	await _tap(KEY_E)
	_check("the box opens on her", hall.dialogue().is_open()
		and hall.dialogue().speaker()
			== DialogueLines.display_name("goddess"))
	var said := hall.dialogue().line_count()
	taps = await _read_to_the_end(hall)
	_check("and it is read to its end", not hall.dialogue().is_open(),
		"%d lines, %d taps" % [said, taps])
	_check("THE ENDING STARTS ON THE LAST LINE",
		hall.ascension().is_running(), str(hall.ascension().phase))
	_note("the trigger is the conversation ending, so a player may hear "
		+ "every other voice in the hall first")
	await _close(hall)


## -------------------------------------------------------------- E
func _section_ascent() -> void:
	var hall := await _open(ALL_FOUR)
	var goddess: Sprite2D = hall.get_node(^"People/Goddess")
	var player: Player = hall.get_node(^"Player")
	var veil: ColorRect = hall.get_node(^"Veil")
	var card: Control = hall.get_node(^"Veil/Card")
	var ascent := hall.ascension()

	var going := hall.risers()
	_check("two residents, four of the rescued, and the player go up",
		going.size() == EXPECTED_RISERS, "%d" % going.size())
	_check("THE GODDESS IS NOT ONE OF THEM", goddess not in going)
	_check("the player is", player in going)
	_check("and she is the one the hall names", Shrine.STAYS_BEHIND_ID
		== _talker(hall, "goddess").speaker_id)

	var started := {}
	for who in going:
		started[who] = who.position
	var her := goddess.position

	_check("the room is not white yet", is_equal_approx(veil.color.a, 0.0),
		"%.3f" % veil.color.a)
	ascent.begin(going)
	_check("it is running", ascent.is_running())
	_check("the player has stopped simulating",
		player.process_mode == Node.PROCESS_MODE_DISABLED)
	ascent.begin(going)
	_check("and asking again changes nothing",
		is_equal_approx(ascent.elapsed, 0.0), "%.3f" % ascent.elapsed)

	# Half way up.
	var half := int(Ascension.RISE_SECONDS * 30.0)
	await _advance(half)
	var lifted := 0
	for who in going:
		if who.position.y < (started[who] as Vector2).y - 1.0:
			lifted += 1
	_check("HALF WAY, EVERY ONE OF THEM IS OFF THE FLOOR",
		lifted == going.size(), "%d of %d" % [lifted, going.size()])
	_check("and she has not moved", goddess.position == her,
		"%s -> %s" % [str(her), str(goddess.position)])
	_check("nor faded", is_equal_approx(goddess.modulate.a, 1.0))
	# **Asking again in FLIGHT is the call that would hurt.** A second
	# `begin` re-snapshots the starting places from where everybody is
	# NOW -- half a room up -- and puts the clock back to zero, so the
	# ascent restarts from the air and the hall never comes back. Calling
	# it on the first frame, which is what the check above does, cannot
	# tell the two apart: both answer `elapsed == 0`.
	var mid_clock := ascent.elapsed
	var mid_where := player.position
	ascent.begin(going)
	await _advance(1)
	_check("ASKING AGAIN HALF WAY UP DOES NOT START IT OVER",
		ascent.elapsed > mid_clock and player.position.y < mid_where.y,
		"%.3f s against %.3f s" % [ascent.elapsed, mid_clock])
	_check("the white is on its way up",
		veil.color.a > 0.0 and veil.color.a < 1.0, "%.3f" % veil.color.a)
	_check("and the card is not on it yet",
		is_equal_approx(card.modulate.a, 0.0), "%.3f" % card.modulate.a)

	# All the way.
	var bound := int(Ascension.TOTAL_SECONDS * 60.0) + 60
	var spent := 0
	while ascent.phase != Ascension.Phase.DONE and spent < bound:
		await _advance(1)
		spent += 1
	_check("IT FINISHES", ascent.phase == Ascension.Phase.DONE,
		"%d frames of a %d bound" % [spent, bound])
	_check("the room is white", is_equal_approx(veil.color.a, 1.0),
		"%.3f" % veil.color.a)
	_check("the card is readable", is_equal_approx(card.modulate.a, 1.0),
		"%.3f" % card.modulate.a)
	var gone := 0
	for who in going:
		if is_equal_approx(who.modulate.a, 0.0):
			gone += 1
	_check("and nobody who went up is still visible",
		gone == going.size(), "%d of %d" % [gone, going.size()])
	_check("she is still standing there", goddess.position == her
		and is_equal_approx(goddess.modulate.a, 1.0))
	_check("THE GAME IS OVER AND IT WENT TO THE TITLE SCREEN",
		hall.leaves == 1 and hall.left_to == hall.menu_scene,
		"%d leaves, '%s'" % [hall.leaves, hall.left_to])

	for label in [card.get_node(^"Title"), card.get_node(^"Line")]:
		_check("the card's '%s' states no number" % (label as Label).text,
			_digits((label as Label).text) == 0)
	await _close(hall)


## -------------------------------------------------------------- F
func _section_deaf() -> void:
	var hall := await _open(ALL_FOUR)

	# **The real guarantee is not the early return in `_physics_process`;
	# it is that a riser leaves the physics space.** `PROCESS_MODE_DISABLED`
	# on a `CollisionObject2D` takes it out of the world, so the player who
	# was standing on the stair is not standing anywhere once the light has
	# them. The guard in `shrine.gd` is defence on top of that, and the
	# mutation that removes it survives this suite for exactly this reason
	# -- which is recorded in `CHANGE-BRIEF.md` §9.0.23 rather than
	# answered with a contrived check.
	var stair: Area2D = hall.get_node(^"Stair")
	var walker: Player = hall.get_node(^"Player")
	for _i in 3:
		walker.global_position = stair.global_position
		await _advance(1)
	_check("the player is standing on the stair when the light takes them",
		hall.player_at_stair())
	hall.ascension().begin(hall.risers())
	await _advance(2)
	_check("AND A RISER IS NOT STANDING ANYWHERE ANY MORE",
		not hall.player_at_stair())
	await _close(hall)

	hall = await _open(ALL_FOUR)
	await _stand(hall, BLACKSMITH_X)
	var smith := _talker(hall, "blacksmith")
	_check("the blacksmith's prompt is lit before it starts",
		smith.prompt_visible())
	hall.ascension().begin(hall.risers())
	await _advance(2)
	_check("every prompt goes out", not smith.prompt_visible())
	var stair_prompt: Label = hall.get_node(^"Stair/Prompt")
	_check("and so does the stair's", not stair_prompt.visible)
	var hint: Label = hall.get_node(^"ExitHint")
	_check("AND THE CORNER STOPS OFFERING A KEY THAT DOES NOTHING",
		not hint.visible, hint.text)

	await _tap(KEY_E)
	_check("INTERACT OPENS NOTHING", not hall.dialogue().is_open())
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	root.get_viewport().push_input(cancel)
	await _advance(2)
	_check("AND ESC CANNOT SKIP IT", hall.leaves == 0, "%d" % hall.leaves)
	_check("it is still running", hall.ascension().is_running())
	_note("the risers have had their callbacks taken away, so the four "
		+ "Talker areas riding on them stopped answering too")
	await _close(hall)
