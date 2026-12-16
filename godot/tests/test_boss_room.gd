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
## backdrop's `arch_rect`, `arena_tufts` and `arena_drops` — all of which are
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

	print("=== A · a floor with an arch is two places ===")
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
	print("\n=== G2 · and each arena is dressed as its own floor ===")
	await _section_arena_style()
	print("\n=== F2 · a boss may be drawn any size and still stands on the floor ===")
	await _section_sprite_aim()
	print("\n=== H · a room where the small one really does come first ===")
	await _section_small_one_first()
	print("\n=== I · a floor that asks for more than the scene carries ===")
	await _section_more_than_shipped()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## **Which floors have an arena is data, and this section reads it.**
##
## Run 15 wrote this as a list -- floor one has an arena, floors two to
## four do not -- because the author had said *我们先拿第一层做*. Run 16
## gave floor two one, and a list is the wrong shape for something that
## grows a floor at a time. The rule underneath it never moved: **a floor
## with an arch has small monsters in front of it and its boss behind it,
## and a floor without one has nothing small in it at all.** That is true
## of all four today and stays true when floors three and four get theirs.
func _section_spec() -> void:
	var with_arena: Array[int] = []
	for i in 4:
		var spec := _spec(i)
		if not spec.has_boss_room():
			_check("floor %d is one room, so nothing small is in it" % (i + 1),
				spec.minions.is_empty(), str(spec.minions.size()))
			continue
		with_arena.append(i)
		_check("floor %d has an arena" % (i + 1), spec.boss_room_from > 0.0,
			str(spec.boss_room_from))
		_check("and small monsters in front of it", spec.minions.size() >= 3,
			str(spec.minions.size()))
		_check("every one of them stands west of the arch",
			spec.minions_in_the_arena().is_empty(),
			str(spec.minions_in_the_arena()))
		_check("and the boss stands east of it",
			spec.guard_x > spec.boss_room_from,
			"boss %.0f, arch %.0f" % [spec.guard_x, spec.boss_room_from])
		# The whole patrol, not just the post: a boss that walks back out
		# through the arch is a boss you fight in the corridor.
		_check("and never walks back out through it",
			spec.post_west > spec.boss_room_from,
			"west post %.0f, arch %.0f" % [spec.post_west, spec.boss_room_from])
		_check("the door is in the arena, so the floor ends where the fight does",
			spec.door_x > spec.boss_room_from, "%.0f" % spec.door_x)
		_check("and the chest is NOT, so it is a choice made before the fight",
			spec.chest_x < spec.boss_room_from, "%.0f" % spec.chest_x)

	# **Arenas are built from the top down**, so a floor that has one is
	# never deeper than a floor that does not. That is the invariant the
	# old list was really asserting, and unlike the list it does not have
	# to be edited the next time one is added.
	var contiguous := true
	for n in with_arena.size():
		contiguous = contiguous and with_arena[n] == n
	_check("EVERY FLOOR WITH AN ARENA IS SHALLOWER THAN EVERY FLOOR WITHOUT",
		contiguous, str(with_arena))
	_check("and more than one floor has one", with_arena.size() >= 2,
		str(with_arena.size()))
	_note("%d of 4 floors are an approach and an arena" % with_arena.size())

	var one := _spec(0)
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


