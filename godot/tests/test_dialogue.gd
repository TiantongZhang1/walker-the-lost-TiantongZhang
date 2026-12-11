extends SceneTree
## Assignment 10 — the Shrine talks back.
##
##   ./scripts/run-test.sh test_dialogue.gd 60
##
## **What the design document asks for, and what each section checks.**
##
## | § | Sentence | Section |
## |---|---|---|
## | §7.3 [decided] | hub NPCs are "a small service plus dialogue, with the weight on the dialogue" | A |
## | §2 [decided] | "the invisible one is how many people are standing in the room you come home to" | A, H |
## | §7.1 | "The player is playing to walk back into a room that has changed" | B |
## | §4 [proposal] | "Dialogue box for hub NPCs" | C |
## | §7.2 [decided] | "Interact: open chest, **talk to NPC**, use the floor door" | D, E |
## | §7.1 | "three people and four grey outlines" | F, G |
##
## **The test contract is kept.** This file reads `shrine.talkers()`,
## `shrine.talker_in_reach()`, `shrine.dialogue()` and the box's own public
## state; it calls `Shrine.reload`, `Shrine.talk_to` and `DialogueBox`'s
## four public methods, all of which the game calls. The player is a
## fixture: pinned, or driven through `Input.parse_input_event`. Every
## pinned position is printed. The save path is injected in every section
## that needs a roster — never the player's real `user://`.

const SHRINE := "res://features/shrine/shrine.tscn"
const TEST_SAVE := "user://test_dialogue_roster.json"

## The hall's floor surface, written out rather than read off the scene,
## for the reason `test_shrine.gd` gives: a test that derives its
## expectation from the thing under test asserts nothing.
const STAND_Y := 246.0
## Where the three residents and the four places stand, left to right.
const BLACKSMITH_X := 150.0
const MERCHANT_X := 206.0
const GODDESS_X := 300.0
const PLACE0_X := 420.0
## Between the merchant's reach (ends at 226) and the goddess's (starts at
## 280). Nobody is within talking distance of this spot.
const NOBODY_X := 254.0

## The seven voices the hall should have, in the order it stands them.
## Written out rather than read from `DialogueLines.SPEAKER_IDS`, so a
## typo in either the scene or that constant is caught instead of agreed
## with.
const EXPECTED_IDS: Array[String] = [
	"blacksmith", "merchant", "goddess", "pred0", "pred1", "pred2", "pred3",
]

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


## Physics frames, not main-loop iterations — `test_roll.gd` paid for this
## and `test_chest.gd` repeats it. The hall reads input in
## `_physics_process`.
func _advance(frames := 1) -> void:
	var target := Engine.get_physics_frames() + frames
	while Engine.get_physics_frames() < target:
		await process_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _advance(1)
	_key(code, false)
	await _advance(1)


func _open(path := "") -> Shrine:
	var hall: Shrine = load(SHRINE).instantiate()
	hall.save_path = path
	root.add_child(hall)
	await _advance(2)
	return hall


func _close(hall: Node) -> void:
	hall.queue_free()
	await process_frame


## Pin the fixture beside somebody and hold it there. Re-pinned every
## frame because gravity is still running — an `Area2D` publishes its
## overlap list at the end of a physics step, so the position has to
## survive at least two of them.
func _stand(hall: Shrine, x: float) -> void:
	var p: Player = hall.get_node(^"Player")
	for i in 3:
		p.global_position = Vector2(x, STAND_Y)
		await _advance(1)
	print("      fixture pinned at (%.1f, %.1f)" % [x, STAND_Y])


func _labels(node: Node, out: Array[Label]) -> void:
	if node is Label:
		out.append(node)
	for child in node.get_children():
		_labels(child, out)


func _digits(text: String) -> int:
	var n := 0
	for ch in text:
		if ch >= "0" and ch <= "9":
			n += 1
	return n


func _init() -> void:
	await process_frame
	_wipe()
	print("=== A · the script, and the number nobody says ===")
	await _section_script()
	print("\n=== B · what they say changes with who is home ===")
	await _section_changes()
	print("\n=== C · the box is a state machine with one key ===")
	await _section_box()
	print("\n=== D · you have to be standing next to them ===")
	await _section_reach()
	print("\n=== E · one key, three meanings, in that order ===")
	await _section_precedence()
	print("\n=== F · an outline does not talk ===")
	await _section_ghosts()
	print("\n=== G · one prompt at a time, and none while talking ===")
	await _section_prompts()
	print("\n=== H · the hall still states no number, box and all ===")
	await _section_no_counter()
	_wipe()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## -------------------------------------------------------------- A
