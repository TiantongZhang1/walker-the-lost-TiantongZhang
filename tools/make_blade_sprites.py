"""The two blades the blacksmith reforges, and the cut the second one throws.

    python tools/make_blade_sprites.py

A10 run 20. The author asked for two upgrades on the sword line: the first
after floor one makes the blade longer, the second after floor three makes a
swing throw a cut.

**The geometry is COPIED from `make_sprites.py`, not imported from it**, and
this script asserts the copy is faithful by redrawing the SHIPPED sword at
`SWORD_LEN` 26 and comparing it, pixel for pixel, with the committed
`sword.png`. §9.0.14 took the same precaution between `make_guard_sprite.py`
and `make_boss_sprites.py` and for the same reason: an import makes a change
to the starting sword silently repaint two others, and a copy with no check
goes stale the first time somebody edits either file.

**It writes three files and nothing else.** Every sprite that already existed
is hashed before and after, and the script fails if any of them moved --
`make_undead_sprites.py` and `make_clergy_sprites.py` do the same.
"""
import hashlib
import pathlib
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "godot" / "assets" / "sprites"

CLEAR = (0, 0, 0, 0)

# --- copied from tools/make_sprites.py, and asserted against it below -----
SHIPPED_LEN = 26
GRIP_ROWS = 5                     # SWORD_EDGE there is SWORD_LEN - 5
STEEL = (0x9A, 0xA7, 0xBD, 255)
STEEL_DK = (0x5E, 0x64, 0x72, 255)
GRIP = (0x16, 0x23, 0x3D, 255)

# --- this script's own ----------------------------------------------------
# **A hand's width, and the number is the blacksmith's sentence.** 26 -> 34
# is +8 px, which at this game's 16 px = 1 m is half a metre of blade. The
# hitbox follows it by ratio rather than by a second number -- see
# `Weapon.blade_px` and `player.gd::_fit_hitbox_to_blade`.
LONG_LEN = 34
# The keen blade is the SAME LENGTH as the long one. The second upgrade is
# not more reach; it is the cut leaving the steel. A player who got longer
# twice would read the second one as more of the first.
KEEN_LEN = LONG_LEN
# The keen edge, one shade off the character's own steel so the change is
# visible in a 640 x 360 window without the sword stopping being this
# character's sword.
KEEN = (0xDC, 0xE6, 0xF2, 255)
KEEN_GLOW = (0xA8, 0xC8, 0xE8, 255)

# The cut it throws. Taller than it is wide, because it is a sword's arc
# leaving the sword and not a bolt of magic -- the staff already has one of
# those and they must not read as the same attack.
WAVE_W, WAVE_H = 6, 18


def blade(length: int, lit, dark, edge_lit=None) -> Image.Image:
    """`make_sprites.py::sword()`, with the length and the two greys open.

    3 px wide, hilt at the BOTTOM so the pivot sits in the hand, blunted
    tip, one row of crossguard, `GRIP_ROWS` of grip.
    """
    edge = length - GRIP_ROWS
    img = Image.new("RGBA", (3, length), CLEAR)
    px = img.load()
    for y in range(0, edge):
        px[0, y] = edge_lit if edge_lit is not None else lit
        px[1, y] = lit
        px[2, y] = dark
    px[1, 0] = dark
    for x in range(3):
        px[x, edge] = dark
    for y in range(edge + 1, length):
        px[1, y] = GRIP
    return img


def wave() -> Image.Image:
    """A thin crescent, bowed forward, brightest in its middle.

    It travels +x, so column 0 is its trailing edge and column `WAVE_W - 1`
    its leading one. The bow is a parabola in the row index: the middle of
    the arc is one pixel further forward than its ends, which is what makes
    it read as a slice rather than as a wall.
    """
    img = Image.new("RGBA", (WAVE_W, WAVE_H), CLEAR)
    px = img.load()
    mid = (WAVE_H - 1) / 2.0
    for y in range(WAVE_H):
        # 0 at the ends, 1 in the middle.
        t = 1.0 - ((y - mid) / mid) ** 2
        bow = int(round(t * 2.0))
        thick = 1 + int(round(t * 2.0))
        head = WAVE_W - 1 - (2 - bow)
        for k in range(thick):
            x = head - k
            if 0 <= x < WAVE_W:
                px[x, y] = KEEN if k == 0 else KEEN_GLOW
    return img


def _hash(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    before = {p.name: _hash(p) for p in sorted(OUT.glob("*.png"))}

    # The copy is faithful or this script stops. Redraw the shipped sword
    # with the copied code and compare it with the committed file.
    shipped = OUT / "sword.png"
    mine = blade(SHIPPED_LEN, STEEL, STEEL_DK)
    theirs = Image.open(shipped).convert("RGBA")
    if mine.size != theirs.size or list(mine.getdata()) != list(theirs.getdata()):
        print("the copied geometry no longer reproduces sword.png. "
              "make_sprites.py has changed and this file has not.")
        return 1
    print("  copy check: redrawing sword.png from the copied code is "
          "pixel-identical  (%d x %d)" % theirs.size)

    made = {
        "sword_long.png": blade(LONG_LEN, STEEL, STEEL_DK),
        "sword_keen.png": blade(KEEN_LEN, KEEN, STEEL_DK, edge_lit=KEEN_GLOW),
        "sword_wave.png": wave(),
    }
    for name, img in made.items():
        img.save(OUT / name)
        ink = sum(1 for p in img.getdata() if p[3])
        print("  wrote %-18s %d x %d   %d inked px"
              % (name, img.size[0], img.size[1], ink))

    # The long blade is longer than the shipped one, the keen one is the
    # same length as the long one, and both still have their hilt at the
    # bottom. Stated here because a generator that quietly draws the wrong
    # thing is worse than one that fails.
    assert made["sword_long.png"].size[1] > theirs.size[1]
    assert made["sword_keen.png"].size[1] == made["sword_long.png"].size[1]
    assert made["sword_long.png"].size[0] == theirs.size[0] == 3
    for name in ("sword_long.png", "sword_keen.png"):
        px = made[name].load()
        assert px[1, made[name].size[1] - 1] == GRIP, "%s has no grip" % name
    # The tip is dark on both, so the EDGE is what has to differ.
    keen_cols = {made["sword_keen.png"].load()[x, 4] for x in range(3)}
    long_cols = {made["sword_long.png"].load()[x, 4] for x in range(3)}
    assert keen_cols != long_cols, "the two blades are the same picture"

    after = {p.name: _hash(p) for p in sorted(OUT.glob("*.png"))}
    moved = [n for n, h in before.items() if after.get(n) != h]
    if moved:
        print("  THIS SCRIPT MOVED SPRITES IT DOES NOT OWN: %s" % moved)
        return 1
    print("  %d sprite(s) that already existed: none of them moved"
          % len(before))
    return 0


if __name__ == "__main__":
    sys.exit(main())
