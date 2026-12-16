extends SceneTree
## Assignment 10 — four floors out of one scene and four resources.
##
##   ./scripts/run-test.sh test_floors.gd 60
##
## **What the design document asks for, and what each section checks.**
##
## | § | Sentence | Section |
## |---|---|---|
## | §7.4 [decided] | the four floors and their themes are the author's | A |
## | §8 [proposal] | "01 cold from above -> 02 orange from below -> 03 coloured and raking -> 04 gold from the front" | A, G |
## | — | floor one must come out of a resource exactly as it came out of the scene | **B** |
## | §7.1 | "The player is playing to walk back into a room that has changed" | C |
## | §7.4 | enemies are "reskinned and re-tuned across floors" | D |
## | §3 [decided] | "descend — requires the key from the floor above; floor 1 needs no key" | E |
## | §2 [decided] | the roster is the progress bar, and now also the floor number | E, F |
##
## **Section B is the one that matters.** Everything else here is new
## behaviour; B is the proof that the old behaviour did not move. It
## compares the built room against numbers typed out from the `main.tscn`
## that shipped at run 13, not against the spec -- a test that reads its
## expectation off the thing under test asserts nothing.

const MAIN := "res://game/main.tscn"
const SPECS: Array[String] = [
	"res://features/floor/floor_01.tres",
	"res://features/floor/floor_02.tres",
	"res://features/floor/floor_03.tres",
	"res://features/floor/floor_04.tres",
]
const TEST_SAVE := "user://test_floors_save.json"

## `main.tscn` as it stands, typed out. If a line here has to change,
## floor one changed, and that is the thing this suite exists to notice.
##
## **A10 run 15 changed them, deliberately, and it is the fifth dated
## exception** -- `CHANGE-BRIEF.md` §9.0.18. Floor one was one room with
## one monster in it; it is now an approach with three small ones and an
## arena east of an arch. What this section ASSERTS is unchanged -- that
## floor one's spec reproduces the hand-built scene exactly -- and the
## proof that the rule still bites is that every one of these lines was
## watched going red before it was retyped.
const SHIPPED_PLAYER := Vector2(96, 150)
const SHIPPED_GUARD := Vector2(1400, 150)
const SHIPPED_CHEST := Vector2(1120, 192)
const SHIPPED_DOOR := Vector2(1860, 178)
const SHIPPED_TRAPS: Array[Vector2] = [
	Vector2(180, 200), Vector2(980, 200), Vector2(1740, 200)]
## x, y, width; the height was always 24.
## **The seventh dated exception, and the second this run.** §9.0.21: the
## author's rule is that a boss room has no steps in it, and floor one had
## one at x 1620 between the boss's east post and the door. It is gone from
## `main.tscn` and from `floor_01.tres` together, so the sentence section B
## exists to assert -- *floor one's spec reproduces the hand-built scene
## exactly* -- is still true of both.
const SHIPPED_LEDGES: Array[Vector3] = [
	Vector3(440, 188, 72), Vector3(880, 176, 88)]
const SHIPPED_GUARD_HEALTH := 3
const SHIPPED_POSTS := Vector2(1340, 1500)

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


func _open() -> Node:
	var room: Node = load(MAIN).instantiate()
	root.add_child(room)
	await process_frame
	await process_frame
	return room


func _close(room: Node) -> void:
	room.queue_free()
	await process_frame


func _spec(i: int) -> FloorSpec:
	return load(SPECS[i]) as FloorSpec


func _init() -> void:
	await process_frame
	_wipe()
	print("=== A · four floors, four themes, four light directions ===")
	await _section_specs()
	print("\n=== B · floor one comes out of the resource unchanged ===")
	await _section_floor_one_unmoved()
	print("\n=== C · another spec is another room ===")
	await _section_another_room()
	print("\n=== D · four bosses, reskinned and re-tuned ===")
	await _section_bosses()
	print("\n=== E · the roster is the floor number ===")
	await _section_which_floor()
	print("\n=== F · the hall can now fill all four places ===")
	await _section_the_hall()
	print("\n=== G · the light says how deep you are ===")
	await _section_light()
	print("\n=== H · the names three other scripts look up still exist ===")
	await _section_names()
	await _section_can_you_cross_it()
	await _section_walk_it()
	await _section_four_enemies()
	_wipe()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## -------------------------------------------------------------- A
func _section_specs() -> void:
	var titles := PackedStringArray()
	var themes := PackedStringArray()
	for i in 4:
		var spec := _spec(i)
		_check("floor %d's resource loads" % (i + 1), spec != null)
		if spec == null:
			continue
		_check("and its index is its place in the order", spec.index == i,
			"%d" % spec.index)
		titles.append(spec.title)
		themes.append(spec.theme)
	_check("the four themes are §7.4's, in §7.4's order",
		themes == PackedStringArray(["Flooded Dungeon", "Lava",
			"Ruined Churches", "Temple"]), str(themes))
	_check("and four different titles", titles.size() == 4
		and PackedStringArray(Array(titles).duplicate()).size() == 4, str(titles))

	# §8's rule, which is the only thing in the game that says how deep the
	# player is: there is no floor number on screen and §8 is [decided]
	# about that.
	var lights: Array[int] = []
	for i in 4:
		lights.append(_spec(i).light_from)
	_check("the light goes above, below, raking, front -- once each",
		lights == [FloorSpec.Light.ABOVE, FloorSpec.Light.BELOW,
			FloorSpec.Light.RAKING, FloorSpec.Light.FRONT], str(lights))
	_note("§8: 'the player always knows how deep they are without reading the UI'")

	# Each floor gets exactly one strong colour, and no two floors get the
	# same one -- §8, "dark and low-saturation, with each floor allowed
	# exactly one strong colour".
	var accents := {}
	var walls := {}
	for i in 4:
		accents[_spec(i).accent] = true
		walls[_spec(i).wall] = true
	_check("four different accent colours", accents.size() == 4,
		"%d" % accents.size())
	_check("and four different walls", walls.size() == 4, "%d" % walls.size())


