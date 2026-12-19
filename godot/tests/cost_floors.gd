extends SceneTree
## Assignment 10 -- what the FINISHED floors cost, measured.
##
##   ./scripts/run-test.sh cost_floors.gd 60 300
##
## Run it three times, in three fresh processes, for the reason
## `cost_behaviour_tree.gd` gives: one number from one process is not a
## measurement.
##
## [b]Why this script exists.[/b] A10 asks for "the Assignment 6 particle
## cost script and the Assignment 9 AI cost script on the final build,
## against their a6 and a9 numbers". Both were re-run and both hold. But
## both measure what they were built to measure, and neither of them is
## the finished game:
##
##   * `cost_effects.gd` puts eight guards in ONE room and subtracts a
##     control. A9's room had one guard, three traps and no projectiles;
##   * `gpu_cost_effects.gd` measures three particle effects at a ceiling
##     the author set in A6, in that same room.
##
## Nothing in this project had ever measured **a floor as it ships** --
## four floors, each with an approach, minions, an arena, a boss that
## swings, shoots or calls fire out of the ground, and up to three live
## projectiles. That is the room a player's frame rate would actually
## drop in, and it was unmeasured. So it is measured here.
##
## [b]Two conditions per floor, because they are different rooms.[/b]
##
##   approach  the player where the floor spawns them, nobody engaged.
##             The room's resting cost: backdrop, traps, ledges, the
##             motes, and the minions patrolling.
##   arena     the player PINNED in front of the boss, inside its
##             longest range and outside its blade, with health topped
##             up every frame. The boss engages, the chain or the
##             barrage or the pillar runs, and the bolts fly.
##
## [b]The arena condition writes player state, and that is why this is a
## cost script and not a test.[/b] `CHANGE-BRIEF.md` §2's test contract
## says a test moves the player by pinning a position or through
## `Input.parse_input_event` and never by calling player methods. Pinning
## is allowed; topping up `health` is not, and no test here does it. A
## measurement that let the fixture die would be measuring a corpse: a
## dead player is out of every range and the boss goes back to patrolling
## about a second in.
##
## [b]What this does NOT measure.[/b] GPU time. Every number below is wall
## time around `process_frame` in a headless process that draws nothing,
## so the backdrop's shader, the three particle effects and the arena's
## dressing are all absent from it. `gpu_cost_effects.gd` is the other
## half and it needs a window. Neither half is the whole price.

const MAIN := "res://game/main.tscn"
const SPECS: Array[String] = [
	"res://features/floor/floor_01.tres",
	"res://features/floor/floor_02.tres",
	"res://features/floor/floor_03.tres",
	"res://features/floor/floor_04.tres",
]
const WARMUP := 60
const TIMED := 300
## Untimed frames after the clock stops, long enough for the slowest boss
## (floor three's 1.50 s pillar cooldown) to come round twice.
const OBSERVE := 240
## A 60 fps frame. Everything below is quoted against it.
const FRAME_MS := 16.67


func _measure_empty() -> float:
	for i in range(WARMUP):
		await process_frame
	var t0 := Time.get_ticks_usec()
	for i in range(TIMED):
		await process_frame
	return float(Time.get_ticks_usec() - t0) / float(TIMED)


func _measure(spec_path: String, in_arena: bool) -> Dictionary:
	var room: Node = load(MAIN).instantiate()
	root.add_child(room)
	await process_frame

	var build: FloorBuild = room.get_node(^"FloorBuild")
	var spec: FloorSpec = load(spec_path)
	build.apply(spec)
	await physics_frame

	var player: Player = room.get_node_or_null(^"Player")
	var boss: Guard = room.get_node_or_null(^"Guard")

	# Where the fixture stands, printed, as §2 requires of every pinned
	# position. In the arena it stands 100 px west of the boss: inside
	# floor three's 260 px pillar band and floor two's 160 px volley band,
	# and outside every boss's blade (the longest is ISOLDE's 28).
	var pin := Vector2.ZERO
	if in_arena and boss != null and player != null:
		pin = boss.global_position - Vector2(100.0, 0.0)
		player.global_position = pin

	for i in range(WARMUP):
		if in_arena and player != null:
			player.global_position = pin
			player.health = Player.MAX_HEALTH
		await process_frame

	var decisions_before := 0 if boss == null else boss.decisions
	var t0 := Time.get_ticks_usec()
	for i in range(TIMED):
		if in_arena and player != null:
			player.global_position = pin
			player.health = Player.MAX_HEALTH
		await process_frame
	var per_frame := float(Time.get_ticks_usec() - t0) / float(TIMED)

	# **The projectile count is taken with the clock STOPPED.** The first
	# version polled `find_children` twice a frame inside the timed loop
	# and inflated every row by about a third -- an instrument measuring
	# itself. It cannot go in the warm-up either: 60 frames is one second,
	# and floor four's bishop has not finished its first cooldown by then,
	# so every row read 0 and the column said nothing. It goes here,
	# untimed, over a window long enough to contain a whole commitment.
	var peak_air := 0
	for i in range(OBSERVE):
		if in_arena and player != null:
			player.global_position = pin
			player.health = Player.MAX_HEALTH
		peak_air = maxi(peak_air, _in_the_air(room))
		await process_frame

	var out := {
		"us": per_frame,
		"decisions": 0 if boss == null else boss.decisions - decisions_before,
		"minions": 0,
		"bolts": 0,
		"pin": pin,
	}
	var guards: Array[Node] = []
	guards.assign(room.find_children("*", "Guard", true, false))
	for g in guards:
		if not (g as Guard).is_boss:
			out["minions"] = int(out["minions"]) + 1
	out["bolts"] = peak_air

	room.queue_free()
	await process_frame
	return out


## Enemy projectiles and fire pillars alive in the room right now.
func _in_the_air(room: Node) -> int:
	return room.find_children("*", "EnemyBolt", true, false).size() \
		+ room.find_children("*", "FirePillar", true, false).size()


func _init() -> void:
	await process_frame
	print("Godot %s  headless  --fixed-fps 60"
		% Engine.get_version_info()["string"])
	print("%d warm-up frames, %d timed frames, a 60 fps frame is %.2f ms\n"
		% [WARMUP, TIMED, FRAME_MS])

	var control := await _measure_empty()
	print("%-34s %10.1f us/frame" % ["empty scene (control)", control])
	print("")
	print("%-34s %10s %10s %8s %8s %7s"
		% ["floor, condition", "us/frame", "over ctrl", "% of 16.67", "minions",
		"in air"])

	var worst := 0.0
	for i in SPECS.size():
		for arena in [false, true]:
			var r := await _measure(SPECS[i], arena)
			var us := float(r["us"])
			worst = maxf(worst, us)
			print("%-34s %10.1f %10.1f %7.2f%% %8d %7d"
				% ["floor %d, %s" % [i + 1, "arena " if arena else "approach"],
				us, us - control, us / 10.0 / FRAME_MS,
				int(r["minions"]), int(r["bolts"])])

	print("")
	print("Worst floor measured: %.1f us/frame = %.3f ms, which is"
		% [worst, worst / 1000.0])
	print("%.2f%% of a 60 fps frame's 16.67 ms." % [worst / 10.0 / FRAME_MS])
	print("")
	print("This is CPU wall time in a process that draws nothing. The")
	print("backdrop shader, the three particle effects and the arena's")
	print("dressing are not in it -- gpu_cost_effects.gd is that half,")
	print("and it needs a window. Neither half is the whole price.")
	quit(0)
