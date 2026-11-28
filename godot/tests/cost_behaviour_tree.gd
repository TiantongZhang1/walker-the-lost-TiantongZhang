extends SceneTree
## Assignment 9 — what the behaviour tree costs, measured.
##
##   ./scripts/run-test.sh cost_behaviour_tree.gd 60 300
##
## Run it THREE TIMES, in three fresh processes. The budget in
## `CHANGE-BRIEF.md` §4.4 is **≤ 0.10 ms per agent per decision tick at 8
## agents**, and one number from one process is not a measurement of that.
##
## Assignment 6's method, which this follows exactly because the comparison
## with its GPU figures is only meaningful if the method is the same:
##
##   * an **empty-scene control** — the same room with no guard in it, so
##     the figure is the tree's cost and not the room's;
##   * **60 warm-up frames** before any timing, because the first frames
##     pay for scene instantiation, shader compilation and the physics
##     server's first broadphase;
##   * **300 timed frames**;
##   * `--fixed-fps 60`, so a frame is a frame;
##   * the **debug visualization off**, which it is by default — it draws
##     every frame when shown and would be measured as part of the tree.
##
## [b]What this measures and what it does not.[/b] It measures wall time
## around `process_frame` with N guards and with none, and attributes the
## difference to the guards. That includes their `move_and_slide`, their
## gravity and their area updates — everything a guard costs, not only the
## tree. That is the honest number for "what does adding a guard cost", and
## it is an OVER-estimate of the tree alone. A profiler would separate them;
## a headless run cannot, and saying so is cheaper than implying otherwise.

const MAIN := "res://game/main.tscn"
const GUARDS := 8
const WARMUP := 60
const TIMED := 300


func _spawn(main: Node, n: int) -> Array[Guard]:
	var out: Array[Guard] = []
	var first: Guard = main.get_node_or_null(^"Guard")
	if first == null:
		return out
	if n == 0:
		first.queue_free()
		return out
	out.append(first)
	# Each extra guard gets its OWN seed. Eight guards sharing one seed is
	# eight agents making the same decision, which is not eight agents.
	for i in range(1, n):
		var extra: Guard = load("res://features/enemy/guard.tscn").instantiate()
		extra.rng_seed = first.rng_seed + i * 7919
		extra.start_facing = 1 if i % 2 == 0 else -1
		main.add_child(extra)
		extra.global_position = Vector2(
			Guard.POST_WEST + float(i) * 6.0, 150.0)
		out.append(extra)
	return out


func _measure(n: int) -> Dictionary:
	var main: Node = load(MAIN).instantiate()
	root.add_child(main)
	await process_frame
	var guards := _spawn(main, n)
	await process_frame

	for i in range(WARMUP):
		await process_frame

	var decisions_before := 0
	for g in guards:
		decisions_before += g.decisions

	var t0 := Time.get_ticks_usec()
	for i in range(TIMED):
		await process_frame
	var elapsed := float(Time.get_ticks_usec() - t0)

	var decisions := 0
	for g in guards:
		decisions += g.decisions
	decisions -= decisions_before

	main.queue_free()
	await process_frame
	return {"guards": n, "usec": elapsed, "decisions": decisions}


func _init() -> void:
	await process_frame
	print("Godot ", Engine.get_version_info()["string"],
		"  headless  --fixed-fps ", OS.get_environment("TEST_FPS"))
	print("%d warm-up frames, %d timed frames, debug view off\n"
		% [WARMUP, TIMED])

	var zero: Dictionary = await _measure(0)
	var many: Dictionary = await _measure(GUARDS)

	var per_frame_0: float = float(zero["usec"]) / float(TIMED)
	var per_frame_n: float = float(many["usec"]) / float(TIMED)
	var delta: float = per_frame_n - per_frame_0
	var decisions: int = many["decisions"]
	var per_decision: float = delta * float(TIMED) / float(maxi(decisions, 1))

	print("control, 0 guards     %9.1f us/frame" % per_frame_0)
	print("%d guards              %9.1f us/frame" % [GUARDS, per_frame_n])
	print("difference            %9.1f us/frame   (all %d guards)"
		% [delta, GUARDS])
	print("                      %9.1f us/frame   per agent"
		% (delta / float(GUARDS)))
	print("\ndecision ticks in %d frames: %d  (expected %d)"
		% [TIMED, decisions, GUARDS * TIMED / Guard.DECISION_FRAMES])
	print("cost per agent per DECISION TICK: %.4f ms"
		% (per_decision / float(GUARDS) / 1000.0))
	print("budget (CHANGE-BRIEF.md 4.4):     0.1000 ms")
	print("\nThis is wall time around process_frame with and without the")
	print("guards, so it includes their movement and their areas, not the")
	print("tree alone. It is an over-estimate of the tree and the honest")
	print("answer to 'what does one more guard cost'.")
	quit(0)