## -------------------------------------------------------------- B
## The one section that is about what did NOT change.
func _section_floor_one_unmoved() -> void:
	var room := await _open()
	var build: FloorBuild = room.get_node(^"FloorBuild")

	_check("a bare main.tscn builds itself as floor one",
		build.spec != null and build.spec.index == 0,
		"" if build.spec == null else build.spec.title)
	_check("because nothing handed it a save path",
		build.save_path == "", build.save_path)

	# **x exactly, y loosely, and the reason is gravity.** The player and
	# the guard are the only two things in this room that fall, and by the
	# second frame they have. The floor decides where along the room they
	# start; the scene decides how high, and physics takes it from there.
	_check("the player starts where the scene put them",
		_placed(room, ^"Player", SHIPPED_PLAYER),
		str((room.get_node(^"Player") as Node2D).position))
	_check("the guard starts where the scene put it",
		_placed(room, ^"Guard", SHIPPED_GUARD),
		str((room.get_node(^"Guard") as Node2D).position))
	_check("the chest stands where the scene put it",
		(room.get_node(^"Chest") as Node2D).position == SHIPPED_CHEST,
		str((room.get_node(^"Chest") as Node2D).position))
	_check("the door stands where the scene put it",
		(room.get_node(^"Door") as Node2D).position == SHIPPED_DOOR,
		str((room.get_node(^"Door") as Node2D).position))

	var traps := room.get_node(^"Traps")
	_check("three traps, as shipped", traps.get_child_count() == 3,
		"%d" % traps.get_child_count())
	for i in mini(3, traps.get_child_count()):
		_check("SpikeTrap%d has not moved" % (i + 1),
			(traps.get_child(i) as Node2D).position == SHIPPED_TRAPS[i],
			str((traps.get_child(i) as Node2D).position))

	var ledges := room.get_node(^"Ledges")
	_check("two ledges, as shipped",
		ledges.get_child_count() == SHIPPED_LEDGES.size(),
		"%d" % ledges.get_child_count())
	for i in mini(SHIPPED_LEDGES.size(), ledges.get_child_count()):
		var body := ledges.get_child(i) as StaticBody2D
		var want := SHIPPED_LEDGES[i]
		var shape := (body.get_node(^"CollisionShape2D")
			as CollisionShape2D).shape as RectangleShape2D
		_check("%s is where it was, and the size it was" % body.name,
			body.position == Vector2(want.x, want.y)
				and is_equal_approx(shape.size.x, want.z)
				and is_equal_approx(shape.size.y, 24.0),
			"%s %s" % [str(body.position), str(shape.size)])

	var guard: Guard = room.get_node(^"Guard")
	_check("the boss still has three health", guard.max_health == SHIPPED_GUARD_HEALTH
		and guard.health == SHIPPED_GUARD_HEALTH,
		"%d / %d" % [guard.health, guard.max_health])
	_check("and patrols the posts it always patrolled",
		is_equal_approx(guard.post_west, SHIPPED_POSTS.x)
			and is_equal_approx(guard.post_east, SHIPPED_POSTS.y),
		"%.0f .. %.0f" % [guard.post_west, guard.post_east])
	_check("and the floor tile is not tinted",
		(room.get_node(^"Floor/Sprite2D") as CanvasItem).modulate == Color.WHITE)
	_note("CHANGE-BRIEF §6 fixed that tile before the trap sprite was drawn; "
		+ "eight A5 predictions are stated against it")

	var back := room.get_node(^"Backdrop")
	_check("the wall is the colour room_backdrop.gd has always drawn",
		back.wall.is_equal_approx(Color("1b1620")), str(back.wall))
	_check("and the torches are all eight of them",
		back.torch_x.size() == 8, "%d" % back.torch_x.size())
	await _close(room)


