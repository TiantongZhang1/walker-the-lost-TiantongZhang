#!/usr/bin/env python3
"""The three exercise checks, as one string each.

Imported by `scripts/build_teach_projects.py`, which writes each of them
into BOTH projects unchanged and then asserts the two copies are identical
byte for byte. An exercise graded against two different questions is not an
exercise.

Each check:
  * drives the arena through the real loop — no check calls a tick(), a
    condition or an action directly;
  * prints one PASS/FAIL line per assertion;
  * exits 1 on any failure;
  * prints, on failure, the message `CHANGE-BRIEF.md` §6 specifies, phrased
    to send the learner to the thing that is wrong rather than to the line
    that noticed.
"""

HARNESS = '''extends SceneTree

const ARENA := "res://arena.tscn"
const TICK := Guard.DECISION_FRAMES

var _checks := 0
var _failures := 0


func _check(label: String, ok: bool, teach := "") -> void:
	_checks += 1
	print("PASS  " if ok else "FAIL  ", label)
	if not ok:
		_failures += 1
		if teach != "":
			for line in teach.split("\\n"):
				print("      " + line)


func _open() -> Array:
	var arena: Node = load(ARENA).instantiate()
	root.add_child(arena)
	await process_frame
	await process_frame
	return [arena, arena.get_node(^"Guard") as Guard,
		arena.get_node(^"Target") as Target,
		arena.get_node(^"Hazard") as Hazard]


func _close(arena: Node) -> void:
	arena.queue_free()
	await process_frame


func _settle(guard: Guard) -> void:
	for i in range(60):
		if guard.is_on_floor():
			return
		await process_frame


func _done() -> void:
	print("\\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)
'''


E1 = HARNESS + '''

## EXERCISE E1 — what a composite does with its children's statuses.
##
##   GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_composites.gd 60
##   GODOT_PROJECT=teach/starter  ./scripts/run-test.sh test_e1_composites.gd 60
##
## The observable property of a composite is that IT STOPS. A Sequence stops
## at the first child that is not SUCCESS; a Selector stops at the first
## child that is not FAILURE. Both of those are visible in the trace, and
## one of them is visible in where the guard is standing.

const WHY_SELECTOR := """A Selector must STOP at the first child that does not FAIL.
Here the hazard branch answered, and the trace shows Patrol ran anyway —
so every branch in the tree is acting on the same tick and the last one
to write _move_dir wins. Return the child's status as soon as it is not
FAILURE, instead of running them all."""

const WHY_SEQUENCE := """HazardAhead returned FAILURE, but the sequence still ran its action.
Check where Sequence.tick() returns the child's status."""

const WHY_MOVED := """The guard moved while a hazard in front of it was live.
Both branches of the tree are correct on their own. With the composites
returning SUCCESS whatever their children say, `survive` holds the guard
still and then `Patrol` moves it again on the same tick, because nothing
stopped the Selector from asking."""


func _init() -> void:
	await process_frame

	# --- 1. a Sequence stops at a FAILURE ---------------------------------
	# No live hazard, target far away: HazardAhead FAILS, so KeepClear
	# must never run.
	var opened := await _open()
	var arena: Node = opened[0]
	var guard: Guard = opened[1]
	var target: Target = opened[2]
	await _settle(guard)
	target.global_position = Vector2(440, 148)
	var saw_hold := false
	var saw_move := false
	for i in range(TICK * 8):
		target.global_position = Vector2(440, 148)
		await process_frame
		for name_i in guard.bt_trace:
			if name_i == "KeepClear":
				saw_hold = true
			if name_i == "MoveToTarget":
				saw_move = true
	_check("a Sequence stops at its failed condition: KeepClear never ran",
		not saw_hold, WHY_SEQUENCE)
	_check("a Selector stops before Patrol only when a branch above it "
		+ "answered; with the target out of sight MoveToTarget never ran",
		not saw_move, WHY_SELECTOR)
	await _close(arena)

	# --- 2. a Selector stops at a non-FAILURE -----------------------------
	# Park the guard next to the hazard and let the TARGET arm it. The
	# `survive` branch then answers, and Patrol must not run at all.
	var opened2 := await _open()
	var arena2: Node = opened2[0]
	var guard2: Guard = opened2[1]
	var target2: Target = opened2[2]
	var hazard2: Hazard = opened2[3]
	await _settle(guard2)
	var armed_frames := 0
	var patrol_while_armed := 0
	var moved_while_armed := 0
	var armed_at := -1
	var seen_decision := -1
	for i in range(140):
		guard2.global_position.x = hazard2.global_position.x - 20.0
		guard2.facing = 1
		target2.global_position = Vector2(hazard2.global_position.x, 148)
		await process_frame
		var live: bool = hazard2.state == Hazard.State.WARNING \\
				or hazard2.state == Hazard.State.FIRING
		if not live:
			# The hazard cycles: warn, fire, cool, idle, warn again. The
			# one-tick grace is owed on EVERY arming, not only the first,
			# or the frames in which the guard is still stopping after a
			# patrol are counted as a failure to stop.
			armed_at = -1
		if live:
			armed_frames += 1
			if armed_at < 0:
				armed_at = i
			# bt_trace is the LAST decision's and it survives the five
			# frames until the next one, so reading it every physics frame
			# counts a decision taken BEFORE the hazard armed as if it had
			# been taken after. Only look at a decision that is new, and at
			# least one tick after the hazard armed.
			if guard2.decisions != seen_decision and i - armed_at >= TICK:
				seen_decision = guard2.decisions
				if "Patrol" in guard2.bt_trace:
					patrol_while_armed += 1
			if not is_zero_approx(guard2.velocity.x) and i - armed_at >= TICK:
				moved_while_armed += 1

	_check("the scenario armed the hazard (%d frames)" % armed_frames,
		armed_frames > 0,
		"the target never armed the hazard, so this check never reached " +
		"the thing it is about. That is an arena fault, not yours.")
	_check("a Selector stops at the branch that answered: Patrol never ran "
		+ "while the hazard was live", armed_frames > 0
		and patrol_while_armed == 0, WHY_SELECTOR)
	_check("and the guard stood still, one decision tick after it armed",
		armed_frames > 0 and moved_while_armed == 0, WHY_MOVED)
	await _close(arena2)

	_done()
'''


