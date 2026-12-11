#!/usr/bin/env python3
"""Draw the hall and the people standing in it. Written by code, here.

    python -I tools/make_shrine_sprites.py

    goddess.png / blacksmith.png / merchant.png   16 x 28, the three who
                                                  are already there
    outline.png                                   16 x 28, a reserved place
    altar.png                                     24 x 20, the light source

**Why these five.** The design document, §7.1: "The Shrine starts with
three people and four grey outlines." §2: "Four silhouettes are ghosted
into the hall from the first minute of the game, so the player can see how
many are still missing before they know who any of them are." And §8: the
hall "is drawn from one fixed camera position that never changes for the
whole game, so the only thing that differs between visits is the number of
people standing in it."

So the room IS the progress bar -- §2 again, [decided]: "the game has two
progress bars and only one of them is in the UI... the invisible one is how
many people are standing in the room you come home to." Nothing here draws
a count, and `test_shrine.gd` asserts that nothing does.

**The palette is mine and it is labelled.** The document's palette table
gives four floors their three hex values each and gives the Shrine a
LIGHT -- "Warm, from the altar fire" -- and no numbers. These are
[proposal]: a warm near-black hall lit by one fire, which is the sentence
the table does give, turned into three colours.

**Everybody stands on row 27**, which is `make_exit_sprites.py`'s
`GUARD_FEET_ROW` and `make_guard_sprite.py`'s before that. Four scripts now
agree about where the floor is, and `main()` asserts it for every figure --
a hall where one person floats is a hall drawn by five scripts that never
spoke to each other.

**The outline has to be able to hold anybody.** When a predecessor is
rescued, their human sprite replaces the ghost on the same node, so the
ghost's silhouette must COVER theirs or the person appears to grow out of
it. `main()` loads `guard_human.png` -- the only rescuable person this game
has -- and checks it, column by column.
"""
from __future__ import annotations

import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "godot/assets/sprites"

# The Shrine. [proposal] -- see the docstring.
HALL = (0x1A, 0x14, 0x10, 255)
HALL_MID = (0x2E, 0x23, 0x18, 255)
FIRE = (0xE0, 0xA4, 0x4C, 255)
FIRE_DK = (0x9A, 0x66, 0x28, 255)
EMBER = (0xFF, 0xE2, 0x9B, 255)
STONE = (0x4A, 0x44, 0x3C, 255)
STONE_DK = (0x2C, 0x28, 0x22, 255)

# A reserved place. Grey, and translucent, because it is not a person yet.
OUTLINE = (0x50, 0x55, 0x5E, 150)

# The three who are already there.
SKIN = (0xC8, 0xA2, 0x82, 255)
SKIN_DK = (0x9A, 0x79, 0x60, 255)
ROBE = (0xD6, 0xD2, 0xC4, 255)
ROBE_DK = (0xA8, 0xA4, 0x96, 255)
HALO = (0xF2, 0xDC, 0xA4, 255)
APRON = (0x53, 0x3A, 0x2A, 255)
APRON_DK = (0x38, 0x26, 0x1C, 255)
IRON = (0x5E, 0x64, 0x72, 255)
CLOAK = (0x3E, 0x4A, 0x5C, 255)
CLOAK_DK = (0x2A, 0x33, 0x42, 255)
PACK = (0x6B, 0x5A, 0x3E, 255)
HAIR = (0x3A, 0x2B, 0x24, 255)
BOOT = (0x2E, 0x22, 0x20, 255)

W, H = 16, 28
## The floor line every figure in this project stands on. Four scripts now
## carry this number and all four assert it.
FEET_ROW = 27

ALTAR_W, ALTAR_H = 24, 20


def box(img, x0, y0, x1, y1, colour) -> None:
	"""Inclusive both ends, because every coordinate in this file is a pixel
	a human counted rather than a range a loop produced."""
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			img.putpixel((x, y), colour)


def ink_bounds(img):
	xs, ys = [], []
	for y in range(img.height):
		for x in range(img.width):
			if img.getpixel((x, y))[3] != 0:
				xs.append(x)
				ys.append(y)
	assert xs, "nothing was drawn"
	return min(xs), max(xs), min(ys), max(ys)


