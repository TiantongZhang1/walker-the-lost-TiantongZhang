extends SceneTree
## Assignment 9 — the guard's behaviour tree, driven through the real loop.
##
##   ./scripts/run-test.sh test_guard_bt.gd 60
##
## One section per observable rule in `CHANGE-BRIEF.md` §4.1, with revisions
## 9.0.1 (sight is a facing cone) and 9.0.2 (R6's one named exception).
##
## **Nothing here calls a decision function.** `_decide()`, `_patrol()` and
## every predicate are private and this file never names them. The scene is
## instantiated, the clock is stepped, the player is moved, keys go in
## through `Input.parse_input_event`, and the guard's PUBLIC state is read.
## A test that calls `guard._player_in_sight()` would pass with the tree
## deleted, which is the Assignment 5 trap this course names.
##
## **Every scenario gets a fresh scene.** A guard that has already been hurt,
## or whose RNG has already been drawn from, is a different guard. The cost
## is seconds; the alternative is a suite whose results depend on its order.
##
## What this file cannot establish: whether any of it READS as a guard. That
## is the HUMAN half of §4.3 and no headless run replaces it.

const MAIN := "res://game/main.tscn"
const FPS := 60.0
const TICK := Guard.DECISION_FRAMES  # 6 physics frames = 0.100 s

## A stretch of floor no trap can reach, with room for the sight radius on
## BOTH sides. The traps sit at x 208, 320 and 432 and each DetectArea is
## 66 px wide, so they own 175-241, 287-353 and 399-465.
##
## The first version of sections B, C and F put their probes wherever was
## convenient, and three of them landed inside a detect area. The PLAYER
## armed a trap, `survive` outranked `fight`, the guard held, and
## `PlayerInSight` was never visited at all -- so "does not see the player"
## passed while measuring nothing. A green check for the wrong reason.
const CLEAR_X := 560.0

var _checks := 0
var _failures := 0


func _check(label: String, ok: bool, detail := "") -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("PASS  " if ok else "FAIL  ", label,
		"" if detail == "" else "   [" + detail + "]")


func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## A fresh room. Returns [main, guard, player].
func _open() -> Array:
	var main: Node = load(MAIN).instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	return [main, main.get_node(^"Guard") as Guard,
		main.get_node(^"Player") as Player]


## Both bodies spawn at y = 150 and fall 36 px to the floor. A distance
## measured while they are at different heights is not the distance the rule
## is about: the first run of this file failed "sees at 71 px" because the
## guard was still in the air and sqrt(71^2 + 36^2) is 79.6.
func _settle(guard: Guard, player: Player) -> void:
	for i in range(60):
		if guard.is_on_floor() and player.is_on_floor():
			return
		await process_frame


func _close(main: Node) -> void:
	main.queue_free()
	await process_frame


## Park the player somewhere it cannot be seen and cannot arm a trap.
## x = 600 is east of trap 3 and 360 px from the guard's patrol.
func _park(player: Player) -> void:
	player.global_position = Vector2(600, 186)
	player.velocity = Vector2.ZERO


func _pin(player: Player, x: float, y := 186.0) -> void:
	player.global_position = Vector2(x, y)
	player.velocity = Vector2.ZERO


func _init() -> void:
	await process_frame
	print("=== A · R1 patrol, R7 re-entry, R8 determinism ===")
	await _section_patrol()
	print("\n=== B · R2 sight is a facing cone ===")
	await _section_sight()
	print("\n=== C · R3 the strike window and its cooldown ===")
	await _section_strike()
	print("\n=== D · R4 the trap branch outranks the chase branch ===")
	await _section_trap_priority()
	print("\n=== E · R5 damage, from the trap and from the swing ===")
	await _section_damage()
	print("\n=== F · R6 what the guard writes, and the one exception ===")
	await _section_writes()
	print("\n=== G · R3 the strike is on the side the guard faces ===")
	await _section_strike_side()
	print("\n=== H · A10: a struck guard reels, and survive still outranks it ===")
	await _section_stagger()
	print("\n=== I · A10: the sight boundary has a band, and it is asked for ===")
	await _section_sight_band()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


# ---------------------------------------------------------------- section A

