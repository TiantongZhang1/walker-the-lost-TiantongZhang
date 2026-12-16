extends SceneTree
## Assignment 10 — floor two's boss fires, and three floors do not.
##
##   ./scripts/run-test.sh test_volley.gd 60      (also 30 and 144)
##
## **What the author asked for:** *第二层也这么干，boss 是个很大的机器人，
## 会近战挥刀也会发射电磁波，小怪是小号的机器爬虫* — floor two gets the same
## approach-and-arena shape, its boss is a very large robot that both swings
## a blade in melee AND fires electromagnetic waves, and its small monsters
## are little mechanical crawlers.
##
## **The half this file is about is the second verb.** Every enemy in this
## game has had exactly one way of hurting you since A9, and the tree's
## `fight` branch had exactly two leaves to say so: swing if you can reach,
## walk if you cannot. A boss with a ranged attack is the first thing that
## can do something in between, and the question is not whether a
## projectile flies — `test_weapon.gd` settled that for the staff — but
## **whether adding a branch to the one tree left the other three floors
## alone**, and whether the numbers on it leave the player an answer.
##
## **The test contract is kept.** This reads `guard.volleys_fired`,
## `guard.bt_status`, `guard.has_volley()` and the public fields a floor
## sets, plus `player.health` and the wave's own `travelled` / `ended`.
## No decision function is called and the tree is driven by standing a
## fixture somewhere and letting the loop run, which is `CHANGE-BRIEF.md`
## §2's rule.

const GUARD := "res://features/enemy/guard.tscn"
const PLAYER := "res://features/player/player.tscn"
const WAVE := "res://features/enemy/emp_wave.tscn"
const MAIN := "res://game/main.tscn"
const SPECS: Array[String] = [
	"res://features/floor/floor_01.tres",
	"res://features/floor/floor_02.tres",
	"res://features/floor/floor_03.tres",
	"res://features/floor/floor_04.tres",
]
const GROUND_Y := 200.0
## How late a loop can NOTICE something that happened on an exact tick.
## At `--fixed-fps 30` a `process_frame` carries two physics frames, so a
## watcher sees every other one and a value that is exact at 60 reads up
## to two frames late. Three frames of slack, so the bound is about the
## guard's clock and not about the suite's sampling rate.
const SAMPLE_SLACK := 3.0 / 60.0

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


## Seconds at whatever rate the run is pinned to. §9.0.15's rule: every
## bound in this file converts at the running tick rate, because
## `--fixed-fps` is the RENDER rate and `physics_ticks_per_second` stays
## 60 whatever it says.
func _frames(seconds: float) -> int:
	return maxi(int(seconds * float(Engine.physics_ticks_per_second)), 1)


## §2's rule: the fixture is driven through `Input`, never by calling a
## player method. `Input.parse_input_event` reaches `_unhandled_input`
## from a `SceneTree` script; `test_menu.gd` records the one place it
## does not.
func _tap(code: Key) -> void:
	_key(code, true)
	Input.flush_buffered_events()
	await _advance(1)
	_key(code, false)
	Input.flush_buffered_events()


func _spec(i: int) -> FloorSpec:
	return load(SPECS[i]) as FloorSpec


## The floors whose boss has something that flies, asked of the specs.
##
## **It was a constant naming floor two for one run.** Run 16 armed one
## floor and wrote the number down; run 17 armed a second and every
## section in this file was about the first by name.
## `test_boss_room.gd` learned the same lesson in the same week and the
## rule is the same: a list of floor numbers typed into a test is a list
## that goes stale the next time somebody adds a floor.
func _armed() -> Array[int]:
	var out: Array[int] = []
	for i in 4:
		var spec := _spec(i)
		if spec.boss_volley_scene != null and spec.boss_volley_px > 0.0:
			out.append(i)
	return out


## The one the single-floor sections drive.
## The floors whose boss fires more than one shot per commitment. Asked
## of the specs: §9.0.21 deleted two lists of floor numbers from this
## suite in one afternoon and this file is not getting a third.
func _bursting() -> Array[int]:
	var out: Array[int] = []
	for i in _armed():
		if _spec(i).boss_volley_burst > 1:
			out.append(i)
	return out


## The shot's own box, read off its own scene rather than typed.
func _shot_box(spec: FloorSpec) -> Vector2:
	var shot: Node = spec.boss_volley_scene.instantiate()
	var hull: CollisionShape2D = shot.get_node(^"CollisionShape2D")
	var size: Vector2 = (hull.shape as RectangleShape2D).size
	shot.free()
	return size


## How long the player's FEET stay above `h` pixels of floor, derived
## from `Player.JUMP_VELOCITY` and `Player.GRAVITY` and never typed.
##
## h(t) = v·t − ½g·t², so the feet are above `h` between the two roots
## of ½g·t² − v·t + h = 0 and the airtime above it is the gap between
## them. Zero if the jump never gets there at all.
func _airtime_above(h: float) -> float:
	var v := -Player.JUMP_VELOCITY
	var g := Player.GRAVITY
	var disc := v * v - 2.0 * g * h
	if disc <= 0.0:
		return 0.0
	return 2.0 * sqrt(disc) / g


func _first_armed() -> int:
	var armed := _armed()
	return armed[0] if not armed.is_empty() else 0


