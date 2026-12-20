extends SceneTree
## Capture driver for Assignment 10's WALKTHROUGH film.
##
##   WALKER_TAKE=c godot --path godot --script res://tests/capture_walkthrough.gd \
##       --write-movie out/frame.png --fixed-fps 60 --disable-vsync
##
## Normally invoked through `scripts/render_takes.py`, which supplies the 4K
## override Movie Maker needs and the per-driver `--quit-after` bound.
##
## [b]Every take is PLAYED.[/b] The driver presses keys through the real input
## map and reads public state to decide what to press next -- which is what a
## person does. Nothing here teleports the player, writes a boss's health,
## sets `has_key`, disables a collision layer or calls a decision function.
## `capture_boss_room.gd` may blind the enemies because it is taking a
## PHOTOGRAPH of a room; this file may not, because it is claiming the game
## was played. The skill's own sentence: a driver "must not teleport, set
## completion, disable collisions, or call test-only gameplay shortcuts to
## claim a played result."
##
## [b]The one thing the driver arranges is WHICH FLOOR.[/b] The floor you are
## on is `rescued.size()` (§9.0.14), so a take that wants floor three writes a
## save with two predecessors home and lets `FloorBuild` read it, exactly as
## the game does. That is set-up, not a shortcut: it is the same file the
## player's own progress would have written.
##
## [b]Takes are letters and each asserts its own outcome.[/b] A completed
## render is not the claim; the `CAPTURE OK` line is. A take that did not
## happen prints `CAPTURE FAILED` and exits nonzero, so a silent truncation
## cannot be mistaken for footage -- which is the fault this project already
## made once, when `--quit-after 900` cut `capture_boss_room.gd` off at six
## frames and the frames already written looked normal.

const MENU := "res://game/menu.tscn"
const SHRINE := "res://features/shrine/shrine.tscn"
const MAIN := "res://game/main.tscn"

const TAKES := ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m",
	"n"]

## Where a take's own save lives. Never the player's real `user://` -- §3
## rule 5, and the reason every save path in this project is injectable.
const SAVE := "user://capture_walkthrough_save.json"

var _log: Array[Dictionary] = []
var _t := 0.0
var _held := {}
var _note := ""
## Which class the running take is watching for, and every instance of it
## seen so far by id -- a COUNT of what is in the room right now answers
## "how many at once", which is a different question from "how many times".
var _watch_for := ""
var _seen: Dictionary = {}
var _watched := 0


func _init() -> void:
	var take := OS.get_environment("WALKER_TAKE")
	if take == "":
		take = "a"
	if not (take in TAKES):
		push_error("capture_walkthrough.gd knows takes %s, not %s"
			% [", ".join(TAKES), take])
		quit(2)
		return

	var ok := false
	match take:
		"a":
			ok = await _take_front_door()
		"b":
			ok = await _take_the_hall()
		"c":
			ok = await _take_the_approach()
		"d":
			ok = await _take_the_chest()
		"e":
			ok = await _take_the_boss()
		"f":
			ok = await _take_the_blacksmith()
		"g":
			ok = await _take_the_staff()
		"h":
			ok = await _take_the_merchant()
		"i":
			ok = await _take_floor_two()
		"j":
			ok = await _take_floor_three()
		"k":
			ok = await _take_floor_four()
		"l":
			ok = await _take_the_ending()
		"m":
			ok = await _take_losing()
		"n":
			ok = await _take_the_roll()

	_write_log(take)
	if ok:
		# The tick count is printed because `render_takes.py`'s `--quit-after`
		# bound is set from it, and a bound that is too low does NOT fail
		# loudly: the engine quits mid-take and the frames already written
		# look perfectly normal. That is how `capture_boss_room.gd` lost
		# two of its eight frames.
		print("CAPTURE OK  take %s: %s  [%d ticks]" % [take, _note, int(_t * 60.0)])
		quit(0)
	else:
		print("CAPTURE FAILED  take %s: %s" % [take, _note])
		quit(1)


## ---------------------------------------------------------------- take a ---
## [b]THE FRONT DOOR, BY KEYBOARD ALONE.[/b]
##
## The course asks for a title screen a keyboard can use, and the thing worth
## filming is not that it has buttons -- it is that the focus ring is visible,
## that DOWN and UP walk the ring, and that `NEW GAME` asks before it erases.
## Assignment 3's `torch.glb` turns in its own `SubViewport` behind the title
## the whole time, which is the only place in the shipped build a 3D asset is
## loaded.
func _take_front_door() -> bool:
	var menu: Node = load(MENU).instantiate()
	root.add_child(menu)
	await _frames(30)

	var relic := menu.get_node_or_null(^"Relic") as Node
	var spun_from := _relic_degrees(relic)

	await _hold(1.2)
	await _tap(KEY_DOWN)          # CONTINUE -> NEW GAME
	await _hold(0.9)
	await _tap(KEY_DOWN)          # NEW GAME -> QUIT
	await _hold(0.9)
	await _tap(KEY_UP)            # back to NEW GAME
	await _hold(0.9)
	await _tap(KEY_ENTER)         # arms it: the button becomes ERASE THE HALL?
	await _hold(1.6)
	await _action("ui_cancel")    # and backs out of it
	await _hold(1.2)

	var spun := _relic_degrees(relic) - spun_from
	var focus: Control = root.gui_get_focus_owner()
	_note = "the ring walked down, down, up; the relic turned %.1f deg; focus %s" \
		% [spun, "null" if focus == null else focus.name]
	return relic != null and spun > 5.0 and focus != null


func _relic_degrees(relic: Node) -> float:
	if relic == null or not relic.has_method("spin_degrees"):
		return 0.0
	return float(relic.call("spin_degrees"))


## ---------------------------------------------------------------- take b ---
## [b]THE HALL IS THE PROGRESS BAR.[/b]
##
## §2 is [decided] twice: nothing in this room prints a count, and the way you
## know how far you have got is that the room has more people in it. So the
## take is shot with ONE predecessor home -- a coloured figure among three
## grey outlines -- and the player walks past all of them and talks.
##
## The dialogue is the other half. `interact` opens the box, the box SWALLOWS
## that key while it is open, and `ui_cancel` closes the box rather than
## quitting to the title.
func _take_the_hall() -> bool:
	_write_save([0], "sword", 0)
	var hall: Node = load(SHRINE).instantiate()
	if hall.has_method("set") :
		hall.set("save_path", SAVE)
	root.add_child(hall)
	await _frames(30)

	await _hold(0.8)
	await _leg(KEY_D, 1.1)
	await _hold(0.5)
	await _tap(KEY_E)                 # talk to whoever is in reach
	await _hold(2.2)
	var opened := _box_open(hall)
	await _tap(KEY_E)                 # the box takes the key: it advances
	await _hold(1.8)
	await _action("ui_cancel")        # and ui_cancel closes it
	await _hold(1.0)
	var closed := not _box_open(hall)
	await _leg(KEY_D, 1.6)
	await _hold(1.0)

	_note = "a box opened (%s) and ui_cancel closed it (%s)" % [opened, closed]
	return opened and closed


