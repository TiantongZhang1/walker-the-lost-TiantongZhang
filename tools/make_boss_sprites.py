#!/usr/bin/env python3
"""Draw floors two, three and four's bosses, both forms.

    python -I tools/make_boss_sprites.py

Floor one's pair -- `guard.png` and `guard_human.png` -- is NOT written
here and is not touched. It is `tools/make_guard_sprite.py`'s and
`tools/make_exit_sprites.py`'s, its colours are quoted in A5's and A6's
measured predictions, and three suites compare against it. This script
adds six files beside it and takes none away.

**Why re-palette rather than redraw.** The design document, §7.4, says the
regular enemies are "reskinned and re-tuned across floors", and these four
are the same thing that happened to four people: one species of armour,
one miasma, four floors. The geometry is therefore floor one's geometry to
the pixel -- same helm, same cuirass, same feet row -- and what changes is
the palette and the one detail each floor's own hazard left on them.

That is also what makes the purification read. `guard.gd` swaps one
`Sprite2D` texture for another on the frame the last hit lands; a swap only
reads as *that thing, afterwards* if the silhouette barely moves. Every
assertion `make_exit_sprites.py` wrote for floor one is re-run here for all
three new pairs: feet on row 27, ink inside the collision box, and the
human form narrower than the armoured one.

**The names are [proposal].** OREN, VASHTI, CALDER, ISOLDE and their trades
are Claude's, not the author's -- the design document names nobody. See
`godot/features/dialogue/dialogue_lines.gd`, which holds the same four in
one array.
"""
from __future__ import annotations

import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "godot/assets/sprites"

W, H = 16, 28
FEET_ROW = 27
# The guard's collision box is 10 px. Floor one's ink spans 3..12 and
# nothing here may spill past it, because the box does not change when the
# texture does.
INK_MIN, INK_MAX = 3, 12


def box(img, x0, y0, x1, y1, colour) -> None:
	"""Inclusive, because every number below was counted off a grid."""
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			img.putpixel((x, y), colour)


def ink_bounds(img):
	px = [(x, y) for y in range(H) for x in range(W)
		  if img.getpixel((x, y))[3] > 0]
	xs = [p[0] for p in px]
	ys = [p[1] for p in px]
	return min(xs), max(xs), min(ys), max(ys)


def monster(plate_dark, plate, plate_lit, trim, eye, boot) -> Image.Image:
	"""Floor one's guard, to the pixel, in another floor's colours.

	Every box below is copied from `tools/make_guard_sprite.py`. It is
	duplicated rather than imported because that script owns floor one and
	must stay the one place floor one's figure is decided: an import would
	make a change there silently repaint three other floors.
	"""
	img = Image.new("RGBA", (W, H), (0, 0, 0, 0))

	box(img, 5, 2, 10, 8, plate)          # helm
	box(img, 5, 2, 10, 3, plate_dark)     # its brow
	box(img, 6, 9, 9, 9, plate_dark)      # the gap under it
	box(img, 11, 5, 11, 6, eye)           # the eye, facing right
	box(img, 10, 5, 10, 6, plate_dark)

	box(img, 4, 10, 11, 19, plate)        # cuirass
	box(img, 4, 10, 11, 11, plate_lit)    # pauldrons catch the light
	box(img, 7, 12, 8, 19, trim)          # the centre seam
	box(img, 3, 11, 3, 15, plate_dark)    # the arm behind
	box(img, 12, 11, 12, 15, plate)       # the arm in front

	box(img, 5, 20, 7, 25, plate_dark)    # legs
	box(img, 8, 20, 10, 25, plate)
	box(img, 4, 26, 7, FEET_ROW, boot)    # boots
	box(img, 8, 26, 11, FEET_ROW, boot)
	return img


