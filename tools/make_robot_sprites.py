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

from PIL import Image, ImageDraw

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
    img = blank(BOSS_W, BOSS_H)
    d = ImageDraw.Draw(img)
    ink, shadow, iron, edge = "#101323", "#27263a", "#4b5265", "#97b0ba"
    copper, rust = "#bd6232", "#793a2b"

    def plate(x, y, w, h, fill):
        d.polygon([(x,y+3),(x+3,y),(x+w-2,y),(x+w,y+2),(x+w,y+h-2),
                   (x+w-2,y+h),(x+2,y+h),(x,y+h-2)], fill, ink)
        d.line([(x+1,y+4),(x+4,y+1),(x+w-2,y+1)], edge)
        d.line((x+2,y+h-2,x+w-2,y+h-2), shadow, 2)

    # Pistons, toe plates, exhaust stacks, then the near arm over the torso.
    for x in (8,24):
        d.rectangle((x+1,29,x+9,40), ink)
        for dx in (3,7):
            d.line((x+dx,31,x+dx,39),copper,2)
        plate(x,34,11,6,iron)
        plate(x-1,38,14,5,shadow)
        d.line((x+8,40,x+11,40),EMBER)
    for x,y in ((5,5),(11,1)):
        d.rectangle((x,y,x+5,20),ink)
        d.rectangle((x+1,y+2,x+3,14),iron)
        d.line((x+1,y+1,x+4,y+1),edge)
        for j in (4,7):
            d.line((x+1,y+j,x+3,y+j),EMBER)
    plate(8,12,27,21,iron)
    plate(16,3,15,13,iron)
    d.rectangle((21,8,31,12),ink)
    d.line((22,9,30,9),EMBER,2)
    d.line((26,9,29,9),"#fff3ba")
    for x in (22,25,28):
        d.line((x,12,x,14),shadow)
    plate(29,15,11,11,rust)
    plate(31,25,12,10,iron)
    d.rectangle((39,27,43,33),ink)
    d.rectangle((40,28,42,32),EMBER)
    d.line((42,29,42,31),GLARE)
    for r,c in [(9,ink),(8,copper),(7,shadow),(6,ink),(5,"#b63820"),(4,EMBER),(2,GLARE),(1,"#fffad3")]:
        d.ellipse((22-r,23-r,22+r,23+r), c)
    for y in (20,23,26):
        d.line((17,y,26,y),shadow if y != 23 else GLARE)
    plate(1,11,15,13,iron)
    d.polygon([(2,18),(6,13),(13,13),(10,17),(6,17),(3,21)],copper)
    d.line((5,14,10,14),GLARE)
    d.line((4,21,12,21),ink)
    plate(0,24,13,11,shadow)
    for x in (2,6,10):
        d.rectangle((x,27,x+1,33),iron)
        d.line((x,27,x+1,27),EMBER)
    return img


def robot_crawler() -> Image.Image:
    img = blank(CRAWLER_W)
    d = ImageDraw.Draw(img)
    d.polygon([(0,24),(4,18),(13,17),(19,22),(18,26),(1,26)],DARK)
    d.line([(2,23),(5,19),(13,18),(16,21)],LIT,2)
    d.rectangle((11,21,18,23),"#101425")
    d.line((13,22,17,22),EMBER)
    d.point((16,22),GLARE)
    for x in (0,6,12):
        d.line([(x,27),(x+2,24),(x+4,24),(x+6,27)],DARK,2)
        d.line((x+1,26,x+3,24),EDGE)
    d.rectangle((5,21,7,22),EMBER)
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