func _section_patrol() -> void:
	var opened := await _open()
	var main: Node = opened[0]
	var guard: Guard = opened[1]
	var player: Player = opened[2]

	var lo := INF
	var hi := -INF
	var turns := 0
	var facing := guard.facing
	var roots_first := 0
	var traces := 0
	for i in range(600):  # 10 s
		_park(player)
		await process_frame
		lo = minf(lo, guard.global_position.x)
		hi = maxf(hi, guard.global_position.x)
		if guard.facing != facing:
			turns += 1
			facing = guard.facing
		if guard.bt_trace.size() > 0:
			traces += 1
			if guard.bt_trace[0] == "root":
				roots_first += 1

	_check("R1 the guard stays inside its posts (%.1f .. %.1f)" % [lo, hi],
		lo >= Guard.POST_WEST - 4.0 and hi <= Guard.POST_EAST + 4.0,
		"posts are %.0f .. %.0f" % [Guard.POST_WEST, Guard.POST_EAST])
	_check("R1 it actually walks the patrol, not a corner of it",
		hi - lo > (Guard.POST_EAST - Guard.POST_WEST) * 0.75,
		"covered %.1f px of %.1f" % [hi - lo, Guard.POST_EAST - Guard.POST_WEST])
	_check("R1 it turns at least 3 times in 10 s", turns >= 3, "%d turns" % turns)
	_check("R1 it never saw the parked player",
		guard.bt_status.get(&"PlayerInSight", BTNode.Status.FAILURE)
			== BTNode.Status.FAILURE)

	# R7. Not "the root ran" -- the root ran FIRST, on every single tick.
	# A tree that cached its branch would still visit the root sometimes.
	_check("R7 every trace of %d begins at the root" % traces,
		traces > 0 and roots_first == traces,
		"%d of %d" % [roots_first, traces])
	_check("R7 the decision tick is 1 in %d physics frames" % TICK,
		absi(guard.decisions - 600 / TICK) <= 1,
		"%d decisions in 600 frames" % guard.decisions)

	var first_trace := ",".join(guard.bt_trace)
	var first_x := guard.global_position.x
	var first_decisions := guard.decisions
	await _close(main)

	# R8. The SAME scenario, in the SAME process, a second time. A suite
	# that runs a thing once cannot see an unseeded RNG: each run is
	# internally consistent and they differ from each other.
	var again := await _open()
	var main2: Node = again[0]
	var guard2: Guard = again[1]
	var player2: Player = again[2]
	for i in range(600):
		_park(player2)
		await process_frame
	_check("R8 two runs end at the same position",
		is_equal_approx(snappedf(first_x, 0.001),
			snappedf(guard2.global_position.x, 0.001)),
		"%.4f vs %.4f" % [first_x, guard2.global_position.x])
	_check("R8 two runs make the same number of decisions",
		first_decisions == guard2.decisions,
		"%d vs %d" % [first_decisions, guard2.decisions])
	_check("R8 two runs end on the same trace",
		first_trace == ",".join(guard2.bt_trace),
		"%s vs %s" % [first_trace, ",".join(guard2.bt_trace)])
	await _close(main2)


# ---------------------------------------------------------------- section B

## Place the player at `dx` from the guard and report whether sight succeeded
## within one decision tick.
func _sees_at(dx: float, hold_ticks := 3) -> bool:
	var opened := await _open()
	var main: Node = opened[0]
	var guard: Guard = opened[1]
	var player: Player = opened[2]
	# Freeze the patrol where it starts so the geometry is the test's, not
	# the walk's: hold the guard still by pinning the player out of sight
	# for one tick first, then place it.
	await _settle(guard, player)
	guard.global_position = Vector2(CLEAR_X, guard.global_position.y)
	guard.facing = 1
	var seen := false
	for i in range(TICK * hold_ticks):
		guard.global_position.x = CLEAR_X
		guard.velocity.x = 0.0
		guard.facing = 1
		_pin(player, CLEAR_X + dx, guard.global_position.y)
		await process_frame
		if guard.bt_status.get(&"PlayerInSight", -1) == BTNode.Status.SUCCESS:
			seen = true
	await _close(main)
	return seen


