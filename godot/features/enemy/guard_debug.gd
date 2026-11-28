extends Node2D

## The debug visualization Assignment 9 requires, toggled by an input action.
##
## [b]It reads and writes nothing.[/b] Everything it draws comes out of the
## guard's `bt_trace`, `bt_status` and its own constants — the same
## presentation/state rule as `trap_warning_driver.gd` and `player_anim.gd`.
## If this node were deleted the guard would behave identically, and
## `test_guard_bt.gd` runs with it absent.
##
## What it shows, and why each one:
##
##   * [b]the leaf that decided[/b] — the last entry in the trace that is not
##     a composite, with its status. This is the answer to "why is it doing
##     that", and it is the thing a counter cannot tell you: A7 learned that
##     a number reaching the right value while nothing visible happens is
##     not evidence;
##   * [b]the sight radius and the cone[/b], drawn only on the side the guard
##     faces, because revision 9.0.1 made sight a facing cone and a circle
##     would misreport it;
##   * [b]the trap lookahead box[/b], in the colour of the trap state that
##     branch is reacting to;
##   * [b]the strike window[/b], filled while `Attack.monitoring` is true —
##     0.100 s, six frames at 60, so it is a flicker. That is the point.

const TOGGLE_ACTION := &"toggle_ai_debug"

const INK := Color(0.96, 0.95, 0.90)
const DIM := Color(0.96, 0.95, 0.90, 0.35)
const CONE := Color(0.84, 0.69, 0.38, 0.22)
const CALM := Color(0.42, 0.62, 0.45, 0.55)
const WARN := Color(0.84, 0.24, 0.18, 0.75)
const STRIKE := Color(0.96, 0.78, 0.30, 0.85)

static var shown := false

var _guard: Guard
var _font: Font


func _ready() -> void:
	_guard = get_parent() as Guard
	_font = ThemeDB.fallback_font
	visible = shown
	# Above the sprite, below nothing: the room has no other overlay.
	z_index = 100


func _unhandled_input(event: InputEvent) -> void:
	if not InputMap.has_action(TOGGLE_ACTION):
		return
	if event.is_action_pressed(TOGGLE_ACTION):
		# static, so every guard in the room flips together. Eight guards
		# with eight independent overlays is a toggle nobody can use.
		shown = not shown
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if visible != shown:
		visible = shown
	if visible:
		queue_redraw()


func _draw() -> void:
	if _guard == null:
		return
	_draw_sight()
	_draw_lookahead()
	_draw_strike()
	_draw_label()


func _draw_sight() -> void:
	var r := Guard.SIGHT_PX
	var facing := float(_guard.facing)
	# A half-disc on the side the guard faces. 9.0.1: the cone IS the rule.
	var points := PackedVector2Array()
	points.append(Vector2.ZERO)
	for i in range(13):
		var a := -PI / 2.0 + PI * float(i) / 12.0
		points.append(Vector2(cos(a) * r * facing, sin(a) * r))
	draw_colored_polygon(points, CONE)
	var lit: bool = _guard.bt_status.get(&"PlayerInSight", -1) == BTNode.Status.SUCCESS
	draw_arc(Vector2.ZERO, r, -PI / 2.0, PI / 2.0, 24,
		WARN if lit else DIM, 1.0)


func _draw_lookahead() -> void:
	var facing := float(_guard.facing)
	var near := -Guard.TRAP_BEHIND_SLACK * facing
	var far := Guard.TRAP_LOOKAHEAD_PX * facing
	var x0: float = minf(near, far)
	var x1: float = maxf(near, far)
	var armed: bool = _guard.bt_status.get(&"ArmedTrapAhead", -1) == BTNode.Status.SUCCESS
	draw_rect(Rect2(x0, 2.0, x1 - x0, 12.0), WARN if armed else CALM, armed)


func _draw_strike() -> void:
	var attack: Area2D = _guard.get_node_or_null(^"Attack")
	if attack == null or not attack.monitoring:
		return
	var shape: CollisionShape2D = attack.get_node_or_null(^"CollisionShape2D")
	if shape == null or shape.shape == null:
		return
	var size: Vector2 = (shape.shape as RectangleShape2D).size
	var at: Vector2 = attack.position * Vector2(signf(float(_guard.facing)), 1.0)
	draw_rect(Rect2(at - size * 0.5, size), STRIKE, true)


func _draw_label() -> void:
	# The last non-composite in the trace is the leaf that decided. The
	# composites above it only routed.
	var leaf := &""
	for i in range(_guard.bt_trace.size() - 1, -1, -1):
		var name_i := StringName(_guard.bt_trace[i])
		if name_i in [&"root", &"survive", &"fight", &"engage", &"in range"]:
			continue
		leaf = name_i
		break
	if leaf == &"":
		return
	var status: int = _guard.bt_status.get(leaf, -1)
	var words := ["SUCCESS", "FAILURE", "RUNNING"]
	var text := "%s  %s" % [leaf, words[status] if status >= 0 else "?"]
	draw_string(_font, Vector2(-30, -24), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 8, INK)
	draw_string(_font, Vector2(-30, -16), "hp %d  tick %d"
		% [_guard.health, _guard.decisions],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 7, DIM)
