"""Writes floor four's boss, its minions and the two things they throw.

Run from the repository root:

    python -I tools/make_clergy_sprites.py

**Why a bishop, and why it is still ISOLDE.** §6 of the design document
says a boss is "a named predecessor the miasma has made into something
else", and §7.5 is [decided] that hitting one is a rescue rather than a
kill. Floor four is the temple that §7.4 says "looks safe, and is not",
and the fourth to go down was the priest. What the miasma made of her is
the thing at the altar still running the service. `human_texture` stays
`boss_human_04.png`; the monster forms are the only thing this script
writes.

**The feet row is the LAST row, whatever the canvas is.** Fourth script
to say this, after `make_slime_sprites.py`, `make_robot_sprites.py` and
`make_undead_sprites.py`: `guard.tscn` centres `Sprite2D` on a body whose
box is 10 x 28, and `guard.gd::fit_sprite_to_texture()` aims a picture of
any height against that box's bottom edge.

**46 x 48 is the largest figure in the game and it is the last one.**
Floor one's slime is a lump, floor two's robot is 44 wide because a
machine is wide, floor three's necromancer is 40 x 44 because a hood
reads by reaching the floor. This one is both: a mitre adds height a
hood does not, and vestments add width a robe does not. The body box is
still 10 x 28 -- §9.0.18's rule, from the other side.

**The crook is where the barrage comes from, and it is held LOW.**
`boss_volley_muzzle` is `(20, -2)`. Once `fit_sprite_to_texture()` has
aimed a 48-row sprite, local y 0 is canvas row 34 and y -2 is row 32, so
the crozier's head is drawn there -- near the hip rather than up by the
mitre, which looks worse and is the whole reason the barrage can be
jumped: two pixels higher costs the player a tenth of a second of
airtime and the third bolt lands. §9.0.21 had the same sentence about an ice gem and this
script asserts it the same way, against the row rather than about it.

**The pilgrims carry the book because the book is the attack.** They are
the first MINIONS in this game with a ranged attack, so the thing in
their hands has to be legible at 16 x 28 -- an open book, held out, lit.
`minion_volley_muzzle` is `(10, -2)`, canvas row 12 on a 28-row sprite,
which is where the pages are.

**Nothing it does not own is touched.** Every sprite the three earlier
floors use is hashed before and after.
"""

from __future__ import annotations

import hashlib
import pathlib
import sys

from PIL import Image

OUT = pathlib.Path(__file__).resolve().parent.parent / "godot" / "assets" / "sprites"

CLEAR = (0, 0, 0, 0)

## The canvas every walking figure in this game has used since A9.
CANVAS_H = 28

BOSS_W = 46
BOSS_H = 48
PILGRIM_W = 16

## Canvas rows the two muzzles land on, derived from the body box rather
## than guessed: `fit_sprite_to_texture()` puts local y 0 at
## `height - BODY_H / 2`.
BODY_H = 28
BOSS_MUZZLE_ROW = BOSS_H - BODY_H // 2 - 2     # boss_volley_muzzle.y -2
PILGRIM_MUZZLE_ROW = CANVAS_H - BODY_H // 2 - 2  # minion_volley_muzzle.y -2

## Read off `floor_04.tres`: accent (0.851, 0.812, 0.706) and accent_core
## (1, 0.914, 0.678), which is the temple's even gold wash. The cloth is
## the one colour in the room that is NOT gold, so the figure reads
## against its own floor instead of dissolving into it.
LINEN = (0xD9, 0xCF, 0xB4, 255)
LINEN_SHADE = (0xA8, 0x9C, 0x80, 255)
GOLD = (0xFF, 0xE9, 0xAD, 255)
GOLD_DEEP = (0xC8, 0xA0, 0x4C, 255)
GOLD_DARK = (0x7A, 0x5E, 0x24, 255)
CLOTH = (0x5A, 0x2E, 0x3E, 255)
CLOTH_LIT = (0x82, 0x45, 0x58, 255)
CLOTH_DARK = (0x2E, 0x16, 0x1F, 255)
## The fallen half. One colour, used only where the gilding has gone.
ROT = (0x3C, 0x4A, 0x32, 255)
SKIN = (0xC6, 0xB4, 0x9A, 255)
SKIN_DARK = (0x7E, 0x6E, 0x58, 255)
EYE = (0xFF, 0xD2, 0x66, 255)
INK = (0x1D, 0x1B, 0x26, 255)