func _box_open(hall: Node) -> bool:
	if not hall.has_method("dialogue"):
		return false
	var box: Object = hall.call("dialogue")
	if box == null:
		return false
	return bool(box.call("is_open"))


## ---------------------------------------------------------------- take c ---
## [b]THE APPROACH: RUN, JUMP, CUT, AND A TRAP THAT WARNS FIRST.[/b]
##
## Floor one, from the spawn eastward. The player runs, clears a ledge, meets
## the first minions and cuts them down, and crosses a spike trap -- which
## arms on the player's own layer and warns for 0.40 s before it strikes.
##
## **Held right and jumping when x stops advancing** is `test_floors.gd`
## section J's own rule, and it is here for the same reason: a route typed as
## a list of positions is a route that stops being true the next time a ledge
## moves.
func _take_the_approach() -> bool:
	var room := await _floor_room(0)
	var player := _find(room, "Player") as Player
	if player == null:
		_note = "no Player in the room"
		return false

	var swings_from := player.swing_count
	var start_x := player.global_position.x

	await _hold(0.6)
	await _advance_east(player, 560.0, 9.0)
	await _swing_a_few(player, 3)
	await _advance_east(player, 980.0, 9.0)
	await _hold(0.8)

	var moved := player.global_position.x - start_x
	var swung := player.swing_count - swings_from
	_note = "ran %.0f px east and swung %d times, health %d/%d" \
		% [moved, swung, player.health, Player.MAX_HEALTH]
	return moved > 400.0 and swung >= 3 and player.health > 0


## ---------------------------------------------------------------- take d ---
## [b]THE CHEST EJECTS INTO THE ROOM.[/b]
##
## §7.2 is [decided]: "Chests open on interact and spit their contents out as
## physical objects the player walks over. **No inventory screen interrupts a
## run.**" The absence of an inventory is the feature. So the take is the lid
## opening, the coins arcing out, and the gold counter moving as the player
## walks over them -- there is nothing else to show, and that is the point.
func _take_the_chest() -> bool:
	var room := await _floor_room(0)
	var player := _find(room, "Player") as Player
	var run := _find(room, "Run")
	if player == null or run == null:
		_note = "no Player or no Run"
		return false

	var gold_from := int(run.get("gold"))

	# Walk to the chest the way a player does, then open it.
	await _hold(0.5)
	await _advance_east(player, 1105.0, 14.0)
	await _hold(0.6)
	await _tap(KEY_E)
	await _hold(1.8)
	# Walk back and forth over whatever came out.
	await _leg(KEY_D, 0.8)
	await _hold(0.6)
	await _leg(KEY_A, 1.0)
	await _hold(1.2)

	var gained := int(run.get("gold")) - gold_from
	_note = "gold went up by %d without a menu opening" % gained
	return gained > 0


## ---------------------------------------------------------------- take e ---
## [b]THE ARENA, THE ROLL, AND THE PERSON UNDERNEATH.[/b]
##
## The take the whole game is for. Past the arch the room changes, the boss is
## the size of the thing it is, and at zero health it does not die: `_purify()`
## turns the monster into the predecessor, who turns to face you, and the key
## is thrown. The roll is in here because it is the one defensive verb and its
## i-frames are `collision_layer = 0` -- the attacker misses without knowing
## the roll exists.
func _take_the_boss() -> bool:
	var room := await _floor_room(0)
	var player := _find(room, "Player") as Player
	var run := _find(room, "Run")
	if player == null or run == null:
		_note = "no Player or no Run"
		return false

	var rolls_from := player.roll_count

	await _hold(0.5)
	await _advance_east(player, 1300.0, 16.0)
	await _hold(0.5)
	# Fight: close, swing, and roll when the boss commits.
	var boss := _boss(room)
	if boss == null:
		_note = "no boss in the arena"
		return false
	var hp_from := int(boss.get("health"))
	await _fight(player, boss, 26.0)

	# The beat the whole game is for: the music stops on the frame the last
	# blow lands, the monster becomes the person, and he turns to face you.
	# Hold on it before moving.
	await _hold(2.4)

	# Then the key, which was THROWN rather than placed, and the door at the
	# east end. Walking to both is the take: §9.0.7 made carrying the key
	# through the door the win condition, so a film that stops at the
	# purification has filmed two thirds of it.
	await _collect_the_key(player, room)
	await _advance_east(player, 1880.0, 14.0)
	await _hold(0.4)
	await _tap(KEY_E)
	await _hold(1.6)

	var purified: bool = bool(boss.get("is_purified"))
	var hp_now := int(boss.get("health"))
	_note = "boss %d -> %d hp, purified %s, rolled %d, key %s" % [
		hp_from, hp_now, purified, player.roll_count - rolls_from,
		str(run.get("has_key"))]
	return hp_now < hp_from and purified and player.health > 0


## Walks to wherever the key landed and stands on it. `pickup.gd` polls
## overlaps every physics frame rather than waiting for `body_entered`, so
## arriving is enough -- there is no take button.
func _collect_the_key(player: Player, room: Node) -> void:
	var key: Node2D = null
	for node in _all(room):
		if node is FloorKey:
			key = node as Node2D
			break
	if key == null:
		return
	# Let it finish its arc first: a key still in the air is a moving target.
	await _hold(1.0)
	var to_x := key.global_position.x
	var spent := 0.0
	var step := 1.0 / 60.0
	while spent < 8.0:
		# `taken` on `Pickup` is a SIGNAL, not a flag, and a key that has
		# been taken is freed -- so validity is the question to ask.
		if not is_instance_valid(key):
			break
		var d := to_x - player.global_position.x
		if absf(d) < 4.0:
			_press(KEY_D, false)
			_press(KEY_A, false)
		else:
			_press(KEY_D, d > 0.0)
			_press(KEY_A, d < 0.0)
		await physics_frame
		spent += step
		_t += step
	_press(KEY_D, false)
	_press(KEY_A, false)
	await _frames(6)


## ---------------------------------------------------------------- take f ---
## [b]THE BLACKSMITH HANDS OVER, AND THE LINE CONFIRMS A SWAP THAT HAS
## ALREADY HAPPENED.[/b]
##
## §9.0.17: a weapon changes what a swing DOES and never the swing. The
## player is holding the staff -- blade sprite and all -- on the frame the
## box opens, so the smith's line confirms rather than promises. Every
## script he has opens with the forge, because a smith who says "take this"
## before hello is a vending machine.
func _take_the_blacksmith() -> bool:
	var hall := await _hall([0], "sword", 0)
	var player := _find(hall, "Player") as Player
	if player == null:
		_note = "no Player in the hall"
		return false

	var before := str(hall.get("weapon_id"))
	await _hold(0.8)
	await _walk_to(player, 150.0, 6.0)   # the forge
	await _hold(0.6)
	await _tap(KEY_E)
	await _hold(2.4)
	var opened := _box_open(hall)
	await _read_to_the_end(hall, 10.0)
	await _hold(1.0)
	var after := str(hall.get("weapon_id"))

	_note = "the forge swapped %s -> %s, box opened %s" % [before, after, opened]
	return opened and before == "sword" and after == "staff"


