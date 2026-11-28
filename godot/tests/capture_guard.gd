extends SceneTree
## Capture driver for Assignment 9's film. Four takes, recorded from the
## running game at 3840 x 2160 through Godot's Movie Maker.
##
##   WALKER_TAKE=p godot --path godot --script res://tests/capture_guard.gd \
##       --write-movie out/frame.png --fixed-fps 60 --disable-vsync
##
## Normally invoked through `scripts/render_takes.py`, which supplies the 4K
## override Movie Maker needs and the per-driver `--quit-after` bound.
##
## [b]Every take is played, and every take runs with the debug view on.[/b]
## The overlay is turned on by pressing [b]F10[/b] through the real input map,
## the same key `README.md` gives a player — not by writing `GuardDebug.shown`.
## So the first thing each take shows is the toggle the assignment requires,
## working. Nothing here teleports the guard, writes its health, seeds its
## RNG or calls a decision function; the probe reads and the driver presses
## keys. The one thing the driver does beyond pressing keys is [i]wait[/i]
## for a position before it presses the next one, which is what a person
## playing does.
##
## [b]take p — THE DEFAULT BRANCH.[/b] The player walks out of the cone and
## stays there. The guard patrols between its posts, turning and dwelling,
## and the overlay names `Patrol RUNNING` on every tick. This is the beat
## that makes the other three mean something: the Selector reached its last
## child because the two above it failed.
##
## [b]take c — SIGHT, CHASE, STRIKE, AND THE COOLDOWN.[/b] The player walks
## back into the facing cone. Within one decision tick the deciding leaf
## changes to `MoveToPlayer`; the guard closes, strikes, and between strikes
## `Strike` returns FAILURE and the Selector above it falls through to
## `MoveToPlayer` again. Then the player outruns it and the guard goes back
## to patrolling — the recovery, which is the half of a feature that demos
## usually leave out.
##
## [b]take k — WHERE A BRANCH SITS IS A DESIGN DECISION.[/b] The player leads
## the guard east, then steps back into the first trap's detect area and out
## again. [i]The player arms the trap[/i] — its DetectArea masks layer 2 and
## the guard is on layer 3, so this is the only way it can happen. The guard
## is mid-chase with the player in plain sight, and it stops. Nothing in the
## guard says "a trap beats a player"; the order of the root Selector's
## children says it, and this take is that sentence filmed.
##
## [b]take d — R5, AND A TREE THAT STOPS.[/b] Assignment 7 measured the
## player's 0.133 s hitbox window, pinned it at three frame rates and filmed
## it, and it had never touched anything. Here it kills the guard, and the
## last thing the overlay shows is a tick counter that has stopped moving.
##
## Each take asserts its own outcome and prints CAPTURE OK only if it holds.
## A completed render is not the claim; that line is.

const MAIN := "res://game/main.tscn"

var _log: Array[String] = []
var _t := 0.0
var _probe: Probe = null


func _init() -> void:
	var take := OS.get_environment("WALKER_TAKE")
	if take == "":
		take = "p"
	if not (take in ["p", "c", "k", "d"]):
		push_error("capture_guard.gd knows takes p, c, k and d, not %s" % take)
		quit(2)
		return

	var main: Node = (load(MAIN) as PackedScene).instantiate()
	root.add_child(main)
	await process_frame

	_probe = Probe.new()
	_probe.main = main
	_probe.owner_driver = self
	root.add_child(_probe)
	await process_frame

	# Settle: both bodies spawn at y 150 and fall 36 px. A take that starts
	# measuring while they are in the air is measuring a diagonal.
	await _settle()
	# The overlay, through the real input map. Asserted below: a take whose
	# debug view never came on is not the take this film needs.
	await _tap(KEY_F10)
	await _hold(0.4)

	match take:
		"p":
			await _take_patrol()
		"c":
			await _take_chase()
		"k":
			await _take_kite()
		"d":
			await _take_sword()

	_write_log(take)
	_verdict(take)


## ---------------------------------------------------------------- take p ---
## The player leaves and the tree falls through to its last child.
##
## x ~ 0 is 128 px from POST_WEST, well outside SIGHT_PX 72, and 175 px west
## of the first trap's detect area — so nothing the player does can arm a
## trap and nothing the guard does can see them. Ten seconds is two and a bit
## full lengths of the patrol at 56 px/s over 112 px, which is three turns
## and three dwells.
func _take_patrol() -> void:
	await _leg(KEY_A, 1.3)
	await _hold(10.0)


