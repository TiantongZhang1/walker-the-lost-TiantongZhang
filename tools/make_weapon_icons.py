"""The four HUD icons: what the player is actually holding, drawn small.

    python tools/make_weapon_icons.py

A10 run 21. The author asked for the held weapon to be shown as an icon on
the player's UI. **The weapon sprites themselves cannot be that icon**: the
sword is 3 x 26 and the staff 3 x 26, which at HUD size is a vertical line
three pixels wide. An icon has to read at a glance in a 640 x 360 window, so
it is drawn diagonally across its own 16 x 16 square -- the shape a weapon
makes when it is being held rather than when it is standing upright in a rig.

**The palettes are the weapons' own**, copied from `make_sprites.py`,
`make_weapon_sprites.py` and `make_blade_sprites.py` so that the thing in
the corner is the colour of the thing in the hand. They are copied rather
than imported for `make_blade_sprites.py`'s stated reason, and the four
icons are asserted to be four different pictures below.

**It writes four files and nothing else.** Every sprite that already existed
is hashed before and after, and the script fails if any of them moved.
"""
import hashlib
import pathlib
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "godot" / "assets" / "sprites"

CLEAR = (0, 0, 0, 0)
SIZE = 16

# --- copied from the three sprite scripts, and asserted different below ---
STEEL = (0x9A, 0xA7, 0xBD, 255)
STEEL_DK = (0x5E, 0x64, 0x72, 255)
GRIP = (0x16, 0x23, 0x3D, 255)
KEEN = (0xDC, 0xE6, 0xF2, 255)
KEEN_GLOW = (0xA8, 0xC8, 0xE8, 255)
SHAFT_DARK = (0x3A, 0x2A, 0x1E, 255)
SHAFT_LIT = (0x6B, 0x4F, 0x35, 255)
BIND = (0x8A, 0x7A, 0x52, 255)
ORB_CORE = (0xDE, 0xF2, 0xFF, 255)
ORB_EDGE = (0x4F, 0xA8, 0xE8, 255)

# The three sword icons share one hilt and differ only in where the tip is,
# which is the whole point: the first upgrade is length and the second is
# not. `sword_keen` is the SAME diagonal as `sword_long`, in a paler steel,
# with the cut drawn leaving it.
HILT = (3, 12)
TIP_SHIPPED = (10, 5)
TIP_LONG = (13, 2)


def _line(px, a, b, colour):
    """Inclusive integer line. The icons are all 45 degrees, so this is
    exact rather than approximate, but it is written generally so a future
    icon at another angle does not need a second routine."""
    steps = max(abs(b[0] - a[0]), abs(b[1] - a[1]))
    for i in range(steps + 1):
        t = i / steps
        px[round(a[0] + (b[0] - a[0]) * t),
           round(a[1] + (b[1] - a[1]) * t)] = colour


def _put(px, x, y, colour):
    if 0 <= x < SIZE and 0 <= y < SIZE:
        px[x, y] = colour


def sword_icon(tip, lit, dark) -> Image.Image:
    """Hilt bottom-left, tip top-right, lit on top and shadowed beneath.

    The two-tone is the sprite's own trick seen side-on: the sword in the
    rig is lit down one COLUMN, and an icon held at 45 degrees is lit along
    one EDGE. Same light, same sword.
    """
    img = Image.new("RGBA", (SIZE, SIZE), CLEAR)
    px = img.load()
    # The shadow first, so the lit edge is drawn over it where they meet.
    _line(px, (HILT[0] + 1, HILT[1] + 1), (tip[0] + 1, tip[1] + 1), dark)
    _line(px, HILT, tip, lit)
    # One crossguard, across the blade rather than along it.
    _put(px, HILT[0] - 1, HILT[1] - 1, dark)
    _put(px, HILT[0] + 1, HILT[1] + 1, dark)
    # Two of grip, continuing past the hand.
    _put(px, HILT[0] - 1, HILT[1] + 1, GRIP)
    _put(px, HILT[0] - 2, HILT[1] + 2, GRIP)
    return img


def keen_icon() -> Image.Image:
    """The long blade in the keen steel, with the cut just off its edge.

    The crescent sits off the blade's edge and to the +x side of it,
    because that is the direction `sword_wave.tscn` actually travels: the
    cut leaves the edge and flies forward, it does not continue the blade.
    """
    img = sword_icon(TIP_LONG, KEEN, STEEL_DK)
    px = img.load()
    for x, y in ((14, 5), (15, 6), (15, 7), (14, 8)):
        _put(px, x, y, KEEN)
    _put(px, 14, 6, KEEN_GLOW)
    _put(px, 14, 7, KEEN_GLOW)
    return img


def staff_icon() -> Image.Image:
    """A shaft with the orb at the leading end, bound once.

    The orb is two by two rather than a single pixel: one lit pixel at a
    tip is a highlight and reads as the same sword again.
    """
    img = Image.new("RGBA", (SIZE, SIZE), CLEAR)
    px = img.load()
    _line(px, (HILT[0] + 1, HILT[1] + 1), (11, 6), SHAFT_DARK)
    _line(px, HILT, (10, 5), SHAFT_LIT)
    _put(px, 6, 9, BIND)
    _put(px, 7, 10, BIND)
    for x, y in ((11, 3), (12, 4)):
        _put(px, x, y, ORB_CORE)
    for x, y in ((10, 3), (11, 2), (12, 3), (11, 4), (12, 5), (13, 4)):
        _put(px, x, y, ORB_EDGE)
    return img


def _hash(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    before = {p.name: _hash(p) for p in sorted(OUT.glob("*.png"))}

    made = {
        "icon_sword.png": sword_icon(TIP_SHIPPED, STEEL, STEEL_DK),
        "icon_sword_long.png": sword_icon(TIP_LONG, STEEL, STEEL_DK),
        "icon_sword_keen.png": keen_icon(),
        "icon_staff.png": staff_icon(),
    }
    for name, img in made.items():
        img.save(OUT / name)
        ink = sum(1 for p in img.getdata() if p[3])
        print("  wrote %-22s %d x %d   %d inked px"
              % (name, img.size[0], img.size[1], ink))

    # Four different pictures, or the HUD is telling the player nothing.
    seen = {}
    for name, img in made.items():
        assert img.size == (SIZE, SIZE), name
        key = tuple(img.getdata())
        assert key not in seen, "%s and %s are the same picture" % (name, seen[key])
        seen[key] = name
    def inked(name):
        return sum(1 for p in made[name].getdata() if p[3])
    assert inked("icon_sword_long.png") > inked("icon_sword.png"), \
        "the drawn-out sword is not drawn longer than the one it replaces"
    assert inked("icon_sword_keen.png") > inked("icon_sword_long.png"), \
        "the keen sword has not got the cut beside it"
    print("  four different pictures; long %d > shipped %d inked px"
          % (inked("icon_sword_long.png"), inked("icon_sword.png")))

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
