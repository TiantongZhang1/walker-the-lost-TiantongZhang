extends SceneTree
## Assignment 10 — the Shrine: three people, four reserved places, and a
## room that is its own progress bar.
##
##   ./scripts/run-test.sh test_shrine.gd 60
##
## **What the design document asks for, and what each section checks.**
##
## | § | Sentence | Section |
## |---|---|---|
## | §7.1 | "The Shrine starts with three people and four grey outlines" | A |
## | §2 | "the player can see how many are still missing before they know who any of them are" | B, D |
## | §7.1 | "The player is playing to walk back into a room that has changed" | C |
## | §2 | "two progress bars and only one of them is in the UI... the invisible one is how many people are standing in the room" | E |
## | §8 | "one fixed camera position that never changes for the whole game" | F |
## | §7.2 | "Interact: ... use the floor door" | G |
## | §10 | "which predecessors have been rescued, which is what the Shrine reads" | H, I |
##
## **The save path is injected in every section.** `shrine.gd` ships with
## an empty path and `shrine_boot.gd` hands it the real one only in a
## windowed session — so a headless suite reads nothing by default, and the
## sections that need a roster write their own file in `user://` under a
## test-only name. `CHANGE-BRIEF.md` §3 rule 5 is the rule being kept: a
## test never touches the player's real save.
##
## **The test contract is kept.** This file reads `shrine.rescued`,
## `shrine.place_count()`, `shrine.people_home()`, `shrine.last_message`,
## the scene's own nodes, and the save file's bytes at a path it chose. The
## only methods it calls are public ones the game calls: `Shrine.reload`,
## `Shrine.descend`, `SaveFile.save_rescued`.

const SHRINE := "res://features/shrine/shrine.tscn"
const MAIN := "res://game/main.tscn"
const SPRITES := "res://assets/sprites/"
## A path of this suite's own. Never `the_lost_save.json`.
const TEST_SAVE := "user://test_shrine_roster.json"

## The design document's four. `SaveFile.PREDECESSOR_COUNT` is the same
## number; it is written out here because a test that reads its expectation
## off the thing under test asserts nothing.
const EXPECTED_PLACES := 4
const EXPECTED_PEOPLE := 3
## The hall's floor surface: `Floor` sits at y 340 with a 640 x 160 box.
## Written out rather than read, for the reason every other suite here
## gives: a test that derives its expectation from the thing under test
## asserts nothing.
const SHRINE_FLOOR_Y := 246.0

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
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(TEST_SAVE)


## A hall with a roster already on disk. `path` empty means: no save at all.
func _open(path := "") -> Shrine:
	var hall: Shrine = load(SHRINE).instantiate()
	hall.save_path = path
	root.add_child(hall)
	await process_frame
	await process_frame
	return hall


func _close(hall: Node) -> void:
	hall.queue_free()
	await process_frame


func _labels(node: Node, out: Array[Label]) -> void:
	if node is Label:
		out.append(node)
	for child in node.get_children():
		_labels(child, out)


func _init() -> void:
	await process_frame
	_wipe()
	print("=== A · three people and four reserved places ===")
	await _section_population()
	print("\n=== B · with nobody home, every place is a ghost ===")
	await _section_empty()
	print("\n=== C · the room has changed ===")
	await _section_changed()
	print("\n=== D · a person fits where their ghost stood ===")
	await _section_fits()
	print("\n=== E · nothing in the hall says a number ===")
	await _section_no_counter()
	print("\n=== F · one fixed camera ===")
	await _section_camera()
	print("\n=== G · the stair is the only way down ===")
	await _section_stair()
	print("\n=== H · the roster survives the trip, both ways ===")
	await _section_roster_file()
	print("\n=== I · a hall that cannot read the save stays empty ===")
	await _section_unreadable()
	print("\n=== J · clearing the floor is what rescues somebody ===")
	await _section_the_link()
	_wipe()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## -------------------------------------------------------------- A
func _section_population() -> void:
	var hall := await _open()

	_check("the hall has %d reserved places" % EXPECTED_PLACES,
		hall.place_count() == EXPECTED_PLACES, "%d" % hall.place_count())
	_check("and the save layer agrees there are that many",
		SaveFile.PREDECESSOR_COUNT == EXPECTED_PLACES,
		"%d" % SaveFile.PREDECESSOR_COUNT)

	var people: Node = hall.get_node(^"People")
	_check("%d people are already in it" % EXPECTED_PEOPLE,
		people.get_child_count() == EXPECTED_PEOPLE,
		"%d" % people.get_child_count())
	for who in ["Goddess", "Blacksmith", "Merchant"]:
		_check("the %s is there" % who.to_lower(),
			people.get_node_or_null(NodePath(who)) != null)

	# They have to be three different pictures, or the hall is one person
	# standing in three places. `make_shrine_sprites.py` asserts the
	# silhouettes differ; this asserts the SCENE used three of them.
	var used := {}
	for child in people.get_children():
		used[(child as Sprite2D).texture.resource_path] = true
	_check("drawn with three different sprites", used.size() == EXPECTED_PEOPLE,
		"%d distinct" % used.size())

	# §5: the goddess is the respawn point, so she stands by the fire.
	_check("there is an altar to light the hall",
		hall.get_node_or_null(^"Altar") != null)

	await _close(hall)


