extends SceneTree
## Assignment 10 — the approach, the arch, and the thing at the end of it.
##
##   ./scripts/run-test.sh test_boss_room.gd 60      (also 30 and 144)
##
## **What the author asked for:** *每层其实做的都是普通地图部分，打完了一个
## 小怪之后小怪直接变成npc，但其实应该是每层一段普通的有若干小怪的地图之后
## 进入boss房打boss，打完boss之后boss变回npc* — a floor should be a stretch
## of ordinary map with several small monsters in it, then a boss room; the
## BOSS is the one that turns back into a person. Floor one first, and its
## boss is a giant slime in a room gone to weed.
##
## **The gap they were describing.** Every floor was one room with one
## monster standing in it, and that monster was the predecessor. So the
## first thing you hit was the thing you were down there to rescue, and the
## rescue took about forty seconds. There was no approach, because there
## was nothing to approach.
##
## **What this suite is actually about is the difference between two
## endings.** A monster reaching zero health can mean a rescue or it can
## mean a monster is gone, and before this run those were the same event.
## Section C and section D are the same twelve lines pointed at a minion
## and at the boss, and every assertion in them is a way of asking which
## of the two happened.
##
## **The test contract is kept.** This file reads `guard.health`,
## `guard.is_boss`, `guard.is_purified`, `guard.bulk`, the `Run`'s public
## state, the shapes on `Hurtbox` and `CollisionShape2D`, and the
## backdrop's `arch_rect`, `weed_tufts` and `vine_drops` — all of which are
## geometry lifted out of `_draw` precisely so a dummy renderer cannot hide
## them. No decision function is called. `take_damage` is called where
## killing something is the subject, which is sections C, D and E.

const MAIN := "res://game/main.tscn"
const GUARD := "res://features/enemy/guard.tscn"
const SPECS: Array[String] = [
	"res://features/floor/floor_01.tres",
	"res://features/floor/floor_02.tres",
	"res://features/floor/floor_03.tres",
	"res://features/floor/floor_04.tres",
]

## `guard.tscn` as it ships, typed out. The body box is the number every
## jump arc in this project was measured against; the hurtbox happens to
## be the same shape today and that is exactly what `bulk` changes.
const SHIPPED_BODY := Vector2(10, 28)
const SHIPPED_HURT := Vector2(10, 28)
## The room the whole game is laid out in.
const ROOM_W := 1920.0
const GROUND_Y := 200.0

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


func _advance(frames := 1) -> void:
	var target := Engine.get_physics_frames() + frames
	while Engine.get_physics_frames() < target:
		await process_frame


## Seconds at whatever rate the run is pinned to — §9.0.15's rule, since
## everything in this file moves.
func _frames(seconds: float) -> int:
	return maxi(int(seconds * float(Engine.physics_ticks_per_second)), 1)


func _spec(i: int) -> FloorSpec:
	return load(SPECS[i]) as FloorSpec


func _open(i := 0) -> Node:
	var room: Node = load(MAIN).instantiate()
	root.add_child(room)
	await _advance(2)
	var build: FloorBuild = room.get_node(^"FloorBuild")
	build.apply(_spec(i))
	await _advance(2)
	return room


func _close(room: Node) -> void:
	room.queue_free()
	await process_frame


func _minions(room: Node) -> Array[Node]:
	var out: Array[Node] = []
	var host := room.get_node_or_null(^"Minions")
	if host == null:
		return out
	for one in host.get_children():
		if one is Guard and is_instance_valid(one):
			out.append(one)
	return out


func _box(node: Node, path: NodePath) -> Vector2:
	var shape := node.get_node_or_null(path) as CollisionShape2D
	if shape == null or shape.shape == null:
		return Vector2.ZERO
	return (shape.shape as RectangleShape2D).size


func _init() -> void:
	await process_frame

	print("=== A · floor one is two places, and the other three are not ===")
	_section_spec()
	print("\n=== B · the room is built that way ===")
	await _section_built()
	print("\n=== C · a minion falling is not a rescue ===")
	await _section_minion_falls()
	print("\n=== D · the boss falling is ===")
	await _section_boss_purifies()
	print("\n=== E · and tree order does not get to decide which ===")
	await _section_tree_order()
	print("\n=== F · the slime is bigger where it should be and nowhere else ===")
	await _section_bulk()
	print("\n=== G · the arena looks like somewhere nobody has swept ===")
	_section_overgrowth()
	print("\n=== H · a room where the small one really does come first ===")
	await _section_small_one_first()
	print("\n=== I · a floor that asks for more than the scene carries ===")
	await _section_more_than_shipped()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## **The change is contained to floor one on purpose**, because the author
