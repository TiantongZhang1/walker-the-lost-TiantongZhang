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
##
## [b]Two of the four used to be drawn on the wrong side of a west-facing
## guard[/b] and neither was caught by a test. The cone's outline is now
## [method cone_arc_angles] and the strike box is [method strike_rect],
## because a geometry decision that lives inside `_draw` is a geometry
## decision nothing can assert — and this overlay is the thing the film
## points at while it claims what the tree decided.
##
## [b]A10 run 14b: every radius here is read from the INSTANCE.[/b] Four
## floors give their bosses four acquire radii, and an overlay drawing
## `Guard.SIGHT_PX` would have drawn floor one's 72 px ring around a
## bellringer who sees 128. The film points at this overlay while claiming
## what the tree decided, so a constant here is a false claim there.
##
## [b]A10 adds a third, [method sight_radius].[/b] Sight is a band now —
## acquire at `SIGHT_PX`, release at `SIGHT_RELEASE_PX` — so there is no
## one circle to draw, and a single 72 px ring would be wrong whenever the
## guard actually had the player.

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


## The angular span of the cone's outline, as [start, end] radians.
##
## [b]It is a function so that it can be asserted.[/b] The first version
## inlined `-PI/2, PI/2` into the `draw_arc` call and never looked at
## `facing`, so the FILLED half-disc mirrored and its OUTLINE did not: a
## west-facing guard drew a shaded cone to the west and a red arc to the
## east. It was found by looking at evidence card B12 at 4K -- the same way
## the strike box was found, and the same way nothing in a test suite found
## either. `test_guard_bt.gd` section G now asserts that the midpoint of this
## span points the way the guard faces.
static func cone_arc_angles(facing: int) -> Vector2:
	if facing < 0:
		return Vector2(PI / 2.0, 3.0 * PI / 2.0)
	return Vector2(-PI / 2.0, PI / 2.0)


## The radius the overlay draws solid, and it is the one the TREE is using.
##
## [b]A10 gave sight two thresholds and this is why that is a drawing
## problem.[/b] `guard.gd` acquires the player at `SIGHT_PX` and lets go at
## `SIGHT_RELEASE_PX`, so there is no single circle to draw: between the
## two the answer depends on what the guard already had. An overlay that
## kept drawing 72 px would be correct for half of the guard's life and
## confidently wrong for the other half — and this overlay is what the
## film points at while claiming what the tree decided.
##
## Extracted rather than inlined for the same reason [method strike_rect]
## and [method cone_arc_angles] were: at A9 two geometry decisions lived
## inside `_draw`, both drew on the wrong side of a west-facing guard, and
## nothing could assert either because nothing could reach them.
func sight_radius() -> float:
	return _guard.sight_limit_px()


func _draw_sight() -> void:
	var r := sight_radius()
	var facing := float(_guard.facing)
	# A half-disc on the side the guard faces. 9.0.1: the cone IS the rule.
	var points := PackedVector2Array()
	points.append(Vector2.ZERO)
	for i in range(13):
		var a := -PI / 2.0 + PI * float(i) / 12.0
		points.append(Vector2(cos(a) * _guard.sight_px * facing,
			sin(a) * _guard.sight_px))
	draw_colored_polygon(points, CONE)
	var lit: bool = _guard.bt_status.get(&"PlayerInSight", -1) == BTNode.Status.SUCCESS
	var span := cone_arc_angles(_guard.facing)
	# The filled half-disc is always the ACQUIRE radius -- that is the line
	# you have to cross to be noticed, and it does not move. The solid
	# outline is the live limit, so when the guard has you it visibly sits
	# 12 px further out and you can see the band you are inside.
	if not is_equal_approx(r, _guard.sight_px):
		draw_arc(Vector2.ZERO, _guard.sight_px, span.x, span.y, 24, DIM, 1.0)
	draw_arc(Vector2.ZERO, r, span.x, span.y, 24,
		WARN if lit else DIM, 1.0)


func _draw_lookahead() -> void:
	var facing := float(_guard.facing)
	var near := -Guard.TRAP_BEHIND_SLACK * facing
	var far := Guard.TRAP_LOOKAHEAD_PX * facing
	var x0: float = minf(near, far)
	var x1: float = maxf(near, far)
	var armed: bool = _guard.bt_status.get(&"ArmedTrapAhead", -1) == BTNode.Status.SUCCESS
	draw_rect(Rect2(x0, 2.0, x1 - x0, 12.0), WARN if armed else CALM, armed)


## The rectangle this node draws for the strike window, in the guard's local
## space, or a zero Rect2 when there is nothing to draw.
##
## [b]Also a function so that it can be asserted[/b], and it exists because
## of a mistake made WHILE FIXING the first one. This node used to mirror
## `attack.position` itself, because nothing else did. `guard.gd` now mirrors
## it in `_face()` -- so for one commit the overlay mirrored an already
## mirrored offset and drew the box on the wrong side again, inverted by the
## repair. Reading the Area2D's own position is the only version that cannot
## disagree with it.
func strike_rect() -> Rect2:
	var attack: Area2D = _guard.get_node_or_null(^"Attack")
	if attack == null or not attack.monitoring:
		return Rect2()
	var shape: CollisionShape2D = attack.get_node_or_null(^"CollisionShape2D")
	if shape == null or shape.shape == null:
		return Rect2()
	var size: Vector2 = (shape.shape as RectangleShape2D).size
	return Rect2(attack.position - size * 0.5, size)


func _draw_strike() -> void:
	var box := strike_rect()
	if box.size == Vector2.ZERO:
		return
	draw_rect(box, STRIKE, true)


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
