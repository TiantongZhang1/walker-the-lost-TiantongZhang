extends SceneTree
## Assignment 10 — the blacksmith's two upgrades on the sword line.
##
##   ./scripts/run-test.sh test_upgrade.gd 60      (also 30 and 144)
##
## **What the author asked for:** *现在处理一下铁匠，第一次升级是在打完第一层，
## 升级后剑变长，第二次升级是打完第三层，升级之后挥刀会发出剑气* — the first
## upgrade is after clearing floor one and makes the sword longer; the
## second is after clearing floor three and makes a swing throw a cut.
##
## | Section | What it asks |
## |---|---|
## | A | three blades, one id — a tier is not something a save file holds |
## | B | the box follows the blade by ratio, and tier zero IS `player.tscn` |
## | C | the roster decides the tier, and it is a DEPTH and not a count |
## | D | the real `Hitbox` on a real player, per blade, both facings |
## | E | the keen blade cuts AND throws; the others throw nothing |
## | F | the hall hands over the right blade, swap and all |
##
## **The claim this file exists to pin down is that `blade_px` is one
## number with two consumers** — the picture and the reach. §9.0.16 named
## "one number, two consumers" as this repository's recurring fault, and
## `guard.gd`'s `fit_attack_to_reach` is the same move on the other side of
## the fight. So section A asks the PNG how tall it is, section B asks the
## arithmetic, and section D asks the node.
##
## **The test contract is kept.** It reads the rack's and the resources'
## public surface, the PNGs' own sizes, `player.weapon`,
## `player.bolts_fired`, `player.facing`, `Hitbox`'s shape and position,
## `guard.health`, `shrine.weapon_id`, and the save file's bytes at a path
## it chose. The player is driven through `Input.parse_input_event`;
## `_fire_bolt` and `_fit_hitbox_to_blade` are never called.

const PLAYER := "res://features/player/player.tscn"
const GUARD := "res://features/enemy/guard.tscn"
const SHRINE := "res://features/shrine/shrine.tscn"
const SPRITES := "res://assets/sprites/"
const TEST_SAVE := "user://test_upgrade_save.json"

## `player.tscn`'s own geometry, typed out rather than read, for the reason
## `test_floors.gd` section B gives: a test that derives its expectation
## from the thing under test asserts nothing. **Tier zero must reproduce
## every one of these**, which is how this change is proved harmless.
const SHIPPED_HITBOX_POS := Vector2(19, -4)
const SHIPPED_HITBOX_SIZE := Vector2(32, 20)
const SHIPPED_BLADE_OFFSET_Y := -13.0
## What the player's `Hitbox` masks in `player.tscn`: layer 3, Enemy.
const ENEMY_MASK := 4

const FLOOR_TOP_Y := 200.0
const PLAYER_HALF_H := 14.0
const STAND_Y := FLOOR_TOP_Y - PLAYER_HALF_H
const HALL_STAND_Y := 246.0
const BLACKSMITH_X := 150.0

## Where a guard stands when only the thrown cut can reach it.
const BEYOND_THE_STEEL := 90.0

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


func _wipe() -> void:
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))


func _key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _advance(frames := 1) -> void:
	var target := Engine.get_physics_frames() + frames
	while Engine.get_physics_frames() < target:
		await process_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _advance(1)
	_key(code, false)
	await _advance(1)


## Seconds, at whatever rate the run is pinned to. §9.0.15's rule.
func _frames(seconds: float) -> int:
	return maxi(int(seconds * float(Engine.physics_ticks_per_second)), 1)


func _blade(tier: int) -> Weapon:
	return load(WeaponRack.SWORD_LINE[tier]) as Weapon


func _roster(upto: int) -> Array[int]:
	var out: Array[int] = []
	for i in upto:
		out.append(i)
	return out


func _world(with_guard := false) -> Dictionary:
	var w := Node2D.new()
	var ground := StaticBody2D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	ground.position = Vector2(480, FLOOR_TOP_Y + 80.0)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(960, 160)
	shape.shape = rect
	ground.add_child(shape)
	w.add_child(ground)

	var player: Player = load(PLAYER).instantiate()
	player.position = Vector2(300, STAND_Y - 4.0)
	w.add_child(player)

	var guard: Node = null
	if with_guard:
		guard = load(GUARD).instantiate()
		(guard as Node2D).position = Vector2(300.0 + BEYOND_THE_STEEL, STAND_Y)
		w.add_child(guard)

	root.add_child(w)
	await _advance(2)
	return {&"world": w, &"player": player, &"guard": guard}


