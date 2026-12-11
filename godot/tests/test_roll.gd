extends SceneTree
## Assignment 10 — the roll, and the i-frame window that is the point of it.
##
##   ./scripts/run-test.sh test_roll.gd 60      (also 30 and 144)
##
## **Why this verb and not another.** The design document decides it twice:
## §7.2's input table gives `Dodge` as "roll with invincibility frames", and
## §7.4 says floor one is the floor that teaches it. §7.6 makes roll timing
## the first of the five things a good player is good at. `CHANGE-BRIEF.md`
## §5 row 9 had dropped it, giving as the reason that "a new player state
## invalidates `test_swing_edges.gd`'s 60 checks"; §8 of the same brief says
## the author may overrule that row, and they did. **The reason turned out
## to be false as well: that suite is 67 checks and all 67 still pass.**
##
## **The claim under test is §10's, and it is a claim about architecture:**
##
## > The roll state owns the i-frame timer, so invulnerability cannot leak
## > into another state. [...] attacker and victim never share a collision
## > layer, so i-frames are one property on one node and not a special case
## > written into every enemy.
##
## Section B tests the first sentence by sampling every frame of a roll and
## comparing the window against the constants rather than against a recorded
## frame number. Section E tests the second with an attacker that does not
## exist in the game: a bare `Area2D` masking layer 2, which is all any
## future enemy has to be for this to work on it.
##
## **The test contract is kept.** This file reads `player.health`,
## `player.velocity`, `player.global_position`, `player.collision_layer`,
## `player.facing` and the public roll surface (`is_rolling`, `invulnerable`,
## `roll_elapsed`, `roll_progress`, `can_roll`, `roll_count`). The player is
## driven through `Input.parse_input_event` -- never by calling
## `_start_roll`. `take_damage` is called in section G only, where killing
## the player is the subject.
##
## **Two clocks, and this suite needs both.**
##
## *Durations* -- how long a roll lasts, how long to wait for a trap -- are
## game seconds, accumulated from [method Node.get_process_delta_time].
## `test_floor_exit.gd` learned that at 144 fps the hard way: the wrapper
## pins `--fixed-fps`, which is the MAIN LOOP, and
## `Engine.physics_ticks_per_second` is 60 at every rate.
##
## *Samples* -- the window, the layer, what an attacker can see -- are
## PHYSICS frames, stepped with [method Engine.get_physics_frames]. At 144
## fps a main-loop iteration often contains no physics step at all, so a
## loop that samples per iteration reads the same physics frame two or three
## times, and a key tapped inside one of those gaps is never pressed on any
## physics frame at all. The first version of this suite did exactly that:
## section C's roll silently never started at 144 and the suite reported
## "the window never opened" for a window that works.

const PLAYER := "res://features/player/player.tscn"
const TRAP := "res://features/traps/spike_trap.tscn"

const FLOOR_TOP_Y := 200.0
const PLAYER_HALF_H := 14.0        # player.tscn's body box is 10 x 28
## Where a standing player's origin sits. Written out rather than read off
## the player, because a test that derives its expectation from the thing
## under test asserts nothing.
const STAND_Y := FLOOR_TOP_Y - PLAYER_HALF_H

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


func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## Steps whole PHYSICS frames, whatever the main loop is pinned to.
func _advance(frames := 1) -> void:
	var target := Engine.get_physics_frames() + frames
	while Engine.get_physics_frames() < target:
		await process_frame


## One physics frame of "just pressed", which is all `_physics_process`
## reads. Held across the gap at 144 fps rather than across one iteration.
func _tap(code: Key) -> void:
	_key(code, true)
	await _advance(1)
	_key(code, false)