## -------------------------------------------------------------- C
func _section_another_room() -> void:
	var room := await _open()
	var build: FloorBuild = room.get_node(^"FloorBuild")
	var before_ledges := room.get_node(^"Ledges").get_child_count()

	build.apply(_spec(2))
	await process_frame
	var ledges := room.get_node(^"Ledges")
	_check("floor three has more ledges than floor one",
		ledges.get_child_count() > before_ledges,
		"%d -> %d" % [before_ledges, ledges.get_child_count()])
	_check("and they go higher", _highest(ledges) < 150.0,
		"top ledge at y %.0f" % _highest(ledges))
	_note("§7.4: floor three's hazard is 'verticality and sightlines'")

	var back := room.get_node(^"Backdrop")
	_check("the wall repainted",
		not back.wall.is_equal_approx(Color("1b1620")), str(back.wall))
	_check("the floor tile is tinted now",
		(room.get_node(^"Floor/Sprite2D") as CanvasItem).modulate != Color.WHITE)
	_check("and there are no wall torches on floor three",
		back.torch_x.is_empty(), "%d" % back.torch_x.size())

	# And back again, which is what happens when the player dies on floor
	# three and the scene is rebuilt for a retry.
	build.apply(_spec(0))
	await process_frame
	# Floor three climbs on seven ledges and floor one has two, so the
	# count going back is the count the spec asks for and not the count
	# the last floor left behind. Derived from SHIPPED_LEDGES rather than
	# typed, so removing one does not need this line edited twice.
	_check("applying floor one again restores its own ledges",
		room.get_node(^"Ledges").get_child_count() == SHIPPED_LEDGES.size(),
		"%d of %d" % [room.get_node(^"Ledges").get_child_count(),
			SHIPPED_LEDGES.size()])
	_check("and the wall",
		(room.get_node(^"Backdrop")).wall.is_equal_approx(Color("1b1620")),
		str((room.get_node(^"Backdrop")).wall))

	# Floor three carries four traps and floor one carries three, so going
	# back leaves a spare. **It is parked, never freed** --
	# `capture_particles.gd`, `cost_effects.gd` and `gpu_cost_effects.gd`
	# all look `SpikeTrap1..3` up by name, and a builder that destroyed the
	# extras would pass every other check in this file and break all three
	# the first time a player died on a deeper floor.
	var traps := room.get_node(^"Traps")
	_check("the spare trap survives the trip back from floor three",
		traps.get_child_count() == 4, "%d children" % traps.get_child_count())
	var parked := 0
	var in_room := 0
	for i in traps.get_child_count():
		var at := (traps.get_child(i) as Node2D).position.x
		if at < 0.0:
			parked += 1
		else:
			in_room += 1
	_check("floor one's three stand in the room", in_room == 3, "%d" % in_room)
	_check("and the fourth is parked off the west edge", parked == 1,
		"%d" % parked)

	# Every one of the four floors puts the door at the room's east end, so
	# nothing above can tell `door_x` being read from being ignored. This
	# moves it on purpose.
	var moved: FloorSpec = _spec(0).duplicate()
	moved.door_x = 960.0
	build.apply(moved)
	await process_frame
	_check("THE DOOR GOES WHERE THE SPEC PUTS IT",
		_placed(room, ^"Door", Vector2(960, SHIPPED_DOOR.y)),
		str((room.get_node(^"Door") as Node2D).position))
	build.apply(_spec(0))
	await process_frame
	_check("and back to the east wall when floor one is reapplied",
		_placed(room, ^"Door", SHIPPED_DOOR))
	await _close(room)


## Exactly on x, within a few pixels on y -- a falling body is not a
## misplaced one. **A colour is compared approximately for the same kind
## of reason:** `Color("1b1620")` and the eight-digit decimal a `.tres`
## stores are the same colour and not the same float.
func _placed(room: Node, path: NodePath, want: Vector2) -> bool:
	var node := room.get_node(path) as Node2D
	return is_equal_approx(node.position.x, want.x) \
		and absf(node.position.y - want.y) < 4.0


func _highest(ledges: Node) -> float:
	var top := 1000.0
	for child in ledges.get_children():
		top = minf(top, (child as Node2D).position.y)
	return top


## -------------------------------------------------------------- D
func _section_bosses() -> void:
	var healths: Array[int] = []
	var monsters := {}
	var humans := {}
	for i in 4:
		var spec := _spec(i)
		healths.append(spec.guard_health)
		if spec.monster_texture != null:
			monsters[spec.monster_texture.resource_path] = true
		if spec.human_texture != null:
			humans[spec.human_texture.resource_path] = true
	_check("the boss never gets easier going down",
		healths[0] <= healths[1] and healths[1] <= healths[2]
			and healths[2] <= healths[3], str(healths))
	_check("and floor four's is the hardest", healths[3] > healths[0],
		str(healths))
	_note("§7.4: 'Floor 4 ... puts the difficulty entirely into the fight'")
	# A10 run 15: floor one names a monster now -- the slime -- so all
	# four do. It still names no HUMAN, because the man it turns back
	# into is `guard.gd`'s own `HUMAN_TEXTURE`, which is OREN.
	_check("all four floors name their own monster texture",
		monsters.size() == 4, "%d" % monsters.size())
	_check("and floors two to four their own human texture",
		humans.size() == 3, "%d" % humans.size())
	_check("floor one names no human, so it keeps guard.tscn's own",
		_spec(0).human_texture == null)
	_check("and the four monsters are four different pictures",
		monsters.size() == 4, ", ".join(PackedStringArray(monsters.keys())))

	var room := await _open()
	var build: FloorBuild = room.get_node(^"FloorBuild")
	var guard: Guard = room.get_node(^"Guard")
	build.apply(_spec(3))
	await process_frame
	_check("floor four's boss is built with floor four's health",
		guard.health == _spec(3).guard_health
			and guard.max_health == _spec(3).guard_health,
		"%d / %d" % [guard.health, guard.max_health])
	# The pips are derived, never typed. A row that still drew three over a
	# six-health boss is the exact failure `health_pips.gd` was written to
	# avoid, one level up.
	_check("and its health row has one pip per point",
		HealthPips.pip_count(guard.max_health) == _spec(3).guard_health,
		"%d" % HealthPips.pip_count(guard.max_health))
	_check("the row is wider than floor one's",
		HealthPips.row_rect(guard.max_health).size.x
			> HealthPips.row_rect(3).size.x,
		"%.1f against %.1f" % [HealthPips.row_rect(guard.max_health).size.x,
			HealthPips.row_rect(3).size.x])
	_check("and it wears floor four's face",
		(guard.get_node(^"Sprite2D") as Sprite2D).texture
			== _spec(3).monster_texture)
	await _close(room)


