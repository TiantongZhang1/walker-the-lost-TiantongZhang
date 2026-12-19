class_name Weapon
extends Resource

## One thing the player can be holding.
##
## [b]A weapon changes what a swing DOES. It never changes the swing.[/b]
## The clip is 18 frames at 30 fps with `Hitbox:monitoring` true from
## 0.200 s to 0.333 s, and `CLAUDE.md` makes that A7's deliverable and the
## clip the one authority over that property. So every weapon here plays
## the same animation on the same frames, and what differs is what happens
## on the frame the window opens: the blade connects, or a bolt leaves the
## staff. `test_swing_clip.gd`'s 79 checks and `test_swing_edges.gd`'s 67
## are untouched by any weapon this file can describe, and that is the
## point of describing them here rather than in a second state.
##
## [b]Two LINES, and §7.3 is [decided] that they are options rather than
## upgrades:[/b] "They are not strictly upgrades; they are options, so a
## player can finish the game using the starting sword if they want to."
## The sword reaches 40 px and arrives on the frame it opens. The staff
## reaches about five times that and takes up to [member bolt_life_s] to
## get there, and the first ledge in the way stops it. Against VASHTI
## closing at 84 px/s the sword is the answer; against CALDER, who sees
## you from 128 px and walks at 40, the staff is.
##
## [b]A10 run 20: the sword line has three blades on it, and that is the
## author overruling §7.3's second half.[/b] The blacksmith reforges it
## once after floor one and once after floor three. **A tier is not an
## id** -- all three carry `id = "sword"`, so the save file still holds
## the LINE the player chose and the rack works out the blade from the
## roster. See `weapon_rack.gd`; the §7.3 sentence that survives intact is
## the first half, because the staff is still there and still unreforged.

enum Kind {
	## Connects through `Player/Hitbox`, which the clip opens.
	BLADE,
	## Spawns a projectile on the frame the clip opens that window, and
	## the hitbox itself stays inert.
	BOLT,
}

## Stable across saves: this is what goes in the file, never the index,
## because an index renumbers the day a third weapon is inserted.
@export var id: String = "sword"
## What the blacksmith calls it. Capitals, like every other line in the
## hall.
@export var display_name: String = "THE SWORD"
@export var kind: Kind = Kind.BLADE
## How long the drawn blade is, in pixels, which is also the height of
## [member texture].
##
## [b]One number, two consumers.[/b] It is the picture AND it is what
## sizes `Player/Hitbox` -- §9.0.16 named "one number, two consumers" as
## this repository's recurring fault, and `Guard.fit_attack_to_reach` is
## the same move on the other side of the fight. A weapon that named its
## reach separately from its art would be a weapon whose box and blade
## drift the first time somebody redraws one of them.
##
## A weapon that draws no blade leaves it at [constant SHIPPED_BLADE_PX],
## which is the box `player.tscn` ships: the staff does not shorten your
## hitbox, it zeroes its mask.
@export var blade_px: float = SHIPPED_BLADE_PX
## Drawn on `Rig/SwordArm/Blade`. The clip keys `Blade:visible` and this
## never touches that — only which picture is under it.
@export var texture: Texture2D = null
## What the HUD shows, 16 x 16, from `tools/make_weapon_icons.py`.
##
## [b]It is a SECOND picture and it has to be.[/b] [member texture] is
## 3 px wide, because the rig holds the weapon upright in the hand; three
## pixels in the corner of the screen is a line, not an icon. So the icon
## is the same weapon drawn across its own square, in the same palette,
## and `make_weapon_icons.py` asserts the four of them are four different
## pictures -- an icon that cannot be told from the last one tells the
## player nothing, which is the whole job it has.
##
## Null is allowed and draws nothing. `hud.gd` hides the slot rather than
## showing a hole, for the reason the key and the gold lines are blank
## until they mean something.
@export var icon: Texture2D = null

@export_group("bolt")
@export var bolt_scene: PackedScene = null
## px/s. 180 is under the player's own 96 x 2, so walking after your own
## bolt never overtakes it, and over the guard's 56 so it closes on
## anything that walks.
@export var bolt_speed: float = 180.0
## Seconds before it gives up. 1.2 s x 180 px/s is 216 px of reach --
## five and a bit times the sword's 40, and a third of the 640 px the
## camera shows, so it is long range and not screen-clearing.
@export var bolt_life_s: float = 1.2
@export var bolt_damage: int = 1
## Where it leaves the staff, relative to the player's origin and before
## facing is applied. y -4 is the hitbox's own row, so a bolt flies at the
## height the sword already swings at.
@export var muzzle: Vector2 = Vector2(14.0, -4.0)


## True if this weapon reaches through `Hitbox`. The one place anything
## asks, so that adding a third kind is one match statement and not a
## search for `== Kind.BLADE`.
func uses_hitbox() -> bool:
	return kind == Kind.BLADE


## True if the frame the window opens spawns something.
##
## [b]This is a separate question from [method uses_hitbox], and run 20 is
## why.[/b] Until the keen blade existed the two were the same question
## asked backwards -- a BOLT threw something and a BLADE did not -- and
## `player.gd` asked `not uses_hitbox()` before firing. The keen sword
## does both: the steel still connects and the cut still leaves it. So the
## two questions are separated, and the staff's answers are unchanged.
func has_bolt() -> bool:
	return bolt_scene != null


## `player.tscn`'s own geometry, which every blade is measured against.
##
## The `Hitbox` ships 32 x 20 at x +19, so it spans **+3 .. +35** against a
## 26 px blade. §9.0.5 recorded both ends: the near edge "does not move, so
## the swing gains nothing behind it", and the far edge "stops 3.6 px short
## of the tip". A longer blade swings a longer arc, so the far edge follows
## it **by ratio** rather than by a second number somebody has to keep in
## step -- and at 26 px the ratio reproduces +35 exactly, which is how this
## change is proved harmless rather than argued harmless.
const SHIPPED_BLADE_PX := 26.0
const SHIPPED_BOX_FAR := 35.0
const BOX_NEAR := 3.0


## How far in front of the player this weapon's hitbox reaches.
static func box_far_for(blade: float) -> float:
	return blade * SHIPPED_BOX_FAR / SHIPPED_BLADE_PX


## This weapon's far edge.
func box_far() -> float:
	return box_far_for(blade_px)
