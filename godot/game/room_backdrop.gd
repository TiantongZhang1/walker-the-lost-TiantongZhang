extends Node2D
## The dungeon the room is actually in: masonry wall, blind arches, wall
## torches and a torchlit floor lip.
##
## **Ported from walker-ninja-TiantongZhang**, `game/session.gd::_draw()`,
## `_draw_alcove()` and `_draw_torch()` — the author's own original Godot
## vector drawing, not recovered or generated art, recorded as such in that
## repository's `SOURCES.md` section 2. Nothing of walker-ninja was modified
## to bring it here; the geometry below was re-derived for this room.
##
## **Why this exists at all.** Until it did, this room was two flat colours:
## a `#17141B` sky over a `#16242B` floor, a largest-channel difference of
## 16. Assignment 5's Gate V counted the floor as *not content* for exactly
## that reason, and Assignment 6 asks for each particle effect to be judged
## "over your actual level art at its darkest and lightest". There was no
## darkest and lightest. Now there is:
##
##     lightest   torch core `#ffe08a` and the lit floor lip `#c89a5a`
##     darkest    alcove recess `#241e2c` over wall `#1b1620`
##
## **It draws nothing below the floor line.** The floor is a Sprite2D tiling
## `floor_tile.png` over y 200..360, and `CHANGE-BRIEF.md` section 6 fixed
## that tile at `#16242B` *before* the trap sprite was drawn, so the A5 pixel
## predictions are stated against it. Repainting it would invalidate eight
## measured values. Everything here is above y = 200.
##
## **Nothing moves.** walker-ninja learned this the hard way and left the
## note: a flickering torch makes two renders of the same frame differ, and
## the capture pipeline diffs frames pixel-exactly. Assignment 6's frame
## strips have the same requirement, so the torches are static.

## The floor's top edge: Floor sits at y 280 with a 640 x 160 shape.
const GROUND_Y := 200.0
const ROOM_W := 1920.0

## Masonry. The wall is deliberately the quietest surface on screen; the
## contrast is spent on the torches and the floor lip, which is where the
## player's attention belongs.
const WALL := Color("1b1620")
const MORTAR := Color("2b2430")
const ALCOVE_EDGE := Color("352c40")
const ALCOVE_RECESS := Color("241e2c")

## Torch. 16 nested discs rather than 4: at four, walker-ninja's rendered
## frames showed the rings as visible banding, which a screenshot caught and
## the code did not.
const TORCH_BRACKET := Color("3a2f26")
const TORCH_FLAME := Color("ff9a3c")
const TORCH_CORE := Color("ffe08a")
const LIT_LIP := Color("c89a5a")

## Placed against the traps at x 208, 320 and 432, not independently of them.
## The middle torch stands over SpikeTrap2 so that one trap sits in the
## brightest stretch of the room and the outer two sit in dim stretches —
## which is what makes "judge it at its darkest and lightest" a real check
## rather than a sentence.
## Three screens of room now, so the torches march the whole length.
## 64 px from each wall and every 256 px between, which is the spacing
## the first room had and the only number here that was ever chosen by
## eye rather than derived.
const TORCH_X: Array[float] = [64.0, 320.0, 576.0, 832.0, 1088.0,
	1344.0, 1600.0, 1856.0]
const TORCH_Y := 140.0
const TORCH_POOL_R := 60.0

## -------------------------------------------------------------- A10 run 14
##
## **Every constant above is now also a default.** The four floors are one
## scene and four `FloorSpec` resources, so the wall this node draws has to
## be able to be another floor's wall -- and floor one's has eight A5 and A6
## pixel predictions stated against it, so the way to add three more is to
## leave floor one's numbers exactly where they are and let a resource write
## over them.
##
## `floor_build.gd` assigns these before the first `_draw`. Nothing assigns
## them in a test that does not ask to, so a bare `main.tscn` is still floor
## one to the pixel.
##
## **The light direction is the rule that holds the four floors together**
## -- §8, [proposal]: "01 cold from above -> 02 orange from below -> 03
## coloured and raking -> 04 gold from the front ... so the player always
## knows how deep they are without reading the UI". The UI half is
## [decided]: there is no floor number on screen. This file is therefore
## the only thing in the game that says how deep the player is, which is
## why it gets four draw paths and not a tint.

