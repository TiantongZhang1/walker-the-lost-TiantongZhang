class_name FloorSpec
extends Resource

## One floor of the dungeon, as data.
##
## §7.4 of the design document is [decided] about the four floors and
## their themes, and the table below is that table:
##
## | # | Theme | Hazard that defines it | Light |
## |---|---|---|---|
## | 1 | Flooded Dungeon | ankle-deep water, seeping stone | cold, from above |
## | 2 | Lava | the ground is a timer | orange, from below |
## | 3 | Ruined Churches | verticality and sightlines | coloured, raking in |
## | 4 | Temple | looks safe, and is not | gold, from the front |
##
## [b]Why one scene and four resources, rather than four scenes.[/b]
## `main.tscn` is not a room. It is a room plus `Run`, `Progress`,
## `Overlay`, the HUD, three particle drivers, the hit stop, the capture
## rig and the debug keys -- a floor's worth of wiring that has nothing to
## do with which floor it is. Copied four times, every one of those is
## four places to fix. So the wiring stays in one scene and the floor is
## the argument.
##
## [b]Floor one's spec reproduces `main.tscn` exactly as it was built by
## hand[/b], which is how this change is proved harmless: every suite that
## loads that scene still loads it, reads the same node names at the same
## positions, and passes unedited.
##
## [b]Nothing here decides geometry at draw time.[/b] `CLAUDE.md`'s rule
## about `_draw` applies to a palette too: `room_backdrop.gd` reads these
## values into variables and draws from the variables, so a floor's colours
## can be asserted without rendering anything.

## The light direction, which §8 makes the rule that holds the four floors
## together: "01 cold from above -> 02 orange from below -> 03 coloured and
## raking -> 04 gold from the front", so "the player always knows how deep
## they are without reading the UI". [proposal, and the UI half is
## [decided]: §8 says there is no floor number on screen.]
enum Light { ABOVE, BELOW, RAKING, FRONT }

## Zero-based, and the same index as the predecessor this floor holds:
## floor one's boss is `rescued[0]`. One number, not two, because two can
## disagree.
@export var index: int = 0
## For the title screen's subtitle and for a reader of this file.
@export var title: String = "floor one"
@export var theme: String = "Flooded Dungeon"

@export_group("Palette")
## The masonry. §8: "dark and low-saturation, with each floor allowed
## exactly one strong colour".
@export var wall: Color = Color("1b1620")
@export var mortar: Color = Color("2b2430")
@export var alcove_edge: Color = Color("352c40")
@export var alcove_recess: Color = Color("241e2c")
## The one strong colour, and the hottest point inside it.
@export var accent: Color = Color("ff9a3c")
@export var accent_core: Color = Color("ffe08a")
## The floor's lit edge, four pixels above the tile.
@export var lit_lip: Color = Color("c89a5a")
## `modulate` on the floor tile and every ledge that uses it. White on
## floor one, because `CHANGE-BRIEF.md` §6 fixed that tile at `#16242B`
## before the trap sprite was drawn and eight A5 predictions are stated
## against it.
@export var floor_tint: Color = Color.WHITE
@export var mote_tint: Color = Color.WHITE
@export var light_from: Light = Light.ABOVE
## Floor four's own line. The lit lip breaks where a trap stands, so that
## "a trap visible from across the room is not a trap" -- except on the
## floor whose defining hazard is that it looks safe.
@export var lip_breaks_at_traps: bool = true