## -------------------------------------------------------------- E
## §3's flow chart: "[descend -- requires the key from the floor above;
## floor 1 needs no key]". The four are therefore always met in order, so
## the number of predecessors already home IS the floor you are on, and
## the save already holds it.
func _section_which_floor() -> void:
	var cases: Array = [
		[[] as Array[int], 0, "nobody home"],
		[[0] as Array[int], 1, "floor one cleared"],
		[[0, 1] as Array[int], 2, "two cleared"],
		[[0, 1, 2] as Array[int], 3, "three cleared"],
		[[0, 1, 2, 3] as Array[int], 3, "all four cleared"],
	]
	for case in cases:
		_wipe()
		var roster: Array[int] = case[0]
		if not roster.is_empty():
			SaveFile.new(TEST_SAVE).save_rescued(roster)
		var build := FloorBuild.new()
		build.save_path = TEST_SAVE
		var chose: FloorSpec = build._choose()
		_check("%s -> floor %d" % [case[2], int(case[1]) + 1],
			chose != null and chose.index == int(case[1]),
			"" if chose == null else chose.title)
		build.free()
	_note("the last one is clamped: there is no floor five to fall off")

	# An unreadable file is floor one, which is the same answer the hall
	# gives to the same question. `shrine.gd` and this node must not be
	# able to disagree, because the stair and the room are the same trip.
	_wipe()
	var handle := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	handle.store_string("{ not json")
	handle.close()
	var broken := FloorBuild.new()
	broken.save_path = TEST_SAVE
	var fallback: FloorSpec = broken._choose()
	_check("a save that cannot be read is floor one",
		fallback != null and fallback.index == 0)
	broken.free()

	var nothing := FloorBuild.new()
	var bare: FloorSpec = nothing._choose()
	_check("and an empty path never looks", bare != null and bare.index == 0)
	nothing.free()
	_wipe()

	# The floor tells the run which predecessor it holds, and the run is
	# what `Progress.record_rescue` reads.
	var room := await _open()
	var build2: FloorBuild = room.get_node(^"FloorBuild")
	var run: Run = room.get_node(^"Run")
	_check("floor one's run holds predecessor zero", run.predecessor_index == 0,
		"%d" % run.predecessor_index)
	build2.apply(_spec(2))
	await process_frame
	_check("floor three's run holds predecessor two", run.predecessor_index == 2,
		"%d" % run.predecessor_index)
	await _close(room)


## -------------------------------------------------------------- F
func _section_the_hall() -> void:
	var faces := Shrine.FACES
	_check("the hall has four faces now", faces.size() == 4, "%d" % faces.size())
	var filled := 0
	var distinct := {}
	for face in faces:
		if face != null:
			filled += 1
			distinct[face.resource_path] = true
	_check("ALL FOUR OF THEM EXIST", filled == 4, "%d of 4" % filled)
	_check("and no two are the same picture", distinct.size() == 4,
		"%d distinct" % distinct.size())
	_note("run 12 shipped one texture and three nulls and said so; "
		+ "this is the line that stops being true")

	# Each floor's human form is the face its own place will wear.
	for i in range(1, 4):
		_check("floor %d's human form is the hall's face %d" % [i + 1, i],
			_spec(i).human_texture != null
				and faces[i].resource_path == _spec(i).human_texture.resource_path,
			faces[i].resource_path)


## -------------------------------------------------------------- G
func _section_light() -> void:
	_check("only floor one hangs torches on the wall",
		not _spec(0).torch_x.is_empty() and _spec(1).torch_x.is_empty()
			and _spec(2).torch_x.is_empty() and _spec(3).torch_x.is_empty())
	_check("ONLY FLOOR FOUR HIDES ITS TRAPS IN THE LIT LIP",
		_spec(0).lip_breaks_at_traps and _spec(1).lip_breaks_at_traps
			and _spec(2).lip_breaks_at_traps
			and not _spec(3).lip_breaks_at_traps)
	_note("§7.4: floor four's defining hazard is 'looks safe, and is not'")

	var room := await _open()
	var build: FloorBuild = room.get_node(^"FloorBuild")
	var back := room.get_node(^"Backdrop")
	for i in 4:
		build.apply(_spec(i))
		await process_frame
		_check("floor %d's backdrop took its light direction" % (i + 1),
			back.light_from == _spec(i).light_from,
			"%d" % back.light_from)
	_check("and floor four's lip does not break",
		not back.lip_breaks_at_traps)

	# The flag is one thing; the lip actually using it is another, and a
	# dummy renderer cannot see `_draw`. `lip_gaps()` is the geometry
	# lifted out so that it can be.
	build.apply(_spec(0))
	await process_frame
	var gaps: Array[float] = back.lip_gaps()
	var want_one: Array[float] = []
	for at in SHIPPED_TRAPS:
		want_one.append(at.x)
	want_one.sort()
	_check("floor one's torchlight breaks at each of its three traps",
		gaps == want_one, "%s vs %s" % [str(gaps), str(want_one)])

	build.apply(_spec(3))
	await process_frame
	_check("FLOOR FOUR'S LIGHT DOES NOT BREAK AT ALL",
		(back.lip_gaps() as Array).is_empty(), str(back.lip_gaps()))
	_note("the trap you cannot see coming is the floor's whole argument")

	build.apply(_spec(1))
	await process_frame
	_check("and floor two breaks at all five of its traps",
		(back.lip_gaps() as Array).size() == _spec(1).traps.size(),
		"%d" % (back.lip_gaps() as Array).size())
	await _close(room)