def human(skin, skin_dk, hair, cloth, cloth_dk, boot, mark) -> Image.Image:
	"""The person the plate was hiding, one pixel narrower everywhere.

	`mark` is the single pixel pair that says which of them this is: the
	one thing the floor left on them. At 28 px there is room for exactly
	one such detail, so it is a colour and a place rather than an object.
	"""
	img = Image.new("RGBA", (W, H), (0, 0, 0, 0))

	box(img, 6, 3, 9, 8, skin)            # the head the helm was hiding
	box(img, 5, 2, 10, 4, hair)
	box(img, 6, 8, 9, 8, skin_dk)         # jaw shadow
	box(img, 9, 5, 9, 5, hair)            # the eye: dark, open, ordinary
	box(img, 6, 9, 9, 9, skin_dk)         # neck

	box(img, 5, 10, 10, 19, cloth)        # the undertunic the plate covered
	box(img, 5, 10, 10, 10, cloth_dk)     # its shoulder line
	box(img, 7, 12, 8, 19, cloth_dk)      # a fold, where the seam used to be
	box(img, 4, 11, 4, 16, skin_dk)       # the arm behind
	box(img, 11, 11, 11, 16, skin)        # the arm in front

	box(img, 5, 20, 7, 25, cloth_dk)      # legs
	box(img, 8, 20, 10, 25, cloth)
	box(img, 5, 26, 7, FEET_ROW, boot)
	box(img, 8, 26, 10, FEET_ROW, boot)

	box(img, 10, 12, 10, 14, mark)        # what the floor left on them
	return img


# --------------------------------------------------------------------- the
# three floors, each in its own §7.4 palette. Floor one is not here.

BOSSES = {
	# 02 Lava -- base #14090a, mid #2a1210, accent #ff7a1e. Basalt plate
	# with the heat still in the seams.
	2: dict(
		monster=dict(
			plate_dark=(0x1A, 0x10, 0x0E, 255), plate=(0x3A, 0x24, 0x1E, 255),
			plate_lit=(0x5E, 0x38, 0x24, 255), trim=(0xFF, 0x7A, 0x1E, 255),
			eye=(0xFF, 0xC0, 0x4A, 255), boot=(0x14, 0x0C, 0x0A, 255)),
		human=dict(
			skin=(0xC0, 0x95, 0x76, 255), skin_dk=(0x8E, 0x6C, 0x55, 255),
			hair=(0x24, 0x1A, 0x16, 255), cloth=(0x6E, 0x5A, 0x4C, 255),
			cloth_dk=(0x4A, 0x3C, 0x32, 255), boot=(0x26, 0x1C, 0x18, 255),
			mark=(0xFF, 0x7A, 0x1E, 255)),   # the burn she came up with
	),
	# 03 Ruined Churches -- base #1a1a22, mid #2b2a33, accent #9b6ad0.
	# Stone-grey plate, and the eye is the broken glass.
	3: dict(
		monster=dict(
			plate_dark=(0x24, 0x22, 0x2C, 255), plate=(0x45, 0x42, 0x50, 255),
			plate_lit=(0x63, 0x5E, 0x72, 255), trim=(0xE6, 0xB4, 0x5A, 255),
			eye=(0x9B, 0x6A, 0xD0, 255), boot=(0x1A, 0x18, 0x20, 255)),
		human=dict(
			skin=(0xBE, 0x9C, 0x84, 255), skin_dk=(0x8C, 0x72, 0x60, 255),
			hair=(0x6E, 0x6A, 0x72, 255), cloth=(0x5A, 0x56, 0x68, 255),
			cloth_dk=(0x3C, 0x3A, 0x48, 255), boot=(0x24, 0x22, 0x2C, 255),
			mark=(0xE6, 0xB4, 0x5A, 255)),   # the bell-rope's brass
	),
	# 04 Temple -- base #1d1c26, mid #3a3545, accent #d9cfb4 / #ffe9ad.
	# Gold plate. The brightest thing in the game is the last thing in it.
	4: dict(
		monster=dict(
			plate_dark=(0x6A, 0x56, 0x30, 255), plate=(0xA8, 0x8A, 0x4E, 255),
			plate_lit=(0xD9, 0xB8, 0x72, 255), trim=(0xFF, 0xE9, 0xAD, 255),
			eye=(0xFF, 0xF4, 0xD2, 255), boot=(0x46, 0x3A, 0x24, 255)),
		human=dict(
			skin=(0xCE, 0xAA, 0x8C, 255), skin_dk=(0x9E, 0x80, 0x68, 255),
			hair=(0xC8, 0xBE, 0xA6, 255), cloth=(0xA6, 0x9E, 0x86, 255),
			cloth_dk=(0x74, 0x6E, 0x5C, 255), boot=(0x3A, 0x35, 0x2C, 255),
			mark=(0xFF, 0xE9, 0xAD, 255)),   # the stole he never took off
	),
}

