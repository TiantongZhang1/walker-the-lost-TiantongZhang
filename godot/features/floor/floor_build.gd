class_name FloorBuild
extends Node

## Turns `main.tscn` into whichever of the four floors the save says you
## are on.
##
## [b]Why `main.tscn` is not copied four times.[/b] That scene is a room
## plus `Run`, `Progress`, `Overlay`, the HUD, three particle drivers, the
## hit stop, the capture rig and the debug keys. Copied, every one of those
## becomes four places to fix. So the wiring stays in one scene and the
## floor is an argument: `FloorSpec`, four `.tres` files, and this node.
##
## [b]Floor one's spec reproduces the scene as it was built by hand[/b],
## which is how this change is proved harmless rather than argued harmless.
## Every suite that loads `main.tscn` still finds `Guard`, `Player`,
## `Traps/SpikeTrap1`, `Ledges/LedgeA`, `Chest`, `Door`, `DungeonMotes`,
## `StepDustDriver` and `HitBurstSpawner` under the same names at the same
## positions, and all of them pass unedited.
##
## [b]Which floor, and how it knows.[/b] §3's flow chart gates each
## descent on the key from the floor above -- "floor 1 needs no key" -- so
## the four are always met in order, and the number of predecessors already
## home is the floor you are on. [b]That is the roster the save already
## holds[/b]; there is no floor field and nothing new to keep in step.
## `shrine.gd` asks the same question of the same file and gets the same
## answer, which is why the stair and the room cannot disagree.
##
## [b]It ships inert[/b] -- `save_path` empty means "do not ask, I am floor
## one" -- which is the fifth use of that shape after `Progress.save_path`,
## `Overlay.pauses_on_end`, `CombatFeedback.hit_stop_frames` and
## `ShrineBoot`. `CHANGE-BRIEF.md` §9.0.10's lesson applies and was applied:
## [b]this is one node, not a builder plus a boot[/b], because children get
## `_ready` before their parent and the two-node version of this was a null
## crash that no headless suite could see.

## The four, in floor order. Indexed by how many predecessors are home.
const SPECS: Array[String] = [
	"res://features/floor/floor_01.tres",
	"res://features/floor/floor_02.tres",
	"res://features/floor/floor_03.tres",
	"res://features/floor/floor_04.tres",
]
const TRAP_SCENE: PackedScene = preload("res://features/traps/spike_trap.tscn")
const GUARD_SCENE: PackedScene = preload("res://features/enemy/guard.tscn")
const FLOOR_TILE: Texture2D = preload("res://assets/sprites/floor_tile.png")
## The trap sprite stands on the floor surface. One number, from the scene
## `main.tscn` shipped with.
const TRAP_Y := 200.0
## Where a monster is dropped in from. The same y `main.tscn` gives its
## boss: they fall the last 36 px onto the floor on the first frame, which
## is what every figure in this room does.
const MINION_Y := 150.0
## The first three keep the names the scene gave them, because four scripts
## outside this feature look them up by those names.
const LEDGE_NAMES: Array[String] = ["LedgeA", "LedgeB", "LedgeC"]

## Which floor this is, after the save has been read. Public for tests.
var spec: FloorSpec = null
## Empty means read nothing, which is floor one. `main.gd` fills it in a
## real run, the way it fills `Progress.save_path`.
@export var save_path: String = ""
## The floor to build when nothing is injected and nothing is read. Set in
## `main.tscn` so that the scene on disk still declares what it is.
@export var default_spec: FloorSpec = null
## What the save said, kept for the same reason `Progress` keeps it.
var last_message := "no save path set, so floor one"


func _ready() -> void:
	spec = _choose()
	apply(spec)


## The floor the roster implies. A save that cannot be read is floor one,
## which is the truthful answer: a roster we cannot read is not evidence
## that anybody came home.
func _choose() -> FloorSpec:
	var fallback: FloorSpec = default_spec if default_spec != null \
		else load(SPECS[0])
	if save_path == "":
		return fallback
	var result := SaveFile.new(save_path).load_best()
	last_message = result.message
	if result.status != SaveFile.Status.OK:
		return fallback
	var depth: int = mini(result.rescued.size(), SPECS.size() - 1)
	# A clean read carries no message, so do not print " -- floor 2" with
	# nothing in front of the dash.
	last_message = "floor %d" % (depth + 1) if result.message == "" \
		else "%s -- floor %d" % [result.message, depth + 1]
	return load(SPECS[depth]) as FloorSpec