## ---------------------------------------------------------------- take g ---
## [b]THE STAFF REACHES 216 PX AND THE WORLD STOPS IT.[/b]
##
## Neither weapon is the upgrade. The bolt masks World as well as Enemy, so
## a floor with ledges in it is a floor where the staff misses -- which is
## the row that makes the trade a trade rather than a tier.
func _take_the_staff() -> bool:
	var room := await _floor_room(0, "staff", 0)
	var player := _find(room, "Player") as Player
	if player == null:
		_note = "no Player in the room"
		return false

	await _hold(0.8)
	await _advance_east(player, 240.0, 8.0)
	await _hold(0.6)
	# Fire from well outside the sword's 40 px and watch it fly.
	var seen := 0
	for _shot in 3:
		await _tap(KEY_J)
		for _f in 24:
			await physics_frame
			_t += 1.0 / 60.0
			seen = maxi(seen, _count(room, "MagicBolt"))
		await _hold(0.5)
	await _advance_east(player, 420.0, 8.0)
	await _hold(0.8)

	_note = "the staff put %d bolt(s) in the air, health %d/%d" \
		% [seen, player.health, Player.MAX_HEALTH]
	return seen > 0 and player.health > 0


## ---------------------------------------------------------------- take h ---
## [b]THE MERCHANT HAS SOMETHING WAITING, AND SAYS SO OVER HIS HEAD.[/b]
##
## §9.0.25 moved the two sword upgrades to him and put a `!` above him when
## one is owed. What the roster has EARNED and what he has HANDED OVER are
## two different questions -- `WeaponRack.tier_for()` derives the first and
## `weapon_tier` records the second.
func _take_the_merchant() -> bool:
	var hall := await _hall([0], "sword", 0)
	var player := _find(hall, "Player") as Player
	if player == null:
		_note = "no Player in the hall"
		return false

	var waiting := bool(hall.call("upgrade_waiting"))
	var offered := int(hall.call("offered_tier"))
	var tier_from := int(hall.get("weapon_tier"))

	await _hold(1.2)                      # hold on the `!` first
	await _walk_to(player, 206.0, 6.0)
	await _hold(0.6)
	await _tap(KEY_E)
	await _hold(2.0)
	await _read_to_the_end(hall, 10.0)
	await _hold(1.4)

	var tier_now := int(hall.get("weapon_tier"))
	var still := bool(hall.call("upgrade_waiting"))
	_note = "a tier was waiting (%s, offered %d); tier %d -> %d, still waiting %s" \
		% [waiting, offered, tier_from, tier_now, still]
	return waiting and tier_now > tier_from and not still


## ---------------------------------------------------------------- take i ---
## [b]FLOOR TWO: THE SAME TREE, AND A SECOND VERB.[/b]
##
## The robot both swings and fires. §9.0.19's three bounds are why it is a
## phase and not a wall: it cannot shoot further than it can see, the wave
## outruns the player so retreating is not the answer, and the cooldown is
## longer than the band takes to cross, so WALKING AT IT always is.
func _take_floor_two() -> bool:
	return await _take_a_deeper_floor(1, "EnemyBolt", "a wave")


## ---------------------------------------------------------------- take j ---
## [b]FLOOR THREE: AN ATTACK THAT IS NOT AIMED AT A DISTANCE.[/b]
##
## A blade reaches and a bolt flies, and both start where the ENEMY is. The
## pillar starts where the PLAYER is, so backing away does not answer it --
## moving does. It warns for 0.50 s, which is 48 px of walking.
func _take_floor_three() -> bool:
	return await _take_a_deeper_floor(2, "FirePillar", "a pillar")


## ---------------------------------------------------------------- take k ---
## [b]FLOOR FOUR: A COMMITMENT THAT THE TREE CANNOT WALK OUT OF.[/b]
##
## Two blows 0.20 s apart and three shots in a row, continued by the CLOCK
## in `_physics_process` and never by the tree -- the rule the player has
## had since A7, arriving on the other side of the fight. The answer to the
## chain is the roll as a DISTANCE: 168 px/s for 0.20 s is 33.6 px against
## 28 px of reach.
func _take_floor_four() -> bool:
	return await _take_a_deeper_floor(3, "EnemyBolt", "a barrage")


## The three deeper floors are one take with three arguments: get to the
## arch, fight what is behind it, and show the thing that floor has and the
## others do not. The route is held-right-and-jump for the same reason
## `test_floors.gd` section J uses it -- a route typed as a list of
## positions stops being true the next time a ledge moves.
func _take_a_deeper_floor(floor_index: int, watch_for: String, what: String) -> bool:
	var room := await _floor_room(floor_index, "sword", 2)
	var player := _find(room, "Player") as Player
	if player == null:
		_note = "no Player in the room"
		return false

	await _hold(0.6)

	# Every floor has a chest on the approach and a flask in it. Walking
	# past one on the way to a six-health boss is not how the game is
	# played -- §9.0.9 decided a flask taken at full health is SPENT, which
	# is only a decision at all because the player is expected to arrive at
	# the chest having already been hit.
	var chest: Node2D = null
	for node in _all(room):
		if node is Chest:
			chest = node as Node2D
			break
	if chest != null:
		await _advance_east(player, chest.global_position.x - 10.0, 16.0)
		await _hold(0.5)
		await _tap(KEY_E)
		await _hold(1.6)
		await _sweep_the_loot(player, room, 5.0)

	await _advance_east(player, 1300.0, 22.0)
	await _hold(0.5)

	var boss := _boss(room)
	if boss == null:
		_note = "no boss on floor %d" % (floor_index + 1)
		return false
	var hp_from := int(boss.get("health"))

	# Watch for the floor's own verb while the fight runs.
	_watch_for = watch_for
	_watched = 0
	_seen = {}
	# Stand in the band this floor's own verb owns, then close. The three
	# bands are disjoint, so a player who walks straight onto the blade
	# never sees the other two -- which is how the first cut of this take
	# filmed floor three with the pillar cast zero times.
	await _keep_distance(player, boss, _stand_off_px(boss), 5.0)
	await _fight(player, boss, float(boss.get("strike_px")) + 6.0, 45.0)
	var seen := _watched
	_watch_for = ""
	await _hold(1.8)

	var hp_now := int(boss.get("health"))
	_note = "floor %d: boss %d -> %d hp (purified %s), %s put %d thing(s) in the room, player %d/%d" % [
		floor_index + 1, hp_from, hp_now, bool(boss.get("is_purified")),
		what, seen, player.health, Player.MAX_HEALTH]
	return hp_now == 0 and bool(boss.get("is_purified")) and seen > 0