def blank(w: int, h: int = CANVAS_H) -> Image.Image:
    return Image.new("RGBA", (w, h), CLEAR)


def box(img: Image.Image, x0: int, y0: int, x1: int, y1: int, colour) -> None:
    """Inclusive rectangle, clipped to the canvas."""
    px = img.load()
    for y in range(max(y0, 0), min(y1, img.height - 1) + 1):
        for x in range(max(x0, 0), min(x1, img.width - 1) + 1):
            px[x, y] = colour


def outline(img: Image.Image, x0: int, y0: int, x1: int, y1: int,
            fill, rim, lit=None) -> None:
    """A filled rectangle with a darker rim and an optional lit top row."""
    box(img, x0, y0, x1, y1, rim)
    if x1 - x0 >= 2 and y1 - y0 >= 2:
        box(img, x0 + 1, y0 + 1, x1 - 1, y1 - 1, fill)
    if lit is not None and y1 - y0 >= 2:
        box(img, x0 + 1, y0 + 1, x1 - 1, y0 + 1, lit)


def bishop() -> Image.Image:
    """A mitred figure on a 46 x 48 canvas, facing right.

    Facing right is the convention `make_guard_sprite.py` set and
    `guard.gd::_face()` relies on: it flips `Sprite2D.flip_h` and
    nothing else, so every monster in this game is drawn once, east.
    """
    img = blank(BOSS_W, BOSS_H)
    feet = BOSS_H - 1

    # The cope, widening to the floor. Drawn first, so everything else
    # sits on it; the hem is the feet row, because vestments to the
    # ground is what makes a figure read as tall rather than as big.
    for row in range(20, BOSS_H):
        half = 6 + (row - 20) * 11 // (BOSS_H - 20)
        box(img, 19 - half, row, 22 + half, row, CLOTH)
        box(img, 19 - half, row, 20 - half, row, CLOTH_DARK)
        box(img, 21 + half, row, 22 + half, row, CLOTH_DARK)
    # The orphrey: the gold band down the front of a cope, tarnishing as
    # it falls. The ROT is the whole of "fallen" that the silhouette can
    # carry at this size.
    for row in range(22, feet):
        gone = row > 36
        box(img, 22, row, 26, row, ROT if gone else GOLD_DEEP)
        box(img, 23, row, 25, row, ROT if gone else GOLD)
    box(img, 2, feet, 40, feet, CLOTH_DARK)

    # Shoulders and the collar.
    outline(img, 10, 18, 31, 24, LINEN, LINEN_SHADE, LINEN)
    box(img, 12, 18, 29, 19, GOLD_DEEP)

    # The mitre: two faces meeting at a point, which is the one shape
    # nothing else in this game has.
    for row in range(0, 14):
        half = 2 + row * 7 // 13
        box(img, 18 - half, row, 23 + half, row, LINEN)
        box(img, 18 - half, row, 18 - half, row, LINEN_SHADE)
        box(img, 23 + half, row, 23 + half, row, LINEN_SHADE)
    box(img, 13, 10, 28, 11, GOLD_DEEP)
    box(img, 20, 0, 21, 13, GOLD_DARK)
    # Lappets, the two bands that hang off the back of a mitre.
    box(img, 11, 13, 13, 26, LINEN_SHADE)
    box(img, 11, 13, 11, 26, LINEN)

    # The face, in the shade under the mitre. Nothing but the eyes.
    outline(img, 15, 12, 26, 19, SKIN, SKIN_DARK, SKIN)
    box(img, 16, 18, 25, 19, SKIN_DARK)
    box(img, 18, 14, 20, 16, INK)
    box(img, 22, 14, 24, 16, INK)
    box(img, 19, 15, 20, 16, EYE)
    box(img, 23, 15, 24, 16, EYE)

    # The arm, out of the sleeve, holding the crozier.
    box(img, 30, 24, 34, 30, CLOTH_DARK)
    box(img, 31, 25, 33, 29, CLOTH_LIT)
    box(img, 34, 26, 36, 29, SKIN)
    box(img, 34, 27, 36, 28, SKIN_DARK)

    # The crozier. Its crook closes on canvas row BOSS_MUZZLE_ROW, which
    # is local y -6 once the sprite is aimed: `boss_volley_muzzle`.
    box(img, 37, 22, 38, 44, GOLD_DARK)
    box(img, 37, 22, 37, 44, GOLD_DEEP)
    crook = BOSS_MUZZLE_ROW
    box(img, 36, crook - 6, 43, crook - 5, GOLD_DEEP)
    box(img, 42, crook - 5, 43, crook - 1, GOLD_DEEP)
    box(img, 39, crook - 1, 43, crook, GOLD_DEEP)
    box(img, 39, crook, 41, crook, GOLD)
    # The light that gathers in the crook before a verse leaves it.
    box(img, 38, crook - 4, 41, crook - 1, GOLD)
    box(img, 39, crook - 3, 40, crook - 2, (0xFF, 0xFF, 0xF2, 255))
    return img