func _init() -> void:
	await process_frame

	print("=== A · one floor names a ranged attack and three do not ===")
	_section_spec()
	for which in _armed():
		print("\n=== B%d · and floor %d's BOSS is the one holding it ==="
			% [which + 1, which + 1])
		await _section_applied(which)
		print("\n=== C%d · it fires, into the room, the way it is facing ==="
			% (which + 1))
		await _section_it_fires(which)
	print("\n=== D · the blade outranks it ===")
	await _section_melee_first()
	print("\n=== E · what the wave does to a player ===")
	await _section_it_hurts()
	print("\n=== F · and what stops it ===")
	await _section_stopped()
	print("\n=== G · a boss with no volley never reaches the branch ===")
	await _section_unarmed()
	for which in _bursting():
		print("\n=== H%d · floor %d fires THREE, and the jump is the answer ==="
			% [which + 1, which + 1])
		await _section_barrage(which)

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## **Every number here is a bound with a sentence behind it**, and the
## sentence is asserted rather than the value. A check that said
## `volley_px == 160` would pass on a boss that could not see that far.
func _section_spec() -> void:
	var armed := _armed()
	_check("AT LEAST ONE FLOOR'S BOSS HAS SOMETHING THAT FLIES",
		not armed.is_empty(), str(armed))
	# **And at least one does not**, which is the half that keeps the
	# branch honest: the unarmed floors reach `PlayerInVolleyRange` and
	# fail it every tick, and if they stopped doing that nothing else in
	# this file would notice.
	_check("and at least one does not", armed.size() < 4, str(armed))
	_check("THE FIRST BOSS IN THE GAME IS A MELEE BOSS", not armed.has(0),
		"floor one is %s" % ("armed" if armed.has(0) else "not"))
	_note("armed floors: %s" % str(armed))

	for i in armed:
		_bounds(i)


## **Every number here is a bound with a sentence behind it**, asked of
## every floor that carries one. A floor added later gets the same five
## questions without this file being edited.
func _bounds(which: int) -> void:
	var spec := _spec(which)
	var on := "floor %d: " % (which + 1)
	# 1. It cannot shoot further than it can see. `PlayerInSight` gates
	#    the whole `fight` branch above `volley`, so a boss whose volley
	#    outranged its sight would carry a number it could never use --
	#    which is `guard_sight_px` in run 14 all over again.
	_check(on + "IT CANNOT SHOOT FURTHER THAN IT CAN SEE",
		spec.boss_volley_px <= spec.guard_sight_px,
		"volley %.0f, sight %.0f" % [spec.boss_volley_px, spec.guard_sight_px])
	# 2. Faster than a walking player, so retreating is not the answer.
	#    §7.1 has one defensive verb and this is the floor that asks for it.
	_check(on + "the shot is faster than a walking player",
		spec.boss_volley_speed > Player.SPEED,
		"%.0f against %.0f" % [spec.boss_volley_speed, Player.SPEED])
	# 3. A shot taken at the edge of its range still gets there, or the
	#    boss spends its cooldown on a wave that expires in mid-air.
	_check(on + "and lives long enough to cross its own range",
		spec.boss_volley_speed * spec.boss_volley_life_s >= spec.boss_volley_px,
		"%.0f px of flight against %.0f px of range"
			% [spec.boss_volley_speed * spec.boss_volley_life_s,
				spec.boss_volley_px])
	# 4. **The one that makes the fight a fight.** The band between the
	#    blade and the edge of the volley is the ground a shot player has
	#    to cross; if the next wave arrives before they can, the boss's
	#    range is a wall rather than a phase.
	var band: float = spec.boss_volley_px - spec.guard_strike_px
	var closing: float = band / Player.SPEED
	_check(on + "WALKING AT IT IS ALWAYS AN ANSWER TO BEING SHOT AT",
		spec.boss_volley_cooldown > closing,
		"%.2f s of cooldown against %.2f s of closing"
			% [spec.boss_volley_cooldown, closing])
	_note("the band is %.0f px wide at %.0f px/s" % [band, Player.SPEED])
	# 5. The roll is the other answer and it has to FIT, which is a
	#    tighter bound than it looks. The wave is 14 px long and the
	#    player 10 px wide, so 24 px pass through each other at the
	#    wave's own speed; the i-frame window is 0.200 s. One roll covers
	#    one wave and **the slack is 0.040 s**, which is a quarter of the
	#    exposure and not a comfortable margin. It is asserted as the
	#    bound it is rather than rounded up into a claim about ease.
	# **The shot's own length, read off its own scene.** Run 16 typed 14
	# because floor two's wave is 14 px long; floor three's shard is 12,
	# and a bound that is really about this projectile has to ask this
	# projectile.
	var shot: Node = spec.boss_volley_scene.instantiate()
	var hull: CollisionShape2D = shot.get_node(^"CollisionShape2D")
	var shot_len: float = (hull.shape as RectangleShape2D).size.x
	shot.free()
	var crossing: float = (10.0 + shot_len) / spec.boss_volley_speed
	_check(on + "ONE ROLL COVERS ONE SHOT", crossing < 0.200,
		"%.0f px at %.0f px/s is %.3f s against 0.200 s"
			% [10.0 + shot_len, spec.boss_volley_speed, crossing])
	_note("the slack is %.3f s; the jump is the answer with room in it"
		% (0.200 - crossing))
	_note("IFRAME_FROM 0.050 to IFRAME_TO 0.250 -- §9.0.8's one number")

	# ---- and if it fires more than one, the jump has to cover all of them
	#
	# **A burst is a chain with the other verb**: N beats spaced S apart,
	# continued by the clock. The roll answers one shot (above) and the
	# jump answers the barrage, so the barrage's bound is the JUMP -- how
	# long the player's feet stay above the bolt's top edge against how
	# long the barrage takes to pass through them.
	_check(on + "the burst is a whole number of shots",
		spec.boss_volley_burst >= 1, "burst %d" % spec.boss_volley_burst)
	if spec.boss_volley_burst <= 1:
		_check(on + "and a single shot names no spacing",
			is_zero_approx(spec.boss_volley_spacing),
			"spacing %.2f" % spec.boss_volley_spacing)
	else:
		var box := _shot_box(spec)
		_check(on + "shots that come in a burst are spaced apart",
			spec.boss_volley_spacing > 0.0,
			"spacing %.2f" % spec.boss_volley_spacing)
		# The muzzle sits `volley_muzzle.y` from the boss's centre and the
		# boss's centre is half a body box off the floor, so this is the
		# bolt's TOP edge measured from the ground the player stands on.
		var top := Guard.BODY_H * 0.5 - spec.boss_volley_muzzle.y + box.y * 0.5
		var clear := _airtime_above(top)
		var span: float = float(spec.boss_volley_burst - 1) \
			* spec.boss_volley_spacing
		var pass_through: float = (10.0 + box.x) / spec.boss_volley_speed
		_check(on + "THE JUMP CLEARS THE WHOLE BARRAGE AND NOT JUST THE FIRST",
			clear > span + pass_through,
			"%.3f s above %.0f px against %.3f s of barrage"
				% [clear, top, span + pass_through])
		_note("slack %.3f s -- asserted as the bound it is, not as ease"
			% (clear - span - pass_through))
		# And the commitment has to finish inside its own wait, or
		# `volley_cooldown` stops meaning the gap between barrages.
		_check(on + "and the whole barrage is shorter than its cooldown",
			span < spec.boss_volley_cooldown,
			"%.3f s of barrage, %.2f s of wait"
				% [span, spec.boss_volley_cooldown])


