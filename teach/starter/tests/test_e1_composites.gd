extends SceneTree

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
			for line in teach.split("\n"):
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
	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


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
		var live: bool = hazard2.state == Hazard.State.WARNING \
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