## §7.3 is [decided] and puts "the weight on the dialogue", so the first
## thing to check is that there is any. §2 is [decided] twice and says the
## room is the only progress readout, so the second thing to check is that
## no line of dialogue is a counter in disguise.
func _section_script() -> void:
	# Every roster a four-slot game can be in. Sixteen states, and every
	# speaker is asked what they say in all of them.
	var rosters: Array[Array] = []
	for mask in 16:
		var r: Array[int] = []
		for i in 4:
			if mask & (1 << i):
				r.append(i)
		rosters.append(r)
	_check("sixteen roster states to ask about", rosters.size() == 16)

	var total := 0
	var empty_sets := 0
	var empty_lines := 0
	var digit_lines := 0
	var worst := ""
	for id in EXPECTED_IDS:
		for roster in rosters:
			var typed: Array[int] = []
			typed.assign(roster)
			var lines := DialogueLines.lines_for(id, typed)
			if lines.is_empty():
				empty_sets += 1
				continue
			for line in lines:
				total += 1
				if line.strip_edges() == "":
					empty_lines += 1
				if _digits(line) > 0:
					digit_lines += 1
					worst = line
	_check("every speaker has something to say in every roster state",
		empty_sets == 0, "%d silent" % empty_sets)
	_check("the hall has a script worth the name", total >= 100, "%d lines" % total)
	_check("no line is blank", empty_lines == 0, "%d blank" % empty_lines)
	_check("NO LINE ANYWHERE CONTAINS A DIGIT", digit_lines == 0,
		"%d: %s" % [digit_lines, worst])
	_note("a digit here would be the same counter §2 forbids, said out loud")

	# A speaker id nobody wrote lines for answers with nothing rather than
	# crashing, so a typo in a scene shows up as a silent NPC.
	var none: Array[int] = []
	_check("an unknown speaker id has no lines",
		DialogueLines.lines_for("quartermaster", none).is_empty())
	_check("and no name", DialogueLines.display_name("quartermaster") == "")
	_check("'pred9' is not a predecessor",
		DialogueLines.lines_for("pred9", none).is_empty())
	_check("'predx' parses to -1 rather than 0",
		DialogueLines.predecessor_index("predx") == -1,
		"%d" % DialogueLines.predecessor_index("predx"))
	_check("'pred2' parses to 2", DialogueLines.predecessor_index("pred2") == 2)

	# Names exist for all four, even though three of them cannot be
	# rescued yet. They are [proposal] and the author's to overwrite.
	for i in 4:
		_check("predecessor %s has a name" % ["one", "two", "three", "four"][i],
			DialogueLines.display_name("pred%d" % i) != "")
	for id in ["goddess", "blacksmith", "merchant"]:
		_check("'%s' has a name over the box" % id,
			DialogueLines.display_name(id) != "")


