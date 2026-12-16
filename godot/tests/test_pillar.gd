extends SceneTree
## Assignment 10 — floor three's boss calls fire up out of the floor.
##
##   ./scripts/run-test.sh test_pillar.gd 60      (also 30 and 144)
##
## **What the author asked for:** *第三层的小怪是骷髅兵，boss是亡灵法师，一个
## 发射冰弹魔法和从地板中喷出火柱魔法的，披着巫师袍的骷髅* — floor three's
## small monsters are skeleton soldiers and its boss is a necromancer: a
## skeleton in a wizard's robe who fires ice-bolt magic AND calls pillars
## of fire up out of the floor.
##
## **The half this file is about is the second clause.** A blade reaches
## and a bolt flies, and both of them start where the ENEMY is — so the
## answer to both of them is a fact about the distance between two bodies.
## This one starts where the PLAYER is, and that is the first attack in
## this game that backing away does not answer.
##
## **So the question this file asks is not "does it hurt".** It is
## whether the three attacks have three different answers, and every
## check below that matters is one of those three asserted as a BOUND:
##
## * the column is taller than the jump, so jumping is not an answer;
## * the i-frames do not open until the roll has already carried you
##   further than the column is wide — so rolling once the fire lights is
##   not an answer either;
## * the warning is longer than the walk out of it, so moving IS.
##
## **The test contract is kept.** This reads `guard.pillars_cast`,
## `guard.has_pillar()`, `guard.bt_status`, the pillar's own public
## `state` / `warn_amount` / `burned`, and `player.health`. No decision
## function is called; the tree is driven by standing a fixture somewhere
## and letting the loop run, which is `CHANGE-BRIEF.md` §2's rule.

const GUARD := "res://features/enemy/guard.tscn"
const PLAYER := "res://features/player/player.tscn"
const PILLAR := "res://features/enemy/fire_pillar.tscn"
const MAIN := "res://game/main.tscn"
const SPECS: Array[String] = [
	"res://features/floor/floor_01.tres",
	"res://features/floor/floor_02.tres",
	"res://features/floor/floor_03.tres",
	"res://features/floor/floor_04.tres",
]
const GROUND_Y := 200.0

## `audit_jump_reach.gd`'s measured apex, §9.0.15. **Measured, not
## derived** — the arithmetic says 37.56 and the body's feet catch a lip.
## It is typed here for the same reason `make_undead_sprites.py` types it:
## the audit prints it and asserts nothing, so a file that wants it as a
## bound has to carry it.
const MEASURED_APEX := 39.0
## Half the player's body box, which is 10 × 28 on every floor (§9.0.18).
const PLAYER_HALF_W := 5.0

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


## Seconds at whatever rate the run is pinned to. §9.0.15's rule:
## `--fixed-fps` is the RENDER rate and `physics_ticks_per_second` stays
## 60 whatever it says, so every bound in this file converts at the
## running tick rate.
func _frames(seconds: float) -> int:
	return maxi(int(round(seconds * float(Engine.physics_ticks_per_second))), 1)


func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _tap(code: Key) -> void:
	_key(code, true)
	await _advance(1)
	_key(code, false)


func _spec(i: int) -> FloorSpec:
	return load(SPECS[i]) as FloorSpec


## The floors whose boss can reach the floor you are standing on, asked
## of the specs rather than typed. §9.0.19 paid for this sentence twice
## in one week: a list of floor numbers in a test is a list that goes
## stale the next time somebody arms a floor.
func _armed() -> Array[int]:
	var out: Array[int] = []
	for i in 4:
		var spec := _spec(i)
		if spec.boss_pillar_scene != null and spec.boss_pillar_px > 0.0:
			out.append(i)
	return out


func _first_armed() -> int:
	var armed := _armed()
	return armed[0] if not armed.is_empty() else 0


## The near edge of the pillar's band on a given floor, asked the way
## `guard.gd` asks it: whatever verb owns the ground below this one.
func _near_edge(spec: FloorSpec) -> float:
	if spec.boss_volley_scene != null and spec.boss_volley_px > 0.0:
		return spec.boss_volley_px
	return spec.guard_strike_px


