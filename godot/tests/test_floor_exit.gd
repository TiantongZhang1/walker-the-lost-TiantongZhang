extends SceneTree
## Assignment 10 — the floor has an ending: purification, the key, the door.
##
##   ./scripts/run-test.sh test_floor_exit.gd 60
##
## **What changed, and why a whole suite for it.** Until this run the floor
## was cleared by the guard's health reaching zero. The design document does
## not describe that: its flow is `BOSS FIGHT -> boss purified -> reverts to
## human -> drops the KEY to floor n+1 -> player returns`. The reward was
## missing, the thing the reward is for was missing, and the east third of
## the room was decoration. Three new files put them in, and the win
## condition moved — which is the single largest behaviour change in this
## repository since the run loop was written.
##
## **The test contract is kept.** This file reads `run.state`,
## `run.has_key`, `guard.health`, `guard.is_purified`, `guard.facing`,
## `door.locked`, `key.landed` and the public geometry of the scene. It
## never calls `_finish`, never emits a signal by hand and never calls a
## decision function. The only methods it calls are the public ones the game
## itself calls: `take_damage`, `FloorKey.take`, `FloorDoor.unlock`.
##
## **Section G is the one that earns the design.** `run.gd` decides whether
## the guard's death ends the floor by asking the SCENE whether it has an
## exit, rather than by reading a flag somebody has to remember to set. That
## is a claim about every hand-built test world in this repository, so it is
## tested against a hand-built world here instead of being asserted in prose.

const MAIN := "res://game/main.tscn"
const GUARD := "res://features/enemy/guard.tscn"
const PLAYER := "res://features/player/player.tscn"

## The floor's collision surface: `Floor` sits at y 280 with a 1920 x 160
## box, so its top is 200. Written out rather than read because a test that
## derives its expectation from the thing under test asserts nothing.
const FLOOR_TOP_Y := 200.0
const DOOR_X := 1860.0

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


func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _open() -> Dictionary:
	var main: Node = load(MAIN).instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	return {
		&"main": main,
		&"run": main.get_node(^"Run") as Run,
		&"player": main.get_node(^"Player") as Player,
		&"guard": main.get_node(^"Guard") as Guard,
		&"door": main.get_node(^"Door") as FloorDoor,
		&"drop": main.get_node(^"KeyDrop") as KeyDrop,
	}


func _close(main: Node) -> void:
	_key(KEY_D, false)
	main.queue_free()
	await process_frame