## said *我们先拿第一层做*. Asserting that floors two to four are still one
## room is how "contained" stops being a claim and becomes a check.
func _section_spec() -> void:
	var one := _spec(0)
	_check("floor one has an arena", one.has_boss_room(),
		str(one.boss_room_from))
	_check("and small monsters in front of it", one.minions.size() >= 3,
		str(one.minions.size()))
	_check("every one of them stands west of the arch",
		one.minions_in_the_arena().is_empty(),
		str(one.minions_in_the_arena()))
	_check("and the boss stands east of it",
		one.guard_x > one.boss_room_from,
		"boss %.0f, arch %.0f" % [one.guard_x, one.boss_room_from])
	# The whole patrol, not just the post: a boss that walks back out
	# through the arch is a boss you fight in the corridor.
	_check("and never walks back out through it",
		one.post_west > one.boss_room_from,
		"west post %.0f, arch %.0f" % [one.post_west, one.boss_room_from])
	_check("the door is in the arena, so the floor ends where the fight does",
		one.door_x > one.boss_room_from,
		"%.0f" % one.door_x)
	_check("and the chest is NOT, so it is a choice made before the fight",
		one.chest_x < one.boss_room_from, "%.0f" % one.chest_x)

	for i in range(1, 4):
		var other := _spec(i)
		_check("floor %d is still one room" % (i + 1),
			not other.has_boss_room(), str(other.boss_room_from))
		_check("with nothing small in it" , other.minions.is_empty(),
			str(other.minions.size()))

	# One number each, and the second is derived. §9.0.16's rule about the
	# sight band, applied to a patrol.
	var posts := one.minion_posts(0)
	_check("a minion's beat is derived from its one number",
		is_equal_approx(posts.x, one.minions[0] - FloorSpec.MINION_PATROL_HALF)
			and is_equal_approx(posts.y,
				one.minions[0] + FloorSpec.MINION_PATROL_HALF),
		str(posts))
	_check("and asking for a minion that does not exist is not a crash",
		one.minion_posts(99) == Vector2.ZERO)


func _section_built() -> void:
	var room := await _open(0)
	var crowd := _minions(room)
	var spec := _spec(0)
	_check("the approach has as many monsters as the spec names",
		crowd.size() == spec.minions.size(),
		"%d of %d" % [crowd.size(), spec.minions.size()])

	var bosses := 0
	var west_of_arch := 0
	for one in crowd:
		var g := one as Guard
		if g.is_boss:
			bosses += 1
		if g.global_position.x < spec.boss_room_from:
			west_of_arch += 1
		_check("%s walks at %.0f px/s, not the boss's %.0f"
			% [g.name, g.move_speed, spec.guard_speed],
			is_equal_approx(g.move_speed, spec.minion_speed),
			str(g.move_speed))
		_check("%s dies to one hit" % g.name,
			g.max_health == spec.minion_health and g.health == spec.minion_health,
			"%d / %d" % [g.health, g.max_health])
	# **The one that would end the floor in four seconds.**
	_check("not one of them thinks it is the boss", bosses == 0, str(bosses))
	_check("and all of them are in the approach", west_of_arch == crowd.size(),
		"%d of %d" % [west_of_arch, crowd.size()])

	var boss: Guard = room.get_node(^"Guard")
	_check("there is exactly one boss, and it is the Guard", boss.is_boss)
	_check("standing in the arena",
		boss.global_position.x > spec.boss_room_from,
		"%.0f" % boss.global_position.x)
	_check("wearing the slime", boss.monster_texture == spec.monster_texture)
	_check("and the minions wear the small one",
		crowd.is_empty() or (crowd[0] as Guard).monster_texture
			== spec.minion_texture)
	# §6: a boss is a predecessor the miasma made into something else, so
	# what it turns back into is still OREN, which is `guard.gd`'s own.
	_check("the slime turns back into floor one's own man",
		spec.human_texture == null)
	await _close(room)

	# Floors two to four must come out of the same scene with nobody in
	# the approach -- the spares are freed, not left patrolling off-screen.
	var two := await _open(1)
	_check("floor two builds no minions at all", _minions(two).is_empty(),
		str(_minions(two).size()))
	await _close(two)