func _settle(seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		await process_frame
		t += root.get_process_delta_time()


## A floor, a player, and nothing else unless asked. Hand-built like every
## other test world here: `main.tscn` carries a guard, a door and three
## traps, none of which this file is about.
func _world(with_trap := false) -> Dictionary:
	var w := Node2D.new()

	var ground := StaticBody2D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	ground.position = Vector2(480, FLOOR_TOP_Y + 80.0)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(960, 160)
	shape.shape = rect
	ground.add_child(shape)
	w.add_child(ground)

	var player: Player = load(PLAYER).instantiate()
	player.position = Vector2(300, STAND_Y - 4.0)
	w.add_child(player)

	var trap: Node = null
	if with_trap:
		trap = load(TRAP).instantiate()
		(trap as Node2D).position = Vector2(400, FLOOR_TOP_Y)
		w.add_child(trap)

	root.add_child(w)
	await process_frame
	await process_frame
	return {&"world": w, &"player": player, &"trap": trap}


func _close(w: Node) -> void:
	_key(KEY_K, false)
	_key(KEY_D, false)
	_key(KEY_A, false)
	w.queue_free()
	await process_frame


func _init() -> void:
	await process_frame
	print("=== A · the roll is a verb, and it commits ===")
	await _section_commits()
	print("\n=== B · the window is where the constants say, and nowhere else ===")
	await _section_window()
	print("\n=== C · the window IS the collision layer ===")
	await _section_layer()
	print("\n=== D · a real spike trap cannot hit a rolling player ===")
	await _section_trap()
	print("\n=== E · and neither can an attacker nobody has written yet ===")
	await _section_any_attacker()
	print("\n=== F · direction, distance, and the cooldown ===")
	await _section_travel()
	print("\n=== G · dying inside the window closes it ===")
	await _section_death()
	print("\n=== H · what it looks like ===")
	await _section_drawing()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


# ---------------------------------------------------------------- section A

func _section_commits() -> void:
	var g := await _world()
	var player: Player = g[&"player"]
	await _settle(0.3)

	_check("a grounded player can roll", player.can_roll())
	_check("and is not rolling yet", not player.is_rolling())
	_check("nor invulnerable", not player.invulnerable)

	await _tap(KEY_K)
	_check("the roll key starts a roll", player.is_rolling())
	_check("and counts it", player.roll_count == 1, "%d" % player.roll_count)
	_check("the roll cannot be started again while it runs",
		not player.can_roll())

	# Every input that could plausibly cancel it, pressed during it.
	await _tap(KEY_K)
	await _tap(KEY_SPACE)
	await _tap(KEY_J)
	_check("a second roll key does not restart it", player.roll_count == 1,
		"%d rolls" % player.roll_count)
	_check("jump does not cancel it", player.is_rolling())
	_check("and does not lift the player off the floor",
		is_zero_approx(player.velocity.y) or player.is_on_floor(),
		"vy %.1f" % player.velocity.y)
	_check("attack does not cancel it", player.is_rolling())
	_check("and no swing started underneath it", not player.is_swinging())

	# The facing is the commitment that matters, same as the swing's.
	var face0 := player.facing
	_key(KEY_A, true)
	await _settle(0.1)
	_key(KEY_A, false)
	_check("holding the opposite direction does not turn a roll",
		player.facing == face0, "%d -> %d" % [face0, player.facing])

	# Not timed here: the probes above each cost frames, so a clock started
	# at this line measures what is LEFT of the roll, not the roll. The
	# first version of this suite did exactly that and reported 0.150 s for
	# a 0.300 s roll -- a green-looking failure in the other direction, and
	# the kind this file exists to not ship. Section B times a clean one.
	var t := 0.0
	while player.is_rolling() and t < 1.0:
		await _advance(1)
		t += 1.0 / float(Engine.physics_ticks_per_second)
	_check("the roll ends on its own", not player.is_rolling())
	_check("and the window is shut", not player.invulnerable)
	_check("the cooldown blocks an immediate second roll",
		not player.can_roll())
	await _close(g[&"world"])


# ---------------------------------------------------------------- section B

func _section_window() -> void:
	var g := await _world()
	var player: Player = g[&"player"]
	await _settle(0.3)
	await _tap(KEY_K)

	# Every frame of the roll, as a pair. Comparing the pairs against the
	# constants makes this assertion rate-independent by construction: it
	# never says "on frame 7", only "whenever the clock reads t".
	var disagreements := 0
	var first_bad := ""
	var seen_open := 0
	var seen_shut := 0
	var earliest_open := 99.0
	var latest_open := -1.0
	# **Counted off the engine's physics clock, not off this loop.** At 30 fps
	# one main-loop iteration runs TWO physics steps, so `_advance(1)` lands
	# two frames on and a duration summed per sample is half the real one.
	# The first version did that and reported 0.150 s for a 0.300 s roll --
	# green at 60 and 144, red only at 30, which is why 30 is in the sweep.
	var f0 := Engine.get_physics_frames()
	while player.is_rolling():
		var t: float = player.roll_elapsed()
		var want: bool = t >= Player.IFRAME_FROM and t < Player.IFRAME_TO
		if player.invulnerable != want:
			disagreements += 1
			if first_bad == "":
				first_bad = "t %.4f: is %s, want %s" % [
					t, player.invulnerable, want]
		if player.invulnerable:
			seen_open += 1
			earliest_open = minf(earliest_open, t)
			latest_open = maxf(latest_open, t)
		else:
			seen_shut += 1
		await _advance(1)

	_check("the window agrees with the constants on every frame of the roll",
		disagreements == 0, first_bad if first_bad != "" else "%d samples"
			% (seen_open + seen_shut))
	var ran := float(Engine.get_physics_frames() - f0) \
		/ float(Engine.physics_ticks_per_second)
	_check("a clean roll runs for about ROLL_SECONDS",
		absf(ran - Player.ROLL_SECONDS) <= 2.0 / 60.0,
		"%.3f s over %d physics frames, want %.3f"
			% [ran, Engine.get_physics_frames() - f0, Player.ROLL_SECONDS])
	_check("the window actually opened", seen_open > 0,
		"%d frames open" % seen_open)
	_check("and it is not the whole roll -- there is startup and recovery",
		seen_shut > 0, "%d frames shut" % seen_shut)
	_check("nothing is invulnerable before IFRAME_FROM",
		earliest_open >= Player.IFRAME_FROM,
		"earliest %.4f, from %.4f" % [earliest_open, Player.IFRAME_FROM])
	_check("nor at or after IFRAME_TO", latest_open < Player.IFRAME_TO,
		"latest %.4f, to %.4f" % [latest_open, Player.IFRAME_TO])
	# SAMPLES, not physics frames: at 30 fps this loop sees every second
	# physics frame, because one iteration of the main loop steps two. The
	# window assertion above still holds on every frame it sees, and the
	# duration above is read off the engine's own counter instead.
	_note("window open on %d of %d samples (%d physics frames of roll)"
		% [seen_open, seen_open + seen_shut,
			Engine.get_physics_frames() - f0])

	# §10's sentence, tested as written: it cannot leak into another state.
	_check("out of the roll, `invulnerable` is false", not player.invulnerable)
	_check("and `roll_elapsed` refuses to answer",
		player.roll_elapsed() < 0.0, "%.2f" % player.roll_elapsed())
	await _settle(0.5)
	_check("still false half a second later", not player.invulnerable)

	# **§10's sentence enumerated.** "Invulnerability cannot leak into
	# another state" is a claim about every other state, so every other
	# state is entered and asked. A survivor is recorded with this: a
	# mutation that DELETES the `action != ROLL` guard from `invulnerable`
	# is not caught, because `_end_roll` and `take_damage` both zero the
	# clock as well, and a zeroed clock reads 0.300 s -- past IFRAME_TO.
	# The property is over-determined, which is the shape §10 asks for; the
	# suite cannot tell the two guards apart and this comment says so
	# rather than an assertion pretending otherwise.
	_key(KEY_D, true)
	await _advance(4)
	_check("running is not invulnerable",
		absf(player.velocity.x) > Player.MOVING_EPS and not player.invulnerable)
	_key(KEY_D, false)

	await _tap(KEY_SPACE)
	await _advance(4)
	_check("airborne is not invulnerable",
		not player.is_on_floor() and not player.invulnerable)
	while not player.is_on_floor():
		await _advance(1)

	await _tap(KEY_J)
	await _advance(2)
	_check("swinging is not invulnerable",
		player.is_swinging() and not player.invulnerable)
	while player.is_swinging():
		await _advance(1)

	await _tap(KEY_K)
	while player.is_rolling():
		await _advance(1)
	_check("the cooldown after a roll is not invulnerable",
		not player.can_roll() and not player.invulnerable)

	await _settle(Player.ROLL_COOLDOWN + 0.1)
	player.take_damage(Player.MAX_HEALTH)
	await _advance(2)
	_check("and neither is being dead",
		player.health == 0 and not player.invulnerable)
	await _close(g[&"world"])


# ---------------------------------------------------------------- section C

func _section_layer() -> void:
	var g := await _world()
	var player: Player = g[&"player"]
	var base := player.collision_layer
	var mask0 := player.collision_mask
	await _settle(0.3)

	_check("the player ships on the Player layer", (base & 2) != 0,
		"layer %d" % base)
	await _tap(KEY_K)

	var mismatches := 0
	var mask_changed := 0
	var off_frames := 0
	while player.is_rolling():
		var want_off: bool = player.invulnerable
		var is_off: bool = (player.collision_layer & 2) == 0
		if is_off != want_off:
			mismatches += 1
		if is_off:
			off_frames += 1
		if player.collision_mask != mask0:
			mask_changed += 1
		await _advance(1)

	_check("the Player bit is off exactly while the window is open",
		mismatches == 0, "%d mismatched frames" % mismatches)
	_check("and it was off for some of them", off_frames > 0,
		"%d frames" % off_frames)
	_check("`collision_mask` is never touched -- a rolling player still "
		+ "falls and is still stopped by walls", mask_changed == 0,
		"%d frames changed" % mask_changed)
	_check("the layer is back the frame the roll ends",
		player.collision_layer == base,
		"%d -> %d" % [base, player.collision_layer])
	await _close(g[&"world"])


# ---------------------------------------------------------------- section D

func _section_trap() -> void:
	# The control first: the same walk, the same trap, no roll. Without it
	# "took no damage" is also what a trap that never fired looks like.
	var g := await _world(true)
	var player: Player = g[&"player"]
	var trap: SpikeTrap = g[&"trap"]
	await _settle(0.3)

	player.global_position = Vector2(400, STAND_Y)
	var hp0 := player.health
	var t := 0.0
	while trap.state != SpikeTrap.State.FIRING and t < 2.0:
		await process_frame
		t += root.get_process_delta_time()
	await process_frame
	_check("standing on a trap, it fires", t < 2.0, "%.2f s" % t)
	_check("and it hurts", player.health == hp0 - 1,
		"%d -> %d" % [hp0, player.health])
	await _close(g[&"world"])

	# Now the same thing, rolled through. The trap damages on the ONE frame
	# it enters FIRING -- `spike_trap.gd` walks `HurtArea`'s overlapping
	# bodies there and nowhere else -- so this is a single-frame test and
	# `warning_remaining()` is a public clock to aim at.
	g = await _world(true)
	player = g[&"player"]
	trap = g[&"trap"]
	await _settle(0.3)
	player.global_position = Vector2(400, STAND_Y)
	hp0 = player.health

	t = 0.0
	var rolled := false
	var fired_while_open := false
	var fire_t := -1.0
	while t < 3.0:
		if not rolled and trap.state == SpikeTrap.State.WARNING \
				and trap.warning_remaining() <= 0.15:
			# Fire lands 0.15 s into a roll whose window is 0.05 .. 0.25.
			await _tap(KEY_K)
			rolled = true
			t += root.get_process_delta_time()
			continue
		if rolled and trap.state == SpikeTrap.State.FIRING and fire_t < 0.0:
			fire_t = player.roll_elapsed()
			fired_while_open = player.invulnerable
		await process_frame
		t += root.get_process_delta_time()
		if fire_t >= 0.0 and not player.is_rolling():
			break

	_check("the roll was timed into the trap's one damaging frame",
		fired_while_open, "fired at roll t %.3f, window %.3f .. %.3f"
			% [fire_t, Player.IFRAME_FROM, Player.IFRAME_TO])
	_check("and the trap did not hurt the player", player.health == hp0,
		"%d -> %d" % [hp0, player.health])
	_note("the trap fired %.3f s into the roll" % fire_t)
	await _close(g[&"world"])


# ---------------------------------------------------------------- section E

func _section_any_attacker() -> void:
	var g := await _world()
	var player: Player = g[&"player"]
	await _settle(0.3)

	# An attacker that does not exist in this game: a bare Area2D masking
	# layer 2, which is all `spike_trap.gd`'s HurtArea and `guard.gd`'s
	# Attack are, and all any future one has to be. If i-frames were written
	# into the guard, this would see the player throughout.
	var attacker := Area2D.new()
	attacker.collision_layer = 0
	attacker.collision_mask = 2
	attacker.monitoring = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(60, 60)
	shape.shape = rect
	attacker.add_child(shape)
	(g[&"world"] as Node).add_child(attacker)
	attacker.global_position = player.global_position
	await _advance(3)

	_check("the synthetic attacker sees a standing player",
		attacker.overlaps_body(player))

	# **An `Area2D` publishes its overlap list at the end of a physics step,
	# so the frame the player's layer CHANGES on is ambiguous**: the area
	# may still be answering from before the change. That is not a bug to
	# assert around, it is a property of the window -- the effective
	# i-frames are one physics frame shorter at each end than the constants
	# say -- so the lag is measured and bounded instead of hidden. The
	# 0.050 s of margin at each end of the window is six times this.
	await _tap(KEY_K)
	var prev_open := false
	var seen_while_open := 0
	var missed_while_open := 0
	var seen_while_shut := 0
	var lag_frames := 0
	while player.is_rolling():
		attacker.global_position = player.global_position
		await _advance(1)
		# Both read AFTER the frame, so they describe the same physics step.
		# Reading `invulnerable` before it and the overlap after it compares
		# two different steps, which is a second lag on top of the real one.
		var open: bool = player.invulnerable
		var seen: bool = attacker.overlaps_body(player)
		if open and prev_open:
			if seen:
				seen_while_open += 1
			else:
				missed_while_open += 1
		elif open and not prev_open:
			if seen:
				lag_frames += 1
		elif seen:
			seen_while_shut += 1
		prev_open = open

	_check("it cannot see the player on any settled frame of the window",
		seen_while_open == 0, "%d frames seen" % seen_while_open)
	_check("and it did look", missed_while_open > 0,
		"%d frames looked and missed" % missed_while_open)
	_check("the area lags the layer by at most one frame", lag_frames <= 1,
		"%d frames" % lag_frames)
	_check("it sees the player again outside the window",
		seen_while_shut > 0, "%d frames" % seen_while_shut)
	_note("the attacker's overlap list lagged the layer by %d frame(s)"
		% lag_frames)

	attacker.global_position = player.global_position
	await _advance(3)
	_check("and once the roll is over", attacker.overlaps_body(player))
	await _close(g[&"world"])


# ---------------------------------------------------------------- section F

func _section_travel() -> void:
	var g := await _world()
	var player: Player = g[&"player"]
	await _settle(0.3)

	# Facing right by default; roll with nothing held.
	var x0 := player.global_position.x
	await _tap(KEY_K)
	var dir_face := player.facing
	while player.is_rolling():
		await _advance(1)
	var travelled: float = player.global_position.x - x0
	_check("with nothing held, the roll goes the way the player faces",
		signf(travelled) == signf(float(dir_face)),
		"moved %.1f, facing %d" % [travelled, dir_face])
	_check("and covers about ROLL_SPEED x ROLL_SECONDS",
		absf(absf(travelled) - Player.ROLL_SPEED * Player.ROLL_SECONDS) < 6.0,
		"%.1f px, want %.1f"
			% [travelled, Player.ROLL_SPEED * Player.ROLL_SECONDS])
	_note("one roll covered %.1f px" % travelled)

	# Held direction wins, and the facing follows it.
	await _settle(Player.ROLL_COOLDOWN + 0.1)
	_check("the cooldown has expired", player.can_roll())
	x0 = player.global_position.x
	_key(KEY_A, true)
	await _tap(KEY_K)
	_check("a held direction turns the player into the roll",
		player.facing == -1, "facing %d" % player.facing)
	while player.is_rolling():
		await _advance(1)
	_key(KEY_A, false)
	_check("and the roll went that way",
		player.global_position.x < x0,
		"%.1f -> %.1f" % [x0, player.global_position.x])

	# Rolling must not be a faster walk. Measured, not asserted in prose.
	var cycle := Player.ROLL_SECONDS + Player.ROLL_COOLDOWN
	var roll_rate := Player.ROLL_SPEED * Player.ROLL_SECONDS / cycle
	_check("chained rolls are no faster than walking",
		roll_rate <= Player.SPEED,
		"%.1f px/s chained vs %.1f walking" % [roll_rate, Player.SPEED])
	_note("roll-then-wait averages %.1f px/s; walking is %.1f"
		% [roll_rate, Player.SPEED])

	# Airborne: the document gives floor one one defensive verb to teach.
	await _settle(Player.ROLL_COOLDOWN + 0.1)
	await _tap(KEY_SPACE)
	await _settle(0.1)
	_check("in the air the player cannot roll",
		not player.is_on_floor() and not player.can_roll(),
		"on floor %s" % player.is_on_floor())
	await _close(g[&"world"])


# ---------------------------------------------------------------- section G

func _section_death() -> void:
	var g := await _world()
	var player: Player = g[&"player"]
	var base := player.collision_layer
	await _settle(0.3)
	await _tap(KEY_K)
	while not player.invulnerable:
		await _advance(1)

	_check("mid-roll, the window is open", player.invulnerable)
	_check("and the player is off the layer",
		(player.collision_layer & 2) == 0)

	# `take_damage` is the only method called in this suite, and killing the
	# player is the subject here. It does NOT check `invulnerable` -- see
	# `_apply_invulnerability`'s header for why there is one mechanism and
	# not two -- so this reaches through, which is what makes it a test.
	player.take_damage(Player.MAX_HEALTH)
	await _advance(1)

	_check("death ends the roll", not player.is_rolling())
	_check("and the window with it", not player.invulnerable)
	_check("invulnerability cannot outlive the player who was inside it",
		player.collision_layer == base,
		"%d -> %d" % [base, player.collision_layer])
	_check("a dead player cannot roll", not player.can_roll())
	await _tap(KEY_K)
	_check("and pressing the key does nothing", not player.is_rolling())
	await _close(g[&"world"])


# ---------------------------------------------------------------- section H

func _section_drawing() -> void:
	var g := await _world()
	var player: Player = g[&"player"]
	var rig: Node2D = player.get_node(^"Rig")
	var blade: Sprite2D = player.get_node(^"Rig/SwordArm/Blade")
	var ap: AnimationPlayer = player.get_node(^"AnimationPlayer")
	var legs: AnimationPlayer = player.get_node(^"LegAnim")
	await _settle(0.3)

	_check("standing, the rig is upright", is_zero_approx(rig.rotation),
		"%.4f" % rig.rotation)
	await _tap(KEY_K)

	var max_turn := 0.0
	var blade_seen := false
	var swing_seen := false
	var legs_planted := 0
	var frames := 0
	while player.is_rolling():
		max_turn = maxf(max_turn, absf(rig.rotation))
		if blade.visible:
			blade_seen = true
		if ap.current_animation == "swing":
			swing_seen = true
		if legs.current_animation == "legs_planted":
			legs_planted += 1
		frames += 1
		await _advance(1)

	_check("the rig turns most of a full revolution",
		max_turn > TAU * 0.8, "%.2f rad of %.2f" % [max_turn, TAU])
	_check("and comes back upright", is_zero_approx(rig.rotation),
		"%.4f" % rig.rotation)
	_check("the blade never appears -- a roll is not a swing",
		not blade_seen)
	_check("and the swing clip never plays", not swing_seen)
	_check("the legs are drawn throughout", legs_planted == frames,
		"%d of %d frames" % [legs_planted, frames])
	_note("the rig turned %.2f rad over %d frames" % [max_turn, frames])
	await _close(g[&"world"])