var wall := WALL
var mortar := MORTAR
var alcove_edge := ALCOVE_EDGE
var alcove_recess := ALCOVE_RECESS
var accent := TORCH_FLAME
var accent_core := TORCH_CORE
var lit_lip := LIT_LIP
var light_from: FloorSpec.Light = FloorSpec.Light.ABOVE
var torch_x: Array[float] = TORCH_X.duplicate()
var alcove_x: Array[float] = ALCOVE_X.duplicate()
## Floor four's own line: the lip does NOT break where a trap stands,
## because that floor's defining hazard is that it looks safe.
var lip_breaks_at_traps := true
## A10 run 15: where the boss room starts. Zero is "this floor is one
## room", which floors two to four still are -- the absence is data, the
## same way an empty `torch_x` is.
var boss_room_from := 0.0
## A10 run 16: what the arena is dressed as. See `FloorSpec.arena_style`
## -- the arena's SHAPE is the same on every floor and its material is
## not, which is the division `light_from` already makes for the room.
var arena_style := STYLE_WEEDS

## Clear of both the torches and the traps. The first placement put these at
## 112 and 528, inside the outer torches' 60 px pools, and the rendered frame
## showed each arch washed out by the light it was supposed to sit beside.
const ALCOVE_X: Array[float] = [160.0, 480.0]
const ALCOVE_HALF := 28.0
const ALCOVE_APEX_Y := 104.0


# ------------------------------------------------------- the boss room
#
# **§8 is [decided] that the UI says nothing -- "the light tells you".**
# So the arena cannot announce itself with a label or a floor number, and
# the only thing left is for it to LOOK like somewhere else. An arch you
# walk through, and then a room the dungeon has stopped maintaining:
# grass through the floor lip, moss up the wall, vines down from the dark.
#
# All of it is drawn from a seeded generator so the room is the same room
# every time it is built -- a boss arena that rearranges its weeds between
# two attempts at the same fight would be the backdrop admitting it is
# decoration.
const OVERGROWTH_SEED := 20261215
## Where the arch's inner edge is, against `boss_room_from`.
const ARCH_HALF := 18.0
const ARCH_APEX_Y := 92.0
## Grass along the lip, one tuft roughly every this many pixels.
const TUFT_STRIDE := 26.0
const TUFT_H_MIN := 5.0
const TUFT_H_MAX := 13.0
## Vines from the ceiling, in the dark above the torch line.
const VINE_STRIDE := 74.0
const VINE_MIN := 18.0
const VINE_MAX := 58.0

## The two ways an arena can be overgrown. **An enum and not a bool**,
## because the third floor to get an arena will want a third answer and a
## bool would have to be rewritten to give it one.
const STYLE_WEEDS := 0
const STYLE_MACHINERY := 1
const STYLE_BONES := 2
const STYLE_CANDLES := 3

const MOSS := Color("2f5c37")
const MOSS_DEEP := Color("1d3a24")
const GRASS_TIP := Color("6f9c52")
const ARCH_STONE := Color("3b3243")

## Floor two: the same room, stopped. Soot where the moss is, a steel
## gantry where the stone arch is, dead cable where the vines are and
## snapped conduit where the grass is. The spark colour is floor two's own
## `accent` (1, 0.478, 0.118) so the one live thing in the arena is lit by
## the same fire the rest of the floor is.
const SOOT := Color("3c2a21")
const SOOT_DEEP := Color("231711")
const SPARK := Color("ff7a1e")
const GANTRY := Color("3f444e")

## Floor three: the same room, kept. Bone dust where the moss is, pale
## chancel stone where the arch is, hanging censer chains where the vines
## are, and finger bones pushing up through the lip. The highlight is
## floor three's own `accent` (0.608, 0.416, 0.816), so the light in the
## arena is the witchlight the rest of the church is lit by.
const ASH := Color("3a3442")
const ASH_DEEP := Color("241f2c")
const BONE_TIP := Color("b9b2a0")
const CHANCEL := Color("5b5168")

## Floor four: the same room, still in use. Spilled wax where the moss
## is, pale nave stone where the arch is, hanging prayer banners where
## the vines are, and guttered candle stubs standing in the lip. The
## highlight is floor four's own `accent_core` (1, 0.914, 0.678), which
## is the gold wash the whole temple is lit by -- so the arena's one
## bright colour is the room's own and not a fifth palette.
const WAX := Color("5a4a33")
const WAX_DEEP := Color("332a1d")
const CANDLE_TIP := Color("ffe9ad")
const NAVE := Color("6e6450")