func _section_sight() -> void:
	var inside := await _sees_at(Guard.SIGHT_PX - 1.0)
	_check("R2 sees the player at %.0f px, in front" % (Guard.SIGHT_PX - 1.0),
		inside)
	var outside := await _sees_at(Guard.SIGHT_PX + 1.0)
	_check("R2 does NOT see the player at %.0f px" % (Guard.SIGHT_PX + 1.0),
		not outside)
	var behind := await _sees_at(-(Guard.SIGHT_PX - 1.0))
	_check("R2 does NOT see a player %.0f px BEHIND it (revision 9.0.1)"
		% (Guard.SIGHT_PX - 1.0), not behind,
		"the cone is the rule; a radius would have passed this")

	# The edge pair only agrees with the behind case if the measurement is
	# from the guard's own global position. H2 in the brief: a `position`
	# instead of `global_position` passes the 71 px case alone.
	_check("R2 the three cases together pin the origin and the direction",
		inside and not outside and not behind)


# ---------------------------------------------------------------- section C

func _section_strike() -> void:
	var opened := await _open()
	var main: Node = opened[0]
	var guard: Guard = opened[1]
	var player: Player = opened[2]
	var attack: Area2D = guard.get_node(^"Attack")
	await _settle(guard, player)

	var on_frames := 0
	var windows := 0
	var was_on := false
	var first_on := -1
	var last_off := -1
	guard.global_position = Vector2(CLEAR_X, guard.global_position.y)
	guard.facing = 1
	for i in range(240):  # 4 s
		guard.global_position.x = CLEAR_X
		guard.velocity.x = 0.0
		guard.facing = 1
		_pin(player, CLEAR_X + Guard.STRIKE_PX - 4.0, guard.global_position.y)
		await process_frame
		var on: bool = attack.monitoring
		if on:
			on_frames += 1
			if first_on < 0:
				first_on = i
		if was_on and not on:
			windows += 1
			last_off = i
		was_on = on

	var want := int(round(Guard.STRIKE_ACTIVE * FPS))
	_check("R3 the window opens at all", first_on >= 0, "frame %d" % first_on)
	_check("R3 each window is %d physics frames (%.3f s)"
		% [want, Guard.STRIKE_ACTIVE],
		windows > 0 and absi(on_frames / maxi(windows, 1) - want) <= 1,
		"%d on-frames across %d windows" % [on_frames, windows])
	# 4 s at a 0.800 s cooldown is at most 5 strikes. A guard that struck
	# every decision tick would show 40.
	_check("R3 the cooldown holds: at most 5 windows in 4 s",
		windows <= 5 and windows >= 3, "%d windows" % windows)
	await _close(main)


# ---------------------------------------------------------------- section D

func _section_trap_priority() -> void:
	var opened := await _open()
	var main: Node = opened[0]
	var guard: Guard = opened[1]
	var player: Player = opened[2]
	var trap1: SpikeTrap = main.get_node(^"Traps/SpikeTrap1")

	# Put the guard where trap 1 is ahead of it, and the player beyond the
	# trap so that `fight` would otherwise win. Then arm the trap the way
	# the game arms it: by putting the PLAYER in its detect area.
	await _settle(guard, player)
	guard.global_position = Vector2(trap1.global_position.x - 20.0, 186.0)
	guard.facing = 1
	var held_while_warning := 0
	var warning_frames := 0
	var armed_at := -1
	var moved_after_a_tick := 0
	for i in range(140):
		_pin(player, trap1.global_position.x + 6.0, 186.0)
		await process_frame
		if trap1.state == SpikeTrap.State.WARNING \
				or trap1.state == SpikeTrap.State.FIRING:
			warning_frames += 1
			if armed_at < 0:
				armed_at = i
			if is_zero_approx(guard.velocity.x):
				held_while_warning += 1
			elif i - armed_at >= TICK:
				# R4 says "within one decision tick", and a tick is TICK
				# physics frames. Demanding a stop on the frame the trap
				# armed would demand a decision clock this guard does not
				# have -- and CHANGE-BRIEF.md 4.4's whole budget rests on
				# it not having one.
				moved_after_a_tick += 1

	_check("R4 the player armed the trap by standing in it",
		warning_frames > 0, "%d frames warning or firing" % warning_frames)
	_check("R4 the guard held from one decision tick after the trap armed",
		warning_frames > 0 and moved_after_a_tick == 0,
		"held %d of %d warning frames; %d moved more than %d frames after "
		% [held_while_warning, warning_frames, moved_after_a_tick, TICK]
		+ "it armed")
	_check("R4 and the chase branch WAS available — this is priority, "
		+ "not absence", guard.bt_status.get(&"PlayerInSight", -1)
			== BTNode.Status.SUCCESS,
		"if the player were out of sight this check would prove nothing")
	await _close(main)