## §9.0.16's lesson, which this project has now paid for twice: **a field
## a resource names and nothing applies looks exactly like a field that
## works.** So this asks the NODE.
func _section_applied(which: int) -> void:
	var room: Node = load(MAIN).instantiate()
	root.add_child(room)
	await _advance(2)
	var build: FloorBuild = room.get_node(^"FloorBuild")
	var boss: Guard = room.get_node(^"Guard")

	build.apply(_spec(which))
	await _advance(2)
	var spec := _spec(which)
	_check("floor %d's boss is armed" % (which + 1), boss.has_volley(),
		"scene %s, px %.0f" % [str(boss.volley_scene), boss.volley_px])
	_check("with the floor's own numbers and not the class defaults",
		is_equal_approx(boss.volley_px, spec.boss_volley_px)
			and is_equal_approx(boss.volley_speed, spec.boss_volley_speed)
			and is_equal_approx(boss.volley_cooldown, spec.boss_volley_cooldown)
			and boss.volley_damage == spec.boss_volley_damage,
		"px %.0f speed %.0f cool %.2f dmg %d"
			% [boss.volley_px, boss.volley_speed, boss.volley_cooldown,
				boss.volley_damage])
	# **And the burst, asked of the NODE.** A mutation that deleted the
	# two lines writing it survived every check in this file: the bishop
	# fired one shot instead of three and nothing above asks the boss how
	# many it carries. That is §9.0.16's `guard_sight_px` for the third
	# time in this project -- a number stored and not used looks exactly
	# like a number used, to a test that reads the number.
	_check("and the burst it carries is the floor's, not the class default",
		boss.volley_burst == spec.boss_volley_burst
			and is_equal_approx(boss.volley_spacing, spec.boss_volley_spacing),
		"burst %d spacing %.2f" % [boss.volley_burst, boss.volley_spacing])

	# **The re-dress, which is the one a builder gets wrong.** A player who
	# dies on floor two and retries floor one is this: the same node,
	# dressed twice. A builder that only writes the fields a floor NAMES
	# would leave floor one's boss holding floor two's volley.
	for i in 4:
		if _armed().has(i):
			continue
		build.apply(_spec(i))
		await _advance(2)
		_check("floor %d's boss is not armed after an armed one was" % (i + 1),
			not boss.has_volley(),
			"scene %s, px %.0f" % [str(boss.volley_scene), boss.volley_px])
		_check("and floor %d's boss fires once, not in a burst" % (i + 1),
			boss.volley_burst == _spec(i).boss_volley_burst
				and is_equal_approx(boss.volley_spacing,
					_spec(i).boss_volley_spacing),
			"burst %d spacing %.2f" % [boss.volley_burst, boss.volley_spacing])
	_note("the same node, dressed twice -- which is what a retry is")

	# **A minion is armed exactly when its floor says so, and that is a
	# rule over all four floors rather than a fact about floor two's
	# crawlers.** Until floor four there was nothing to say but "never",
	# and "never" is the one answer a builder can give by doing nothing
	# at all. The pilgrims carry a book, so the silence on the other
	# three floors is now a decision somebody had to write down -- and
	# the re-dress above is the shape that gets it wrong.
	for i in 4:
		var floor_spec := _spec(i)
		build.apply(floor_spec)
		await _advance(2)
		var crowd := room.get_node_or_null(^"Minions")
		var armed_minions := 0
		var crowd_size := 0
		var wrongly_dressed := 0
		if crowd != null:
			for one in crowd.get_children():
				if one is Guard:
					crowd_size += 1
					var small := one as Guard
					if small.has_volley():
						armed_minions += 1
						if small.volley_scene != floor_spec.minion_volley_scene \
							or not is_equal_approx(
								small.volley_px, floor_spec.minion_volley_px):
							wrongly_dressed += 1
		var wants: bool = floor_spec.minion_volley_scene != null \
			and floor_spec.minion_volley_px > 0.0
		_check("floor %d's small monsters are armed only if its floor says so"
			% (i + 1),
			crowd_size > 0 and armed_minions == (crowd_size if wants else 0),
			"%d of %d armed, floor asks for %s"
				% [armed_minions, crowd_size, "a book" if wants else "nothing"])
		if wants:
			_check("and every one of them took floor %d's own numbers" % (i + 1),
				wrongly_dressed == 0,
				"%d of %d wrong" % [wrongly_dressed, armed_minions])
	_note("floor four is the first floor in this game whose MINIONS shoot back")
	build.apply(_spec(which))
	await _advance(2)

	room.queue_free()
	await process_frame


