#!/usr/bin/env python3
"""Draw the guard's sprite. Written by code, in this repository.

    python -I tools/make_guard_sprite.py

A separate file from `tools/make_sprites.py` on purpose: that script owns the
player's sheet, asserts two named prediction pixels and asserts that the
GPT-6 poses are cut losslessly, and none of that has anything to do with a
16 x 28 guard. Two scripts with one job each diff better than one with two.

**Why the guard is drawn and not generated.** Assignment 2's rules apply to
any generated asset and `teach/` has to carry a licence a learner can use.
A figure made of rectangles in this room's own palette is mine outright,
needs no attribution chain, and is the same provenance as the room's tiles
(`godot/tools/write_textures.gd`) and the blade (`tools/make_sprites.py`).

**Why it does not look like the player.** The player is cold — hooded, cyan
visor, purple scarf. The guard is warm: rust plate and a single red eye. A
reader of a 4K frame has to be able to tell which figure the behaviour tree
is driving, and in a 640 x 360 room at 28 px tall, hue is the only channel
with room to say it.
"""
from __future__ import annotations

import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "godot/assets/sprites/guard.png"

W, H = 16, 28

# The room's own range: it is lit by torch pools over a #16242B floor, so a
# figure reads by being warmer than the wall rather than brighter than it.
PLATE_DARK = (74, 44, 38, 255)
PLATE = (116, 68, 54, 255)
PLATE_LIT = (154, 94, 70, 255)
TRIM = (198, 150, 96, 255)
EYE = (214, 60, 47, 255)
BOOT = (46, 34, 32, 255)

FEET_ROW = 27  # the lowest inked row, asserted below


def box(img, x0, y0, x1, y1, colour) -> None:
	"""Inclusive, because every number below was counted off a grid."""
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			img.putpixel((x, y), colour)


def main() -> int:
	img = Image.new("RGBA", (W, H), (0, 0, 0, 0))

	box(img, 5, 2, 10, 8, PLATE)          # helm
	box(img, 5, 2, 10, 3, PLATE_DARK)     # its brow
	box(img, 6, 9, 9, 9, PLATE_DARK)      # the gap under it
	box(img, 11, 5, 11, 6, EYE)           # the eye, facing right
	box(img, 10, 5, 10, 6, PLATE_DARK)

	box(img, 4, 10, 11, 19, PLATE)        # cuirass
	box(img, 4, 10, 11, 11, PLATE_LIT)    # pauldrons catch the torch
	box(img, 7, 12, 8, 19, TRIM)          # the centre seam
	box(img, 3, 11, 3, 15, PLATE_DARK)    # the arm behind
	box(img, 12, 11, 12, 15, PLATE)       # the arm in front

	box(img, 5, 20, 7, 25, PLATE_DARK)    # legs
	box(img, 8, 20, 10, 25, PLATE)
	box(img, 4, 26, 7, FEET_ROW, BOOT)    # boots
	box(img, 8, 26, 11, FEET_ROW, BOOT)

	lowest = max(y for y in range(H) for x in range(W)
				 if img.getpixel((x, y))[3] > 0)
	assert lowest == FEET_ROW, (
		"the guard's feet are on row %d, not %d. The scene centres this "
		"sprite on a body whose underside is at y = +14 of a 28 px box, so "
		"moving the feet moves the figure off the floor." % (lowest, FEET_ROW))

	widest = [x for y in range(H) for x in range(W)
			  if img.getpixel((x, y))[3] > 0]
	assert min(widest) >= 3 and max(widest) <= 12, (
		"the guard is %d..%d px wide; the collision box is 10 px and a "
		"figure wider than its box reads as clipping into walls."
		% (min(widest), max(widest)))

	OUT.parent.mkdir(parents=True, exist_ok=True)
	img.save(OUT)
	print("wrote %s  %d x %d, feet on row %d, ink x %d..%d"
		  % (OUT.relative_to(ROOT), W, H, lowest, min(widest), max(widest)))
	return 0


if __name__ == "__main__":
	raise SystemExit(main())