## Public, and the whole of this node's job. A test hands it any spec and
## reads the room back.
func apply(to: FloorSpec) -> void:
	if to == null:
		return
	spec = to
	var room := get_parent()
	if room == null:
		return
	_paint(room)
	_lay_out(room)
	_dress_the_boss(room)
	var run := room.get_node_or_null(^"Run") as Run
	if run != null:
		# One number, not two: the floor index IS the predecessor index,
		# because floor one's boss is `rescued[0]`.
		run.predecessor_index = to.index


## -------------------------------------------------------------- paint
func _paint(room: Node) -> void:
	var back := room.get_node_or_null(^"Backdrop")
	if back != null:
		back.wall = spec.wall
		back.mortar = spec.mortar
		back.alcove_edge = spec.alcove_edge
		back.alcove_recess = spec.alcove_recess
		back.accent = spec.accent
		back.accent_core = spec.accent_core
		back.lit_lip = spec.lit_lip
		back.light_from = spec.light_from
		back.torch_x = spec.torch_x.duplicate()
		back.alcove_x = spec.alcove_x.duplicate()
		back.lip_breaks_at_traps = spec.lip_breaks_at_traps
		# A10 run 15: where the arch stands and the weeds begin. Zero is
		# "this floor is one room", which is still floors two to four.
		back.boss_room_from = spec.boss_room_from
		back.arena_style = spec.arena_style
		# The lip is drawn from the traps' positions, so the redraw has to
		# happen after they have moved. `_lay_out` asks for it again.
		(back as CanvasItem).queue_redraw()

	var tile := room.get_node_or_null(^"Floor/Sprite2D") as CanvasItem
	if tile != null:
		tile.modulate = spec.floor_tint
	var motes := room.get_node_or_null(^"DungeonMotes") as CanvasItem
	if motes != null:
		motes.modulate = spec.mote_tint


## ------------------------------------------------------------- layout
func _lay_out(room: Node) -> void:
	_move(room, ^"Player", spec.player_x, -1.0)
	_move(room, ^"Guard", spec.guard_x, -1.0)
	_move(room, ^"Chest", spec.chest_x, -1.0)
	_move(room, ^"Door", spec.door_x, -1.0)

	var ledges := room.get_node_or_null(^"Ledges")
	if ledges != null:
		_build_ledges(ledges)
	var traps := room.get_node_or_null(^"Traps")
	if traps != null:
		_build_traps(traps)
	var minions := room.get_node_or_null(^"Minions")
	if minions != null:
		_build_minions(minions)

	var back := room.get_node_or_null(^"Backdrop") as CanvasItem
	if back != null:
		back.queue_redraw()


## Move a node's x and leave its y where the scene put it, unless a y is
## given. Every figure in this room stands on the same floor surface, so
## the y is the scene's business and the x is the floor's.
func _move(room: Node, path: NodePath, x: float, y: float) -> void:
	var node := room.get_node_or_null(path) as Node2D
	if node == null:
		return
	node.position = Vector2(x, node.position.y if y < 0.0 else y)