## Walks onto everything the chest threw out, nearest first. `pickup.gd`
## polls overlaps every physics frame rather than waiting for
## `body_entered`, so arriving is the whole of taking it -- there is no
## take button. Walking a fixed distance east and back is NOT this: take k
## lost a health at the chest and left the flask on the floor, because the
## arc had put it behind the player.
func _sweep_the_loot(player: Player, room: Node, bound_s: float) -> void:
	var spent := 0.0
	var step := 1.0 / 60.0
	while spent < bound_s and player.health > 0:
		# Floor four's pilgrims are shooting the whole time. A sweep that
		# stands still to collect is a sweep that collects nothing,
		# which is how this take died at the chest at x 557.
		if _bolt_incoming(player, 60.0) and player.is_on_floor() \
			and not player.is_locked():
			await _tap_held(KEY_SPACE)
		# And it fights while it collects. A sweep that only walks is a
		# player standing still in a room with crawlers in it, which is
		# how floor two arrived at the arch dead in one run of two.
		var near := _nearest_enemy(player, 46.0)
		if near != null and not player.is_locked():
			_press(KEY_D, false)
			_press(KEY_A, false)
			await _tap(KEY_J)
			spent += 2.0 * step
			continue
		var target: Node2D = null
		var best := 72.0
		for node in _all(room):
			var loot := node as Loot
			if loot == null or not is_instance_valid(loot):
				continue
			var d: float = absf(loot.global_position.x - player.global_position.x)
			if d < best:
				best = d
				target = loot
		if target == null:
			break
		var to := target.global_position.x - player.global_position.x
		if absf(to) < 3.0:
			# Standing on it and it is still here: it is still in the air.
			_press(KEY_D, false)
			_press(KEY_A, false)
		else:
			_press(KEY_D, to > 0.0)
			_press(KEY_A, to < 0.0)
		await physics_frame
		spent += step
		_t += step
	_press(KEY_D, false)
	_press(KEY_A, false)
	await _frames(8)


## Where to stand so the floor's outermost verb is the one in range. Read
## off the boss itself and never typed: a distance typed here is a distance
## that stops being true the next time a resource moves.
func _stand_off_px(boss: Node) -> float:
	# The OUTER edge of the band, not its middle. A bolt crossing 180 px
	# gives more than twice the warning one crossing 114 px does, and the
	# answer to a barrage is airtime -- which has to be started before the
	# shot arrives. Floor four lost three of five health standing in the
	# middle of its own band.
	var pillar := float(boss.get("pillar_px"))
	if pillar > 0.0:
		return pillar * 0.92
	var volley := float(boss.get("volley_px"))
	if volley > 0.0:
		return volley * 0.92
	return float(boss.get("strike_px")) + 40.0


## ---------------------------------------------------------------- take l ---
## [b]FOUR OF FOUR HOME IS THE ENDING.[/b]
##
## The stair SEALS -- `floor_build` would otherwise send the player back
## down to floor four -- and reading the goddess's last script to its end
## starts the ascent. Everybody except her goes up. Nothing in the room
## prints a count, which is §2 [decided]: the room is the progress bar.
func _take_the_ending() -> bool:
	var hall := await _hall([0, 1, 2, 3], "sword", 2)
	var player := _find(hall, "Player") as Player
	if player == null:
		_note = "no Player in the hall"
		return false

	var last := bool(hall.call("is_last_hall"))
	var can := bool(hall.call("can_descend"))
	var home := int(hall.call("people_home"))

	await _hold(1.6)                       # four coloured figures, no label
	await _walk_to(player, 300.0, 7.0)     # the goddess
	await _hold(0.6)
	await _tap(KEY_E)
	await _hold(2.2)
	await _read_to_the_end(hall, 18.0)
	await _hold(1.0)

	var ascent: Object = hall.call("ascension")
	var running := ascent != null and bool(ascent.call("is_running"))
	# Hold through the ascent itself: the figures rise, the veil comes up,
	# the card fades in.
	await _hold(9.0)

	_note = "last hall %s, stair sealed %s, %d home, the ascent began %s" \
		% [last, not can, home, running]
	return last and not can and home == 4 and running


## ---------------------------------------------------------------- take m ---
## [b]LOSING, AND THE THING THE GAME DOES NOT DO ABOUT IT.[/b]
##
## A walkthrough that only ever wins is a trailer. §7.5 is [decided] on four
## points and three of them are refusals: **no game-over screen** -- the card
## sits over the room you died in -- **no run counter**, all gold lost rather
## than dropped, and purified bosses stay purified. The two doors are not the
## same two the cleared card offers: §9.0.10 moved them apart, because a
## cleared floor offering TRY AGAIN is the card arguing with the game.
##
## Pause is in here for the same reason. Nothing in this project had ever
## paused before A10, and `process_mode` had never been set on anything.
func _take_losing() -> bool:
	var room := await _floor_room(0)
	var player := _find(room, "Player") as Player
	var run := _find(room, "Run")
	if player == null or run == null:
		_note = "no Player or no Run"
		return false

	# Pause, hold on the panel, and resume. `ui_cancel` is read by
	# `_unhandled_input`, which `Input.parse_input_event` does not reach
	# from a `SceneTree` script -- §9.0.13 found that and the note is in
	# `test_menu.gd`. So it goes in as an action.
	await _hold(0.8)
	await _advance_east(player, 240.0, 8.0)
	await _hold(0.5)
	await _action("ui_cancel")
	await _hold(2.2)
	var paused := _card_title(room) == "PAUSED"
	await _action("ui_cancel")
	await _hold(1.2)
	var resumed := not _card_up(room)

	# Earn something, so that losing it means something.
	await _advance_east(player, 1105.0, 16.0)
	await _hold(0.5)
	await _tap(KEY_E)
	await _hold(1.6)
	await _sweep_the_loot(player, room, 5.0)
	var gold := int(run.get("gold"))

	# Then east with the sword down, into the arena, and stand there. Not
	# a scripted death: the same keys, with the fighting left out, which
	# is what being out of your depth looks like.
	await _walk_unarmed(player, 1460.0, 22.0)
	var spent := 0.0
	var step := 1.0 / 60.0
	while spent < 22.0 and player.health > 0:
		await physics_frame
		spent += step
		_t += step
	await _hold(2.6)

	var lost := int(run.get("state")) == 2          # Run.State.LOST
	var title := _card_title(room)
	var doors := _card_doors(room)
	# Walk the two doors, so the film shows both rather than claiming them.
	await _tap(KEY_DOWN)
	await _hold(1.6)
	await _tap(KEY_UP)
	await _hold(1.4)

	_note = "paused %s, resumed %s, carried %d gold, lost %s, card \"%s\" offering %s" \
		% [paused, resumed, gold, lost, title, doors]
	return paused and resumed and gold > 0 and lost and title == "THE LOST" \
		and doors == "TRY AGAIN / TO THE SHRINE"