## Twelve lines pointed at a minion.
func _section_minion_falls() -> void:
	var room := await _open(0)
	var run: Run = room.get_node(^"Run")
	var crowd := _minions(room)
	if crowd.is_empty():
		_check("there is a minion to kill", false)
		await _close(room)
		return
	var one := crowd[0] as Guard
	var fell := [false]
	# **Read at the moment it falls, not two frames later.** `_fall()`
	# emits and then `queue_free`s, so anything this section wants to know
	# about the body has to be asked while there still is one -- reaching
	# for `is_purified` afterwards is an access on a freed object, which
	# `scripts/run-test.sh` fails the whole run on and should.
	var purified_when_it_fell := [true]
	one.fell.connect(func() -> void:
		fell[0] = true
		purified_when_it_fell[0] = one.is_purified)
	var before: int = run.state

	one.take_damage(99)
	await _advance(2)

	_check("it emits `fell`", fell[0])
	_check("and it is NOT purified", not purified_when_it_fell[0])
	_check("it leaves the room rather than standing there as a person",
		not is_instance_valid(one) or one.is_queued_for_deletion())
	await _advance(_frames(0.200))
	_check("and the others are still here",
		_minions(room).size() == crowd.size() - 1,
		"%d left" % _minions(room).size())

	# The three things a rescue does, none of which this may do.
	_check("the floor is not cleared by it", run.state == before,
		"%d then %d" % [before, run.state])
	_check("no key is dropped", room.get_node(^"KeyDrop").get("key") == null)
	var boss: Guard = room.get_node(^"Guard")
	_check("and the boss is untouched",
		boss.health == boss.max_health and not boss.is_purified,
		"%d / %d" % [boss.health, boss.max_health])
	await _close(room)


## The same twelve lines pointed at the boss.
func _section_boss_purifies() -> void:
	var room := await _open(0)
	var boss: Guard = room.get_node(^"Guard")
	var drop := room.get_node(^"KeyDrop")
	drop.set("enabled", true)
	var purified := [false]
	var fell := [false]
	boss.purified.connect(func() -> void: purified[0] = true)
	boss.fell.connect(func() -> void: fell[0] = true)

	boss.take_damage(99)
	await _advance(2)

	_check("the boss is purified", purified[0] and boss.is_purified)
	_check("and does NOT merely fall", not fell[0])
	_check("it is still standing in the room", is_instance_valid(boss)
		and not boss.is_queued_for_deletion())
	_check("wearing the man's face, not the slime's",
		(boss.get_node(^"Sprite2D") as Sprite2D).texture
			!= boss.monster_texture)
	_check("and it drops the key", drop.get("key") != null)
	# §9.0.7: the guard falling does not clear a floor that has a door.
	var run: Run = room.get_node(^"Run")
	_check("the floor is not over yet -- the key still has to be carried",
		run.state == Run.State.PLAYING, str(run.state))
	await _close(room)


## **The bug this would have been.** Both `run.gd` and `key_drop.gd` find
## their guard by walking the tree and taking the first one. `Minions`
## sits above `Guard` in `main.tscn`, so before `is_boss` existed the
## first `Guard` found was a minion — and the floor would have ended, and
## the key dropped, on the first small thing the player hit.
func _section_tree_order() -> void:
	var room := await _open(0)
	var crowd := _minions(room)
	var boss: Guard = room.get_node(^"Guard")
	var order: Array[String] = []
	var stack: Array[Node] = [room]
	while not stack.is_empty():
		var node: Node = stack.pop_front()
		if node is Guard:
			order.append("%s%s" % [node.name,
				"*" if (node as Guard).is_boss else ""])
		for child in node.get_children():
			stack.append(child)
	# **The precondition for the bug, stated the way a tree walk sees it.**
	# `run.gd` walks breadth-first and `key_drop.gd` depth-first, so which
	# `Guard` each would reach first is a different answer in each file --
	# and *that* is the point: "the first one found" was never a stable
	# thing to mean. What is stable is that this room now holds several,
	# and that exactly one of them is the boss.
	var boss_count := 0
	for name in order:
		if name.ends_with("*"):
			boss_count += 1
	_check("a type walk over this room finds more than one Guard",
		order.size() > 1, " ".join(order))
	_check("and exactly one of them is the boss", boss_count == 1,
		" ".join(order))

	var run: Run = room.get_node(^"Run")
	var drop := room.get_node(^"KeyDrop")
	drop.set("enabled", true)
	# Kill every minion. Nothing may happen.
	for one in crowd:
		(one as Guard).take_damage(99)
	await _advance(_frames(0.300))
	_check("killing all of them does not clear the floor",
		run.state == Run.State.PLAYING, str(run.state))
	_check("and does not drop the key", drop.get("key") == null)
	_check("the approach is empty now", _minions(room).is_empty(),
		str(_minions(room).size()))

	boss.take_damage(99)
	await _advance(2)
	_check("the boss, last, is the one that drops it", drop.get("key") != null)
	await _close(room)


