extends SceneTree
## Assignment 10 — an AUDIT, not a test. It asserts nothing and it prints
## numbers.
##
##   ./scripts/run-test.sh audit_swing_reach.gd 60
##
## `CHANGE-BRIEF.md` §6 describes `audit/` scripts in Module 14's style:
## walk a parameter, count what changes, **print the number rather than
## asserting a threshold**, and let the reader decide what the number means.
## This is the reach version of that. It lives in `tests/` only because
## `scripts/run-test.sh` resolves `$project/tests/$1` and that wrapper has
## been changed twice ever; the `audit_` prefix carries the intent instead.
##
## [b]The question.[/b] The author played the three-screen floor on
## 2026-11-29 and said the sword felt too short. "Too short" is a feeling;
## this turns it into three numbers:
##
##   1. where `Hitbox` actually sits, in player-local x, for each facing;
##   2. the furthest centre-to-centre distance at which a swing connects,
##      for each facing, found by sweeping rather than by arithmetic;
##   3. where the DRAWN blade tip reaches over the active window, computed
##      from `animations/player.tres` and `player.tscn` — the art's own
##      claim about how long the sword is.
##
## The third exists because the first two can agree with each other and
## both still disagree with what the player sees. A hitbox is only honest
## if it ends roughly where the blade ends.

const MAIN := "res://game/main.tscn"
const PHYS := 60.0
## Far from every trap and from the guard's posts, on the floor -- and,
## since A10 widened the room, clear of the three ledges as well.
##
## **640 was wrong and the sweep said so.** `Ledges/LedgeA` spans x 676..748,
## so a guard pinned past 671 was shoved back to 671 by its own
## `move_and_slide` every frame, and the rightward sweep reported a hit at
## every distance up to the ceiling -- the gap was never what the audit had
## set it to. 450 has clear floor from 406 to 494, which is the whole sweep,
## with the nearest trap 230 px away.
const STAGE_X := 450.0
const STAGE_Y := 186.0
## The sweep: centre-to-centre distances tried, in px.
const SWEEP_MIN := 0
const SWEEP_MAX := 44


func _initialize() -> void:
	_run()


func _run() -> void:
	print("\n=== AUDIT · how far does the swing actually reach? ===")
	print("physics %d, player SPEED %.0f, guard body 10 px wide" % [
		int(PHYS), Player.SPEED])

	await _where_is_the_hitbox()
	await _sweep_reach(1)
	await _sweep_reach(-1)
	_blade_from_the_art()

	print("\n=== AUDIT END · nothing above was asserted ===")
	quit(0)


# ------------------------------------------------------------------ helpers

func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _release_all() -> void:
	for code in [KEY_A, KEY_D, KEY_J, KEY_SPACE]:
		_key(code, false)


## A room with the guard parked out of the way and its strike off, so a
## sweep is not cut short by the player dying halfway through it.
func _open() -> Array:
	var main := (load(MAIN) as PackedScene).instantiate()
	root.add_child(main)
	await process_frame
	var player: Player = main.get_node(^"Player")
	var guard: Guard = main.get_node(^"Guard")
	guard.strike_enabled = false
	# The traps are NOT freed. `guard.gd` caches them at `_ready` and
	# `_armed_trap_ahead` reads `global_position` off the cache every
	# decision, so freeing one turns this audit into 4000 lines of
	# "previously freed". The stage is 240 px from the nearest trap
	# instead, which is six times the guard's 40 px lookahead.
	for i in range(12):
		player.global_position = Vector2(STAGE_X, STAGE_Y)
		await process_frame
	return [main, player, guard]


func _close(main: Node) -> void:
	_release_all()
	main.queue_free()
	await process_frame