E2 = HARNESS + '''

## EXERCISE E2 — a condition reads, and only reads.
##
##   GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e2_condition.gd 60
##   GODOT_PROJECT=teach/starter  ./scripts/run-test.sh test_e2_condition.gd 60
##
## Two halves. The first is whether the condition answers correctly. The
## second is whether answering is ALL it does, and that one is checked by
## running the same scenario twice — once with a target out of sight and
## once with no target at all. A condition that only reads cannot change
## where the guard ends up, because it gave the same answer both times.

const WHY_BLIND := """The guard never moved toward a target 71 px in front of it.
TargetInSight is still returning false, so the `fight` Sequence stops at
its first child and the Selector falls through to Patrol. Return true when
the target is within Guard.SIGHT_PX AND on the side `facing` points."""

const WHY_BLIND_RANGE := """The guard chased a target 73 px away, past SIGHT_PX of 72.
Compare the distance against Guard.SIGHT_PX and return false when it is
greater. Measure from global_position, not position: in this arena the
parent is at the origin and the two agree, which is exactly why a test
with only one distance in it would not have caught this."""

const WHY_BLIND_BEHIND := """The guard chased a target BEHIND it.
Distance alone is a circle. `facing` is +1 for east and -1 for west, so
(target.x - self.x) * facing is positive when the target is in front."""

const WHY_SIDE_EFFECT := """The guard ended up in different places when both targets were out of
sight. Check whether _target_in_sight() changes movement or facing while
it checks visibility."""


func _walk(guard: Guard, target: Target, place: Callable, frames: int) -> float:
	for i in range(frames):
		place.call()
		await process_frame
	return guard.global_position.x


func _init() -> void:
	await process_frame

	# --- 1. the three cases that pin distance AND direction ---------------
	for case in [[71.0, true, WHY_BLIND], [73.0, false, WHY_BLIND_RANGE],
			[-71.0, false, WHY_BLIND_BEHIND]]:
		var dx: float = case[0]
		var want: bool = case[1]
		var opened := await _open()
		var arena: Node = opened[0]
		var guard: Guard = opened[1]
		var target: Target = opened[2]
		await _settle(guard)
		var ax := 300.0
		var chased := false
		for i in range(TICK * 4):
			guard.global_position.x = ax
			guard.velocity.x = 0.0
			guard.facing = 1
			target.global_position = Vector2(ax + dx, guard.global_position.y)
			await process_frame
			# The CONDITION's own answer, and nothing else.
			# The first version also counted "MoveToTarget is in the
			# trace", which is true on a pristine starter whatever the
			# condition says -- the stubbed Selector runs every child.
			# So this check failed on the starter with a message about
			# sight when the fault was in the composites, which is a
			# failure message that sends the learner to the wrong file.
			if guard.bt_status.get(&"TargetInSight", -1) == BTNode.Status.SUCCESS:
				chased = true
		_check("TargetInSight on a target %.0f px %s: %s" % [absf(dx),
			"in front" if dx > 0 else "behind",
			"SUCCESS" if want else "FAILURE"], chased == want, case[2])
		await _close(arena)

	# --- 2. answering is all it does --------------------------------------
	# Same arena, same seed, same frames. The only difference is where the
	# target is parked, and it is out of sight in both. If the condition
	# only reads, the guard ends in the same place to the pixel.
	var near_x := 0.0
	var far_x := 0.0
	for which in [0, 1]:
		var opened := await _open()
		var arena: Node = opened[0]
		var guard: Guard = opened[1]
		var target: Target = opened[2]
		await _settle(guard)
		var park := 300.0 if which == 0 else 460.0
		for i in range(TICK * 20):
			target.global_position = Vector2(park, 148)
			await process_frame
		if which == 0:
			near_x = guard.global_position.x
		else:
			far_x = guard.global_position.x
		await _close(arena)

	_check("the guard patrols identically whether the unseen target is "
		+ "300 px or 460 px away (%.4f vs %.4f)" % [near_x, far_x],
		is_equal_approx(snappedf(near_x, 0.0001), snappedf(far_x, 0.0001)),
		WHY_SIDE_EFFECT)

	_done()
'''