## -------------------------------------------------------------- H
## Four capture and cost scripts outside this feature look these up by
## name. A builder that renamed them would pass every check above and
## break all four.
func _section_names() -> void:
	var room := await _open()
	var build: FloorBuild = room.get_node(^"FloorBuild")
	for i in 4:
		build.apply(_spec(i))
		await process_frame
		var missing := PackedStringArray()
		for path in ["Traps/SpikeTrap1", "Traps/SpikeTrap2",
				"Traps/SpikeTrap3", "Ledges/LedgeA", "Guard", "Player",
				"Chest", "Door", "DungeonMotes", "StepDustDriver",
				"HitBurstSpawner", "Run", "KeyDrop"]:
			if room.get_node_or_null(NodePath(path)) == null:
				missing.append(path)
		_check("floor %d keeps every name the rest of the repo uses" % (i + 1),
			missing.is_empty(), str(missing))
	await _close(room)


## -------------------------------------------------------------- I
## **The section that was missing when floor two shipped unplayable.**
##
## Every check above this one asks what the room IS. This one asks whether
## a player can get through it, which is the question the author answered
## in thirty seconds by playing it and that 82 passing checks could not.
##
## The budgets live in `FloorSpec` and come from
## `godot/tests/audit_jump_reach.gd`, which drives the real player and
## prints numbers without asserting any -- the same shape as
## `audit_sight_boundary.gd`. **This section is where the decision made
## after seeing those numbers is pinned.**
func _section_can_you_cross_it() -> void:
	print("")
	print("=== I · can a player actually cross each floor ===")
	_note("measured: step up 39 px, level gap 58, rising gap 44")
	_note("budgets: 36 / 48 / 40 -- 36 is floor one's own played ledge")

	for i in 4:
		var spec := _spec(i)
		var stranded := spec.unreachable_ledges()
		_check("FLOOR %d: EVERY LEDGE CAN BE STOOD ON" % (i + 1),
			stranded.is_empty(), "stranded: %s" % str(stranded))
		var walls := spec.blocking_ledges()
		_check("floor %d: no ledge walls the room off" % (i + 1),
			walls.is_empty(), "walls: %s" % str(walls))
		var tight := spec.tight_ledges()
		if not tight.is_empty():
			_note("floor %d has %d ledge(s) in the 32..36 band: %s"
				% [i + 1, tight.size(), str(tight)])
		# **The author found this one by playing floor two.** A ledge whose
		# underside does not clear the player's head has sealed the floor
		# beneath it, and a trap in there is a hazard nothing can reach and
		# nobody can see. It is the same measurement `blocking_ledges()`
		# makes, asked on behalf of the trap instead of the player.
		var buried := spec.buried_traps()
		_check("floor %d: NO LEDGE IS STANDING ON A TRAP" % (i + 1),
			buried.is_empty(), "buried: %s" % str(buried))
		# **A report for one run, and a rule from this one.** §9.0.20 printed
		# this and failed nothing, because the author had stated the rule
		# about floor two and floor one had one they had played. They have
		# now said to remove it, so the number has a threshold and the
		# threshold is zero -- §9.0.6's sentence, used for the fourth time:
		# print it, then decide, then assert.
		var indoors := spec.ledges_in_the_arena()
		_check("floor %d: NO LEDGE STANDS INSIDE THE BOSS ARENA" % (i + 1),
			indoors.is_empty(), "inside: %s" % str(indoors))

	# **The check must be able to fail.** A rule that passes on every input
	# is a rule that is not being applied, and this one would have passed
	# vacuously if `unreachable_ledges` simply returned an empty array.
	# These are the two shapes of the bug that shipped, built on purpose.
	var wall: FloorSpec = _spec(0).duplicate()
	wall.ledges = [Vector3(400, 168, 64)] as Array[Vector3]
	_note("floor one's middle ledge is the 36 px one, played since run 5")

	_check("and the rule catches a ledge 44 px up with 20 px beneath it",
		wall.blocking_ledges().size() == 1
			and wall.unreachable_ledges().size() == 1,
		"blocking %s, unreachable %s"
			% [str(wall.blocking_ledges()), str(wall.unreachable_ledges())])
	_note("this is floor two as run 14 shipped it, and the author was stuck on it")

	var island: FloorSpec = _spec(0).duplicate()
	# High enough to walk under, so it walls nothing off -- and with
	# nothing to climb from, so it can never be stood on.
	island.ledges = [Vector3(400, 120, 64)] as Array[Vector3]
	_check("and catches a platform with nothing to reach it from",
		island.blocking_ledges().is_empty()
			and island.unreachable_ledges().size() == 1,
		"blocking %s, unreachable %s"
			% [str(island.blocking_ledges()), str(island.unreachable_ledges())])
	_note("floor four's three platforms were exactly this before this run")

	# **And the trap rule must be able to fail too**, which is floor two
	# as run 16 shipped it: the ledge at 430 spanned 398 .. 462 with its
	# underside 8 px off the floor, and the trap was at 420.
	var sealed: FloorSpec = _spec(0).duplicate()
	sealed.ledges = [Vector3(430, 180, 64)] as Array[Vector3]
	sealed.traps = [420.0] as Array[float]
	_check("and the trap rule catches a step standing on the spikes",
		sealed.buried_traps().size() == 1, str(sealed.buried_traps()))
	# The other half, and the half that keeps it from being a ban on
	# traps near ledges: floor two's own shelf at y 148 has 40 px of air
	# under it and a trap at 680, which is a tunnel.
	var tunnel: FloorSpec = _spec(0).duplicate()
	tunnel.ledges = [Vector3(690, 148, 160)] as Array[Vector3]
	tunnel.traps = [680.0] as Array[float]
	_check("and passes one you can walk under to get at",
		tunnel.buried_traps().is_empty(), str(tunnel.buried_traps()))
	# One number, two consumers -- §9.0.16's recurring fault. `TRAP_HALF_W`
	# is the HurtArea's own half-width and this is where they are made to
	# agree, rather than in a comment that says they do.
	var plate: Node = load("res://features/traps/spike_trap.tscn").instantiate()
	var hurt: CollisionShape2D = plate.get_node(^"HurtArea/CollisionShape2D")
	var hurt_w: float = (hurt.shape as RectangleShape2D).size.x
	_check("and TRAP_HALF_W is spike_trap.tscn's own HurtArea, not a guess",
		is_equal_approx(FloorSpec.TRAP_HALF_W, hurt_w * 0.5),
		"spec %.1f, scene %.1f of %.0f px"
			% [FloorSpec.TRAP_HALF_W, hurt_w * 0.5, hurt_w])
	plate.free()

	# It has to be able to fail, like every other rule in this section.
	var indoor: FloorSpec = _spec(0).duplicate()
	indoor.ledges = [Vector3(1300, 176, 80)] as Array[Vector3]
	_check("and the arena rule catches a step behind the arch",
		indoor.has_boss_room() and indoor.ledges_in_the_arena().size() == 1,
		"from %.0f: %s"
			% [indoor.boss_room_from, str(indoor.ledges_in_the_arena())])
	_note("that is floor two's own ledge, which run 16 shipped and run 16a removed")

	var chain: FloorSpec = _spec(0).duplicate()
	chain.ledges = [Vector3(400, 188, 64), Vector3(490, 180, 64)] as Array[Vector3]
	_check("and passes a step the one beside it can be climbed from",
		chain.unreachable_ledges().is_empty(),
		str(chain.unreachable_ledges()))


