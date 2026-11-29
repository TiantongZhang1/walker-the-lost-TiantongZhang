extends SceneTree
## Assignment 10 — the audit `CHANGE-BRIEF.md` §6 commissioned.
##
##   ./scripts/run-test.sh audit_sight_boundary.gd 60
##
## **It asserts nothing.** It walks the player across `SIGHT_PX` and counts
## how often the tree changes its mind, and prints the count. Module 14's
## `audit/` scripts are the model: the threshold, if there is one, is a
## decision made after seeing the number, not before.
##
## [b]The question §6 asked.[/b] *"`SIGHT_PX` is a hard threshold with no
## hysteresis. A player at exactly 72 px flickers between `MoveToPlayer`
## and `Patrol` once per decision tick, ten times a second, and every
## assertion in the suite would still pass."* Section B of
## `test_guard_bt.gd` uses 71 px and 73 px — clearly inside, clearly
## outside — and nothing in this project has ever stood ON the line.
##
## [b]Two sweeps, because the first one is not enough and saying so is the
## point.[/b]
##
##   * **A · the player stands still.** 60 px to 85 px in 0.5 px steps,
##     held for twelve decisions each. A hard threshold fed a CONSTANT
##     distance returns a constant answer, so this sweep is expected to
##     find almost nothing — and that is worth printing, because it is
##     the sweep a reader would assume settles the question. It does not.
##     It only says the predicate is deterministic.
##   * **B · the player shifts their weight.** The same centres, with the
##     player oscillating ±2 px at 4 Hz — a person holding a direction key
##     and tapping the other one, which is what standing at the edge of a
##     guard's vision actually looks like. Now the input crosses the line
##     repeatedly, and the number this prints is **branch changes per
##     boundary crossing**: 1.0 means the tree follows every wobble.
##
## Nothing here moves the guard. `MoveToPlayer` would close the distance
## and the sweep would stop measuring the distance it set.

const MAIN := "res://game/main.tscn"
const PHYS := 60.0
## Clear floor from 406 to 494 and the nearest trap 230 px away — the same
## stage `audit_swing_reach.gd` had to move to after `Ledges/LedgeA` ate
## its first answer.
const STAGE_X := 450.0
const STAGE_Y := 186.0

const FROM_PX := 60.0
const TO_PX := 85.0
const STEP_PX := 0.5
## Decisions held at each distance. The guard decides every 6th physics
## frame, so twelve decisions is 72 frames.
const DECISIONS_STATIC := 12
const DECISIONS_WOBBLE := 24
## What "shifting your weight" is worth, in px and in Hz.
const WOBBLE_PX := 2.0
const WOBBLE_HZ := 4.0


func _initialize() -> void:
	_run()


func _run() -> void:
	print("\n=== AUDIT · the sight boundary, and how often it changes its mind ===")
	print("SIGHT_PX %.1f, decision every 6 physics frames = %.3f s"
		% [Guard.SIGHT_PX, 6.0 / PHYS])
	# Asked of the script rather than written as `Guard.SIGHT_RELEASE_PX`,
	# so this audit runs unchanged on the build that has no band and on the
	# one that does -- which is the only way its two numbers are comparable.
	var consts: Dictionary = (Guard as Script).get_script_constant_map()
	if consts.has("SIGHT_RELEASE_PX"):
		var rel: float = consts["SIGHT_RELEASE_PX"]
		print("SIGHT_RELEASE_PX %.1f  -> a band %.1f px wide"
			% [rel, rel - Guard.SIGHT_PX])
	else:
		print("SIGHT_RELEASE_PX  (none) -> one hard threshold, no band")
	print("sweeping %.0f .. %.0f px in %.1f px steps"
		% [FROM_PX, TO_PX, STEP_PX])

	await _sweep(false)
	await _sweep(true)

	print("\n=== AUDIT END · nothing above was asserted ===")
	quit(0)


# ------------------------------------------------------------------ helpers

func _open() -> Array:
	var main := (load(MAIN) as PackedScene).instantiate()
	root.add_child(main)
	await process_frame
	var player: Player = main.get_node(^"Player")
	var guard: Guard = main.get_node(^"Guard")
	# The guard must not reach the player: this audit is about the sight
	# predicate, and a guard that lands a blow changes the player's health,
	# which `_player_in_sight` reads.
	guard.strike_enabled = false
	for i in range(10):
		guard.global_position = Vector2(STAGE_X, STAGE_Y)
		guard.velocity = Vector2.ZERO
		guard.facing = 1
		player.global_position = Vector2(STAGE_X + FROM_PX, STAGE_Y)
		await process_frame
	return [main, player, guard]