func _close(w: Node) -> void:
	_key(KEY_J, false)
	w.queue_free()
	await process_frame


func _hitbox_of(player: Player) -> CollisionShape2D:
	var box: Area2D = player.get_node(^"Hitbox")
	return box.get_node(^"CollisionShape2D") as CollisionShape2D


func _waves(node: Node, out: Array) -> void:
	if node is MagicBolt:
		out.append(node)
	for child in node.get_children():
		_waves(child, out)


func _wave_count(room: Node) -> int:
	var found: Array = []
	_waves(room, found)
	return found.size()


func _hall(roster: Array[int]) -> Shrine:
	_wipe()
	if not roster.is_empty():
		SaveFile.new(TEST_SAVE).save_rescued(roster)
	var hall: Shrine = load(SHRINE).instantiate()
	hall.save_path = TEST_SAVE if not roster.is_empty() else ""
	hall.floor_scene = ""
	hall.menu_scene = ""
	root.add_child(hall)
	await _advance(3)
	return hall


func _init() -> void:
	await process_frame
	_wipe()
	print("=== A · three blades, one id ===")
	_section_line()
	print("\n=== B · the box follows the blade ===")
	_section_box()
	print("\n=== C · the roster decides the tier ===")
	_section_tier()
	print("\n=== D · the real hitbox on a real player ===")
	await _section_node()
	print("\n=== E · the keen blade cuts and throws ===")
	await _section_cut()
	print("\n=== F · the hall hands over the right blade ===")
	await _section_hall()
	_wipe()

	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## -------------------------------------------------------------- A
func _section_line() -> void:
	_check("the sword line has one blade per tier",
		WeaponRack.SWORD_LINE.size() == WeaponRack.TIER_AFTER.size(),
		"%d blades, %d tiers" % [WeaponRack.SWORD_LINE.size(),
			WeaponRack.TIER_AFTER.size()])
	# **Tier zero IS the shipped sword, not a copy of it.** A fourth
	# resource that happened to look like `sword.tres` is how the starting
	# weapon comes to differ from itself.
	_check("TIER ZERO IS THE SHIPPED SWORD ITSELF",
		WeaponRack.SWORD_LINE[0] == WeaponRack.PATHS[0],
		WeaponRack.SWORD_LINE[0])

	# **A tier is not an id**, which is the whole reason the save format
	# did not have to move.
	for tier in WeaponRack.SWORD_LINE.size():
		_check("blade %s still calls itself the sword"
			% WeaponRack.SWORD_LINE[tier].get_file(),
			_blade(tier).id == WeaponRack.SWORD_ID, _blade(tier).id)
	var ids := WeaponRack.ids()
	_check("so the rack still lists exactly the LINES",
		ids.size() == WeaponRack.PATHS.size(), str(ids))
	var seen := {}
	for id in ids:
		seen[id] = true
	_check("and no two of them share an id", seen.size() == ids.size())
	# `save_file.gd` validates against `ids()`, so this is the assertion
	# that a tier can never appear in somebody's save file.
	for path in WeaponRack.SWORD_LINE:
		var stem := path.get_file().get_basename()
		if stem == "sword":
			continue
		_check("A SAVE CANNOT NAME '%s'" % stem, stem not in ids)

	# The author's two sentences, as numbers.
	_check("the first upgrade is after floor one",
		WeaponRack.TIER_AFTER[1] == 0, str(WeaponRack.TIER_AFTER))
	_check("AND THE SECOND IS AFTER FLOOR THREE",
		WeaponRack.TIER_AFTER[2] == 2, str(WeaponRack.TIER_AFTER))
	_check("the blade you walk in with is nobody's reward",
		WeaponRack.TIER_AFTER[0] < 0, str(WeaponRack.TIER_AFTER[0]))
	var climbing := true
	for i in WeaponRack.TIER_AFTER.size() - 1:
		if WeaponRack.TIER_AFTER[i + 1] <= WeaponRack.TIER_AFTER[i]:
			climbing = false
	_check("and the upgrades arrive in order", climbing)

	# Longer, then not longer again.
	var zero := _blade(0)
	var one := _blade(1)
	var two := _blade(2)
	_check("THE FIRST UPGRADE MAKES THE BLADE LONGER",
		one.blade_px > zero.blade_px,
		"%.0f -> %.0f px" % [zero.blade_px, one.blade_px])
	# A player who got longer twice would read the second upgrade as more
	# of the first, and the author asked for a different verb.
	_check("THE SECOND ONE IS NOT MORE LENGTH",
		is_equal_approx(two.blade_px, one.blade_px),
		"%.0f against %.0f px" % [two.blade_px, one.blade_px])
	_check("it is the cut leaving the steel", two.has_bolt())
	_check("which neither of the first two do",
		not zero.has_bolt() and not one.has_bolt())
	for tier in 3:
		_check("blade %d still connects through the hitbox" % tier,
			_blade(tier).uses_hitbox())

	# **One number, two consumers: the PNG is asked how tall it is.**
	var pictures := {}
	for tier in 3:
		var w := _blade(tier)
		var tex := w.texture
		_check("blade %d's picture is exactly %.0f px tall"
			% [tier, w.blade_px],
			tex != null and is_equal_approx(tex.get_height(), w.blade_px),
			"%d px" % (0 if tex == null else tex.get_height()))
		if tex != null:
			pictures[tex.resource_path] = true
	_check("AND THE THREE BLADES ARE THREE DIFFERENT PICTURES",
		pictures.size() == 3, "%d distinct" % pictures.size())

	# The line the blacksmith does not reforge.
	var staves := {}
	for tier in 5:
		var s := WeaponRack.at_tier("staff", tier)
		staves[s.resource_path if s != null else "<null>"] = true
	_check("the staff is the same staff at every tier",
		staves.size() == 1, str(staves.keys()))
	_check("and an id this build does not have is still null",
		WeaponRack.at_tier("trebuchet", 2) == null)