func _init() -> void:
	await process_frame

	print("=== A · one floor's boss reaches the floor, and the bounds it owes ===")
	_section_spec()
	for which in _armed():
		print("\n=== B%d · and floor %d's BOSS is the one holding it ==="
			% [which + 1, which + 1])
		await _section_applied(which)
	print("\n=== C · it casts, into the ROOM, under the PLAYER ===")
	await _section_it_casts()
	print("\n=== D · WARN, then BURN, then gone — and only BURN hurts ===")
	await _section_states()
	print("\n=== E · three attacks, three answers ===")
	await _section_answers()
	print("\n=== F · a boss with no pillar never casts one ===")
	await _section_unarmed()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func _section_spec() -> void:
	var armed := _armed()
	_check("AT LEAST ONE FLOOR'S BOSS REACHES THE FLOOR YOU STAND ON",
		not armed.is_empty(), str(armed))
	# The half that keeps the branch honest. The unarmed floors reach
	# `PlayerInPillarRange` every decision and fail it, and if they ever
	# stopped doing that nothing else in this file would notice.
	_check("and at least one does not", armed.size() < 4, str(armed))
	_check("THE FIRST BOSS IN THE GAME IS STILL A MELEE BOSS",
		not armed.has(0), "floor one is %s"
			% ("armed" if armed.has(0) else "not"))
	_note("floors that call fire out of the floor: %s" % str(armed))

	# ---- the three constants the whole mechanic rests on ----------------
	# These belong to `fire_pillar.gd`, not to any floor, so they are
	# asked once. Each is a SENTENCE: a check that said `HEIGHT == 48`
	# would pass on a column a player could jump over.

	# 1. **Jumping is not an answer.** A player at the top of their jump
	#    has their feet `MEASURED_APEX` above the floor and the column
	#    rises `HEIGHT` out of it, so the box still contains them.
	_check("THE COLUMN IS TALLER THAN THE HIGHEST JUMP IN THIS GAME",
		FirePillar.HEIGHT > MEASURED_APEX,
		"%.0f px of fire against a %.0f px apex"
			% [FirePillar.HEIGHT, MEASURED_APEX])

	# 2. **Rolling once it lights is not an answer.** `IFRAME_FROM` is
	#    0.050 s into a 0.300 s roll, so the player is still solid for
	#    the first `ROLL_SPEED * IFRAME_FROM` pixels of it — and the
	#    column's edge is further away than that. A roll started on the
	#    frame the fire lights is a roll that is caught before it is
	#    invulnerable.
	var clear_px: float = FirePillar.WIDTH * 0.5 + PLAYER_HALF_W
	var head_start: float = Player.ROLL_SPEED * Player.IFRAME_FROM
	_check("THE ROLL IS NOT INVULNERABLE UNTIL IT HAS ALREADY LEFT",
		head_start < clear_px,
		"%.1f px before the i-frames open, against %.1f px of column"
			% [head_start, clear_px])

	# 3. **Moving IS an answer**, and the warning is what pays for it.
	_check("AND THE WARNING IS LONGER THAN THE WALK OUT OF IT",
		FirePillar.WARN_SECONDS * Player.SPEED > clear_px,
		"%.0f px of walking against %.1f px to clear"
			% [FirePillar.WARN_SECONDS * Player.SPEED, clear_px])
	_note("the burn is %.2f s, which is longer than the roll's 0.200 s of "
		% FirePillar.BURN_SECONDS
		+ "i-frames -- so walking back in before it is out is punished too")

	for i in armed:
		_bounds(i)


