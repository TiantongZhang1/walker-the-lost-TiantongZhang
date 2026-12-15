"""Writes the staff and its magic bolt.

Run from the repository root:

    python -I tools/make_weapon_sprites.py

**It never touches `sword.png`.** `tools/make_sprites.py` owns that file and
`tools/check_sword_reach.py` asserts its length against `SWORD_LEN` in four
places; a second script writing it would be a fifth copy of a number this
repository has already been bitten by three times.

**The staff is the sword's exact canvas, 3 x 26.** `player.tscn` puts
`Blade` at `offset = (0, -13)`, which is `-LEN/2`, and the swing clip keys
`Blade:visible` -- so a staff of any other height would hang off the hand
and every one of `test_swing_clip.gd`'s 79 checks would be describing a
weapon the player no longer holds. The weapon changes what a swing DOES,
never where the arm is or how long it takes.
"""

from __future__ import annotations

import pathlib
import sys

from PIL import Image

OUT = pathlib.Path(__file__).resolve().parent.parent / "godot" / "assets" / "sprites"

CLEAR = (0, 0, 0, 0)

# Same canvas as the sword, for the reason in the module docstring.
STAFF_LEN = 26
# The orb is the top ORB_ROWS; everything below it is shaft. Three rows
# because two reads as a blunt end and four starts to look like a torch.
ORB_ROWS = 3

SHAFT_DARK = (0x3A, 0x2A, 0x1E, 255)
SHAFT_LIT = (0x6B, 0x4F, 0x35, 255)
BIND = (0x8A, 0x7A, 0x52, 255)
ORB_CORE = (0xDE, 0xF2, 0xFF, 255)
ORB_EDGE = (0x4F, 0xA8, 0xE8, 255)

BOLT_W, BOLT_H = 10, 6
BOLT_CORE = (0xEA, 0xF7, 0xFF, 255)
BOLT_MID = (0x6C, 0xC2, 0xF2, 255)
BOLT_TAIL = (0x2E, 0x6F, 0xA8, 200)


def staff() -> Image.Image:
    """A shaft with a lit orb at the tip.

    Column 0 is the shadowed side and column 2 the lit one, which is the
    same two-tone trick `make_sprites.py` uses on the sword's blade so the
    two weapons read as belonging to one game.
    """
    img = Image.new("RGBA", (3, STAFF_LEN), CLEAR)
    px = img.load()
    for y in range(ORB_ROWS, STAFF_LEN):
        px[0, y] = SHAFT_DARK
        px[1, y] = SHAFT_LIT
        px[2, y] = SHAFT_DARK
    # Two bindings down the shaft, so it reads as made rather than cut.
    for y in (ORB_ROWS + 3, STAFF_LEN - 8):
        for x in range(3):
            px[x, y] = BIND
    # The orb. Row 0 is the brightest, which puts the light at the tip --
    # the end that leads a swing.
    for y in range(ORB_ROWS):
        for x in range(3):
            px[x, y] = ORB_CORE if (x == 1 and y <= 1) else ORB_EDGE
    return img


def bolt() -> Image.Image:
    """The projectile, pointing east.

    `magic_bolt.gd` flips it with `scale.x` for a westward shot, so the art
    is drawn once and facing is the node's business -- the lesson
    `CHANGE-BRIEF.md` 9.0.2 paid for when a hitbox did not follow a mirror.
    """
    img = Image.new("RGBA", (BOLT_W, BOLT_H), CLEAR)
    px = img.load()
    cy = BOLT_H // 2
    # A tail that thins to the west.
    for x in range(BOLT_W):
        t = x / float(BOLT_W - 1)
        if t < 0.45:
            if x % 2 == 0:
                px[x, cy] = BOLT_TAIL
            continue
        px[x, cy - 1] = BOLT_MID
        px[x, cy] = BOLT_CORE if t > 0.7 else BOLT_MID
        px[x, cy + 1] = BOLT_MID
    # The head, one column of pure core.
    for y in range(cy - 1, cy + 2):
        px[BOLT_W - 1, y] = BOLT_CORE
    return img


def ink_bounds(img: Image.Image):
    px = img.load()
    xs, ys = [], []
    for y in range(img.size[1]):
        for x in range(img.size[0]):
            if px[x, y][3] > 0:
                xs.append(x)
                ys.append(y)
    return (min(xs), max(xs), min(ys), max(ys))


def main() -> int:
    if not OUT.is_dir():
        print("no sprite directory at %s -- run from the repository root" % OUT)
        return 1

    sword = OUT / "sword.png"
    before = sword.read_bytes() if sword.is_file() else None

    images = {"staff.png": staff(), "magic_bolt.png": bolt()}
    for name, img in images.items():
        img.save(OUT / name)
        x0, x1, y0, y1 = ink_bounds(img)
        print("  wrote %-18s %dx%d   ink x %d..%d  y %d..%d"
              % (name, img.size[0], img.size[1], x0, x1, y0, y1))

    st = images["staff.png"]
    assert st.size == (3, STAFF_LEN), st.size
    _, _, sy0, sy1 = ink_bounds(st)
    assert (sy0, sy1) == (0, STAFF_LEN - 1), (sy0, sy1)
    assert st.load()[1, 0][3] > 0, "the orb must reach the very tip"

    bo = images["magic_bolt.png"]
    assert bo.size == (BOLT_W, BOLT_H), bo.size
    bx0, bx1, _, _ = ink_bounds(bo)
    assert bx1 == BOLT_W - 1, "the head must sit on the leading edge"
    assert bx0 == 0, "the tail must reach the trailing edge"

    after = sword.read_bytes() if sword.is_file() else None
    assert before == after, "this script must never write sword.png"

    print("  the staff is the sword's canvas, 3 x %d, and sword.png is untouched"
          % STAFF_LEN)
    return 0


if __name__ == "__main__":
    sys.exit(main())