## Did this decision reach `Patrol`? The root Selector stops at the first
## child that does not FAIL, so `Patrol` is in the trace exactly when
## `fight` did not win — which is the branch change this audit counts. It
## reads `bt_trace`, the read-only surface the test contract names, and
## never `_player_in_sight`.
func _saw_player(guard: Guard) -> bool:
	return not guard.bt_trace.has(&"Patrol") \
		and not guard.bt_trace.has("Patrol")


func _sweep(wobble: bool) -> void:
	var title := "B · the player shifts their weight (±%.1f px at %.0f Hz)" \
		% [WOBBLE_PX, WOBBLE_HZ] if wobble else "A · the player stands still"
	print("\n--- %s" % title)
	var opened := await _open()
	var main: Node = opened[0]
	var player: Player = opened[1]
	var guard: Guard = opened[2]

	var decisions_wanted := DECISIONS_WOBBLE if wobble else DECISIONS_STATIC
	var rows: Array = []            # [centre, flips, crossings]
	var total_flips := 0
	var total_crossings := 0

	var centre := FROM_PX
	while centre <= TO_PX + 0.001:
		# **Every centre starts cold.** The first version swept 60 -> 85 on
		# one continuous run, so by the time it reached 73 the guard had
		# held the player since 60 and the band was already engaged -- the
		# sweep was measuring one direction of travel and reporting it as
		# the boundary. Parking the player out of range for three decisions
		# clears the latch, so each distance is asked the harder question:
		# starting from NOT having the player, does this wobble make the
		# tree change its mind?
		for i in range(18):
			guard.global_position = Vector2(STAGE_X, STAGE_Y)
			guard.velocity = Vector2.ZERO
			guard.facing = 1
			player.global_position = Vector2(STAGE_X + 200.0, STAGE_Y)
			await process_frame

		var flips := 0
		var crossings := 0
		var last_saw := -1
		var last_side := 0
		var last_decision: int = guard.decisions
		var frame := 0
		var seen_decisions := 0
		while seen_decisions < decisions_wanted and frame < decisions_wanted * 12:
			var off := 0.0
			if wobble:
				off = WOBBLE_PX * sin(TAU * WOBBLE_HZ * float(frame) / PHYS)
			var d := centre + off
			guard.global_position = Vector2(STAGE_X, STAGE_Y)
			guard.velocity = Vector2.ZERO
			guard.facing = 1
			player.global_position = Vector2(STAGE_X + d, STAGE_Y)
			var side := 1 if d <= Guard.SIGHT_PX else 0
			if last_side >= 0 and last_side != side and frame > 0:
				crossings += 1
			last_side = side
			await process_frame
			frame += 1
			if guard.decisions != last_decision:
				last_decision = guard.decisions
				seen_decisions += 1
				var saw := 1 if _saw_player(guard) else 0
				if last_saw >= 0 and saw != last_saw:
					flips += 1
				last_saw = saw
		rows.append([centre, flips, crossings])
		total_flips += flips
		total_crossings += crossings
		centre += STEP_PX

	# Only the interesting rows are printed. 51 lines of zeroes is not
	# evidence, it is wallpaper.
	print("  centre   branch changes   line crossings   changes/crossing")
	var printed := 0
	for r in rows:
		if int(r[1]) == 0 and int(r[2]) == 0:
			continue
		var ratio := "    -   "
		if int(r[2]) > 0:
			ratio = "%8.2f" % (float(r[1]) / float(r[2]))
		print("  %6.1f   %14d   %14d   %s" % [r[0], r[1], r[2], ratio])
		printed += 1
	if printed == 0:
		print("  (every one of the %d distances: 0 changes, 0 crossings)"
			% rows.size())

	print("  TOTAL   %d branch changes over %d crossings, across %d distances"
		% [total_flips, total_crossings, rows.size()])
	if total_crossings > 0:
		print("  %.2f branch changes per crossing of the %.0f px line"
			% [float(total_flips) / float(total_crossings), Guard.SIGHT_PX])
	if not wobble:
		print("  A hard threshold fed a CONSTANT distance answers the same")
		print("  way every tick, so a near-zero total here says the predicate")
		print("  is deterministic and NOTHING about whether it flickers.")
	await _close(main)


func _close(main: Node) -> void:
	main.queue_free()
	await process_frame