## -------------------------------------------------------------- B
func _section_empty() -> void:
	var hall := await _open()
	_check("nobody is home", hall.people_home() == 0,
		"%d" % hall.people_home())
	_check("and the roster is empty", hall.rescued.is_empty())
	var ghost := load(SPRITES + "outline.png")
	for i in hall.place_count():
		var slot: Sprite2D = hall.get_node(^"Places").get_child(i)
		_check("place %d is a ghost" % i, slot.texture == ghost,
			slot.texture.resource_path)
	_check("an unset path reads nothing and says so",
		hall.last_message.contains("no save path"), hall.last_message)
	await _close(hall)


## -------------------------------------------------------------- C
## The sentence the whole feature exists for.
func _section_changed() -> void:
	_wipe()
	var before := await _open(TEST_SAVE)
	var empty_textures: Array[Texture2D] = []
	for i in before.place_count():
		empty_textures.append((before.get_node(^"Places").get_child(i) as Sprite2D).texture)
	_check("first visit: nobody home", before.people_home() == 0)
	await _close(before)

	# Clear floor one. The game writes this through `Progress`; this suite
	# writes it through the same public door the game does.
	var write := SaveFile.new(TEST_SAVE).save_rescued([0] as Array[int])
	_check("the rescue was written", write.ok(), write.message)

	var after := await _open(TEST_SAVE)
	_check("second visit: one person home", after.people_home() == 1,
		"%d" % after.people_home())
	var want: Array[int] = [0]
	_check("and the roster says who", after.rescued == want,
		str(after.rescued))

	var places: Node = after.get_node(^"Places")
	_check("place 0 is no longer a ghost",
		(places.get_child(0) as Sprite2D).texture != empty_textures[0])
	_check("place 0 is the man you purified",
		(places.get_child(0) as Sprite2D).texture.resource_path
			== SPRITES + "guard_human.png",
		(places.get_child(0) as Sprite2D).texture.resource_path)
	# **The other three stay empty, and that is the point of four.**
	for i in range(1, after.place_count()):
		_check("place %d is still a ghost" % i,
			(places.get_child(i) as Sprite2D).texture == empty_textures[i])
	_check("a rescued person is not drawn faded",
		(places.get_child(0) as Sprite2D).modulate == Color.WHITE)

	await _close(after)


## -------------------------------------------------------------- D
## A texture swap on a node that does not move: the same rule the guard's
## human form and the chest's lid are held to.
func _section_fits() -> void:
	var ghost: Texture2D = load(SPRITES + "outline.png")
	var person: Texture2D = load(SPRITES + "guard_human.png")
	_check("the ghost and the person are the same size",
		ghost.get_size() == person.get_size(),
		"%s against %s" % [str(ghost.get_size()), str(person.get_size())])

	var g := ghost.get_image()
	var p := person.get_image()
	var stray := 0
	var cover := 0
	for y in g.get_height():
		for x in g.get_width():
			var in_person := p.get_pixel(x, y).a > 0.0
			var in_ghost := g.get_pixel(x, y).a > 0.0
			if in_person and not in_ghost:
				stray += 1
			elif in_ghost and not in_person:
				cover += 1
	_check("the person does not stick out of their own ghost", stray == 0,
		"%d stray pixels" % stray)
	_note("the ghost is %d px larger than the man who fills it" % cover)

	# A ghost that is not grey is a portrait, and §2 says the player must
	# not know who they are yet.
	var hues := {}
	for y in g.get_height():
		for x in g.get_width():
			var c := g.get_pixel(x, y)
			if c.a > 0.0:
				hues[c.to_html()] = true
	_check("the ghost is one flat colour", hues.size() == 1,
		"%d colours" % hues.size())