func _card_up(room: Node) -> bool:
	var panel := room.get_node_or_null(^"Overlay/Panel") as CanvasItem
	return panel != null and panel.visible


func _card_title(room: Node) -> String:
	var label := room.get_node_or_null(^"Overlay/Panel/Rows/Title") as Label
	if label == null or not _card_up(room):
		return ""
	return label.text


func _card_doors(room: Node) -> String:
	var a := room.get_node_or_null(^"Overlay/Panel/Rows/Primary") as Button
	var b := room.get_node_or_null(^"Overlay/Panel/Rows/Secondary") as Button
	# **Only while the panel is up.** A hidden panel still holds whatever
	# it last said, so a take that reads these labels after resuming reads
	# RESUME / QUIT TO MENU and believes it is looking at the death card.
	if a == null or b == null or not _card_up(room):
		return ""
	return "%s / %s" % [a.text, b.text]


## ---------------------------------------------------------------- take n ---
## [b]THE ROLL, AND THE SAME TRAP TWICE.[/b]
##
## Thirteen takes were rendered before anyone read the input logs, and not one
## of them contains a single press of K. `_fight` rolls only when the boss's
## `Attack` is already monitoring and the player is inside it, which is a
## window of 0.100 s the driver spends backing away from. **A feature the film
## claims and the footage does not show is a claim, not evidence** -- so this
## take exists for no other reason than to press the key.
##
## It is the same plate, crossed twice. Walking: the trap sees the player on
## layer 2, warns for 0.40 s, fires, and takes a health. Rolling: `invulnerable`
## is `collision_layer = 0` -- the player leaves layer 2 for 0.050 s .. 0.250 s
## -- so the spikes come up through nobody. §9.0.8 measured that window at
## exactly twice `Guard.STRIKE_ACTIVE`, and the trap does not know the roll
## exists; it masks layer 2 like every attacker in this game.
##
## **The control is half the take.** A roll that comes out unhurt proves
## nothing on its own, because an unarmed plate would look the same. The first
## crossing is what makes the second one evidence.
func _take_the_roll() -> bool:
	var room := await _floor_room(0)
	var player := _find(room, "Player") as Player
	if player == null:
		_note = "no Player in the room"
		return false

	# The first plate east of the spawn, found rather than typed: floor one's
	# traps have moved twice in this assignment (§9.0.18, §9.0.20).
	var trap: SpikeTrap = null
	for node in _all(room):
		if node is SpikeTrap and node.global_position.x > player.global_position.x:
			if trap == null or node.global_position.x < trap.global_position.x:
				trap = node
	if trap == null:
		_note = "no SpikeTrap east of the player"
		return false

	# A lambda captures a local BY VALUE and a Dictionary by reference --
	# §9.0.21 lost a whole check to the first half of that sentence.
	var tally := {"warned": 0, "fired": 0, "hit": 0}
	trap.warning_started.connect(func() -> void: tally["warned"] += 1)
	trap.fired.connect(func() -> void: tally["fired"] += 1)
	trap.player_hit.connect(func() -> void: tally["hit"] += 1)

	var health_from := player.health

	# ---- the control: walk onto it and stand there -------------------------
	await _hold(0.7)
	_press(KEY_D, true)
	var spent := 0.0
	while spent < 4.0 and trap.state != SpikeTrap.State.WARNING:
		await physics_frame
		spent += 1.0 / 60.0
		_t += 1.0 / 60.0
	# The detector is a band the player's own speed sizes, so the warning
	# starts WEST of the spikes: keep walking into them, then stand.
	await _hold(0.30)
	_press(KEY_D, false)
	await _hold(1.4)

	var walked_hit := int(tally["hit"])
	var health_mid := player.health

	# ---- back off and wait for the plate to come back up -------------------
	await _leg(KEY_A, 0.9)
	await _hold(0.4)
	spent = 0.0
	while spent < 3.0 and trap.state != SpikeTrap.State.ARMED:
		await physics_frame
		spent += 1.0 / 60.0
		_t += 1.0 / 60.0

	# ---- the roll: same approach, and K instead of standing still ----------
	var rolls_from := player.roll_count
	var fired_from := int(tally["fired"])
	_press(KEY_D, true)
	spent = 0.0
	while spent < 4.0 and trap.state != SpikeTrap.State.WARNING:
		await physics_frame
		spent += 1.0 / 60.0
		_t += 1.0 / 60.0
	# **The roll is timed against the TRAP's own clock, not against a hold.**
	# The first version of this take counted 0.35 s from the frame the warning
	# was noticed, which put `IFRAME_FROM` 0.030 s LATE -- the spikes came up
	# through a player who was three frames from being invulnerable, and the
	# take failed with `rolled across it: hit 1`.
	spent = 0.0
	while spent < 1.0 and trap.warning_remaining() > 0.14:
		await physics_frame
		spent += 1.0 / 60.0
		_t += 1.0 / 60.0
	_press(KEY_D, false)
	await _tap(KEY_K)
	await _hold(1.2)

	var rolled_hit := int(tally["hit"]) - walked_hit
	var health_end := player.health

	# ---- three more, on open ground, for the camera ------------------------
	for _i in 3:
		_press(KEY_D, true)
		await _tap(KEY_K)
		await _hold(0.55)
	_press(KEY_D, false)
	await _hold(0.8)

	var rolls := player.roll_count - rolls_from
	_note = ("walked onto the plate: hit %d, health %d -> %d; "
		+ "rolled across it: hit %d, health %d; %d rolls, %d firings") 		% [walked_hit, health_from, health_mid,
			rolled_hit, health_end, rolls, int(tally["fired"])]
	return walked_hit >= 1 and health_mid < health_from 		and rolled_hit == 0 and health_end == health_mid 		and int(tally["fired"]) > fired_from and rolls >= 4


## -------------------------------------------------------------- fixtures ---


