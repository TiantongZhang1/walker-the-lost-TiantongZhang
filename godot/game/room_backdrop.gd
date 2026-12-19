extends Node2D
## Torch and alcove routines derive from the author's walker-ninja game/session.gd (SOURCES.md section 2).
## Deterministic layered scenery, drawn in world pixels. The original floor
## tile remains behind the bridge, visible at the trap contact strip.
## FloorBuild redraws after moving ledges and traps. No physics or AI writes.

const GROUND_Y := 200.0
const ROOM_W := 1920.0

## Original masonry colours remain available to FloorSpec and the alcoves.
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
## one by default.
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


# Static pixel scenery. Commands are cached by CanvasItem until FloorBuild
# changes the room. The local seed is independent of AI and particle streams.
const NIGHT := [Color("080f20"), Color("160e1a"), Color("100e24"), Color("191326")]
const ROCK := [Color("142738"), Color("32202a"), Color("26203d"), Color("392939")]
const EDGE := [Color("375466"), Color("724034"), Color("514165"), Color("8e6451")]
const SKY := [Color("317586"), Color("bb4227"), Color("594687"), Color("bd7953")]
const LIGHT := [Color("68e4cf"), Color("ff8c36"), Color("ba9dff"), Color("ffdf95")]


func _block(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), roundf(w), roundf(h)), c)


func _fade(y: int, h: int, top: Color, base: Color) -> void:
	for j in range(0, h, 3):
		_block(-64, y+j, ROOM_W+128, mini(3, h-j), top.lerp(base, float(j)/h))


func _bloom(at: Vector2, r: float, col: Color, amount: float) -> void:
	for j in range(1, 13):
		draw_circle(at, r*j/12.0, Color(col, amount*(13-j)/78.0))


func _kite(x: int, y: int, w: int, h: int, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x-w,y), Vector2(x,y-h),
			Vector2(x+w,y), Vector2(x,y+h)]), c)


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = OVERGROWTH_SEED + arena_style
	var night: Color = NIGHT[arena_style]
	var sky: Color = SKY[arena_style]
	_fade(-64, 218, night, sky)
	_block(-64, 154, ROOM_W+128, 46, sky)
	_distance(rng)
	_vaults(rng)
	# Keep the fighting silhouettes clear against the fog at ground level.
	_fade(112, 88, Color(night,0), Color(night,0.91))
	for cx in alcove_x:
		if boss_room_from <= 0.0 or cx < boss_room_from:
			_draw_alcove(cx)
	for cx in torch_x:
		_draw_torch(cx, TORCH_Y)
	match light_from:
		FloorSpec.Light.BELOW:
			_draw_from_below()
		FloorSpec.Light.RAKING:
			_draw_raking()
		FloorSpec.Light.FRONT:
			_draw_front_wash()
	_draw_lit_lip()
	_draw_arena_dressing()
	_viaduct(rng)
	_walkways(rng)


