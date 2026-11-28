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
