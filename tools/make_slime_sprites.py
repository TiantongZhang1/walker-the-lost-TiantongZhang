"""Writes floor one's boss and its minions: a giant slime and small ones.

Run from the repository root:

    python -I tools/make_slime_sprites.py

**Why a slime, and why it is still OREN.** The design document's §6 says a
boss is "a named predecessor the miasma has made into something else", and
§7.5 is [decided] that hitting one is a rescue rather than a kill. So the
giant slime IS floor one's predecessor -- what the flooded dungeon made of
the guard who went down first -- and `human_texture` is still
`guard_human.png`. Beating it turns it back into him.

**The feet row is 27 and that is not negotiable.** `make_boss_sprites.py`
asserts it of all four boss sprites for the same reason this one does:
`guard.tscn` centres `Sprite2D` on a body whose own box is 10 x 28, so a
sprite whose ink stops short of row 27 floats, and one that runs past it
sinks. Every figure in this game stands on the same floor surface.

**The boss is WIDE, not TALL.** 32 x 28 against the guard's 16 x 28. Height
is what `health_pips.gd` places its row against and what the body box is;
width is free, and a dome twice as wide reads as "big" without moving one
number anything else depends on. `guard.gd`'s `bulk` widens the HURTBOX to
match -- never the body box, so the slime pushes through the world exactly
as a guard does.

**`guard.png` is never touched.** `make_sprites.py` and
`make_guard_sprite.py` own the originals; this script asserts their bytes
are identical before and after it runs.
"""

from __future__ import annotations

import hashlib
import math
import pathlib
import sys

from PIL import Image, ImageDraw

OUT = pathlib.Path(__file__).resolve().parent.parent / "godot" / "assets" / "sprites"

CLEAR = (0, 0, 0, 0)

# The feet row every figure in this game shares.
FEET_ROW = 27
CANVAS_H = 28

BOSS_W = 32
MINION_W = 16

def dome(w: int, blob_h: int) -> Image.Image:
    # Two pools of light: cold surface reflections and a captive amber eye.
    img = Image.new("RGBA", (w, CANVAS_H), CLEAR)
    d = ImageDraw.Draw(img)
    big = w == BOSS_W
    y = CANVAS_H - blob_h
    dark, blue, jade, mint = "#0b1629", "#154053", "#179478", "#55f4ae"
    if big:
        # The broken crown is a piece of the drowned guard's old armour.
        d.polygon([(7,12),(5,3),(11,6),(14,0),(17,6),(24,2),(22,12)], dark)
        d.polygon([(8,11),(6,5),(12,8),(14,2),(17,8),(23,4),(21,11)], "#ae6334")
        d.line([(8,10),(6,5),(12,8),(14,2),(17,8),(23,4),(22,7)], "#ffe291")
        d.rectangle((13,6,15,9), "#803944")
        d.point((14,7), "#fff5be")
    for j in range(blob_h):
        t = j / (blob_h - 1)
        half = int((w / 2 - 2) * math.sqrt(1 - (1 - t) ** 2)) + 1
        lo = w // 2 - half
        hi = w - lo - 1
        if j == blob_h - 1:
            lo, hi = 2, w-3
        d.line((lo,y+j,hi,y+j),dark)
        if 0 < j < blob_h - 1:
            d.line((lo+1,y+j,hi-1,y+j),blue)
            if t < .82:
                d.line((lo+2,y+j,hi-2,y+j), jade if t < .49 else "#126163")
            d.point((lo+1,y+j),mint if t < .65 else jade)
            d.point((hi-1,y+j),"#37cca0" if t < .55 else "#1a7674")
    if big:
        d.polygon([(2,23),(5,16),(9,15),(10,20),(16,23),(24,21),
                   (28,16),(30,24),(24,26),(18,24),(11,26)], "#167569")
        d.ellipse((8,11,25,23), "#123448", "#3fb28d")
        d.polygon([(10,14),(17,16),(24,13),(22,20),(17,22),(12,19)], dark)
        for x,dy in [(13,0),(21,-1)]:
            d.ellipse((x-2,16+dy,x+2,20+dy),"#dc6939")
            d.rectangle((x-1,16+dy,x+1,18+dy),"#ffe066")
            d.point((x,17+dy),"#fffde4")
        for x,h in [(5,4),(9,2),(19,2),(26,5)]:
            d.ellipse((x-3,25-h,x+2,26),"#158b77")
            d.line((x-2,25-h,x,25-h),mint)
        d.line([(5,15),(9,11),(13,10),(17,10)],mint,2)
        d.line((8,12,10,11),"#f1fff1")
        for x,h in [(3,11),(27,10),(29,5),(7,19),(24,13),(17,24)]:
            d.ellipse((x-1,h-1,x+1,h+1),"#23b494")
            d.point((x,h-1),"#bdffce")
    else:
        d.line([(2,21),(5,18),(9,17)],mint)
        d.line((4,19,5,18),"#edffff")
        for x in (6,11):
            d.rectangle((x-1,21,x+1,24),dark)
            d.line((x,22,x,23),"#ffcd65")
        d.line((2,25,5,26),jade)
        d.point((12,19),mint)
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
    guard = OUT / "guard.png"
    before = hashlib.sha256(guard.read_bytes()).hexdigest()

    # The boss fills its canvas; a minion is the same creature small, and
    # its blob is short enough that the 16 x 28 canvas reads as mostly air.
    boss = dome(BOSS_W, 20)
    minion = dome(MINION_W, 12)

    for name, img in (("slime_boss", boss), ("slime_minion", minion)):
        path = OUT / f"{name}.png"
        img.save(path)
        x0, x1, y0, y1 = ink_bounds(img)
        print(f"wrote {name}.png {img.width}x{img.height} "
              f"ink x {x0}..{x1} y {y0}..{y1}")
        assert y1 == FEET_ROW, f"{name}: feet on row {y1}, wanted {FEET_ROW}"
        assert img.height == CANVAS_H, f"{name}: {img.height} rows"

    bx0, bx1, _, by0 = ink_bounds(boss)
    mx0, mx1, _, _ = ink_bounds(minion)
    assert (bx1 - bx0) > (mx1 - mx0) * 2 - 2, "the boss is not visibly bigger"

    with Image.open(guard) as g:
        gx0, gx1, _, _ = ink_bounds(g.convert("RGBA"))
    assert (bx1 - bx0) > (gx1 - gx0), \
        "the boss is no wider than the guard it replaces"
    assert boss.tobytes() != minion.tobytes(), "boss and minion are one picture"

    after = hashlib.sha256(guard.read_bytes()).hexdigest()
    assert before == after, "guard.png was touched"
    print(f"boss ink {bx1 - bx0 + 1} px wide, minion {mx1 - mx0 + 1}, "
          f"guard {gx1 - gx0 + 1}; guard.png untouched")
    return 0


if __name__ == "__main__":
    sys.exit(main())