## -------------------------------------------------------------- E
## §2, [decided]: "two progress bars and only one of them is in the UI...
## the invisible one is how many people are standing in the room you come
## home to." So the hall must not print a count anywhere.
func _section_no_counter() -> void:
	_wipe()
	SaveFile.new(TEST_SAVE).save_rescued([0] as Array[int])
	var hall := await _open(TEST_SAVE)

	_check("the hall has no HUD layer",
		hall.get_node_or_null(^"HUD") == null)
	var layers := 0
	var stack: Array[Node] = [hall]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is CanvasLayer:
			layers += 1
		for child in node.get_children():
			stack.append(child)
	_check("and no CanvasLayer of any kind", layers == 0, "%d" % layers)

	# Every label in the hall, including the two control hints. None of
	# them may carry a digit: a digit here is a counter.
	var labels: Array[Label] = []
	_labels(hall, labels)
	_check("the hall has labels at all (the control hints)",
		labels.size() >= 1, "%d" % labels.size())
	for label in labels:
		var digits := 0
		for ch in label.text:
			if ch >= "0" and ch <= "9":
				digits += 1
		_check("'%s' states no number" % label.text, digits == 0,
			"%d digits" % digits)
	_note("one person is home in this hall and nothing on screen says so")

	await _close(hall)


## -------------------------------------------------------------- F
func _section_camera() -> void:
	var hall := await _open()
	var cam: Camera2D = hall.get_node(^"Camera2D")
	var where := cam.global_position
	_check("the hall's camera is a plain Camera2D",
		cam.get_script() == null)

	# Walk the player the width of the hall and look again. §8 makes this
	# a graphics decision: two visits are comparable only if they are the
	# same photograph.
	var player: Player = hall.get_node(^"Player")
	for x in [60.0, 320.0, 600.0]:
		player.global_position.x = x
		for _i in 4:
			await process_frame
	_check("it has not moved", cam.global_position == where,
		"%s -> %s" % [str(where), str(cam.global_position)])
	await _close(hall)


## -------------------------------------------------------------- G
func _section_stair() -> void:
	var hall := await _open()
	var player: Player = hall.get_node(^"Player")
	var stair: Area2D = hall.get_node(^"Stair")
	var prompt: Label = hall.get_node(^"Stair/Prompt")

	# The hall is a new room with a floor at a different height from the
	# dungeon's, and a player who spawns above it and never lands would
	# look exactly like a player who landed -- the sprite is 32 px tall
	# around a 28 px body, so the drawn feet sit above the collider either
	# way. So the number gets asserted rather than looked at.
	for _i in 60:
		await process_frame
	_check("the player lands on the hall's floor",
		absf(player.global_position.y - SHRINE_FLOOR_Y) <= 1.0,
		"y %.2f against %.2f" % [player.global_position.y, SHRINE_FLOOR_Y])

	player.global_position = Vector2(500, SHRINE_FLOOR_Y)
	for _i in 6:
		await process_frame
	_check("across the hall, the player is not at the stair",
		not hall.player_at_stair())
	_check("and the prompt is hidden", not prompt.visible)

	player.global_position = stair.global_position
	for _i in 6:
		await process_frame
	_check("standing on it, the player is at the stair",
		hall.player_at_stair())
	_check("and the prompt is shown", prompt.visible)
	_check("the way down exists", hall.has_method("descend"))
	_check("and the way out", hall.has_method("to_menu"))
	# Both doors are strings in the inspector, which is exactly the kind of
	# thing that still points at a file somebody renamed.
	_check("the stair leads to a scene that exists",
		ResourceLoader.exists(hall.floor_scene), hall.floor_scene)
	_check("so does the way out",
		ResourceLoader.exists(hall.menu_scene), hall.menu_scene)
	_note("`descend` is not CALLED here: it changes the scene, which would "
		+ "take this suite's tree with it")
	await _close(hall)