## ---------------------------------------------------------------- take c ---
## [b]The player walks back into the cone, and then out of it again.[/b]
##
## x 150 is inside SIGHT_PX of most of the patrol and still 25 px west of
## trap 1's detect area, so this take is about `fight` and nothing else —
## the first version let the player stop at 180, armed a trap by accident,
## and filmed `survive` winning a take that was supposed to be about sight.
func _take_chase() -> void:
	await _leg(KEY_A, 1.3)
	await _hold(2.0)
	await _leg_until(KEY_D, func() -> bool:
		return _probe.player.global_position.x >= 150.0, 3.0)
	await _hold(4.2)
	await _leg(KEY_A, 1.9)
	await _hold(2.6)


## ---------------------------------------------------------------- take k ---
## [b]The money shot, and it is not scripted.[/b]
##
## The guard is chasing. The player is in plain sight, 50 px away, on the
## side the guard faces. Then a trap between them goes live and the guard
## [i]stops[/i] — and the only thing in this repository that says it should
## is the order `survive` and `fight` sit in inside `_build_tree()`.
##
## [b]The player stands WEST of trap 1 and never crosses it.[/b] The first
## version of this take ran the player east through the trap to x 252 and
## then tried to re-arm it from the far side. It failed, and the log says
## why in one line: the player's own crossing had put the trap into its
## 1.40 s cycle, and the guard walked through the 180-200 band while the
## trap was still in COOLDOWN — by 0.16 s. A fixed `_hold` before the
## trigger had eaten the window. Standing on the near side removes the
## race: the player dips 15 px east across the detect edge at x 175 and
## steps straight back, 0.36 s in all, which is inside the 0.40 s warning,
## so the spikes come up behind them and nobody is on the plate.
##
## [b]The wait is the honest part.[/b] The trigger is held until the guard is
## genuinely chasing west with the trap inside TRAP_LOOKAHEAD_PX ahead of it
## AND the trap is ARMED, because an entry while the trap is busy does
## nothing (`spike_trap.gd` R3). A fixed sleep would produce this beat on
## some runs and a guard strolling past a dead trap on others, and the take
## would still render 4K frames either way.
func _take_kite() -> void:
	# x 166 is west of the detect area's edge at 175 and inside SIGHT_PX of
	# the whole eastern half of the patrol. The guard walks away east first,
	# unaware — the player is behind its cone — turns at POST_EAST, and only
	# then sees them.
	await _leg_until(KEY_D, func() -> bool:
		return _probe.player.global_position.x >= 166.0, 2.5)
	await _wait_until(func() -> bool:
		var g: Guard = _probe.guard
		return g.facing < 0 and g.global_position.x >= 216.0 \
			and g.global_position.x <= 238.0 \
			and _probe.trap1.state == SpikeTrap.State.ARMED, 14.0)
	_probe.mark_trigger()
	await _leg(KEY_D, 0.16)
	await _leg(KEY_A, 0.20)
	await _hold(3.4)
	# Out of the cone before the resumed chase lands too many strikes. The
	# take is about the branch that won, not about killing the player.
	await _leg(KEY_A, 1.6)
	await _hold(1.2)


## ---------------------------------------------------------------- take d ---
## R5's second source, and the tick counter stopping.
##
## The player approaches from the west and swings east, which is the only
## direction the swing can do anything in — see `FRICTIONAL.md`: the Hitbox
## is a direct child of `Player` at (10, -4), `player.tres` keys only
## `Hitbox:monitoring`, and nothing mirrors it. That is Assignment 7's and it
## is left alone; this take is arranged so that it is not also a lie.
func _take_sword() -> void:
	await _leg(KEY_A, 1.0)
	await _hold(1.6)
	await _leg_until(KEY_D, func() -> bool:
		var g: float = _probe.guard.global_position.x
		var p: float = _probe.player.global_position.x
		return p < g and (g - p) <= 20.0, 4.5)
	# Three swings, 0.75 s apart — longer than the 0.600 s clip, so each one
	# is a fresh press rather than a buffered one.
	for i in range(3):
		await _tap(KEY_J)
		await _hold(0.75)
	await _hold(2.2)