def goddess() -> Image.Image:
	"""Robed to the floor, so she has no gait and never will -- §5: "She
	does not come down with you and does not fight." """
	img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
	box(img, 5, 1, 10, 2, HALO)            # the mark, not a face
	box(img, 6, 3, 9, 8, SKIN)
	box(img, 6, 8, 9, 8, SKIN_DK)
	box(img, 5, 3, 5, 9, HALO)             # hair falling either side
	box(img, 10, 3, 10, 9, HALO)
	box(img, 6, 9, 9, 9, SKIN_DK)          # neck

	box(img, 4, 10, 11, FEET_ROW, ROBE)    # one fall of cloth, no legs
	box(img, 4, 10, 11, 10, ROBE_DK)       # the shoulder line
	box(img, 7, 12, 8, FEET_ROW, ROBE_DK)  # the centre fold
	box(img, 3, 14, 3, 24, ROBE_DK)        # the hem widening
	box(img, 12, 14, 12, 24, ROBE_DK)
	box(img, 3, 25, 12, FEET_ROW, ROBE_DK)
	box(img, 4, 12, 4, 18, SKIN_DK)        # hands, folded in front
	box(img, 11, 12, 11, 18, SKIN)
	return img


def blacksmith() -> Image.Image:
	"""Broad, aproned, one iron thing in hand. He spends gold (§5) and this
	game has nothing to spend it on, which `shrine.gd` says out loud."""
	img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
	box(img, 5, 2, 10, 8, SKIN)
	box(img, 4, 1, 11, 3, HAIR)
	box(img, 5, 8, 10, 9, SKIN_DK)         # beard and jaw
	box(img, 4, 9, 11, 9, HAIR)

	box(img, 3, 10, 12, 19, APRON)         # shoulders wider than anyone's
	box(img, 3, 10, 12, 10, APRON_DK)
	box(img, 6, 13, 9, 19, APRON_DK)       # the apron's bib
	box(img, 2, 11, 2, 17, SKIN_DK)        # bare arms
	box(img, 13, 11, 13, 17, SKIN)
	box(img, 13, 16, 13, 19, IRON)         # the tongs he is holding

	box(img, 4, 20, 7, 25, APRON_DK)
	box(img, 8, 20, 11, 25, APRON)
	box(img, 4, 26, 7, FEET_ROW, BOOT)
	box(img, 8, 26, 11, FEET_ROW, BOOT)
	return img


def merchant() -> Image.Image:
	"""Hooded, with the pack that is the shop. Narrow, so the three read as
	three different people at 16 px."""
	img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
	box(img, 5, 2, 10, 9, CLOAK)           # the hood, face in shadow
	box(img, 6, 5, 9, 8, SKIN_DK)
	box(img, 7, 6, 8, 6, HAIR)             # the one eye-line that reads
	box(img, 5, 2, 10, 3, CLOAK_DK)

	box(img, 5, 10, 10, 21, CLOAK)
	box(img, 5, 10, 10, 10, CLOAK_DK)
	box(img, 2, 11, 4, 17, PACK)           # the pack, behind the shoulder
	box(img, 2, 11, 4, 11, CLOAK_DK)
	box(img, 11, 12, 11, 18, SKIN)         # the hand out in front
	box(img, 6, 13, 7, 21, CLOAK_DK)       # the cloak's fold

	box(img, 5, 22, 7, 25, CLOAK_DK)
	box(img, 8, 22, 10, 25, CLOAK)
	box(img, 5, 26, 7, FEET_ROW, BOOT)
	box(img, 8, 26, 10, FEET_ROW, BOOT)
	return img


def outline() -> Image.Image:
	"""A reserved place: one flat grey, no features, nobody in particular.

	It is drawn wide enough and tall enough to cover any figure that can
	replace it, which `main()` checks against `guard_human.png` rather than
	trusting this comment.
	"""
	img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
	box(img, 4, 1, 11, 9, OUTLINE)             # head and shoulders in one
	box(img, 3, 10, 12, 21, OUTLINE)           # the body
	box(img, 2, 11, 13, 19, OUTLINE)           # arms, as part of the mass
	box(img, 3, 22, 12, FEET_ROW, OUTLINE)     # legs, undivided
	return img


