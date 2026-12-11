#!/usr/bin/env python3
"""Draw the chest and the two things it spits out. Written by code, here.

    python -I tools/make_chest_sprites.py

    chest_closed.png / chest_open.png   20 x 16, the same body under two lids
    coin.png                            7 x 7
    flask.png                           7 x 10

**Why a fourth sprite script.** One script per subject, which is the rule
`make_exit_sprites.py` wrote down and the reason is that they diff better.
This is the fourth subject after the player's sheet, the guard and the door.

**The palette is still the GDD's floor 01.** Base #0e1a20, mid #16303a,
accent #2d6b74, and the brass the key is drawn in. The coin is that same
brass on purpose: the key and the coin are both *things a floor gives you*,
and a player who has learned that brass means "pick this up" has learned it
once. The flask is the floor's accent teal, which is the only other
saturated colour in the room.

**The lid is the only thing that moves.** `chest.gd` swaps the texture on
one `Sprite2D` that does not move, exactly as `guard.gd` swaps the guard
for the human. So the two chest images must be identical from the body line
down -- `main()` compares them row by row and asserts it -- and the lock
rides on the LID rather than on the body, so that opening the chest takes
the lock with it instead of leaving a locked-looking plate on an open box.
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

# The same wood and iron the door is made of -- they are furniture from the
# same room and a chest in a different timber would read as imported.
SLAB = (0x3A, 0x2A, 0x22, 255)
SLAB_LT = (0x4E, 0x3A, 0x2E, 255)
SLAB_DK = (0x24, 0x1A, 0x16, 255)
IRON = (0x5E, 0x64, 0x72, 255)
IRON_DK = (0x3C, 0x41, 0x4C, 255)
VOID = (0x07, 0x0D, 0x10, 255)

# The key's brass, unchanged, for the reason in the docstring above.
BRASS = (0xC6, 0x96, 0x60, 255)
BRASS_DK = (0x8A, 0x66, 0x3E, 255)

# The flask: glass over the floor's own accent.
GLASS = (0x8E, 0xA8, 0xAE, 255)
CORK = (0x7A, 0x5E, 0x40, 255)

CHEST_W, CHEST_H = 20, 16
## Rows BODY_ROW..CHEST_H-1 are the body and must be identical in both
## images; rows above it are the lid and are the only thing allowed to
## differ. Asserted in `main()`.
BODY_ROW = 6

COIN_W, COIN_H = 7, 7
FLASK_W, FLASK_H = 7, 10


def box(img, x0, y0, x1, y1, colour) -> None:
	"""Inclusive both ends, because every coordinate in this file is a pixel
	a human counted rather than a range a loop produced."""
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			img.putpixel((x, y), colour)


def ink_bounds(img):
	"""(x_min, x_max, y_min, y_max) over non-transparent pixels."""
	xs, ys = [], []
	for y in range(img.height):
		for x in range(img.width):
			if img.getpixel((x, y))[3] != 0:
				xs.append(x)
				ys.append(y)
	assert xs, "nothing was drawn"
	return min(xs), max(xs), min(ys), max(ys)


def chest_body(img) -> None:
	"""Everything from the body line down. Called by BOTH chests with no
	argument that could make them differ -- that is the point."""
	box(img, 1, BODY_ROW, 18, 15, SLAB)
	box(img, 1, BODY_ROW, 18, BODY_ROW, SLAB_LT)       # lit top edge
	box(img, 1, 15, 18, 15, SLAB_DK)                   # the shadow it sits in
	box(img, 0, BODY_ROW + 1, 0, 14, SLAB_DK)          # left corner post
	box(img, 19, BODY_ROW + 1, 19, 14, SLAB_DK)        # right corner post
	# Two iron bands down the face, which is what tells a 20 px wide brown
	# rectangle apart from a crate at this size.
	box(img, 4, BODY_ROW, 5, 15, IRON_DK)
	box(img, 4, BODY_ROW, 4, 15, IRON)
	box(img, 14, BODY_ROW, 15, 15, IRON_DK)
	box(img, 14, BODY_ROW, 14, 15, IRON)


def lock(img, y0: int) -> None:
	"""The brass lock plate, drawn at whatever height the lid is at."""
	box(img, 8, y0, 11, y0 + 2, BRASS_DK)
	box(img, 8, y0, 11, y0, BRASS)
	img.putpixel((9, y0 + 1), ACCENT)      # the floor's colour, on the lock
	img.putpixel((10, y0 + 1), ACCENT)


def chest_closed() -> Image.Image:
	img = Image.new("RGBA", (CHEST_W, CHEST_H), (0, 0, 0, 0))
	# The lid: a curved slab sitting straight down on the body.
	box(img, 2, 2, 17, 5, SLAB)
	box(img, 1, 3, 18, 5, SLAB)
	box(img, 3, 1, 16, 1, SLAB_LT)
	box(img, 2, 2, 17, 2, SLAB_LT)
	box(img, 4, 2, 5, 5, IRON_DK)
	box(img, 14, 2, 15, 5, IRON_DK)
	lock(img, 3)
	chest_body(img)
	return img


def chest_open() -> Image.Image:
	img = Image.new("RGBA", (CHEST_W, CHEST_H), (0, 0, 0, 0))
	# The lid thrown back: the same slab, flattened and pushed up and left,
	# so the eye reads one object rotating rather than two objects.
	box(img, 0, 0, 15, 2, SLAB)
	box(img, 0, 0, 15, 0, SLAB_LT)
	box(img, 3, 0, 4, 2, IRON_DK)
	box(img, 12, 0, 13, 2, IRON_DK)
	lock(img, 0)
	# What the lid was covering. Dark, with one accent glint so the open
	# chest is not simply a hole.
	box(img, 1, 3, 18, 5, VOID)
	box(img, 1, 3, 18, 3, SLAB_DK)
	img.putpixel((9, 4), ACCENT)
	img.putpixel((13, 5), ACCENT)
	chest_body(img)
	return img


## A 7 px disc, one (x_min, x_max) per row. Written out rather than
## computed from a radius, because the first version of this coin WAS
## computed -- two nested boxes with the corners knocked off -- and at 7 px
## it read as a sack. A circle this small is a shape somebody has to choose
## row by row; there is no radius that produces it.
COIN_ROWS = [(2, 4), (1, 5), (0, 6), (0, 6), (0, 6), (1, 5), (2, 4)]


def coin() -> Image.Image:
	"""A brass disc, lit from the upper left."""
	img = Image.new("RGBA", (COIN_W, COIN_H), (0, 0, 0, 0))
	for y, (x0, x1) in enumerate(COIN_ROWS):
		box(img, x0, y, x1, y, BRASS_DK)                 # rim, all the way round
		if x1 - x0 >= 2:
			box(img, x0 + 1, y, x1 - 1, y, BRASS)        # the face inside it
	# The shaded side: one pixel in from the rim on the lower right only,
	# which is what makes a flat disc look like a struck coin.
	for y, (x0, x1) in enumerate(COIN_ROWS):
		if y >= 4 and x1 - x0 >= 2:
			img.putpixel((x1 - 1, y), BRASS_DK)
	img.putpixel((2, 1), (0xE8, 0xC4, 0x92, 255))        # the highlight
	return img


def flask() -> Image.Image:
	"""Glass over the floor's accent, corked. Narrower than the coin is
	wide so the two never read as the same object in flight."""
	img = Image.new("RGBA", (FLASK_W, FLASK_H), (0, 0, 0, 0))
	box(img, 2, 0, 4, 1, CORK)
	box(img, 2, 2, 4, 3, GLASS)            # the neck
	box(img, 1, 4, 5, 9, GLASS)            # the belly
	box(img, 2, 5, 4, 8, ACCENT)           # what is in it
	img.putpixel((1, 5), (0xC8, 0xDC, 0xE0, 255))      # glass highlight
	return img


def main() -> int:
	OUT.mkdir(parents=True, exist_ok=True)
	closed = chest_closed()
	opened = chest_open()

	# The texture swap must not move the chest. Same lesson as the guard's
	# human form: the node does not move, so the image may not either.
	same, differ = 0, 0
	for y in range(BODY_ROW, CHEST_H):
		for x in range(CHEST_W):
			assert closed.getpixel((x, y)) == opened.getpixel((x, y)), (
				"the body differs at %d,%d -- the chest would jump when it "
				"opens" % (x, y))
			same += 1
	for y in range(BODY_ROW):
		for x in range(CHEST_W):
			if closed.getpixel((x, y)) != opened.getpixel((x, y)):
				differ += 1
	assert differ > 0, "the two chests are the same picture"

	# The lock rides the lid: it is above the body line in both.
	for img, name in ((closed, "closed"), (opened, "open")):
		found = [(x, y) for y in range(img.height) for x in range(img.width)
			if img.getpixel((x, y)) in (BRASS, BRASS_DK)]
		assert found, "%s chest has no lock" % name
		assert max(y for _, y in found) < BODY_ROW, (
			"%s chest's lock is on the body, so opening it would leave a "
			"locked plate on an open box" % name)

	c = coin()
	f = flask()
	assert c.width < CHEST_W and c.height < CHEST_H, "the coin is not loot-sized"
	assert f.width < CHEST_W and f.height < CHEST_H, "the flask is not loot-sized"
	assert any(f.getpixel((x, y)) == ACCENT
		for y in range(f.height) for x in range(f.width)), (
		"the flask is not in the floor's colour")

	for img, name in ((closed, "chest_closed"), (opened, "chest_open"),
			(c, "coin"), (f, "flask")):
		img.save(OUT / ("%s.png" % name))
		x0, x1, y0, y1 = ink_bounds(img)
		print("wrote %-14s %2d x %2d  ink x %d..%d y %d..%d"
			% (name + ".png", img.width, img.height, x0, x1, y0, y1))
	print("chest: %d body pixels identical, %d lid pixels differ" % (same, differ))
	return 0


if __name__ == "__main__":
	raise SystemExit(main())