## Asked of every floor that carries one, so a floor armed later gets the
## same three questions without this file being edited.
func _bounds(which: int) -> void:
	var spec := _spec(which)
	var on := "floor %d: " % (which + 1)
	# 1. `PlayerInSight` gates the whole `fight` branch above `pillar`,
	#    so a boss that reached further than it could see would carry a
	#    number it could never use -- `guard_sight_px` in run 14 again.
	_check(on + "IT CANNOT REACH FURTHER THAN IT CAN SEE",
		spec.boss_pillar_px <= spec.guard_sight_px,
		"pillar %.0f, sight %.0f" % [spec.boss_pillar_px, spec.guard_sight_px])
	# 2. **The three bands are disjoint and they stack outward.** The
	#    blade owns the ground under its feet, the bolt the band above
	#    that, and this the band above THAT. A pillar range inside the
	#    bolt's would be a verb with no distance of its own.
	var near := _near_edge(spec)
	_check(on + "its band is OUTSIDE whatever verb owns the ground below it",
		spec.boss_pillar_px > near,
		"pillar %.0f, near edge %.0f" % [spec.boss_pillar_px, near])
	# 3. The band is the ground a targeted player has to leave. If the
	#    next pillar arrives before they can walk out of the band, the
	#    boss's outer range is a wall rather than a phase.
	var band: float = spec.boss_pillar_px - near
	var crossing: float = band / Player.SPEED
	_check(on + "WALKING OUT OF THE BAND IS ALWAYS AN ANSWER",
		spec.boss_pillar_cooldown > crossing,
		"%.2f s of cooldown against %.2f s of walking"
			% [spec.boss_pillar_cooldown, crossing])
	_note("%sthe band is %.0f px wide at %.0f px/s" % [on, band, Player.SPEED])


## §9.0.16's lesson, paid for twice already: **a field a resource names
## and nothing applies looks exactly like a field that works.** So this
## asks the NODE.
func _section_applied(which: int) -> void:
	var room: Node = load(MAIN).instantiate()
	root.add_child(room)
	await _advance(2)
	var build: FloorBuild = room.get_node(^"FloorBuild")
	var boss: Guard = room.get_node(^"Guard")

	build.apply(_spec(which))
	await _advance(2)
	var spec := _spec(which)
	_check("floor %d's boss calls fire out of the floor" % (which + 1),
		boss.has_pillar(),
		"scene %s, px %.0f" % [str(boss.pillar_scene), boss.pillar_px])
	_check("with the floor's own numbers and not the class defaults",
		is_equal_approx(boss.pillar_px, spec.boss_pillar_px)
			and is_equal_approx(boss.pillar_cooldown, spec.boss_pillar_cooldown)
			and boss.pillar_damage == spec.boss_pillar_damage,
		"px %.0f cool %.2f dmg %d"
			% [boss.pillar_px, boss.pillar_cooldown, boss.pillar_damage])

	# **The re-dress.** A player who dies on floor three and retries floor
	# one is this: the same node, dressed twice. A builder that only
	# wrote the fields a floor NAMES would leave floor one's slime
	# calling fire out of the ground.
	for i in 4:
		if _armed().has(i):
			continue
		build.apply(_spec(i))
		await _advance(2)
		# **Both halves, and the scene is the half that hides.** A
		# builder that writes `pillar_px = 0` and leaves the scene
		# behind passes `has_pillar()` and leaves floor one's slime
		# holding floor three's fire -- one `pillar_px` away from
		# casting it. Asking the verdict is asking the easier question.
		_check("floor %d's boss cannot, after an armed one was built" % (i + 1),
			not boss.has_pillar() and boss.pillar_scene == null
				and is_zero_approx(boss.pillar_px),
			"scene %s, px %.0f" % [str(boss.pillar_scene), boss.pillar_px])
	_note("the same node, dressed twice -- which is what a retry is")

	# **No small monster on any floor can call fire out of the floor, and
	# that is asked of all four.** It used to be asked of floor three's
	# skeletons alone, which was a fact about one crowd; `_dress_a_minion`
	# now WRITES `pillar_scene = null` rather than leaving it alone, so
	# the silence is a line of code that can be deleted and a check that
	# notices. Floor four's pilgrims are the reason: they are armed, so
	# "the builder never touches a minion's attacks" stopped being true.
	for i in 4:
		build.apply(_spec(i))
		await _advance(2)
		var crowd := room.get_node_or_null(^"Minions")
		var armed_minions := 0
		var crowd_size := 0
		if crowd != null:
			for one in crowd.get_children():
				if one is Guard:
					crowd_size += 1
					if (one as Guard).has_pillar():
						armed_minions += 1
		_check("floor %d's small monsters cannot call one" % (i + 1),
			crowd_size > 0 and armed_minions == 0,
			"%d of %d" % [armed_minions, crowd_size])
	_note("the pillar is the boss's alone on every floor, asked floor by floor")
	build.apply(_spec(which))
	await _advance(2)

	room.queue_free()
	await process_frame