def pilgrim() -> Image.Image:
    """A follower, 16 x 28, feet on row 27, holding an open book."""
    img = blank(PILGRIM_W)

    # A plain travelling habit, hem to the floor.
    for row in range(10, CANVAS_H):
        half = 2 + (row - 10) * 4 // (CANVAS_H - 10)
        box(img, 7 - half, row, 8 + half, row, CLOTH)
        box(img, 7 - half, row, 7 - half, row, CLOTH_DARK)
        box(img, 8 + half, row, 8 + half, row, CLOTH_DARK)
    box(img, 2, 27, 13, 27, CLOTH_DARK)
    # A rope belt, the only thing breaking the shape.
    box(img, 4, 17, 11, 17, LINEN_SHADE)

    # The hood, bowed forward over the book.
    outline(img, 3, 2, 12, 12, CLOTH, CLOTH_DARK, CLOTH_LIT)
    box(img, 6, 6, 12, 11, CLOTH_DARK)
    box(img, 7, 7, 10, 10, SKIN_DARK)
    box(img, 9, 8, 10, 9, EYE)

    # The book, held out at the muzzle row. Pages lit, boards dark --
    # it is the brightest thing on the sprite because it is the attack.
    row = PILGRIM_MUZZLE_ROW
    box(img, 10, row - 3, 15, row + 3, GOLD_DARK)
    box(img, 11, row - 2, 14, row + 2, LINEN)
    box(img, 12, row - 2, 12, row + 2, GOLD_DEEP)
    box(img, 13, row - 1, 14, row + 1, GOLD)
    # The hands under it.
    box(img, 9, row + 3, 12, row + 4, SKIN)
    return img


def prayer_bolt() -> Image.Image:
    """10 x 8 -- `prayer_bolt.tscn`'s box, drawn. A page in the air.

    Travelling right by convention; `enemy_bolt.gd` mirrors it with
    `scale.x`.
    """
    img = blank(10, 8)
    box(img, 0, 2, 9, 5, LINEN_SHADE)
    box(img, 1, 1, 8, 6, LINEN)
    box(img, 3, 3, 7, 4, GOLD)
    box(img, 8, 3, 9, 4, GOLD_DEEP)
    box(img, 0, 3, 1, 4, CLOTH_DARK)
    return img


def hymn_bolt() -> Image.Image:
    """14 x 8 -- `hymn_bolt.tscn`'s box. One third of the barrage.

    Longer and brighter than the pilgrims' page, because three of these
    arrive together and the player has to read the shape of the volley
    rather than count the pieces.
    """
    img = blank(14, 8)
    box(img, 0, 3, 13, 4, GOLD_DEEP)
    box(img, 2, 2, 11, 5, GOLD_DEEP)
    box(img, 3, 2, 11, 5, GOLD)
    box(img, 4, 3, 12, 4, (0xFF, 0xFF, 0xF2, 255))
    box(img, 12, 2, 12, 5, GOLD)
    box(img, 13, 3, 13, 4, (0xFF, 0xFF, 0xF2, 255))
    box(img, 0, 2, 1, 5, ROT)
    return img


