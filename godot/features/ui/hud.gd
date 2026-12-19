extends CanvasLayer

## The first thing this game has ever drawn that is not the world.
##
## Until now the player's health existed only as an integer nobody could
## see: `player.health` changed, `health_changed` fired, and nothing was
## listening. The same was true of the run clock, because there was no run.
##
## [b]It reads and writes nothing.[/b] It subscribes to `Run`'s two signals
## and to the player's `health_changed`, and draws. Delete this node and
## the game plays identically - the same rule `guard_debug.gd` follows, and
## for the same reason: a presentation node that can change the game is a
## presentation node that can break it.
##
## **640 x 360 logical.** Every size here is in that space, so the font
## sizes look absurd next to a desktop UI and are correct here: 10 px is a
## third of the player's height.

const INK := Color(0.96, 0.95, 0.90)
const DIM := Color(0.96, 0.95, 0.90, 0.55)
const LOST_INK := Color(0.84, 0.24, 0.18)
const CLEARED_INK := Color(0.84, 0.69, 0.38)
## Brass, the colour the key is actually drawn in -- see
## `tools/make_exit_sprites.py`. The HUD and the sprite agreeing is the
## only thing connecting the two for a player.
const KEY_INK := Color(0.78, 0.59, 0.38)
## Brass again, and on purpose: `tools/make_chest_sprites.py` draws the
## coin in the key's colour because both are things a floor hands you.
## Two HUD lines in one colour is the same sentence said twice.
const GOLD_INK := Color(0.78, 0.59, 0.38)

@onready var _health: Label = $Health
@onready var _timer: Label = $Timer
@onready var _end_card: Label = $EndCard
@onready var _key: Label = $Key
@onready var _gold: Label = $Gold
@onready var _weapon: TextureRect = $Weapon

@onready var _frame: Node2D = $Filigree
@onready var _boss_name: Label = $BossName
@onready var _boss := get_node_or_null(^"../Guard") as Guard
@onready var _build := get_node_or_null(^"../FloorBuild") as FloorBuild

var _hp := 0
var _max_hp := 1
var _boss_hp := -1
var _boss_max := 0
var _run: Run = null
var _player: Node = null


func _ready() -> void:
	_frame.draw.connect(_draw_frame)
	_boss_name.hide()
	_end_card.visible = false
	# **Blank, not greyed out, until the key exists.** The design document
	# asks for a UI that is "minimal and in-world" and refuses even a floor
	# number. A permanently visible empty key slot is a hint that the floor
	# has a key, delivered before the player has met the thing carrying it.
	_key.text = ""
	_key.add_theme_color_override("font_color", KEY_INK.lightened(0.36))
	# Blank until the first coin, for the key's reason: a visible "0" is a
	# promise that gold matters, made before the player has seen any.
	_gold.text = ""
	_gold.add_theme_color_override("font_color", GOLD_INK.lightened(0.36))
	# **Blank until somebody is holding something**, for the key's reason
	# one more time. A floor is entered with a weapon in hand on every path
	# this game has, so the slot is never actually empty in play -- but an
	# empty frame drawn by a fixture that equips nothing should show
	# nothing rather than the last run's sword.
	_weapon.texture = null
	_find()
	if _player != null:
		_player.health_changed.connect(_on_health_changed)
		_on_health_changed(_player.health, _player.MAX_HEALTH)
		# **Connected AND read.** `main.gd` equips from the save in its own
		# `_ready`, and which of these two nodes gets there first is a
		# question about scene order that this file must not have an
		# opinion about: the signal catches a later equip, the read catches
		# an earlier one.
		_player.weapon_changed.connect(_on_weapon_changed)
		_on_weapon_changed(_player.weapon)
	if _run != null:
		_run.tick.connect(_on_tick)
		_run.state_changed.connect(_on_state_changed)
		_run.key_taken.connect(_on_key_taken)
		_run.gold_changed.connect(_on_gold_changed)
		_on_tick(_run.elapsed_s)
		if _run.has_key:
			_on_key_taken()
		if _run.gold > 0:
			_on_gold_changed(_run.gold)