## -------------------------------------------------------------- B
## Two things the author asked for in one sentence, and they pull in
## opposite directions: the FIRST conversation has to introduce these
## people and the game, and after that the script may only change when
## somebody new comes home from a floor nobody had reached.
func _section_changes() -> void:
	var nobody: Array[int] = []
	var one: Array[int] = [0]
	var two: Array[int] = [0, 1]
	var three: Array[int] = [0, 1, 2]
	var four: Array[int] = [0, 1, 2, 3]

	# The depth is the only thing the script branches on, and §3's descent
	# gate is why that is the same as "who arrived last".
	_check("an empty hall is nobody deep", DialogueLines.newest_home(nobody) == -1,
		"%d" % DialogueLines.newest_home(nobody))
	_check("the deepest rescue is the one the hall is keyed on",
		DialogueLines.newest_home(two) == 1 and DialogueLines.newest_home(four) == 3)
	_check("an index outside the four is not somebody",
		DialogueLines.newest_home([9] as Array[int]) == -1,
		"%d" % DialogueLines.newest_home([9] as Array[int]))
	_check("all_home is membership, not a count",
		DialogueLines.all_home(four)
		and not DialogueLines.all_home([0, 0, 0, 0] as Array[int]))

	# Each of the four changes all three residents, once.
	for id in ["goddess", "blacksmith", "merchant"]:
		var scripts: Array = []
		for roster in [nobody, one, two, three, four]:
			var typed: Array[int] = []
			typed.assign(roster)
			scripts.append("\u0001".join(DialogueLines.lines_for(id, typed)))
		var distinct := {}
		for text in scripts:
			distinct[text] = true
		_check("the %s has five different conversations, one per arrival" % id,
			distinct.size() == 5, "%d distinct" % distinct.size())

	# The first one is the introduction, and it is the only place this
	# game explains itself: §8 is [decided] that the UI says nothing.
	var intro := DialogueLines.lines_for("goddess", nobody)
	var after_oren := DialogueLines.lines_for("goddess", one)
	_check("the goddess's first conversation is the longest one she has",
		intro.size() > after_oren.size(),
		"%d against %d" % [intro.size(), after_oren.size()])
	for word in ["miasma", "four floors", "catch you when you die"]:
		_check("and it explains '%s'" % word, word in "\n".join(intro))
	var smith_intro := "\n".join(DialogueLines.lines_for("blacksmith", nobody))
	for name in DialogueLines.PREDECESSOR_NAMES:
		_check("the blacksmith's first conversation names %s" % name,
			name.capitalize() in smith_intro)
	_note("nobody is home, and between them the three of them have told the whole premise")

	# After that she notices the person, by name, one at a time.
	for i in 4:
		var roster: Array[int] = []
		for k in i + 1:
			roster.append(k)
		var said := "\n".join(DialogueLines.lines_for("goddess", roster))
		var who: String = DialogueLines.PREDECESSOR_NAMES[i].capitalize()
		_check("with %s newly home the goddess talks about %s" % [who, who],
			who in said, said.split("\n")[0])

	# Keyed on depth, not on the set: a roster that only reaches the third
	# floor says the same thing however it got there. Unreachable in the
	# real game -- the gate forbids it -- and asserted so that the rule is
	# a rule rather than an accident of which rosters got tried.
	_check("the script follows the deepest arrival and nothing else",
		DialogueLines.lines_for("goddess", [2] as Array[int])
			== DialogueLines.lines_for("goddess", three))

	# The hall reads the file, so the same change has to survive the trip.
	_wipe()
	SaveFile.new(TEST_SAVE).save_rescued(one)
	var hall := await _open(TEST_SAVE)
	var goddess := _talker(hall, "goddess")
	hall.talk_to(goddess)
	var line := hall.dialogue().current_line()
	_check("the hall opens the script for the roster it read",
		line == after_oren[0], line)
	_check("and the box knows who is talking",
		hall.dialogue().speaker() == DialogueLines.display_name("goddess"),
		hall.dialogue().speaker())
	await _close(hall)
	_wipe()


## -------------------------------------------------------------- C
## The box on its own. §4 lists it as [proposal]; this is what the
## proposal turned out to be.
func _section_box() -> void:
	var hall := await _open()
	var box := hall.dialogue()

	_check("a fresh hall has a closed box", not box.is_open())
	_check("a closed box is invisible", not box.visible)
	_check("a closed box is on no line", box.line_index() == -1,
		"%d" % box.line_index())
	_check("and says nothing", box.current_line() == "")

	# An empty script opens nothing. A grey rectangle with no words in it
	# is a box the player cannot dismiss.
	box.open("NOBODY", PackedStringArray())
	_check("an empty script opens no box", not box.is_open())

	var script := PackedStringArray(["one.", "two.", "three."])
	box.open("TESTER", script)
	_check("three lines open the box", box.is_open())
	_check("the box is visible", box.visible)
	_check("on line zero", box.line_index() == 0, "%d" % box.line_index())
	_check("the box knows how long the script is", box.line_count() == 3,
		"%d" % box.line_count())

	var seen: Array[String] = []
	var guard := 0
	while box.is_open() and guard < 10:
		seen.append(box.current_line())
		box.advance()
		guard += 1
	_check("the key walks every line exactly once, in order",
		seen == ["one.", "two.", "three."], str(seen))
	_check("and the box closes past the last one", not box.is_open())
	_check("advancing a closed box does nothing", _safe_advance(box))

	# Closing blanks the labels. Section H depends on this.
	box.open("TESTER", PackedStringArray(["something with a word in it."]))
	box.close()
	var labels: Array[Label] = []
	_labels(box, labels)
	var leftovers := 0
	for label in labels:
		if label.text != "":
			leftovers += 1
	_check("a closed box leaves no words behind", leftovers == 0,
		"%d labels still set" % leftovers)

	_check("the box carries no CanvasLayer of its own",
		box.get_node_or_null(^"CanvasLayer") == null)
	_note("the hall's fixed camera is why a world-space box is a screen-space box")
	await _close(hall)