@export_group("Layout")
## Where the player starts, where the boss patrols, where the chest and the
## locked door stand. All in room coordinates; the room is 1920 wide and
## its floor surface is y = 200.
@export var player_x: float = 96.0
@export var guard_x: float = 1400.0
@export var chest_x: float = 1120.0
@export var door_x: float = 1860.0
## One ledge per entry: `x`, `y`, and the width in pixels. The height is
## always 24, which is the one number `main.tscn` never varied and the one
## a jump arc was tuned against.
@export var ledges: Array[Vector3] = [
	Vector3(712, 188, 72), Vector3(1024, 176, 88), Vector3(1216, 188, 72),
]
## One trap per entry: the x. They stand on the floor surface, always.
@export var traps: Array[float] = [208.0, 880.0, 1420.0]
## One small monster per entry: the x it patrols around. A10 run 15.
##
## [b]One number each, and the posts are derived from it[/b]
## ([constant MINION_PATROL_HALF]), for the reason §9.0.16 gave about the
## sight band: a second number a floor could set is a second number two
## floors could disagree about. A minion is a thing in the way, not a
## character with a beat.
@export var minions: Array[float] = []
## Where the boss room begins. The approach is west of it, the arena east,
## and `room_backdrop.gd` draws the arch and the overgrowth from here.
##
## [b]Zero means this floor has no separate arena[/b] -- one room, the way
## floors two to four still are. The absence is data, not a branch
## somebody forgot, which is the same shape `torch_x` already uses.
@export var boss_room_from: float = 0.0
## What the arena is overgrown WITH.
##
## [b]The arena's shape is the same on every floor and its material is
## not.[/b] There is an arch, there are things hanging from the dark and
## there are things growing out of the floor -- `room_backdrop.gd` has one
## set of geometry functions for all three and this picks what they are
## drawn as. That is the same division `light_from` already makes: four
## floors, one room, four ways of lighting it.
##
## A floor with `boss_room_from` 0 never reads this.
@export_enum("Weeds", "Machinery", "Bones", "Candles") var arena_style: int = 0
## Where the wall torches go, when the light comes from above. Empty on
## every other floor, which is how `room_backdrop.gd` knows not to draw
## any: the absence is data, not a branch somebody forgot.
@export var torch_x: Array[float] = [64.0, 320.0, 576.0, 832.0, 1088.0,
	1344.0, 1600.0, 1856.0]
## Blind arches cut into the wall.
@export var alcove_x: Array[float] = [160.0, 480.0]

@export_group("The boss")
## How wide the monster's surface is against floor one's guard. See
## `guard.gd`'s `fit_hurtbox_to_bulk` -- it is the hurtbox and never the
## body box, so a bigger boss does not re-ask whether the floor is
## crossable.
@export var boss_bulk: float = 1.0
## §7.4's challenge curve, [proposal]: "Floor 1 teaches the roll. Floor 2
## punishes standing still. Floor 3 punishes bad positioning. Floor 4 ...
## puts the difficulty entirely into the fight."
@export var guard_health: int = 3
## [b]Declared in run 14 and read by nothing until run 14b.[/b] The field
## shipped, the four resources filled it in, and `floor_build.gd` never
## looked -- so three floors declared a sight range they did not have.
## Nothing failed, because nothing asked. It is applied now, and section K
## asserts the guard's own `sight_px` rather than the spec's, which is the
## difference between checking that a value was written down and checking
## that it arrived.
@export var guard_sight_px: float = 72.0
## The two ends of the patrol. `guard.gd` holds floor one's as constants
## and these default to them.
@export var post_west: float = 1340.0
@export var post_east: float = 1500.0
## [b]How this floor's boss fights.[/b] Four skins and four health bars is
## a reskin; the author asked for four enemies. The behaviour tree is the
## same on all four -- §1 is [decided] that the tree is this assignment's
## AI element and four trees would be four things to prove -- so what
## differs is how each one USES it, and each number below is read off the
## predecessor's own trade rather than dialled for difficulty.
##
## | | OREN, guard | VASHTI, digger | CALDER, bellringer | ISOLDE, priest |
## |---|---|---|---|---|
## | speed | 56 | **84** | **40** | 56 |
## | sight | 72 | 64 | **128** | 88 |
## | reach | 16 | 14 | 16 | **28** |
## | cooldown | 0.80 | **0.45** | **1.10** | 0.90 |
## | dwell | 0.60 | **0.25** | **1.20** | 0.70 |
##
## [b]VASHTI digs.[/b] She closes at 84 -- 1.5x OREN, and still under the
## player's 96, so running away stays possible. Her 0.45 s cooldown is
## bounded by the roll, not by taste: `ROLL_SECONDS` 0.300 plus
## `ROLL_COOLDOWN` 0.250 is 0.550, and 0.45 means you cannot roll through
## every single swing but you can roll through the one that matters.
## Below 0.40 the one defensive verb stops being an answer and §7.1's "no
## block and no parry" would be a trap rather than a design.
##
## [b]CALDER rang the bell; he watched the floor.[/b] 128 px is a fifth of
## the 640 px the camera shows, so he notices you at about the moment you
## can see him -- floor three's hazard is "verticality and sightlines" and
## this is that hazard wearing a face. He pays for it at 40 px/s and a
## 1.10 s cooldown: being seen early is pressure, not death.
##
## [b]ISOLDE was the priest, and floor four "looks safe, and is not".[/b]
## Everything about her reads ordinary except that she hits you from 28 px
## -- almost twice OREN's 16 -- so the distance that was safe on three
## floors is not on hers. 28 is bounded above by the player's own 40 px
## blade: she must not outrange you, or backing off stops working.
@export var guard_speed: float = 56.0
@export var guard_strike_px: float = 16.0
@export var guard_strike_cooldown: float = 0.8
## ------------------------------------------------------- A10 run 18
## How many blows one commitment is worth, and the seconds between them.
## 1 and 0 are every floor before four, and leave `guard.gd` doing
## exactly what it did before run 18.
##
## **The bound is the roll, as DISTANCE.** One roll's i-frames are
## 0.200 s and cannot cover a two-blow chain however it is spaced; what
## saves the player is that the roll MOVES. `test_chain.gd` asserts
## `Player.ROLL_SPEED * guard_strike_gap > guard_strike_px` -- the roll
## has carried them out of the box before the second blow opens.
@export var guard_strike_chain: int = 1
@export var guard_strike_gap: float = 0.0
@export var guard_dwell_seconds: float = 0.6
## The two forms. Null means floor one's own pair, which this project has
## had since run 9 and which is not re-pointed by a resource.
@export var monster_texture: Texture2D = null
@export var human_texture: Texture2D = null
## The key this floor's boss throws. §4: "Floor key -- one per boss,
## visually distinct." One sprite, tinted, rather than four sprites: the
## shape is the same lock on four floors.
@export var key_tint: Color = Color.WHITE

