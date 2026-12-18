class_name Ascension
extends Node

## The ending. Four of four are home, the goddess spends what is left of
## her, and everybody in the hall except her goes up.
##
## [b]Why the ending is in the HALL and not on the floor.[/b] §3's flow
## chart has one arrow out of a purification and it goes home -- the same
## arrow `CHANGE-BRIEF.md` §9.0.10 followed when it moved the cleared card
## from `TRY AGAIN` to `TO THE SHRINE`. The player beats floor four's
## bishop, carries the key to the door, and comes back to a room with four
## people in it. That room is the last room, and the thing that happens in
## it is the thing the whole game has been counting towards: §2, [decided],
## "the invisible progress bar is how many people are standing in the room
## you come home to." A victory screen on the floor would have been the
## game congratulating itself somewhere the four of them are not standing.
##
## [b]The goddess stays, and that is a decision rather than an oversight.[/b]
## Her own introduction has said it since run 13, in the empty hall, before
## any of this existed: [i]"I cannot follow you. All I can do is catch you
## when you die, and put you back on your feet in this room."[/i] §7.5 is
## [decided] that her protection is the in-fiction reason the player
## respawns, so the one character who cannot leave is the one holding the
## door open. `shrine.gd` picks the risers by `speaker_id`, so this is one
## id in one place and not a node name somebody can rename out from under
## it. **[proposal], like every other word the three residents say.**
##
## [b]Every curve is a static function, and that is this project's own
## rule.[/b] `CLAUDE.md`: a dummy renderer draws nothing, so geometry that
## lives inside `_draw` -- or inside a `Tween` -- is geometry no headless
## check can read. `pip_rect`, `row_rect`, `sight_radius`, `lip_gaps`,
## `arch_rect` and `arena_palette` are the six that came before these four.
## `test_ending.gd` section A reads them with no scene in the tree at all.
##
## [b]It writes to the risers and to nothing else.[/b] It never touches the
## save, the roster, the dialogue or the scene: `finished` is a signal and
## `shrine.gd` owns what leaving means, the same way `run.gd` owns what
## clearing a floor means rather than the guard that was hit last.

signal finished

enum Phase { IDLE, RISING, WHITE, DONE }

## How long the light takes to carry them off the floor.
const RISE_SECONDS := 2.4
## How long the white holds afterwards, with the card on it.
const WHITE_SECONDS := 2.6
## How far a riser travels in that time. The hall's people stand at y 246
## and the back wall's top edge is y 86, so this takes them most of the way
## up the room; they are transparent long before they would reach it.
const RISE_PX := 150.0
## Fraction of the climb they are still solid for. **They leave the floor
## before they start to fade** -- a figure that dissolves on the spot has
## died, and a figure that lifts first and then thins out has gone
## somewhere. It is the one number in this file that is about reading and
## not about arithmetic.
const FADE_FROM := 0.35
## Fraction of the climb before the white starts to come up, so that the
## player watches people rise rather than watching a screen wipe.
const VEIL_FROM := 0.45
## How long the card takes to arrive once the white is full.
const CARD_SECONDS := 0.8

const TOTAL_SECONDS := RISE_SECONDS + WHITE_SECONDS

## Which node of the hall covers the screen, and which holds the card.
## NodePaths rather than a walk, because unlike `Run` and `Progress` these
## two are furniture: there is no type to find them by.
@export var veil_path: NodePath
@export var card_path: NodePath

## Read by tests. Written only by this file.
var phase: Phase = Phase.IDLE
var elapsed := 0.0

var _risers: Array[Node2D] = []
var _starts: Array[Vector2] = []
var _veil: ColorRect = null
var _card: CanvasItem = null


func _ready() -> void:
	_veil = get_node_or_null(veil_path) as ColorRect
	_card = get_node_or_null(card_path) as CanvasItem
	set_physics_process(false)
	_paint(0.0)


## -------------------------------------------------------- the four curves
## All four take seconds and answer a number. No node, no state, no clock:
## a test reads them with nothing in the tree, and a mutation to one of
## them fails a check that never built a hall.