func _draw() -> void:
	# The wall, generously oversized so a camera nudge cannot reveal an edge.
	draw_rect(Rect2(-64.0, -64.0, ROOM_W + 128.0, GROUND_Y + 64.0), wall)

	# Staggered mortar courses, so the wall reads as masonry rather than as
	# graph paper. Every other course offsets its vertical joints by half a
	# block.
	var course := 0
	for y in range(40, int(GROUND_Y) + 1, 32):
		draw_line(Vector2(0.0, y), Vector2(ROOM_W, y), mortar, 1.0)
		var off: int = 0 if course % 2 == 0 else 32
		for x in range(off, int(ROOM_W) + 1, 64):
			draw_line(Vector2(x, y), Vector2(x, minf(float(y) + 32.0, GROUND_Y)),
				mortar, 1.0)
		course += 1

	# Floor three's raking light goes BEHIND the arches: a shaft is coming
	# through a hole in the wall, so the wall's own cuts are in front of it.
	if light_from == FloorSpec.Light.RAKING:
		_draw_raking()
	elif light_from == FloorSpec.Light.FRONT:
		_draw_front_wash()

	for cx in alcove_x:
		_draw_alcove(cx)
	for cx in torch_x:
		_draw_torch(cx, TORCH_Y)

	if light_from == FloorSpec.Light.BELOW:
		_draw_from_below()

	_draw_lit_lip()

	# Last, so the weeds sit on top of the lip and the arch in front of
	# the wall. Nothing happens on a floor that is one room.
	_draw_arena_dressing()


## The torchlit lip of the floor, warm against the cold stone, in the four
## pixels ABOVE y = 200 so the floor tile itself is untouched.
##
## **It breaks where a trap stands, and that is the point.** The first
## version ran the lip unbroken across the room and the rendered frame
## showed each trap silhouetted against a bright warm band —
## `CHANGE-BRIEF.md` section 6 put the armed trap at 1.12:1 against the
## floor *deliberately*, because a trap visible from across the room is not
## a trap, and an unbroken lip threw that away. Each trap now stands in a
## gap the torchlight does not reach.
##
## The gaps are read from the Traps node at draw time rather than typed
## here, so moving a trap in the scene moves its gap with it.
##
## Floor four has no gaps at all: `lip_breaks_at_traps` is false there, and
## a lip that does not break is how §7.4's "looks safe, and is not" is
## built rather than written down.


## Where the lip breaks. **The fourth geometry decision lifted out of a
## `_draw` in this project**, after `pip_rect`, `row_rect` and
## `sight_radius`. A dummy renderer draws nothing, so a gap computed only
## inside `_draw` is a gap no suite can see -- and *the lip ignoring
## `lip_breaks_at_traps`* was a mutation that survived until this function
## existed.
## The arch itself: the block of wall the opening is cut out of.
##
## **The fifth geometry decision lifted out of a `_draw` in this project**,
## after `pip_rect`, `row_rect`, `sight_radius` and `lip_gaps`. The rule
## §9.0.14 wrote down applies unchanged: a dummy renderer draws nothing, so
## a shape computed only inside `_draw` is a shape no suite can see.
## What the arena is painted in: deep, mid, tip, stone.
##
## [b]The sixth decision lifted out of a `_draw` in this project[/b],
## after `pip_rect`, `row_rect`, `sight_radius`, `lip_gaps` and
## `arch_rect` -- and the first one that is a COLOUR rather than a shape.
## The reason is the same and §9.0.14 wrote it down: a dummy renderer
## draws nothing, so a decision made only inside `_draw` is a decision no
## suite can see. `arena_style` would otherwise be a field a resource
## names, a builder copies, a test reads back -- and a `_draw` that
## quietly ignores, which is precisely the shape of
## `lip_breaks_at_traps` before `lip_gaps()` existed.
func arena_palette() -> PackedColorArray:
	match arena_style:
		STYLE_MACHINERY:
			return PackedColorArray([SOOT_DEEP, SOOT, SPARK, GANTRY])
		STYLE_BONES:
			return PackedColorArray([ASH_DEEP, ASH, BONE_TIP, CHANCEL])
		STYLE_CANDLES:
			return PackedColorArray([WAX_DEEP, WAX, CANDLE_TIP, NAVE])
	return PackedColorArray([MOSS_DEEP, MOSS, GRASS_TIP, ARCH_STONE])


