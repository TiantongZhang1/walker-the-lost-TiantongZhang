extends SceneTree
## Assignment 10 — floor four's boss swings the crozier twice.
##
##   ./scripts/run-test.sh test_chain.gd 60      (also 30 and 144)
##
## **What the author asked for:** *boss是堕落主教，近身会用权杖二连挥击，
## 远程会发射三连弹幕* — the boss is a fallen bishop who swings his crozier
## twice in melee and fires a three-shot barrage at range. This file is
## the first clause; `test_volley.gd` section J is the second.
##
## **A chain and a burst are one idea with two verbs**, and the idea is
## *a commitment of N beats spaced S apart, continued by the CLOCK and
## not by the tree*. That is the whole design decision and everything
## below is a consequence of it. The player's own swing has had the same
## rule since A7 — `is_locked()` refuses to cancel, restart or turn one —
## and a combo the player could cancel by stepping back would be a combo
## with one correct answer on every floor.
##
## **The bound the second blow is answered by is DISTANCE, not time.**
##
##   `Player.ROLL_SPEED` 168 × `guard_strike_gap` 0.20 = 33.6 px
##   against `guard_strike_px` 28
##
## One roll carries the player further than the bishop can reach before
## the second blow opens. The i-frames do not: they are 0.200 s wide and
## a two-blow chain is longer than that however it is spaced, which
## section A asserts as the other half of the same sentence. §9.0.21
## found the same thing about the fire pillar from the other end — the
## roll is a displacement first and a window second.
##
## **The test contract is kept.** This reads `guard.swings_opened`,
## `guard.bt_status`, `Attack.monitoring`, `guard.strike_chain` /
## `strike_gap` / `strike_cooldown`, `player.health` and
## `player.is_rolling()`. No decision function is called; the fixture is
## pinned or driven through `Input` and the real loop does the rest,
## which is `CHANGE-BRIEF.md` §2's rule.

const GUARD := "res://features/enemy/guard.tscn"
const PLAYER := "res://features/player/player.tscn"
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
## watcher sees every other one. Three frames of slack, so the bound is
## about the guard's clock and not about the suite's sampling rate.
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


## Seconds at whatever rate the run is pinned to. §9.0.15's rule:
## `--fixed-fps` is the RENDER rate and `physics_ticks_per_second` stays
## 60 whatever it says.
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


## The floors whose boss commits to more than one blow, asked of the
## specs rather than typed. §9.0.21 paid for this sentence twice in one
## week: a list of floor numbers in a test goes stale the next time
## somebody arms a floor.
func _chaining() -> Array[int]:
	var out: Array[int] = []
	for i in 4:
		if _spec(i).guard_strike_chain > 1:
			out.append(i)
	return out


func _first_chaining() -> int:
	var all := _chaining()
	return all[0] if not all.is_empty() else 3


## The gap a chain actually holds, which is not always the gap a floor
## typed: `_open_strike_window` takes `maxf(strike_gap, STRIKE_ACTIVE)`,
## because a gap shorter than the window would reopen a box that had
## never closed. One `maxf`, two readers, and this is the second.
func _held_gap(spec: FloorSpec) -> float:
	return maxf(spec.guard_strike_gap, Guard.STRIKE_ACTIVE)


## A world with nothing in it but a floor, a boss and a fixture — so that
## what swings is the tree and not the room.
func _world(chain: bool, which := -1, boss_x := 700.0) -> Dictionary:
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

	var spec := _spec(which if which >= 0 else _first_chaining())
	var boss: Guard = load(GUARD).instantiate()
	boss.name = "Boss"
	boss.position = Vector2(boss_x, GROUND_Y - 14.0)
	boss.post_west = boss_x - 20.0
	boss.post_east = boss_x + 20.0
	boss.sight_px = spec.guard_sight_px
	boss.strike_px = spec.guard_strike_px
	boss.strike_cooldown = spec.guard_strike_cooldown
	boss.max_health = 99
	if chain:
		boss.strike_chain = spec.guard_strike_chain
		boss.strike_gap = spec.guard_strike_gap
	world.add_child(boss)

	var player: Player = load(PLAYER).instantiate()
	player.position = Vector2(boss_x + 22.0, GROUND_Y - 14.0)
	world.add_child(player)

	root.add_child(world)
	return {"world": world, "boss": boss, "player": player}


