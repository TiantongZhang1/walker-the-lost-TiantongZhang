"""Writes floor two's boss and its minions: a heavy robot and crawlers.

Run from the repository root:

    python -I tools/make_robot_sprites.py

**Why a machine, and why it is still VASHTI.** The design document's §6
says a boss is "a named predecessor the miasma has made into something
else", and §7.5 is [decided] that hitting one is a rescue rather than a
kill. The lava floor made a machine of the digger who went down second, so
`human_texture` stays `boss_human_02.png` and beating it turns it back
into her. The monster form is the only thing this script writes.

**The feet row is the LAST row, whatever the canvas is.** Same sentence
as `make_slime_sprites.py` and `make_boss_sprites.py` with one word
generalised: `guard.tscn` centres `Sprite2D` on a body whose own box is
10 x 28, so a sprite whose ink stops short of its bottom row floats and
one that runs past it sinks.

**The boss is 44 x 44, and height stopped being spoken for.** The author
asked for *a very large robot* and the first draft was 34 x 28 -- two
pixels wider than the slime and exactly as tall as the player, which is
not large, it is wide. Height was unavailable because a centred 28-row
sprite puts its feet on the body box's own bottom edge by arithmetic, and
nothing re-aimed it. `guard.gd::fit_sprite_to_texture()` is that aim:
`Sprite2D.offset.y` keeps the bottom row on the body box's floor for a
texture of any height, and the `HealthPips` node rises by the same
amount so the row does not end up inside the machine. **The body box
stays 10 x 28** -- §9.0.18's rule, unchanged: a boss that is drawn larger
still walks the floor every jump number was measured against.

**A crawler is LOW, and that is the whole read.** Its canvas is the same
28 rows as everything else, and its ink starts at row 17: nine tenths of
the picture is air. A player who sees one knows before it moves that it
is not the thing the floor is about.

**The wave is not a figure** and has no feet row. It is 14 x 10, which is
the box `emp_wave.tscn` carries, so the picture and the hitbox are the
same statement.

**Nothing it does not own is touched.** `guard.png` and `slime_boss.png`
are hashed before and after.
"""

from __future__ import annotations

import hashlib
import pathlib
import sys

from PIL import Image

OUT = pathlib.Path(__file__).resolve().parent.parent / "godot" / "assets" / "sprites"

CLEAR = (0, 0, 0, 0)

FEET_ROW = 27
CANVAS_H = 28

## The boss gets its own canvas, square, and its feet go on its last row.
BOSS_W = 44
BOSS_H = 44
CRAWLER_W = 20
# The row a crawler's ink may not start above. Eleven rows of body on a
# 28-row canvas is the "low" in "low and wide".
CRAWLER_TOP = 17

# Cold steel against floor two's orange light, with the heat on the
# inside. The palette is read off `floor_02.tres`: its accent is
# (1, 0.478, 0.118) and its accent core (1, 0.831, 0.490), so the ember
# and the glare below are the room's own two warm colours and the machine
# is the only cold thing in it.
DARK = (0x23, 0x27, 0x2E, 255)
STEEL = (0x4C, 0x55, 0x61, 255)
LIT = (0x74, 0x80, 0x8E, 255)
EDGE = (0x9A, 0xA6, 0xB4, 255)
EMBER = (0xFF, 0x7A, 0x1E, 255)
GLARE = (0xFF, 0xD4, 0x7D, 255)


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


def robot_boss() -> Image.Image:
    """A heavy bipedal frame, facing right, on a 44 x 44 canvas.

    Facing right is the convention `make_guard_sprite.py` set and
    `guard.gd::_face()` relies on: it flips `Sprite2D.flip_h` and nothing
    else, so every monster in this game is drawn once, looking east.

    **It carries two weapons because it has two verbs**, and they are at
    the two heights the code already names. The blade is high, at the
    shoulder. The cannon is low, and its bore ends at x 42 -- which is
    +20 from the centre of a 44-wide canvas, and `boss_volley_muzzle` is
    `(20, 0)`. The wave leaves the picture from the hole it is drawn
    leaving. A chest emitter would have been prettier and would have put
    the muzzle 20 px from a ring drawn 6 px from the middle.
    """
    img = blank(BOSS_W, BOSS_H)
    cx = BOSS_W // 2
    feet = BOSS_H - 1

    # Legs. Two of them, planted, with the feet ON the last row.
    for hip_x in (7, 21):
        outline(img, hip_x, 35, hip_x + 7, 40, STEEL, DARK, LIT)
        box(img, hip_x - 1, 41, hip_x + 8, feet, DARK)
        box(img, hip_x, 41, hip_x + 7, 41, STEEL)

    # Chassis -- the widest thing in the picture. It stops at x 32 so the
    # two arms below are OUTSIDE it: an arm drawn on top of the torso is
    # a texture, not a weapon, and this boss's two reaches are what a
    # player has to read before either of them is used.
    outline(img, 1, 12, 32, 34, STEEL, DARK, LIT)

    # Vents down the cold side.
    for y in (17, 20, 23):
        box(img, 4, y, 12, y, DARK)

    # Head and visor.
    outline(img, 13, 2, 26, 12, STEEL, DARK, EDGE)
    box(img, 18, 5, 24, 7, EMBER)
    box(img, 22, 5, 24, 6, GLARE)

    # The blade arm, high and forward: the melee half, drawn at the reach
    # the spec names -- `guard_strike_px` 26 against floor one's 16.
    box(img, 30, 16, 35, 24, DARK)
    box(img, 31, 17, 34, 23, STEEL)
    box(img, 35, 19, BOSS_W - 1, 22, DARK)
    box(img, 36, 20, BOSS_W - 1, 21, EDGE)
    box(img, BOSS_W - 1, 19, BOSS_W - 1, 22, EDGE)

    # The cannon, low and forward: the ranged half. Its bore is centred
    # on row 30, which is the canvas row the body's own y = 0 lands on
    # once `fit_sprite_to_texture()` has aimed the sprite -- so the wave
    # is drawn leaving from where it actually leaves.
    box(img, 32, 27, BOSS_W - 1, 33, DARK)
    box(img, 33, 28, BOSS_W - 2, 32, STEEL)
    box(img, 38, 29, BOSS_W - 1, 31, EMBER)
    box(img, 41, 30, BOSS_W - 1, 30, GLARE)
    return img