E3 = HARNESS + '''

## EXERCISE E3 — where a branch sits is a design decision.
##
##   GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e3_priority.gd 60
##   GODOT_PROJECT=teach/starter  ./scripts/run-test.sh test_e3_priority.gd 60
##
## The kite: the target stands on the far side of a hazard it has just
## armed, and the guard wants to reach it. Both branches of the tree are
## correct. Only their order decides whether the guard lives.

const WHY_HURT := """The guard chased the target onto a firing hazard. Check whether survive
comes before fight in _build_tree()."""

const WHY_NEVER_CHASED := """The guard never chased the target, so this check could not
reach the thing it is about.

This exercise is about the ORDER of two branches, and it needs both of
them working to show anything. Finish E1 (the composites stop) and E2
(the condition sees) first, then come back."""

const WHY_NEVER_ARMED := """The hazard never fired while the guard was near it, so the
scenario did not happen. That is an arena fault, not yours."""


func _init() -> void:
	await process_frame
	var opened := await _open()
	var arena: Node = opened[0]
	var guard: Guard = opened[1]
	var target: Target = opened[2]
	var hazard: Hazard = opened[3]
	await _settle(guard)

	# The guard starts west of the hazard, the target waits just east of
	# it. Reaching the target means crossing the plate.
	guard.global_position = Vector2(hazard.global_position.x - 34.0,
		guard.global_position.y)
	guard.facing = 1
	var hp := guard.health
	var chased := 0
	# A one-element Array, because a GDScript lambda captures a local by
	# VALUE: the first version wrote `fired_near += 1` inside the closure,
	# incremented a copy, and reported that the scenario had not happened
	# when it had happened eight times.
	var fired_near: Array[int] = [0]
	hazard.fired.connect(func() -> void:
		if absf(guard.global_position.x - hazard.global_position.x) <= 40.0:
			fired_near[0] += 1)

	var seen_decision := -1
	var live_decisions := 0
	var chased_while_live := 0
	for i in range(240):  # 4 s
		target.global_position = Vector2(hazard.global_position.x + 16.0, 148)
		await process_frame
		if "MoveToTarget" in guard.bt_trace:
			chased += 1
		# One sample per DECISION, not per frame: bt_trace survives the
		# five frames between decisions and would otherwise be counted six
		# times, once for the tick it belongs to and five times for ticks
		# it does not.
		if guard.decisions == seen_decision:
			continue
		seen_decision = guard.decisions
		# Not "while the hazard was live" -- "while the guard's own
		# HazardAhead said yes". A live hazard 50 px away is not ahead
		# by the rule, and chasing past it is correct. The first version
		# of this check used the hazard's state and failed the SOLUTION
		# on 10 of 23 decisions, every one of them right.
		if guard.bt_status.get(&"HazardAhead", -1) == BTNode.Status.SUCCESS:
			live_decisions += 1
			if "MoveToTarget" in guard.bt_trace:
				chased_while_live += 1

	_check("the guard tried to reach the target (%d chasing ticks)" % chased,
		chased > 0, WHY_NEVER_CHASED)
	_check("the hazard fired while the guard was near it (%d times)"
		% fired_near[0], fired_near[0] > 0, WHY_NEVER_ARMED)
	# THE check. Everything else here is scenario; this is the exercise.
	# When the hazard is live, the root Selector must stop at `survive`, so
	# MoveToTarget cannot be in the trace at all. Nothing but the order of
	# those two children decides it.
	_check("on all %d decisions where the guard saw a live hazard ahead, "
		% live_decisions + "the chase branch never ran (%d did)"
		% chased_while_live,
		live_decisions > 0 and chased_while_live == 0, WHY_HURT)
	_check("and the guard is unhurt: %d of %d health" % [guard.health, hp],
		guard.health == hp, WHY_HURT)
	await _close(arena)
	_done()
'''


CHECKS = {
	"test_e1_composites.gd": E1,
	"test_e2_condition.gd": E2,
	"test_e3_priority.gd": E3,
}
