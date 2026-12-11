extends SceneTree
## Assignment 10 — the chest, and what comes out of it.
##
##   ./scripts/run-test.sh test_chest.gd 60
##   ./scripts/run-test.sh test_chest.gd 30
##   ./scripts/run-test.sh test_chest.gd 144
##
## **The design document names this test.** §10's testing paragraph lists
## what the headless checks are for: "i-frame duration, combo timings,
## **that every chest has contents**, that every floor's exit door checks
## for the right key." Section A is that sentence, asked of the room that
## ships rather than of a chest this file built — a chest a test made
## always has whatever the test gave it.
##
## **Why everything else uses a bare world.** `main.tscn` has a guard who
## walks, three traps and three ledges, and a test that pins a player next
## to the chest in that room is a test that can fail because a guard
## wandered into frame. Sections B onwards build a floor, a player, a `Run`
## and a chest, which is the whole of what the feature needs — the same
## thing `test_floor_exit.gd` section G does, for the same reason.
##
## **The test contract is kept.** This file reads `chest.state`,
## `chest.ejected`, `chest.content_count()`, `loot.kind`, `loot.amount`,
## `loot.landed`, `loot.is_taken`, `run.gold` and `player.health`. The only
## methods it calls are ones the game calls: `Chest.open`, `Pickup.take`,
## `Player.take_damage`, `Run.restart`. Input goes through
## `Input.parse_input_event`.
##
## **Seconds, not frames, for every wait.** `test_floor_exit.gd`'s header
## explains why at length and it cost two red runs at 144 fps to learn:
## a budget written in frames is a different budget at every rate, and
## `Engine.physics_ticks_per_second` does not help because it reads 60 at
## all three. Waits here accumulate `get_process_delta_time()`.

const MAIN := "res://game/main.tscn"
const PLAYER := "res://features/player/player.tscn"
const CHEST := "res://features/chest/chest.tscn"

## The floor's collision surface: `Floor` sits at y 280 with a 1920 x 160
## box, so its top is 200. Written out rather than read from the scene,
## because a test that derives its expectation from the thing under test
## asserts nothing.
const FLOOR_TOP_Y := 200.0
## Where the bare world puts its chest. Nothing else stands there.
const CHEST_X := 1120.0
const CHEST_Y := 192.0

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


## **Physics frames, not main-loop iterations.** `test_roll.gd` paid for
## this one: at 144 fps a single `await process_frame` can contain ZERO
## physics steps, so a press and a release in consecutive iterations both
## land between ticks and `is_action_just_pressed` never sees the key. The
## chest reads input in `_physics_process`, so a tap has to be measured in
## the clock the chest is actually running on.
func _advance(frames := 1) -> void:
	var target := Engine.get_physics_frames() + frames
	while Engine.get_physics_frames() < target:
		await process_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _advance(1)
	_key(code, false)
	await _advance(1)