## -------------------------------------------------------------- H
## The field is additive and the version did not move, so the two writers
## must not wipe each other. That is the whole risk of the design.
func _section_roster_file() -> void:
	_wipe()
	var file := SaveFile.new(TEST_SAVE)

	var a := file.save_rescued([0] as Array[int])
	_check("a roster can be saved with no best time", a.ok(), a.message)
	var read := file.load_best()
	_check("and reads back", read.status == SaveFile.Status.OK, read.message)
	var want: Array[int] = [0]
	_check("with the roster", read.rescued == want, str(read.rescued))
	_check("and no best, rather than a corrupt one", read.best_s < 0.0,
		"%f" % read.best_s)

	var b := file.save_best(12.5)
	_check("saving a best keeps the roster", b.rescued == want,
		str(b.rescued))
	read = file.load_best()
	_check("on disk too", read.rescued == want, str(read.rescued))
	_check("and the best is there", is_equal_approx(read.best_s, 12.5),
		"%f" % read.best_s)

	var c := file.save_rescued([0, 0] as Array[int])
	_check("saving a roster keeps the best",
		is_equal_approx(c.best_s, 12.5), "%f" % c.best_s)
	_check("and a repeat rescue is not a second person",
		c.rescued == want, str(c.rescued))

	# Out of range is an error: something wrote a predecessor this game
	# does not have.
	_write_raw('{"version": 1, "best_guard_clear_s": 1.0, "rescued": [9]}')
	read = file.load_best()
	_check("predecessor 9 is corrupt, not ignored",
		read.status == SaveFile.Status.CORRUPT, read.message)
	_write_raw('{"version": 1, "best_guard_clear_s": 1.0, "rescued": "one"}')
	read = file.load_best()
	_check("a roster that is not a list is corrupt",
		read.status == SaveFile.Status.CORRUPT, read.message)

	# A file from before this field existed is NOT corrupt. That is the
	# reason the version did not move.
	_write_raw('{"version": 1, "best_guard_clear_s": 3.25}')
	read = file.load_best()
	_check("a save written before the roster existed still loads",
		read.status == SaveFile.Status.OK, read.message)
	_check("as a hall with nobody in it", read.rescued.is_empty(),
		str(read.rescued))
	_check("keeping its best", is_equal_approx(read.best_s, 3.25),
		"%f" % read.best_s)

	# **A mutation survived here and this is what was done about it.**
	# `shrine.gd` discards the roster unless the status is OK. Deleting
	# that condition changes nothing today -- every failing `Result`
	# already carries an empty roster, so the hall is empty either way.
	# Mutation M3 of this run survived for exactly that reason, and the
	# same thing happened to `invulnerable`'s state guard in run 10.
	#
	# Rather than contrive an assertion that only that mutation fails, the
	# CONTRACT the hall is leaning on gets pinned instead: no failing read
	# ever hands back a roster. Break that and the guard starts mattering
	# -- and these four checks go red first.
	var bad := {
		"newer than this build": '{"version": 99, "rescued": [0]}',
		"a negative best": '{"version": 1, "rescued": [0], "best_guard_clear_s": -4.0}',
		"not json at all": "{ not json",
		"no version": '{"rescued": [0], "best_guard_clear_s": 1.0}',
	}
	for why: String in bad:
		_write_raw(bad[why])
		read = file.load_best()
		_check("a read that fails (%s) carries no roster" % why,
			read.status != SaveFile.Status.OK and read.rescued.is_empty(),
			"status %d, roster %s" % [read.status, str(read.rescued)])
	_wipe()
	read = file.load_best()
	_check("and neither does a missing file",
		read.status == SaveFile.Status.MISSING and read.rescued.is_empty(),
		"status %d" % read.status)
	_wipe()


## -------------------------------------------------------------- J
## The join between the two scenes. Everything above tests a hall that was
## handed a roster; this tests the only thing in the game that writes one.
func _section_the_link() -> void:
	var main: Node = load(MAIN).instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	var run: Run = main.get_node(^"Run")
	var progress: Progress = main.get_node(^"Progress")
	var guard: Guard = main.get_node(^"Guard")
	var player: Player = main.get_node(^"Player")
	var drop: KeyDrop = main.get_node(^"KeyDrop")

	_check("floor one belongs to predecessor 0", run.predecessor_index == 0,
		"%d" % run.predecessor_index)
	_check("nobody is rescued while the floor is unfinished",
		progress.rescued.is_empty(), str(progress.rescued))

	# The floor's whole ending, the three steps revision 9.0.7 introduced.
	guard.take_damage(Guard.MAX_HEALTH)
	await process_frame
	drop.key.take()
	await process_frame
	player.global_position = Vector2(1860, 170)
	for _i in 40:
		if run.state == Run.State.CLEARED:
			break
		await process_frame

	_check("the floor cleared", run.state == Run.State.CLEARED)
	var want: Array[int] = [0]
	_check("and predecessor 0 is now home", progress.rescued == want,
		str(progress.rescued))

	# `CHANGE-BRIEF.md` §6's prediction, now with a second hook to keep it
	# honest: a suite that finishes a floor must not touch the player's
	# real save.
	_check("with no path set, nothing reached a disk", progress.save_path == "",
		progress.save_path)
	_note("`record_rescue` is guarded exactly like `record_clear`: empty "
		+ "path writes nothing, headless writes nothing")

	main.queue_free()
	await process_frame


func _write_raw(text: String) -> void:
	var handle := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	handle.store_string(text)
	handle.close()


## -------------------------------------------------------------- I
## Rule 3: warn and stay playable. A hall that cannot read the save is a
## hall with four empty places, not a crash and not a lie.
func _section_unreadable() -> void:
	_wipe()
	_note("the WARNING below is this section's point: a corrupt save warns "
		+ "and the hall still comes up. It is fed deliberately, here.")
	_write_raw("{ this is not json")
	var hall := await _open(TEST_SAVE)
	_check("the hall came up", hall != null)
	_check("with nobody in it", hall.people_home() == 0,
		"%d" % hall.people_home())
	_check("and it says what went wrong", hall.last_message != "",
		hall.last_message)
	await _close(hall)
	_wipe()