def altar() -> Image.Image:
	"""The light the table's Shrine row names, and the only one in the
	hall: "Warm, from the altar fire"."""
	img = Image.new("RGBA", (ALTAR_W, ALTAR_H), (0, 0, 0, 0))
	box(img, 2, 10, 21, 19, STONE)             # the block
	box(img, 2, 10, 21, 10, STONE_DK)
	box(img, 0, 17, 23, 19, STONE_DK)          # its base, wider
	box(img, 6, 13, 7, 19, STONE_DK)           # two carved grooves
	box(img, 16, 13, 17, 19, STONE_DK)

	box(img, 8, 5, 15, 9, FIRE_DK)             # the fire
	box(img, 9, 3, 14, 8, FIRE)
	box(img, 10, 1, 13, 6, FIRE)
	box(img, 11, 0, 12, 4, EMBER)
	box(img, 10, 7, 13, 8, EMBER)
	return img


def main() -> int:
	OUT.mkdir(parents=True, exist_ok=True)
	people = {
		"goddess": goddess(),
		"blacksmith": blacksmith(),
		"merchant": merchant(),
		"outline": outline(),
	}

	# Everybody stands on the same floor line.
	for name, img in people.items():
		_x0, _x1, _y0, y1 = ink_bounds(img)
		assert y1 == FEET_ROW, (
			"%s's feet are on row %d, not %d. Four sprite scripts agree "
			"about where the floor is; this one would not."
			% (name, y1, FEET_ROW))

	# The outline is anonymous: one colour, no features.
	seen = {img_px for img_px in (
		people["outline"].getpixel((x, y))
		for y in range(H) for x in range(W)) if img_px[3] != 0}
	assert seen == {OUTLINE}, (
		"the outline is drawn in %d colours. It is a reserved place, not a "
		"portrait -- §2 says the player sees how many are missing BEFORE "
		"they know who any of them are." % len(seen))

	# The three are three different silhouettes, or the hall is one person
	# standing in three places.
	shapes = {}
	for name in ("goddess", "blacksmith", "merchant"):
		img = people[name]
		shapes[name] = tuple(
			tuple(img.getpixel((x, y))[3] != 0 for x in range(W))
			for y in range(H))
	assert len(set(shapes.values())) == 3, (
		"two of the three share a silhouette; at 16 px that is the same "
		"person twice")

	# A rescued person replaces the ghost on the same node, so the ghost
	# has to cover them. Checked against the one rescuable figure that
	# exists, drawn by a different script.
	human_path = OUT / "guard_human.png"
	assert human_path.exists(), (
		"guard_human.png is missing; run tools/make_exit_sprites.py first")
	human = Image.open(human_path).convert("RGBA")
	assert human.size == (W, H), (
		"guard_human.png is %s, not %s -- it cannot stand in a %d x %d slot"
		% (human.size, (W, H), W, H))
	ghost = people["outline"]
	stray = [(x, y) for y in range(H) for x in range(W)
		if human.getpixel((x, y))[3] != 0 and ghost.getpixel((x, y))[3] == 0]
	assert not stray, (
		"the human form sticks out of the outline at %d pixels, first %s. "
		"A rescued predecessor would appear to grow out of their own ghost."
		% (len(stray), stray[0]))

	people["altar"] = altar()
	for name, img in people.items():
		img.save(OUT / ("%s.png" % name))
		x0, x1, y0, y1 = ink_bounds(img)
		print("wrote %-12s %2d x %2d  ink x %d..%d y %d..%d"
			% (name + ".png", img.width, img.height, x0, x1, y0, y1))
	print("outline covers guard_human with %d px to spare"
		% sum(1 for y in range(H) for x in range(W)
			if ghost.getpixel((x, y))[3] != 0
			and human.getpixel((x, y))[3] == 0))
	return 0


if __name__ == "__main__":
	raise SystemExit(main())