## -------------------------------------------------------------- B
func _section_box() -> void:
	# The ratio reproduces `player.tscn` at the shipped length, which is
	# the one check that makes every other number in this file safe.
	_check("AT THE SHIPPED LENGTH THE RATIO IS THE SHIPPED BOX",
		is_equal_approx(Weapon.box_far_for(Weapon.SHIPPED_BLADE_PX),
			Weapon.SHIPPED_BOX_FAR),
		"%.3f against %.1f" % [Weapon.box_far_for(Weapon.SHIPPED_BLADE_PX),
			Weapon.SHIPPED_BOX_FAR])
	var growing := true
	var last := -1.0
	for i in 24:
		var far := Weapon.box_far_for(10.0 + float(i) * 3.0)
		if far <= last:
			growing = false
		last = far
	_check("a longer blade is always a longer box", growing)
	_check("the near edge is in front of the player",
		Weapon.BOX_NEAR > 0.0, "%.1f" % Weapon.BOX_NEAR)
	_check("and the box is never longer than the blade's own arc",
		Weapon.box_far_for(34.0) < 34.0 * 2.0,
		"%.1f" % Weapon.box_far_for(34.0))

	# **The cut outranges the steel, and does not outrange the staff.**
	# That second half is the bound that keeps §7.3's sentence true: the
	# staff is still a real choice after the sword has been reforged twice.
	var keen := _blade(2)
	var staff := load("res://features/weapon/staff.tres") as Weapon
	var cut := keen.muzzle.x + keen.bolt_speed * keen.bolt_life_s
	var bolt := staff.muzzle.x + staff.bolt_speed * staff.bolt_life_s
	_check("THE CUT GOES FURTHER THAN THE STEEL",
		cut > keen.box_far() * 2.0,
		"%.0f px against %.0f px of steel" % [cut, keen.box_far()])
	_check("AND NOT AS FAR AS THE STAFF",
		cut < bolt, "%.0f px against the staff's %.0f" % [cut, bolt])
	_check("it leaves from in front of the player, not inside them",
		keen.muzzle.x > 0.0, "%.0f" % keen.muzzle.x)
	_note("the cut reaches %.0f px, the steel %.0f, the staff %.0f"
		% [cut, keen.box_far(), bolt])


