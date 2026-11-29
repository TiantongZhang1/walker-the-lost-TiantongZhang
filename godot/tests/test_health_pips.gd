extends SceneTree
## Assignment 10 — the guard's health, where the player can see it.
##
##   ./scripts/run-test.sh test_health_pips.gd 60
##
## `Guard.MAX_HEALTH` has been 3 since Assignment 9 and `guard.health` has
## been public the whole time: read by six sections of `test_guard_bt.gd`
## and by nothing on screen. The author played the floor and said they
## could not see it. They could not — it was never drawn.
##
## **A headless run draws nothing**, so what these checks can establish is
## the geometry and the boundary, not the look. That is why
## `health_pips.gd` keeps its geometry in `pip_rect()` and `row_rect()`
## instead of inside `_draw`: `guard_debug.gd` spent Assignment 9 drawing
## two things on the wrong side of a west-facing guard precisely because
## nothing outside `_draw` could reach the decision. Whether the pips READ
## is the author's verdict in play, and it is listed as a note.

const MAIN := "res://game/main.tscn"
const GUARD := "res://features/enemy/guard.tscn"
## The guard sprite is 16 x 28, centred, so its top edge is here.
const SPRITE_TOP := -14.0
const SPRITE_W := 16.0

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


func _init() -> void:
	await process_frame

	print("=== A · the geometry, read rather than drawn ===")
	_check("A1 one pip per point of health, derived not typed",
		HealthPips.pip_count() == Guard.MAX_HEALTH,
		"%d pips, MAX_HEALTH %d" % [HealthPips.pip_count(), Guard.MAX_HEALTH])

	var row := HealthPips.row_rect()
	_check("A2 the row is centred on the guard",
		is_equal_approx(row.position.x + row.size.x * 0.5, 0.0),
		"centre %.2f" % (row.position.x + row.size.x * 0.5))
	_check("A3 it is no wider than the sprite it sits over",
		row.size.x <= SPRITE_W, "%.1f px vs %.1f" % [row.size.x, SPRITE_W])
	_check("A4 and it sits clear above the sprite's head",
		row.end.y <= SPRITE_TOP,
		"row bottom %.1f, sprite top %.1f" % [row.end.y, SPRITE_TOP])

	var overlaps := 0
	var ordered := true
	for i in range(HealthPips.pip_count() - 1):
		var a := HealthPips.pip_rect(i)
		var b := HealthPips.pip_rect(i + 1)
		if a.intersects(b):
			overlaps += 1
		if b.position.x <= a.position.x:
			ordered = false
	_check("A5 the pips do not overlap each other", overlaps == 0,
		"%d overlapping pairs" % overlaps)
	_check("A6 and they run left to right", ordered)

	print("\n=== B · it is on the guard, and it writes nothing ===")
	var main: Node = load(MAIN).instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	var guard: Guard = main.get_node(^"Guard") as Guard
	var pips: Node2D = guard.get_node_or_null(^"HealthPips") as Node2D
	_check("B1 guard.tscn carries a HealthPips node", pips != null)

	# The node must not be a second mirror. `guard.gd` flips the SPRITE,
	# not the guard, so nothing under the guard mirrors -- but that is a
	# fact about today's guard, so it is asserted rather than assumed.
	guard.facing = -1
	await process_frame
	await process_frame
	var west_scale: float = guard.scale.x
	var west_pip: Vector2 = pips.position
	guard.facing = 1
	await process_frame
	await process_frame
	_check("B2 the guard flips its sprite, not itself",
		is_equal_approx(west_scale, 1.0) and is_equal_approx(guard.scale.x, 1.0),
		"guard.scale.x %.1f facing west, %.1f facing east"
			% [west_scale, guard.scale.x])
	_check("B3 so the pips never mirror with it",
		west_pip == pips.position and pips.scale == Vector2.ONE,
		"%s, scale %s" % [str(pips.position), str(pips.scale)])

	print("\n=== C · delete it and the guard is unchanged ===")
	for i in range(20):
		await process_frame
	var hp := guard.health
	var decisions := guard.decisions
	var x := guard.global_position.x
	pips.free()
	await process_frame
	for i in range(40):
		await process_frame
	_check("C1 freeing it changes no health", guard.health == hp,
		"%d -> %d" % [hp, guard.health])
	_check("C2 and the tree keeps deciding", guard.decisions > decisions,
		"%d -> %d" % [decisions, guard.decisions])
	_check("C3 and the guard keeps patrolling",
		not is_equal_approx(guard.global_position.x, x),
		"x %.1f -> %.1f" % [x, guard.global_position.x])

	print("\n=== D · a dead guard shows nothing ===")
	var lone := (load(GUARD) as PackedScene).instantiate()
	root.add_child(lone)
	await process_frame
	var lone_pips: Node2D = lone.get_node(^"HealthPips") as Node2D
	(lone as Guard).health = 0
	await process_frame
	await process_frame
	# `_draw` returns early at zero health. Headless draws nothing either
	# way, so what is asserted is the condition the early return reads.
	_check("D1 the pips still exist at zero health",
		is_instance_valid(lone_pips))
	_check("D2 and the guard reports itself dead",
		(lone as Guard).health == 0)
	lone.queue_free()
	await process_frame

	_note("nothing here says the pips are LEGIBLE at 640 x 360, or that "
		+ "the 0.1 s flash reads as a hit landing. That is the author's "
		+ "verdict in play, on a windowed run")

	main.queue_free()
	await process_frame
	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)
