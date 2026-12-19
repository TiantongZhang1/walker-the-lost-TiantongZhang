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
## | G | the MERCHANT hands it over, and the mark says when he can |
## | H | the HUD draws what is in the hand, and writes nothing |
##
## **A10 run 21 moved the service.** *把两次剑的升级功能给商人，并且在能升级的
## 时候在商人头顶冒出提示* — the two upgrades belong to the merchant now, and a
## mark appears over his head when one is waiting. So the tier stopped being
## purely derived: the roster EARNS one, the merchant HANDS one over, and only
## the second of those is a fact about a playthrough that nothing else records.
## Sections C and F were rewritten for it and the move is `CHANGE-BRIEF.md`
## §9.0.25's dated exception.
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


## [param tier] is what the MERCHANT has already handed over, which is a
## different fact from what [param roster] has earned -- run 21's whole
## change in one argument.
func _hall(roster: Array[int], tier := 0) -> Shrine:
	_wipe()
	if not roster.is_empty():
		SaveFile.new(TEST_SAVE).save_rescued(roster)
	if tier > 0:
		SaveFile.new(TEST_SAVE).save_weapon_tier(tier)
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
	print("\n=== G · the merchant, and the mark over his head ===")
	await _section_merchant()
	print("\n=== H · the HUD draws what is in the hand ===")
	await _section_hud()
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
		_check("with %d home the roster has EARNED blade %d"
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

	# **A10 run 21: earning a tier and holding one are two questions.**
	# `held` takes the tier the merchant has actually handed over, so a
	# roster alone no longer decides what is in the hand -- section G is
	# where the hand-over itself is driven.
	for tier in WeaponRack.SWORD_LINE.size():
		var blade := WeaponRack.held("sword", tier)
		_check("holding the sword at tier %d is %s"
			% [tier, WeaponRack.SWORD_LINE[tier].get_file()],
			blade != null and blade.resource_path
				== WeaponRack.SWORD_LINE[tier],
			"" if blade == null else blade.resource_path.get_file())
		var staff := WeaponRack.held("staff", tier)
		_check("while the staff at tier %d is still the staff" % tier,
			staff != null and staff.id == "staff")
	_check("a save naming nothing this build has answers null",
		WeaponRack.held("trebuchet", 2) == null)
	# **This one goes FIRST and the order is the point.** `top_tier()` is
	# what `save_file.gd` checks a file against and what the checks below
	# index the line with, so a ceiling one past the end would abort the
	# section on a bad index instead of failing a check -- a SCRIPT ERROR
	# the wrapper catches and an assertion nobody wrote. §9.0.21's rule
	# about bounded walks, arriving at a bound rather than a loop.
	_check("THE CEILING IS READ OFF THE LIST, NOT TYPED BESIDE IT",
		WeaponRack.top_tier() == WeaponRack.SWORD_LINE.size() - 1,
		"%d" % WeaponRack.top_tier())
	var last: String = WeaponRack.SWORD_LINE[WeaponRack.SWORD_LINE.size() - 1]
	_check("a tier past the end of the line is clamped, not crashed",
		WeaponRack.held("sword", 99) != null
		and WeaponRack.held("sword", 99).resource_path == last)
	var start := WeaponRack.first_at(2)
	_check("somebody whose save names no weapon still gets their blade",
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
	# **Earning is not collecting.** Every one of these rosters has earned
	# a better blade and none of them has been to see the merchant, so all
	# four halls hand over the sword the player came in with. A version
	# that still derived the blade from the roster passes every other
	# check in this file and fails these four.
	for home in [0, 1, 3, 4]:
		var hall := await _hall(_roster(home))
		var player: Player = hall.get_node(^"Player")
		_check("with %d home and nothing collected, you hold %s"
			% [home, WeaponRack.SWORD_LINE[0].get_file()],
			player.weapon != null
			and player.weapon.resource_path == WeaponRack.SWORD_LINE[0],
			"" if player.weapon == null
				else player.weapon.resource_path.get_file())
		await _close(hall)

	# And a tier the file DOES record is in your hand on the way in.
	for tier in [1, 2]:
		var hall := await _hall(_roster(4), tier)
		var player: Player = hall.get_node(^"Player")
		_check("a save that records tier %d opens the hall holding %s"
			% [tier, WeaponRack.SWORD_LINE[tier].get_file()],
			player.weapon != null
			and player.weapon.resource_path == WeaponRack.SWORD_LINE[tier],
			"" if player.weapon == null
				else player.weapon.resource_path.get_file())
		_check("and the hall says so out loud", hall.weapon_tier == tier,
			"%d" % hall.weapon_tier)
		await _close(hall)

	# **The swap must not undo the upgrade.** Talking to the blacksmith
	# runs `next_after` on the LINE and then re-equips; a version that
	# re-equipped `by_id` would hand back the blade you started the game
	# with, and the player would have to clear a floor to notice.
	var hall2 := await _hall(_roster(3), 2)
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


## -------------------------------------------------------------- G
## The author's second sentence, driven rather than described: *在能升级的时候
## 在商人头顶冒出提示*.
func _section_merchant() -> void:
	# Nobody home: nothing earned, nothing to show.
	var empty := await _hall([] as Array[int])
	_check("an empty hall has nothing to offer",
		not empty.upgrade_waiting())
	_check("and the mark over him is down", not _mark(empty).visible)
	_check("talking to him there changes no blade",
		_say_to(empty, Shrine.MERCHANT_ID) and empty.weapon_tier == 0,
		"%d" % empty.weapon_tier)
	empty.dialogue().close()
	await _close(empty)

	# One home: a tier is earned and none is collected.
	var hall := await _hall(_roster(1))
	var mark := _mark(hall)
	_check("ONE HOME AND THE MARK IS UP", mark.visible)
	_check("the roster has earned a blade", hall.offered_tier() == 1,
		"%d" % hall.offered_tier())
	_check("and the save has not got it yet", hall.weapon_tier == 0,
		"%d" % hall.weapon_tier)
	var player: Player = hall.get_node(^"Player")
	_check("so the hand still holds the one you came in with",
		player.weapon.resource_path == WeaponRack.SWORD_LINE[0],
		player.weapon.resource_path.get_file())

	# One word with him is the whole transaction.
	_say_to(hall, Shrine.MERCHANT_ID)
	await _advance(2)
	_check("ONE WORD AND THE BLADE IS DRAWN OUT",
		player.weapon.resource_path == WeaponRack.SWORD_LINE[1],
		player.weapon.resource_path.get_file())
	_check("the hall records what he handed over", hall.weapon_tier == 1,
		"%d" % hall.weapon_tier)
	_check("and the mark goes down with it", not mark.visible)
	# **He says it while he does it.** The lines are appended to his own
	# script, so the box is showing his first line and holding the rest.
	var said := DialogueLines.reforge_lines(1)
	_check("he has something to say about it", said.size() > 0)
	hall.dialogue().close()

	# A second visit is not a second blade.
	_say_to(hall, Shrine.MERCHANT_ID)
	await _advance(2)
	_check("ASKING AGAIN HANDS OVER NOTHING", hall.weapon_tier == 1,
		"%d" % hall.weapon_tier)
	_check("and the mark stays down", not mark.visible)
	hall.dialogue().close()
	var text := FileAccess.get_file_as_string(TEST_SAVE)
	_check("the file holds the tier he handed over",
		'"weapon_tier": 1' in text or '"weapon_tier":1' in text,
		text.strip_edges())
	# **The next floor cleared must not take it back.** `record_rescue`
	# goes through `save_rescued`, which merges a roster into whatever is
	# on disk -- and a writer that rebuilt the payload instead of
	# preserving it would quietly un-reforge the blade on the next clear.
	# §9.0.10 wrote that rule for the best time and the roster; this is
	# the fourth field it has to hold for.
	SaveFile.new(TEST_SAVE).save_rescued([1] as Array[int])
	var after := SaveFile.new(TEST_SAVE).load_best()
	_check("AND A LATER RESCUE DOES NOT TAKE IT BACK",
		after.weapon_tier == 1, "%d" % after.weapon_tier)
	# **But a NEW GAME does.** The one door that empties the hall empties
	# this with it, because a tier is earned by the hall filling up -- and
	# a player who kept it would walk into floor one with floor four's
	# sword. §9.0.13 kept the best clear and the weapon for reasons that
	# do not reach this field; the comment in `save_file.gd` says which.
	SaveFile.new(TEST_SAVE).erase_rescued()
	var fresh := SaveFile.new(TEST_SAVE).load_best()
	_check("A NEW GAME TAKES THE REFORGED BLADE BACK",
		fresh.weapon_tier == 0, "%d" % fresh.weapon_tier)
	_check("and keeps the best clear, which is still not progress",
		fresh.status == SaveFile.Status.OK)
	await _close(hall)

	# **Only he reforges it.** A version that asked `upgrade_waiting()`
	# without asking WHO was being spoken to hands the blade over at the
	# first conversation the player has, which on a fresh visit is
	# whoever they walked past -- and the mark over his head would then be
	# pointing at nothing in particular.
	var others := await _hall(_roster(1))
	var others_mark := _mark(others)
	_check("with a blade waiting, the mark is up", others_mark.visible)
	for id in [Shrine.BLACKSMITH_ID, Shrine.STAYS_BEHIND_ID, "pred0"]:
		_say_to(others, id)
		await _advance(2)
		_check("but %s hands nothing over" % id, others.weapon_tier == 0,
			"%d" % others.weapon_tier)
		others.dialogue().close()
		await _advance(1)
	_check("AND THE MARK IS STILL HIS", others_mark.visible)
	await _close(others)

	# **The offer is a state, not a stack.** A player who skipped the first
	# conversation and comes back with three home gets the blade the roster
	# says they earned, in one conversation and not two.
	var late := await _hall(_roster(3))
	_check("three home, nothing collected, and the mark is up",
		_mark(late).visible)
	_say_to(late, Shrine.MERCHANT_ID)
	await _advance(2)
	_check("ONE CONVERSATION JUMPS STRAIGHT TO THE EARNED BLADE",
		late.weapon_tier == 2, "%d" % late.weapon_tier)
	var late_player: Player = late.get_node(^"Player")
	_check("and that blade is in the hand",
		late_player.weapon.resource_path == WeaponRack.SWORD_LINE[2],
		late_player.weapon.resource_path.get_file())
	late.dialogue().close()
	await _close(late)

	# Everything collected: he is just a man with shelves again.
	var done := await _hall(_roster(4), 2)
	_check("with the line finished there is no mark",
		not _mark(done).visible)
	_check("and nothing is waiting", not done.upgrade_waiting())
	# **The mark goes out with the ending.** Every other prompt in this
	# room does -- `test_ending.gd` section F -- and a mark left burning
	# over a man drifting off the floor is the same bug that revision
	# caught in the corner of the screen.
	var hungry := await _hall(_roster(4))
	_check("four home with nothing collected still has a mark",
		_mark(hungry).visible)
	hungry.ascension().begin(hungry.risers())
	await _advance(2)
	_check("BUT THE ASCENT PUTS IT OUT", not _mark(hungry).visible)
	await _close(done)
	await _close(hungry)

	# §2 is [decided] and it covers anything this hall draws.
	var digits := ""
	for tier in WeaponRack.SWORD_LINE.size():
		for line in DialogueLines.reforge_lines(tier):
			for c in line:
				if c.is_valid_int():
					digits += c
	_check("NO LINE HE SAYS ABOUT IT HOLDS A DIGIT", digits == "",
		digits)
	_check("and neither does the mark itself",
		not _has_digit(_mark_text()), _mark_text())

	# **Absent at zero, for the weapon key's reason.** A file written by a
	# player who has never collected anything is the same file a build
	# without upgrades would have written, which is what makes "additive
	# at version 1" true rather than merely intended.
	_wipe()
	SaveFile.new(TEST_SAVE).save_rescued([0] as Array[int])
	var plain := FileAccess.get_file_as_string(TEST_SAVE)
	_check("A SAVE WITH NOTHING COLLECTED HAS NO TIER KEY AT ALL",
		not ("weapon_tier" in plain), plain.strip_edges())

	# The author's second instruction, as geometry: the way down is on the
	# right-hand side of the hall, past everybody in it.
	var room := await _hall(_roster(1))
	var stair: Area2D = room.get_node(^"Stair")
	var rightmost := -1.0
	for t in room.talkers():
		rightmost = maxf(rightmost, (t.get_parent() as Node2D).global_position.x)
	_check("THE WAY DOWN IS PAST EVERYBODY IN THE ROOM",
		stair.global_position.x > rightmost,
		"stair %.0f against %.0f" % [stair.global_position.x, rightmost])
	var door: ColorRect = room.get_node(^"Doorway")
	_check("and the doorway is drawn where the stair is",
		absf(door.position.x + door.size.x * 0.5 - stair.global_position.x) <= 2.0,
		"art %.0f" % (door.position.x + door.size.x * 0.5))
	await _close(room)

	# A tier this build cannot forge is CORRUPT, not clamped on the way in.
	_wipe()
	var handle := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	handle.store_string('{"version": 1, "weapon_tier": 99}')
	handle.close()
	var read := SaveFile.new(TEST_SAVE).load_best()
	_check("A SAVED TIER THIS BUILD CANNOT FORGE IS CORRUPT",
		read.status == SaveFile.Status.CORRUPT, read.message)
	_wipe()


## The mark over the merchant, found by speaker id rather than by node
## name, so a renamed sprite fails the lookup instead of the assertion.
func _mark(hall: Shrine) -> Label:
	for who in hall.get_node(^"People").get_children():
		var voice: Talker = who.get_node_or_null(^"Talker")
		if voice != null and voice.speaker_id == Shrine.MERCHANT_ID:
			return who.get_node_or_null(^"Offer") as Label
	return null


func _mark_text() -> String:
	var hall: Shrine = load(SHRINE).instantiate()
	root.add_child(hall)
	var text: String = _mark(hall).text
	hall.queue_free()
	return text


func _has_digit(text: String) -> bool:
	for c in text:
		if c.is_valid_int():
			return true
	return false


## Open a conversation with whoever carries [param id]. Answers false if
## nobody in the hall does, so a missing speaker fails its own check.
func _say_to(hall: Shrine, id: String) -> bool:
	for t in hall.talkers():
		if t.speaker_id == id:
			hall.talk_to(t)
			return true
	return false


## -------------------------------------------------------------- H
## *在玩家界面上面用图标显示玩家目前使用的武器*.
func _section_hud() -> void:
	# Every weapon this game can put in a hand has a picture for the
	# corner, and no two of them are the same picture.
	var every: Array[String] = WeaponRack.SWORD_LINE.duplicate()
	every.append("res://features/weapon/staff.tres")
	var seen := {}
	for path in every:
		var w := load(path) as Weapon
		_check("%s has an icon" % path.get_file(), w.icon != null)
		if w.icon == null:
			continue
		_check("and it is a square the HUD can draw",
			w.icon.get_width() == 16 and w.icon.get_height() == 16,
			"%d x %d" % [w.icon.get_width(), w.icon.get_height()])
		_check("and it is not another weapon's icon",
			not seen.has(w.icon.resource_path), w.icon.resource_path)
		seen[w.icon.resource_path] = path

	# The HUD itself, over a real player, told through the real signal.
	var w2 := await _world()
	var player: Player = w2[&"player"]
	var room: Node = w2[&"world"]
	# **Equipped BEFORE the HUD exists**, which is the case the signal
	# alone cannot cover: `main.gd` equips from the save in its own
	# `_ready` and nothing decides which of the two nodes gets there
	# first. A HUD that only subscribed would open every floor blank.
	player.equip(_blade(2))
	await _advance(1)
	var hud: CanvasLayer = load("res://features/ui/hud.tscn").instantiate()
	room.add_child(hud)
	await _advance(1)
	var slot: TextureRect = hud.get_node(^"Weapon")
	_check("the HUD has a slot for it", slot != null)
	_check("A WEAPON EQUIPPED BEFORE THE HUD EXISTED IS STILL DRAWN",
		slot.texture == _blade(2).icon,
		"" if slot.texture == null else slot.texture.resource_path.get_file())
	for tier in WeaponRack.SWORD_LINE.size():
		var blade := _blade(tier)
		player.equip(blade)
		await _advance(1)
		_check("holding %s the corner draws its icon"
			% blade.resource_path.get_file(),
			slot.texture == blade.icon,
			"" if slot.texture == null else slot.texture.resource_path.get_file())
	var staff := load("res://features/weapon/staff.tres") as Weapon
	player.equip(staff)
	await _advance(1)
	_check("AND THE STAFF DRAWS THE STAFF", slot.texture == staff.icon,
		"" if slot.texture == null else slot.texture.resource_path.get_file())

	# **It reads and writes nothing**, which is `hud.gd`'s own claim and
	# `CLAUDE.md`'s rule for every presentation node in this project.
	var held: Weapon = player.weapon
	var box: Area2D = player.get_node(^"Hitbox")
	var mask := box.collision_mask
	hud.queue_free()
	await _advance(2)
	_check("deleting it leaves the weapon alone", player.weapon == held)
	_check("and the hitbox it sized", box.collision_mask == mask,
		str(box.collision_mask))
	await _close(room)