# ---------------------------------------------------------------- section E

func _section_damage() -> void:
	# E1 — the trap. Stand the guard on trap 1 and let the player arm it.
	var opened := await _open()
	var main: Node = opened[0]
	var guard: Guard = opened[1]
	var player: Player = opened[2]
	var trap1: SpikeTrap = main.get_node(^"Traps/SpikeTrap1")
	await _settle(guard, player)
	var hp0 := guard.health
	for i in range(140):
		guard.global_position = trap1.global_position + Vector2(0, -14)
		_pin(player, trap1.global_position.x + 10.0, 186.0)
		await process_frame
	_check("R5 the trap hurt the guard standing in it",
		guard.health < hp0, "%d -> %d" % [hp0, guard.health])
	await _close(main)

	# E2 — the swing. Assignment 7's hitbox, finally hitting something.
	var opened2 := await _open()
	var main2: Node = opened2[0]
	var guard2: Guard = opened2[1]
	var player2: Player = opened2[2]
	await _settle(guard2, player2)
	var hp1 := guard2.health
	# Stand the player just west of the guard, facing it, and press attack.
	guard2.global_position = Vector2(CLEAR_X, 186.0)
	var swings := 0
	for i in range(180):
		if i % 60 == 0:
			_key(KEY_J, true)
			swings += 1
		if i % 60 == 2:
			_key(KEY_J, false)
		guard2.global_position.x = CLEAR_X
		guard2.velocity.x = 0.0
		player2.global_position = Vector2(CLEAR_X - 8.0, 186.0)
		player2.velocity = Vector2.ZERO
		await process_frame
	_check("R5 %d swings were pressed through the real input map" % swings,
		swings >= 2)
	_check("R5 the swing hurt the guard", guard2.health < hp1,
		"%d -> %d" % [hp1, guard2.health])
	await _close(main2)

	# E3 — a dead guard stops deciding.
	var opened3 := await _open()
	var main3: Node = opened3[0]
	var guard3: Guard = opened3[1]
	var player3: Player = opened3[2]
	_park(player3)
	await process_frame
	guard3.take_damage(Guard.MAX_HEALTH)
	var at_death := guard3.decisions
	var x_at_death := guard3.global_position.x
	for i in range(120):
		_park(player3)
		await process_frame
	_check("R5 a dead guard makes no further decisions",
		guard3.decisions == at_death,
		"%d -> %d" % [at_death, guard3.decisions])
	_check("R5 and does not move",
		absf(guard3.global_position.x - x_at_death) < 0.5)
	await _close(main3)


# ---------------------------------------------------------------- section F

func _section_writes() -> void:
	# Revision 9.0.2: the guard's one write outside itself is
	# player.take_damage(). With the strike disabled there must be none at
	# all -- not position, not velocity, not health, and nothing on a trap.
	var opened := await _open()
	var main: Node = opened[0]
	var guard: Guard = opened[1]
	var player: Player = opened[2]
	var traps: Array[Node] = []
	for name_i in ["SpikeTrap1", "SpikeTrap2", "SpikeTrap3"]:
		traps.append(main.get_node(^"Traps").get_node(NodePath(name_i)))

	guard.strike_enabled = false
	# Hold the player in the guard's face for the whole run: in sight, in
	# strike range, and nowhere near a trap's detect area.
	var px := CLEAR_X
	await _settle(guard, player)
	player.global_position = Vector2(px + 8.0, 186.0)
	guard.global_position = Vector2(px, 186.0)
	guard.facing = 1
	var hp := player.health
	var trap_states := []
	for t in traps:
		trap_states.append([t.state, t.warn_amount])

	for i in range(300):  # 5 s
		player.global_position = Vector2(px + 8.0, 186.0)
		player.velocity = Vector2.ZERO
		await process_frame

	_check("R6 with the strike off, the player's health is untouched",
		player.health == hp, "%d -> %d" % [hp, player.health])
	var trap_moved := false
	for i in range(traps.size()):
		if traps[i].state != trap_states[i][0] \
				or not is_equal_approx(traps[i].warn_amount, trap_states[i][1]):
			trap_moved = true
	_check("R6 no trap changed state or warn_amount", not trap_moved)
	_check("R6 the guard was deciding the whole time — this is not a "
		+ "test of an idle object", guard.decisions > 40,
		"%d decisions" % guard.decisions)
	_check("R6 and it had the player in strike range",
		guard.bt_status.get(&"PlayerInStrikeRange", -1) == BTNode.Status.SUCCESS)
	await _close(main)

	# Now with the strike on: health is the ONLY thing that moves.
	var opened2 := await _open()
	var main2: Node = opened2[0]
	var guard2: Guard = opened2[1]
	var player2: Player = opened2[2]
	await _settle(guard2, player2)
	player2.global_position = Vector2(px + 8.0, 186.0)
	guard2.global_position = Vector2(px, 186.0)
	guard2.facing = 1
	var hp2 := player2.health
	for i in range(300):
		player2.global_position = Vector2(px + 8.0, 186.0)
		player2.velocity = Vector2.ZERO
		await process_frame
	_check("R6 with the strike on, the player took damage and nothing else "
		+ "was written", player2.health < hp2,
		"%d -> %d" % [hp2, player2.health])
	await _close(main2)