## Builds `main.tscn` and applies the floor whose index is given, the way the
## game does -- by writing the save the floor is read from. `floor_index` 0 is
## floor one.
func _floor_room(floor_index: int, weapon_id := "sword", tier := 0) -> Node:
	var rescued: Array[int] = []
	for i in floor_index:
		rescued.append(i)
	_write_save(rescued, weapon_id, tier)

	var room: Node = load(MAIN).instantiate()
	root.add_child(room)
	await _frames(12)

	# `main.gd:51` points `FloorBuild` at the player's REAL save and calls
	# `apply(_choose())`, so a room instantiated headlessly is whatever
	# floor the author last reached -- which is how take e spent an
	# afternoon fighting floor two's robot while the note said floor one.
	# The take re-asks the same question against ITS OWN save, through the
	# same two public calls the game makes. No floor is written directly.
	var build := _find(room, "FloorBuild") as FloorBuild
	if build != null:
		build.save_path = SAVE
		build.apply(build._choose())
		await _frames(8)
	# `main.gd:61` equips from the REAL save too, for the same reason and
	# with the same consequence. Re-asked against the take's own file,
	# through `WeaponRack.held()` and `Player.equip()` -- the game's own
	# two calls, at the game's own call site.
	var player := _find(room, "Player") as Player
	if player != null:
		var saved := SaveFile.new(SAVE).load_best()
		var blade := WeaponRack.held(saved.weapon_id, saved.weapon_tier)
		if blade != null:
			player.equip(blade)

	# Let both bodies finish falling: a take that starts while they are in
	# the air is measuring a diagonal.
	await _frames(30)
	return room


## Builds the hall against the take's own save. `shrine_boot.gd` supplies
## the player's REAL save when `save_path` is empty -- §9.0.12 caught that
## once already -- so the path goes in before the node is in the tree.
func _hall(rescued: Array[int], weapon_id: String, tier: int) -> Node:
	_write_save(rescued, weapon_id, tier)
	var hall: Node = load(SHRINE).instantiate()
	hall.set("save_path", SAVE)
	root.add_child(hall)
	await _frames(30)
	return hall


## Walks to `to_x` in either direction and stops there. The hall is flat, so
## there is no jump in it.
func _walk_to(player: Player, to_x: float, bound_s: float) -> void:
	var spent := 0.0
	var step := 1.0 / 60.0
	while spent < bound_s:
		var d := to_x - player.global_position.x
		if absf(d) < 4.0:
			break
		_press(KEY_D, d > 0.0)
		_press(KEY_A, d < 0.0)
		await physics_frame
		spent += step
		_t += step
	_press(KEY_D, false)
	_press(KEY_A, false)
	await _frames(6)


## Taps `interact` until the box runs out of script. An open box SWALLOWS
## that key, which is what makes one key advance a conversation and open a
## chest without the two ever meeting.
func _read_to_the_end(hall: Node, bound_s: float) -> void:
	var spent := 0.0
	while spent < bound_s and _box_open(hall):
		await _tap(KEY_E)
		await _hold(1.3)
		spent += 1.4


## How many live nodes of a class are in the room right now.
func _count(from: Node, cls: String) -> int:
	var n := 0
	for node in _all(from):
		if node.is_class(cls) or node.get_script() != null \
			and _script_name(node) == cls:
			n += 1
	return n


func _script_name(node: Node) -> String:
	var s: Script = node.get_script()
	if s == null:
		return ""
	return s.get_global_name()


func _write_save(rescued: Array[int], weapon_id: String, tier: int) -> void:
	var save := SaveFile.new(SAVE)
	save.erase_rescued()
	if not rescued.is_empty():
		save.save_rescued(rescued)
	save.save_weapon(weapon_id)
	if tier > 0:
		save.save_weapon_tier(tier)


func _find(from: Node, named: String) -> Node:
	if from.name == named:
		return from
	for child in from.get_children():
		var hit := _find(child, named)
		if hit != null:
			return hit
	return null


func _boss(room: Node) -> Node:
	for node in _all(room):
		if node is Guard and bool(node.get("is_boss")):
			return node
	return null


func _all(from: Node) -> Array[Node]:
	var out: Array[Node] = [from]
	for child in from.get_children():
		out.append_array(_all(child))
	return out


## ------------------------------------------------------------- the hands ---


## Holds right until the player is past `to_x`, jumping whenever x stops
## advancing. Bounded in SECONDS and awaiting the PHYSICS frame, because
## `--fixed-fps` is the render rate and `physics_ticks_per_second` stays 60 --
## §9.0.15's rule, which cost four red floors that were all fine.
func _advance_east(player: Player, to_x: float, bound_s: float) -> void:
	await _advance(player, to_x, bound_s)


## Holds right until the player is past `to_x`, jumping whenever x stops
## advancing and CUTTING DOWN whatever is in the way. Bounded in SECONDS and
## awaiting the PHYSICS frame, because `--fixed-fps` is the render rate and
## `physics_ticks_per_second` stays 60 -- §9.0.15's rule, which cost four red
## floors that were all fine.
##
## **It fights as it goes, and the first version did not.** Holding right
## through floor one's three minions and three traps put the player at 1 of 5
## health by x 884 and dead by 947, which is not a walkthrough, it is a
## recording of someone being mauled. A player walks into a room and deals
## with what is in it.
func _advance(player: Player, to_x: float, bound_s: float) -> void:
	var spent := 0.0
	var last_x := player.global_position.x
	var stuck := 0.0
	var step := 1.0 / 60.0
	var _blocked := 0.0
	while player.global_position.x < to_x and spent < bound_s:
		if player.health <= 0:
			break
		await physics_frame
		spent += step
		_t += step

		# Floor four's pilgrims are the first ARMED minions in this game,
		# so the approach itself has to be dodged through. The roll is the
		# answer and not the jump: its i-frames are `collision_layer = 0`,
		# so a bolt of any height misses without knowing the roll exists.
		if _bolt_incoming(player, 60.0) and player.is_on_floor() \
			and not player.is_locked():
			await _tap_held(KEY_SPACE)
			spent += step
		if _pillar_under(player, 36.0):
			_press(KEY_D, false)
			_press(KEY_A, true)
			continue
		_press(KEY_A, false)

		var foe := _nearest_east(player, 46.0)
		if foe != null and not player.is_locked():
			_press(KEY_D, false)
			await _tap(KEY_J)
			spent += 2.0 * step
			continue

		# A trap warns for 0.40 s on the player's own layer before it
		# strikes, which is the whole point of it -- so the driver WAITS
		# the cycle out rather than sprinting through the warning. Take e
		# reached the door at 1 health and then died on the trap at 1740,
		# which is footage of the warning being ignored.
		#
		# **46 px, and the first version stopped at 32.** The `HurtArea` is
		# 16 px wide and the player's body is 10, so a player standing 12
		# px from the plate is standing ON it -- take k lost two health at
		# x 608 to the trap at 620 while the driver believed it had
		# stopped short. 46 also clears the cycle: the retract ends 0.80 s
		# in and the cooldown runs 0.60 s, against 0.48 s to walk 46 px.
		# Waiting is bounded, because a plate that has already fired at
		# this player LATCHES: `DetectArea.body_entered` fires on a
		# CROSSING (§9.0.8), so a trap that returns to ARMED while the
		# player is still standing inside its detector never warns again
		# and never fires again. Take k stood in front of floor four's
		# second plate for the whole 22 s bound waiting for a cycle that
		# could not come. After 1.2 s of nothing happening, walk.
		if _hot_trap_ahead(player, 46.0) and _blocked < 1.2:
			_press(KEY_D, false)
			_blocked += step
			continue
		if not _hot_trap_ahead(player, 46.0):
			_blocked = 0.0

		_press(KEY_D, true)
		var x := player.global_position.x
		if absf(x - last_x) < 0.4:
			stuck += step
			if stuck > 0.18 and player.is_on_floor():
				await _tap_held(KEY_SPACE)
				stuck = 0.0
		else:
			stuck = 0.0
		last_x = x
	_press(KEY_D, false)
	await _frames(4)