## A world with nothing in it but a floor, a boss and a fixture -- so
## that what casts is the tree and not the room.
func _world(pillar: bool, boss_x := 700.0, floor_y := GROUND_Y) -> Dictionary:
	var world := Node2D.new()
	world.add_child(_ground(floor_y))

	var spec := _spec(_first_armed())
	var boss: Guard = load(GUARD).instantiate()
	boss.name = "Boss"
	boss.position = Vector2(boss_x, floor_y - 14.0)
	boss.post_west = boss_x - 20.0
	boss.post_east = boss_x + 20.0
	boss.sight_px = spec.guard_sight_px
	boss.strike_px = spec.guard_strike_px
	boss.strike_cooldown = spec.guard_strike_cooldown
	boss.max_health = 99
	boss.volley_scene = spec.boss_volley_scene
	boss.volley_px = spec.boss_volley_px
	boss.volley_speed = spec.boss_volley_speed
	boss.volley_life_s = spec.boss_volley_life_s
	boss.volley_damage = spec.boss_volley_damage
	boss.volley_cooldown = spec.boss_volley_cooldown
	boss.volley_muzzle = spec.boss_volley_muzzle
	if pillar:
		boss.pillar_scene = spec.boss_pillar_scene
		boss.pillar_px = spec.boss_pillar_px
		boss.pillar_cooldown = spec.boss_pillar_cooldown
		boss.pillar_damage = spec.boss_pillar_damage
	world.add_child(boss)

	var player: Player = load(PLAYER).instantiate()
	player.position = Vector2(boss_x - 200.0, floor_y - 14.0)
	world.add_child(player)

	root.add_child(world)
	return {"world": world, "boss": boss, "player": player}


## Floor, player, and nothing that decides anything -- for the sections
## that place a pillar by hand. **A fire placed by hand is the only way
## to ask a question about one frame of it**, because a boss casts when
## its own clock says so and not when a test is ready.
func _bare_world() -> Dictionary:
	var world := Node2D.new()
	world.add_child(_ground(GROUND_Y))
	var player: Player = load(PLAYER).instantiate()
	player.position = Vector2(700.0, GROUND_Y - 14.0)
	world.add_child(player)
	root.add_child(world)
	return {"world": world, "player": player}


func _ground(top: float) -> StaticBody2D:
	var ground := StaticBody2D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	ground.position = Vector2(960, top + 80.0)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(1920, 160)
	shape.shape = rect
	ground.add_child(shape)
	return ground


func _light(world: Node, at_x: float, damage := 1) -> FirePillar:
	var fire: FirePillar = load(PILLAR).instantiate()
	fire.damage = damage
	world.add_child(fire)
	fire.global_position = Vector2(at_x, GROUND_Y)
	return fire


func _pillars(world: Node) -> Array[Node]:
	var out: Array[Node] = []
	for child in world.get_children():
		if child is FirePillar and is_instance_valid(child):
			out.append(child)
	return out


## Hold the gap rather than the position: the boss walks, and a fixture
## pinned to an absolute x drifts out of the band being measured.
## §9.0.19's own correction, applied before it had to be made twice.
##
## The health is topped up every frame because this fixture is standing
## in a fire on purpose and a corpse leaves the band -- `guard.gd` reads
## `_player.health <= 0` in all three range conditions.
func _hold_gap(player: Player, boss: Node2D, dx: float, frames: int) -> void:
	for f in frames:
		player.global_position = Vector2(
			boss.global_position.x + dx, boss.global_position.y)
		player.health = 3
		await _advance(1)