func arch_rect() -> Rect2:
	if boss_room_from <= 0.0:
		return Rect2()
	return Rect2(boss_room_from - ARCH_HALF, ARCH_APEX_Y,
		ARCH_HALF * 2.0, GROUND_Y - ARCH_APEX_Y)


## Where something pushes up through the floor lip -- grass on floor one,
## snapped conduit on floor two. One `Vector2` per tuft: the x it stands
## at, and how tall it is.
##
## **East of the arch only.** The approach is a dungeon somebody still
## walks; the arena is one nobody has been into for a long time, and the
## line between them is a line a player can see without being told.
##
## [b]It was `weed_tufts()` for one run.[/b] The name was right while
## floor one was the only arena and wrong the moment floor two got one,
## because the thing this function knows is WHERE the clutter is and not
## what the clutter is made of. `arena_style` is what knows that.
func arena_tufts() -> Array[Vector2]:
	var out: Array[Vector2] = []
	if boss_room_from <= 0.0:
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = OVERGROWTH_SEED + 7919
	var x := boss_room_from + ARCH_HALF
	while x < ROOM_W:
		var jitter := rng.randf_range(-6.0, 6.0)
		var at := clampf(x + jitter, boss_room_from, ROOM_W)
		out.append(Vector2(at, rng.randf_range(TUFT_H_MIN, TUFT_H_MAX)))
		x += TUFT_STRIDE
	return out


## Where something hangs down from the ceiling -- a vine on floor one, a
## dead cable on floor two. The x it is anchored at, and how far it
## reaches. Renamed from `vine_drops()` for [method arena_tufts]'s reason.
func arena_drops() -> Array[Vector2]:
	var out: Array[Vector2] = []
	if boss_room_from <= 0.0:
		return out
	var rng := RandomNumberGenerator.new()
	# A second stream, offset, so the vines do not line up with the tufts
	# -- one generator read twice would correlate them and the room would
	# read as a repeating tile.
	rng.seed = OVERGROWTH_SEED
	var x := boss_room_from + ARCH_HALF + VINE_STRIDE * 0.5
	while x < ROOM_W:
		var at := clampf(x + rng.randf_range(-10.0, 10.0),
			boss_room_from, ROOM_W)
		out.append(Vector2(at, rng.randf_range(VINE_MIN, VINE_MAX)))
		x += VINE_STRIDE
	return out


func lip_gaps() -> Array[float]:
	var gaps: Array[float] = []
	if not lip_breaks_at_traps:
		return gaps
	var traps := get_node_or_null(^"../Traps")
	if traps != null:
		for t in traps.get_children():
			if t is Node2D:
				var at := (t as Node2D).position.x
				# A floor with fewer traps than the scene carries parks the
				# spares off the west edge rather than freeing them
				# (`FloorBuild._build_traps`). A trap that is not in the
				# room breaks no light. `_draw` clamped these away and so
				# never noticed them; this function is read directly and
				# would have reported three gaps on a floor that has two.
				if at >= 0.0 and at <= ROOM_W:
					gaps.append(at)
	gaps.sort()
	return gaps


func _draw_lit_lip() -> void:
	const GAP_HALF := 14.0
	var gaps := lip_gaps()
	var x := 0.0
	for cx in gaps:
		var from := maxf(x, 0.0)
		var to := clampf(cx - GAP_HALF, 0.0, ROOM_W)
		if to > from:
			draw_rect(Rect2(from, GROUND_Y - 4.0, to - from, 4.0), lit_lip)
		x = maxf(x, cx + GAP_HALF)
	if x < ROOM_W:
		draw_rect(Rect2(x, GROUND_Y - 4.0, ROOM_W - x, 4.0), lit_lip)