## **And then actually walk it.** Everything above is a model of the jump,
## and the model is the same mind that placed the broken ledges. This
## drives the real player, in the real room, across the real ledge field,
## and asserts they come out the other side.
##
## The traps are parked off-screen first. The question here is whether the
## LEDGES let a player through; whether the traps kill them is
## `test_floor_exit.gd`'s business and a matter of play, not geometry.
func _section_walk_it() -> void:
	print("")
	print("=== J · the player walks each ledge field, in the real room ===")
	for i in 4:
		var room := await _open()
		var build: FloorBuild = room.get_node(^"FloorBuild")
		build.apply(_spec(i))
		await process_frame
		for trap in room.get_node(^"Traps").get_children():
			(trap as Node2D).position = Vector2(-2000.0, 200.0)
		# A10 run 15: and the minions, for the traps' own reason. This
		# section asks ONE question -- can the player get past the
		# LEDGES -- and a fixture that walks into a monster is answering
		# a different one. They are freed rather than parked, because a
		# parked monster still patrols and would walk back.
		# The boss goes with them, for the same reason and with the same
		# force: floor one's third ledge now stands in the arena, so this
		# walk crosses the arch, and a fixture that walks into a boss is
		# answering a question this section is not asking.
		var boss := room.get_node_or_null(^"Guard")
		if boss != null:
			room.remove_child(boss)
			boss.queue_free()
		var crowd := room.get_node_or_null(^"Minions")
		if crowd != null:
			for one in crowd.get_children():
				crowd.remove_child(one)
				one.queue_free()
		await process_frame

		var spec := _spec(i)
		var west := 1e9
		var east := -1e9
		for n in spec.ledges.size():
			var r := spec.ledge_rect(n)
			west = minf(west, r.position.x)
			east = maxf(east, r.end.x)

		var player := room.get_node(^"Player") as Node2D
		player.position = Vector2(west - 48.0, 150.0)
		for f in 30:
			await physics_frame

		var start := player.position.x
		var reached := await _walk_to(player, east + 32.0)
		_check("FLOOR %d: THE PLAYER GETS PAST ITS LEDGES" % (i + 1),
			reached,
			"from x %.0f to x %.0f, wanted past %.0f"
				% [start, player.position.x, east + 32.0])
		await _close(room)


## Hold right. Jump whenever the x stops advancing, which is what a player
## does at a lip.
##
## **This walks on `physics_frame`, and that is the whole lesson.** The
## first version counted 720 `process_frame`s. `--fixed-fps 144` changes
## the RENDER rate and leaves `physics_ticks_per_second` at 60 —
## `measure_clocks.gd` shows the playhead moving 0.0167 s per frame at
## every rate — so at 144 the loop ran 2.4 times per physics step, saw the
## player standing still on most of them, and hammered jump at a room that
## is fine. All four floors went red at 144 and none of them was broken.
##
## A suite that MOVES something must tick on the clock that moves it.
## Running at 30, 60 and 144 since A6 is what turned this into a red
## check instead of a flaky one somebody retries.
func _walk_to(player: Node2D, goal_x: float) -> bool:
	var tick := float(Engine.physics_ticks_per_second)
	# 660 px of ledge field at SPEED 96 is 6.9 s of walking; jumps and
	# landings roughly double it. 16 s is generous and still bounded --
	# CLAUDE.md: the mutation that breaks the exit must fail, not hang.
	var budget := int(16.0 * tick)
	# "Stuck" is a fraction of the distance a walking player covers in one
	# frame, so it means the same thing at every rate.
	var crawl := (96.0 / tick) * 0.4
	var patience := maxi(int(0.1 * tick), 3)

	_press(KEY_D, true)
	var stuck := 0
	var last := player.position.x
	var ok := false
	for frame in budget:
		if player.position.x >= goal_x:
			ok = true
			break
		if player.position.x - last < crawl:
			stuck += 1
		else:
			stuck = 0
		last = player.position.x
		if stuck >= patience:
			_press(KEY_SPACE, true)
			_press(KEY_SPACE, false)
			stuck = 0
		await physics_frame
	_press(KEY_D, false)
	for f in 4:
		await physics_frame
	return ok