## How far above its own starting place a riser is, at [param t].
##
## It is `u * u` and not `u`, because light that takes hold of somebody
## does not start them at full speed. The first half-second lifts them
## about a hand's width; the last half-second is most of the room.
static func rise_offset(t: float) -> float:
	var u := clampf(t / RISE_SECONDS, 0.0, 1.0)
	return -RISE_PX * u * u


## How solid a riser is, at [param t]. One until [constant FADE_FROM] of
## the climb is behind them, then straight down to nothing.
static func figure_alpha(t: float) -> float:
	var u := clampf(t / RISE_SECONDS, 0.0, 1.0)
	return 1.0 - clampf((u - FADE_FROM) / (1.0 - FADE_FROM), 0.0, 1.0)


## How much of the screen the light has taken, at [param t]. Zero until
## [constant VEIL_FROM], full exactly when the climb ends -- so the frame
## the last riser disappears is the frame the room does.
static func veil_alpha(t: float) -> float:
	var u := clampf(t / RISE_SECONDS, 0.0, 1.0)
	return clampf((u - VEIL_FROM) / (1.0 - VEIL_FROM), 0.0, 1.0)


## How readable the end card is, at [param t]. Nothing at all until the
## white is full: a title fading up through a room that is still visible is
## a title over a game that has not finished.
static func card_alpha(t: float) -> float:
	if t <= RISE_SECONDS:
		return 0.0
	return clampf((t - RISE_SECONDS) / CARD_SECONDS, 0.0, 1.0)


## Which phase [param t] is in. The boundaries are here rather than inside
## `_physics_process` for the same reason the curves are.
static func phase_at(t: float) -> Phase:
	if t < RISE_SECONDS:
		return Phase.RISING
	if t < TOTAL_SECONDS:
		return Phase.WHITE
	return Phase.DONE


## -------------------------------------------------------------- the beat

## Everybody in [param risers] goes up. Called once by `shrine.gd`; a
## second call while it is running is ignored, the way `Run._finish` and
## `DialogueBox.open` ignore theirs.
##
## [b]A riser stops simulating.[/b] The player is a `CharacterBody2D` with
## gravity in its own `_physics_process`, so a file that only wrote
## `position` would be fighting 900 px/s/s for the whole climb and losing.
## `PROCESS_MODE_DISABLED` leaves the node visible and takes its callbacks
## away, which also quietly silences the four `Talker` areas riding on the
## reserved places -- nobody can be interviewed on the way out.
func begin(risers: Array[Node2D]) -> void:
	if phase != Phase.IDLE:
		return
	_risers = risers.duplicate()
	_starts.clear()
	for who in _risers:
		_starts.append(who.position)
		who.process_mode = Node.PROCESS_MODE_DISABLED
	elapsed = 0.0
	phase = Phase.RISING
	set_physics_process(true)
	_paint(0.0)


## True while the hall belongs to this file and not to the player.
func is_running() -> bool:
	return phase == Phase.RISING or phase == Phase.WHITE


## Who is going up, as handed over. Public so a test can ask without
## reaching into the hall's own node names.
func risers() -> Array[Node2D]:
	return _risers.duplicate()


func _physics_process(delta: float) -> void:
	elapsed += delta
	_paint(elapsed)
	var now := phase_at(elapsed)
	if now == phase:
		return
	phase = now
	if phase != Phase.DONE:
		return
	set_physics_process(false)
	finished.emit()


## One writer per property, every frame, from the curves above. Nothing
## else in this project writes `position` or `modulate` on these nodes
## while this is running, because [method begin] has switched them off.
func _paint(t: float) -> void:
	var lift := rise_offset(t)
	var fade := figure_alpha(t)
	for i in _risers.size():
		var who := _risers[i]
		who.position = _starts[i] + Vector2(0.0, lift)
		who.modulate.a = fade
	if _veil != null:
		_veil.color.a = veil_alpha(t)
	if _card != null:
		_card.modulate.a = card_alpha(t)