func _distance(rng: RandomNumberGenerator) -> void:
	var k := arena_style
	var sky: Color = SKY[k]
	var night: Color = NIGHT[k]
	var light: Color = LIGHT[k]
	for i in 200:
		_block(rng.randi_range(0,1920),rng.randi_range(0,147),1,1,Color(light,0.45))
	# A distant city recedes into coloured mist, two depths of spires.
	for layer in 2:
		for x in range(-40, 1960, 22 + layer*9):
			var y := rng.randi_range(60,118) + layer*35
			var w := rng.randi_range(11,27)
			var c := sky.lerp(night, rng.randf_range(0.46,0.66)+0.19*layer)
			_block(x,y,w,200-y,c)
			_block(x-2,y-2,w+4,4,c)
			if k == STYLE_MACHINERY:
				_block(x+2,y-25,6,25,c)
				_block(x+1,y-23,8,1,Color(light,0.45))
				_block(x+10,y-15,4,15,c)
			elif rng.randf() > 0.45:
				_kite(x+roundi(w*0.5),y,roundi(w*0.65),rng.randi_range(15,43),c)
			else:
				for j in range(0,w,6):
					_block(x+j,y-5,3,4,c)
			for j in rng.randi_range(1,4):
				_block(x+3+(j%2)*5,y+5+floori(j/2.0)*8,2,4,Color(light,0.38))
		_fade(52,148,Color(sky,0),Color(sky,0.64))
	for x in range(-64,1960,192):
		match k:
			STYLE_WEEDS:
				for j in 9:
					var dx := rng.randi_range(-15,15)
					_block(x+dx,0,rng.randi_range(1,4),180,Color(light,0.08))
					_block(x+dx,rng.randi_range(57,125),1,27,Color(light,0.22))
			STYLE_MACHINERY:
				var lift := 21 if (x+64)%384 == 0 else 0
				_gear(Vector2(x,97-lift),49-lift*0.6)
				_gear(Vector2(x+59-lift,135-lift),24)
				for dx in [82,96]:
					_block(x+dx,0,9,199,ROCK[k])
					_block(x+dx+1,0,2,188,EDGE[k])
					for y in range(12,190,33):
						_block(x+dx-2,y,13,4,night)
			STYLE_BONES:
				if (x+64)%384 == 0:
					_rose(x,79)
				else:
					_lancets(x)
			STYLE_CANDLES:
				if (x+64)%384 == 0:
					_sun(x,78)
				else:
					_lancets(x)
	if k == STYLE_WEEDS or k == STYLE_MACHINERY:
		_reservoir(rng, 158, 42, sky, night, light)


func _gear(at: Vector2, r: float) -> void:
	var c := Color("2d1923")
	for j in 18:
		var v := Vector2.from_angle(TAU*j/18.0)
		draw_line(at+v*(r-4),at+v*(r+4),c,8)
		if j%3 == 0:
			draw_line(at,at+v*r,c,5)
	draw_arc(at,r-6,0,TAU,48,c,9)
	draw_arc(at,r-10,0,TAU,48,EDGE[1],1)
	draw_circle(at,r*0.26,c)
	draw_circle(at,r*0.12,EDGE[1])


func _lancets(x: int) -> void:
	var light: Color = LIGHT[arena_style]
	for dx in range(-28,29,28):
		var top := 49 if dx else 33
		_block(x+dx-12,top+27,25,100,NIGHT[arena_style])
		_kite(x+dx,top+27,12,25,NIGHT[arena_style])
		_block(x+dx-9,top+28,19,92,EDGE[arena_style])
		_kite(x+dx,top+28,9,21,EDGE[arena_style])
		for y in range(top+27,152,25):
			_kite(x+dx,y,8,13,Color(light,0.46))
		_block(x+dx-1,top+20,2,110,ROCK[arena_style])
	_bloom(Vector2(x,97),80,light,0.27)


func _rose(x: int, y: int) -> void:
	var center := Vector2(x,y)
	var rim := Color("251c42")
	_bloom(center,92,LIGHT[2],0.6)
	for off in [-26,0,26]:
		_block(x+off-12,y,25,110,rim)
		_block(x+off-9,y,18,101,Color("564b8c"))
		for i in 4:
			_kite(x+off,y+16+i*22,8,11,Color("927ec9") if i%2 else Color("5486a7"))
		_block(x+off-1,y,2,109,rim)
	draw_circle(center,47,rim)
	draw_arc(center,43,0,TAU,64,Color("836eab"),2)
	for i in 12:
		var dir := Vector2.from_angle(i*TAU/12)
		var v := dir.orthogonal()
		var petal := PackedVector2Array([center+dir*9, center+dir*28+v*6,
				center+dir*40, center+dir*28-v*6])
		draw_colored_polygon(petal, Color("779cdc") if i%2 else Color("ad76bb"))
		draw_line(center+dir*18,center+dir*33,LIGHT[2],2)
	draw_circle(center,9,Color("e5b0d3"))
	_kite(x,y,5,9,Color("ffebcb"))