## **Both arenas, from the same scene, one after the other.**
##
## Run 15 checked floor one here. Opening floor two as well is not twice
## the coverage of the same thing: the builder instances a fourth minion
## that `main.tscn` does not ship, re-dresses every one of them for a
## different floor, and then has to put the shipped three back when floor
## one is applied again. None of that is exercised by a floor whose crowd
## is exactly the crowd the scene carries.
func _section_built() -> void:
	for fi in _arena_floors():
		var room := await _open(fi)
		var crowd := _minions(room)
		var spec := _spec(fi)
		_check("floor %d's approach has as many monsters as the spec names"
			% (fi + 1),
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
				g.max_health == spec.minion_health
					and g.health == spec.minion_health,
				"%d / %d" % [g.health, g.max_health])
		# **The one that would end the floor in four seconds.**
		_check("not one of them thinks it is the boss", bosses == 0, str(bosses))
		_check("and all of them are in the approach",
			west_of_arch == crowd.size(),
			"%d of %d" % [west_of_arch, crowd.size()])

		var boss: Guard = room.get_node(^"Guard")
		_check("there is exactly one boss, and it is the Guard", boss.is_boss)
		_check("standing in the arena",
			boss.global_position.x > spec.boss_room_from,
			"%.0f" % boss.global_position.x)
		_check("wearing this floor's own monster",
			boss.monster_texture == spec.monster_texture)
		_check("and the small ones wear this floor's own small monster",
			crowd.is_empty() or (crowd[0] as Guard).monster_texture
				== spec.minion_texture)
		_check("the boss is bigger than the things in front of it",
			spec.boss_bulk > spec.minion_bulk,
			"%.2f against %.2f" % [spec.boss_bulk, spec.minion_bulk])
		await _close(room)

	# §6: a boss is a predecessor the miasma made into something else, so
	# what floor one's turns back into is still OREN, which is `guard.gd`'s
	# own. Floor two names VASHTI's face because it has one to name.
	_check("floor one's boss turns back into guard.gd's own man",
		_spec(0).human_texture == null)
	_check("and floor two's into a face of its own",
		_spec(1).human_texture != null,
		str(_spec(1).human_texture))

	# **The eighth dated exception, and it is the game finishing.**
	#
	# Run 15 asserted "floor one has an arena and floors two to four do
	# not", by number. §9.0.19 turned that into a rule over all four --
	# the set of arena floors must be a prefix `{0..n-1}` -- and kept one
	# half of the old sentence inside it: *there is still a floor that is
	# one room*, with the comment that naming it by number was how the
	# check came to describe a game that no longer existed, twice.
	#
	# Floor four was that floor and it is an approach and an arena now, so
	# the half that counted bare floors has run out of game. It is
	# replaced by the statement the finished thing actually makes, which
	# is stronger than what it replaced: **every floor is an approach and
	# an arena.** The prefix rule above is unchanged and still asserted;
	# so is the rule the bare floor was there to exercise, which has a
	# synthetic spec now instead of a real floor, because a branch with
	# no caller is a branch that quietly rots.
	var bare := _arena_floors()
	_check("EVERY FLOOR IS AN APPROACH AND THEN AN ARENA", bare.size() == 4,
		"arenas: %s" % str(bare))
	var plain_spec := _spec(0).duplicate(true) as FloorSpec
	plain_spec.boss_room_from = 0.0
	plain_spec.minions = ([] as Array[float])
	var plain: Node = load(MAIN).instantiate()
	root.add_child(plain)
	await _advance(2)
	var plain_build: FloorBuild = plain.get_node(^"FloorBuild")
	plain_build.apply(plain_spec)
	await _advance(2)
	_check("A FLOOR THAT NAMES NO ARENA STILL BUILDS NO MINIONS AT ALL",
		_minions(plain).is_empty(), str(_minions(plain).size()))
	var backdrop := plain.get_node(^"Backdrop") as Node2D
	_check("and gets no arch to walk through",
		(backdrop.arch_rect() as Rect2).size == Vector2.ZERO,
		str(backdrop.arch_rect()))
	_check("and nothing growing in it",
		(backdrop.arena_tufts() as Array).is_empty()
			and (backdrop.arena_drops() as Array).is_empty(),
		"%d tuft(s), %d drop(s)"
			% [(backdrop.arena_tufts() as Array).size(),
				(backdrop.arena_drops() as Array).size()])
	await _close(plain)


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
	var no_grass: Array = back.arena_tufts()
	_check("and no weeds", no_grass.is_empty(), str(no_grass.size()))
	var no_vines: Array = back.arena_drops()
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

	var tufts: Array = back.arena_tufts()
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

	var vines: Array = back.arena_drops()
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
	# recorded as such in `CHANGE-BRIEF.md` §9.0.18 rather than defended
	# with an assertion that would only look like one.
	#
	# What IS worth pinning is the half of it that matters, and the vines
	# needed it as much as the grass did:
	var vines_again: Array = back.arena_drops()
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
	var again: Array = back.arena_tufts()
	var same: bool = again.size() == tufts.size()
	if same:
		for i in tufts.size():
			if not (again[i] as Vector2).is_equal_approx(tufts[i] as Vector2):
				same = false
				break
	_check("built twice, it is the same room both times", same)
	back.free()