## [b]The ranged half, floor two only.[/b] `volley_px` 0 -- the default --
## is a boss with no ranged attack, which is three floors out of four.
## See `guard.gd`'s own exports for what each one means; these exist so a
## floor names them and `floor_build.gd` applies them, which is the one
## lesson §9.0.16 paid for twice.
##
## [b]Three bounds this floor had to satisfy, and each is a sentence
## rather than a taste:[/b]
##
## 1. `boss_volley_px` <= `guard_sight_px`. A boss that shoots further
##    than it sees fires at nothing, because `PlayerInSight` gates the
##    whole `fight` branch above `volley`.
## 2. `boss_volley_speed` > `Player.SPEED` 96. A wave you can outwalk is
##    not a threat, and the answer this floor wants is the jump or the
##    roll, not the retreat.
## 3. `boss_volley_cooldown` > the time it takes the player to cross the
##    band the volley covers. At 96 px/s the 134 px between floor two's
##    reach and its volley range is 1.4 s, so 1.6 s means **walking at it
##    is always an answer to being shot at**. A shorter cooldown would
##    make the boss's own range a wall.
@export var boss_volley_scene: PackedScene = null
@export var boss_volley_px: float = 0.0
@export var boss_volley_speed: float = 150.0
@export var boss_volley_life_s: float = 1.4
@export var boss_volley_damage: int = 1
@export var boss_volley_cooldown: float = 1.6
@export var boss_volley_muzzle: Vector2 = Vector2(16.0, 0.0)
## ------------------------------------------------------- A10 run 18
## How many projectiles one shot is worth, and the seconds between them.
## 1 and 0 are floors two and three.
##
## **The bound is the JUMP.** Three bolts at one height span longer than
## the roll's 0.200 s of i-frames whatever the spacing, so the roll is
## not the answer; the player is off the ground for
## `2 * |JUMP_VELOCITY| / GRAVITY` and the barrage passes underneath.
## `test_volley.gd` asserts the span against the airtime and then jumps
## a fixture over a real one.
@export var boss_volley_burst: int = 1
@export var boss_volley_spacing: float = 0.0