## Same walk as `run.gd` and `guard.gd`, and for the same reason: a scene a
## test instantiated has no `current_scene`.
func _find() -> void:
	var root: Node = self
	while root.get_parent() != null and root.get_parent() != get_tree().root:
		root = root.get_parent()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Run and _run == null:
			_run = node
		elif node is Player and _player == null:
			_player = node
		for child in node.get_children():
			stack.append(child)


func _on_health_changed(current: int, maximum: int) -> void:
	_hp = current
	_max_hp = maxi(1, maximum)
	_frame.queue_redraw()
	_health.text = "HP %d/%d" % [current, maximum]
	_health.add_theme_color_override("font_color",
		Color("ff795b") if current <= 1 else INK)


## [b]The icon is the weapon's own, not a lookup table here.[/b] A second
## list of weapons in the HUD is `WeaponRack`'s own warning -- "two copies
## of this list is how a weapon gets saved that the game cannot load" --
## arriving in a presentation node, where it would go stale silently.
func _on_weapon_changed(weapon: Weapon) -> void:
	_frame.queue_redraw()
	_weapon.texture = weapon.icon if weapon != null else null
	_weapon.visible = _weapon.texture != null


func _on_tick(elapsed_s: float) -> void:
	_timer.text = "%5.2f" % elapsed_s


func _on_state_changed(to: Run.State) -> void:
	_frame.queue_redraw()
	match to:
		Run.State.PLAYING:
			_end_card.visible = false
			_key.text = ""
			_gold.text = ""
		Run.State.CLEARED:
			_show("FLOOR CLEARED\n%5.2f" % _run.elapsed_s, CLEARED_INK)
		Run.State.LOST:
			_show("THE LOST\n%5.2f" % _run.elapsed_s, LOST_INK)


func _on_key_taken() -> void:
	_frame.queue_redraw()
	_key.text = "KEY"


func _on_gold_changed(total: int) -> void:
	_frame.queue_redraw()
	_gold.text = "" if total <= 0 else "GOLD %d" % total


func _show(text: String, colour: Color) -> void:
	_end_card.text = text
	_end_card.add_theme_color_override("font_color", colour)
	_end_card.visible = true

# The bar is a view of the live guard. Crossing the threshold reveals its
# title and purification removes it, even when the body stays in the room.
const TITLES := ["THE DROWNED KING", "FURNACE WARDEN", "THE BONE ORACLE", "ECLIPSED BISHOP"]
const SHADE := Color("080b17")
const BRASS := Color("986545")
const GLINT := Color("f8d48b")
const SLATE := Color("192038")


func _process(_delta: float) -> void:
	if not is_instance_valid(_boss) or not is_instance_valid(_build) \
			or _build.spec == null or not is_instance_valid(_player):
		if _boss_name.visible:
			_boss_name.hide()
			_frame.queue_redraw()
		return
	var spec := _build.spec
	var engaged: bool = spec.boss_room_from > 0.0 and _player.position.x >= spec.boss_room_from \
		and _boss.health > 0 and not _boss.is_purified and not _end_card.visible
	var title: String = TITLES[clampi(spec.arena_style, 0, TITLES.size() - 1)]
	if engaged and _boss_name.text != title:
		_boss_name.text = title
	if engaged != _boss_name.visible or _boss.health != _boss_hp or _boss.max_health != _boss_max:
		_boss_name.visible = engaged
		_boss_hp = _boss.health
		_boss_max = _boss.max_health
		_frame.queue_redraw()


func _box(x: int, y: int, w: int, h: int, col: Color) -> void:
	_frame.draw_rect(Rect2(x, y, w, h), col)


func _facet(x: int, y: int, r: int, col: Color) -> void:
	for i in range(-r, r + 1):
		var half := r - absi(i)
		_box(x - half, y + i, 2 * half + 1, 1, col)