## **One shape, two materials.**
##
## `arena_style` picks what the arch, the hanging things and the standing
## things are MADE of; it may not move any of them. A second draw path
## that also moved the geometry would be two arenas to keep in step, and
## the first thing to drift would be the arch -- which is the one piece of
## it the player walks through.
##
## It is checked through `FloorBuild` and not only on a bare backdrop,
## because §9.0.16's lesson is that a field a resource names and nothing
## applies looks exactly like a field that works.
## The floors that are an approach and an arena, asked of the specs.
##
## **Every list of floor numbers in this file goes through here.** Run 16
## had three of them written out as `[0, 1]` and as the number 2, and run
## 17 made all three wrong at once -- which is the same failure section A
## was rewritten to stop, one level down.
func _arena_floors() -> Array[int]:
	var out: Array[int] = []
	for i in 4:
		if _spec(i).has_boss_room():
			out.append(i)
	return out


func _section_arena_style() -> void:
	var styles := {}
	for i in 4:
		var spec := _spec(i)
		if spec.has_boss_room():
			styles[spec.arena_style] = true
	_check("NO TWO ARENAS ARE DRESSED THE SAME WAY",
		styles.size() == _arena_floors().size(),
		"%d styles across %d arenas: %s"
			% [styles.size(), _arena_floors().size(), str(styles.keys())])
	_note("§8 is [decided] that the UI says nothing, so the room has to")

	# **And the drawing has to actually read it.** A style a resource
	# names, a builder copies and a test reads back is still a style the
	# `_draw` can ignore -- that is `lip_breaks_at_traps` before
	# `lip_gaps()` existed, and it survived a mutation then. So the
	# palette is a function, and the two styles must disagree about every
	# colour in it: a machine arena that shared one colour with a grown
	# one would be a half-applied style, which is worse than neither.
	var swatch := load("res://game/room_backdrop.gd").new() as Node2D
	var paints := {}
	for style in styles.keys():
		swatch.arena_style = style
		paints[style] = swatch.arena_palette()
	swatch.free()
	var shared := 0
	var sized := true
	var keys: Array = paints.keys()
	for a in keys.size():
		var one: PackedColorArray = paints[keys[a]]
		sized = sized and one.size() == 4
		for b in range(a + 1, keys.size()):
			var two: PackedColorArray = paints[keys[b]]
			for c in mini(one.size(), two.size()):
				if one[c].is_equal_approx(two[c]):
					shared += 1
	_check("and no two of them share a single colour",
		sized and shared == 0,
		"%d colours in common across %d palettes" % [shared, keys.size()])

	var shapes := {}
	for i in _arena_floors():
		var spec := _spec(i)
		var room := await _open(i)
		var back := room.get_node(^"Backdrop")
		_check("floor %d's backdrop took the floor's own style" % (i + 1),
			back.arena_style == spec.arena_style,
			"%d, spec says %d" % [back.arena_style, spec.arena_style])
		_check("and the floor's own arch line",
			is_equal_approx(back.boss_room_from, spec.boss_room_from),
			"%.0f" % back.boss_room_from)

		var arch: Rect2 = back.arch_rect()
		var tufts: Array = back.arena_tufts()
		var drops: Array = back.arena_drops()
		_check("it has an arch, things on the floor and things overhead",
			arch.size.x > 0.0 and tufts.size() >= 10 and drops.size() >= 4,
			"arch %.0f wide, %d tufts, %d drops"
				% [arch.size.x, tufts.size(), drops.size()])
		var stray := 0
		for t in tufts:
			if (t as Vector2).x <= spec.boss_room_from:
				stray += 1
		for d in drops:
			if (d as Vector2).x < spec.boss_room_from or (d as Vector2).x > ROOM_W:
				stray += 1
		_check("and none of it is in the approach", stray == 0, str(stray))

		# The geometry is the same FUNCTION of the arch line on both
		# floors. Offsetting by `boss_room_from` is what makes the two
		# comparable -- floor two's arch is 20 px further east.
		var rel: Array[float] = []
		for t in tufts:
			rel.append((t as Vector2).x - spec.boss_room_from)
		shapes[i] = rel
		await _close(room)

	# **The style must not have moved anything.** Same stride, same seed,
	# same offsets from the arch -- so the only thing that differs between
	# the two arenas is what the strokes are drawn in.
	var floors: Array[int] = _arena_floors()
	var a: Array = shapes[floors[0]]
	var aligned := true
	var sizes := PackedInt32Array()
	for f in floors:
		var b: Array = shapes[f]
		sizes.append(b.size())
		if b.size() != a.size():
			aligned = false
			continue
		for i in a.size():
			if not is_equal_approx(float(a[i]), float(b[i])):
				aligned = false
				break
	_check("A STYLE CHANGES THE MATERIAL AND NEVER THE GEOMETRY", aligned,
		"offsets per arena: %s" % str(sizes))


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


