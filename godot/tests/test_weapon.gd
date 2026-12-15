extends SceneTree
## Assignment 10 — the weapon the blacksmith hands over.
##
##   ./scripts/run-test.sh test_weapon.gd 60      (also 30 and 144)
##
## **What the author asked for:** *让玩家可以在铁匠处更换武器，可更换武器为现在
## 的这把剑以及一个法杖可以发射水平向前飞行的魔法弹* — the player can change
## weapons at the blacksmith, between the sword they have and a staff that
## fires a magic bolt flying horizontally forward.
##
## **The claim this file exists to pin down is that a weapon changes what a
## swing DOES and never the swing.** `swing` is A7's clip — 18 frames at 30
## fps, `Hitbox:monitoring` open from 0.200 s to 0.333 s — and nothing in
## this revision touches it. A staff uses the same clip, the same window,
## the same recovery and the same commitment; what differs is that the
## window's rising edge sends something flying instead of letting the
## hitbox connect.
##
## **The trade is a real trade and section B asserts it rather than
## describing it.** The sword reaches 40 px and connects the instant the
## window opens. The staff reaches as far as you can see and the bolt has
## to fly there, where a platform or a guard's body can stop it first.
## Neither is the upgrade.
##
## **The test contract is kept.** This file reads `player.weapon`,
## `player.bolts_fired`, `player.facing`, `player.health`,
## `Hitbox.collision_mask`, `guard.health`, `shrine.weapon_id`, the save
## file's bytes **at a path the test chose**, and the rack's and the
## resources' public surface. The player is driven through
## `Input.parse_input_event`; `_fire_bolt` is never called. Section E is
## the one place `take_damage` appears and killing the guard is its
## subject.
##
## **Everything moves, so every bound is in seconds** converted at the
## running physics rate — §9.0.15's rule, learned when `test_floors.gd`
## went red at 144 on four floors that were fine.

const PLAYER := "res://features/player/player.tscn"
const GUARD := "res://features/enemy/guard.tscn"
const SHRINE := "res://features/shrine/shrine.tscn"
const SWORD := "res://features/weapon/sword.tres"
const STAFF := "res://features/weapon/staff.tres"
const TEST_SAVE := "user://test_weapon_save.json"

## Written out rather than read off the scene, for `test_shrine.gd`'s
## reason: a test that derives its expectation from the thing under test
## asserts nothing.
const FLOOR_TOP_Y := 200.0
const PLAYER_HALF_H := 14.0
const STAND_Y := FLOOR_TOP_Y - PLAYER_HALF_H
## The hall's own floor, and where its blacksmith stands.
const HALL_STAND_Y := 246.0
const BLACKSMITH_X := 150.0
const NOBODY_X := 254.0

## What the player's `Hitbox` masks in `player.tscn`: layer 3, Enemy.
const ENEMY_MASK := 4
## What a bolt must be: layer 6 PlayerAttack, masking World and Enemy.
const BOLT_LAYER := 32
const BOLT_MASK := 5
## The furthest a swing has ever connected, measured by
## `audit_swing_reach.gd` and recorded in `CHANGE-BRIEF.md` §9.0.5.
const BLADE_REACH_PX := 40.0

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


## Seconds, at whatever rate the run is pinned to.
func _frames(seconds: float) -> int:
	return maxi(int(seconds * float(Engine.physics_ticks_per_second)), 1)


## A floor, a player, and a guard only if asked for one.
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
		(guard as Node2D).position = Vector2(700, STAND_Y)
		w.add_child(guard)

	root.add_child(w)
	await _advance(2)
	return {&"world": w, &"player": player, &"guard": guard}


func _close(w: Node) -> void:
	_key(KEY_J, false)
	_key(KEY_D, false)
	_key(KEY_A, false)
	w.queue_free()
	await process_frame


## Every `MagicBolt` currently in a room, however deep.
func _bolts(node: Node, out: Array) -> void:
	if node is MagicBolt:
		out.append(node)
	for child in node.get_children():
		_bolts(child, out)


func _bolt_count(room: Node) -> int:
	var found: Array = []
	_bolts(room, found)
	return found.size()


func _first_bolt(room: Node) -> MagicBolt:
	var found: Array = []
	_bolts(room, found)
	return found[0] as MagicBolt if not found.is_empty() else null