func _safe_advance(box: DialogueBox) -> bool:
	box.advance()
	return not box.is_open() and box.line_index() == -1


## -------------------------------------------------------------- D
## §7.2's input table is [decided]: one key opens a chest, talks to an NPC
## and uses the floor door. Talking is the middle one and it needs reach.
func _section_reach() -> void:
	var hall := await _open()

	await _stand(hall, NOBODY_X)
	_check("standing in the middle of the hall, nobody is in reach",
		hall.talker_in_reach() == null)
	await _tap(KEY_E)
	_check("and pressing the key opens nothing", not hall.dialogue().is_open())

	await _stand(hall, BLACKSMITH_X)
	var near := hall.talker_in_reach()
	_check("standing beside the blacksmith, he is in reach", near != null)
	_check("and he is the one in reach, not somebody else",
		near != null and near.speaker_id == "blacksmith",
		"" if near == null else near.speaker_id)
	await _tap(KEY_E)
	_check("the key starts the conversation", hall.dialogue().is_open())
	_check("with his first line",
		hall.dialogue().current_line()
			== DialogueLines.lines_for("blacksmith", hall.rescued)[0],
		hall.dialogue().current_line())

	# Walk away mid-conversation. The box is not a tether -- it stays
	# until it is read or cancelled, because a box that vanishes when the
	# player's thumb slips is a line the player never gets to finish.
	await _stand(hall, NOBODY_X)
	_check("walking away does not close the box", hall.dialogue().is_open())
	await _tap(KEY_E)
	_check("and the key still advances it from over there",
		hall.dialogue().line_index() == 1,
		"%d" % hall.dialogue().line_index())

	await _close(hall)


## -------------------------------------------------------------- E
## The precedence written in `shrine.gd`: an open box swallows the key,
## then a talker, then the stair. The hall's own spacing makes the first
## clash impossible, so the fixture builds it on purpose.
func _section_precedence() -> void:
	var hall := await _open()
	var stair: Area2D = hall.get_node(^"Stair")
	stair.global_position = Vector2(BLACKSMITH_X, 238.0)
	print("      stair moved onto the blacksmith at x %.1f" % BLACKSMITH_X)
	await _stand(hall, BLACKSMITH_X)

	_check("the fixture is on the stair", hall.player_at_stair())
	_check("and beside the blacksmith", hall.talker_in_reach() != null)

	await _tap(KEY_E)
	_check("the key talks rather than descends", hall.dialogue().is_open())
	# `descend()` is `change_scene_to_file`, which would replace the
	# tree's current scene on the next idle frame. Nothing has.
	_check("the hall did not change scene",
		hall.is_inside_tree() and current_scene == null,
		"current_scene %s" % current_scene)

	var before := hall.dialogue().line_index()
	await _tap(KEY_E)
	_check("the next press advances the line, it does not descend",
		hall.dialogue().line_index() == before + 1,
		"%d -> %d" % [before, hall.dialogue().line_index()])
	_check("and the hall is still the hall", hall.is_inside_tree())

	# ESC inside a conversation ends the conversation. Outside one it
	# leaves the game, which is what `test_shrine.gd` section G covers.
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	root.get_viewport().push_input(esc)
	await _advance(1)
	_check("ESC closes the box instead of quitting to the title",
		not hall.dialogue().is_open())
	_check("and the hall is still in the tree", hall.is_inside_tree())
	_note("a player who presses ESC to leave a dialogue should not lose their run")

	await _close(hall)


## -------------------------------------------------------------- F
## §7.1: "three people and four grey outlines". An outline is not a
## person and does not have a voice.
func _section_ghosts() -> void:
	_wipe()
	var hall := await _open()
	_check("with nobody home, no reserved place talks",
		_enabled_places(hall) == 0, "%d enabled" % _enabled_places(hall))

	await _stand(hall, PLACE0_X)
	_check("standing in the first reserved place, nobody is in reach",
		hall.talker_in_reach() == null)
	await _tap(KEY_E)
	_check("and the key opens nothing", not hall.dialogue().is_open())
	await _close(hall)

	SaveFile.new(TEST_SAVE).save_rescued([0] as Array[int])
	var home := await _open(TEST_SAVE)
	_check("with one home, exactly one reserved place talks",
		_enabled_places(home) == 1, "%d enabled" % _enabled_places(home))
	await _stand(home, PLACE0_X)
	var who := home.talker_in_reach()
	_check("and he is standing where his outline was", who != null)
	_check("and he is the first predecessor",
		who != null and who.speaker_id == "pred0",
		"" if who == null else who.speaker_id)
	await _tap(KEY_E)
	_check("he talks", home.dialogue().is_open())
	_check("under his own name",
		home.dialogue().speaker() == DialogueLines.display_name("pred0"),
		home.dialogue().speaker())
	_note("the roster writes the sprite and the voice from one read")
	await _close(home)
	_wipe()