def robot_crawler() -> Image.Image:
    """Low, wide, six-legged. Ink starts at row 17 and not above it."""
    img = blank(CRAWLER_W)
    cx = CRAWLER_W // 2

    # Legs first, so the shell draws over their tops.
    for leg_x in (2, 6, 10, 14, 17):
        box(img, leg_x, 24, leg_x, FEET_ROW, DARK)
        box(img, leg_x - 1, FEET_ROW, leg_x + 1, FEET_ROW, DARK)

    # The shell.
    outline(img, 1, 19, CRAWLER_W - 2, 25, STEEL, DARK, LIT)
    # One eye, forward. The guard's single red eye at x 11 is the thing
    # this is quoting; a crawler is the same idea with less of it.
    box(img, CRAWLER_W - 5, 21, CRAWLER_W - 4, 22, EMBER)
    # A stub antenna, the only thing that breaks row 19 -- and it stops at
    # 17, which is the line this creature is not allowed above.
    box(img, cx - 2, CRAWLER_TOP, cx - 2, 19, DARK)
    box(img, cx - 2, CRAWLER_TOP, cx - 2, CRAWLER_TOP, EMBER)
    return img


def emp_wave() -> Image.Image:
    """14 x 10 -- `emp_wave.tscn`'s box, drawn.

    Travelling right by convention; `emp_wave.gd` mirrors it with
    `scale.x`, the way `magic_bolt.gd` already does.
    """
    img = blank(14, 10)
    box(img, 0, 4, 13, 5, EMBER)
    box(img, 2, 3, 11, 6, EMBER)
    box(img, 4, 2, 9, 7, EMBER)
    box(img, 3, 4, 10, 5, GLARE)
    # Two arcs, so it reads as a wave front and not as a pellet.
    box(img, 12, 1, 12, 8, EMBER)
    box(img, 13, 3, 13, 6, GLARE)
    box(img, 0, 2, 0, 7, EMBER)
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


def main() -> int:
    watched = {name: hashlib.sha256((OUT / name).read_bytes()).hexdigest()
               for name in ("guard.png", "slime_boss.png", "slime_minion.png")}

    boss = robot_boss()
    crawler = robot_crawler()
    wave = emp_wave()

    for name, img in (("robot_boss", boss), ("robot_crawler", crawler)):
        path = OUT / f"{name}.png"
        img.save(path)
        x0, x1, y0, y1 = ink_bounds(img)
        print(f"wrote {name}.png {img.width}x{img.height} "
              f"ink x {x0}..{x1} y {y0}..{y1}")
        assert y1 == img.height - 1, \
            f"{name}: feet on row {y1} of a {img.height}-row canvas"

    wave.save(OUT / "emp_wave.png")
    wx0, wx1, wy0, wy1 = ink_bounds(wave)
    print(f"wrote emp_wave.png {wave.width}x{wave.height} "
          f"ink x {wx0}..{wx1} y {wy0}..{wy1}")
    assert (wave.width, wave.height) == (14, 10), "the wave is not its own box"

    bx0, bx1, btop, _ = ink_bounds(boss)
    cx0, cx1, ctop, _ = ink_bounds(crawler)
    assert (bx1 - bx0) > (cx1 - cx0), "the boss is not wider than its crawlers"
    assert ctop >= CRAWLER_TOP, \
        f"a crawler is not low: its ink starts at row {ctop}"
    assert btop <= 6, "the boss does not fill its canvas"
    # The whole point of the second draft. A boss the height of the body
    # box is a boss the height of the player.
    assert boss.height > CANVAS_H, \
        f"the boss is {boss.height} rows: no taller than the thing it fights"
    assert crawler.height == CANVAS_H, f"a crawler is {crawler.height} rows"

    with Image.open(OUT / "slime_boss.png") as s:
        sx0, sx1, _, _ = ink_bounds(s.convert("RGBA"))
    assert (bx1 - bx0) > (sx1 - sx0), \
        "floor two's boss is no bigger than floor one's"

    for name, before in watched.items():
        after = hashlib.sha256((OUT / name).read_bytes()).hexdigest()
        assert before == after, f"{name} was touched"
    print(f"robot ink {bx1 - bx0 + 1} x {boss.height} px, crawler "
          f"{cx1 - cx0 + 1} (top row {ctop}), slime {sx1 - sx0 + 1} wide; "
          f"{', '.join(watched)} untouched")
    return 0


if __name__ == "__main__":
    sys.exit(main())