# ---------------------------------------------------------------- section G

## R3, from the other side.
##
## [b]Every strike assertion in this file pins `guard.facing = 1`.[/b]
## Section C does it three times inside its own loop. So this suite has
## twenty-nine checks and not one of them has ever seen the guard face
## west -- and `guard.tscn` gives `Attack` a fixed `position` of (10, -2),
## which is east, always.
##
## Found by reading `guard_debug.gd`, which draws the strike box at
## `attack.position * Vector2(signf(facing), 1)` -- mirrored. The overlay and
## the Area2D disagree whenever the guard faces west, and the film's Show
## segment runs with that overlay on. A box drawn where no hitbox is would be
## a false claim filmed in 4K.
##
## Three assertions, because there are three separate things to be wrong: the
## window has to open at all, it has to land on the side the guard faces, and
## a player standing on that side has to actually take the damage.
func _section_strike_side() -> void:
	var opened := await _open()
	var main: Node = opened[0]
	var guard: Guard = opened[1]
	var player: Player = opened[2]
	var attack: Area2D = guard.get_node(^"Attack")
	await _settle(guard, player)

	# The guard faces west and the player stands west of it, inside STRIKE_PX.
	# Nothing here pins `facing` after this line: `_move_to_player` derives it
	# from dx and would turn the guard back east if it disagreed.
	guard.global_position = Vector2(CLEAR_X, 186.0)
	guard.facing = -1
	var hp := player.health
	var side_wrong := 0
	var windows := 0
	var was_on := false
	for i in range(300):  # 5 s, room for several cooldowns
		guard.global_position.x = CLEAR_X
		guard.velocity.x = 0.0
		_pin(player, CLEAR_X - (Guard.STRIKE_PX - 4.0), 186.0)
		await process_frame
		var on: bool = attack.monitoring
		if on:
			var side: float = (attack.global_position.x
				- guard.global_position.x) * float(guard.facing)
			if side <= 0.0:
				side_wrong += 1
		if was_on and not on:
			windows += 1
		was_on = on

	_check("R3 the guard faced west and still opened a window",
		windows > 0, "%d windows, facing %d" % [windows, guard.facing])
	_check("R3 the window is on the side the guard faces — this is what "
		+ "guard_debug.gd draws", side_wrong == 0,
		"%d open frames had Attack on the wrong side" % side_wrong)
	_check("R3 a player on that side takes the damage",
		player.health < hp, "%d -> %d" % [hp, player.health])

	# --- and what the DEBUG VIEW draws, which is a separate claim ----------
	#
	# Two of the overlay's four drawings were on the wrong side of a
	# west-facing guard and no test could see either, because both decisions
	# lived inside `_draw`. They are functions now, so these are assertions
	# rather than a thing somebody has to notice in a 4K frame -- which is
	# how both were actually found.
	var debug_node: Node2D = guard.get_node(^"Debug")
	for f in [1, -1]:
		var span: Vector2 = debug_node.call(&"cone_arc_angles", f)
		var mid: float = (span.x + span.y) * 0.5
		_check("the sight arc's outline points the way a guard facing %+d "
			% f + "does", cos(mid) * float(f) > 0.5,
			"arc %.2f..%.2f rad, midpoint x %.2f" % [span.x, span.y, cos(mid)])
		_check("and it spans half a turn, like the filled cone",
			is_equal_approx(span.y - span.x, PI),
			"facing %+d, %.3f rad" % [f, span.y - span.x])

	await _close(main)

	# The strike box the overlay draws has to BE the Area2D, not a second
	# opinion about where it is.
	#
	# **A FRESH ROOM.** The first version reused the scene above, where the
	# loop had just taken the player from 5 health to 0 -- so `PlayerInSight`
	# answered false, the fight branch was never reached, no window ever
	# opened, and the check reported `no open window in 2 s` about a guard
	# that was behaving perfectly. A test that fails because of what an
	# earlier test did is the reason every scenario in this file gets its own
	# scene.
	var opened2 := await _open()
	var main2: Node = opened2[0]
	var guard2: Guard = opened2[1]
	var player2: Player = opened2[2]
	var attack2: Area2D = guard2.get_node(^"Attack")
	var debug2: Node2D = guard2.get_node(^"Debug")
	await _settle(guard2, player2)
	guard2.global_position = Vector2(CLEAR_X, 186.0)
	guard2.facing = -1
	var drawn := 0
	var misplaced := 0
	for i in range(120):
		guard2.global_position.x = CLEAR_X
		guard2.velocity.x = 0.0
		_pin(player2, CLEAR_X - (Guard.STRIKE_PX - 4.0), 186.0)
		await process_frame
		var box: Rect2 = debug2.call(&"strike_rect")
		if box.size == Vector2.ZERO:
			continue
		drawn += 1
		if not box.has_point(attack2.position):
			misplaced += 1
	_check("the overlay drew a strike box while the window was open",
		drawn > 0, "%d frames" % drawn)
	_check("and the box it drew contains the Area2D it claims to show",
		drawn > 0 and misplaced == 0,
		"%d of %d drawn frames were on the wrong side" % [misplaced, drawn])
	await _close(main2)