## The floor spell, A10 run 17. Null and 0 mean this boss does not have
## one, which is three floors out of four.
##
## Three bounds, and `test_pillar.gd` section A asserts each as the
## sentence behind it rather than as the value:
##
## 1. `boss_pillar_px` <= `guard_sight_px` -- it cannot reach somewhere it
##    cannot see, which is `guard_sight_px` in run 14 all over again.
## 2. `boss_pillar_px` > `boss_volley_px` on a floor that has both, or the
##    two bands overlap and the tree's order starts deciding things the
##    bounds are supposed to.
## 3. `boss_pillar_cooldown` > the time it takes to walk out of the band
##    it owns, so closing is an answer here too.
@export var boss_pillar_scene: PackedScene = null
@export var boss_pillar_px: float = 0.0
@export var boss_pillar_cooldown: float = 2.0
@export var boss_pillar_damage: int = 1


@export_group("The minions")
## [b]They are the boss's class and the boss's tree.[/b] §1 is [decided]
## that the behaviour tree is this assignment's AI element; five trees
## would be five things to prove instead of one, and §9.0.16 already
## established that what makes two monsters different is how they USE it.
##
## What makes a minion a minion is `is_boss = false`, which is one flag in
## `guard.gd` and decides exactly two things: nothing is purified and
## nothing is dropped.
@export var minion_health: int = 1
@export var minion_speed: float = 44.0
@export var minion_sight_px: float = 56.0
@export var minion_strike_px: float = 13.0
@export var minion_strike_cooldown: float = 1.1
@export var minion_dwell_seconds: float = 0.9
@export var minion_bulk: float = 0.8
@export var minion_texture: Texture2D = null
## ------------------------------------------------------- A10 run 18
## **The first minions in this game that can hurt you from a distance.**
## Floors one to three leave `minion_volley_scene` null and their small
## monsters reach exactly as far as they always did; floor four's
## pilgrims read from the book.
##
## The same seven fields as the boss's, because `guard.gd` has one
## ranged half and a minion is a `Guard` with `is_boss` false -- §9.0.18.
## The bounds are NOT the same: a minion's shot may be slower than the
## player, because walking away from one of four is a real answer and
## walking away from the boss is not.
@export var minion_volley_scene: PackedScene = null
@export var minion_volley_px: float = 0.0
@export var minion_volley_speed: float = 120.0
@export var minion_volley_life_s: float = 1.2
@export var minion_volley_damage: int = 1
@export var minion_volley_cooldown: float = 2.4
@export var minion_volley_muzzle: Vector2 = Vector2(10.0, -2.0)


## The ledges as rectangles, so that a test and the builder agree about
## what `Vector3(x, y, w)` meant. Geometry out of the place that uses it,
## which is the same rule `health_pips.gd` and `guard_debug.gd` follow.
func ledge_rect(i: int) -> Rect2:
	var l := ledges[i]
	return Rect2(l.x - l.z * 0.5, l.y - LEDGE_H * 0.5, l.z, LEDGE_H)


const LEDGE_H := 24.0
## How far either side of its x a minion walks. 48 px is half the
## player's per-second speed, so a minion crosses its beat in about a
## second and a player who stops moving sees it turn.
const MINION_PATROL_HALF := 48.0