func _enabled_places(hall: Shrine) -> int:
	var n := 0
	for talker in hall.talkers():
		if talker.speaker_id.begins_with("pred") and talker.enabled:
			n += 1
	return n


## -------------------------------------------------------------- G
## Seven voices, one prompt. §7.1's three people plus §2's four reserved
## places, and the hall is the thing that decides which one is lit.
func _section_prompts() -> void:
	var hall := await _open()

	var ids: Array[String] = []
	for talker in hall.talkers():
		ids.append(talker.speaker_id)
	_check("the hall holds seven talkers, left to right", ids == EXPECTED_IDS,
		str(ids))
	_check("and `DialogueLines` lists the same seven",
		DialogueLines.SPEAKER_IDS == EXPECTED_IDS,
		str(DialogueLines.SPEAKER_IDS))

	await _stand(hall, NOBODY_X)
	_check("no prompt when nobody is in reach", _lit(hall) == 0,
		"%d lit" % _lit(hall))

	for spot in [[BLACKSMITH_X, "blacksmith"], [MERCHANT_X, "merchant"],
			[GODDESS_X, "goddess"]]:
		await _stand(hall, spot[0])
		_check("beside the %s, exactly one prompt is lit" % spot[1],
			_lit(hall) == 1, "%d lit" % _lit(hall))

	# The stair's prompt and a talker's prompt are never lit together.
	await _stand(hall, BLACKSMITH_X)
	var stair_prompt: Label = hall.get_node(^"Stair/Prompt")
	_check("and the stair's prompt is not one of them", not stair_prompt.visible)

	await _tap(KEY_E)
	_check("the conversation starts", hall.dialogue().is_open())
	await _advance(2)
	_check("and every prompt goes out while somebody is talking",
		_lit(hall) == 0 and not stair_prompt.visible, "%d lit" % _lit(hall))
	await _close(hall)


func _lit(hall: Shrine) -> int:
	var n := 0
	for talker in hall.talkers():
		if talker.prompt_visible():
			n += 1
	return n


## -------------------------------------------------------------- H
## `test_shrine.gd` section E asserts the hall prints no number. This is
## that assertion again with a conversation open on top of it, because the
## box is the one thing in the room made of text.
func _section_no_counter() -> void:
	_wipe()
	SaveFile.new(TEST_SAVE).save_rescued([0] as Array[int])
	var hall := await _open(TEST_SAVE)

	var layers := 0
	var stack: Array[Node] = [hall]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is CanvasLayer:
			layers += 1
		for child in node.get_children():
			stack.append(child)
	_check("still no CanvasLayer of any kind", layers == 0, "%d" % layers)

	var worst := ""
	var bad := 0
	var seen := 0
	for id in EXPECTED_IDS:
		var talker := _talker(hall, id)
		if talker == null or not talker.enabled:
			continue
		hall.talk_to(talker)
		# Bounded. A box that refuses to close should fail this suite,
		# not hang it -- run 11's first mutation crashed section I rather
		# than failing it, and a mutation that spins forever is worse
		# again: `scripts/run-test.sh` kills it at the timeout and prints
		# no check count at all, so the run reads as infrastructure
		# trouble instead of as a caught bug.
		var guard := 0
		while hall.dialogue().is_open() and guard < 32:
			var labels: Array[Label] = []
			_labels(hall, labels)
			for label in labels:
				seen += 1
				if _digits(label.text) > 0:
					bad += 1
					worst = label.text
			hall.dialogue().advance()
			guard += 1
		_check("%s stops talking when the script runs out" % id, guard < 32,
			"%d advances and still open" % guard)
		hall.dialogue().close()
	_check("every label in the hall, on every line of every open conversation",
		seen > 0, "%d label readings" % seen)
	_check("NONE OF THEM STATES A NUMBER", bad == 0, "%d: %s" % [bad, worst])
	_note("one person is home in this hall and nothing on screen, or in anybody's mouth, says so")

	await _close(hall)


func _talker(hall: Shrine, id: String) -> Talker:
	for talker in hall.talkers():
		if talker.speaker_id == id:
			return talker
	return null