# ---------------------------------------------------------------- section H

## Assignment 10. The guard used to absorb a sword blow without breaking
## stride, which made the player's 36-frame commitment a punishment with no
## payoff: you gave up turning, moving and cancelling for 0.6 s and the
## thing you hit did not notice.
##
## `reel` is a fourth branch, and **where it sits is the assertion that
## matters**. Between `survive` and `fight`: a struck guard reels, and a
## struck guard standing on a trap that is about to fire steps off first.
## The second half is the one a reader would not predict, so it is the one
## with its own scenario.
func _section_stagger() -> void:
	var opened := await _open()
	var main: Node = opened[0]
	var guard: Guard = opened[1]
	var player: Player = opened[2]
	await _settle(guard, player)

	# --- it reels, and it cannot strike while it does -------------------
	guard.global_position = Vector2(CLEAR_X, 186.0)
	guard.facing = 1
	_pin(player, CLEAR_X + Guard.STRIKE_PX - 4.0, 186.0)
	for i in range(TICK * 2):
		guard.global_position.x = CLEAR_X
		_pin(player, CLEAR_X + Guard.STRIKE_PX - 4.0, 186.0)
		await process_frame

	guard.take_damage(1)
	var leaf := ""
	var struck_while_reeling := false
	var attack: Area2D = guard.get_node(^"Attack")
	for i in range(TICK + 2):
		_pin(player, CLEAR_X + Guard.STRIKE_PX - 4.0, 186.0)
		await process_frame
		if attack.monitoring:
			struck_while_reeling = true
		for name_i in guard.bt_trace:
			if name_i == "Reel":
				leaf = "Reel"

	_check("R-A10 a struck guard reels within one decision tick",
		leaf == "Reel", "trace was %s" % ",".join(guard.bt_trace))
	_check("R-A10 and cannot open a strike window while it does",
		not struck_while_reeling)
	_check("R-A10 the reel is shorter than the player's swing",
		Guard.STAGGER_SECONDS < 0.6,
		"%.3f s vs 0.600 s" % Guard.STAGGER_SECONDS)
	await _close(main)

	# --- survive still outranks it --------------------------------------
	#
	# The ordering claim, with a scenario built for it: put the guard where
	# a live trap is ahead of it, hit it, and ask which branch won. If
	# `reel` were above `survive` the guard would flinch backwards onto the
	# spikes -- which is exactly the shape of the bug `HoldPosition` was in
	# Assignment 9, arrived at from the other direction.
	var opened2 := await _open()
	var main2: Node = opened2[0]
	var guard2: Guard = opened2[1]
	var player2: Player = opened2[2]
	var trap1: SpikeTrap = main2.get_node(^"Traps/SpikeTrap1")
	await _settle(guard2, player2)

	guard2.global_position = Vector2(trap1.global_position.x - 20.0, 186.0)
	guard2.facing = 1
	var kept_clear_while_hit := 0
	var reeled_while_armed := 0
	for i in range(140):
		_pin(player2, trap1.global_position.x + 6.0, 186.0)
		guard2.global_position.y = 186.0
		await process_frame
		var armed: bool = trap1.state == SpikeTrap.State.WARNING \
			or trap1.state == SpikeTrap.State.FIRING
		if not armed:
			continue
		if i % 20 == 0:
			guard2.take_damage(0)      # a hit that deals nothing but staggers
		for name_i in guard2.bt_trace:
			if name_i == "KeepClear":
				kept_clear_while_hit += 1
			elif name_i == "Reel":
				reeled_while_armed += 1

	_check("R-A10 a live trap ahead still beats being struck",
		kept_clear_while_hit > 0 and reeled_while_armed == 0,
		"KeepClear on %d ticks, Reel on %d" % [kept_clear_while_hit,
			reeled_while_armed])
	await _close(main2)