func _section_it_casts() -> void:
	var w := _world(true)
	var world: Node2D = w["world"]
	var boss: Guard = w["boss"]
	var player: Player = w["player"]
	var spec := _spec(_first_armed())

	# Inside the pillar band and well outside the bolt's: the near edge
	# is the bolt's range, so this stands halfway between it and the
	# outer edge rather than at a number typed for floor three.
	var near := _near_edge(spec)
	var dx: float = -(near + spec.boss_pillar_px) * 0.5

	# **Caught on the frame it appears, not looked up afterwards.**
	# §9.0.19's surviving mutation was a muzzle checked 1.2 s after the
	# shot, by which time the projectile's position said nothing about
	# where it was born. This one does not even fly -- it just sits
	# there while the boss and the fixture walk away from it -- and that
	# is the same trap with the motion on the other side. The first
	# draft of this check read 428 against a player at 389.
	var born_x := INF
	var born_player_x := INF
	var born_boss_x := INF
	var born_y := INF
	var born_parent: Node = null
	var seen := 0
	for f in _frames(3.0):
		player.global_position = Vector2(
			boss.global_position.x + dx, boss.global_position.y)
		player.health = 3
		await _advance(1)
		if boss.pillars_cast > seen:
			seen = boss.pillars_cast
			if born_x == INF:
				var fresh := _pillars(world)
				if not fresh.is_empty():
					var one: FirePillar = fresh[fresh.size() - 1]
					born_x = one.global_position.x
					born_y = one.global_position.y
					born_parent = one.get_parent()
					born_player_x = player.global_position.x
					born_boss_x = boss.global_position.x
	_check("THE BOSS CALLS FIRE UP AT A PLAYER IT CANNOT REACH",
		boss.pillars_cast > 0, "%d in 3 s at %.0f px" % [boss.pillars_cast, -dx])

	# **Into the room, not onto itself.** A pillar parented to the guard
	# would ride the guard, which is the one thing this attack must not
	# do: the whole point is that it is somewhere the attacker is not.
	_check("and the fire is a child of the ROOM, not of the boss",
		born_parent == world, "parented to %s"
			% ("the room" if born_parent == world else str(born_parent)))
	# **Under the player**, which is the sentence the whole feature is.
	_check("IT COMES UP UNDER THE PLAYER AND NOT UNDER THE BOSS",
		absf(born_x - born_player_x) <= 1.0
			and absf(born_x - born_boss_x) > 100.0,
		"born at %.0f, player %.0f, boss %.0f"
			% [born_x, born_player_x, born_boss_x])
	# And on the floor the boss is standing on, derived from the boss's
	# own body rather than from the literal 200.
	_check("standing on the same floor the boss is standing on",
		is_equal_approx(born_y, boss.global_position.y + Guard.BODY_H * 0.5),
		"fire y %.1f, boss y %.1f" % [born_y, boss.global_position.y])

	# **It casts on its own clock.** Measured, not read: §9.0.16's
	# survivor was a cooldown stored and never waited for, and the only
	# check that could see it was one that timed the gap.
	var before := boss.pillars_cast
	var first := -1
	var second := -1
	seen = before
	for f in _frames(5.0):
		player.global_position = Vector2(
			boss.global_position.x + dx, boss.global_position.y)
		player.health = 3
		await _advance(1)
		if boss.pillars_cast > seen:
			seen = boss.pillars_cast
			if first < 0:
				first = Engine.get_physics_frames()
			elif second < 0:
				second = Engine.get_physics_frames()
	_check("AND IT CASTS AGAIN, ON ITS OWN COOLDOWN AND NOT EVERY FRAME",
		first >= 0 and second >= 0, "%d casts in 5 s" % (seen - before))
	if first >= 0 and second >= 0:
		var gap: float = float(second - first) \
			/ float(Engine.physics_ticks_per_second)
		_check("the gap is the cooldown it was given",
			gap >= spec.boss_pillar_cooldown - 0.15,
			"%.2f s between casts, cooldown %.2f"
				% [gap, spec.boss_pillar_cooldown])

	world.queue_free()
	await process_frame

	# ---- and the lower bound, which is the bug the bolt already had ----
	# §9.0.19 found the volley firing point-blank because `_strike`
	# answers FAILURE on cooldown and the Selector fell through. The
	# pillar sits one branch further down and would have inherited it,
	# so the same question is asked here: standing where the BOLT is the
	# answer, the floor must stay cold.
	var w2 := _world(true)
	var world2: Node2D = w2["world"]
	var boss2: Guard = w2["boss"]
	var player2: Player = w2["player"]
	await _hold_gap(player2, boss2, -(near * 0.6), _frames(3.0))
	_check("STANDING INSIDE THE BOLT'S BAND, THE FLOOR STAYS COLD",
		boss2.pillars_cast == 0,
		"%d pillars at %.0f px, bolt range %.0f"
			% [boss2.pillars_cast, near * 0.6, near])
	_check("and it is doing the other thing instead",
		boss2.volleys_fired > 0, "%d bolts" % boss2.volleys_fired)
	world2.queue_free()
	await process_frame

	# ---- and the floor it lands on is DERIVED ---------------------------
	# Every room this game has is flat at y 200, so a literal 200 in
	# `_spawn_pillar` would be right on every floor that exists and
	# wrong on the first one that is not. The whole fixture is lifted
	# 40 px to ask the question a flat room cannot.
	var raised := 160.0
	var w3 := _world(true, 700.0, raised)
	var world3: Node2D = w3["world"]
	var boss3: Guard = w3["boss"]
	var player3: Player = w3["player"]
	var high_y := INF
	var cast3 := 0
	for f in _frames(3.0):
		player3.global_position = Vector2(
			boss3.global_position.x + dx, boss3.global_position.y)
		player3.health = 3
		await _advance(1)
		if boss3.pillars_cast > cast3:
			cast3 = boss3.pillars_cast
			var fresh3 := _pillars(world3)
			if high_y == INF and not fresh3.is_empty():
				high_y = fresh3[fresh3.size() - 1].global_position.y
	_check("THE FLOOR IT COMES OUT OF IS THE ONE THE BOSS STANDS ON",
		is_equal_approx(high_y, raised) and not is_equal_approx(high_y, GROUND_Y),
		"born at y %.1f on a floor at %.0f, not %.0f"
			% [high_y, raised, GROUND_Y])
	world3.queue_free()
	await process_frame

	# ---- and it WALKS between casts ------------------------------------
	# `_cast_pillar` answers FAILURE while its own clock runs so the
	# Selector falls through to `MoveToPlayer` -- §9.0.16's rule, that a
	# boss on cooldown closes rather than standing still. A version that
	# answered RUNNING would look identical to every check above,
	# because all of them hold the GAP rather than the ground. This one
	# pins the player to a spot and watches the boss leave its post.
	var w4 := _world(true, 700.0)
	var world4: Node2D = w4["world"]
	var boss4: Guard = w4["boss"]
	var player4: Player = w4["player"]
	var stood := boss4.global_position.x
	var anchor := Vector2(stood + dx, GROUND_Y - 14.0)
	for f in _frames(3.0):
		player4.global_position = anchor
		player4.health = 3
		await _advance(1)
	var closed: float = stood - boss4.global_position.x
	_check("AND IT CLOSES BETWEEN CASTS RATHER THAN WAITING ON ITS CLOCK",
		boss4.pillars_cast > 0 and closed > 20.0,
		"%d cast, walked %.0f px of the %.0f between them"
			% [boss4.pillars_cast, closed, -dx])
	world4.queue_free()
	await process_frame


