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

var _run: Run = null
var _player: Node = null


func _ready() -> void:
	_end_card.visible = false
	# **Blank, not greyed out, until the key exists.** The design document
	# asks for a UI that is "minimal and in-world" and refuses even a floor
	# number. A permanently visible empty key slot is a hint that the floor
	# has a key, delivered before the player has met the thing carrying it.
	_key.text = ""
	_key.add_theme_color_override("font_color", KEY_INK)
	# Blank until the first coin, for the key's reason: a visible "0" is a
	# promise that gold matters, made before the player has seen any.
	_gold.text = ""
	_gold.add_theme_color_override("font_color", GOLD_INK)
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
	_health.text = "HP %d/%d" % [current, maximum]
	_health.add_theme_color_override("font_color",
		LOST_INK if current <= 1 else INK)


## [b]The icon is the weapon's own, not a lookup table here.[/b] A second
## list of weapons in the HUD is `WeaponRack`'s own warning -- "two copies
## of this list is how a weapon gets saved that the game cannot load" --
## arriving in a presentation node, where it would go stale silently.
func _on_weapon_changed(weapon: Weapon) -> void:
	_weapon.texture = weapon.icon if weapon != null else null
	_weapon.visible = _weapon.texture != null


func _on_tick(elapsed_s: float) -> void:
	_timer.text = "%5.2f" % elapsed_s


func _on_state_changed(to: Run.State) -> void:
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
	_key.text = "KEY"


func _on_gold_changed(total: int) -> void:
	_gold.text = "" if total <= 0 else "GOLD %d" % total


func _show(text: String, colour: Color) -> void:
	_end_card.text = text
	_end_card.add_theme_color_override("font_color", colour)
	_end_card.visible = true