## Hold a direction long enough for the facing to settle, then let go. The
## facing is remembered, so the swing that follows is aimed.
##
## `guard` is pinned here too, and that is not tidiness. The first version
## left the guard free for these twelve frames and the sweep then reported
## that a rightward swing connects at every distance up to the ceiling --
## a number produced by the guard walking in during the turn, not by the
## sword. A sweep that never finds its limit is reporting the ceiling, and
## the ceiling is the test's own parameter.
func _turn(player: Player, guard: Guard, gx: float, sign_x: int) -> void:
	_key(KEY_A if sign_x < 0 else KEY_D, true)
	for i in range(10):
		player.global_position = Vector2(STAGE_X, STAGE_Y)
		guard.global_position = Vector2(gx, STAGE_Y)
		guard.velocity = Vector2.ZERO
		await process_frame
	_key(KEY_A if sign_x < 0 else KEY_D, false)
	for i in range(2):
		player.global_position = Vector2(STAGE_X, STAGE_Y)
		guard.global_position = Vector2(gx, STAGE_Y)
		guard.velocity = Vector2.ZERO
		await process_frame


## One probe must not bleed into the next. A swing broken out of early is
## still running, and an attack pressed during its recovery is BUFFERED --
## `player.gd` §7's own table -- so the next distance would be measured by
## a swing that started at the previous one.
func _settle(player: Player, guard: Guard, gx: float) -> void:
	for i in range(80):
		player.global_position = Vector2(STAGE_X, STAGE_Y)
		guard.global_position = Vector2(gx, STAGE_Y)
		guard.velocity = Vector2.ZERO
		await process_frame
		if not player.is_locked():
			return


# ------------------------------------------------------------------ part 1

## Where the hitbox is, in player-local x, while the window is open.
func _where_is_the_hitbox() -> void:
	print("\n--- 1 · the hitbox, in player-local x, during the active window")
	var opened := await _open()
	var main: Node = opened[0]
	var player: Player = opened[1]
	var hitbox: Area2D = player.get_node(^"Hitbox")
	var shape := (hitbox.get_node(^"CollisionShape2D") as CollisionShape2D)
	var box := (shape.shape as RectangleShape2D).size

	for sign_x in [1, -1]:
		await _turn(player, opened[2] as Guard, STAGE_X + 200.0, sign_x)
		_key(KEY_J, true)
		await process_frame
		_key(KEY_J, false)
		var near := INF
		var far := -INF
		var frames := 0
		for i in range(40):
			player.global_position = Vector2(STAGE_X, STAGE_Y)
			await process_frame
			if not hitbox.monitoring:
				continue
			frames += 1
			var cx: float = hitbox.position.x
			near = minf(near, cx - box.x * 0.5)
			far = maxf(far, cx + box.x * 0.5)
		var label := "facing RIGHT" if sign_x > 0 else "facing LEFT "
		if frames == 0:
			print("  %s   the window never opened" % label)
			continue
		print("  %s   open %2d frames   hitbox spans x %+.1f .. %+.1f  (%.0f x %.0f)"
			% [label, frames, near, far, box.x, box.y])
		print("                   forward reach from the player's centre: %.1f px"
			% (far if sign_x > 0 else -near))
	await _close(main)


# ------------------------------------------------------------------ part 2

