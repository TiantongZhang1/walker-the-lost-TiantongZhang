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

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)