## ------------------------------------------------------- is it playable
##
## [b]Run 14 shipped a floor two whose first ledge was a wall.[/b] Too high
## to jump onto (44 px, and the jump tops out at 39) and too low to walk
## under (its underside at y 180, and the player's head is at y 172). The
## author was stuck in thirty seconds. None of the suite's 82 checks could
## have caught it: every one asked what the room IS, and none asked
## whether a player can cross it.
##
## [b]Every number below was measured, not derived[/b], by
## `godot/tests/audit_jump_reach.gd` driving the real player:
##
## | | measured cliff | budget here | why the margin |
## |---|---|---|---|
## | step up | 39 px | **36** | 3 px. See the paragraph below -- this one was decided twice |
## | gap, rising | 44 px | **40** | the arc is already spending height |
## | gap, level | 58 px | **48** | 10 px for a player who jumps a frame late |
##
## The arithmetic says the apex is 37.56 px -- `JUMP_VELOCITY` squared over
## twice `GRAVITY` -- and the measured 39 is higher because the body is a
## box whose feet catch a lip. **That 1.44 px is exactly why this is
## measured**: a design budget set from the arithmetic would have been set
## from the wrong number.
##
## [b]`MAX_STEP_UP` was 32 for about ten minutes, and floor one failed.[/b]
## `main.tscn`'s middle ledge has sat 36 px up since run 5 and the author
## has played it every run since. A rule that condemns the one room this
## project has evidence about is a wrong rule, and 32 was a guess wearing a
## measurement's clothes. **The budget is 36 because that is the highest
## step anybody has actually played**, with 3 px left against the 39 the
## audit measured. Anything in the 32..36 band is reported by
## `tight_ledges()` and failed by nothing -- §9.0.6's rule, that the
## threshold is a decision made after seeing the number, applied to a
## number this project already had and had not looked at.

const FLOOR_SURFACE_Y := 200.0
## The player's body is 10 x 28 centred on the origin, so standing on the
## floor their head is here. A ledge whose underside is below this cannot
## be walked under.
const HEAD_Y := FLOOR_SURFACE_Y - 28.0
## Six pixels of daylight, so "passable" does not mean "scrapes through".
const CLEAR_Y := HEAD_Y - 6.0
const MAX_STEP_UP := 36.0
## Playable, but with less margin than the room the author has played.
## Reported, never failed.
const COMFORTABLE_STEP_UP := 32.0
const MAX_RISING_GAP := 40.0
const MAX_LEVEL_GAP := 48.0


## The ledges that nothing can ever stand on: not reachable from the floor,
## and not reachable from any ledge that is. Empty is the only passing
## answer.
func unreachable_ledges() -> PackedInt32Array:
	var reached: Array[bool] = []
	for i in ledges.size():
		reached.append(FLOOR_SURFACE_Y - _top(i) <= MAX_STEP_UP)
	# A fixed point: at most one new ledge becomes reachable per pass, so
	# `ledges.size()` passes is a bound, not a guess. **Bounded on purpose**
	# -- CLAUDE.md: never walk a graph with an unbounded `while`.
	for _pass in ledges.size():
		for i in ledges.size():
			if not reached[i]:
				continue
			for j in ledges.size():
				if reached[j]:
					continue
				var rise := _top(i) - _top(j)
				if rise > MAX_STEP_UP:
					continue
				var budget := MAX_RISING_GAP if rise > 0.0 else MAX_LEVEL_GAP
				if _gap(i, j) <= budget:
					reached[j] = true
	var out := PackedInt32Array()
	for i in ledges.size():
		if not reached[i]:
			out.append(i)
	return out


## The ledges that wall the room off: too high to climb from the floor and
## too low to pass beneath. **This is the shape of the bug the author
## found**, and it is a separate question from reachability -- a ledge you
## can climb onto from the ledge beside it is reachable and still a wall to
## anyone walking the floor.
func blocking_ledges() -> PackedInt32Array:
	var out := PackedInt32Array()
	for i in ledges.size():
		var climbable := FLOOR_SURFACE_Y - _top(i) <= MAX_STEP_UP
		var passable := _bottom(i) <= CLEAR_Y
		if not climbable and not passable:
			out.append(i)
	return out


## Half the width of the part of a trap that actually hurts: `HurtArea` in
## `spike_trap.tscn` is 16 x 20, and `spike_trap.gd` says why it is not the
## 66 px `DetectArea` -- *"being seen is not the same as being hit"*. One
## number, two consumers, so `test_floors.gd` reads the scene and asserts
## this matches rather than trusting it.
const TRAP_HALF_W := 8.0