## A blind arch cut into the wall. Drawn twice: once two pixels larger in a
## lighter stone, then the recess on top. The two pixels that survive are the
## arch's own masonry edge, which is what makes it read as cut into the wall
## rather than as a dark blob painted on it.
func _draw_alcove(cx: float) -> void:
	for pass_i in range(2):
		var grow: float = 2.0 if pass_i == 0 else 0.0
		var half := ALCOVE_HALF + grow
		var springing := ALCOVE_APEX_Y + half
		var pts := PackedVector2Array()
		pts.append(Vector2(cx - half, GROUND_Y))
		var steps := 14
		for i in range(steps + 1):
			var a: float = PI - PI * float(i) / float(steps)
			pts.append(Vector2(cx + cos(a) * half, springing - sin(a) * half))
		pts.append(Vector2(cx + half, GROUND_Y))
		draw_colored_polygon(pts, alcove_edge if pass_i == 0 else alcove_recess)


## A wall torch: a pool of nested translucent discs, then the bracket and the
## flame. Static on purpose — see the note at the top of this file.
func _draw_torch(cx: float, cy: float) -> void:
	var pool := Color(accent.r, accent.g, accent.b, 0.018)
	for i in range(16):
		draw_circle(Vector2(cx, cy), TORCH_POOL_R - float(i) * 3.6, pool)
	draw_rect(Rect2(cx - 1.0, cy, 2.0, 10.0), TORCH_BRACKET)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 3.0, cy + 1.0), Vector2(cx, cy - 7.0), Vector2(cx + 3.0, cy + 1.0)]),
		accent)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 1.5, cy), Vector2(cx, cy - 4.0), Vector2(cx + 1.5, cy)]),
		accent_core)


## ------------------------------------------------------------- floor two
## Orange, from below. §7.4: "Black basalt lit orange from beneath." There
## is no torch on this floor and no bracket to hang one on -- the light is
## under the player's feet, which is also where the hazard is.
##
## Sixteen bands rather than a gradient, for the reason the torch has
## sixteen discs: walker-ninja's rendered frames showed four as banding.
func _draw_from_below() -> void:
	for i in range(16):
		var h := 8.0 + float(i) * 7.0
		draw_rect(Rect2(0.0, GROUND_Y - h, ROOM_W, h),
			Color(accent.r, accent.g, accent.b, 0.014))
	# Seams in the basalt, where the heat gets out. Every 192 px, which is
	# a tenth of the room and falls on no trap and no ledge by arithmetic
	# rather than by luck: the traps are at 208, 880 and 1420.
	for x in range(96, int(ROOM_W), 192):
		var fx := float(x)
		draw_rect(Rect2(fx - 1.0, GROUND_Y - 34.0, 2.0, 34.0),
			Color(accent.r, accent.g, accent.b, 0.30))
		draw_rect(Rect2(fx - 0.5, GROUND_Y - 14.0, 1.0, 14.0), accent_core)


## ----------------------------------------------------------- floor three
## Coloured, raking in. §7.4: "Half-collapsed naves, broken stained glass."
## Four shafts falling the same way, which is what makes a sightline on
## this floor either a gift or a lie: the light tells you where you can be
## seen from.
func _draw_raking() -> void:
	const SHAFT_TOP_W := 26.0
	const SHAFT_FOOT := 150.0
	for x in range(40, int(ROOM_W), 300):
		var top := float(x)
		var foot := top + SHAFT_FOOT
		for i in range(10):
			var t := float(i) / 10.0
			var w := SHAFT_TOP_W * (1.0 - t * 0.35)
			draw_colored_polygon(PackedVector2Array([
				Vector2(top - w * 0.5, -64.0),
				Vector2(top + w * 0.5, -64.0),
				Vector2(foot + w * 0.5, GROUND_Y),
				Vector2(foot - w * 0.5, GROUND_Y)]),
				Color(accent.r, accent.g, accent.b, 0.022))
		draw_rect(Rect2(foot - 10.0, GROUND_Y - 3.0, 20.0, 3.0), accent_core)