func _init() -> void:
	await process_frame
	_wipe()

	print("=== A · the rack is one list and it is a ring ===")
	_section_rack()
	print("\n=== B · two weapons, one trade ===")
	_section_trade()
	print("\n=== C · equipping is three consequences that cannot come apart ===")
	await _section_equip()
	print("\n=== D · the staff fires on the frame the window opens ===")
	await _section_fires()
	print("\n=== E · what each weapon can and cannot hurt ===")
	await _section_damage()
	print("\n=== F · what the blacksmith says, and what he never says ===")
	_section_lines()
	print("\n=== G · the save field is additive and nobody wipes it ===")
	_section_save()
	print("\n=== H · the hall is where the swap happens ===")
	await _section_hall()

	_wipe()
	print("\n%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


## The rack is the one list. If a second copy of it ever appears, this is
## the section that was supposed to notice.
func _section_rack() -> void:
	var all := WeaponRack.all()
	_check("the rack holds every path it names",
		all.size() == WeaponRack.PATHS.size(),
		"%d of %d" % [all.size(), WeaponRack.PATHS.size()])
	_check("and there are at least two, or there is nothing to swap",
		all.size() >= 2, str(all.size()))

	var ids := WeaponRack.ids()
	var seen := {}
	var blank := 0
	for id in ids:
		if id == "":
			blank += 1
		seen[id] = true
	_check("every weapon has an id", blank == 0, str(blank) + " blank")
	_check("and no two weapons share one", seen.size() == ids.size(),
		", ".join(ids))

	var first := WeaponRack.first()
	_check("the first weapon is the sword the player came in with",
		first != null and first.id == "sword",
		"" if first == null else first.id)

	# The ring. With two weapons this is a toggle; the assertion is written
	# so a third weapon does not quietly turn it into a one-way trip.
	var walk := ids[0]
	var visited: Array[String] = [walk]
	for i in ids.size() - 1:
		walk = WeaponRack.next_after(walk).id
		visited.append(walk)
	_check("walking the ring reaches every weapon once",
		visited.size() == ids.size() and visited.size() == _unique(visited),
		", ".join(visited))
	_check("and one more step comes back to the start",
		WeaponRack.next_after(walk).id == ids[0],
		WeaponRack.next_after(walk).id)

	_check("an id this build does not have is null, not a guess",
		WeaponRack.by_id("trebuchet") == null)
	_check("but asking what comes after it still arms you",
		WeaponRack.next_after("trebuchet") != null)
	_check("`by_id` finds the staff", WeaponRack.by_id("staff") != null)


func _unique(list: Array[String]) -> int:
	var seen := {}
	for s in list:
		seen[s] = true
	return seen.size()


## The trade, in numbers. Neither weapon is the upgrade.
func _section_trade() -> void:
	var sword := load(SWORD) as Weapon
	var staff := load(STAFF) as Weapon
	_check("the sword loads as a Weapon", sword != null)
	_check("the staff loads as a Weapon", staff != null)
	if sword == null or staff == null:
		return

	_check("the sword is a blade", sword.kind == Weapon.Kind.BLADE)
	_check("and a blade uses the hitbox", sword.uses_hitbox())
	_check("the staff is a bolt", staff.kind == Weapon.Kind.BOLT)
	_check("and a bolt does not use the hitbox", not staff.uses_hitbox())

	_check("the sword carries no projectile to fire", sword.bolt_scene == null)
	_check("the staff carries one", staff.bolt_scene != null)
	_check("both have art, or the player's hand is empty",
		sword.texture != null and staff.texture != null)
	_check("and they do not look the same", sword.texture != staff.texture)

	# **The trade.** The staff outranges the sword by a lot and that is the
	# whole point of it; what it pays is that the distance takes time, and
	# anything in the way stops the bolt.
	var reach := staff.bolt_speed * staff.bolt_life_s
	_check("the staff outranges the blade", reach > BLADE_REACH_PX,
		"%.1f px against %.1f" % [reach, BLADE_REACH_PX])
	_check("but its reach takes real time to cross, so it can be dodged",
		staff.bolt_life_s > Player.ROLL_SECONDS,
		"%.3f s of flight against a %.3f s roll"
			% [staff.bolt_life_s, Player.ROLL_SECONDS])
	_check("the bolt leaves from in front of the player, not inside them",
		staff.muzzle.x > 0.0, str(staff.muzzle))
	_check("and it does at least a point of damage", staff.bolt_damage >= 1,
		str(staff.bolt_damage))


## Equipping has three consequences and they must not come apart.
func _section_equip() -> void:
	var w := await _world()
	var player: Player = w[&"player"]
	var hitbox: Area2D = player.get_node(^"Hitbox")
	var blade: Sprite2D = player.get_node(^"Rig/SwordArm/Blade")
	var sword := load(SWORD) as Weapon
	var staff := load(STAFF) as Weapon

	# **A player nobody armed is armed.** Every suite written before this
	# revision builds a player and swings it, and none of them says a word
	# about weapons.
	_check("a player built from the scene is already holding something",
		player.weapon != null)
	_check("and it is the sword",
		player.weapon != null and player.weapon.id == "sword",
		"" if player.weapon == null else player.weapon.id)
	_check("whose hitbox masks the enemy layer the scene gave it",
		hitbox.collision_mask == ENEMY_MASK, str(hitbox.collision_mask))

	player.equip(staff)
	_check("equipping the staff puts it in `weapon`",
		player.weapon.id == "staff", player.weapon.id)
	_check("and the blade in their hand becomes the staff",
		blade.texture == staff.texture)
	# **One property on one node**, the roll's own shape. The guard listens
	# to this area's `body_entered`; an area that masks nothing enters
	# nothing, so a staff cannot cut without a single `if weapon ==`
	# written into any enemy.
	_check("and the hitbox masks nothing at all",
		hitbox.collision_mask == 0, str(hitbox.collision_mask))

	player.equip(sword)
	_check("swapping back restores the sword's art",
		blade.texture == sword.texture)
	_check("and restores the mask the SCENE declared, not a literal 4",
		hitbox.collision_mask == ENEMY_MASK, str(hitbox.collision_mask))

	# Three round trips: a mask that was restored from a cache written
	# after the first swap would decay to 0 and nothing above would see it.
	for i in 3:
		player.equip(staff)
		player.equip(sword)
	_check("and it still does after three round trips",
		hitbox.collision_mask == ENEMY_MASK, str(hitbox.collision_mask))

	await _close(w[&"world"])


## The bolt, driven through a real swing.
func _section_fires() -> void:
	var w := await _world()
	var player: Player = w[&"player"]
	var room: Node = w[&"world"]
	var staff := load(STAFF) as Weapon
	player.equip(staff)

	_check("nothing is in the air before the swing", _bolt_count(room) == 0)
	_check("and the player has fired nothing", player.bolts_fired == 0,
		str(player.bolts_fired))

	await _tap(KEY_J)
	# The window opens at 0.200 s of an 18-frame clip. Bounded in seconds
	# so 30 and 144 ask the same question.
	var budget := _frames(0.400)
	var waited := 0
	while player.bolts_fired == 0 and waited < budget:
		await _advance(1)
		waited += 1
	_check("the swing fires exactly one bolt", player.bolts_fired == 1,
		str(player.bolts_fired))
	_check("and exactly one is in the room", _bolt_count(room) == 1,
		str(_bolt_count(room)))
	_note("the window opened %.3f s after the key" % [
		float(waited) / float(Engine.physics_ticks_per_second)])

	var bolt := _first_bolt(room)
	_check("the bolt is a real node in the ROOM, not a child of the player",
		bolt != null and bolt.get_parent() == room)
	if bolt == null:
		await _close(room)
		return

	_check("it is on the player's attack layer",
		bolt.collision_layer == BOLT_LAYER, str(bolt.collision_layer))
	# **It masks the WORLD as well as the enemy**, which is the half of the
	# trade a test that only checked damage would miss: a wall stops it.
	_check("and it masks the world as well as the enemy",
		bolt.collision_mask == BOLT_MASK, str(bolt.collision_mask))
	_check("it took the staff's speed", is_equal_approx(bolt.speed,
		staff.bolt_speed), str(bolt.speed))
	_check("it took the staff's damage", bolt.damage == staff.bolt_damage,
		str(bolt.damage))
	_check("it points the way the player is facing",
		bolt.direction == player.facing,
		"%d against %d" % [bolt.direction, player.facing])
	_check("it started in front of the player, not inside them",
		bolt.global_position.x > player.global_position.x,
		"%.1f against %.1f" % [bolt.global_position.x,
			player.global_position.x])

	# **Horizontally forward**, which is the author's own word for it.
	var from := bolt.global_position
	await _advance(_frames(0.200))
	if is_instance_valid(bolt):
		_check("it travels forward", bolt.global_position.x > from.x + 8.0,
			"%.1f to %.1f" % [from.x, bolt.global_position.x])
		_check("and horizontally -- gravity is not in this",
			is_equal_approx(bolt.global_position.y, from.y),
			"%.2f to %.2f" % [from.y, bolt.global_position.y])
	else:
		_check("it travels forward", false, "the bolt was freed too early")
		_check("and horizontally -- gravity is not in this", false, "freed")

	# **One swing is one bolt, and nothing above could see that.** The
	# window stays open from 0.200 s to 0.333 s -- eight physics frames at
	# 60 -- so a watcher that read the window's VALUE instead of its rising
	# edge would fire on every one of them. Both checks above run on the
	# frame the first bolt appeared, where eight-per-swing and one-per-swing
	# look identical. This one runs after the window has closed.
	#
	# It is the hole a mutation found: dropping `not _hitbox_was_open` from
	# `player.gd` passed all 91 checks.
	_check("and the window staying open does not fire a second",
		player.bolts_fired == 1, str(player.bolts_fired))
	_check("so one swing is one bolt, however long the window is",
		_bolt_count(room) == 1, str(_bolt_count(room)))

	# **It does not live forever.** A projectile that never expires is a
	# leak the room fills up with.
	await _advance(_frames(staff.bolt_life_s + 0.400))
	_check("and it expires rather than flying out of the world forever",
		_bolt_count(room) == 0, str(_bolt_count(room)))

	# The mirror. §9.0.2's bug was a hitbox that never followed the facing;
	# a bolt that always flew right would be the same bug wearing a staff.
	_key(KEY_A, true)
	await _advance(_frames(0.200))
	_key(KEY_A, false)
	var before := player.bolts_fired
	await _tap(KEY_J)
	waited = 0
	while player.bolts_fired == before and waited < budget:
		await _advance(1)
		waited += 1
	var left := _first_bolt(room)
	_check("facing left, the player fires left",
		left != null and left.direction == -1,
		"facing %d" % player.facing)
	if left != null:
		var start := left.global_position.x
		await _advance(_frames(0.200))
		if is_instance_valid(left):
			_check("and it travels left", left.global_position.x < start - 8.0,
				"%.1f to %.1f" % [start, left.global_position.x])
		else:
			_check("and it travels left", false, "freed early")

	await _close(room)


## Which weapon can hurt what, driven through a real guard.
func _section_damage() -> void:
	# A sword connects. This is the behaviour every suite before this
	# revision assumed, asserted here so the staff's half has something to
	# be different from.
	var w := await _world(true)
	var player: Player = w[&"player"]
	var guard: Node2D = w[&"guard"]
	var before: int = guard.get("health")
	guard.global_position = Vector2(player.global_position.x + 24.0, STAND_Y)
	await _advance(2)
	await _tap(KEY_J)
	await _advance(_frames(0.500))
	_check("a sword in reach takes a point off the guard",
		int(guard.get("health")) < before,
		"%d to %d" % [before, int(guard.get("health"))])
	await _close(w[&"world"])

	# **A staff cannot cut**, and the proof has to be a real swing with a
	# real guard standing inside the hitbox -- not a reading of
	# `collision_mask`, which section C already did. The bolt is removed
	# from the weapon so that the only thing that could land is the blade.
	var w2 := await _world(true)
	var player2: Player = w2[&"player"]
	var guard2: Node2D = w2[&"guard"]
	var blunt := (load(STAFF) as Weapon).duplicate() as Weapon
	blunt.bolt_scene = null
	player2.equip(blunt)
	var before2: int = guard2.get("health")
	guard2.global_position = Vector2(player2.global_position.x + 24.0, STAND_Y)
	await _advance(2)
	await _tap(KEY_J)
	await _advance(_frames(0.500))
	_check("a staff swung at the same guard from the same place does not",
		int(guard2.get("health")) == before2,
		"%d to %d" % [before2, int(guard2.get("health"))])
	_check("and the swing really happened -- this is not a dead clip",
		player2.swing_count > 0, str(player2.swing_count))
	await _close(w2[&"world"])

	# The bolt does the damage instead, and spends itself doing it.
	var w3 := await _world(true)
	var player3: Player = w3[&"player"]
	var guard3: Node2D = w3[&"guard"]
	var room3: Node = w3[&"world"]
	player3.equip(load(STAFF) as Weapon)
	var before3: int = guard3.get("health")
	guard3.global_position = Vector2(player3.global_position.x + 48.0, STAND_Y)
	await _advance(2)
	await _tap(KEY_J)
	await _advance(_frames(0.900))
	_check("but its bolt does", int(guard3.get("health")) < before3,
		"%d to %d" % [before3, int(guard3.get("health"))])
	_check("and the bolt is spent on the hit, not passing through",
		_bolt_count(room3) == 0, str(_bolt_count(room3)))
	await _close(w3[&"world"])


## §2 of the design document is [decided]: a line may react to WHO is home
## and never to how many. `test_dialogue.gd` section A scans every line
## `lines_for` can produce; these are not in `lines_for`, so this is where
## they are scanned.
func _section_lines() -> void:
	for id in WeaponRack.ids():
		var said := DialogueLines.weapon_lines(id)
		_check("the blacksmith has something to say about the %s" % id,
			said.size() > 0, str(said.size()) + " lines")
		var digits := 0
		for line in said:
			for ch in line:
				if ch >= "0" and ch <= "9":
					digits += 1
		_check("and not one character of it is a digit", digits == 0,
			", ".join(said))

	_check("a weapon this build does not have costs a line, not a crash",
		DialogueLines.weapon_lines("trebuchet").size() == 0)


## The save field, against §3's five rules.
func _section_save() -> void:
	_wipe()
	var save := SaveFile.new(TEST_SAVE)

	var fresh := save.load_best()
	_check("a missing file names no weapon", fresh.weapon_id == "",
		fresh.weapon_id)

	# **The key is ABSENT until somebody chooses**, which is what makes
	# "additive at version 1" true rather than merely intended.
	save.save_best(12.5)
	save.save_rescued([0] as Array[int])
	var raw := FileAccess.get_file_as_string(TEST_SAVE)
	_check("a file written before any swap has no weapon key at all",
		not raw.contains("weapon"), raw.strip_edges())

	var wrote := save.save_weapon("staff")
	_check("writing the weapon succeeds", wrote.ok(), wrote.message)
	var back := save.load_best()
	_check("and it comes back", back.weapon_id == "staff", back.weapon_id)
	# Neither door may wipe the other's field -- `save_best` and
	# `save_rescued` have had that rule since §9.0.10 and this is the third
	# field it has to hold for.
	_check("the best clear survived the weapon write",
		is_equal_approx(back.best_s, 12.5), str(back.best_s))
	_check("and so did the roster", back.rescued == ([0] as Array[int]),
		str(back.rescued))

	save.save_best(9.0)
	_check("and the weapon survives a best time", save.load_best().weapon_id
		== "staff", save.load_best().weapon_id)
	save.save_rescued([1] as Array[int])
	_check("and a rescue", save.load_best().weapon_id == "staff",
		save.load_best().weapon_id)
	# §9.0.13: a new game empties the hall and keeps the record. The weapon
	# is neither, and making the player find the blacksmith again would be
	# the menu overreaching in exactly the way that revision refused.
	save.erase_rescued()
	var after := save.load_best()
	_check("a new game empties the hall", after.rescued.is_empty(),
		str(after.rescued))
	_check("and does NOT take the weapon away", after.weapon_id == "staff",
		after.weapon_id)

	# RULE 2: an id this build does not have is an error, for
	# `_read_rescued`'s own reason -- something wrote a weapon this game
	# does not have, and silently rewriting that file is what rule 1 exists
	# to prevent.
	_wipe()
	var handle := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	handle.store_string('{"version": 1, "best_guard_clear_s": 3.0,'
		+ ' "rescued": [], "weapon": "trebuchet"}')
	handle.close()
	var bad := SaveFile.new(TEST_SAVE).load_best()
	_check("a weapon this build does not have reads as corrupt",
		bad.status == SaveFile.Status.CORRUPT, bad.message)

	_wipe()
	handle = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	handle.store_string('{"version": 1, "best_guard_clear_s": 3.0,'
		+ ' "rescued": [], "weapon": 7}')
	handle.close()
	var wrong := SaveFile.new(TEST_SAVE).load_best()
	_check("and so does a weapon that is not even a string",
		wrong.status == SaveFile.Status.CORRUPT, wrong.message)

	# A file from before weapons existed. This is the whole additive claim.
	_wipe()
	handle = FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	handle.store_string('{"version": 1, "best_guard_clear_s": 14.93,'
		+ ' "rescued": [0], "written_at": "2026-12-11T03:54:32"}')
	handle.close()
	var old := SaveFile.new(TEST_SAVE).load_best()
	_check("a save written before weapons existed still reads",
		old.status == SaveFile.Status.OK, old.message)
	_check("with its best clear intact", is_equal_approx(old.best_s, 14.93),
		str(old.best_s))
	_check("its roster intact", old.rescued == ([0] as Array[int]),
		str(old.rescued))
	_check("and no weapon named", old.weapon_id == "", old.weapon_id)
	_wipe()


## The hall, driven with the key the player actually presses.
func _section_hall() -> void:
	_wipe()
	var hall: Shrine = load(SHRINE).instantiate()
	hall.save_path = TEST_SAVE
	root.add_child(hall)
	await _advance(2)
	var player: Player = hall.get_node(^"Player")

	# **An empty save does not mean an empty hand.** The file names nobody;
	# the player is still carrying what they walked in with.
	_check("with nothing saved the player carries the first weapon",
		hall.weapon_id == "sword", hall.weapon_id)
	_check("and is actually holding it, not merely recorded as holding it",
		player.weapon != null and player.weapon.id == "sword",
		"" if player.weapon == null else player.weapon.id)

	# Standing nowhere near him changes nothing.
	for i in 3:
		player.global_position = Vector2(NOBODY_X, HALL_STAND_Y)
		await _advance(1)
	print("      fixture pinned at (%.1f, %.1f)" % [NOBODY_X, HALL_STAND_Y])
	await _tap(KEY_E)
	_check("pressing the key away from the anvil swaps nothing",
		hall.weapon_id == "sword", hall.weapon_id)

	for i in 3:
		player.global_position = Vector2(BLACKSMITH_X, HALL_STAND_Y)
		await _advance(1)
	print("      fixture pinned at (%.1f, %.1f)" % [BLACKSMITH_X, HALL_STAND_Y])
	var who := hall.talker_in_reach()
	_check("the blacksmith is the one in reach",
		who != null and who.speaker_id == Shrine.BLACKSMITH_ID,
		"" if who == null else who.speaker_id)

	await _tap(KEY_E)
	_check("talking to him opens a conversation", hall.dialogue().is_open())
	_check("and swaps the weapon", hall.weapon_id == "staff", hall.weapon_id)
	_check("the player is holding the staff on the frame the box opens",
		player.weapon != null and player.weapon.id == "staff",
		"" if player.weapon == null else player.weapon.id)
	# §9.0.11's rule one, still true: the box opens on HIS script. The
	# hand-over goes last, which is why `test_dialogue.gd` needed no edit.
	_check("the box still opens on the blacksmith's own first line",
		hall.dialogue().current_line()
			== DialogueLines.lines_for("blacksmith", hall.rescued)[0],
		hall.dialogue().current_line())
	_check("and the file says so",
		SaveFile.new(TEST_SAVE).load_best().weapon_id == "staff",
		SaveFile.new(TEST_SAVE).load_best().weapon_id)

	# Read to the end, then talk again. The ring is a ring in the room as
	# well as in the rack.
	var said := DialogueLines.weapon_lines("staff")
	var found := false
	var guard := 0
	while hall.dialogue().is_open() and guard < 64:
		if hall.dialogue().current_line() == said[0]:
			found = true
		await _tap(KEY_E)
		guard += 1
	_check("his script reaches the hand-over line before it ends", found)
	_check("and the conversation ends rather than spinning",
		not hall.dialogue().is_open(), "%d presses" % guard)

	await _tap(KEY_E)
	_check("talking again swaps back", hall.weapon_id == "sword",
		hall.weapon_id)
	_check("and the player is holding the sword again",
		player.weapon != null and player.weapon.id == "sword",
		"" if player.weapon == null else player.weapon.id)
	_check("and the file followed",
		SaveFile.new(TEST_SAVE).load_best().weapon_id == "sword",
		SaveFile.new(TEST_SAVE).load_best().weapon_id)

	hall.queue_free()
	await process_frame

	# **A hall opened on a save that names the staff hands you the staff**,
	# which is the half of the loop a swap test alone would not cover: the
	# floor reads this same file.
	SaveFile.new(TEST_SAVE).save_weapon("staff")
	var again: Shrine = load(SHRINE).instantiate()
	again.save_path = TEST_SAVE
	root.add_child(again)
	await _advance(2)
	_check("re-entering the hall remembers the staff",
		again.weapon_id == "staff", again.weapon_id)
	var p2: Player = again.get_node(^"Player")
	_check("and puts it back in the player's hands",
		p2.weapon != null and p2.weapon.id == "staff",
		"" if p2.weapon == null else p2.weapon.id)
	again.queue_free()
	await process_frame
	_wipe()