## Bigger where a player can see it; the same everywhere a number depends
## on it.
func _section_bulk() -> void:
	var bare: Guard = load(GUARD).instantiate()
	root.add_child(bare)
	await _advance(2)
	_check("a bare guard's body box is what the scene says",
		_box(bare, ^"CollisionShape2D").is_equal_approx(SHIPPED_BODY),
		str(_box(bare, ^"CollisionShape2D")))
	_check("and so is its hurtbox",
		_box(bare, ^"Hurtbox/CollisionShape2D").is_equal_approx(SHIPPED_HURT),
		str(_box(bare, ^"Hurtbox/CollisionShape2D")))
	_check("because nothing asked it to be bigger",
		is_equal_approx(bare.bulk, 1.0), str(bare.bulk))

	var room := await _open(0)
	var boss: Guard = room.get_node(^"Guard")
	var spec := _spec(0)
	_check("the slime is bulkier than a guard", boss.bulk > 1.0,
		str(boss.bulk))
	var hurt := _box(boss, ^"Hurtbox/CollisionShape2D")
	_check("so its SURFACE is wider",
		is_equal_approx(hurt.x, Guard.HURT_W * spec.boss_bulk),
		"%s against %s" % [str(hurt), str(SHIPPED_HURT)])
	# **The whole point.** Every jump arc and every ledge verdict in this
	# project was measured against a 10 x 28 box. Growing it would have
	# re-asked, silently, whether four floors are still crossable.
	var body := _box(boss, ^"CollisionShape2D")
	_check("and its BODY is not",
		body.is_equal_approx(SHIPPED_BODY),
		"%s, wanted %s" % [str(body), str(SHIPPED_BODY)])
	_check("nor is it any taller", is_equal_approx(hurt.y, SHIPPED_HURT.y),
		str(hurt.y))
	# §9.0.16's trap, one worse: `guard.tscn` points BOTH shapes at one
	# `SubResource`, so a version of this that resized in place would have
	# widened the body through the back door -- and widened the bare guard
	# two lines above with it.
	_check("and the guard built before this room is still untouched",
		_box(bare, ^"CollisionShape2D").is_equal_approx(SHIPPED_BODY)
			and _box(bare, ^"Hurtbox/CollisionShape2D")
				.is_equal_approx(SHIPPED_HURT),
		"%s / %s" % [str(_box(bare, ^"CollisionShape2D")),
			str(_box(bare, ^"Hurtbox/CollisionShape2D"))])

	var crowd := _minions(room)
	if not crowd.is_empty():
		var small := crowd[0] as Guard
		_check("a minion is smaller than a guard, not bigger",
			small.bulk < 1.0, str(small.bulk))
		_check("and its body box is the same 10 x 28 as everything else",
			_box(small, ^"CollisionShape2D").is_equal_approx(SHIPPED_BODY),
			str(_box(small, ^"CollisionShape2D")))
	await _close(room)
	bare.queue_free()
	await process_frame