func _settle(seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		await process_frame
		t += root.get_process_delta_time()


## A floor, a player, a run and a chest. Nothing that moves on its own.
func _bare(player_x: float) -> Dictionary:
	var world := Node2D.new()
	world.name = "BareFloor"

	var ground := StaticBody2D.new()
	ground.name = "Floor"
	ground.position = Vector2(960, 280)
	ground.collision_layer = 1
	ground.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(1920, 160)
	shape.shape = rect
	ground.add_child(shape)
	world.add_child(ground)

	var run := Node.new()
	run.name = "Run"
	run.set_script(load("res://features/run/run.gd"))
	world.add_child(run)

	var player: Player = load(PLAYER).instantiate()
	player.position = Vector2(player_x, 150)
	world.add_child(player)

	var chest: Chest = load(CHEST).instantiate()
	chest.position = Vector2(CHEST_X, CHEST_Y)
	world.add_child(chest)

	root.add_child(world)
	await process_frame
	await process_frame
	return {
		&"world": world,
		&"run": run as Run,
		&"player": player,
		&"chest": chest,
	}


func _close(world: Node) -> void:
	_key(KEY_E, false)
	world.queue_free()
	await process_frame


## Godot renames the second instance of a scene to `@Area2D@16`, which is
## not a thing to read in a hundred lines of output.
func _label(item: Loot) -> String:
	return "the coin" if item.kind == Loot.Kind.GOLD else "the flask"


## Every `Loot` currently standing in a world, found by type.
func _loot_in(world: Node) -> Array[Loot]:
	var out: Array[Loot] = []
	var stack: Array[Node] = [world]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Loot:
			out.append(node)
		for child in node.get_children():
			stack.append(child)
	return out


func _init() -> void:
	await process_frame
	print("=== A · every chest in the room has contents ===")
	await _section_contents()
	print("\n=== B · a closed chest is furniture ===")
	await _section_closed()
	print("\n=== C · interact opens it, and only from arm's length ===")
	await _section_interact()
	print("\n=== D · closed, opening, open — and the contents come out last ===")
	await _section_states()
	print("\n=== E · a chest opens once ===")
	await _section_once()
	print("\n=== F · the contents are objects in the room, and they land ===")
	await _section_lands()
	print("\n=== G · walking over them is what spends them ===")
	await _section_take()
	print("\n=== H · a flask at full health is spent, not refused ===")
	await _section_wasted()
	print("\n=== I · the dead loot nothing, and a retry zeroes the gold ===")
	await _section_dead_and_restart()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## -------------------------------------------------------------- A
## The design document's own sentence, asked of `main.tscn`.
func _section_contents() -> void:
	var main: Node = load(MAIN).instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	var chests: Array[Chest] = []
	var stack: Array[Node] = [main]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Chest:
			chests.append(node)
		for child in node.get_children():
			stack.append(child)

	_check("the room contains at least one chest", chests.size() >= 1,
		"found %d" % chests.size())
	for chest in chests:
		_check("'%s' has contents" % chest.name, chest.content_count() > 0,
			"%d coins + %d flasks" % [chest.coins, chest.flasks])
		_check("'%s' is worth something" % chest.name,
			chest.gold_per_coin > 0 and chest.health_per_flask > 0,
			"%d gold each, %d health each"
			% [chest.gold_per_coin, chest.health_per_flask])
		# A chest nobody can open has contents and is still furniture.
		_check("'%s' is enabled" % chest.name, chest.enabled)
		# It has to be reachable before the boss, which on this floor means
		# west of the guard's patrol. The guard walks 1340..1500.
		_check("'%s' stands before the boss" % chest.name,
			chest.global_position.x < 1340.0,
			"x %.0f" % chest.global_position.x)

	main.queue_free()
	await process_frame


## -------------------------------------------------------------- B
func _section_closed() -> void:
	var w := await _bare(CHEST_X - 20.0)
	var chest: Chest = w[&"chest"]
	await _settle(0.5)

	_check("it starts CLOSED", chest.state == Chest.State.CLOSED)
	_check("standing next to it opens nothing",
		_loot_in(w[&"world"]).is_empty())
	_check("the player is in reach", chest.player_in_reach())
	_check("nothing was ejected", chest.ejected.is_empty())

	# Walking past is not interacting, and neither is any other key.
	await _tap(KEY_D)
	await _tap(KEY_J)
	await _settle(0.4)
	_check("walking and swinging beside it leave it shut",
		chest.state == Chest.State.CLOSED)

	await _close(w[&"world"])


## -------------------------------------------------------------- C
func _section_interact() -> void:
	# Far away first: the key is pressed, and nothing happens.
	var w := await _bare(CHEST_X - 300.0)
	var chest: Chest = w[&"chest"]
	await _settle(0.4)
	_check("300 px away, the player is not in reach",
		not chest.player_in_reach())
	await _tap(KEY_E)
	await _settle(0.4)
	_check("interact out of reach does nothing",
		chest.state == Chest.State.CLOSED)
	await _close(w[&"world"])

	# Then in reach, with the same tap.
	w = await _bare(CHEST_X - 20.0)
	chest = w[&"chest"]
	await _settle(0.4)
	await _tap(KEY_E)
	_check("interact in reach opens it",
		chest.state != Chest.State.CLOSED,
		"state %d" % chest.state)
	await _close(w[&"world"])


## -------------------------------------------------------------- D
## The document gives three states by name and says the contents eject "on
## open". So OPENING is a real interval in which the lid is back and the
## chest is still full -- and that is the half of it a bug would delete.
func _section_states() -> void:
	var w := await _bare(CHEST_X - 20.0)
	var chest: Chest = w[&"chest"]
	var sprite: Sprite2D = chest.get_node(^"Sprite2D")
	var shut_texture: Texture2D = sprite.texture
	await _settle(0.4)

	chest.open()
	_check("open() moves it to OPENING", chest.state == Chest.State.OPENING)
	_check("the lid changes at the START of OPENING",
		sprite.texture != shut_texture)
	_check("OPENING is still full", chest.ejected.is_empty())

	# Half way through the beat it must still be OPENING, or the state is
	# decoration on an instant event.
	await _settle(Chest.OPENING_SECONDS * 0.5)
	_check("half way through, it is still OPENING",
		chest.state == Chest.State.OPENING)
	_check("half way through, nothing has come out yet",
		chest.ejected.is_empty())

	await _settle(Chest.OPENING_SECONDS)
	_check("after the beat it is OPEN", chest.state == Chest.State.OPEN)
	_check("exactly content_count() things came out",
		chest.ejected.size() == chest.content_count(),
		"%d ejected, %d promised"
		% [chest.ejected.size(), chest.content_count()])

	var kinds := {}
	for item in chest.ejected:
		kinds[item.kind] = int(kinds.get(item.kind, 0)) + 1
	_check("the coins are coins", int(kinds.get(Loot.Kind.GOLD, 0)) == chest.coins,
		"%d" % int(kinds.get(Loot.Kind.GOLD, 0)))
	_check("the flasks are flasks",
		int(kinds.get(Loot.Kind.FLASK, 0)) == chest.flasks,
		"%d" % int(kinds.get(Loot.Kind.FLASK, 0)))

	await _close(w[&"world"])


## -------------------------------------------------------------- E
func _section_once() -> void:
	var w := await _bare(CHEST_X - 20.0)
	var chest: Chest = w[&"chest"]
	await _settle(0.4)

	chest.open()
	await _settle(Chest.OPENING_SECONDS * 2.0)
	var first := chest.ejected.size()

	chest.open()
	await _tap(KEY_E)
	await _tap(KEY_E)
	await _settle(Chest.OPENING_SECONDS * 2.0)
	_check("a second open() ejects nothing more",
		chest.ejected.size() == first, "%d -> %d" % [first, chest.ejected.size()])
	_check("it is still OPEN, not OPENING again",
		chest.state == Chest.State.OPEN)
	_check("the room holds one batch",
		_loot_in(w[&"world"]).size() == first)

	await _close(w[&"world"])


## -------------------------------------------------------------- F
## §7.2 is [decided]: the contents are "physical objects the player walks
## over", so they are nodes in the ROOM -- not children of the chest, and
## not entries in a list.
##
## [b]The fixture stands 300 px away for part one, and that is a finding
## rather than a convenience.[/b] The first version of this section stood
## the player 20 px from the chest, where a player who just opened it
## actually stands, and one coin never landed: it was taken at
## (1101, 169) -- in the air, over the player's head, on the way down.
## That is correct, it is what `pickup.gd` is written to do, and it meant
## the section measuring the LANDING was measuring a catch. So part one
## clears the drop zone and part two puts the player back and asserts the
## catch on purpose.
func _section_lands() -> void:
	var w := await _bare(CHEST_X - 300.0)
	var chest: Chest = w[&"chest"]
	chest.open()
	await _settle(Chest.OPENING_SECONDS * 1.5)

	for item in chest.ejected:
		_check("%s is parented to the room, not to the chest" % _label(item),
			item.get_parent() == w[&"world"])

	# They are in the air at this point, which is the thing that makes them
	# an ejection rather than a spawn.
	var airborne := 0
	for item in chest.ejected:
		if not item.landed:
			airborne += 1
	_check("they leave the chest in the air", airborne == chest.ejected.size(),
		"%d of %d" % [airborne, chest.ejected.size()])

	await _settle(2.0)
	var xs: Array[float] = []
	for item in chest.ejected:
		_check("%s landed" % _label(item), item.landed)
		_check("%s rests on the stone" % _label(item),
			absf(item.global_position.y - chest.rest_y) <= Pickup.BOB_PX + 0.5,
			"y %.2f against rest %.2f" % [item.global_position.y, chest.rest_y])
		_check("%s is above the floor, not in it" % _label(item),
			item.global_position.y < FLOOR_TOP_Y)
		xs.append(item.global_position.x)

	# A fan, not a stack: three things landing on one pixel is one thing
	# the player can see.
	xs.sort()
	var closest := 1e9
	for i in range(1, xs.size()):
		closest = minf(closest, xs[i] - xs[i - 1])
	_check("they land apart from each other", closest >= 8.0,
		"closest pair %.1f px" % closest)
	_note("landed at %s (chest x %.0f)"
		% [", ".join(xs.map(func(v: float) -> String: return "%.0f" % v)),
		chest.global_position.x])

	await _close(w[&"world"])

	# Part two: the player stands where a player stands, and catches one.
	# `pickup.gd` polls `get_overlapping_bodies()` every physics frame
	# rather than waiting for `body_entered`, which is what makes this
	# possible -- the comment there explains that it was written for a key
	# spawning UNDER the player, and this is the same property seen from
	# the other side.
	w = await _bare(CHEST_X - 20.0)
	chest = w[&"chest"]
	chest.open()
	await _settle(Chest.OPENING_SECONDS + 2.0)
	var caught := 0
	for item in chest.ejected:
		if item.is_taken and not item.landed:
			caught += 1
	_check("standing beside the chest, something is caught in the air",
		caught >= 1,
		"%d of %d caught mid-flight" % [caught, chest.ejected.size()])
	_check("the rest still landed",
		caught + _landed_count(chest) == chest.ejected.size(),
		"%d caught, %d landed" % [caught, _landed_count(chest)])

	await _close(w[&"world"])


func _landed_count(chest: Chest) -> int:
	var n := 0
	for item in chest.ejected:
		if item.landed:
			n += 1
	return n


## -------------------------------------------------------------- G
func _section_take() -> void:
	var w := await _bare(CHEST_X - 300.0)
	var chest: Chest = w[&"chest"]
	var run: Run = w[&"run"]
	var player: Player = w[&"player"]
	chest.open()
	await _settle(Chest.OPENING_SECONDS + 2.0)

	# Hurt first, so the flask has somewhere to go.
	player.take_damage(2)
	var hurt := player.health
	_check("the player is hurt before the flask",
		hurt == Player.MAX_HEALTH - 2, "health %d" % hurt)
	_check("no gold before any coin", run.gold == 0)

	var expected_gold := 0
	var expected_health := hurt
	for item in chest.ejected:
		if item.is_taken:
			continue
		# Walk the fixture onto it. The player is a fixture: it is pinned,
		# never driven by calling its own methods.
		player.global_position.x = item.global_position.x
		await _settle(0.2)
		_check("%s was taken by standing on it" % _label(item), item.is_taken)
		if item.kind == Loot.Kind.GOLD:
			expected_gold += item.amount
			_check("gold is now %d" % expected_gold, run.gold == expected_gold,
				"got %d" % run.gold)
		else:
			expected_health = mini(expected_health + item.amount,
				Player.MAX_HEALTH)
			_check("health is now %d" % expected_health,
				player.health == expected_health, "got %d" % player.health)

	_check("every item was spent", _every_taken(chest))
	_check("the gold is the chest's whole purse",
		run.gold == chest.coins * chest.gold_per_coin,
		"%d against %d" % [run.gold, chest.coins * chest.gold_per_coin])

	await _close(w[&"world"])


func _every_taken(chest: Chest) -> bool:
	for item in chest.ejected:
		if not item.is_taken:
			return false
	return true


## -------------------------------------------------------------- H
## There is no inventory -- §7.2, [decided] -- so a flask picked up at full
## health has nowhere to go. The two available designs are "it heals
## nothing" and "it cannot be picked up"; the second leaves an object in
## the room the player can never clear. Spent, and asserted, so that it is
## a decision rather than something nobody looked at.
func _section_wasted() -> void:
	var w := await _bare(CHEST_X - 300.0)
	var chest: Chest = w[&"chest"]
	var player: Player = w[&"player"]
	chest.open()
	await _settle(Chest.OPENING_SECONDS + 2.0)

	_check("the player is at full health", player.health == Player.MAX_HEALTH)
	var flask: Loot = null
	for item in chest.ejected:
		if item.kind == Loot.Kind.FLASK:
			flask = item
			break
	_check("the chest held a flask", flask != null)
	if flask != null:
		player.global_position.x = flask.global_position.x
		await _settle(0.2)
		_check("the flask was taken anyway", flask.is_taken)
		_check("and healed nothing", player.health == Player.MAX_HEALTH,
			"health %d" % player.health)
		_check("it is gone from the room, not lying there forever",
			not flask.visible)

	await _close(w[&"world"])


## -------------------------------------------------------------- I
func _section_dead_and_restart() -> void:
	var w := await _bare(CHEST_X - 300.0)
	var chest: Chest = w[&"chest"]
	var run: Run = w[&"run"]
	var player: Player = w[&"player"]
	chest.open()
	await _settle(Chest.OPENING_SECONDS + 2.0)

	# One coin first, so there is gold for the retry to take away.
	var coin: Loot = null
	for item in chest.ejected:
		if item.kind == Loot.Kind.GOLD:
			coin = item
			break
	# Guarded, because a mutation that empties the chest should make this
	# section FAIL and not crash it: a suite that stops at section I has
	# stopped checking sections I and after.
	_check("the chest held a coin", coin != null)
	if coin == null:
		await _close(w[&"world"])
		return
	player.global_position.x = coin.global_position.x
	await _settle(0.2)
	_check("one coin is gold in hand", run.gold == coin.amount,
		"%d" % run.gold)

	# Now kill the fixture and stand its corpse on the rest.
	player.take_damage(Player.MAX_HEALTH)
	await _settle(0.2)
	_check("the fixture is dead", player.health <= 0)
	var left: Array[Loot] = []
	for item in chest.ejected:
		if not item.is_taken:
			left.append(item)
	_check("there is something left to try to take", not left.is_empty())
	for item in left:
		player.global_position.x = item.global_position.x
		await _settle(0.2)
		_check("%s is not taken by a dead player" % _label(item),
			not item.is_taken)

	var before := run.gold
	run.restart()
	await process_frame
	_check("a retry zeroes the gold", run.gold == 0, "%d -> %d" % [before, run.gold])
	_check("and the run is playing again", run.state == Run.State.PLAYING)
	_note("§10 of the design document: \"Death handler -- zeroes gold, "
		+ "keeps everything else.\" A retry is the only death this game has.")

	await _close(w[&"world"])