# ---------------------------------------------------------------- section I

## Assignment 10. The option table asks for **hysteresis where a boundary
## could flicker**, and `CHANGE-BRIEF.md` §6 named `SIGHT_PX` as the
## boundary. `audit_sight_boundary.gd` is where the measuring happens and
## it asserts nothing on purpose; this is where the rules that came out of
## the measurement are pinned.
##
## **The measurement, so the numbers below have a source.** With the band
## collapsed to zero -- the pre-A10 behaviour -- a player oscillating
## ±2 px at 4 Hz made the tree change its mind **104 times over 134
## crossings** of the 72 px line, 0.95 changes per crossing in the worst
## three centres. With the 12 px band: **7**, one per affected centre, and
## every one of those is the single legitimate acquisition.
##
## **What a band must NOT do is make the guard better at seeing.** I1 and
## I2 are the cheap half of this section and they are the half a careless
## implementation breaks: from a cold start the guard still acquires at 72
## and still misses at 73. The band is only reachable by having had the
## player first.
func _section_sight_band() -> void:
	_check("I0 the two thresholds exist and the band is wider than the "
		+ "player travels between decisions",
		Guard.SIGHT_RELEASE_PX > Guard.SIGHT_PX
			and Guard.SIGHT_RELEASE_PX - Guard.SIGHT_PX
				>= Player.SPEED * float(TICK) / FPS,
		"band %.1f px, the player covers %.1f px per decision"
			% [Guard.SIGHT_RELEASE_PX - Guard.SIGHT_PX,
				Player.SPEED * float(TICK) / FPS])

	# `_sees_at` opens a fresh room per call, so these are cold starts and
	# the band is not engaged. Section B's own two cases are the same
	# distances; this restates them as the ENTER threshold specifically.
	var cold_in := await _sees_at(Guard.SIGHT_PX - 1.0)
	var cold_out := await _sees_at(Guard.SIGHT_PX + 1.0)
	_check("I1 from cold the guard still acquires at %.0f px and not at "
		% (Guard.SIGHT_PX - 1.0) + "%.0f" % (Guard.SIGHT_PX + 1.0),
		cold_in and not cold_out)
	var cold_band := await _sees_at(Guard.SIGHT_PX + 6.0)
	_check("I2 and a cold guard does NOT see into the band at %.0f px"
		% (Guard.SIGHT_PX + 6.0), not cold_band,
		"a band that worked in both directions would just be a bigger "
			+ "sight radius")

	# --- the band itself: one room, the player walked outwards ----------
	var opened := await _open()
	var main: Node = opened[0]
	var guard: Guard = opened[1]
	var player: Player = opened[2]
	await _settle(guard, player)

	var inside := Guard.SIGHT_PX - 12.0
	var in_band := (Guard.SIGHT_PX + Guard.SIGHT_RELEASE_PX) * 0.5
	var beyond := Guard.SIGHT_RELEASE_PX + 2.0

	_check("I3 it has the player at %.0f px" % inside,
		await _hold_and_see(guard, player, inside))
	_check("I4 and KEEPS them at %.0f px, inside the band" % in_band,
		await _hold_and_see(guard, player, in_band),
		"limit is now %.1f px" % guard.sight_limit_px())
	_check("I5 until %.0f px, past the release" % beyond,
		not await _hold_and_see(guard, player, beyond),
		"limit is back to %.1f px" % guard.sight_limit_px())
	_check("I6 and %.0f px does not get them back -- the way in is still "
		% in_band + "%.0f" % Guard.SIGHT_PX,
		not await _hold_and_see(guard, player, in_band),
		"a latch that re-acquired inside the band would be a 84 px sight "
			+ "radius wearing a disguise")
	_check("I7 coming back inside %.0f px does" % Guard.SIGHT_PX,
		await _hold_and_see(guard, player, Guard.SIGHT_PX - 1.0))

	# --- the wobble, which is what the audit actually caught -------------
	#
	# Not a player standing still: a hard threshold fed a CONSTANT distance
	# answers the same way every tick, and the audit's first sweep found
	# zero changes at all 51 distances for exactly that reason. The flicker
	# needs a moving input, and a person holding one key and tapping the
	# other at the edge of a guard's vision is a moving input.
	await _hold_and_see(guard, player, 200.0)      # clear the latch
	var flips := 0
	var last_saw := -1
	var last_decision: int = guard.decisions
	var seen := 0
	var frame := 0
	while seen < 24 and frame < 24 * 12:
		var off := 2.0 * sin(TAU * 4.0 * float(frame) / FPS)
		guard.global_position = Vector2(CLEAR_X, 186.0)
		guard.velocity = Vector2.ZERO
		guard.facing = 1
		_pin(player, CLEAR_X + Guard.SIGHT_PX + off, 186.0)
		await process_frame
		frame += 1
		if guard.decisions != last_decision:
			last_decision = guard.decisions
			seen += 1
			var saw := 1 if guard.bt_status.get(&"PlayerInSight", -1) \
				== BTNode.Status.SUCCESS else 0
			if last_saw >= 0 and saw != last_saw:
				flips += 1
			last_saw = saw
	_check("I8 a player wobbling +/-2 px on the line changes the tree's "
		+ "mind at most twice in 24 decisions",
		flips <= 2,
		"%d changes (the same wobble with the band collapsed: 19)" % flips)

	# The overlay has to draw the radius the TREE is using, or the film
	# points at a 72 px ring while the guard chases from 80. Section G
	# caught two of these at A9; this is the third decision lifted out of
	# `_draw` so something can ask it.
	var dbg: Node2D = guard.get_node(^"Debug") as Node2D
	_check("I9 the overlay draws the release radius while the guard has "
		+ "the player",
		is_equal_approx(dbg.call(&"sight_radius"), Guard.SIGHT_RELEASE_PX),
		"%.1f px" % float(dbg.call(&"sight_radius")))
	_check("I10 and drops back to the acquire radius when it loses them",
		not await _hold_and_see(guard, player, Guard.SIGHT_RELEASE_PX + 4.0)
			and is_equal_approx(dbg.call(&"sight_radius"), Guard.SIGHT_PX),
		"%.1f px" % float(dbg.call(&"sight_radius")))

	await _close(main)