## Holds right to `to_x` and jumps when it stops advancing, and does
## NOTHING else -- no swing, no roll, no waiting out a trap. It is the
## route take m needs, because a driver that fights its way east does not
## die, and the film has to show losing.
func _walk_unarmed(player: Player, to_x: float, bound_s: float) -> void:
	var spent := 0.0
	var last_x := player.global_position.x
	var stuck := 0.0
	var step := 1.0 / 60.0
	while player.global_position.x < to_x and spent < bound_s:
		if player.health <= 0:
			break
		_press(KEY_D, true)
		await physics_frame
		spent += step
		_t += step
		var x := player.global_position.x
		if absf(x - last_x) < 0.4:
			stuck += step
			if stuck > 0.18 and player.is_on_floor():
				await _tap_held(KEY_SPACE)
				stuck = 0.0
		else:
			stuck = 0.0
		last_x = x
	_press(KEY_D, false)
	await _frames(4)


## The nearest living enemy in front of the player, within `reach`. Reads
## position and health and nothing else.
func _nearest_east(player: Player, reach: float) -> Guard:
	var root: Node = player.get_tree().current_scene
	if root == null:
		root = player.get_parent()
	var best: Guard = null
	var best_d := reach
	for node in _all(root):
		var foe := node as Guard
		if foe == null:
			continue
		if foe.health <= 0 or foe.is_purified:
			continue
		var d: float = foe.global_position.x - player.global_position.x
		if d >= -6.0 and d < best_d:
			best_d = d
			best = foe
	return best


## The nearest living enemy on EITHER side, within `reach`. `_nearest_east`
## looks forward because the approach only ever walks forward; a sweep
## turns around.
func _nearest_enemy(player: Player, reach: float) -> Guard:
	var top: Node = player.get_tree().current_scene
	if top == null:
		top = player.get_parent()
	var best: Guard = null
	var best_d := reach
	for node in _all(top):
		var foe := node as Guard
		if foe == null:
			continue
		if foe.health <= 0 or foe.is_purified:
			continue
		var d: float = absf(foe.global_position.x - player.global_position.x)
		if d < best_d:
			best_d = d
			best = foe
	return best


## True while a spike trap close enough to matter is past its warning and
## not yet safe. Reads `state` and nothing else.
func _hot_trap_ahead(player: Player, reach: float) -> bool:
	var root: Node = player.get_tree().current_scene
	if root == null:
		root = player.get_parent()
	for node in _all(root):
		var trap := node as SpikeTrap
		if trap == null:
			continue
		var d: float = trap.global_position.x - player.global_position.x
		if d < -14.0 or d > reach:
			continue
		# The plate is crossed in COOLDOWN and at no other time. A trap
		# sitting ARMED under the player's nose is a trap that warns the
		# moment it sees them, with the player already standing on it --
		# which is how take k lost a health at x 1189 to the plate at
		# 1190 while the driver believed it had stopped short.
		if trap.state == SpikeTrap.State.COOLDOWN:
			continue
		if trap.state == SpikeTrap.State.ARMED:
			if d < 26.0:
				return true
			continue
		return true
	return false


func _swing_a_few(player: Player, times: int) -> void:
	for _i in times:
		await _tap(KEY_J)
		await _hold(0.55)


## Closes, swings, and rolls when the boss is committed. Reads only public
## state and presses only real keys.
func _fight(player: Player, boss: Node, reach: float, bound_s := 16.0) -> void:
	var spent := 0.0
	var attack := boss.get_node_or_null(^"Attack")
	var back_off := 0.0
	# A ledge is a wall to anyone who does not jump. Floor four's step at
	# x 1120 pinned this take against its west face for the whole 45 s
	# bound, holding right, 106 px from a bishop it never touched.
	var last_x := player.global_position.x
	var stuck := 0.0
	while spent < bound_s and player.health > 0 and int(boss.get("health")) > 0:
		await physics_frame
		var step := 1.0 / 60.0
		spent += step
		_t += step
		_tally(boss)

		# Hazards first. A bolt is answered in the air -- floor four's
		# barrage lasts 0.350 s against 0.395 s of airtime above its top
		# edge -- and a pillar is answered on the ground, because it
		# starts where the PLAYER is and only moving takes you out of it.
		if _pillar_under(player, 36.0):
			var away_from := signf(player.global_position.x - boss.global_position.x)
			if away_from == 0.0:
				away_from = 1.0
			_press(KEY_D, away_from > 0.0)
			_press(KEY_A, away_from < 0.0)
			continue
		# **The jump, not the roll.** §9.0.22 derived floor four's barrage
		# against the airtime above the bolt's top edge -- 0.395 s of air
		# against 0.350 s of barrage -- and a jump keeps horizontal
		# control, so the player goes on closing while it is in the air.
		# A roll stops dead for 0.300 s and cannot be steered, which is
		# how this take spent forty-five seconds at 87 px from the bishop
		# and swung ZERO times.
		if _bolt_incoming(player, 60.0) and player.is_on_floor() \
			and not player.is_locked():
			await _tap_held(KEY_SPACE)

		var away := absf(player.global_position.x - boss.global_position.x)
		var committed := attack != null and bool(attack.get("monitoring"))
		if committed and away < reach + 14.0 and not player.is_locked():
			await _tap(KEY_K)              # roll out of the strike
			back_off = 0.45
			continue

		# Hit and run. Standing inside the blade trading blow for blow is
		# how the first version of this take arrived at the arch with one
		# health and died on floor three with the pillar never cast: a
		# boss that out-healths you wins a slugging match by arithmetic.
		if back_off > 0.0:
			back_off -= step
			_press(KEY_D, player.global_position.x > boss.global_position.x)
			_press(KEY_A, player.global_position.x < boss.global_position.x)
			continue

		if away > reach:
			_press(KEY_D, player.global_position.x < boss.global_position.x)
			_press(KEY_A, player.global_position.x > boss.global_position.x)
			if absf(player.global_position.x - last_x) < 0.4:
				stuck += step
				if stuck > 0.18 and player.is_on_floor():
					await _tap_held(KEY_SPACE)
					stuck = 0.0
			else:
				stuck = 0.0
		else:
			stuck = 0.0
			_press(KEY_D, false)
			_press(KEY_A, false)
			if not player.is_locked():
				await _tap(KEY_J)
				back_off = 0.70
		last_x = player.global_position.x
	_press(KEY_D, false)
	_press(KEY_A, false)