## **Seconds, not frames.** This suite runs at 30, 60 and 144 like the two
## trap suites do, and the first version of it spent its waits in frames:
## "it lands inside two seconds" was a 120-frame budget, which at 144 fps
## is 0.83 s and the key is still in the air. It failed at 144 and nowhere
## else.
##
## The SECOND version was still wrong, in a way worth writing down: it
## scaled the budget by [code]Engine.physics_ticks_per_second[/code], which
## is 60 at all three rates -- the wrapper pins [code]--fixed-fps[/code],
## which is the MAIN LOOP, and this project sets no physics rate at all. So
## it computed the same 120 iterations and failed identically.
## [code]test_step_dust_state.gd[/code] had solved this before I started:
## accumulate [method Node.get_process_delta_time] and wait in game
## seconds. That is what every wait below does now.
func _settle(seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		await process_frame
		t += root.get_process_delta_time()


func _init() -> void:
	await process_frame
	print("=== A · the room has an exit, and it starts shut ===")
	await _section_door_exists()
	print("\n=== B · the last hit purifies, and does not clear the floor ===")
	await _section_purified()
	print("\n=== C · the key is thrown, and it lands where it can be had ===")
	await _section_key_lands()
	print("\n=== D · taking the key is what opens the door ===")
	await _section_unlock()
	print("\n=== E · the floor is cleared by LEAVING it ===")
	await _section_leaving()
	print("\n=== F · a locked door is a wall, not a message ===")
	await _section_wall()
	print("\n=== G · a floor with no exit still ends on the guard ===")
	await _section_no_door()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


# ---------------------------------------------------------------- section A

func _section_door_exists() -> void:
	var w := await _open()
	var door: FloorDoor = w[&"door"]
	var run: Run = w[&"run"]

	_check("the shipped room has a FloorDoor", door != null)
	_check("and it is locked when the room opens", door.locked)
	_check("the run starts without the key", not run.has_key)
	_check("the run starts PLAYING", run.state == Run.State.PLAYING)

	var slab: CollisionShape2D = door.get_node(^"Slab/CollisionShape2D")
	_check("the slab's collider is live while locked", not slab.disabled)

	var sprite: Sprite2D = door.get_node(^"Sprite2D")
	_check("and it is drawing the locked face",
		sprite.texture == FloorDoor.LOCKED_TEXTURE)

	# A door hanging in the air, or sunk into the stone, is the kind of
	# thing a headless suite is for: nothing here can see it.
	var base: float = door.global_position.y + float(sprite.texture.get_height()) * 0.5
	_check("the door stands ON the floor", is_equal_approx(base, FLOOR_TOP_Y),
		"base %.1f, floor %.1f" % [base, FLOOR_TOP_Y])
	_check("and it is inside the room, clear of the east wall",
		door.global_position.x < 1920.0 - 14.0,
		"x %.0f" % door.global_position.x)
	await _close(w[&"main"])


# ---------------------------------------------------------------- section B

func _section_purified() -> void:
	var w := await _open()
	var guard: Guard = w[&"guard"]
	var player: Player = w[&"player"]
	var run: Run = w[&"run"]

	var died_fired := [false]
	guard.died.connect(func() -> void: died_fired[0] = true)

	var sprite: Sprite2D = guard.get_node(^"Sprite2D")
	var hurtbox: Area2D = guard.get_node(^"Hurtbox")
	_check("the guard is not purified while it has health", not guard.is_purified)
	_check("and it is wearing the armoured sprite",
		sprite.texture != Guard.HUMAN_TEXTURE)

	# The player is at x 96 and the guard at 1400, so "toward the player"
	# is west and the guard is patrolling east. Facing is the assertion.
	var player_is_west: bool = player.global_position.x < guard.global_position.x
	guard.take_damage(Guard.MAX_HEALTH)
	await process_frame

	_check("the last hit takes the guard to 0", guard.health == 0)
	_check("`died` still fires -- every suite before A10 listens for it",
		died_fired[0])
	_check("and the guard is purified", guard.is_purified)
	_check("the sprite becomes the person underneath",
		sprite.texture == Guard.HUMAN_TEXTURE)
	_check("you cannot hit him any more", not hurtbox.monitoring)
	_check("and he turns to look at whoever is standing there",
		(guard.facing < 0) == player_is_west,
		"facing %d, player %s" % [guard.facing,
			"west" if player_is_west else "east"])

	# The headline. Everything above is dressing on this one line.
	_check("the floor is NOT cleared by the hit that ends the fight",
		run.state == Run.State.PLAYING, "state %d" % run.state)
	await _settle(0.5)
	_check("and it is still not cleared half a second later",
		run.state == Run.State.PLAYING, "state %d" % run.state)
	await _close(w[&"main"])


# ---------------------------------------------------------------- section C

func _section_key_lands() -> void:
	var w := await _open()
	var guard: Guard = w[&"guard"]
	var drop: KeyDrop = w[&"drop"]
	var run: Run = w[&"run"]

	_check("no key exists before the fight ends", drop.key == null)
	guard.take_damage(Guard.MAX_HEALTH)
	await process_frame

	var key: FloorKey = drop.key
	_check("purification puts a key in the world", key != null)
	if key == null:
		await _close(w[&"main"])
		return

	_check("and it is in the AIR -- it was thrown, not placed",
		not key.landed and key.velocity != Vector2.ZERO,
		"landed %s, v %s" % [key.landed, key.velocity])

	var flight := 0.0
	while not key.landed and flight < 2.0:
		await process_frame
		flight += root.get_process_delta_time()
	_check("it lands inside two seconds", key.landed, "%.2f s" % flight)
	_check("exactly on the height the level asked for",
		is_equal_approx(key.global_position.y, drop.rest_y),
		"y %.2f, rest_y %.2f" % [key.global_position.y, drop.rest_y])
	_check("which is above the stone and not inside it",
		key.global_position.y < FLOOR_TOP_Y,
		"y %.1f, floor %.1f" % [key.global_position.y, FLOOR_TOP_Y])
	_check("it lands on the floor the player can walk on",
		key.global_position.x > 16.0 and key.global_position.x < 1904.0,
		"x %.0f" % key.global_position.x)
	_check("landing is not taking", not run.has_key and not key.is_taken)

	# It bobs, which is the only thing telling a player at 640 x 360 that
	# this pixel is a pickup and not a floor tile.
	var y0: float = key.global_position.y
	await _settle(0.35)
	_check("and it bobs where it lies",
		not is_equal_approx(key.global_position.y, y0),
		"%.2f -> %.2f" % [y0, key.global_position.y])
	_note("key came to rest at x %.0f, %.0f px west of the door"
		% [key.global_position.x, DOOR_X - key.global_position.x])
	await _close(w[&"main"])


# ---------------------------------------------------------------- section D

func _section_unlock() -> void:
	var w := await _open()
	var guard: Guard = w[&"guard"]
	var drop: KeyDrop = w[&"drop"]
	var door: FloorDoor = w[&"door"]
	var run: Run = w[&"run"]

	var takes := [0]
	run.key_taken.connect(func() -> void: takes[0] += 1)

	guard.take_damage(Guard.MAX_HEALTH)
	await process_frame
	_check("the door is still locked while the key is on the ground",
		door.locked)

	drop.key.take()
	await process_frame
	await process_frame

	_check("taking the key tells the run", run.has_key)
	_check("and the run tells the door exactly once", takes[0] == 1,
		"%d emissions" % takes[0])
	_check("the door is unlocked", not door.locked)

	var slab: CollisionShape2D = door.get_node(^"Slab/CollisionShape2D")
	_check("its collider is gone", slab.disabled)
	var sprite: Sprite2D = door.get_node(^"Sprite2D")
	_check("and it is drawing the open face",
		sprite.texture == FloorDoor.OPEN_TEXTURE)
	_check("but the floor is not cleared by HOLDING the key",
		run.state == Run.State.PLAYING, "state %d" % run.state)

	drop.key.take()
	await process_frame
	_check("taking it twice changes nothing", takes[0] == 1,
		"%d emissions" % takes[0])
	await _close(w[&"main"])


# ---------------------------------------------------------------- section E

func _section_leaving() -> void:
	var w := await _open()
	var guard: Guard = w[&"guard"]
	var drop: KeyDrop = w[&"drop"]
	var player: Player = w[&"player"]
	var run: Run = w[&"run"]

	guard.take_damage(Guard.MAX_HEALTH)
	await process_frame
	drop.key.take()
	await process_frame

	# Parked near the exit rather than walked the whole 1760 px: this
	# section is about the doorway, and three spike traps on the way are
	# somebody else's suite.
	player.global_position = Vector2(DOOR_X - 60.0, 170.0)
	await _settle(0.2)
	_check("the run is still open with the player beside the door",
		run.state == Run.State.PLAYING, "state %d" % run.state)

	# 60 px at Player.SPEED 96 is 0.63 s; three times that is generous and
	# still fails fast if the doorway never reports the player.
	_key(KEY_D, true)
	var walked := 0.0
	while run.state == Run.State.PLAYING and walked < 2.0:
		await process_frame
		walked += root.get_process_delta_time()
	_key(KEY_D, false)

	_check("walking through the open door clears the floor",
		run.state == Run.State.CLEARED,
		"state %d, player x %.0f after %.2f s"
			% [run.state, player.global_position.x, walked])
	_check("and the player really got there",
		player.global_position.x > DOOR_X - 12.0,
		"x %.0f" % player.global_position.x)

	var at_end := run.frames
	await _settle(20)
	_check("the clock stops when the floor is cleared",
		run.frames == at_end, "%d -> %d" % [at_end, run.frames])
	await _close(w[&"main"])


# ---------------------------------------------------------------- section F

func _section_wall() -> void:
	var w := await _open()
	var player: Player = w[&"player"]
	var run: Run = w[&"run"]
	var door: FloorDoor = w[&"door"]

	player.global_position = Vector2(DOOR_X - 60.0, 170.0)
	await _settle(0.2)
	_key(KEY_D, true)
	await _settle(1.5)
	_key(KEY_D, false)
	await process_frame

	var stopped: float = player.global_position.x
	_check("a player without the key is stopped by the door",
		stopped < DOOR_X - 8.0, "x %.1f, door %.0f" % [stopped, DOOR_X])
	_check("and nothing ends -- there is no refusal, only a wall",
		run.state == Run.State.PLAYING, "state %d" % run.state)
	_check("the run still has no key", not run.has_key)
	_note("the locked slab stops the player at x %.1f" % stopped)

	# Same walk, same frame budget, door open: the only difference is the
	# collider. Without this the section above would pass on a player who
	# simply cannot walk.
	door.unlock()
	await process_frame
	_key(KEY_D, true)
	await _settle(1.5)
	_key(KEY_D, false)
	await process_frame
	_check("open the door and the same walk goes through it",
		player.global_position.x > stopped + 8.0,
		"%.1f -> %.1f" % [stopped, player.global_position.x])
	_check("but with no key in hand it still does not clear",
		run.state == Run.State.PLAYING, "state %d" % run.state)
	await _close(w[&"main"])


# ---------------------------------------------------------------- section G

func _section_no_door() -> void:
	# Hand-built, like every other test world here, and deliberately
	# without a floor: the guard's health is the only thing under test.
	var world := Node2D.new()
	var run := Run.new()
	run.name = "Run"
	var player: Player = load(PLAYER).instantiate()
	var guard: Guard = load(GUARD).instantiate()
	player.position = Vector2(0, 0)
	guard.position = Vector2(400, 0)
	world.add_child(player)
	world.add_child(guard)
	world.add_child(run)
	root.add_child(world)
	await process_frame
	await process_frame

	_check("a hand-built world has no exit in it", run.state == Run.State.PLAYING)
	guard.take_damage(Guard.MAX_HEALTH)
	await process_frame
	_check("so the guard falling still clears the floor",
		run.state == Run.State.CLEARED, "state %d" % run.state)
	_check("and it clears without any key",
		not run.has_key)
	_check("the guard is purified in that world too -- the beat is the "
		+ "guard's, not the room's", guard.is_purified)

	world.queue_free()
	await process_frame