NAMES = {2: "VASHTI, the digger", 3: "CALDER, the bellringer",
		 4: "ISOLDE, the priest"}


def main() -> int:
	OUT.mkdir(parents=True, exist_ok=True)

	reference = OUT / "guard.png"
	assert reference.exists(), (
		"guard.png is missing; run tools/make_guard_sprite.py first. These "
		"three are measured against floor one, not against each other.")
	base = Image.open(reference).convert("RGBA")
	b_x0, b_x1, _b_y0, b_y1 = ink_bounds(base)

	written = []
	for floor, parts in sorted(BOSSES.items()):
		mon = monster(**parts["monster"])
		hum = human(**parts["human"])

		m_x0, m_x1, _m_y0, m_y1 = ink_bounds(mon)
		h_x0, h_x1, _h_y0, h_y1 = ink_bounds(hum)

		assert (m_x0, m_x1, m_y1) == (b_x0, b_x1, b_y1), (
			"floor %d's monster is %d..%d wide ending on row %d; floor one's "
			"is %d..%d ending on row %d. These share a collision box and a "
			"patrol, so a different silhouette is a different hitbox."
			% (floor, m_x0, m_x1, m_y1, b_x0, b_x1, b_y1))
		assert m_y1 == FEET_ROW and h_y1 == FEET_ROW, (
			"floor %d's feet are on rows %d and %d, not %d. The scene "
			"centres this sprite on a body whose underside is at y = +14 "
			"of a 28 px box." % (floor, m_y1, h_y1, FEET_ROW))
		assert INK_MIN <= h_x0 and h_x1 <= INK_MAX, (
			"floor %d's human form is %d..%d px wide, outside %d..%d."
			% (floor, h_x0, h_x1, INK_MIN, INK_MAX))
		assert h_x1 - h_x0 < m_x1 - m_x0, (
			"floor %d's human form is as wide as its armoured one. Taking "
			"the plate off has to make the silhouette narrower or the swap "
			"does not read." % floor)

		mon.save(OUT / ("boss_%02d.png" % floor))
		hum.save(OUT / ("boss_human_%02d.png" % floor))
		written.append((floor, m_x0, m_x1, h_x0, h_x1))

	# The four of them must be four different pictures, which an eye would
	# catch and a careless palette edit would not.
	humans = [Image.open(OUT / "guard_human.png").convert("RGBA").tobytes()]
	for floor in sorted(BOSSES):
		humans.append(
			Image.open(OUT / ("boss_human_%02d.png" % floor))
			.convert("RGBA").tobytes())
	assert len(set(humans)) == 4, (
		"two of the four predecessors are the same picture. The Shrine "
		"stands all four in one room with one camera.")

	for floor, m0, m1, h0, h1 in written:
		print("wrote boss_%02d.png + boss_human_%02d.png   %-22s "
			  "monster ink %d..%d, human ink %d..%d"
			  % (floor, floor, NAMES[floor], m0, m1, h0, h1))
	print("four predecessors, four different pictures, all feet on row %d"
		  % FEET_ROW)
	return 0


if __name__ == "__main__":
	raise SystemExit(main())
