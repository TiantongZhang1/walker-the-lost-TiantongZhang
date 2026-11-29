#!/usr/bin/env python3
"""Draw the three sprites the floor's ending needs. Written by code, here.

    python -I tools/make_exit_sprites.py

Three subjects, one script, because all of them exist to serve one beat and
they have to agree with each other about a palette:

    guard_human.png                 the purified form of the thing you beat
    floor_key.png                   what it leaves behind
    door_locked.png / door_open.png what the key is for

**Why a third sprite script.** `make_sprites.py` owns the player's sheet and
`make_guard_sprite.py` owns one 16 x 28 figure; neither has anything to say
about a door. The rule so far has been one script per subject because they
diff better, and this is the third subject.

**The palette is the GDD's, not this room's.** The design document gives
floor 01 three hex values -- base #0e1a20, mid #16303a, accent #2d6b74 --
and says the key is "visually distinct per floor". So the floor's accent
teal is the only saturated colour on the door and the only saturated colour
on the key, and it is what will tell a player standing on floor 2 that the
key in their hand is the wrong one. Nothing else in this room is that
colour.

**Why the human form is drawn to the guard's own measurements.** It is a
texture swap on the SAME `Sprite2D`: the node does not move, the collision
box does not change, nothing re-parents. So the feet have to land on the
same row (27) and the ink has to stay inside the same 10 px collision box.
Both are asserted below. Get either wrong and the figure jumps the instant
it is purified -- which is the one moment in this game nobody should be
looking away from.
"""
from __future__ import annotations

import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "godot/assets/sprites"

# The design document, floor 01 "Flooded": base / mid / accent.
BASE = (0x0E, 0x1A, 0x20, 255)
MID = (0x16, 0x30, 0x3A, 255)
ACCENT = (0x2D, 0x6B, 0x74, 255)

# The human under the armour. Warm, like the guard was -- it is the same
# person -- but unlit and unsaturated, because the miasma is what was
# making him burn.
SKIN = (0xC8, 0xA2, 0x82, 255)
SKIN_DK = (0x9A, 0x79, 0x60, 255)
HAIR = (0x3A, 0x2B, 0x24, 255)
CLOTH = (0x6B, 0x63, 0x5A, 255)
CLOTH_DK = (0x4A, 0x44, 0x3E, 255)
BOOT = (0x2E, 0x22, 0x20, 255)

# The door.
SLAB = (0x3A, 0x2A, 0x22, 255)
SLAB_DK = (0x24, 0x1A, 0x16, 255)
IRON = (0x5E, 0x64, 0x72, 255)
VOID = (0x07, 0x0D, 0x10, 255)

# The key.
BRASS = (0xC6, 0x96, 0x60, 255)
BRASS_DK = (0x8A, 0x66, 0x3E, 255)

GUARD_W, GUARD_H = 16, 28
GUARD_FEET_ROW = 27      # make_guard_sprite.py asserts the same number
GUARD_INK_MIN, GUARD_INK_MAX = 3, 12

KEY_W, KEY_H = 11, 7
DOOR_W, DOOR_H = 28, 44


def box(img, x0, y0, x1, y1, colour) -> None:
	"""Inclusive, because every number below was counted off a grid."""
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			img.putpixel((x, y), colour)


def ink_bounds(img):
	w, h = img.size
	px = [(x, y) for y in range(h) for x in range(w)
		  if img.getpixel((x, y))[3] > 0]
	xs = [p[0] for p in px]
	ys = [p[1] for p in px]
	return min(xs), max(xs), min(ys), max(ys)


# --------------------------------------------------------------------- 1/3

def guard_human() -> Image.Image:
	"""The same figure with the plate gone and the red eye gone.

	The silhouette is deliberately the guard's, a pixel narrower everywhere
	the armour was: a player has to read this as *that thing, afterwards*,
	not as a new character who walked in.
	"""
	img = Image.new("RGBA", (GUARD_W, GUARD_H), (0, 0, 0, 0))

	box(img, 6, 3, 9, 8, SKIN)            # the head the helm was hiding
	box(img, 5, 2, 10, 4, HAIR)
	box(img, 6, 8, 9, 8, SKIN_DK)         # jaw shadow
	box(img, 9, 5, 9, 5, HAIR)            # the eye: dark, open, ordinary
	box(img, 6, 9, 9, 9, SKIN_DK)         # neck

	box(img, 5, 10, 10, 19, CLOTH)        # the undertunic the plate covered
	box(img, 5, 10, 10, 10, CLOTH_DK)     # its shoulder line
	box(img, 7, 12, 8, 19, CLOTH_DK)      # a fold, where the seam used to be
	box(img, 4, 11, 4, 16, SKIN_DK)       # the arm behind
	box(img, 11, 11, 11, 16, SKIN)        # the arm in front

	box(img, 5, 20, 7, 25, CLOTH_DK)      # legs
	box(img, 8, 20, 10, 25, CLOTH)
	box(img, 5, 26, 7, GUARD_FEET_ROW, BOOT)
	box(img, 8, 26, 10, GUARD_FEET_ROW, BOOT)

	x0, x1, _y0, y1 = ink_bounds(img)
	assert y1 == GUARD_FEET_ROW, (
		"the human form's feet are on row %d, not %d. This is a texture swap "
		"on the guard's own Sprite2D -- a different feet row makes the figure "
		"jump the instant it is purified." % (y1, GUARD_FEET_ROW))
	assert GUARD_INK_MIN <= x0 and x1 <= GUARD_INK_MAX, (
		"the human form is %d..%d px wide, outside the guard's %d..%d. The "
		"collision box does not change when the texture does."
		% (x0, x1, GUARD_INK_MIN, GUARD_INK_MAX))
	assert x1 - x0 < GUARD_INK_MAX - GUARD_INK_MIN, (
		"the human form is as wide as the armoured one. Taking the plate off "
		"has to make the silhouette narrower or the swap does not read.")
	return img