## Stands at `want` px from the boss for `seconds`, dodging what comes. This
## is where a ranged verb gets filmed: the three bands are DISJOINT, so a
## player who closes straight to the blade never sees the other two.
func _keep_distance(player: Player, boss: Node, want: float, seconds: float) -> void:
	var spent := 0.0
	var step := 1.0 / 60.0
	# Standing off costs health, and a take that spends all of it here has
	# nothing left for the fight. Two is the floor: it is enough to get in
	# and still be standing when the boss turns back into a person.
	while spent < seconds and player.health > 2 and int(boss.get("health")) > 0:
		await physics_frame
		spent += step
		_t += step
		_tally(boss)

		if _pillar_under(player, 36.0):
			var away_from := signf(player.global_position.x - boss.global_position.x)
			if away_from == 0.0:
				away_from = 1.0
			_press(KEY_D, away_from > 0.0)
			_press(KEY_A, away_from < 0.0)
			continue
		if _bolt_incoming(player, 60.0) and player.is_on_floor() \
			and not player.is_locked():
			await _tap_held(KEY_SPACE)

		var away := absf(player.global_position.x - boss.global_position.x)
		var toward: bool = player.global_position.x < boss.global_position.x
		if not toward:
			# Past the boss: the arena is behind us and backing further
			# east is the door, not a distance.
			_press(KEY_D, false)
			_press(KEY_A, true)
		elif away > want + 12.0:
			_press(KEY_D, toward)
			_press(KEY_A, not toward)
		elif away < want - 12.0:
			_press(KEY_D, not toward)
			_press(KEY_A, toward)
		else:
			_press(KEY_D, false)
			_press(KEY_A, false)
	_press(KEY_D, false)
	_press(KEY_A, false)


## Records every instance of the class the running take is watching for.
## A COUNT of what is in the room right now answers "how many at once",
## which is a different question from "how many times".
func _tally(near: Node) -> void:
	if _watch_for == "":
		return
	var top: Node = near.get_tree().current_scene
	if top == null:
		top = near.get_parent()
	for node in _all(top):
		if _script_name(node) == _watch_for:
			_seen[node.get_instance_id()] = true
	_watched = _seen.size()


## A fire pillar standing close enough to the player to burn them.
func _pillar_under(player: Player, reach: float) -> bool:
	var top: Node = player.get_tree().current_scene
	if top == null:
		top = player.get_parent()
	for node in _all(top):
		var fire := node as FirePillar
		if fire == null:
			continue
		if fire.state == FirePillar.State.DONE:
			continue
		if absf(fire.global_position.x - player.global_position.x) < reach:
			return true
	return false


## An enemy bolt heading at the player, close and roughly level with them.
func _bolt_incoming(player: Player, reach: float) -> bool:
	var top: Node = player.get_tree().current_scene
	if top == null:
		top = player.get_parent()
	for node in _all(top):
		var bolt := node as EnemyBolt
		if bolt == null:
			continue
		var to: Vector2 = player.global_position - bolt.global_position
		if absf(to.x) > reach or absf(to.y) > 26.0:
			continue
		# Only the ones actually coming this way.
		if signf(to.x) == signf(bolt.get("direction")) or bolt.get("direction") == null:
			return true
	return false


func _press(code: Key, pressed: bool) -> void:
	if bool(_held.get(code, false)) == pressed:
		return
	_held[code] = pressed
	_key(code, pressed)
	_log.append({"t": snappedf(_t, 0.001), "key": OS.get_keycode_string(code),
		"down": pressed})


func _tap(code: Key) -> void:
	_press(code, true)
	await physics_frame
	_t += 1.0 / 60.0
	_press(code, false)
	await physics_frame
	_t += 1.0 / 60.0


## A tap that does not disturb a key already held down.
func _tap_held(code: Key) -> void:
	_key(code, true)
	_log.append({"t": snappedf(_t, 0.001), "key": OS.get_keycode_string(code),
		"down": true})
	await physics_frame
	_t += 1.0 / 60.0
	_key(code, false)
	_log.append({"t": snappedf(_t, 0.001), "key": OS.get_keycode_string(code),
		"down": false})
	await physics_frame
	_t += 1.0 / 60.0


## `ui_cancel` is read by `_unhandled_input`, and `Input.parse_input_event`
## does not reach that from a `SceneTree` script -- §9.0.13 spent twenty
## minutes on this and `test_dialogue.gd:443` is where the answer is written
## down. `interact` works through the normal path because `shrine.gd` POLLS
## it with `is_action_just_pressed` instead.
func _action(name: String) -> void:
	var e := InputEventAction.new()
	e.action = name
	e.pressed = true
	root.get_viewport().push_input(e)
	_log.append({"t": snappedf(_t, 0.001), "action": name, "down": true})
	await physics_frame
	_t += 1.0 / 60.0
	var up := InputEventAction.new()
	up.action = name
	up.pressed = false
	root.get_viewport().push_input(up)
	await physics_frame
	_t += 1.0 / 60.0


func _leg(code: Key, seconds: float) -> void:
	_press(code, true)
	await _hold(seconds)
	_press(code, false)


func _hold(seconds: float) -> void:
	var spent := 0.0
	while spent < seconds:
		await physics_frame
		spent += 1.0 / 60.0
		_t += 1.0 / 60.0


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## The input log is the film's evidence that the take was DRIVEN rather than
## described. `check_reel_tracked.py` wants it committed beside the frames.
## Writes the take's input log. `coverage.json` names this file as the
## capture's `input_log` and `verify_walkthrough.py` requires it to exist and
## be non-empty, so where it lands is not cosmetic.
##
## **`WALKER_LOG_DIR` wins, and the first version ignored it.**
## `render_takes.py` sets that variable to `<render-root>/logs` and
## `encode_captures.py` copies the log from there to sit beside the MP4 it
## describes. A driver that writes to `out/logs` regardless produces a 4K
## render with no evidence attached to it, and nothing says so -- the render
## succeeds, the frames are right, and the log is in the wrong folder.
func _write_log(take: String) -> void:
	var absolute := OS.get_environment("WALKER_LOG_DIR")
	var path := ""
	if absolute != "":
		DirAccess.make_dir_recursive_absolute(absolute)
		path = absolute.path_join("take-%s-inputs.jsonl" % take)
	else:
		var dir := "out/logs"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(
			"res://../" + dir))
		path = "res://../%s/take-%s-inputs.jsonl" % [dir, take]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_warning("could not write the input log to %s" % path)
		return
	for row in _log:
		f.store_line(JSON.stringify(row))
	f.close()
	print("  input log: %s, %d rows" % [path, _log.size()])