func _section_states() -> void:
	var w := _bare_world()
	var world: Node2D = w["world"]
	var player: Player = w["player"]
	await _advance(4)
	var start: int = player.health

	var fire := _light(world, player.global_position.x)
	await _advance(1)
	_check("a new pillar is WARNING", fire.state == FirePillar.State.WARN,
		"state %d, warn %.2f" % [fire.state, fire.warn_amount])

	# **The warning does not hurt, and that is what makes it a warning.**
	# A column that burned from the first frame would be a column with no
	# answer at all -- the three answers in section E are all spent
	# during these 0.50 s.
	await _advance(_frames(FirePillar.WARN_SECONDS * 0.6))
	_check("THE WARNING DOES NOT BURN", player.health == start
		and not fire.burned, "health %d of %d, burned %s"
			% [player.health, start, str(fire.burned)])
	_check("and it is getting brighter", fire.warn_amount > 0.4
		and fire.warn_amount < 1.0, "%.2f" % fire.warn_amount)

	# Then it lights, and the player who never moved is burned by the
	# OVERLAP SCAN -- `body_entered` fires on a crossing and this player
	# never crossed anything. §9.0.8 measured that an `Area2D` publishes
	# its overlap list at the end of a physics step; a box that waited to
	# be told would never hear about the one person it is aimed at.
	await _advance(_frames(FirePillar.WARN_SECONDS * 0.5) + 2)
	_check("THEN IT LIGHTS, AND WHOEVER NEVER MOVED IS BURNED",
		fire.burned and player.health < start,
		"health %d of %d, state %d" % [player.health, start, fire.state])

	# And it goes out on its own. Bounded, per §9.0.11: a walk that is
	# not bounded is a walk the mutation that breaks the exit makes
	# silent rather than red.
	# **Counted in PHYSICS frames and not in iterations**, which is
	# §9.0.15's rule arriving from a third direction. `_advance(1)`
	# waits for one physics frame, but a `--fixed-fps 30` run advances
	# TWO of them per `process_frame`, so a loop that counts its own
	# turns counts half the time at 30 and this check went red on a
	# pillar that burned for exactly as long as it does at 60.
	var limit := _frames(FirePillar.WARN_SECONDS + FirePillar.BURN_SECONDS + 0.5)
	var lit_at := Engine.get_physics_frames()
	while is_instance_valid(fire) \
			and Engine.get_physics_frames() - lit_at < limit:
		await _advance(1)
	var burned_for: float = float(Engine.get_physics_frames() - lit_at) \
		/ float(Engine.physics_ticks_per_second)
	_check("AND IT GOES OUT ON ITS OWN", not is_instance_valid(fire),
		"%.2f s of a %.2f s bound" % [burned_for,
			float(limit) / float(Engine.physics_ticks_per_second)])
	_check("after the burn and not before it",
		burned_for >= FirePillar.BURN_SECONDS * 0.5,
		"%.2f s of burning" % burned_for)

	world.queue_free()
	await process_frame