## §8 is [decided] that the UI says nothing. So the arena has to announce
## itself by looking like somewhere else, and that is geometry — lifted
## out of `_draw` for the fifth time in this project, because a dummy
## renderer draws nothing and would hide all of it.
func _section_overgrowth() -> void:
	var back := load("res://game/room_backdrop.gd").new() as Node2D
	back.boss_room_from = 0.0
	var none: Rect2 = back.arch_rect()
	_check("a floor that is one room has no arch",
		none.size == Vector2.ZERO, str(none))
	var no_grass: Array = back.weed_tufts()
	_check("and no weeds", no_grass.is_empty(), str(no_grass.size()))
	var no_vines: Array = back.vine_drops()
	_check("and no vines", no_vines.is_empty(), str(no_vines.size()))

	var spec := _spec(0)
	back.boss_room_from = spec.boss_room_from
	var arch: Rect2 = back.arch_rect()
	_check("floor one has an arch", arch.size.x > 0.0, str(arch))
	_check("standing on the floor", is_equal_approx(arch.end.y, GROUND_Y),
		str(arch.end.y))
	_check("tall enough for the player to walk through",
		arch.size.y > 28.0, str(arch.size.y))
	_check("and centred on the line the spec drew",
		is_equal_approx(arch.get_center().x, spec.boss_room_from),
		str(arch.get_center().x))

	var tufts: Array = back.weed_tufts()
	_check("the arena is grown over", tufts.size() >= 10, str(tufts.size()))
	var stray := 0
	var off_map := 0
	for t in tufts:
		# **Strictly east, and the strictness is the assertion.** The
		# generator clamps a jittered x into the room, so a version that
		# started growing at x 0 would pile every western tuft up AT the
		# arch rather than west of it -- and `<` would have called that
		# clean. A mutation proved it: Q8 passed all 73 checks.
		if (t as Vector2).x <= spec.boss_room_from:
			stray += 1
		if (t as Vector2).x < 0.0 or (t as Vector2).x > ROOM_W:
			off_map += 1
	# The approach is a dungeon somebody still walks. That is the line.
	_check("and not one blade of it grows west of the arch", stray == 0,
		str(stray))
	_check("nor outside the room", off_map == 0, str(off_map))
	# The same mutation, asked by volume: grass over the whole floor is
	# nearly three times as much grass.
	var room_full := int((ROOM_W - spec.boss_room_from) / 26.0) + 4
	_check("and there is only an arena's worth of it", tufts.size() <= room_full,
		"%d tufts, an arena holds about %d" % [tufts.size(), room_full])

	var vines: Array = back.vine_drops()
	_check("vines hang in it too", vines.size() >= 4, str(vines.size()))
	var vine_stray := 0
	for v in vines:
		if (v as Vector2).x < spec.boss_room_from or (v as Vector2).x > ROOM_W:
			vine_stray += 1
	_check("all of them inside it", vine_stray == 0, str(vine_stray))
	# **There was a check here that claimed the vines do not line up with
	# the grass, and it was not testing that.** The two walks have
	# different strides and different starts, so their x values almost
	# never coincide exactly whatever seed either uses -- running both off
	# ONE seed passed it (mutation Q11). The offset seed is a drawing
	# nicety with no consequence a headless suite can see, and it is
	# recorded as such in `CHANGE-BRIEF.md` §9.0.19 rather than defended
	# with an assertion that would only look like one.
	#
	# What IS worth pinning is the half of it that matters, and the vines
	# needed it as much as the grass did:
	var vines_again: Array = back.vine_drops()
	var vines_same: bool = vines_again.size() == vines.size()
	if vines_same:
		for i in vines.size():
			if not (vines_again[i] as Vector2).is_equal_approx(vines[i] as Vector2):
				vines_same = false
				break
	_check("the vines are the same vines on the second build", vines_same)

	# **The same room twice.** A boss arena that rearranges its weeds
	# between two attempts at the same fight is the backdrop admitting it
	# is decoration.
	var again: Array = back.weed_tufts()
	var same: bool = again.size() == tufts.size()
	if same:
		for i in tufts.size():
			if not (again[i] as Vector2).is_equal_approx(tufts[i] as Vector2):
				same = false
				break
	_check("built twice, it is the same room both times", same)
	back.free()