## **Rebuilt, not repositioned.** A floor may have five ledges or two, and
## three scene-authored bodies cannot become five by moving. The first
## three keep the scene's names so that anything looking for `LedgeA`
## still finds one.
func _build_ledges(ledges: Node) -> void:
	for child in ledges.get_children():
		ledges.remove_child(child)
		child.queue_free()
	for i in spec.ledges.size():
		var rect := spec.ledge_rect(i)
		var body := StaticBody2D.new()
		body.name = LEDGE_NAMES[i] if i < LEDGE_NAMES.size() else "Ledge%d" % (i + 1)
		body.position = Vector2(spec.ledges[i].x, spec.ledges[i].y)
		body.collision_layer = 1
		body.collision_mask = 0

		var art := Sprite2D.new()
		art.name = "Sprite2D"
		art.texture = FLOOR_TILE
		art.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		art.region_enabled = true
		art.region_rect = Rect2(0.0, 0.0, rect.size.x, rect.size.y)
		art.modulate = spec.floor_tint
		body.add_child(art)

		var hit := CollisionShape2D.new()
		hit.name = "CollisionShape2D"
		var box := RectangleShape2D.new()
		box.size = rect.size
		hit.shape = box
		body.add_child(hit)
		ledges.add_child(body)


## Traps are repositioned where they exist and instanced where they do not.
## `SpikeTrap1`, `2` and `3` are looked up by name by three capture and cost
## scripts, so the first three are never destroyed -- only moved.
func _build_traps(traps: Node) -> void:
	var have := traps.get_child_count()
	for i in spec.traps.size():
		var trap: Node2D
		if i < have:
			trap = traps.get_child(i) as Node2D
		else:
			trap = TRAP_SCENE.instantiate() as Node2D
			trap.name = "SpikeTrap%d" % (i + 1)
			traps.add_child(trap)
		trap.position = Vector2(spec.traps[i], TRAP_Y)
	# A floor with fewer traps than the scene carries gets the spares put
	# somewhere no player goes rather than freed, because three scripts
	# outside this feature expect `SpikeTrap1..3` to exist.
	for i in range(spec.traps.size(), traps.get_child_count()):
		var spare := traps.get_child(i) as Node2D
		spare.position = Vector2(-400.0 - float(i) * 64.0, TRAP_Y)


## **Rebuilt like the ledges, not parked like the traps.** Three capture
## and cost scripts look up `SpikeTrap1..3` by name, which is why a spare
## trap is moved off the west edge rather than freed; nothing outside this
## feature knows a minion's name. And a parked minion is not inert the way
## a parked trap is -- it would go on patrolling somewhere nobody can see
## it, which is a live enemy in the physics budget and in every
## `is Guard` walk in the project.
func _build_minions(host: Node) -> void:
	var have := host.get_child_count()
	for i in spec.minions.size():
		var one: Guard
		if i < have:
			one = host.get_child(i) as Guard
		else:
			one = GUARD_SCENE.instantiate() as Guard
			one.name = "Minion%d" % (i + 1)
			host.add_child(one)
		_dress_a_minion(one, i)
	for i in range(host.get_child_count() - 1, spec.minions.size() - 1, -1):
		var spare := host.get_child(i)
		host.remove_child(spare)
		spare.queue_free()


## One number in the spec becomes a whole small monster.
##
## [b]`is_boss` is written here and not left to the scene[/b], because a
## minion instanced on floor two has never seen `main.tscn` and would
## otherwise arrive carrying `guard.tscn`'s default, which is `true`. A
## monster that thinks it is the boss drops a key and ends the floor.
func _dress_a_minion(one: Guard, i: int) -> void:
	one.position = Vector2(spec.minions[i], MINION_Y)
	one.is_boss = false
	one.max_health = spec.minion_health
	one.health = spec.minion_health
	var posts := spec.minion_posts(i)
	one.post_west = posts.x
	one.post_east = posts.y
	one.move_speed = spec.minion_speed
	one.sight_px = spec.minion_sight_px
	one.strike_px = spec.minion_strike_px
	one.strike_cooldown = spec.minion_strike_cooldown
	one.dwell_seconds = spec.minion_dwell_seconds
	one.bulk = spec.minion_bulk
	# **Every field, every time, including the ones that are zero.**
	# §9.0.21's P8 was a builder that kept a scene and zeroed a range;
	# the small monsters are one re-dress away from the same bug, and a
	# pilgrim that kept its book on floor one would be a floor-one slime
	# that throws scripture.
	one.volley_scene = spec.minion_volley_scene
	one.volley_px = spec.minion_volley_px
	one.volley_speed = spec.minion_volley_speed
	one.volley_life_s = spec.minion_volley_life_s
	one.volley_damage = spec.minion_volley_damage
	one.volley_cooldown = spec.minion_volley_cooldown
	one.volley_muzzle = spec.minion_volley_muzzle
	# A minion never chains, bursts or calls fire out of the floor. Those
	# are the boss's and they are written here so that a minion re-dressed
	# after one cannot keep them.
	one.strike_chain = 1
	one.strike_gap = 0.0
	one.volley_burst = 1
	one.volley_spacing = 0.0
	one.pillar_scene = null
	one.pillar_px = 0.0
	# A seed each, or three monsters standing in a row jitter their dwell
	# identically and read as one animation played three times.
	one.rng_seed = 20261215 + i * 101
	one.fit_attack_to_reach()
	one.fit_hurtbox_to_bulk()
	if spec.minion_texture != null:
		one.monster_texture = spec.minion_texture
		var art := one.get_node_or_null(^"Sprite2D") as Sprite2D
		if art != null:
			art.texture = spec.minion_texture
		one.fit_sprite_to_texture()