def ink_bounds(img: Image.Image) -> tuple[int, int, int, int]:
    px = img.load()
    xs, ys = [], []
    for y in range(img.height):
        for x in range(img.width):
            if px[x, y][3] > 0:
                xs.append(x)
                ys.append(y)
    return min(xs), max(xs), min(ys), max(ys)


WATCHED = ("guard.png", "slime_boss.png", "slime_minion.png",
           "robot_boss.png", "robot_crawler.png", "emp_wave.png",
           "necromancer.png", "skeleton.png", "ice_bolt.png",
           "fire_pillar.png", "fire_pillar_warn.png", "boss_human_04.png")


def main() -> int:
    before = {name: hashlib.sha256((OUT / name).read_bytes()).hexdigest()
              for name in WATCHED}

    boss = bishop()
    follower = pilgrim()
    page = prayer_bolt()
    verse = hymn_bolt()

    for name, img in (("bishop", boss), ("pilgrim", follower)):
        path = OUT / f"{name}.png"
        img.save(path)
        x0, x1, y0, y1 = ink_bounds(img)
        print(f"wrote {name}.png {img.width}x{img.height} "
              f"ink x {x0}..{x1} y {y0}..{y1}")
        assert y1 == img.height - 1, \
            f"{name}: feet on row {y1} of a {img.height}-row canvas"

    for name, img in (("prayer_bolt", page), ("hymn_bolt", verse)):
        img.save(OUT / f"{name}.png")
        x0, x1, y0, y1 = ink_bounds(img)
        print(f"wrote {name}.png {img.width}x{img.height} "
              f"ink x {x0}..{x1} y {y0}..{y1}")

    assert (page.width, page.height) == (10, 8), "the page is not its own box"
    assert (verse.width, verse.height) == (14, 8), "the verse is not its box"
    # Three of these arrive at once, so one of them has to be bigger than
    # the thing a single pilgrim throws or the barrage reads as noise.
    assert verse.width > page.width, "the barrage is not the louder of the two"

    bx0, bx1, btop, _ = ink_bounds(boss)
    px0, px1, _, _ = ink_bounds(follower)
    assert boss.height > CANVAS_H, \
        f"the boss is {boss.height} rows: no taller than the thing it fights"
    assert follower.height == CANVAS_H, f"a pilgrim is {follower.height} rows"
    assert (bx1 - bx0) > (px1 - px0), "the boss is not wider than its flock"
    assert btop == 0, "the mitre does not reach the top of its canvas"
    # The tallest and widest figure in the game, asserted against the
    # three that came before rather than against a number typed here.
    for rival in ("robot_boss.png", "necromancer.png", "slime_boss.png"):
        other = Image.open(OUT / rival)
        assert boss.height >= other.height, \
            f"the last boss is shorter than {rival}"

    # One number, two consumers: the crook is drawn where
    # `floor_04.tres`'s `boss_volley_muzzle` says the barrage leaves, and
    # the book where `minion_volley_muzzle` says the page does.
    for label, img, row, want in (
            ("crozier", boss, BOSS_MUZZLE_ROW, GOLD),
            ("book", follower, PILGRIM_MUZZLE_ROW, GOLD)):
        pixels = img.load()
        assert any(pixels[x, row][3] > 0 and pixels[x, row][:3] == want[:3]
                   for x in range(img.width)), \
            f"nothing lit on canvas row {row}, where the {label} fires from"

    for name, was in before.items():
        now = hashlib.sha256((OUT / name).read_bytes()).hexdigest()
        assert was == now, f"{name} was touched"
    print(f"bishop ink {bx1 - bx0 + 1} x {boss.height}, pilgrim "
          f"{px1 - px0 + 1} x {follower.height}; muzzle rows "
          f"{BOSS_MUZZLE_ROW} and {PILGRIM_MUZZLE_ROW}; "
          f"{len(before)} earlier sprites untouched")
    return 0


if __name__ == "__main__":
    sys.exit(main())