## **The three mutations that survived the first pass, in one fixture.**
##
## Section E asserts that killing every minion does nothing -- and it
## passed with `run.gd` and `key_drop.gd` BOTH reverted to taking the
## first `Guard` they found, because in `main.tscn` the boss happens to
## come first under either walk. The guard clause was right and the suite
## was not asking.
##
## So this builds the room the shipped scene is not: a small one added as
## a direct sibling BEFORE the boss, which is what a floor whose minions
## were laid out differently, or a scene somebody reorders, looks like.
## `test_roll.gd` section E does the same thing from the other side --
## "an attacker nobody has written yet".
func _section_small_one_first() -> void:
	var world := Node2D.new()

	var ground := StaticBody2D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	ground.position = Vector2(480, GROUND_Y + 80.0)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(1600, 160)
	shape.shape = rect
	ground.add_child(shape)
	world.add_child(ground)

	# **The boss goes in FIRST, and that is the whole fixture.** Both
	# finders walk the tree with a `pop_back` stack, so they reach the
	# LAST child first -- which is why `main.tscn` is accidentally safe
	# (its `Guard` sits above `Minions`' children in that order) and why
	# the first version of this section, with the small one added first,
	# passed with both guard clauses reverted. The order that bites is
	# this one.
	var boss: Guard = load(GUARD).instantiate()
	boss.name = "Boss"
	boss.position = Vector2(700, GROUND_Y - 14.0)
	world.add_child(boss)

	var small: Guard = load(GUARD).instantiate()
	small.name = "Small"
	small.is_boss = false
	small.max_health = 1
	small.position = Vector2(200, GROUND_Y - 14.0)
	world.add_child(small)

	var player: Player = load("res://features/player/player.tscn").instantiate()
	player.position = Vector2(440, GROUND_Y - 14.0)
	world.add_child(player)

	var drop := Node.new()
	drop.name = "KeyDrop"
	drop.set_script(load("res://features/exit/key_drop.gd"))
	world.add_child(drop)
	var run := Node.new()
	run.name = "Run"
	run.set_script(load("res://features/run/run.gd"))
	world.add_child(run)

	root.add_child(world)
	await _advance(3)

	_check("this room reaches the small one before the boss",
		world.get_child(1) == boss and world.get_child(2) == small,
		"children: %s then %s"
			% [world.get_child(1).name, world.get_child(2).name])
	# No `FloorDoor` here, so §9.0.7's rule says the boss falling IS the
	# end of this floor -- which makes "did anything end?" a one-line
	# question about which Guard each finder chose.
	_check("and this room has no door, so a boss falling ends it",
		(run as Run).state == Run.State.PLAYING, str((run as Run).state))

	small.take_damage(99)
	await _advance(3)
	_check("killing the small one does not end the floor",
		(run as Run).state == Run.State.PLAYING, str((run as Run).state))
	_check("and does not drop the key", drop.get("key") == null)

	boss.take_damage(99)
	await _advance(3)
	_check("killing the boss does", (run as Run).state == Run.State.CLEARED,
		str((run as Run).state))
	_check("and drops it", drop.get("key") != null)

	world.queue_free()
	await process_frame


## **The other two survivors.** `main.tscn` hand-builds floor one's three
## minions with `is_boss = false` and its boss with `bulk = 2.0` written
## into the scene, so a builder that set neither would still produce a
## correct floor one -- and did, through two mutations and 73 green
## checks. The floor that catches them is one the scene cannot supply from
## its own overrides: more minions than it carries, and a bulk it does not
## have.
func _section_more_than_shipped() -> void:
	var room := await _open(0)
	var build: FloorBuild = room.get_node(^"FloorBuild")
	var asked := _spec(0).duplicate(true) as FloorSpec
	var crowd_x: Array[float] = [260.0, 420.0, 620.0, 820.0, 1020.0]
	asked.minions = crowd_x
	asked.boss_bulk = 3.0
	build.apply(asked)
	await _advance(2)

	var crowd := _minions(room)
	_check("a floor may ask for more minions than the scene carries",
		crowd.size() == crowd_x.size(),
		"%d of %d" % [crowd.size(), crowd_x.size()])
	var pretenders := 0
	for one in crowd:
		if (one as Guard).is_boss:
			pretenders += 1
	# The one that ends the floor four seconds in.
	_check("and not one of the new ones thinks it is the boss",
		pretenders == 0, "%d of %d" % [pretenders, crowd.size()])
	_check("they all took the spec's walking speed, scene or not",
		crowd.all(func(g: Node) -> bool:
			return is_equal_approx((g as Guard).move_speed, asked.minion_speed)))

	var boss: Guard = room.get_node(^"Guard")
	_check("and the boss takes the bulk the SPEC names, not the scene's",
		is_equal_approx(boss.bulk, 3.0), str(boss.bulk))
	_check("with a hurtbox that followed it",
		is_equal_approx(_box(boss, ^"Hurtbox/CollisionShape2D").x,
			Guard.HURT_W * 3.0),
		str(_box(boss, ^"Hurtbox/CollisionShape2D")))
	_check("and a body box that did not",
		_box(boss, ^"CollisionShape2D").is_equal_approx(SHIPPED_BODY),
		str(_box(boss, ^"CollisionShape2D")))
	await _close(room)