## ------------------------------------------------------------ floor four
## Gold, from the front. §7.4: "Clean pillars and gold light... Looks safe,
## and is not." There is no source in the frame -- the whole wall is simply
## lit, evenly, which after three floors of reading a room by its shadows
## is the most disorienting thing this game can do to a player.
##
## The pillars are the only geometry on any floor that is decoration and
## nothing else. They are drawn here rather than placed in the scene for
## exactly that reason: nothing stands on them and nothing collides.
func _draw_front_wash() -> void:
	draw_rect(Rect2(-64.0, -64.0, ROOM_W + 128.0, GROUND_Y + 64.0),
		Color(accent.r, accent.g, accent.b, 0.05))
	for x in range(80, int(ROOM_W), 160):
		var fx := float(x)
		draw_rect(Rect2(fx - 13.0, 24.0, 26.0, GROUND_Y - 24.0),
			Color(accent.r, accent.g, accent.b, 0.08))
		draw_rect(Rect2(fx - 13.0, 24.0, 3.0, GROUND_Y - 24.0),
			Color(accent_core.r, accent_core.g, accent_core.b, 0.16))
		draw_rect(Rect2(fx - 16.0, 20.0, 32.0, 5.0),
			Color(accent_core.r, accent_core.g, accent_core.b, 0.12))