## A world with nothing in it but a floor, a boss and a fixture — so that
## what fires is the tree and not the room.
func _world(volley: bool, boss_x := 700.0, which := -1) -> Dictionary:
	var world := Node2D.new()
	var ground := StaticBody2D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	ground.position = Vector2(960, GROUND_Y + 80.0)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(1920, 160)
	shape.shape = rect
	ground.add_child(shape)
	world.add_child(ground)

	var spec := _spec(which if which >= 0 else _first_armed())
	var boss: Guard = load(GUARD).instantiate()
	boss.name = "Boss"
	boss.position = Vector2(boss_x, GROUND_Y - 14.0)
	boss.post_west = boss_x - 20.0
	boss.post_east = boss_x + 20.0
	boss.sight_px = spec.guard_sight_px
	boss.strike_px = spec.guard_strike_px
	boss.strike_cooldown = spec.guard_strike_cooldown
	boss.max_health = 99
	if volley:
		boss.volley_scene = spec.boss_volley_scene
		boss.volley_px = spec.boss_volley_px
		boss.volley_speed = spec.boss_volley_speed
		boss.volley_life_s = spec.boss_volley_life_s
		boss.volley_damage = spec.boss_volley_damage
		boss.volley_cooldown = spec.boss_volley_cooldown
		boss.volley_muzzle = spec.boss_volley_muzzle
		boss.volley_burst = spec.boss_volley_burst
		boss.volley_spacing = spec.boss_volley_spacing
	world.add_child(boss)

	var player: Player = load(PLAYER).instantiate()
	player.position = Vector2(boss_x - 120.0, GROUND_Y - 14.0)
	world.add_child(player)

	root.add_child(world)
	return {"world": world, "boss": boss, "player": player}


## Every `EnemyBolt` currently in a world.
func _waves(world: Node) -> Array[Node]:
	var out: Array[Node] = []
	for child in world.get_children():
		if child is EnemyBolt and is_instance_valid(child):
			out.append(child)
	return out


## Hold the fixture where it stands. The boss pushes and a fixture that
## drifts measures the drift -- `test_floors.gd` section K paid for that
## sentence first.
func _pin(player: Node2D, at: Vector2, frames: int) -> void:
	for f in frames:
		player.global_position = at
		await _advance(1)


## Hold the fixture a fixed distance from the boss instead of at a fixed
## spot.
##
## **The difference is a measurement that lied.** Pinning the player at an
## absolute x and letting the boss walk toward it measured 1 shot in 3.8
## seconds of a 1.6 second cooldown -- and the reason was not the
## cooldown: the boss had closed to inside its own blade and switched to
## the other verb. A fixture that lets the subject change the question is
## measuring the answer to a different one.
func _hold_gap(player: Node2D, boss: Node2D, dx: float, frames: int) -> void:
	for f in frames:
		player.global_position = Vector2(
			boss.global_position.x + dx, boss.global_position.y)
		await _advance(1)