func _press(key: Key, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	ev.pressed = down
	Input.parse_input_event(ev)


## -------------------------------------------------------------- K
## **Four enemies, not four skins.**
##
## Run 14 gave the four bosses four sprites and four health bars and
## called them four bosses. They walked at the same speed, saw the same
## distance, struck from the same range and waited the same time — and
## `guard_sight_px` was in the spec, filled in on all four resources, and
## read by nothing.
##
## So this section asserts what the GUARD ends up with, never what the
## resource says. A field nobody applies is exactly the bug run 14
## shipped, and a check that reads the spec would have passed on it.
func _section_four_enemies() -> void:
	print("")
	print("=== K · the four bosses fight differently ===")

	var room := await _open()
	var build: FloorBuild = room.get_node(^"FloorBuild")
	var guard := room.get_node(^"Guard") as Guard

	var speeds: Array[float] = []
	var sights: Array[float] = []
	var reaches: Array[float] = []
	var cools: Array[float] = []
	var dwells: Array[float] = []
	var boxes: Array[float] = []
	for i in 4:
		var spec := _spec(i)
		build.apply(spec)
		await process_frame
		speeds.append(guard.move_speed)
		sights.append(guard.sight_px)
		reaches.append(guard.strike_px)
		cools.append(guard.strike_cooldown)
		dwells.append(guard.dwell_seconds)

		# What the box actually is, read off the node the way
		# `guard_debug.strike_rect()` reads it.
		var shape := guard.get_node(^"Attack/CollisionShape2D") as CollisionShape2D
		var half: float = (shape.shape as RectangleShape2D).size.x * 0.5
		boxes.append((guard.get_node(^"Attack") as Node2D).position.x + half)

		_check("floor %d's boss took the spec's numbers" % (i + 1),
			is_equal_approx(guard.move_speed, spec.guard_speed)
				and is_equal_approx(guard.sight_px, spec.guard_sight_px)
				and is_equal_approx(guard.strike_px, spec.guard_strike_px),
			"speed %.0f sight %.0f reach %.0f"
				% [guard.move_speed, guard.sight_px, guard.strike_px])

	_check("FOUR DIFFERENT WALKING SPEEDS ARE NOT ALL THE SAME",
		_spread(speeds) >= 3, str(speeds))
	_check("and four sight ranges", _spread(sights) >= 3, str(sights))
	_check("and four cooldowns", _spread(cools) >= 3, str(cools))
	_check("and four dwell times", _spread(dwells) >= 3, str(dwells))
	_note("reach is 16/26/16/28 — three values on purpose, CALDER's gimmick is sight")

	# ---- each number inside the bound its derivation claims -------------
	for i in 4:
		_check("floor %d's boss is slower than the player" % (i + 1),
			speeds[i] < 96.0, "%.0f vs 96" % speeds[i])
	_note("§7.1 has one defensive verb and no block; outrunning must stay possible")

	for i in 4:
		_check("floor %d's boss does not outrange the player's 40 px blade" % (i + 1),
			reaches[i] < 40.0, "%.0f" % reaches[i])

	for i in 4:
		_check("floor %d's cooldown leaves room for one roll" % (i + 1),
			cools[i] >= 0.400, "%.3f vs ROLL_SECONDS 0.300" % cools[i])
	_note("below 0.400 the roll stops being an answer and the design has none left")

	# ---- the two derived numbers -----------------------------------------
	for i in 4:
		build.apply(_spec(i))
		await process_frame
		_check("floor %d's release radius is its own acquire plus the band"
			% (i + 1),
			is_equal_approx(guard.sight_limit_px(), guard.sight_px),
			"cold limit %.0f, acquire %.0f"
				% [guard.sight_limit_px(), guard.sight_px])

	_check("NO FLOOR CAN NAME ITS OWN RELEASE RADIUS",
		not ("guard_sight_release_px" in _spec(0)),
		"one number per floor; the band is derived")
	_note("§9.0.6's 12 px comes from the PLAYER's speed, so it transfers unchanged")

	for i in 4:
		_check("floor %d's strike box arrives where its decision says" % (i + 1),
			absf(boxes[i] - reaches[i] * (17.0 / 16.0)) < 0.6,
			"box reaches %.1f, strike_px %.0f" % [boxes[i], reaches[i]])
	_note("floor one's shipped +10/14px box reaches 17 against STRIKE_PX 16")

	# ---- the cooldown is a WAIT, not a stored number ---------------------
	#
	# **This is here because a mutation survived without it.** Putting the
	# cooldown back to the class constant inside `_strike` left every check
	# above green: each one asked what `guard.strike_cooldown` HOLDS, and
	# none asked how long the guard actually waits. That is the same shape
	# as `guard_sight_px` sitting unread in the spec for a whole run.
	# Floor four swings TWICE, so "between swings" is two numbers on one
	# boss: `strike_gap` inside a commitment and `strike_cooldown` between
	# commitments. Asking for the cooldown between every pair of windows
	# would be asking a chaining boss not to chain, so the measurement
	# counts a whole commitment and asks each gap the question that is
	# actually its own. A boss that does not chain is `chain = 1` and this
	# is then exactly the two windows it has always been.
	for i in [1, 3]:
		var spec := _spec(i)
		var chain: int = maxi(spec.guard_strike_chain, 1)
		var frames := await _strike_windows(i, chain + 1)
		_check("floor %d's boss opened %d windows to be measured"
			% [i + 1, chain + 1], frames.size() == chain + 1, str(frames))
		if frames.size() < chain + 1:
			continue
		var want: float = spec.guard_strike_cooldown
		var waited := float(frames[chain] - frames[chain - 1]) / 60.0
		_check("FLOOR %d'S BOSS ACTUALLY WAITS %.2f s BETWEEN SWINGS"
			% [i + 1, want],
			waited >= want and waited <= want + 0.13,
			"measured %.3f s" % waited)
		# The gap a chain actually holds is `maxf(strike_gap,
		# STRIKE_ACTIVE)` — a gap shorter than the window would reopen a
		# box that never closed — so the bound is read off the same
		# `maxf` the guard uses rather than off the number the floor typed.
		var gap: float = maxf(spec.guard_strike_gap, Guard.STRIKE_ACTIVE)
		for k in chain - 1:
			var inside := float(frames[k + 1] - frames[k]) / 60.0
			_check("AND FLOOR %d HOLDS %.2f s INSIDE THE CHAIN, NOT THE COOLDOWN"
				% [i + 1, gap],
				inside >= gap and inside <= gap + 3.0 / 60.0,
				"blow %d to %d: %.3f s" % [k + 1, k + 2, inside])
	_note("the decision tick is 0.100 s, so the WAIT rounds up to the next tick")
	_note("a chain is continued by the clock and not by the tree, so its gap does not")

	# ---- and floor one is still exactly what it was ----------------------
	build.apply(_spec(0))
	await process_frame
	_check("FLOOR ONE'S BOSS IS UNTOUCHED",
		is_equal_approx(guard.move_speed, Guard.SPEED)
			and is_equal_approx(guard.sight_px, Guard.SIGHT_PX)
			and is_equal_approx(guard.strike_px, Guard.STRIKE_PX)
			and is_equal_approx(guard.strike_cooldown, Guard.STRIKE_COOLDOWN)
			and is_equal_approx(guard.dwell_seconds, Guard.DWELL_SECONDS),
		"speed %.0f sight %.0f reach %.0f cool %.2f dwell %.2f"
			% [guard.move_speed, guard.sight_px, guard.strike_px,
				guard.strike_cooldown, guard.dwell_seconds])
	_check("and its strike box is the one guard.tscn ships",
		absf(boxes[0] - 17.0) < 0.1, "%.1f" % boxes[0])
	await _close(room)


## How many distinct values are in a list of floats.
func _spread(values: Array[float]) -> int:
	var seen: Array[float] = []
	for v in values:
		var known := false
		for s in seen:
			if is_equal_approx(s, v):
				known = true
				break
		if not known:
			seen.append(v)
	return seen.size()


## Seconds between one strike window opening and the next. Drives the real
## loop: the player is pinned inside reach and `Attack.monitoring` is
## watched, which is what `test_guard_bt.gd` reads too.
##
## **It opens its own room, and the first two attempts at this did not.**
## Measuring inside the room section K had already been using gave 0.800 s
## for a boss holding 0.450 — the first window seen was a strike begun
## before the floor was applied, still counting down the previous floor's
## cooldown — and then no windows at all on floor four, because the player
## had been beaten to death by floor two a moment earlier and
## `_player_in_strike_range` answers false for a corpse. A fixture that
## carries state between measurements measures the state, not the thing.
## Every physics frame on which the strike window OPENS, up to `want` of
## them, measured from the frame after the floor was applied.
##
## [b]The fixture tracks the guard in BOTH axes, every frame.[/b] The first
## version snapshotted `guard.global_position` once and held the player at
## that spot for the whole measurement. The guard is still falling when
## that snapshot is taken, so the fixture ended up standing where the guard
## had been rather than where it landed — and `_player_in_strike_range`
## asks for a distance, not a column, so it answered FAILURE from the frame
## the guard touched down. What got measured after that was whatever the
## volley branch did instead.
##
## It read a clean 1.000 s for two runs and 1.300 s the week floor four's
## ledges moved, because how far the guard falls depends on the room, and
## the room an instance of `main.tscn` comes up with depends on every floor
## applied before it. That is §9.0.21's P3 arriving from the other side:
## there, a fixture that moved WITH the thing it was measuring could not see
## the thing move; here, a fixture that did not move with it could not stay
## where the measurement needed it.
##
## Pinning to the guard's own y also stops the fall: the two bodies are the
## same 10 x 28 box, so a player standing where the guard stands is a player
## on the floor, and `is_on_floor()` zeroes the velocity that a fixture held
## in mid-air accumulates for as long as the loop runs.
func _strike_windows(index: int, want: int) -> Array[int]:
	var room := await _open()
	var build: FloorBuild = room.get_node(^"FloorBuild")
	build.apply(_spec(index))
	await process_frame

	var guard := room.get_node(^"Guard") as Guard
	var player := room.get_node(^"Player") as Node2D
	var attack := guard.get_node(^"Attack") as Area2D
	var opened: Array[int] = []
	var was := attack.monitoring
	# Bounded: 6 s is four times the longest cooldown any spec names, plus
	# room for a chain in front of it.
	for frame in int(6.0 * 60.0):
		# Held every frame — the guard pushes, and a fixture that drifts
		# out of reach measures the walk back instead of the cooldown.
		player.global_position = guard.global_position + Vector2(
			float(guard.facing) * (guard.strike_px - 4.0), 0.0)
		await physics_frame
		if attack.monitoring and not was:
			opened.append(frame)
			if opened.size() >= want:
				break
		was = attack.monitoring
	await _close(room)
	return opened