func _sun(x: int, y: int) -> void:
	var center := Vector2(x,y)
	_bloom(center,100,LIGHT[3],0.8)
	for i in 32:
		var v := Vector2.from_angle(TAU*i/32)
		draw_line(center+v*24,center+v*(48 if i%2 else 61),Color(LIGHT[3],0.55),2)
	draw_arc(center,41,0,TAU,64,LIGHT[3],1)
	draw_circle(center,29,LIGHT[3])
	draw_circle(center,25,Color("744039"))
	draw_circle(center,21,Color("46283b"))
	_kite(x,y,7,23,LIGHT[3])
	_kite(x,y,17,4,LIGHT[3])
	_kite(x,y,4,8,ROCK[3])


func _reservoir(rng: RandomNumberGenerator, y: int, h: int, sky: Color, night: Color, light: Color) -> void:
	_fade(y,h,sky,night)
	for i in 310:
		var dy := rng.randi_range(0,h-1)
		var tint := Color(light,rng.randf_range(0.1,0.65)*(1.0-float(dy)/h))
		_block(rng.randi_range(0,1920),y+dy,rng.randi_range(2,28),1,tint)


func _vaults(rng: RandomNumberGenerator) -> void:
	var k := arena_style
	var rock: Color = ROCK[k]
	var edge: Color = EDGE[k]
	var dark: Color = NIGHT[k]
	for x in range(32,1960,192):
		# Stepped arches frame the vista without adding walkable-looking lips.
		for side: int in [-1,1]:
			for t in range(0,96,4):
				var reach := 96.0-t
				var h := 97.0-sqrt(96.0*96.0-reach*reach)+16.0
				var a := x+t if side==1 else x-t-4
				_block(a,0,4,h+10,rock)
				_block(a,0,4,h+6,edge)
				_block(a,0,4,h+4,dark)
				_block(a,0,4,h-6,rock)
				_block(a,0,4,h-9,dark)
				if k == STYLE_WEEDS and rng.randf()<0.55:
					_ivy(a,roundi(h),rng.randi_range(7,43),rng)
		_block(x-17,0,34,200,dark)
		for dx in [-14,-6,3,11]:
			_block(x+dx,0,6,196,rock)
			_block(x+dx,0,1,196,edge)
		for y in [34,94,103,175,182]:
			_block(x-21,y,42,8,dark)
			_block(x-20,y+1,40,4,rock)
			_block(x-20,y+1,40,1,edge)
		_kite(x,68,12,22,edge)
		_kite(x,68,10,20,dark)
		_kite(x,68,4,9,Color(LIGHT[k],0.7))
		for side: int in [-1,1]:
			var dx := x+side*35
			var length := rng.randi_range(54,119)
			if absf(dx-boss_room_from)<30.0:
				continue
			for j in range(0,length,6):
				_block(dx-1,j,3,5,dark)
				_block(dx,j+1,1,3,edge)
				_block(dx,j+4,1,3,dark)
			if k == STYLE_WEEDS:
				_ivy(dx,length-6,rng.randi_range(10,31),rng)
			elif k == STYLE_CANDLES:
				_block(dx-10,29,21,length-15,Color("651f36"))
				_block(dx-8,29,1,length-15,edge)
				_block(dx+8,29,1,length-15,edge)
				_kite(dx,length+14,10,13,Color("651f36"))
				_kite(dx,length,5,10,Color("d59758"))
				_kite(dx,length,3,6,dark)
			else:
				_kite(dx,length,6,11,dark)
				_kite(dx,length,3,7,accent_core)
				_bloom(Vector2(dx,length),25,accent,0.55)
	# Clouded ceiling.
	_fade(0,55,Color(dark,0.91),Color(dark,0))


func _ivy(x: int, top: int, length: int, rng: RandomNumberGenerator) -> void:
	_block(x,top,1,length,Color("122637"))
	for j in range(0,length,4):
		var side := 1 if rng.randf()<0.5 else -1
		_kite(x+side*2,top+j,2,4,Color("1d4a4c") if j%3 else Color("296158"))