## -------------------------------------------------------------- C
func _section_tier() -> void:
	var want := {0: 0, 1: 1, 2: 1, 3: 2, 4: 2}
	for home in want:
		var roster := _roster(home)
		_check("with %d home the blacksmith has got to blade %d"
			% [home, want[home]],
			WeaponRack.tier_for(roster) == want[home],
			"%d" % WeaponRack.tier_for(roster))

	# **A DEPTH, not a count.** §3's descent gate means the four arrive in
	# floor order, so a roster that skips a floor is unreachable in the
	# real game -- asserted anyway so the rule is a rule rather than an
	# accident of which rosters somebody happened to try. §9.0.12 made the
	# same argument for the dialogue and this is the same roster.
	_check("THE TIER FOLLOWS THE DEEPEST ARRIVAL AND NOTHING ELSE",
		WeaponRack.tier_for([2] as Array[int])
			== WeaponRack.tier_for([0, 1, 2] as Array[int]))
	_check("an empty roster is the blade you walked in with",
		WeaponRack.tier_for([] as Array[int]) == 0)

	for home in want:
		var roster := _roster(home)
		var blade := WeaponRack.held("sword", roster)
		_check("and holding the sword with %d home is blade %s"
			% [home, WeaponRack.SWORD_LINE[want[home]].get_file()],
			blade != null and blade.resource_path
				== WeaponRack.SWORD_LINE[want[home]],
			"" if blade == null else blade.resource_path.get_file())
		var staff := WeaponRack.held("staff", roster)
		_check("while the staff with %d home is still the staff" % home,
			staff != null and staff.id == "staff")
	_check("a save naming nothing this build has answers null",
		WeaponRack.held("trebuchet", _roster(2)) == null)
	var start := WeaponRack.first_at(_roster(4))
	_check("somebody who never met the blacksmith still gets the best blade",
		start != null and start.resource_path == WeaponRack.SWORD_LINE[2],
		"" if start == null else start.resource_path.get_file())