func _section_it_fires(which: int) -> void:
	var w := _world(true, 700.0, which)
	var world: Node2D = w["world"]
	var boss: Guard = w["boss"]
	var player: Player = w["player"]
	# West of the boss, inside the volley band and well outside the blade.
	# **150 and not 120** so that a wave takes a whole second to arrive
	# and there is something in flight to look at; at 120 the first shot
	# had already reached the fixture before the next check ran. Facing is
	# not set here -- the tree turns the boss toward the player, which is
	# the thing the direction check is really about.
	var gap := -150.0
	# **Caught on the frame it appears, not looked up afterwards.**
	# A wave moves 2.5 px per physics frame, so by the time a section
	# that merely waited 1.2 s goes looking for it, it is 150 px from
	# where it was born and its position says nothing about the muzzle.
	# That is §9.0.17's survivor in a new place -- *a value read at the
	# last event looks exactly like a value read at the first, to a test
	# that does not watch* -- and here it let a mutation live: the muzzle
	# un-mirrored spawned the wave 20 px EAST of a west-facing boss and
	# every check still passed, because the wave had flown back past him.
	var born_at := 0.0
	var seen := false
	# **Bounded in PHYSICS FRAMES, not in turns of this loop.** `_advance(1)`
	# waits for one physics frame, but at `--fixed-fps 30` each
	# `process_frame` carries two of them -- so counting iterations ran
	# this window for 2.4 s instead of 1.2 s, and floor four's barrage had
	# been fired and consumed before the check looked: *there is a wave in
	# the ROOM [0]*, at 30 only, on a boss that is fine. §9.0.15's rule and
	# §9.0.21's, arriving in this file for the third time.
	var until := Engine.get_physics_frames() + _frames(1.2)
	while Engine.get_physics_frames() < until:
		player.global_position = Vector2(
			boss.global_position.x + gap, boss.global_position.y)
		await _advance(1)
		if not seen and boss.volleys_fired > 0:
			var fresh := _waves(world)
			if not fresh.is_empty():
				born_at = (fresh[0] as Node2D).global_position.x \
					- boss.global_position.x
				seen = true

	_check("it has fired", boss.volleys_fired > 0,
		"%d" % boss.volleys_fired)
	_check("and the tree says which branch did it",
		boss.bt_status.has("FireVolley"),
		", ".join(PackedStringArray(boss.bt_status.keys())))

	var waves := _waves(world)
	_check("there is a wave in the ROOM", waves.size() > 0,
		"%d" % waves.size())
	# **Parented to the room, not to the boss.** A projectile that is a
	# child of the thing that fired it inherits that thing's transform, so
	# a boss that turns drags its own shot around behind it.
	var under_boss := 0
	for child in boss.get_children():
		if child is EnemyBolt:
			under_boss += 1
	_check("and not one hanging off the boss", under_boss == 0,
		"%d" % under_boss)

	if not waves.is_empty():
		var wave := waves[0] as EnemyBolt
		_check("it is travelling the way the boss is facing",
			wave.direction == boss.facing,
			"wave %d, boss %d" % [wave.direction, boss.facing])
		# **The muzzle is mirrored too, and nothing else would say so.**
		# `volley_muzzle` is an offset in the boss's own facing, and a
		# version that added its raw x would put a westward shot out of
		# the boss's back. The wave would still fly the right way and the
		# direction check above would still pass -- which is §9.0.2's
		# mirrored `Hitbox` exactly, in the one place this run adds that
		# has the same shape.
		_check("and it LEFT from the side the boss is facing",
			seen and is_equal_approx(signf(born_at), float(boss.facing)),
			"born at %+.0f px, boss facing %d" % [born_at, boss.facing])
		var from := wave.global_position.x
		await _advance(_frames(0.2))
		_check("and it is actually moving",
			is_instance_valid(wave)
				and absf(wave.global_position.x - from) > 10.0,
			"%.1f px in 0.2 s" % (absf(wave.global_position.x - from)
				if is_instance_valid(wave) else -1.0))

	# **The cooldown is a WAIT, not a stored number.**
	#
	# The tree is re-entered every 0.100 s, so a `FireVolley` that forgot
	# its own clock would fire ten times a second. §9.0.16's survivor was
	# exactly this -- `_strike` putting the class constant back in place
	# of `strike_cooldown` passed every check that asked what the field
	# HELD -- so this measures the gap between two shots rather than
	# counting them in a window.
	#
	# **A bursting boss makes "between shots" two numbers**, so this one
	# counts a whole commitment and then asks about the gap AFTER it.
	# Asking for the cooldown between every pair of shots would be asking
	# the bishop not to fire three; `test_floors.gd` section K was taught
	# the same sentence for the crozier's chain in the same run.
	var spec := _spec(which)
	var burst: int = maxi(spec.boss_volley_burst, 1)
	var at_shot: Array[int] = []
	var was := boss.volleys_fired
	var was_closing := false
	for f in _frames(spec.boss_volley_cooldown * 3.0):
		player.global_position = Vector2(
			boss.global_position.x + gap, boss.global_position.y)
		# **The fixture's health is pinned the way its position is, and
		# for the same reason.** Two whole barrages is six hits and the
		# player has five: the measurement died halfway through and the
		# boss stopped firing, because `_player_in_sight` answers false
		# for a corpse (§9.0.16 paid for that sentence once already). It
		# is restored every frame rather than once, so it can never reach
		# zero and the DEAD state is never entered. Nothing here asserts
		# damage -- section E is where the wave is allowed to hurt.
		player.health = Player.MAX_HEALTH
		await _advance(1)
		if boss.bt_status.has("MoveToPlayer"):
			was_closing = true
		if boss.volleys_fired > was:
			at_shot.append(Engine.get_physics_frames())
			was = boss.volleys_fired
			if at_shot.size() >= burst + 1:
				break
	var closed_in := was_closing
	var waited := -1.0
	if at_shot.size() >= burst + 1:
		waited = float(at_shot[burst] - at_shot[burst - 1]) \
			/ float(Engine.physics_ticks_per_second)
	_check("it fired a whole commitment of %d to be measured" % burst,
		at_shot.size() == burst + 1, str(at_shot))
	# The decision tick is 0.100 s, so a wait rounds up to the next one.
	_check("IT ACTUALLY WAITS ITS COOLDOWN BETWEEN SHOTS",
		waited >= spec.boss_volley_cooldown
			and waited <= spec.boss_volley_cooldown + 0.13,
		"measured %.3f s against %.2f s" % [waited, spec.boss_volley_cooldown])
	# **And a boss on cooldown WALKS.** `_fire_volley` answers FAILURE
	# while its clock runs, which is what lets the Selector fall through
	# to `MoveToPlayer`; a version that answered RUNNING instead would
	# wait out every cooldown standing perfectly still, and both the
	# shot count and the interval above would be identical.
	_check("AND IT CLOSES IN THE GAPS RATHER THAN STANDING STILL",
		closed_in, "MoveToPlayer ran between two shots" if closed_in
			else "it never left the spot")

	world.queue_free()
	await process_frame