## Hold the fixture a fixed distance from the boss, in BOTH axes.
##
## `test_floors.gd` section K paid for the other version: a fixture
## pinned to the spot the boss was standing on when the measurement began
## is a fixture the boss walks away from and, worse, one that is left
## hanging in the air once the boss finishes falling.
func _hold(player: Node2D, boss: Node2D, dx: float, frames: int) -> void:
	for f in frames:
		player.global_position = Vector2(
			boss.global_position.x + dx, boss.global_position.y)
		await _advance(1)


## Every physics frame on which the strike window OPENS, up to `want`.
## The fixture is held in reach for the whole walk unless `hold` says
## otherwise, which is how section D lets the player leave.
func _windows(boss: Guard, player: Node2D, want: int, seconds: float,
		dx := 0.0, hold := true) -> Array[int]:
	var attack := boss.get_node(^"Attack") as Area2D
	var out: Array[int] = []
	var was := attack.monitoring
	var start := Engine.get_physics_frames()
	var bound := _frames(seconds)
	while Engine.get_physics_frames() - start < bound:
		if hold:
			player.global_position = Vector2(
				boss.global_position.x + dx, boss.global_position.y)
		await _advance(1)
		if attack.monitoring and not was:
			out.append(int(Engine.get_physics_frames() - start))
			if out.size() >= want:
				break
		was = attack.monitoring
	return out


func _close(world: Node) -> void:
	world.queue_free()
	await _advance(2)


func _init() -> void:
	await process_frame

	print("=== A · the double swing, and the two bounds it owes ===")
	_section_spec()
	print("\n=== B · the NODE holds it, and a re-dress takes it away ===")
	await _section_node()
	print("\n=== C · two blows per commitment, then the cooldown ===")
	await _section_rhythm()
	print("\n=== D · a chain is committed: walking out does not stop it ===")
	await _section_committed()
	print("\n=== E · but being HIT does ===")
	await _section_stagger()
	print("\n=== F · and a roll costs the second blow, not the first ===")
	await _section_roll()
	print("\n=== G · a boss that does not chain opens one window ===")
	await _section_single()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


# ------------------------------------------------------------------ A
func _section_spec() -> void:
	var chaining := _chaining()
	_check("SOME FLOOR'S BOSS SWINGS MORE THAN ONCE", not chaining.is_empty(),
		str(chaining))
	_check("AND THE FIRST BOSS IN THE GAME IS NOT ONE OF THEM",
		not chaining.has(0),
		"floor one is %d blow(s)" % _spec(0).guard_strike_chain)
	_note("a combo is the last floor's idea; floor one teaches the verb")

	for i in 4:
		var spec := _spec(i)
		_check("floor %d names a whole number of blows" % (i + 1),
			spec.guard_strike_chain >= 1,
			"chain %d" % spec.guard_strike_chain)
		if spec.guard_strike_chain <= 1:
			_check("and floor %d names no gap to space them by" % (i + 1),
				is_zero_approx(spec.guard_strike_gap),
				"gap %.2f" % spec.guard_strike_gap)

	for i in chaining:
		var spec := _spec(i)
		var gap := _held_gap(spec)

		# A gap shorter than the window reopens a box that never closed,
		# and `swings_opened` would count a blow the player never saw.
		_check("FLOOR %d'S GAP OUTLASTS THE WINDOW IT SEPARATES" % (i + 1),
			spec.guard_strike_gap > Guard.STRIKE_ACTIVE,
			"gap %.2f vs STRIKE_ACTIVE %.2f"
				% [spec.guard_strike_gap, Guard.STRIKE_ACTIVE])

		# Bound one. The answer to the second blow is the ROLL, and it is
		# the roll measured as a distance.
		var carried := Player.ROLL_SPEED * gap
		_check("AND ONE ROLL CARRIES THE PLAYER OUT OF FLOOR %d'S REACH"
			% (i + 1),
			carried > spec.guard_strike_px,
			"%.1f px of roll against %.0f px of crozier"
				% [carried, spec.guard_strike_px])

		# Bound two, and it is the same sentence from the other side: the
		# i-frames alone are not enough, so the player has to MOVE.
		var commitment := float(spec.guard_strike_chain - 1) * gap \
			+ Guard.STRIKE_ACTIVE
		var iframes := Player.IFRAME_TO - Player.IFRAME_FROM
		_check("and floor %d's chain outlasts the i-frames on their own"
			% (i + 1),
			commitment > iframes,
			"%.3f s of chain against %.3f s of i-frames"
				% [commitment, iframes])

		# And the commitment has to fit inside the wait, or `strike_cooldown`
		# stops meaning the gap between flurries.
		_check("and floor %d's whole chain is shorter than its cooldown"
			% (i + 1),
			commitment < spec.guard_strike_cooldown,
			"%.3f s of chain, %.2f s of wait"
				% [commitment, spec.guard_strike_cooldown])
	_note("the cooldown starts on the LAST blow, so it means the same thing on both")