## **The author asked for a very large robot and got a wide one.**
##
## `guard.tscn` centres `Sprite2D` and sets no offset, so a 28-row
## texture lands with its bottom row on the bottom of the 10 x 28 body
## box by arithmetic. Every monster in this game was therefore 28 rows
## tall -- exactly the player's height -- and floor two's boss was first
## drawn 34 x 28, two pixels wider than floor one's slime, because height
## looked like it was spoken for. It was not spoken for; it was never
## aimed.
##
## `fit_sprite_to_texture()` aims it, and this section is the contract
## that makes a bigger picture safe: **the feet stay on the floor, the
## body box does not move, and the health row does not end up inside the
## machine.** Asked of all four floors, because the floor that must not
## change is the one nobody is editing.
func _section_sprite_aim() -> void:
	var room: Node = load(MAIN).instantiate()
	root.add_child(room)
	await _advance(2)
	var build: FloorBuild = room.get_node(^"FloorBuild")
	var boss: Guard = room.get_node(^"Guard")
	var art: Sprite2D = boss.get_node(^"Sprite2D")
	var body: CollisionShape2D = boss.get_node(^"CollisionShape2D")
	var pips: Node2D = boss.get_node(^"HealthPips")

	var tallest := 0.0
	for i in 4:
		build.apply(_spec(i))
		await _advance(2)
		var tex := art.texture
		var tall := float(tex.get_height()) if tex != null else 28.0
		tallest = maxf(tallest, tall)
		# The drawn bottom edge, in the guard's own coordinates.
		var drawn_floor: float = art.position.y + art.offset.y + tall * 0.5
		var box := (body.shape as RectangleShape2D).size
		_check("floor %d: THE BOSS'S FEET ARE ON THE BODY BOX'S FLOOR" % (i + 1),
			is_equal_approx(drawn_floor, body.position.y + box.y * 0.5),
			"drawn %.1f, box bottom %.1f (%d rows of picture)"
				% [drawn_floor, body.position.y + box.y * 0.5, int(tall)])
		# §9.0.18's rule, from the other side. `bulk` may widen the
		# hurtbox and a texture may be any size; the thing that WALKS is
		# the box every jump number was measured against.
		_check("and the body box is still 10 x 28",
			is_equal_approx(box.x, 10.0) and is_equal_approx(box.y, 28.0),
			"%.0f x %.0f" % [box.x, box.y])
		# `health_pips.gd`'s geometry is static and `PIP_Y` is -20, which
		# clears a 28-row sprite and sits inside a 44-row one. The NODE
		# moves instead, so `pip_rect()` is untouched and
		# `test_health_pips.gd` is unedited.
		var row := HealthPips.row_rect(boss.max_health)
		_check("and the health row clears the top of the picture",
			pips.position.y + row.position.y
				<= art.position.y + art.offset.y - tall * 0.5,
			"row at %.1f, picture top %.1f"
				% [pips.position.y + row.position.y,
					art.position.y + art.offset.y - tall * 0.5])

	_check("AND AT LEAST ONE BOSS IS TALLER THAN THE PLAYER IT FIGHTS",
		tallest > 28.0, "the tallest is %d rows" % int(tallest))
	_note("the player is a 10 x 28 box drawn 32 rows tall; 28 is parity, not size")

	# **Purification brings the aim back.** The monster may be 44 rows and
	# the person underneath is 28, so a `_purify()` that swapped the
	# texture and left the offset would stand the rescued predecessor
	# eight pixels into the ground.
	build.apply(_spec(1))
	await _advance(2)
	var before: float = art.offset.y
	boss.take_damage(99)
	await _advance(4)
	var after: float = art.offset.y
	var tex2 := art.texture
	var tall2 := float(tex2.get_height()) if tex2 != null else 28.0
	_check("the man who stands up is aimed again, not left at the robot's offset",
		boss.is_purified
			and is_equal_approx(art.position.y + after + tall2 * 0.5, 14.0),
		"offset %.1f -> %.1f, %d rows" % [before, after, int(tall2)])

	room.queue_free()
	await process_frame
