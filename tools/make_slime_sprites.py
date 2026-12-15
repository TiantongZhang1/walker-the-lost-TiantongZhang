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

from PIL import Image

OUT = pathlib.Path(__file__).resolve().parent.parent / "godot" / "assets" / "sprites"

CLEAR = (0, 0, 0, 0)

# The feet row every figure in this game shares.
FEET_ROW = 27
CANVAS_H = 28

BOSS_W = 32
MINION_W = 16

# A cold-water green. Floor one is the flooded dungeon and its palette is
# blue-grey, so the slime is the one warm-ish thing in the room -- which is
# how a player finds it without a label, §8 being [decided] that there is
# no label.
RIM = (0x24, 0x5A, 0x38, 255)
BODY = (0x3C, 0x86, 0x52, 255)
LIT = (0x5F, 0xB8, 0x76, 255)
SHEEN = (0xB8, 0xE8, 0xC4, 255)
EYE = (0x10, 0x18, 0x14, 255)


def dome(w: int, blob_h: int) -> Image.Image:
    """A slime: flat on the floor, domed on top, lit from the upper left.

    The silhouette is a quarter ellipse per row -- `half = max * sqrt(1 -
    (1 - t)^2)` -- which widens fast near the top and flattens near the
    base, the way something heavy and soft actually sits.
    """
    img = Image.new("RGBA", (w, CANVAS_H), CLEAR)
    px = img.load()
    bottom = FEET_ROW
    top = bottom - blob_h + 1
    # `(w - 1) / 2` for both, so the dome is symmetric about the canvas
    # centre. `(w - 2) / 2` leaves an odd column over at even widths and
    # the blob sits half a pixel left of the body box it is drawn on.
    max_half = (w - 1) / 2.0
    cx = (w - 1) / 2.0

    for y in range(top, bottom + 1):
        t = (y - top + 1) / float(blob_h)
        half = max_half * math.sqrt(max(0.0, 1.0 - (1.0 - t) ** 2))
        if half < 0.6:
            continue
        lo = int(math.floor(cx - half + 0.5))
        hi = int(math.floor(cx + half + 0.5))
        for x in range(lo, hi + 1):
            if not (0 <= x < w):
                continue
            edge = x <= lo or x >= hi or y >= bottom
            # Lit from the upper left, the way every sprite in this game is.
            lean = (x - cx) / max(half, 1.0) + (y - top) / float(blob_h)
            px[x, y] = RIM if edge else (LIT if lean < -0.35 else BODY)

    # The sheen: a short highlight on the upper-left shoulder.
    sheen_y = top + max(1, blob_h // 4)
    sheen_x = int(cx - max_half * 0.45)
    for dx in range(max(2, w // 8)):
        for dy in range(max(1, blob_h // 9)):
            x, y = sheen_x + dx, sheen_y + dy
            if 0 <= x < w and 0 <= y <= bottom and px[x, y] != CLEAR:
                px[x, y] = SHEEN

    # Two eyes, set low and wide, which is what makes a blob a creature.
    eye_y = bottom - max(2, blob_h // 3)
    gap = max(2, int(max_half * 0.45))
    for sx in (-gap, gap):
        for dy in range(max(1, blob_h // 7)):
            x, y = int(round(cx + sx)), eye_y + dy
            if 0 <= x < w and px[x, y] != CLEAR:
                px[x, y] = EYE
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