## The `engage` Selector asks `in range` first. A boss that shot you from
## inside its own blade's reach would be a boss with no close quarters at
## all, and the whole balance of a two-verb enemy is that each verb owns a
## distance.
func _section_melee_first() -> void:
	var w := _world(true)
	var world: Node2D = w["world"]
	var boss: Guard = w["boss"]
	var player: Player = w["player"]

	var inside := Vector2(
		boss.global_position.x + boss.strike_px - 4.0, GROUND_Y - 14.0)
	await _pin(player, inside, _frames(2.0))

	# **This failed on the first run and the code moved, not the check.**
	# The Selector asks `in range` first, which is not enough on its own:
	# `_strike` FAILS while its cooldown runs and the volley branch below
	# it then fired point-blank, 2 shots in 2 seconds, from a muzzle 20 px
	# from the player's face. `_player_in_volley_range` carries the lower
	# bound now, so the two verbs own two distances.
	_check("STANDING INSIDE THE BLADE, IT NEVER SHOOTS",
		boss.volleys_fired == 0, "%d" % boss.volleys_fired)
	_check("and no wave was put in the room", _waves(world).is_empty(),
		"%d" % _waves(world).size())
	_check("because the melee branch answered first",
		boss.bt_status.has("Strike"),
		", ".join(PackedStringArray(boss.bt_status.keys())))
	# **And the order is not what makes that true, which is the point.**
	# Melee owns `away <= strike_px` and the volley owns
	# `strike_px < away <= volley_px`: two bands that do not overlap, so
	# no distance can satisfy both and the Selector's child order between
	# them cannot change what happens. Swapping them is an EQUIVALENT
	# mutation and it was run and survived; it is recorded in §9.0.19
	# rather than killed with an assertion about child order, because the
	# disjointness is the real guarantee and reading the tree top to
	# bottom is only how a person checks it.
	_note("the tree reads blade-then-wave; the BANDS are what enforce it")
	world.queue_free()
	await process_frame


func _section_it_hurts() -> void:
	# --- a standing player is in the way -----------------------------
	var w := _world(true)
	var world: Node2D = w["world"]
	var boss: Guard = w["boss"]
	var player: Player = w["player"]
	var stand := Vector2(boss.global_position.x - 110.0, GROUND_Y - 14.0)
	var full: int = player.health
	await _pin(player, stand, _frames(2.4))
	_check("a wave that reaches a standing player costs them health",
		player.health < full, "%d of %d" % [player.health, full])
	world.queue_free()
	await process_frame

	# --- and a player at the top of a jump is not ---------------------
	#
	# **This is the geometry, asserted rather than jumped.** Driving a
	# real jump and hoping it is at its apex on the frame the wave
	# arrives is a test that passes or fails on timing; the claim is
	# about two boxes, so the claim is checked as two boxes. The 39 px
	# is `audit_jump_reach.gd`'s measured apex, §9.0.15.
	var spec := _spec(_first_armed())
	var wave_top: float = spec.boss_volley_muzzle.y - 5.0
	var wave_bottom: float = spec.boss_volley_muzzle.y + 5.0
	var player_bottom := 14.0 - 39.0
	_check("AT THE TOP OF A JUMP THE WAVE PASSES UNDERNEATH",
		player_bottom < wave_top,
		"player's feet %.0f, wave spans %.0f..%.0f"
			% [player_bottom, wave_top, wave_bottom])
	_note("39 px is audit_jump_reach.gd's measured apex, not the arithmetic one")

	# --- and a rolling player is in no area's overlap list -------------
	#
	# **The first version of this rolled on a loop and proved nothing.**
	# A roll is 0.300 s with 0.200 s of i-frames and a 0.250 s cooldown,
	# so rolling as fast as the player can is invulnerable about a third
	# of the time -- the fixture ended on exactly the health the STANDING
	# one did, and the check passed anyway because its bound was loose.
	#
	# So the wave is placed by hand, twice, in the same spot relative to
	# the same fixture: once while it is rolling and once while it is
	# not. That is the claim -- *this* body, *this* wave, one difference
	# -- and the second half is the control that makes the first half
	# mean something.
	for rolling in [false, true]:
		var w3 := _world(false)
		var world3: Node2D = w3["world"]
		var player3: Player = w3["player"]
		var here := player3.global_position
		await _advance(4)

		if rolling:
			_key(KEY_K, true)
			_key(KEY_K, false)
			# Wait for the window to actually open rather than assuming
			# it has: `IFRAME_FROM` is 0.050 s, not 0.
			var guard_frames := _frames(0.3)
			while not player3.invulnerable and guard_frames > 0:
				player3.global_position = here
				await _advance(1)
				guard_frames -= 1
			_check("the fixture is inside its i-frames", player3.invulnerable)

		# Already overlapping, so the whole crossing happens inside the
		# window: 6 px to the far edge of a 10 px body plus the wave's own
		# 7 px half-length is 0.12 s at 150 px/s, against 0.200 s of
		# i-frames. Spawning it clear and letting it fly in would start
		# the crossing before the window opened.
		var spec2 := _spec(_first_armed())
		var wave: EnemyBolt = load(WAVE).instantiate()
		wave.speed = spec2.boss_volley_speed
		wave.life_s = spec2.boss_volley_life_s
		wave.damage = spec2.boss_volley_damage
		wave.direction = 1
		world3.add_child(wave)
		wave.global_position = here - Vector2(6.0, 0.0)

		var before3: int = player3.health
		for f in _frames(0.15):
			player3.global_position = here
			await _advance(1)
		var lost := before3 - player3.health
		if rolling:
			_check("A ROLLING PLAYER TAKES NOTHING FROM IT", lost == 0,
				"lost %d" % lost)
			_check("and the wave flies on, because it met no body",
				is_instance_valid(wave), "freed")
		else:
			_check("the same wave on the same spot DOES hit a standing one",
				lost > 0, "lost %d" % lost)
		world3.queue_free()
		await process_frame
	_note("i-frames are collision_layer 0, so `enemy_bolt.gd` never learns the roll exists")