# ------------------------------------------------------------------ B
func _section_node() -> void:
	var room: Node = load(MAIN).instantiate()
	root.add_child(room)
	await _advance(2)
	var build: FloorBuild = room.get_node(^"FloorBuild")
	var boss: Guard = room.get_node(^"Guard")

	# **Assert what the NODE holds, never what the `.tres` says.**
	# §9.0.16's `guard_sight_px` shipped for a whole run with no reader
	# and 82 checks had nothing to say about it.
	for i in 4:
		var spec := _spec(i)
		build.apply(spec)
		await _advance(2)
		_check("floor %d's boss took the spec's chain and gap" % (i + 1),
			boss.strike_chain == spec.guard_strike_chain
				and is_equal_approx(boss.strike_gap, spec.guard_strike_gap),
			"chain %d gap %.2f" % [boss.strike_chain, boss.strike_gap])

	# The re-dress, which is the one a builder gets wrong: a player who
	# dies on floor four and retries floor one is the same node dressed
	# twice. Asking `strike_chain` rather than "does it chain" is
	# §9.0.21's P8 — the builder that kept the scene and zeroed the range
	# survived every check that asked for the verdict.
	for i in 4:
		if _chaining().has(i):
			continue
		build.apply(_spec(i))
		await _advance(2)
		_check("floor %d's boss swings once after a chaining one was built"
			% (i + 1),
			boss.strike_chain == 1 and is_zero_approx(boss.strike_gap),
			"chain %d gap %.2f" % [boss.strike_chain, boss.strike_gap])

	# And no small monster chains, on any floor.
	for i in 4:
		build.apply(_spec(i))
		await _advance(2)
		var crowd := room.get_node_or_null(^"Minions")
		var chainers := 0
		var crowd_size := 0
		if crowd != null:
			for one in crowd.get_children():
				if one is Guard:
					crowd_size += 1
					if (one as Guard).strike_chain > 1:
						chainers += 1
		_check("floor %d's small monsters swing once" % (i + 1),
			crowd_size > 0 and chainers == 0,
			"%d of %d" % [chainers, crowd_size])
	_note("the combo is the boss's alone, asked floor by floor")

	# **And the builder is asked to TAKE a chain away, not merely never
	# to give one.** The six lines in `_dress_a_minion` that write
	# `strike_chain = 1` and the rest survived a mutation that deleted
	# them, because nothing in this game dresses one node as a boss and
	# then as a minion, so they had never once run on a node that needed
	# them. A defence with no caller is a defence that rots: this hands
	# the builder a minion that IS chaining and asks for it back clean.
	build.apply(_spec(_first_chaining()))
	await _advance(2)
	var crowd2 := room.get_node_or_null(^"Minions")
	var dirtied := 0
	if crowd2 != null:
		for one in crowd2.get_children():
			if one is Guard:
				var small := one as Guard
				small.strike_chain = 3
				small.strike_gap = 0.5
				small.volley_burst = 5
				small.volley_spacing = 0.4
				small.pillar_scene = _spec(2).boss_pillar_scene
				small.pillar_px = 999.0
				dirtied += 1
	_check("a minion was handed a chain, a burst and a pillar to lose",
		dirtied > 0, "%d" % dirtied)
	build.apply(_spec(_first_chaining()))
	await _advance(2)
	var still := 0
	var crowd3 := room.get_node_or_null(^"Minions")
	if crowd3 != null:
		for one in crowd3.get_children():
			if one is Guard:
				var small := one as Guard
				if small.strike_chain != 1 or not is_zero_approx(small.strike_gap) \
					or small.volley_burst != 1 \
					or not is_zero_approx(small.volley_spacing) \
					or small.has_pillar():
					still += 1
	_check("AND THE RE-DRESS TOOK ALL THREE OF THEM BACK OFF IT",
		still == 0, "%d minion(s) kept something" % still)

	room.queue_free()
	await _advance(2)


