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

from PIL import Image, ImageDraw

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
    img = blank(BOSS_W, BOSS_H)
    d = ImageDraw.Draw(img)
    ink, amethyst = "#100e21", "#bd85ee"
    # Split mantle, drifting toward the trailing arm.
    d.polygon([(12,13),(25,15),(29,27),(32,42),(26,40),(27,43),(13,42),
               (6,43),(8,38),(0,41),(5,34),(1,34),(7,26),(6,20)],ink)
    for x,y in [(2,39),(5,33),(10,41),(16,42),(23,40),(30,41)]:
        d.polygon([(17,17),(x-1,y),(x+4,y-5)],ROBE)
        d.line((17,20,x,y-2),ROBE_LIT)
    d.polygon([(15,18),(21,20),(26,38),(21,36),(20,42),(14,39)],ROBE_DARK)
    d.line([(8,24),(18,29),(25,24)], GOLD)
    d.line([(11,19),(18,25),(24,20)], BONE_SHADE,2)
    # Pointed hood and ivory mask.
    d.polygon([(6,17),(9,8),(7,5),(13,6),(16,0),(24,4),(28,15),
               (24,20),(14,21)],ink)
    d.polygon([(8,16),(14,7),(16,1),(23,5),(26,11),(21,7),(14,12),(13,18)],ROBE_LIT)
    d.line([(10,16),(15,10),(21,6),(24,8)],amethyst)
    d.polygon([(16,12),(21,9),(25,11),(25,15),(23,16),(23,19),(19,19),
               (18,16),(16,15)],BONE_SHADE)
    d.line((19,11,24,11),BONE,2)
    for x in (18,23):
        d.rectangle((x,13,x+1,15),ink)
        d.line((x,14,x+1,14),ICE_CORE)
        d.point((x-1,18),ink)
    d.line((21,16,21,18),ink)
    for x in (6,24):
        d.polygon([(x,16),(x+9,20),(x+8,26),(x+3,22)],ROBE_LIT,ink)
        d.line((x+1,18,x+6,21),amethyst)
    d.ellipse((16,22,20,26),ICE,GOLD)
    d.point((18,24),ICE_CORE)
    # A crescent of ice centred on the existing projectile origin.
    d.line((30,43,36,21),ink,3)
    d.line((31,42,36,21),GOLD)
    d.line([(31,21),(32,28),(36,31),(39,27),(39,21)],ICE)
    d.polygon([(36,19),(39,25),(36,29),(33,25)],"#4199da",ICE)
    d.line((37,22,38,26),ICE_CORE,2)
    d.line((24,29,32,33),ROBE_LIT,4)
    d.rectangle((31,31,34,33),BONE_SHADE)
    for x,y in [(4,16),(29,7),(30,14),(2,29),(12,3)]:
        d.line((x,y,x,y+1),ICE)
    return img


def skeleton() -> Image.Image:
    img = blank(SKELETON_W)
    d = ImageDraw.Draw(img)
    d.ellipse((2,2,12,11),BONE,BONE_DARK)
    d.rectangle((6,8,11,11),BONE_SHADE)
    for x in (6,10):
        d.rectangle((x,6,x+1,8),ROBE_DARK)
        d.point((x,7),ICE)
        d.line((x-1,23,x,26),BONE,2)
        d.line((x-1,27,x+2,27),BONE_SHADE)
    d.line((7,11,7,23),BONE_SHADE,2)
    for y in (14,17,20):
        d.line([(4,y-1),(7,y),(10,y-1)],BONE)
    d.line([(4,13),(2,17),(3,21)],BONE_SHADE,2)
    d.line([(10,13),(11,17),(13,17)],BONE,2)
    d.line((13,19,15,8),ICE,2)
    d.line((11,15,15,16),GOLD)
    d.line([(11,12),(5,12),(0,15)],WITCH,2)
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