## The four-pixel lip above the surface still follows the traps.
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
	# Old passage bricked up behind the play strip.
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


	for x in range(-24,25,8):
		var top := 135.0-sqrt(729.0-x*x)
		_block(cx+x,top,3,GROUND_Y-top,Color(NIGHT[arena_style],0.8))
	_block(cx-28,143,56,3,NIGHT[arena_style])
	_block(cx-28,171,56,3,NIGHT[arena_style])
	_fade_alcove(cx)


func _fade_alcove(cx: float) -> void:
	for j in range(12):
		_block(cx-28,152+j*4,56,4,Color(NIGHT[arena_style],j/15.0))


func _draw_torch(cx: float, cy: float) -> void:
	_block(cx-5,cy+2,10,3,Color("0c1522"))
	_kite(int(cx),int(cy)+6,4,7,Color("513038"))
	_block(cx-4,cy+2,9,1,lit_lip)
	_block(cx-2,cy-11,1,4,accent)
	_block(cx+2,cy-8,1,3,accent_core)
	_block(cx+3,cy-15,1,2,accent)
	_bloom(Vector2(cx,cy),29,accent,0.8)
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
	for x in range(-50, int(ROOM_W), 192):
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
	for x in range(32, int(ROOM_W), 192):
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
		tint.a = 0.19 - t * 0.025
		draw_rect(Rect2(boss_room_from, GROUND_Y - h,
			ROOM_W - boss_room_from, h), tint)

	# The arch: two jambs and a lintel, cut out of the wall colour so the
	# opening reads as a hole rather than as a doorframe stuck on.
	var arch := arch_rect()
	_block(arch.position.x,arch.position.y,arch.size.x,arch.size.y,Color(NIGHT[arena_style],0.76))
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
	_gate_crown(arch, stone, tip)

	for drop in arena_drops():
		if absf(drop.x-boss_room_from)<26.0:
			continue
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

# The bridge starts eight pixels below the original trap tile. The lip gaps
# and the contact strip stay tied to the actual traps and platform sprites.
func _viaduct(rng: RandomNumberGenerator) -> void:
	var k := arena_style
	var dark: Color = NIGHT[k]
	var rock: Color = ROCK[k]
	var edge: Color = EDGE[k]
	var sky: Color = SKY[k]
	var light: Color = LIGHT[k]
	_fade(208,102,dark,sky.darkened(0.30))
	for x in range(-45,1960,54):
		_block(x,209,16,102,Color(dark,0.65))
		_block(x-3,244,22,4,Color(dark,0.65))
		_block(x+2,247,2,62,Color(edge,0.45))
		if k == STYLE_MACHINERY:
			_block(x+25,215,7,100,Color("ec5824"))
			_block(x+28,215,2,100,light)
			_bloom(Vector2(x+26,295),48,light,0.55)
		elif k == STYLE_WEEDS:
			_block(x+31,215,4,95,Color(light,0.12))
		else:
			_kite(x+35,280,3,9,Color(light,0.5))
	_reservoir(rng,305,55,sky,dark,light)
	for x in range(0,1921,128):
		for side: int in [-1,1]:
			for i in range(0,64,2):
				var h := 74.0-sqrt(4096.0-pow(64-i,2.0))
				var dx := x+i if side==1 else x-i-2
				_block(dx,220,2,h+12,edge)
				_block(dx,220,2,h+10,rock)
				_block(dx,220,2,h+5,dark)
			for j in range(0,21,3):
				var offset := side*(17+j)
				_block(x+offset,232,1,14+rng.randi_range(2,17),dark)
		_block(x-16,222,32,140,dark)
		for j in range(6):
			var y := 248+j*18
			_block(x-13,y,26,16,rock)
			_block(x-12,y,1,16,edge)
			_block(x+9,y,4,16,dark)
		for y in [231,236,243,301,306]:
			_block(x-21,y,42,5,dark)
			_block(x-19,y,38,2,rock)
			_block(x-19,y,38,1,edge)
		_kite(x,258,9,17,dark)
		_kite(x,258,7,13,edge)
		_kite(x,258,6,11,dark)
		_kite(x,258,2,5,light)
		_bloom(Vector2(x,258),22,light,0.30)
		for j in range(0,40,4):
			_block(x+64,230+j,1,4,dark)
			_block(x+63,230+j,3,3,dark)
		_kite(x+64,272,6,10,dark)
		_kite(x+64,272,3,6,light)
		_bloom(Vector2(x+64,272),27,light,0.55)
	_fade(227,133,Color(dark,0.1),Color(dark,0.97))
	_block(0,208,ROOM_W,20,dark)
	_courses(0,208,1920,9,rng)
	_courses(-13,218,1946,7,rng)
	_block(0,226,ROOM_W,1,edge)
	for i in range(0,1920,32):
		_block(i,200,30,1,rock)
		_block(i+1,202,13,1,edge)
		_block(i+22,205,5,1,rock)
		if k==STYLE_WEEDS and rng.randf()<0.42:
			_ivy(i,213,rng.randi_range(7,28),rng)


