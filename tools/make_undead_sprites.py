"""Writes floor three's boss, its minions and its two spells.

Run from the repository root:

    python -I tools/make_undead_sprites.py

**Why the dead, and why it is still CALDER.** §6 of the design document
says a boss is "a named predecessor the miasma has made into something
else", and §7.5 is [decided] that hitting one is a rescue rather than a
kill. Floor three is the ruined church, so what it made of the bellringer
who went down third is a thing in a hood that keeps the congregation on
its feet. `human_texture` stays `boss_human_03.png` and beating it turns
it back into him. The monster forms are the only thing this script writes.

**The feet row is the LAST row, whatever the canvas is.** Same sentence as
`make_slime_sprites.py`, `make_boss_sprites.py` and `make_robot_sprites.py`:
`guard.tscn` centres `Sprite2D` on a body whose own box is 10 x 28, and
`guard.gd::fit_sprite_to_texture()` aims a picture of any height against
that box's bottom edge.

**The necromancer is 40 x 44 and the robe is why.** Floor two's robot is
44 wide because a machine is wide; this one is narrower and the same
height, because what makes a figure in a hood read as large is the
silhouette reaching the floor rather than the span of it. Both are taller
than the 28 rows every monster in this game was until run 16.

**The gem is at the player's chest and that is not a drawing decision.**
`boss_volley_muzzle` is `(18, -4)`, so the ice bolt leaves from local
y -4; once `fit_sprite_to_texture()` has aimed a 44-row sprite, local y 0
is canvas row 30 and y -4 is row 26. The staff head is drawn there. A gem
drawn up at the hood would have been prettier and would have had the bolt
coming out of thin air a foot below it.

**A skeleton is the player's own height and that is the point.** Floor
one's slimes are lumps and floor two's crawlers are low; these stand up
and carry a sword, so the approach reads as a fight with soldiers rather
than with scenery. 16 x 28, the same canvas `guard.png` has always used.

**The pillar's two pictures are one mechanic.** `fire_pillar_warn.png` is
10 rows of crack in the floor and `fire_pillar.png` is a 48-row column;
48 is bigger than the 39 px `audit_jump_reach.gd` measured, which is what
makes "walk out of it" the answer rather than "jump it". The numbers live
in `fire_pillar.gd` and this script asserts against them rather than
restating them.

**Nothing it does not own is touched.** The sprites of all three earlier
floors are hashed before and after.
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

BOSS_W = 40
BOSS_H = 44
SKELETON_W = 16

## `fire_pillar.gd`'s own numbers. A column shorter than the measured
## 39 px jump would be a hazard you hop over.
PILLAR_W = 20
PILLAR_H = 48
WARN_H = 10
MEASURED_APEX = 39

## Read off `floor_03.tres`: accent (0.608, 0.416, 0.816) and accent_core
## (0.902, 0.706, 0.353). The bone is the only warm-neutral in the room and
## the witchlight is the room's own violet, so the figure belongs to the
## floor rather than being dropped into it.
BONE = (0xE8, 0xE2, 0xD4, 255)
BONE_SHADE = (0xB4, 0xAC, 0x9C, 255)
BONE_DARK = (0x6E, 0x68, 0x5E, 255)
ROBE = (0x4A, 0x35, 0x68, 255)
ROBE_LIT = (0x6B, 0x4E, 0x92, 255)
ROBE_DARK = (0x24, 0x19, 0x34, 255)
WITCH = (0x9B, 0x6A, 0xD0, 255)
GOLD = (0xE6, 0xB4, 0x5A, 255)
ICE = (0x7E, 0xC8, 0xE8, 255)
ICE_CORE = (0xE6, 0xFA, 0xFF, 255)
FLAME = (0xFF, 0x8C, 0x2A, 255)
FLAME_CORE = (0xFF, 0xE4, 0x96, 255)
FLAME_DARK = (0xA8, 0x32, 0x10, 255)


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


def necromancer() -> Image.Image:
    """A hooded skeleton on a 40 x 44 canvas, facing right.

    Facing right is the convention `make_guard_sprite.py` set and
    `guard.gd::_face()` relies on: it flips `Sprite2D.flip_h` and nothing
    else, so every monster in this game is drawn once, looking east.
    """
    img = blank(BOSS_W, BOSS_H)
    feet = BOSS_H - 1

    # The robe, widening to the floor. Drawn first so everything else
    # sits on top of it; the hem IS the feet row, because the thing never
    # shows its legs and that is what makes it float rather than walk.
    for row in range(16, BOSS_H):
        half = 5 + (row - 16) * 10 // (BOSS_H - 16)
        box(img, 18 - half, row, 21 + half, row, ROBE)
        box(img, 18 - half, row, 18 - half + 1, row, ROBE_DARK)
        box(img, 20 + half, row, 21 + half, row, ROBE_DARK)
    # A lit fold down the front, where the witchlight falls.
    for row in range(20, feet - 1):
        box(img, 22, row, 24, row, ROBE_LIT)
    box(img, 3, feet, 36, feet, ROBE_DARK)

    # The hood: a cowl that frames the skull and leaves the face in shade.
    outline(img, 11, 1, 29, 18, ROBE, ROBE_DARK, ROBE_LIT)
    box(img, 15, 5, 29, 16, ROBE_DARK)

    # The skull, set back inside the hood.
    outline(img, 16, 6, 27, 15, BONE, BONE_DARK, BONE)
    box(img, 17, 14, 26, 15, BONE_SHADE)
    # Jaw line.
    for x in range(18, 26, 2):
        box(img, x, 14, x, 15, BONE_DARK)
    # Two sockets, lit from inside. The room's own violet.
    box(img, 18, 9, 20, 11, BONE_DARK)
    box(img, 23, 9, 25, 11, BONE_DARK)
    box(img, 19, 10, 20, 11, WITCH)
    box(img, 24, 10, 25, 11, WITCH)

    # The bony hand, out of the sleeve at chest height.
    box(img, 28, 24, 31, 28, ROBE_DARK)
    box(img, 29, 25, 30, 27, ROBE_LIT)
    box(img, 31, 25, 33, 27, BONE_SHADE)
    box(img, 31, 26, 33, 26, BONE)

    # The staff, held forward. Its head is on canvas row 26, which is
    # local y -4 once the sprite is aimed -- `boss_volley_muzzle`.
    box(img, 34, 18, 35, 40, BONE_DARK)
    box(img, 34, 18, 34, 40, BONE_SHADE)
    # The gem the ice comes out of.
    box(img, 32, 23, 38, 29, ICE)
    box(img, 33, 24, 37, 28, ICE_CORE)
    box(img, 31, 25, 31, 27, ICE)
    box(img, 39, 25, 39, 27, ICE)
    box(img, 34, 22, 36, 22, ICE)
    box(img, 34, 30, 36, 30, ICE)
    return img


def skeleton() -> Image.Image:
    """A soldier, 16 x 28, feet on row 27, carrying a short blade."""
    img = blank(SKELETON_W)

    # Legs.
    for leg_x in (5, 9):
        box(img, leg_x, 19, leg_x + 1, 26, BONE_SHADE)
        box(img, leg_x, 19, leg_x, 26, BONE)
    box(img, 4, 27, 7, 27, BONE_SHADE)
    box(img, 8, 27, 11, 27, BONE_SHADE)

    # Ribs: four bars with daylight between them, which is the whole
    # read at this size.
    box(img, 5, 11, 10, 18, ROBE_DARK)
    for row in (12, 14, 16):
        box(img, 5, row, 10, row, BONE)
    box(img, 7, 11, 8, 18, BONE_SHADE)

    # Skull.
    outline(img, 4, 3, 11, 10, BONE, BONE_DARK, BONE)
    box(img, 6, 6, 7, 7, ROBE_DARK)
    box(img, 9, 6, 10, 7, ROBE_DARK)
    box(img, 6, 6, 6, 6, WITCH)
    box(img, 9, 6, 9, 6, WITCH)
    box(img, 5, 9, 10, 9, BONE_DARK)

    # Arm and a short blade, forward.
    box(img, 11, 13, 12, 17, BONE_SHADE)
    box(img, 12, 16, 13, 17, BONE)
    box(img, 13, 10, 14, 17, BONE_DARK)
    box(img, 13, 11, 13, 16, BONE)
    box(img, 12, 14, 14, 14, GOLD)
    return img


def ice_bolt() -> Image.Image:
    """12 x 8 -- `ice_bolt.tscn`'s box, drawn.

    Travelling right by convention; `enemy_bolt.gd` mirrors it with
    `scale.x`, the way `magic_bolt.gd` already does.
    """
    img = blank(12, 8)
    box(img, 0, 3, 11, 4, ICE)
    box(img, 2, 2, 9, 5, ICE)
    box(img, 4, 1, 8, 6, ICE)
    box(img, 3, 3, 9, 4, ICE_CORE)
    # A shard, not a pellet: it comes to a point in the direction it goes.
    box(img, 10, 2, 10, 5, ICE_CORE)
    box(img, 11, 3, 11, 4, ICE_CORE)
    box(img, 0, 2, 0, 5, ROBE_LIT)
    return img


def fire_pillar() -> Image.Image:
    """A 20 x 48 column standing on its own bottom row."""
    img = blank(PILLAR_W, PILLAR_H)
    cx = PILLAR_W // 2

    # The body of it, narrowing as it rises: wide at the floor, licking
    # at the top.
    for row in range(PILLAR_H):
        up = PILLAR_H - 1 - row
        half = max(1, 9 - up * 7 // PILLAR_H)
        box(img, cx - half, row, cx + half - 1, row, FLAME)
        if half >= 3:
            box(img, cx - half + 1, row, cx - half + 1, row, FLAME_DARK)
            box(img, cx + half - 2, row, cx + half - 2, row, FLAME_DARK)
        if half >= 4:
            box(img, cx - half + 2, row, cx + half - 3, row, FLAME_CORE)

    # Two tongues breaking the outline, so it does not read as a bar.
    box(img, cx - 5, 6, cx - 4, 16, FLAME)
    box(img, cx + 3, 2, cx + 4, 13, FLAME)
    # The hottest part is where it leaves the ground.
    box(img, cx - 4, PILLAR_H - 6, cx + 3, PILLAR_H - 1, FLAME_CORE)
    return img


def fire_pillar_warn() -> Image.Image:
    """The crack in the floor, 20 x 10, before anything comes out of it."""
    img = blank(PILLAR_W, WARN_H)
    cx = PILLAR_W // 2
    box(img, 1, WARN_H - 3, PILLAR_W - 2, WARN_H - 2, FLAME_DARK)
    box(img, 3, WARN_H - 2, PILLAR_W - 4, WARN_H - 2, FLAME)
    # Three vents, brightest in the middle, so the eye lands on the spot
    # the column is going to occupy.
    for dx, top in ((-6, 4), (0, 1), (5, 4)):
        box(img, cx + dx, top, cx + dx, WARN_H - 2, FLAME)
    box(img, cx, 1, cx, WARN_H - 2, FLAME_CORE)
    box(img, cx - 1, WARN_H - 4, cx + 1, WARN_H - 2, FLAME_CORE)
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
           "boss_human_03.png")


def main() -> int:
    before = {name: hashlib.sha256((OUT / name).read_bytes()).hexdigest()
              for name in WATCHED}

    boss = necromancer()
    bones = skeleton()
    shard = ice_bolt()
    column = fire_pillar()
    crack = fire_pillar_warn()

    for name, img in (("necromancer", boss), ("skeleton", bones)):
        path = OUT / f"{name}.png"
        img.save(path)
        x0, x1, y0, y1 = ink_bounds(img)
        print(f"wrote {name}.png {img.width}x{img.height} "
              f"ink x {x0}..{x1} y {y0}..{y1}")
        assert y1 == img.height - 1, \
            f"{name}: feet on row {y1} of a {img.height}-row canvas"

    for name, img in (("ice_bolt", shard), ("fire_pillar", column),
                      ("fire_pillar_warn", crack)):
        img.save(OUT / f"{name}.png")
        x0, x1, y0, y1 = ink_bounds(img)
        print(f"wrote {name}.png {img.width}x{img.height} "
              f"ink x {x0}..{x1} y {y0}..{y1}")

    assert (shard.width, shard.height) == (12, 8), "the bolt is not its own box"
    assert (column.width, column.height) == (PILLAR_W, PILLAR_H), \
        "the column is not its own box"
    assert crack.width == PILLAR_W, "the warning is not the column's width"
    # The claim the whole mechanic rests on. A column a jump clears is a
    # hazard with the same answer as every other one in this game.
    assert PILLAR_H > MEASURED_APEX, \
        f"a {PILLAR_H} px column against a {MEASURED_APEX} px jump"
    _, _, ctop, cbot = ink_bounds(column)
    assert cbot == PILLAR_H - 1 and ctop == 0, \
        "the column does not fill its own canvas"

    bx0, bx1, btop, _ = ink_bounds(boss)
    sx0, sx1, stop, _ = ink_bounds(bones)
    assert boss.height > CANVAS_H, \
        f"the boss is {boss.height} rows: no taller than the thing it fights"
    assert bones.height == CANVAS_H, f"a skeleton is {bones.height} rows"
    assert (bx1 - bx0) > (sx1 - sx0), "the boss is not wider than its soldiers"
    assert btop <= 3, "the boss does not fill its canvas"
    # The staff head is where the muzzle is. One number, two consumers --
    # here the consumer is `floor_03.tres`'s `boss_volley_muzzle` and the
    # agreement is asserted in `test_volley.gd`, which can read both.
    gem_row = 26
    px = boss.load()
    assert any(px[x, gem_row][3] > 0 and px[x, gem_row][:3] == ICE_CORE[:3]
               for x in range(boss.width)), \
        f"nothing on canvas row {gem_row}, where the bolt comes from"

    for name, was in before.items():
        now = hashlib.sha256((OUT / name).read_bytes()).hexdigest()
        assert was == now, f"{name} was touched"
    print(f"necromancer ink {bx1 - bx0 + 1} x {boss.height}, skeleton "
          f"{sx1 - sx0 + 1} x {bones.height}; {len(before)} earlier sprites "
          "untouched")
    return 0


if __name__ == "__main__":
    sys.exit(main())