## --------------------------------------------------------------- boss
func _dress_the_boss(room: Node) -> void:
	var guard := room.get_node_or_null(^"Guard") as Guard
	if guard != null:
		guard.max_health = spec.guard_health
		guard.health = spec.guard_health
		guard.post_west = spec.post_west
		guard.post_east = spec.post_east
		# How this one fights. `sight_px` is the only sight number a floor
		# names -- the release radius is derived inside `guard.gd` from
		# `SIGHT_BAND`, so two floors cannot disagree about a band that is
		# not theirs to set. `strike_px` likewise sizes the `Attack` box.
		guard.move_speed = spec.guard_speed
		guard.sight_px = spec.guard_sight_px
		guard.strike_px = spec.guard_strike_px
		guard.strike_cooldown = spec.guard_strike_cooldown
		guard.dwell_seconds = spec.guard_dwell_seconds
		guard.fit_attack_to_reach()
		guard.bulk = spec.boss_bulk
		guard.fit_hurtbox_to_bulk()
		# The ranged half. **Every field, every time, including the ones
		# that are zero** -- a boss dressed for floor two and then
		# re-dressed for floor one keeps whatever the builder does not
		# overwrite, and a floor-one boss that kept floor two's
		# `volley_px` would fire a wave it has no scene for. The
		# builder's job is to leave the node holding THIS floor's
		# numbers, not to leave it holding the ones that differ.
		guard.volley_scene = spec.boss_volley_scene
		guard.volley_px = spec.boss_volley_px
		guard.volley_speed = spec.boss_volley_speed
		guard.volley_life_s = spec.boss_volley_life_s
		guard.volley_damage = spec.boss_volley_damage
		guard.volley_cooldown = spec.boss_volley_cooldown
		guard.volley_muzzle = spec.boss_volley_muzzle
		# And the floor half, on the same terms. Four fields, every
		# time, including the ones that are zero.
		guard.pillar_scene = spec.boss_pillar_scene
		guard.pillar_px = spec.boss_pillar_px
		guard.pillar_cooldown = spec.boss_pillar_cooldown
		guard.pillar_damage = spec.boss_pillar_damage
		# And the two commitments, on the same terms again. A floor that
		# names neither writes 1 and 0, which is what every boss before
		# floor four was built with and is not the same as "leave it".
		guard.strike_chain = spec.guard_strike_chain
		guard.strike_gap = spec.guard_strike_gap
		guard.volley_burst = spec.boss_volley_burst
		guard.volley_spacing = spec.boss_volley_spacing
		if spec.monster_texture != null:
			guard.monster_texture = spec.monster_texture
			var art := guard.get_node_or_null(^"Sprite2D") as Sprite2D
			if art != null:
				art.texture = spec.monster_texture
			# The picture may be any size; the feet go on the floor.
			guard.fit_sprite_to_texture()
		if spec.human_texture != null:
			guard.human_texture = spec.human_texture
	var drop := room.get_node_or_null(^"KeyDrop")
	if drop != null:
		drop.set("key_tint", spec.key_tint)
