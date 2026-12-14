extends SceneTree

## How high a ledge the player can actually stand on, measured rather than
## derived.
##
## [b]Why this exists.[/b] Run 14 placed floors two, three and four's
## ledges by eye and shipped a floor two whose first ledge is above the
## jump's apex. The author found it in thirty seconds of play. Nothing in
## `test_floors.gd`'s 82 checks could have: every one of them asks what
## the room IS, and none asks whether a player can cross it.
##
## [b]The arithmetic says 37.56 px[/b] -- `JUMP_VELOCITY` 260 squared over
## twice `GRAVITY` 900 -- but the apex is one instant, the body is a 10x28
## box, and landing needs the feet to clear the lip with somewhere to go.
## So this walks a test ledge upward one pixel at a time and prints the
## last height the player actually ended up standing on.
##
## In the style of `audit_sight_boundary.gd` and `audit_swing_reach.gd`:
## [b]it prints a number and asserts nothing.[/b] The threshold is a
## decision made after seeing it.

const PLAYER := preload("res://features/player/player.tscn")

const GROUND_Y := 200.0
const FEET := 14.0            # the body box is 10 x 28, centred on the origin
const RUN_UP := 120.0         # room to reach full `SPEED` before the lip
const SETTLE := 40            # frames to let a spawn fall and rest
const FLIGHT := 90            # frames to finish a jump and land -- 0.578 s
                              # of airtime is 35 at 60, so this is generous


func _init() -> void:
	print("=== how high the player can get ===")
	print("  JUMP_VELOCITY 260, GRAVITY 900 -> apex %.2f px" % (260.0 * 260.0 / 1800.0))
	print("  a standing origin on the ground is y %.0f" % (GROUND_Y - FEET))
	print("")

	await _sweep("standing jump (no run-up)", 0.0)
	await _sweep("running jump", RUN_UP)

	print("=== how far across, ledge to ledge ===")
	await _gap("level, same height (both 24 px up)", 24.0, 24.0)
	await _gap("rising 28 px (24 -> 52)", 24.0, 52.0)
	await _gap("falling 40 px (64 -> 24)", 64.0, 24.0)

	print("")
	print("  Nothing above is asserted. `test_floors.gd` section I is where")
	print("  the rule that came out of these numbers is pinned.")
	quit()


## Walk the ledge up one pixel at a time and report the last height that
## the player ended the jump standing on.
func _sweep(label: String, run_up: float) -> void:
	print("--- %s ---" % label)
	var best := -1.0
	var first_miss := -1.0
	for step in range(14, 48):
		var landed := await _try(float(step), run_up)
		if landed:
			best = float(step)
		elif first_miss < 0.0:
			first_miss = float(step)
	print("  highest ledge landed on      : %.0f px above the floor" % best)
	print("  lowest ledge missed          : %.0f px" % first_miss)
	print("")


## One attempt. Build a room with a floor and one ledge `step` px above it,
## run at the ledge, jump, and answer whether the player ended up on top.
func _try(step: float, run_up: float) -> bool:
	var room := Node2D.new()
	root.add_child(room)

	var ground := _slab(Vector2(960.0, GROUND_Y + 32.0), Vector2(1920.0, 64.0))
	room.add_child(ground)

	# The ledge's top surface sits `step` px above the floor surface.
	var top := GROUND_Y - step
	var ledge := _slab(Vector2(600.0 + 64.0, top + 12.0), Vector2(128.0, 24.0))
	room.add_child(ledge)

	var player := PLAYER.instantiate() as Node2D
	player.position = Vector2(600.0 - run_up, GROUND_Y - FEET - 2.0)
	room.add_child(player)
	for i in SETTLE:
		await physics_frame

	# Hold right for the whole attempt; jump once, on the frame the run-up
	# has had its distance. A standing jump presses both on frame one.
	_hold(KEY_D, true)
	if run_up > 0.0:
		var frames := int(ceil(run_up / (96.0 / 60.0)))
		for i in mini(frames, 120):
			await physics_frame
	_tap(KEY_SPACE)
	for i in FLIGHT:
		await physics_frame
	_hold(KEY_D, false)

	var feet: float = (player as Node2D).position.y + FEET
	var on_top: bool = absf(feet - top) < 3.0
	room.queue_free()
	await physics_frame
	return on_top


## Two ledges, `from` and `to` px above the floor, with a widening gap
## between their facing edges. Reports the last gap the player cleared.
func _gap(label: String, from_h: float, to_h: float) -> void:
	print("--- %s ---" % label)
	var best := -1.0
	var first_miss := -1.0
	for gap in range(8, 96, 2):
		var ok := await _try_gap(from_h, to_h, float(gap))
		if ok:
			best = float(gap)
		elif first_miss < 0.0:
			first_miss = float(gap)
	print("  widest gap cleared           : %.0f px" % best)
	print("  narrowest gap missed         : %.0f px" % first_miss)
	print("")


func _try_gap(from_h: float, to_h: float, gap: float) -> bool:
	var room := Node2D.new()
	root.add_child(room)
	room.add_child(_slab(Vector2(960.0, GROUND_Y + 32.0), Vector2(1920.0, 64.0)))

	# A spans ..600, B starts at 600 + gap. Both 128 wide.
	var a_top := GROUND_Y - from_h
	var b_top := GROUND_Y - to_h
	room.add_child(_slab(Vector2(600.0 - 64.0, a_top + 12.0), Vector2(128.0, 24.0)))
	room.add_child(_slab(Vector2(600.0 + gap + 64.0, b_top + 12.0), Vector2(128.0, 24.0)))

	var player := PLAYER.instantiate() as Node2D
	# Standing on A, with the whole of A to build up speed across.
	player.position = Vector2(600.0 - 120.0, a_top - FEET - 2.0)
	room.add_child(player)
	for i in SETTLE:
		await physics_frame

	_hold(KEY_D, true)
	# **Jump AT the lip, not at a fixed frame.** The first version of this
	# pressed jump 24 frames in, which from a 128 px run-up put the whole
	# arc back down on A -- and reported a 10 px level gap for a jump that
	# covers 55 px. Walk until the lip is within four pixels, then go.
	# Bounded, per CLAUDE.md: the walk that never arrives must fail, not
	# hang.
	var guard_frames := 0
	while (player as Node2D).position.x < 600.0 - 6.0 and guard_frames < 240:
		await physics_frame
		guard_frames += 1
	_tap(KEY_SPACE)
	for i in FLIGHT:
		await physics_frame
	_hold(KEY_D, false)

	var feet: float = (player as Node2D).position.y + FEET
	var landed_on_b: bool = absf(feet - b_top) < 3.0 \
		and (player as Node2D).position.x > 600.0 + gap
	room.queue_free()
	await physics_frame
	return landed_on_b


func _slab(centre: Vector2, size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = centre
	body.collision_layer = 1
	body.collision_mask = 0
	var hit := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = size
	hit.shape = box
	body.add_child(hit)
	return body


func _hold(key: Key, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	ev.pressed = down
	Input.parse_input_event(ev)


func _tap(key: Key) -> void:
	_hold(key, true)
	_hold(key, false)
