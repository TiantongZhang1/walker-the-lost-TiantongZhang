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
## Where the wall torches go, when the light comes from above. Empty on
## every other floor, which is how `room_backdrop.gd` knows not to draw
## any: the absence is data, not a branch somebody forgot.
@export var torch_x: Array[float] = [64.0, 320.0, 576.0, 832.0, 1088.0,
	1344.0, 1600.0, 1856.0]
## Blind arches cut into the wall.
@export var alcove_x: Array[float] = [160.0, 480.0]

@export_group("The boss")
## §7.4's challenge curve, [proposal]: "Floor 1 teaches the roll. Floor 2
## punishes standing still. Floor 3 punishes bad positioning. Floor 4 ...
## puts the difficulty entirely into the fight."
@export var guard_health: int = 3
@export var guard_sight_px: float = 72.0
## The two ends of the patrol. `guard.gd` holds floor one's as constants
## and these default to them.
@export var post_west: float = 1340.0
@export var post_east: float = 1500.0
## The two forms. Null means floor one's own pair, which this project has
## had since run 9 and which is not re-pointed by a resource.
@export var monster_texture: Texture2D = null
@export var human_texture: Texture2D = null
## The key this floor's boss throws. §4: "Floor key -- one per boss,
## visually distinct." One sprite, tinted, rather than four sprites: the
## shape is the same lock on four floors.
@export var key_tint: Color = Color.WHITE


## The ledges as rectangles, so that a test and the builder agree about
## what `Vector3(x, y, w)` meant. Geometry out of the place that uses it,
## which is the same rule `health_pips.gd` and `guard_debug.gd` follow.
func ledge_rect(i: int) -> Rect2:
	var l := ledges[i]
	return Rect2(l.x - l.z * 0.5, l.y - LEDGE_H * 0.5, l.z, LEDGE_H)


const LEDGE_H := 24.0