## **Three attacks, three answers**, each one hand-placed so that it is
## one claim and not a fixture playing well. §9.0.19's A/B: the fixture
## that rolled on a loop and passed with the same number the standing one
## got is why nothing here is driven by "play it and see".
func _section_answers() -> void:
	# ---- 1 · standing still is not an answer (the control) -------------
	var w := _bare_world()
	var world: Node2D = w["world"]
	var player: Player = w["player"]
	await _advance(4)
	var start: int = player.health
	var fire := _light(world, player.global_position.x)
	await _advance(_frames(FirePillar.WARN_SECONDS) + 3)
	_check("standing in it burns you, which is the control",
		player.health < start, "health %d of %d" % [player.health, start])
	world.queue_free()
	await process_frame

	# ---- 2 · JUMPING IS NOT AN ANSWER ----------------------------------
	# The player is placed at the apex `audit_jump_reach.gd` measured,
	# which is the best a jump can do. **Placed rather than jumped** so
	# that the frame the fire lights is the frame the player is highest;
	# a real jump timed by hand would be a test of the timing.
	w = _bare_world()
	world = w["world"]
	player = w["player"]
	await _advance(4)
	start = player.health
	var at_x: float = player.global_position.x
	fire = _light(world, at_x)
	var apex := Vector2(at_x, GROUND_Y - 14.0 - MEASURED_APEX)
	for f in _frames(FirePillar.WARN_SECONDS) + 3:
		player.global_position = apex
		player.velocity = Vector2.ZERO
		await _advance(1)
	_check("JUMPING DOES NOT CLEAR IT", player.health < start,
		"%.0f px up, health %d of %d" % [MEASURED_APEX, player.health, start])
	world.queue_free()
	await process_frame

	# ---- 3 · WALKING OUT IS -------------------------------------------
	# One body-width-and-a-half clear of the column's edge, which is
	# less than the 48 px the warning pays for. Held there so the claim
	# is about the geometry and not about how fast a fixture walks.
	w = _bare_world()
	world = w["world"]
	player = w["player"]
	await _advance(4)
	start = player.health
	at_x = player.global_position.x
	fire = _light(world, at_x)
	var clear_px: float = FirePillar.WIDTH * 0.5 + PLAYER_HALF_W
	var safe := Vector2(at_x + clear_px + 2.0, GROUND_Y - 14.0)
	# **Its own verdict, caught on the way out.** `burned` is written and
	# the node is freed inside one physics step, so a test that polls it
	# afterwards is reading a freed object -- §9.0.19's `tree_exiting`
	# lesson, which cost that run a check that looked green.
	# A DICTIONARY and not two locals: a GDScript lambda captures a local
	# by VALUE, so a callback writing `burned = ...` writes to its own
	# copy and the check reads whatever it was initialised to. The first
	# draft of this check was green or red depending on that initial
	# value and on nothing else.
	var out := {"went_out": false, "burned": false}
	fire.tree_exiting.connect(func() -> void:
		out["went_out"] = true
		out["burned"] = fire.burned)
	# **Bounded, and run until the node is actually gone.** The first
	# draft stopped four frames after the burn should have ended and
	# read an initial value instead of the verdict -- a check that is
	# green or red depending on whether the callback has run yet is not
	# a check. §9.0.11's rule about bounded walks, with the bound doing
	# the work rather than a fixed count.
	var spent := 0
	var limit := _frames(FirePillar.WARN_SECONDS + FirePillar.BURN_SECONDS + 0.5)
	while is_instance_valid(fire) and spent < limit:
		player.global_position = safe
		spent += 1
		await _advance(1)
	_check("WALKING OUT OF IT WORKS", out["went_out"]
		and player.health == start and not out["burned"],
		"%.0f px clear, health %d of %d, it burned %s, gone %s"
			% [clear_px + 2.0, player.health, start,
				str(out["burned"]), str(out["went_out"])])
	_note("the warning pays for %.0f px and the walk out costs %.0f"
		% [FirePillar.WARN_SECONDS * Player.SPEED, clear_px])
	world.queue_free()
	await process_frame

	# ---- 4 · AND ROLLING ONCE IT LIGHTS IS NOT -------------------------
	# **This is the answer the arithmetic in section A says is false**,
	# driven for real. The roll is a real roll through `Input`, started
	# on the frame the fire lights, and the player is burned before the
	# i-frames ever open.
	w = _bare_world()
	world = w["world"]
	player = w["player"]
	await _advance(4)
	start = player.health
	at_x = player.global_position.x
	fire = _light(world, at_x)
	await _advance(_frames(FirePillar.WARN_SECONDS))
	await _tap(KEY_K)
	var rolled := player.is_rolling()
	await _advance(_frames(0.300) + 2)
	_check("ROLLING ONCE IT HAS LIT DOES NOT SAVE YOU",
		player.health < start,
		"rolled %s, health %d of %d" % [str(rolled), player.health, start])
	_check("and it really was a roll, not a fixture standing there", rolled)
	_note("the i-frames open %.1f px in and the column is %.1f px wide"
		% [Player.ROLL_SPEED * Player.IFRAME_FROM,
			FirePillar.WIDTH * 0.5 + PLAYER_HALF_W])
	_note("rolling DURING the warning is just moving, and moving works")
	world.queue_free()
	await process_frame