## -------------------------------------------------------------- plumbing ---
func _settle() -> void:
	for i in range(90):
		if _probe.guard.is_on_floor() and _probe.player.is_on_floor():
			break
		await process_frame
		_t += root.get_process_delta_time()


## Hold a key down for a fixed time, re-pressing it EVERY frame.
##
## Godot releases every held key when the window loses focus, and a 4K take
## needs a real window for minutes — Assignment 6's BUILD-PROMPT records a
## take that came back with a sixth of the events it should have had because
## the author switched applications.
func _leg(code: Key, seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		_key(code, true)
		await process_frame
		var d := root.get_process_delta_time()
		left -= d
		_t += d
	_key(code, false)


## Hold a key until the world says to stop, or until the bound runs out.
##
## The bound is not a formality. A condition that never becomes true would
## otherwise hang a 4K render, and `--quit-after` would cut the frames
## without a word; this way the take reaches its own verdict and says FAILED.
func _leg_until(code: Key, done: Callable, bound: float) -> void:
	var left := bound
	while left > 0.0 and not done.call():
		_key(code, true)
		await process_frame
		var d := root.get_process_delta_time()
		left -= d
		_t += d
	_key(code, false)


func _wait_until(done: Callable, bound: float) -> void:
	var left := bound
	while left > 0.0 and not done.call():
		await process_frame
		var d := root.get_process_delta_time()
		left -= d
		_t += d


func _hold(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		await process_frame
		var d := root.get_process_delta_time()
		left -= d
		_t += d


func _tap(code: Key) -> void:
	_key(code, true)
	await process_frame
	_t += root.get_process_delta_time()
	_key(code, false)
	await process_frame
	_t += root.get_process_delta_time()


func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## Samples on the PHYSICS tick, after the guard, and writes nothing.
##
## On the physics tick because that is the clock the guard decides on: a
## probe on `_process` reads a half-written frame, which is the mistake
## `player_anim.gd`'s header records costing Assignment 7 a day.
class Probe:
	extends Node

	## The composites. Everything else in a trace is a leaf and the LAST
	## leaf is the one that decided — the same rule `guard_debug.gd`
	## draws by, written once so the film's assertions and the film's
	## overlay cannot drift apart. It lives in here rather than on the
	## script because an inner class cannot see the outer script's
	## constants and this script has no `class_name` to qualify them with.
	const COMPOSITES := ["root", "survive", "fight", "engage", "in range"]

	static func deciding_leaf(trace: PackedStringArray) -> String:
		for i in range(trace.size() - 1, -1, -1):
			if not (trace[i] in COMPOSITES):
				return trace[i]
		return ""

	var main: Node = null
	var owner_driver: SceneTree = null

	var guard: Guard = null
	var player: Player = null
	var trap1: SpikeTrap = null

	## One row per DECISION, not per frame. 10 a second, not 60.
	var ticks: Array[Dictionary] = []
	var frames := 0
	var turns := 0
	var overlay_frames := 0
	var guard_hp_low := 99
	var player_hp_low := 99
	var trigger_tick := -1
	## Frame-level, because a dead guard STOPS DECIDING: the last row it
	## ever appends still says hp 3, so no decision row can carry the
	## death. The first version of take d looked for a row with hp 0 and
	## would have reported FAILED on a take that worked perfectly.
	var died_frame := -1
	var decisions_at_death := -1
	var decisions_after_death := 0

	var _last_decisions := -1
	var _last_facing := 0
	var _debug: Node2D = null

	func _ready() -> void:
		process_priority = 2000
		if "process_physics_priority" in self:
			set("process_physics_priority", 2000)
		guard = main.get_node(^"Guard") as Guard
		player = main.get_node(^"Player") as Player
		trap1 = main.get_node(^"Traps/SpikeTrap1") as SpikeTrap
		_debug = guard.get_node_or_null(^"Debug") as Node2D
		_last_facing = guard.facing

	## Called by the driver the frame before it arms the trap on purpose, so
	## the verdict can tell the deliberate window from the one the player
	## walked through on the way east.
	func mark_trigger() -> void:
		trigger_tick = ticks.size()

	func _physics_process(_delta: float) -> void:
		frames += 1
		if _debug != null and _debug.visible:
			overlay_frames += 1
		guard_hp_low = mini(guard_hp_low, guard.health)
		player_hp_low = mini(player_hp_low, player.health)
		if guard.health == 0 and died_frame < 0:
			died_frame = frames
			decisions_at_death = guard.decisions
		if died_frame >= 0:
			decisions_after_death = guard.decisions - decisions_at_death
		if guard.facing != _last_facing:
			turns += 1
			_last_facing = guard.facing

		if guard.decisions == _last_decisions:
			return
		_last_decisions = guard.decisions
		var leaf := Probe.deciding_leaf(guard.bt_trace)
		var row := {
			"t": snappedf(owner_driver.elapsed(), 0.001),
			"tick": guard.decisions,
			"leaf": leaf,
			"status": int(guard.bt_status.get(StringName(leaf), -1)),
			"trace": ",".join(guard.bt_trace),
			"sight": int(guard.bt_status.get(&"PlayerInSight", -1)),
			"armed": int(guard.bt_status.get(&"ArmedTrapAhead", -1)),
			"guard_x": snappedf(guard.global_position.x, 0.01),
			"player_x": snappedf(player.global_position.x, 0.01),
			"facing": guard.facing,
			"guard_hp": guard.health,
			"player_hp": player.health,
			"trap1": int(trap1.state),
			"overlay": _debug != null and _debug.visible,
		}
		ticks.append(row)
		owner_driver.record(row)


func elapsed() -> float:
	return _t


func record(row: Dictionary) -> void:
	_log.append(JSON.stringify(row))


func _write_log(take: String) -> void:
	var dir := OS.get_environment("WALKER_LOG_DIR")
	if dir == "":
		return
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir.path_join("take-%s-inputs.jsonl" % take)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("could not write the take log to " + dir)
		return
	f.store_string("\n".join(_log) + "\n")
	f.close()
	print("  log: %s  (%d decisions)" % [path, _log.size()])


# ----------------------------------------------------------------- verdict --

func _count(leaf: String) -> int:
	var n := 0
	for row in _probe.ticks:
		if row["leaf"] == leaf:
			n += 1
	return n


func _ok_status(value: int) -> bool:
	return value == BTNode.Status.SUCCESS


func _verdict(take: String) -> void:
	var rows := _probe.ticks
	var total := rows.size()
	print("  frames sampled      : %d" % _probe.frames)
	print("  decisions           : %d" % total)
	print("  overlay frames      : %d of %d" % [_probe.overlay_frames, _probe.frames])
	print("  turns               : %d" % _probe.turns)
	print("  leaves              : Patrol %d  MoveToPlayer %d  Strike %d  KeepClear %d"
		% [_count("Patrol"), _count("MoveToPlayer"), _count("Strike"),
			_count("KeepClear")])
	print("  guard hp low        : %d" % _probe.guard_hp_low)
	print("  player hp low       : %d" % _probe.player_hp_low)

	# The overlay is the assignment's requirement and every take carries it.
	# Checked before the take's own question, because a take that filmed the
	# right behaviour with the debug view off is not this film's take.
	var overlay_ok := _probe.overlay_frames > int(float(_probe.frames) * 0.8)
	var ok := false
	var why := ""

	match take:
		"p":
			var patrol := _count("Patrol")
			var sighted := 0
			var armed := 0
			for row in rows:
				if _ok_status(row["sight"]):
					sighted += 1
				if _ok_status(row["armed"]):
					armed += 1
			ok = total >= 90 and patrol >= int(float(total) * 0.95) \
				and sighted == 0 and armed == 0 and _probe.turns >= 2 \
				and _probe.guard_hp_low == Guard.MAX_HEALTH
			why = "%d of %d decisions were Patrol, %d turns, sight %d, armed %d, hp %d" \
				% [patrol, total, _probe.turns, sighted, armed, _probe.guard_hp_low]
		"c":
			# Sight, the chase, the strike, and the guard giving up again.
			var sighted := 0
			var armed := 0
			for row in rows:
				if _ok_status(row["sight"]):
					sighted += 1
				if _ok_status(row["armed"]):
					armed += 1
			var tail_patrol := 0
			for i in range(maxi(total - 8, 0), total):
				if rows[i]["leaf"] == "Patrol":
					tail_patrol += 1
			ok = sighted >= 5 and _count("MoveToPlayer") >= 3 \
				and _count("Strike") >= 1 and armed == 0 \
				and _probe.player_hp_low <= Player.MAX_HEALTH - 2 \
				and _probe.player_hp_low > 0 and tail_patrol >= 5
			why = "sight on %d ticks, %d MoveToPlayer, %d Strike, player %d -> %d, %d of the last 8 back on Patrol" \
				% [sighted, _count("MoveToPlayer"), _count("Strike"),
					Player.MAX_HEALTH, _probe.player_hp_low, tail_patrol]
		"k":
			# The one tick that is the whole take: the deciding leaf becomes
			# KeepClear with ArmedTrapAhead SUCCESS, the tick before it was a
			# fight leaf with PlayerInSight SUCCESS, and the player has not
			# moved between the two. The tree never asks both questions on
			# one tick — the Selector stops at `survive` — so the claim has
			# to be made across the pair, and that IS the lesson.
			var hit := -1
			for i in range(maxi(_probe.trigger_tick, 1), total):
				if rows[i]["leaf"] != "KeepClear" or not _ok_status(rows[i]["armed"]):
					continue
				var before: Dictionary = rows[i - 1]
				if not _ok_status(before["sight"]):
					continue
				if not (before["leaf"] in ["MoveToPlayer", "Strike"]):
					continue
				# The strong form of the claim: on the very tick the guard
				# held, the player was STILL VISIBLE by the guard's own rule —
				# inside SIGHT_PX and on the side it faces. The tree simply
				# never asked, because the Selector stopped at `survive`.
				# `_player_in_sight` is distance plus a side test and both
				# bodies are on the floor at y 186, so dx is the distance.
				var dx: float = float(rows[i]["player_x"]) - float(rows[i]["guard_x"])
				if absf(dx) > Guard.SIGHT_PX or dx * float(rows[i]["facing"]) < 0.0:
					continue
				hit = i
				break
			var unhurt := false
			var resumed := false
			if hit >= 0:
				var hp_at: int = rows[hit]["guard_hp"]
				unhurt = true
				for i in range(hit, mini(hit + 20, total)):
					if int(rows[i]["guard_hp"]) < hp_at:
						unhurt = false
				for i in range(hit, total):
					if rows[i]["leaf"] in ["MoveToPlayer", "Strike"]:
						resumed = true
			ok = hit >= 0 and unhurt and resumed and _probe.guard_hp_low > 0 \
				and _probe.player_hp_low > 0 and _count("KeepClear") >= 3
			if hit >= 0:
				why = ("tick %d: %s(sight) -> KeepClear(armed) with the player "
					+ "%.0f px away and still inside the cone; unhurt %s; "
					+ "resumed %s; %d KeepClear ticks") \
					% [rows[hit]["tick"], rows[hit - 1]["leaf"],
						absf(float(rows[hit]["player_x"])
							- float(rows[hit]["guard_x"])),
						unhurt, resumed, _count("KeepClear")]
			else:
				why = "no tick had KeepClear decide with the player in sight on the tick before"
		"d":
			# The guard died, the player did not, the chase really happened,
			# and the tree STOPPED — measured as decisions taken after the
			# health reached zero, over at least a second of frames, so that
			# "it stopped" is not just "the take ended".
			var after_frames := 0
			if _probe.died_frame >= 0:
				after_frames = _probe.frames - _probe.died_frame
			ok = _probe.died_frame >= 0 and _probe.player_hp_low > 0 \
				and _probe.decisions_after_death == 0 and after_frames >= 60 \
				and _count("MoveToPlayer") >= 2
			why = "guard %d -> 0 at frame %d, player %d -> %d, %d decisions in the %d frames after" \
				% [Guard.MAX_HEALTH, _probe.died_frame, Player.MAX_HEALTH,
					_probe.player_hp_low, _probe.decisions_after_death, after_frames]

	if not overlay_ok:
		print("CAPTURE FAILED  take %s: the debug view was on for only %d of %d frames"
			% [take, _probe.overlay_frames, _probe.frames])
		quit(1)
		return
	if ok:
		print("CAPTURE OK  take %s: %s" % [take, why])
		quit(0)
	else:
		print("CAPTURE FAILED  take %s: %s" % [take, why])
		quit(1)
