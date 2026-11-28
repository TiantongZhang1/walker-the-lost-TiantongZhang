extends SceneTree

const ARENA := "res://arena.tscn"
const TICK := Agent.DECISION_FRAMES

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
	return [arena, arena.get_node(^"Agent") as Agent,
		arena.get_node(^"Target") as Target,
		arena.get_node(^"Hazard") as Hazard]


func _close(arena: Node) -> void:
	arena.queue_free()
	await process_frame


func _settle(agent: Agent) -> void:
	for i in range(60):
		if agent.is_on_floor():
			return
		await process_frame


func _done() -> void:
	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## EXERCISE E3 — where a branch sits is a design decision.
##
##   GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e3_priority.gd 60
##   GODOT_PROJECT=teach/starter  ./scripts/run-test.sh test_e3_priority.gd 60
##
## The kite: the target stands on the far side of a hazard it has just
## armed, and the agent wants to reach it. Both branches of the tree are
## correct. Only their order decides whether the agent lives.

const WHY_HURT := """The agent walked onto a firing hazard while chasing.
Nothing in the tree is broken. `survive` holds position correctly and
`fight` closes on the target correctly, and the agent still died, because
a Selector runs its children IN ORDER and stops at the first that does not
FAIL. `fight` answered first, so `survive` was never asked.

The order of a Selector's children IS the priority, and there is nothing
else in the tree that encodes it. Open agent.gd, find _build_tree(), and
read the two lines."""

const WHY_NEVER_CHASED := """The agent never chased the target, so this check could not
reach the thing it is about.

This exercise is about the ORDER of two branches, and it needs both of
them working to show anything. Finish E1 (the composites stop) and E2
(the condition sees) first, then come back."""

const WHY_NEVER_ARMED := """The hazard never fired while the agent was near it, so the
scenario did not happen. That is an arena fault, not yours."""


func _init() -> void:
	await process_frame
	var opened := await _open()
	var arena: Node = opened[0]
	var agent: Agent = opened[1]
	var target: Target = opened[2]
	var hazard: Hazard = opened[3]
	await _settle(agent)

	# The agent starts west of the hazard, the target waits just east of
	# it. Reaching the target means crossing the plate.
	agent.global_position = Vector2(hazard.global_position.x - 34.0,
		agent.global_position.y)
	agent.facing = 1
	var hp := agent.health
	var chased := 0
	# A one-element Array, because a GDScript lambda captures a local by
	# VALUE: the first version wrote `fired_near += 1` inside the closure,
	# incremented a copy, and reported that the scenario had not happened
	# when it had happened eight times.
	var fired_near: Array[int] = [0]
	hazard.fired.connect(func() -> void:
		if absf(agent.global_position.x - hazard.global_position.x) <= 40.0:
			fired_near[0] += 1)

	var seen_decision := -1
	var live_decisions := 0
	var chased_while_live := 0
	for i in range(240):  # 4 s
		target.global_position = Vector2(hazard.global_position.x + 16.0, 148)
		await process_frame
		if "MoveToTarget" in agent.bt_trace:
			chased += 1
		# One sample per DECISION, not per frame: bt_trace survives the
		# five frames between decisions and would otherwise be counted six
		# times, once for the tick it belongs to and five times for ticks
		# it does not.
		if agent.decisions == seen_decision:
			continue
		seen_decision = agent.decisions
		# Not "while the hazard was live" -- "while the agent's own
		# HazardAhead said yes". A live hazard 50 px away is not ahead
		# by the rule, and chasing past it is correct. The first version
		# of this check used the hazard's state and failed the SOLUTION
		# on 10 of 23 decisions, every one of them right.
		if agent.bt_status.get(&"HazardAhead", -1) == BTNode.Status.SUCCESS:
			live_decisions += 1
			if "MoveToTarget" in agent.bt_trace:
				chased_while_live += 1

	_check("the agent tried to reach the target (%d chasing ticks)" % chased,
		chased > 0, WHY_NEVER_CHASED)
	_check("the hazard fired while the agent was near it (%d times)"
		% fired_near[0], fired_near[0] > 0, WHY_NEVER_ARMED)
	# THE check. Everything else here is scenario; this is the exercise.
	# When the hazard is live, the root Selector must stop at `survive`, so
	# MoveToTarget cannot be in the trace at all. Nothing but the order of
	# those two children decides it.
	_check("on all %d decisions where the agent saw a live hazard ahead, "
		% live_decisions + "the chase branch never ran (%d did)"
		% chased_while_live,
		live_decisions > 0 and chased_while_live == 0, WHY_HURT)
	_check("and the agent is unhurt: %d of %d health" % [agent.health, hp],
		agent.health == hp, WHY_HURT)
	await _close(arena)
	_done()