# --------------------------------------------------------------------- 2/3

def floor_key() -> Image.Image:
	"""Floor one's key. The teal is the floor, and that is the whole point.

	The design document, §4: "Floor key -- one per boss, visually distinct
	per floor." Brass is what every key in the game is made of; the stone
	set into the bow is floor 01's accent.
	"""
	img = Image.new("RGBA", (KEY_W, KEY_H), (0, 0, 0, 0))

	box(img, 0, 1, 4, 5, BRASS)           # the bow
	box(img, 1, 2, 3, 4, (0, 0, 0, 0))    # hollowed
	box(img, 2, 3, 2, 3, ACCENT)          # the floor's stone, set in it
	box(img, 0, 5, 4, 5, BRASS_DK)        # its underside

	box(img, 5, 3, 10, 3, BRASS)          # the shaft
	box(img, 5, 4, 10, 4, BRASS_DK)

	box(img, 8, 5, 8, 6, BRASS)           # two teeth
	box(img, 10, 5, 10, 6, BRASS)

	x0, x1, y0, y1 = ink_bounds(img)
	assert (x0, y0, x1, y1) == (0, 1, KEY_W - 1, KEY_H - 1), (
		"the key's ink is x %d..%d, y %d..%d; it is placed by its centre and "
		"slack on one side lands it off-centre." % (x0, x1, y0, y1))
	assert img.getpixel((2, 3)) == ACCENT, (
		"the floor's accent is not in the key's bow. That one pixel is the "
		"only thing that makes this floor ONE's key.")
	return img


# --------------------------------------------------------------------- 3/3

def door(open_: bool) -> Image.Image:
	"""The floor's exit, locked or open. One arch, two openings.

	Drawn as one frame in two states rather than as two sprites, so
	unlocking cannot move the doorway: only what is inside it changes, and
	`main()` asserts that by comparing the two images column by column.
	"""
	img = Image.new("RGBA", (DOOR_W, DOOR_H), (0, 0, 0, 0))

	box(img, 0, 0, DOOR_W - 1, 5, MID)            # lintel
	box(img, 0, 0, DOOR_W - 1, 1, BASE)           # its top shadow
	box(img, 0, 6, 4, DOOR_H - 1, MID)            # left jamb
	box(img, 23, 6, DOOR_W - 1, DOOR_H - 1, MID)  # right jamb
	box(img, 4, 6, 4, DOOR_H - 1, BASE)           # the inner edges, in shadow
	box(img, 23, 6, 23, DOOR_H - 1, BASE)

	if open_:
		box(img, 5, 6, 22, DOOR_H - 1, VOID)      # the way down
		box(img, 5, 40, 22, 41, BASE)             # one step, catching light
		box(img, 5, 42, 22, DOOR_H - 1, ACCENT)
	else:
		box(img, 5, 6, 22, DOOR_H - 1, SLAB)      # the slab
		box(img, 5, 6, 22, 7, SLAB_DK)
		box(img, 13, 6, 13, DOOR_H - 1, SLAB_DK)  # the seam between planks
		box(img, 5, 14, 22, 15, IRON)             # two bands
		box(img, 5, 31, 22, 32, IRON)
		box(img, 12, 22, 15, 25, BASE)            # the keyhole
		box(img, 13, 23, 14, 24, ACCENT)          # lit in the floor's colour

	x0, x1, y0, y1 = ink_bounds(img)
	assert (x0, y0, x1, y1) == (0, 0, DOOR_W - 1, DOOR_H - 1), (
		"the door's ink is x %d..%d, y %d..%d, not the full %d x %d frame. "
		"Both states are placed by the same node and slack in one of them "
		"moves the doorway when it unlocks."
		% (x0, x1, y0, y1, DOOR_W, DOOR_H))
	return img


def main() -> int:
	OUT.mkdir(parents=True, exist_ok=True)
	made = [
		("guard_human.png", guard_human()),
		("floor_key.png", floor_key()),
		("door_locked.png", door(False)),
		("door_open.png", door(True)),
	]

	locked = made[2][1]
	opened = made[3][1]
	frame_x = list(range(0, 5)) + list(range(23, DOOR_W))
	for y in range(DOOR_H):
		for x in frame_x:
			assert locked.getpixel((x, y)) == opened.getpixel((x, y)), (
				"the door's frame differs at (%d, %d) between locked and "
				"open. Only the opening may change." % (x, y))

	for name, img in made:
		img.save(OUT / name)
		x0, x1, y0, y1 = ink_bounds(img)
		print("wrote %-16s %2d x %2d   ink x %d..%d  y %d..%d"
			  % (name, img.size[0], img.size[1], x0, x1, y0, y1))
	return 0


if __name__ == "__main__":
	raise SystemExit(main())
