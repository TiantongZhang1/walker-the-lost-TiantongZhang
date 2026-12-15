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
## [b]Two weapons, and §7.3 is [decided] that they are options rather than
## upgrades:[/b] "They are not strictly upgrades; they are options, so a
## player can finish the game using the starting sword if they want to."
## The sword reaches 40 px and arrives on the frame it opens. The staff
## reaches about five times that and takes up to [member bolt_life_s] to
## get there, and the first ledge in the way stops it. Against VASHTI
## closing at 84 px/s the sword is the answer; against CALDER, who sees
## you from 128 px and walks at 40, the staff is.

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
## Drawn on `Rig/SwordArm/Blade`. The clip keys `Blade:visible` and this
## never touches that — only which picture is under it.
@export var texture: Texture2D = null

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