## The traps a ledge is standing on top of. Empty is the only passing
## answer.
##
## [b]The author found this one by playing floor two[/b] -- *有一个台阶把
## 地刺挡住了*, a step covering the spikes. The ledge was 398 .. 462 with
## its underside 8 px above the floor, and the trap was at 420.
##
## [b]It is the same question [method blocking_ledges] asks, pointed at a
## different victim.[/b] A ledge whose underside clears [constant CLEAR_Y]
## is one the player can walk under, so the spikes beneath it are visible
## and can be stood on -- floor two's own shelf at y 148 has 40 px of air
## under it and a trap at 680, and that is a tunnel, not a bug. A ledge
## that does NOT clear it has sealed the floor underneath, and a trap in
## there is a hazard nothing can reach and nobody can see.
##
## So the rule is derived from a constant this file already had, which is
## why the three floors nobody is editing pass it unchanged.
func buried_traps() -> PackedInt32Array:
	var out := PackedInt32Array()
	for t in traps.size():
		var west: float = traps[t] - TRAP_HALF_W
		var east: float = traps[t] + TRAP_HALF_W
		for i in ledges.size():
			if _bottom(i) <= CLEAR_Y:
				continue
			var box := ledge_rect(i)
			if east > box.position.x and west < box.end.x:
				out.append(t)
				break
	return out


## The ledges standing inside the boss arena, if this floor has one.
##
## [b]Reported, not failed -- for now.[/b] The author's second sentence was
## *boss房里不应该出现台阶*, a rule rather than a bug report, and they said
## it about floor two. **Floor one has one too**, at x 1620, between the
## boss's east post and the door; it has been there since §9.0.18 and the
## author has played it. Removing it is a one-line change to a floor they
## have approved, so it is their call and not an agent's, and until they
## make it a hard assertion here would be a rule with an exception written
## into it. §9.0.15's `tight_ledges()` is the precedent: print the number,
## decide the threshold after somebody has looked at it.
func ledges_in_the_arena() -> PackedInt32Array:
	var out := PackedInt32Array()
	if not has_boss_room():
		return out
	for i in ledges.size():
		if ledge_rect(i).end.x > boss_room_from:
			out.append(i)
	return out


func _top(i: int) -> float:
	return ledges[i].y - LEDGE_H * 0.5


func _bottom(i: int) -> float:
	return ledges[i].y + LEDGE_H * 0.5


## The clear air between two ledges' facing edges; 0 if they overlap.
func _gap(i: int, j: int) -> float:
	var a := ledge_rect(i)
	var b := ledge_rect(j)
	if b.position.x > a.end.x:
		return b.position.x - a.end.x
	if a.position.x > b.end.x:
		return a.position.x - b.end.x
	return 0.0


## The ledges a player can reach but will feel reach for: above the step
## floor one has proven and below the one the audit measured. **A report,
## not a verdict** -- `test_floors.gd` section I prints these and asserts
## nothing about them.
func tight_ledges() -> PackedInt32Array:
	var out := PackedInt32Array()
	for i in ledges.size():
		var up := FLOOR_SURFACE_Y - _top(i)
		if up > COMFORTABLE_STEP_UP and up <= MAX_STEP_UP:
			out.append(i)
	return out


## The two ends of minion [param i]'s beat, derived rather than named.
func minion_posts(i: int) -> Vector2:
	if i < 0 or i >= minions.size():
		return Vector2.ZERO
	return Vector2(minions[i] - MINION_PATROL_HALF,
		minions[i] + MINION_PATROL_HALF)


## True when this floor is divided into an approach and an arena.
func has_boss_room() -> bool:
	return boss_room_from > 0.0


## Every minion stands west of the arch and the boss stands east of it.
## Returns the indices that do not, which is a report `test_boss_room.gd`
## turns into a verdict -- the same split §9.0.15 drew between
## `tight_ledges()` and `blocking_ledges()`.
func minions_in_the_arena() -> PackedInt32Array:
	var out := PackedInt32Array()
	if not has_boss_room():
		return out
	for i in minions.size():
		if minions[i] + MINION_PATROL_HALF >= boss_room_from:
			out.append(i)
	return out