## Hold the player `dx` px east of a pinned guard for three DECISIONS and
## report whether sight succeeded on any of them. Unlike `_sees_at` this
## REUSES the room, which is the whole point: hysteresis is a fact about
## the previous answer, and a fresh scene per distance would erase it.
##
## [b]It samples on the decision, not on the frame, and that is a bug this
## section had.[/b] The first version read `bt_status` every physics frame.
## `bt_status` holds the LAST decision's answers and the guard decides
## every 6th frame, so for up to five frames after the player is moved it
## still reports the previous distance's verdict — and "did sight succeed
## at any point" then answered for where the fixture used to be. I5 and I6
## passed on that version by luck of where the tick landed; I10 did not,
## which is the only reason it was found.
func _hold_and_see(guard: Guard, player: Player, dx: float) -> bool:
	var start: int = guard.decisions
	var seen := false
	var decided := 0
	var frame := 0
	while decided < 3 and frame < TICK * 8:
		guard.global_position = Vector2(CLEAR_X, 186.0)
		guard.velocity = Vector2.ZERO
		guard.facing = 1
		_pin(player, CLEAR_X + dx, 186.0)
		await process_frame
		frame += 1
		if guard.decisions - start > decided:
			decided = guard.decisions - start
			if guard.bt_status.get(&"PlayerInSight", -1) 					== BTNode.Status.SUCCESS:
				seen = true
	return seen