func _plate(x: int, y: int, w: int, h: int) -> void:
	_box(x + 2, y + 2, w - 4, h + 1, Color("060718ad"))
	for n in 3:
		var c: Color = [SHADE, BRASS, SHADE][n]
		var cut := 5 - n
		_box(x + 5, y + n, w - 10, h - 2 * n, c)
		_box(x + n, y + 5, w - 2 * n, h - 10, c)
		for i in range(1, cut):
			_box(x + 5 - i, y + n + i, w - 10 + i * 2, h - 2 * (n + i), c)
	_box(x + 5, y + 1, w - 10, 1, GLINT)
	_box(x + 5, y + h - 3, w - 10, 1, SLATE)


func _vitals(x: int, y: int, w: int, cap: int, hp: int) -> void:
	for i in range(cap):
		var a := x + roundi(float(w * i) / cap)
		var span := roundi(float(w * (i + 1)) / cap) - (a - x) - 1
		_box(a, y, span, 7, Color("3b2436"))
		_box(a, y + 1, span, 5, Color("211828"))
		if i < hp:
			_box(a, y, span, 7, Color("842339"))
			_box(a, y + 1, span, 4, Color("d93f4b"))
			_box(a, y, span, 2, Color("ff725c"))
			_box(a + 1, y, maxi(1, span - 3), 1, Color("ffb27d"))


func _draw_frame() -> void:
	_plate(20, 8, 111, 30)
	_vitals(48, 26, 76, _max_hp, _hp)
	# A miniature of the player's hood, scarf and illuminated visor.
	_facet(26, 24, 22, SHADE)
	_facet(26, 24, 20, BRASS)
	_facet(26, 24, 19, GLINT)
	_facet(26, 24, 18, SHADE)
	_facet(26, 24, 16, SLATE)
	var hood := [".....bbb.....","...bbcccb....","..bccddccb...",".bccdddddcb..",
		".bcddeeeecbb.","bccdeaaaaaab.","bcdeaffffffa.","bcdeaaafffa..",
		".bdeaaaaaa...","..beeeedd....",".ggghhhhhg...","ggdgggggdd...","..dddeeee...."]
	var dyes := {"a": SHADE, "b": Color("8097d3"), "c": Color("4b689c"),
		"d": Color("2e3e6a"), "e": Color("151b35"), "f": Color("66edff"),
		"g": Color("6948a1"), "h": Color("b994fa")}
	for y in hood.size():
		for x in hood[y].length():
			var cell: String = hood[y][x]
			if cell != ".":
				_box(13 + 2*x, 11 + 2*y, 2, 2, dyes[cell])
	if _weapon.visible:
		_plate(128, 12, 24, 24)
	_plate(560, 7, 73, 23)
	for i in 5:
		var half := absi(2 - i)
		_box(573 - half, 14 + i * 2, 2 * half + 1, 2, GLINT)
	_box(569, 13, 9, 1, BRASS)
	_box(569, 24, 9, 1, BRASS)
	if not _gold.text.is_empty():
		_plate(7, 45, 88, 19)
		_facet(18, 54, 4, BRASS)
		_facet(18, 54, 3, GLINT)
		_box(18, 52, 1, 4, BRASS)
	if not _key.text.is_empty():
		_plate(98, 45, 52, 19)
		_facet(108, 54, 3, GLINT)
		_facet(108, 54, 1, SHADE)
		_box(111, 54, 6, 1, GLINT)
		_box(115, 55, 2, 2, GLINT)
	if _boss_name.visible:
		_plate(202, 324, 236, 17)
		_vitals(212, 329, 217, _boss_max, _boss_hp)
		for x in [202, 438]:
			_facet(x, 332, 9, SHADE)
			_facet(x, 332, 7, GLINT)
			_facet(x, 332, 6, BRASS)
			_facet(x, 332, 4, Color("8c2038"))
			_facet(x, 331, 2, Color("ff8667"))
	if _end_card.visible:
		_plate(226, 153, 188, 54)