## -------------------------------------------------------------- D
func _section_node() -> void:
	var w := await _world()
	var player: Player = w[&"player"]

	# Tier zero reproduces the shipped scene exactly. Everything else in
	# this file rests on this one check.
	player.equip(_blade(0))
	await _advance(1)
	var box := _hitbox_of(player)
	var rect := box.shape as RectangleShape2D
	var area: Area2D = player.get_node(^"Hitbox")
	_check("TIER ZERO REPRODUCES player.tscn'S BOX",
		rect.size == SHIPPED_HITBOX_SIZE
		and area.position == SHIPPED_HITBOX_POS,
		"%s at %s" % [str(rect.size), str(area.position)])
	var blade_node: Sprite2D = player.get_node(^"Rig/SwordArm/Blade")
	_check("and its hilt sits where the scene put it",
		is_equal_approx(blade_node.offset.y, SHIPPED_BLADE_OFFSET_Y),
		"%.1f" % blade_node.offset.y)

	var sizes: Array[float] = []
	for tier in 3:
		var weapon := _blade(tier)
		player.equip(weapon)
		await _advance(1)
		rect = _hitbox_of(player).shape as RectangleShape2D
		area = player.get_node(^"Hitbox")
		var near := area.position.x - rect.size.x * 0.5
		var far := area.position.x + rect.size.x * 0.5
		sizes.append(far)
		_check("blade %d's box reaches %.1f px" % [tier, weapon.box_far()],
			is_equal_approx(far, weapon.box_far()), "%.2f" % far)
		# §9.0.5: "The near edge does not move, so the swing gains nothing
		# behind it." Three revisions later it still has not.
		_check("and blade %d's near edge has not moved" % tier,
			is_equal_approx(near, Weapon.BOX_NEAR), "%.2f" % near)
		_check("blade %d hangs its hilt on the pivot" % tier,
			is_equal_approx(blade_node.offset.y, -weapon.blade_px / 2.0),
			"%.1f against %.1f" % [blade_node.offset.y,
				-weapon.blade_px / 2.0])
		_check("and blade %d wears its own picture" % tier,
			blade_node.texture == weapon.texture)
	_check("THE FIRST UPGRADE REALLY REACHES FURTHER", sizes[1] > sizes[0],
		"%.1f -> %.1f" % [sizes[0], sizes[1]])

	# **It mirrors.** `_face()` rebuilds the box from a cached offset every
	# physics frame; §9.0.16 lost ISOLDE's reach to exactly this for one
	# frame, and §9.0.2 lost the whole hitbox to it for three assignments.
	player.equip(_blade(1))
	_key(KEY_A, true)
	await _advance(4)
	_key(KEY_A, false)
	await _advance(2)
	area = player.get_node(^"Hitbox")
	rect = _hitbox_of(player).shape as RectangleShape2D
	_check("facing west, the long blade's box is west too",
		player.facing == -1 and area.position.x < 0.0,
		"facing %d, box at %.1f" % [player.facing, area.position.x])
	_check("AND IT IS THE LONG BOX, NOT THE SHIPPED ONE",
		is_equal_approx(absf(area.position.x) + rect.size.x * 0.5,
			_blade(1).box_far()),
		"%.2f" % (absf(area.position.x) + rect.size.x * 0.5))

	# **Handed over and read on the SAME frame, with nothing in between.**
	# `_face()` runs every physics frame anyway, so a `_fit_hitbox_to_blade`
	# that forgot to call it would be right one frame later and invisible
	# to every check above -- which is exactly what the mutation sweep
	# found. It is invisible in the GAME too, because `Hitbox.monitoring`
	# is off outside a swing's window and nobody equips mid-swing; the
	# check is here so the line is depended on rather than decorative.
	player.equip(_blade(0))
	await _advance(1)
	player.equip(_blade(2))
	area = player.get_node(^"Hitbox")
	rect = _hitbox_of(player).shape as RectangleShape2D
	_check("THE BOX IS RIGHT ON THE FRAME THE BLADE IS HANDED OVER",
		is_equal_approx(absf(area.position.x) + rect.size.x * 0.5,
			_blade(2).box_far()),
		"%.2f against %.2f" % [absf(area.position.x) + rect.size.x * 0.5,
			_blade(2).box_far()])
	await _close(w[&"world"] as Node)

	# **One player's blade does not resize another player's box.** A
	# `SubResource` in a `PackedScene` is shared between instances, and
	# this repository has paid for that twice -- §9.0.16 and §9.0.18.
	var a: Player = load(PLAYER).instantiate()
	var b: Player = load(PLAYER).instantiate()
	root.add_child(a)
	root.add_child(b)
	await _advance(2)
	a.equip(_blade(0))
	b.equip(_blade(1))
	await _advance(2)
	var short_rect := _hitbox_of(a).shape as RectangleShape2D
	var long_rect := _hitbox_of(b).shape as RectangleShape2D
	_check("TWO PLAYERS, TWO BLADES, TWO BOXES",
		not is_equal_approx(short_rect.size.x, long_rect.size.x),
		"%.1f and %.1f" % [short_rect.size.x, long_rect.size.x])
	_check("and the short one is still the shipped box",
		short_rect.size == SHIPPED_HITBOX_SIZE, str(short_rect.size))
	a.queue_free()
	b.queue_free()
	await process_frame