# ------------------------------------------------------------------ C
func _section_rhythm() -> void:
	var which := _first_chaining()
	var spec := _spec(which)
	var chain := spec.guard_strike_chain
	var gap := _held_gap(spec)
	var w := _world(true, which)
	var boss: Guard = w["boss"]
	var player: Node2D = w["player"]
	await _advance(4)

	var frames := await _windows(boss, player, chain + 1,
		4.0 * spec.guard_strike_cooldown, spec.guard_strike_px - 4.0)
	_check("floor %d's boss opened %d windows" % [which + 1, chain + 1],
		frames.size() == chain + 1, str(frames))
	if frames.size() == chain + 1:
		for k in chain - 1:
			var inside := float(frames[k + 1] - frames[k]) \
				/ float(Engine.physics_ticks_per_second)
			_check("blow %d follows blow %d after %.2f s" % [k + 2, k + 1, gap],
				inside >= gap and inside <= gap + SAMPLE_SLACK,
				"measured %.3f s" % inside)
		var waited := float(frames[chain] - frames[chain - 1]) \
			/ float(Engine.physics_ticks_per_second)
		_check("AND THE NEXT COMMITMENT WAITS THE WHOLE %.2f s COOLDOWN"
			% spec.guard_strike_cooldown,
			waited >= spec.guard_strike_cooldown
				and waited <= spec.guard_strike_cooldown + 0.13,
			"measured %.3f s" % waited)
	_note("the wait rounds up to the 0.100 s decision tick; the gap does not,")
	_note("because the chain is finished by the clock and not by the tree")

	_check("and the counter counts WINDOWS and not commitments",
		boss.swings_opened == frames.size(),
		"%d opened, %d counted" % [frames.size(), boss.swings_opened])
	await _close(w["world"])


# ------------------------------------------------------------------ D
func _section_committed() -> void:
	var which := _first_chaining()
	var spec := _spec(which)
	var w := _world(true, which)
	var boss: Guard = w["boss"]
	var player: Node2D = w["player"]
	await _advance(4)

	# Hold the fixture until the first blow opens, then take it away
	# entirely. `MoveToPlayer` cannot save the boss here: the fixture is
	# parked 600 px off, which is past floor four's 220 px of sight.
	var first := await _windows(boss, player, 1, 2.0, spec.guard_strike_px - 4.0)
	_check("the first blow opened", first.size() == 1, str(first))
	var ran_at := boss.swings_opened
	player.global_position = Vector2(
		boss.global_position.x + 600.0, boss.global_position.y)
	var rest := await _windows(boss, player, 1,
		_held_gap(spec) + 0.2, 0.0, false)
	_check("AND THE SECOND ONE OPENS WITH NOBODY LEFT TO HIT",
		rest.size() == 1 and boss.swings_opened == ran_at + 1,
		"%d window(s), counter %d -> %d"
			% [rest.size(), ran_at, boss.swings_opened])
	_check("and the boss is out of sight of the fixture it is swinging at",
		absf(player.global_position.x - boss.global_position.x)
			> spec.guard_sight_px,
		"%.0f px away, sight %.0f"
			% [absf(player.global_position.x - boss.global_position.x),
				spec.guard_sight_px])
	_note("a combo you can cancel by stepping back is a combo with one answer")
	await _close(w["world"])

	# **And it is committed in FACING too, which nobody decided.** It
	# falls out of where `facing` is written: `_player_in_strike_range`
	# turns the boss only on the frames it is CLOSING, and a player
	# already inside the blade answers SUCCESS before that line. So a
	# player who crosses to the other side between blows is swung at
	# through empty air. That is the player's own A7 rule -- *neither a
	# swing nor a roll can be cancelled, restarted or TURNED* -- arriving
	# at the other side of the fight by accident, and it is asserted here
	# rather than left to be found in a demo.
	var w2 := _world(true, which)
	var boss2: Guard = w2["boss"]
	var player2: Node2D = w2["player"]
	await _advance(4)
	var opened := await _windows(boss2, player2, 1, 2.0,
		spec.guard_strike_px - 4.0)
	_check("the first blow opened, facing east", opened.size() == 1
		and boss2.facing == 1, "%s, facing %d" % [str(opened), boss2.facing])
	var was_facing := boss2.facing
	var behind := await _windows(boss2, player2, 1, _held_gap(spec) + 0.2,
		-(spec.guard_strike_px - 4.0))
	_check("THE SECOND BLOW DOES NOT TURN TO FOLLOW THE PLAYER",
		behind.size() == 1 and boss2.facing == was_facing,
		"%d window(s), facing %d -> %d"
			% [behind.size(), was_facing, boss2.facing])
	await _close(w2["world"])