func _courses(x: int, y: int, width: int, h: int, rng: RandomNumberGenerator) -> void:
	var at := x
	while at < x+width:
		var w := mini(x+width-at,rng.randi_range(18,37))
		if w>3:
			var rock: Color = ROCK[arena_style]
			var edge: Color = EDGE[arena_style]
			_block(at,y,w-1,h,rock.lerp(edge,rng.randf_range(0,0.29)))
			_block(at+1,y,w-2,1,edge)
			_block(at,y+1,1,h-2,edge)
			_block(at+2,y+h-2,w-3,2,Color(NIGHT[arena_style],0.45))
			_block(at+rng.randi_range(1,w-3),y+2,2,2,rock)
		at += w


func _walkways(rng: RandomNumberGenerator) -> void:
	var ledges := get_node_or_null(^"../Ledges")
	if ledges == null:
		return
	for body in ledges.get_children():
		var tile := body.get_node_or_null(^"Sprite2D") as Sprite2D
		if tile == null:
			continue
		var size := Vector2i(tile.region_rect.size)
		var pos := Vector2i(body.position) - size/2
		_block(pos.x,pos.y,size.x,size.y,NIGHT[arena_style])
		_courses(pos.x,pos.y+1,size.x,10,rng)
		_courses(pos.x+2,pos.y+12,size.x-4,8,rng)
		_block(pos.x,pos.y,size.x,2,lit_lip)
		_block(pos.x,pos.y+2,size.x,1,accent_core.darkened(0.4))
		for x in [pos.x+6,pos.x+size.x-7]:
			_block(x-2,pos.y+3,5,size.y-4,NIGHT[arena_style])
			_block(x-1,pos.y+3,3,size.y-6,EDGE[arena_style])
			_block(x,pos.y+7,1,2,accent_core)


func _gate_crown(arch: Rect2, stone: Color, tip: Color) -> void:
	var x := roundi(arch.get_center().x)
	var y := roundi(arch.position.y)
	var dark: Color = NIGHT[arena_style]
	for j in range(0,26):
		var h := roundi(sqrt(625-j*j))
		for side: int in [-1,1]:
			_block(x+j*side,y-h,1,h+1,dark)
			_block(x+j*side,y-h,1,4,stone)
			_block(x+j*side,y-h+1,1,1,tip)
	for side: int in [-1,1]:
		var bx := x+side*22
		for level in [y,y+8,y+70,188]:
			_block(bx-6,level,13,5,dark)
			_block(bx-6,level+1,13,2,stone.lightened(0.2))
		_block(bx,y+14,1,55,stone.lightened(0.22))
		_kite(bx,127,5,11,dark)
		_kite(bx,127,2,6,tip)
	_kite(x,y-15,10,16,stone)
	_kite(x,y-15,8,14,dark)
	_kite(x,y-15,4,8,tip)
	_bloom(Vector2(x,y-15),33,tip,0.5)