## -------------------------------------------------------------- E
func _section_cut() -> void:
	for tier in 3:
		var w := await _world(true)
		var player: Player = w[&"player"]
		var room: Node = w[&"world"]
		var guard: Guard = w[&"guard"]
		var pinned := guard.global_position
		player.equip(_blade(tier))
		await _advance(1)

		var area: Area2D = player.get_node(^"Hitbox")
		_check("blade %d still masks the enemy -- the steel connects" % tier,
			area.collision_mask == ENEMY_MASK, str(area.collision_mask))

		var before := guard.health
		await _tap(KEY_J)
		var budget := _frames(0.900)
		var waited := 0
		while waited < budget:
			guard.global_position = pinned
			await _advance(1)
			waited += 1
		if tier < 2:
			_check("blade %d throws nothing" % tier, player.bolts_fired == 0,
				str(player.bolts_fired))
			_check("and a guard this far out is untouched by it",
				guard.health == before,
				"%d -> %d" % [before, guard.health])
		else:
			_check("THE KEEN BLADE THROWS EXACTLY ONE CUT",
				player.bolts_fired == 1, str(player.bolts_fired))
			_check("AND IT REACHES A GUARD THE STEEL CANNOT",
				guard.health < before,
				"%d -> %d at %.0f px out" % [before, guard.health,
					BEYOND_THE_STEEL])
		await _close(room)

	# The cut is a real node in the ROOM with the keen blade's numbers on
	# it, and it is stopped by a wall like the staff's bolt is.
	var w2 := await _world()
	var player2: Player = w2[&"player"]
	var room2: Node = w2[&"world"]
	var keen := _blade(2)
	player2.equip(keen)
	await _tap(KEY_J)
	var spent := 0
	while player2.bolts_fired == 0 and spent < _frames(0.500):
		await _advance(1)
		spent += 1
	var found: Array = []
	_waves(room2, found)
	_check("the cut is one node in the room, not a child of the player",
		found.size() == 1 and (found[0] as Node).get_parent() == room2,
		"%d found" % found.size())
	if found.size() == 1:
		var cut := found[0] as MagicBolt
		_check("it took the keen blade's speed",
			is_equal_approx(cut.speed, keen.bolt_speed), "%.0f" % cut.speed)
		_check("and its life", is_equal_approx(cut.life_s, keen.bolt_life_s),
			"%.2f" % cut.life_s)
		_check("it points the way the player is facing",
			cut.direction == player2.facing)
		_check("and a wall stops it, the way one stops the staff's bolt",
			(cut.collision_mask & 1) != 0, str(cut.collision_mask))
	# The staff is unchanged by all of this.
	player2.equip(load("res://features/weapon/staff.tres") as Weapon)
	await _advance(1)
	var staff_area: Area2D = player2.get_node(^"Hitbox")
	_check("THE STAFF STILL CANNOT CUT", staff_area.collision_mask == 0,
		str(staff_area.collision_mask))
	await _close(room2)


## -------------------------------------------------------------- F
func _section_hall() -> void:
	for home in [0, 1, 3, 4]:
		var roster := _roster(home)
		var hall := await _hall(roster)
		var player: Player = hall.get_node(^"Player")
		var want := WeaponRack.held("sword", roster)
		_check("the hall with %d home puts %s in your hand"
			% [home, want.resource_path.get_file()],
			player.weapon != null
			and player.weapon.resource_path == want.resource_path,
			"" if player.weapon == null
				else player.weapon.resource_path.get_file())
		await _close(hall)

	# **The swap must not undo the upgrade.** Talking to the blacksmith
	# runs `next_after` on the LINE and then re-equips; a version that
	# re-equipped `by_id` would hand back the blade you started the game
	# with, and the player would have to clear a floor to notice.
	var hall2 := await _hall(_roster(3))
	var player2: Player = hall2.get_node(^"Player")
	var smith: Talker = null
	for t in hall2.talkers():
		if t.speaker_id == Shrine.BLACKSMITH_ID:
			smith = t
	_check("he is in the hall", smith != null)
	var started: String = player2.weapon.resource_path
	hall2.talk_to(smith)
	await _advance(2)
	_check("one word with him and you are holding the staff",
		hall2.weapon_id == "staff", hall2.weapon_id)
	hall2.dialogue().close()
	hall2.talk_to(smith)
	await _advance(2)
	_check("another and you have the sword back", hall2.weapon_id == "sword",
		hall2.weapon_id)
	_check("AND IT IS THE REFORGED ONE, NOT THE ONE YOU CAME IN WITH",
		player2.weapon.resource_path == started
		and player2.weapon.resource_path == WeaponRack.SWORD_LINE[2],
		player2.weapon.resource_path.get_file())
	# Section A asserted that a tier cannot be saved; this is the same
	# claim one layer out, read off the file the hall actually wrote.
	var text := FileAccess.get_file_as_string(TEST_SAVE)
	_check("and the file still names the LINE and not the blade",
		'"weapon": "sword"' in text or '"weapon":"sword"' in text,
		text.strip_edges())
	await _close(hall2)