func _key(key: Key, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	ev.pressed = down
	Input.parse_input_event(ev)


## It masks World, so a ledge is cover. That is `magic_bolt.gd`'s own
## bargain seen from the other side: a projectile that passed through
## stone would be strictly better than the blade beside it.
func _section_stopped() -> void:
	var world := Node2D.new()
	var wall := StaticBody2D.new()
	wall.collision_layer = 1
	wall.collision_mask = 0
	wall.position = Vector2(600, GROUND_Y - 14.0)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(24, 48)
	shape.shape = rect
	wall.add_child(shape)
	world.add_child(wall)
	root.add_child(world)

	var spec := _spec(_first_armed())
	var wave: EnemyBolt = load(WAVE).instantiate()
	wave.speed = spec.boss_volley_speed
	wave.life_s = spec.boss_volley_life_s
	wave.direction = 1
	world.add_child(wave)
	wave.global_position = Vector2(500, GROUND_Y - 14.0)

	# **`ended` is captured on the way out, not polled.**
	#
	# "It is gone" is three different events -- hit, stopped, spent -- and
	# a check that only knows the node vanished passes on a wave that
	# simply ran out of life. Polling it each frame does not work either:
	# `_on_body_entered` writes `ended` and queue-frees in the same
	# physics step, so the next line a test runs is already looking at a
	# freed object. **A `tree_exiting` callback is the only place the
	# answer still exists** -- `test_boss_room.gd` section C reads `fell`
	# the same way, for the same reason.
	var out := {"why": "", "px": 0.0}
	wave.tree_exiting.connect(func() -> void:
		out["why"] = wave.ended
		out["px"] = wave.travelled)
	for f in _frames(1.0):
		await _advance(1)
		if not is_instance_valid(wave):
			break
	var why: String = out["why"]
	var flew: float = out["px"]
	_check("A LEDGE STOPS IT", why == "stopped",
		"it ended '%s' after %.0f px" % [why, flew])
	_check("and well before its life was up",
		flew < spec.boss_volley_speed * spec.boss_volley_life_s * 0.9,
		"%.0f px of a possible %.0f"
			% [flew, spec.boss_volley_speed * spec.boss_volley_life_s])
	_note("`_on_body_entered` only calls take_damage on a body that has one")
	world.queue_free()
	await process_frame


## **Three floors out of four reach this branch and fail it**, and the
## cost of being wrong here is not a bug on floor two -- it is a bug on
## the three floors nobody changed.
func _section_unarmed() -> void:
	var w := _world(false)
	var world: Node2D = w["world"]
	var boss: Guard = w["boss"]
	var player: Player = w["player"]

	_check("a boss with no scene is not armed", not boss.has_volley())
	# Both halves of `has_volley()`, because a floor can go wrong either
	# way round: run 14 shipped `guard_sight_px` filled in and unread,
	# and a `boss_volley_px` left at 0 beside a scene that loads is the
	# same mistake with the fields swapped. A boss that fired a wave
	# zero pixels wide is worse than one that fires none.
	boss.volley_scene = load(WAVE)
	_check("NOR IS ONE THAT HAS A WAVE BUT NO RANGE TO USE IT AT",
		not boss.has_volley(),
		"scene %s, px %.0f" % [str(boss.volley_scene), boss.volley_px])
	boss.volley_scene = null
	var stand := Vector2(boss.global_position.x - 60.0, GROUND_Y - 14.0)
	await _pin(player, stand, _frames(2.0))
	_check("IT NEVER FIRES", boss.volleys_fired == 0, "%d" % boss.volleys_fired)
	_check("and puts nothing in the room", _waves(world).is_empty(),
		"%d" % _waves(world).size())
	# The branch is still THERE -- one tree, §1 -- and it is the condition
	# that answers no, which is what "the tree did not change shape" means.
	_check("the branch is still in the tree and the condition is what says no",
		boss.bt_status.has("PlayerInVolleyRange"),
		", ".join(PackedStringArray(boss.bt_status.keys())))
	_check("so the guard closes instead",
		boss.bt_status.has("MoveToPlayer"),
		", ".join(PackedStringArray(boss.bt_status.keys())))
	world.queue_free()
	await process_frame


## Three shots leave the crozier, spaced, and a jump clears all three.
##
## **The A/B is one difference and it is the jump.** §9.0.19 recorded
## what a loose bound on a fixture that is merely rolling badly is worth;
## the same applies to a fixture that is merely jumping at the wrong
## moment, so both arms stand in the same place, the barrage is the same
## barrage, and the only thing that differs is whether the key is tapped.
##
## **When to tap is computed, not guessed.** The feet are above the
## bolt's top edge for `_airtime_above()` seconds, the barrage takes
## `span + crossing` to pass, and the jump is started when the leading
## bolt is far enough away that the barrage arrives in the middle of that
## window. A test that tapped jump on the frame the first bolt appeared
## would be measuring the distance the fixture happens to be standing at.
func _section_barrage(which: int) -> void:
	var spec := _spec(which)
	var burst := spec.boss_volley_burst
	var box := _shot_box(spec)
	var top := Guard.BODY_H * 0.5 - spec.boss_volley_muzzle.y + box.y * 0.5
	var span: float = float(burst - 1) * spec.boss_volley_spacing
	var crossing: float = (10.0 + box.x) / spec.boss_volley_speed

	# ---- three leave the muzzle, spaced ---------------------------------
	var w := _world(true, 700.0, which)
	var world: Node = w["world"]
	var boss: Guard = w["boss"]
	var player: Player = w["player"]
	await _advance(4)

	# **Count for one commitment's worth of time and no longer.** Bounded
	# at the first shot plus the span plus a margin that is still well
	# inside `volley_cooldown`, so a fourth entry here is a fourth SHOT
	# and never the next barrage.
	var born: Array[int] = []
	var seen := boss.volleys_fired
	var start := Engine.get_physics_frames()
	var deadline := start + _frames(spec.boss_volley_cooldown + 1.0)
	while Engine.get_physics_frames() < deadline:
		await _hold_gap(player, boss, -120.0, 1)
		if boss.volleys_fired > seen:
			seen = boss.volleys_fired
			born.append(int(Engine.get_physics_frames() - start))
			if born.size() == 1:
				deadline = Engine.get_physics_frames() + _frames(span + 0.4)
	_check("floor %d's boss fired %d shots, not one and not four"
		% [which + 1, burst], born.size() == burst, str(born))
	if born.size() == burst:
		for k in burst - 1:
			var apart := float(born[k + 1] - born[k]) \
				/ float(Engine.physics_ticks_per_second)
			_check("shot %d follows shot %d after %.2f s"
				% [k + 2, k + 1, spec.boss_volley_spacing],
				apart >= spec.boss_volley_spacing
					and apart <= spec.boss_volley_spacing + SAMPLE_SLACK,
				"measured %.3f s" % apart)
	_note("the burst is finished by the CLOCK, so its spacing does not round")
	_note("up to the 0.100 s decision tick the way the cooldown does")
	await _close_world(world)

	# ---- and what it costs a player who stands there, or jumps ---------
	var took: Array[int] = []
	for jumping in [false, true]:
		var w2 := _world(true, 700.0, which)
		var world2: Node = w2["world"]
		var boss2: Guard = w2["boss"]
		var player2: Player = w2["player"]
		await _advance(4)
		# Settle the fixture where it will stand for the barrage, out of
		# the blade's band and inside the bolt's.
		await _hold_gap(player2, boss2, -120.0, 4)
		var before := player2.health
		var jumped := false
		var fired := false
		# **One barrage, and the window closes well before the next.**
		# The first version ran for longer than `volley_cooldown` and
		# counted five hits out of three, which is two barrages and a
		# check that could never have been right. The window reopens on
		# the first shot and lasts the span, the flight and a margin --
		# all of it inside the cooldown, asserted above.
		var flight: float = 120.0 / spec.boss_volley_speed
		var done := Engine.get_physics_frames() \
			+ _frames(spec.boss_volley_cooldown + 1.0)
		while Engine.get_physics_frames() < done:
			if not jumped:
				# Hold until the jump; after it, let go, because a pinned
				# fixture is a fixture that cannot leave the ground.
				player2.global_position = Vector2(
					boss2.global_position.x - 120.0, boss2.global_position.y)
			var shots := _waves(world2)
			if not shots.is_empty():
				if not fired:
					fired = true
					done = Engine.get_physics_frames() \
						+ _frames(span + flight + 0.5)
				var lead: Node2D = shots[0]
				for one in shots:
					if absf((one as Node2D).global_position.x
							- player2.global_position.x) \
						< absf(lead.global_position.x
							- player2.global_position.x):
						lead = one as Node2D
				var away: float = absf(
					lead.global_position.x - player2.global_position.x)
				# Aim the arrival at the middle of the window the feet are
				# above the bolt, which leaves the same slack on each side.
				var lead_in: float = 0.5 * (_airtime_above(top) - span - crossing) \
					+ 0.5 * (span + crossing)
				if jumping and not jumped and away <= spec.boss_volley_speed * lead_in:
					jumped = true
					await _tap(KEY_SPACE)
					continue
			await _advance(1)
		_check("%s: the barrage was fired at it"
			% ("jumping" if jumping else "standing"), fired)
		if jumping:
			_check("and the fixture left the ground", jumped,
				"tapped %s" % str(jumped))
		took.append(before - player2.health)
		await _close_world(world2)

	_check("STANDING THERE COSTS EVERY SHOT OF THE BARRAGE",
		took[0] == burst * spec.boss_volley_damage,
		"%d of %d" % [took[0], burst * spec.boss_volley_damage])
	_check("AND ONE JUMP CLEARS ALL %d OF THEM" % burst,
		took[1] == 0, "standing %d, jumping %d" % [took[0], took[1]])
	_note("one jump, three shots -- the roll answers one and the jump the set")


## `_world` returns a loose `Node2D` under `root`; this takes it away.
func _close_world(world: Node) -> void:
	world.queue_free()
	await _advance(2)