# ------------------------------------------------------------------ E
func _section_stagger() -> void:
	var which := _first_chaining()
	var spec := _spec(which)
	var w := _world(true, which)
	var boss: Guard = w["boss"]
	var player: Node2D = w["player"]
	await _advance(4)

	var first := await _windows(boss, player, 1, 2.0, spec.guard_strike_px - 4.0)
	_check("the first blow opened", first.size() == 1, str(first))
	var ran_at := boss.swings_opened
	# `take_damage` is the public method `player.gd`'s hitbox calls, and
	# it is the same call section E of `test_boss_room.gd` makes.
	boss.take_damage(1)
	var rest := await _windows(boss, player, 1,
		_held_gap(spec) + 0.2, spec.guard_strike_px - 4.0)
	_check("BEING HIT BETWEEN BLOWS BREAKS THE CHAIN",
		rest.is_empty() and boss.swings_opened == ran_at,
		"%d window(s), counter %d -> %d"
			% [rest.size(), ran_at, boss.swings_opened])
	_note("the reward for trading with it; a combo that finishes through a")
	_note("stagger would make the player's own swing worth nothing here")
	await _close(w["world"])


# ------------------------------------------------------------------ F
func _section_roll() -> void:
	var which := _first_chaining()
	var spec := _spec(which)

	# **One difference between the two arms, and it is the roll.** Both
	# stop being held on the frame the first blow opens; §9.0.19 recorded
	# what a loose bound on a fixture that is merely rolling badly is
	# worth, so neither arm is allowed to differ in anything else.
	var took: Array[int] = []
	for rolling in [false, true]:
		var w := _world(true, which)
		var boss: Guard = w["boss"]
		var player: Player = w["player"]
		await _advance(4)
		# **Read the health BEFORE the first window, not after it.** This
		# arm counted 2 and wanted 1, because an `Area2D` publishes its
		# overlap list at the END of the physics step (§9.0.8) -- so the
		# blow the loop had just seen OPEN had not landed yet when the
		# counter was read. §9.0.17's survivor in a third place: a number
		# read one frame early is a different number.
		var before := player.health
		var first := await _windows(boss, player, 1, 2.0,
			spec.guard_strike_px - 4.0)
		_check("%s: the first blow opened" % ("rolling" if rolling else "standing"),
			first.size() == 1, str(first))
		if rolling:
			await _tap(KEY_K)
			_check("and the player is actually rolling", player.is_rolling(),
				"rolling %s" % str(player.is_rolling()))
		await _advance(_frames(_held_gap(spec) + 0.3))
		took.append(before - player.health)
		await _close(w["world"])

	_check("STANDING THERE COSTS EVERY BLOW OF THE CHAIN",
		took[0] == spec.guard_strike_chain,
		"%d hit(s) of %d" % [took[0], spec.guard_strike_chain])
	_check("AND ROLLING COSTS ONE OF THEM AND NOT TWO",
		took[1] == 1, "standing %d, rolling %d" % [took[0], took[1]])
	_note("the first blow has already landed when the roll starts: IFRAME_FROM")
	_note("is 0.050 s in, so the roll answers the SECOND blow and buys nothing back")


# ------------------------------------------------------------------ G
func _section_single() -> void:
	var which := -1
	for i in 4:
		if not _chaining().has(i):
			which = i
			break
	_check("THERE IS STILL A BOSS IN THIS GAME THAT SWINGS ONCE", which >= 0,
		"floor %d" % (which + 1))
	if which < 0:
		return
	var spec := _spec(which)
	var w := _world(true, which)
	var boss: Guard = w["boss"]
	var player: Node2D = w["player"]
	await _advance(4)

	var frames := await _windows(boss, player, 3,
		1.5 * spec.guard_strike_cooldown, spec.guard_strike_px - 4.0)
	_check("floor %d's boss opened two windows, not three" % (which + 1),
		frames.size() == 2, str(frames))
	if frames.size() == 2:
		var waited := float(frames[1] - frames[0]) \
			/ float(Engine.physics_ticks_per_second)
		_check("and the whole cooldown stands between them",
			waited >= spec.guard_strike_cooldown
				and waited <= spec.guard_strike_cooldown + 0.13,
			"measured %.3f s" % waited)
	_note("`strike_chain` 1 is every boss before floor four, unchanged")