## The arena: an arch to walk through, and a room nobody has swept.
##
## Drawn last, so the clutter sits on top of the lit lip and the arch in
## front of the masonry. Costs nothing on a floor whose `boss_room_from`
## is zero, which is the two floors that still have no arena.
##
## [b]One shape, two materials.[/b] The bands, the arch, the hanging
## things and the standing things are the same four statements on every
## floor; `arena_style` picks what they are made of and what the small
## strokes at the end of each are. A second copy of this function with
## different colours in it would be two places to fix the day the arch
## moves.
func _draw_arena_dressing() -> void:
	if boss_room_from <= 0.0:
		return

	var machine := arena_style == STYLE_MACHINERY
	var bones := arena_style == STYLE_BONES
	var candles := arena_style == STYLE_CANDLES
	var paint := arena_palette()
	var deep := paint[0]
	var mid := paint[1]
	var tip := paint[2]
	var stone := paint[3]

	# Moss creeping up the far wall, heaviest at the floor. Six bands
	# rather than a gradient, because everything else in this room is
	# drawn in bands and a smooth one would be the only soft edge.
	for i in 6:
		var t := float(i) / 6.0
		var h := 10.0 + t * 26.0
		var tint := deep.lerp(mid, 1.0 - t)
		tint.a = 0.30 - t * 0.04
		draw_rect(Rect2(boss_room_from, GROUND_Y - h,
			ROOM_W - boss_room_from, h), tint)

	# The arch: two jambs and a lintel, cut out of the wall colour so the
	# opening reads as a hole rather than as a doorframe stuck on.
	var arch := arch_rect()
	draw_rect(Rect2(arch.position.x - 7.0, arch.position.y,
		7.0, arch.size.y), stone)
	draw_rect(Rect2(arch.end.x, arch.position.y, 7.0, arch.size.y), stone)
	draw_rect(Rect2(arch.position.x - 7.0, arch.position.y - 7.0,
		arch.size.x + 14.0, 7.0), stone)
	# The detail that says the arch is OLD rather than that the arch is
	# new and the room behind it is not: moss on the lintel of a stone
	# one, and a chewed warning stripe on the lintel of a steel one.
	if machine:
		var stripe_x := arch.position.x - 7.0
		var stripe_w := arch.size.x + 14.0
		var band := 5.0
		var i := 0
		while stripe_x < arch.end.x + 7.0:
			var w := minf(band, arch.end.x + 7.0 - stripe_x)
			draw_rect(Rect2(stripe_x, arch.position.y - 7.0, w, 3.0),
				tip if i % 2 == 0 else deep)
			stripe_x += band
			i += 1
	elif bones:
		# A carved band of notches, which is the oldest way a mason has of
		# saying this doorway was built for something solemn.
		draw_rect(Rect2(arch.position.x - 7.0, arch.position.y - 7.0,
			arch.size.x + 14.0, 3.0), mid)
		var notch := arch.position.x - 5.0
		while notch < arch.end.x + 5.0:
			draw_rect(Rect2(notch, arch.position.y - 6.0, 2.0, 1.0), tip)
			notch += 6.0
	elif candles:
		# A gilded inscription band: a continuous line of lettering
		# rather than the bones' cut notches. Same band, same three
		# pixels, different thing written in them.
		draw_rect(Rect2(arch.position.x - 7.0, arch.position.y - 7.0,
			arch.size.x + 14.0, 3.0), tip)
		var letter := arch.position.x - 6.0
		while letter < arch.end.x + 6.0:
			draw_rect(Rect2(letter, arch.position.y - 6.0, 1.0, 1.0), deep)
			letter += 3.0
	else:
		draw_rect(Rect2(arch.position.x - 7.0, arch.position.y - 7.0,
			arch.size.x + 14.0, 3.0), mid)

	# Hanging from the dark: a vine, or a cable with the connector still
	# on the end of it.
	for drop in arena_drops():
		draw_line(Vector2(drop.x, 0.0), Vector2(drop.x, drop.y), deep, 2.0)
		draw_line(Vector2(drop.x, drop.y - 6.0), Vector2(drop.x, drop.y),
			mid, 2.0)
		if machine:
			draw_rect(Rect2(drop.x - 2.0, drop.y - 1.0, 4.0, 4.0), stone)
			draw_rect(Rect2(drop.x - 1.0, drop.y, 2.0, 2.0), tip)
		elif bones:
			# A censer on the end of its chain, still swinging in nobody's
			# hand. Three pixels of lit smoke under it.
			draw_rect(Rect2(drop.x - 3.0, drop.y - 1.0, 6.0, 5.0), stone)
			draw_rect(Rect2(drop.x - 2.0, drop.y, 4.0, 3.0), deep)
			draw_rect(Rect2(drop.x - 1.0, drop.y + 1.0, 2.0, 1.0), tip)
		elif candles:
			# A prayer banner on its pole: a long cloth with a lit hem,
			# which is the only one of the four drops that is WIDE
			# rather than heavy. Floor four looks safe.
			draw_rect(Rect2(drop.x - 4.0, drop.y - 10.0, 8.0, 12.0), stone)
			draw_rect(Rect2(drop.x - 3.0, drop.y - 9.0, 6.0, 10.0), deep)
			draw_rect(Rect2(drop.x - 3.0, drop.y, 6.0, 2.0), tip)

	# Up through the lip. On floor one, three grass blades a tuft with the
	# outer two leaning away -- the cheapest thing that stops a tuft
	# reading as a tally mark. On floor two, one snapped conduit with the
	# current still arcing off the break.
	for tuft in arena_tufts():
		var base := Vector2(tuft.x, GROUND_Y)
		if machine:
			draw_line(base, base + Vector2(0.0, -tuft.y), stone, 2.0)
			draw_line(base + Vector2(-2.0, -tuft.y),
				base + Vector2(2.0, -tuft.y), deep, 1.0)
			draw_line(base + Vector2(0.0, -tuft.y - 1.0),
				base + Vector2(0.0, -tuft.y), tip, 1.0)
		elif bones:
			# A hand out of the floor: three fingers, the outer two
			# shorter, with the knuckle lit. Same three strokes as the
			# grass and the same geometry -- which is the claim the whole
			# style mechanism rests on.
			draw_line(base, base + Vector2(0.0, -tuft.y), mid, 2.0)
			draw_line(base + Vector2(-2.0, -tuft.y * 0.5),
				base + Vector2(-2.0, -tuft.y * 0.8), deep, 1.0)
			draw_line(base + Vector2(2.0, -tuft.y * 0.5),
				base + Vector2(2.0, -tuft.y * 0.8), deep, 1.0)
			draw_line(base + Vector2(-1.0, -tuft.y),
				base + Vector2(1.0, -tuft.y), tip, 1.0)
		elif candles:
			# A candle stub, guttered and still burning: a fat pale
			# column with a flame on it and wax run down one side. Same
			# base, same height, same three strokes as the grass.
			draw_line(base, base + Vector2(0.0, -tuft.y), mid, 3.0)
			draw_line(base + Vector2(2.0, 0.0),
				base + Vector2(2.0, -tuft.y * 0.4), deep, 1.0)
			draw_line(base + Vector2(0.0, -tuft.y - 2.0),
				base + Vector2(0.0, -tuft.y), tip, 1.0)
		else:
			draw_line(base, base + Vector2(0.0, -tuft.y), mid, 1.0)
			draw_line(base, base + Vector2(-2.0, -tuft.y * 0.7), deep, 1.0)
			draw_line(base, base + Vector2(2.0, -tuft.y * 0.7), deep, 1.0)
			draw_line(base + Vector2(0.0, -tuft.y + 1.0),
				base + Vector2(0.0, -tuft.y), tip, 1.0)