## The branch is in every tree and three floors fail it every decision.
## **That is the whole reason `test_guard_bt.gd` is still 53 checks and
## unedited** -- one tree, four bosses, §1 [decided].
func _section_unarmed() -> void:
	var w := _world(false)
	var world: Node2D = w["world"]
	var boss: Guard = w["boss"]
	var player: Player = w["player"]
	_check("a boss with no pillar scene cannot call one",
		not boss.has_pillar())
	await _hold_gap(player, boss, -200.0, _frames(3.0))
	_check("AND NEVER DOES, STAND WHERE YOU LIKE",
		boss.pillars_cast == 0 and _pillars(world).is_empty(),
		"%d cast, %d in the room"
			% [boss.pillars_cast, _pillars(world).size()])
	# **But the branch is still reached**, which is the half that proves
	# the tree did not fork. A condition nobody visits is a condition
	# that could be deleted without a check going red.
	_check("but the branch is still in its tree, answering no",
		boss.bt_status.has(&"PlayerInPillarRange"),
		str(boss.bt_trace))

	# **A scene without a range is not a weapon**, which is the shape
	# `has_volley()` already carries and the shape `guard.tscn` ships:
	# the pair is the switch, and either half alone is off. Without
	# this, a `has_pillar()` that read only the scene would pass every
	# other check in this file, because the three unarmed floors name no
	# scene either.
	boss.pillar_scene = _spec(_first_armed()).boss_pillar_scene
	boss.pillar_px = 0.0
	await _hold_gap(player, boss, -200.0, _frames(2.0))
	_check("A PILLAR SCENE WITH NO RANGE IS STILL NOT ARMED",
		not boss.has_pillar() and boss.pillars_cast == 0
			and _pillars(world).is_empty(),
		"scene %s, px %.0f, %d cast"
			% [str(boss.pillar_scene), boss.pillar_px, boss.pillars_cast])
	world.queue_free()
	await process_frame
