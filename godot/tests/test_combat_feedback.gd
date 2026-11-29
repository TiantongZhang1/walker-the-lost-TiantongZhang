extends SceneTree
## Assignment 10 — a hit is visible, audible and felt.
##
##   ./scripts/run-test.sh test_combat_feedback.gd 60
##
## Before this, landing a blow on the guard produced nothing: `damaged`
## was emitted and nobody listened, Assignment 6's burst was wired only to
## the traps, and `sfx-slash.ogg` had never played. A headless run draws
## and sounds nothing, so what these checks can establish is that the
## WIRES exist and carry — a burst is instanced, a tint is applied and
## released, the camera is displaced and returns to centre. **Whether it
## reads as a hit is a HUMAN CHECK and is listed as one.**

const MAIN := "res://game/main.tscn"

var _checks := 0
var _failures := 0


func _check(label: String, ok: bool, detail := "") -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("PASS  " if ok else "FAIL  ", label,
		"" if detail == "" else "   [" + detail + "]")


func _bursts(room: Node) -> int:
	var n := 0
	for child in room.get_children():
		if child.scene_file_path == "res://effects/hit_burst.tscn":
			n += 1
	return n


func _init() -> void:
	await process_frame
	var main: Node = load(MAIN).instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	var guard: Guard = main.get_node(^"Guard") as Guard
	var player: Player = main.get_node(^"Player") as Player
	var camera: Camera2D = main.get_node(^"Camera2D") as Camera2D
	var feedback: Node = main.get_node(^"CombatFeedback")

	print("=== A · striking the guard ===")
	_check("the room has a CombatFeedback node", feedback != null)
	var before := _bursts(main)
	_check("the camera starts centred", camera.offset == Vector2.ZERO,
		str(camera.offset))

	guard.take_damage(1)
	await process_frame

	_check("a burst is instanced in the room", _bursts(main) == before + 1,
		"%d -> %d" % [before, _bursts(main)])
	_check("the guard is lit", guard.modulate != Color.WHITE,
		str(guard.modulate))
	_check("and the camera is displaced", camera.offset != Vector2.ZERO,
		str(camera.offset))

	print("\n=== B · and it all settles ===")
	for i in range(30):
		await process_frame
	_check("the tint is released", guard.modulate == Color.WHITE,
		str(guard.modulate))
	_check("the camera returns to centre", camera.offset == Vector2.ZERO,
		str(camera.offset))

	print("\n=== C · the player being hurt reads as a hit too ===")
	var at_c := _bursts(main)
	player.take_damage(1)
	await process_frame
	_check("a burst marks it", _bursts(main) == at_c + 1,
		"%d -> %d" % [at_c, _bursts(main)])
	_check("the player is lit", player.modulate != Color.WHITE)

	print("\n=== E · the hit stop, and the scene that must not impose it ===")
	#
	# A10. The feature the author asked for -- a hit that stops the game for
	# a moment -- is the only thing in this node that reaches outside itself:
	# it pauses the whole tree. So the first check is not that it works, it
	# is that it is OFF in the file every suite loads.
	_check("E1 the scene ships hit_stop_frames at 0",
		int(feedback.get("hit_stop_frames")) == 0,
		str(feedback.get("hit_stop_frames")))
	_check("E2 so a blow in a harness pauses nothing", not paused)

	feedback.set("hit_stop_frames", 4)
	guard.health = Guard.MAX_HEALTH
	guard.take_damage(1)
	_check("E3 with it on, a non-fatal blow pauses the tree", paused)

	var waited := 0
	while paused and waited < 40:
		await physics_frame
		waited += 1
	_check("E4 and it lets go again, on its own",
		not paused, "%d physics frames" % waited)
	_check("E5 after about the 4 frames it was asked for",
		waited >= 3 and waited <= 6, "%d frames" % waited)

	# A pause this node did not set is not this node's to lift. The end card
	# sets one; so does a pause menu.
	paused = true
	guard.take_damage(1)
	for i in range(12):
		await physics_frame
	_check("E6 it never lifts a pause it did not set", paused)
	paused = false
	feedback.set("hit_stop_frames", 0)
	for i in range(20):
		await process_frame

	print("\n=== D · it writes no game state ===")
	for i in range(30):
		await process_frame
	var hp_guard := guard.health
	var hp_player := player.health
	var decisions := guard.decisions
	feedback.free()
	await process_frame
	for i in range(30):
		await process_frame
	_check("deleting it changes no health",
		guard.health == hp_guard and player.health == hp_player,
		"guard %d, player %d" % [guard.health, player.health])
	_check("and the guard keeps deciding", guard.decisions > decisions,
		"%d -> %d" % [decisions, guard.decisions])

	print("\n=== F · the killing blow does not start one ===")
	#
	# A fresh room, because this section kills the guard. The hit that ends
	# the run hands the pause to the end card; a hit stop counting four
	# frames underneath would lift it, and the player would be left standing
	# in a game that had already finished.
	main.queue_free()
	await process_frame
	var main2: Node = load(MAIN).instantiate()
	root.add_child(main2)
	await process_frame
	await process_frame
	var guard2: Guard = main2.get_node(^"Guard") as Guard
	var feedback2: Node = main2.get_node(^"CombatFeedback")
	feedback2.set("hit_stop_frames", 4)

	guard2.health = 2
	guard2.take_damage(1)
	_check("F1 a blow that leaves the guard alive still stops the game",
		paused, "guard health %d" % guard2.health)
	while paused:
		await physics_frame

	guard2.health = 1
	guard2.take_damage(1)
	_check("F2 the blow that kills it does not",
		not paused, "guard health %d" % guard2.health)
	for i in range(12):
		await physics_frame
	_check("F3 and nothing pauses afterwards either", not paused)
	feedback2.set("hit_stop_frames", 0)

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)