## The sweep. The guard is pinned `d` px away, the player swings once, and
## the guard's health is read. No arithmetic: the engine answers.
func _sweep_reach(sign_x: int) -> void:
	var label := "RIGHT" if sign_x > 0 else "LEFT"
	print("\n--- 2 · facing %s: the furthest distance a swing still connects"
		% label)
	var opened := await _open()
	var main: Node = opened[0]
	var player: Player = opened[1]
	var guard: Guard = opened[2]

	var hits: Array[int] = []
	var gap_at_furthest := -1.0
	for d in range(SWEEP_MIN, SWEEP_MAX + 1):
		guard.health = Guard.MAX_HEALTH
		var gx := STAGE_X + float(sign_x * d)
		await _settle(player, guard, gx)
		guard.health = Guard.MAX_HEALTH
		await _turn(player, guard, gx, sign_x)
		_key(KEY_J, true)
		await process_frame
		_key(KEY_J, false)
		var connected := false
		for i in range(40):
			player.global_position = Vector2(STAGE_X, STAGE_Y)
			guard.global_position = Vector2(gx, STAGE_Y)
			guard.velocity = Vector2.ZERO
			await process_frame
			if guard.health < Guard.MAX_HEALTH:
				connected = true
				# The gap the engine actually had, not the gap this script
				# asked for. They disagreed once -- see STAGE_X -- and a
				# sweep that cannot tell is a sweep reporting its own
				# ceiling.
				gap_at_furthest = absf(guard.global_position.x
					- player.global_position.x)
				break
		if connected:
			hits.append(d)
	guard.health = Guard.MAX_HEALTH

	if hits.is_empty():
		print("  CONNECTED AT NO DISTANCE AT ALL between %d and %d px."
			% [SWEEP_MIN, SWEEP_MAX])
		print("  A swing aimed %s hits nothing. That is not a tuning number." % label)
	else:
		print("  connects at %d of %d distances tried; nearest %d px, furthest %d px"
			% [hits.size(), SWEEP_MAX - SWEEP_MIN + 1, hits[0], hits[-1]])
		print("  the gap closes at %d px (bodies are 10 px wide, so %d px of daylight)"
			% [hits[-1], hits[-1] - 10])
		if absf(gap_at_furthest - float(hits[-1])) > 1.5:
			print("  SUSPECT: at the furthest hit the measured gap was %.1f px,"
				% gap_at_furthest)
			print("  not %d. Something moved the fixture; the number above is not"
				% hits[-1])
			print("  a reach. Check the stage for walls, ledges and traps.")
		if hits[-1] >= SWEEP_MAX:
			print("  SUSPECT: the sweep never found a limit -- %d is this"
				% SWEEP_MAX)
			print("  script's ceiling, not the sword's.")
	await _close(main)


# ------------------------------------------------------------------ part 3

## What the ART claims, read out of the clip rather than eyeballed.
##
## `Blade` is a 3 x N sprite with `offset = (0, -N/2)`, so in `SwordArm`'s
## own space the blade runs from the pivot to (0, -N). The clip keys
## `SwordArm:rotation_degrees` and `SwordArm:position` across the active
## window, so the tip's position is those two tracks and one rotation.
##
## **N is read from the texture, never typed here.** It has changed twice
## on the author's verdict -- 16, then 20, then 26 -- and an audit carrying
## its own copy of a number that moves is an audit that reports the past.
## `tools/check_sword_reach.py` is what keeps the texture, `SWORD_LEN` and
## `test_swing_clip.gd`'s `BLADE_PX` agreeing.
func _blade_from_the_art() -> void:
	print("\n--- 3 · where the DRAWN blade tip goes, from player.tres")
	var lib: AnimationLibrary = load("res://animations/player.tres")
	var clip: Animation = lib.get_animation(&"swing")
	var rot := clip.find_track(^"Rig/SwordArm:rotation_degrees",
		Animation.TYPE_VALUE)
	var pos := clip.find_track(^"Rig/SwordArm:position", Animation.TYPE_VALUE)
	if rot < 0 or pos < 0:
		print("  the swing clip does not key the sword arm; nothing to read")
		return

	var sword: Texture2D = load("res://assets/sprites/sword.png")
	var tip_len := float(sword.get_height())
	print("  blade texture is %d px tall, hilt on the pivot" % sword.get_height())
	var best_x := -INF
	var best_t := 0.0
	print("     t       deg      arm        tip x    tip y")
	var t := 0.2
	while t <= 0.3334:
		var deg: float = clip.value_track_interpolate(rot, t)
		var arm: Vector2 = clip.value_track_interpolate(pos, t)
		var a := deg_to_rad(deg)
		var tip := arm + Vector2(tip_len * sin(a), -tip_len * cos(a))
		if tip.x > best_x:
			best_x = tip.x
			best_t = t
		print("  %.4f  %+7.1f  (%+5.1f,%+5.1f)  %+7.1f  %+7.1f"
			% [t, deg, arm.x, arm.y, tip.x, tip.y])
		t += 1.0 / PHYS
	print("  furthest the drawn tip reaches: %.1f px at t = %.4f" % [best_x, best_t])
	print("  (the active window is 0.200 .. 0.333; the blade sweeps from")
	print("   behind the player, up overhead, and down in front)")
