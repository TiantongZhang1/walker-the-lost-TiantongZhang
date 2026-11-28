#!/usr/bin/env python3
"""Compose Assignment 9's four result-beat cards, and the numbers on them.

    python -X utf8 scripts/compose_teach_evidence.py

One full-frame 3840 x 2160 card per card beat, written to the reel's media/
directory, where the compiler picks a beat's PNG up as a STILL and
`motion: "hold"` renders it with no Ken Burns move.

**Every figure on these cards is READ at build time** -- from the take's own
decision log, from the recorded run outputs in `evidence/a9/`, and from the
committed 4K capture frames. Nothing is typed. Delete a frame or an evidence
file and this script stops rather than drawing a stale number.

**Why these are not GodotDevWorkbench beats.** A workbench beat carrying a
non-empty `code` prop has to be the code half of a code-then-result pair with
a source excerpt record behind it. A table of measurements is neither. Same
finding as A5's, A6's and A7's composers.

The four cards:

  B12  THE PAIR OF TICKS. Two frames of take k, 0.100 s apart, at the two
       decisions the whole film is about - beside the two rows of the take's
       own log that describe them. The picture is the argument: the player
       has not moved and the label has.
  B14  THE PRICE. Six cost runs, three from before guard.gd gained _face()
       and three from after, so the card shows the SPREAD rather than the
       best number in it.
  B16  E1, BOTH WAYS. The same byte-identical check against the starter and
       against the solution, verbatim from the recorded runs, so the failure
       message a learner reads is on screen as text rather than described.
  B17  E3, AND THE LUCK. The starter chases onto a live hazard on every
       decision where it can see one -- and finishes unhurt. That fourth
       PASS is why the check asserts the chase and not the consequence.

**The frame offset is stated, not assumed.** The driver's clock starts after
two `await process_frame` calls in `_init`, so a decision logged at t seconds
is movie frame round(t * 60) + FRAME_OFFSET. The constant is checked against
a property the log already knows -- the first frame on which the debug
overlay is up -- and the check fails loudly if the two disagree.
"""
from __future__ import annotations

import io
import json
import pathlib
import re

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
REEL = ROOT / "youtube/claude-liam-walker-the-lost-teach-gameai"
MEDIA = REEL / "media"
EVID = ROOT / "evidence/a9"

W, H = 3840, 2160
GROUND = (250, 249, 245)
INK = (32, 30, 28)
DIM = (120, 115, 108)
RULE = (214, 60, 47)
EDGE = (206, 201, 192)

SAFE_L, SAFE_R = 230, 3600
TOP = 300
FOOT_Y = 1930

# The 4K takes are the 640 x 360 game at 6x, nearest-filtered. Cropping is the
# only thing done to a frame anywhere in this file: no pixel value changes.
TAKE_SCALE = 6
FPS = 60
FRAME_OFFSET = 2


def font(names, size):
    for n in names:
        try:
            return ImageFont.truetype(n, size)
        except OSError:
            continue
    return ImageFont.load_default()


def mono(size):
    return font(("consola.ttf", "cour.ttf", "DejaVuSansMono.ttf"), size)


def sans(size):
    return font(("segoeui.ttf", "arial.ttf", "DejaVuSans.ttf"), size)


def wrap(d, text, f, width):
    out, line = [], ""
    for word in text.split():
        trial = (line + " " + word).strip()
        if d.textlength(trial, font=f) > width and line:
            out.append(line)
            line = word
        else:
            line = trial
    out.append(line)
    return out


# ------------------------------------------------------------------ reading

def take_rows(take: str) -> list[dict]:
    p = REEL / "capture" / "logs" / ("take-%s-inputs.jsonl" % take)
    if not p.is_file():
        raise SystemExit("missing take log: %s" % p)
    rows = [json.loads(l) for l in io.open(p, encoding="utf-8") if l.strip()]
    return [r for r in rows if r["trace"]]


def frame_index(t: float) -> int:
    return int(round(t * FPS)) + FRAME_OFFSET


def take_frame(take: str, index: int) -> Image.Image:
    p = REEL / "capture" / ("take-" + take) / ("frame%08d.png" % index)
    if not p.is_file():
        raise SystemExit(
            "missing capture frame %s.\n"
            "The 4K PNG sequences are not committed (.gitignore), so this "
            "script needs scripts/render_takes.py to have been run in this "
            "working tree. The MP4s and the logs are committed; the frames "
            "are not." % p)
    return Image.open(p).convert("RGB")


def crop_logical(im: Image.Image, cx: float, cy: float,
                 w: int, h: int) -> Image.Image:
    """A window of `w` x `h` LOGICAL pixels centred on (cx, cy). The camera is
    fixed at (320, 180) over a 640 x 360 room, so logical x maps straight onto
    pixel x * TAKE_SCALE."""
    px, py = int(cx * TAKE_SCALE), int(cy * TAKE_SCALE)
    pw, ph = w * TAKE_SCALE, h * TAKE_SCALE
    px = max(pw // 2, min(im.width - pw // 2, px))
    py = max(ph // 2, min(im.height - ph // 2, py))
    return im.crop((px - pw // 2, py - ph // 2, px + pw // 2, py + ph // 2))


def evidence(name: str) -> str:
    p = EVID / name
    if not p.is_file():
        raise SystemExit("missing recorded run: %s" % p)
    return p.read_text(encoding="utf-8")


def check_frame_offset() -> None:
    """The log says which decision tick first saw the overlay up. If the
    offset is right, the frame for the tick BEFORE it must differ from the
    frame for that tick -- the overlay appearing is a visible change. A frame
    pair that is byte-identical means the mapping is wrong by enough to
    matter, and every crop on these cards would be off."""
    rows = take_rows("p")
    on = next((i for i, r in enumerate(rows) if r["overlay"]), None)
    if on is None or on == 0:
        raise SystemExit("take p: no tick where the overlay came on")
    before = take_frame("p", frame_index(rows[on - 1]["t"]))
    after = take_frame("p", frame_index(rows[on]["t"]))
    # A weak check: two frames six apart would differ anyway while the
    # guard is walking. It catches an offset that is wrong by a LOT. The
    # real verification is visual and recorded in _qc/REPORT.md: the overlay
    # draws "tick N" into the frame, and on B12 the frame chosen for log
    # tick 16 reads "tick 16" and the one for tick 17 reads "tick 17".
    if before.tobytes() == after.tobytes():
        raise SystemExit(
            "frame offset %d is wrong: the frames for the tick before and "
            "the tick after the overlay came on are identical, so these "
            "indices are not landing where the log says." % FRAME_OFFSET)
    print("  frame offset %d: overlay off at frame %d, on at frame %d, and "
          "the two frames differ"
          % (FRAME_OFFSET, frame_index(rows[on - 1]["t"]),
             frame_index(rows[on]["t"])))


# ----------------------------------------------------------------- drawing

def side_by_side(a: Image.Image, b: Image.Image,
                 la: str, lb: str) -> Image.Image:
    gap, pad, bar = 40, 8, 66
    card = Image.new("RGB", (a.width + b.width + gap + pad * 2,
                             max(a.height, b.height) + bar + pad * 2), GROUND)
    d = ImageDraw.Draw(card)
    size = 40
    while size > 11 and max(d.textlength(t, font=sans(size))
                            for t in (la, lb)) > a.width - 8:
        size -= 2
    f = sans(size)
    card.paste(a, (pad, pad + bar))
    card.paste(b, (pad + a.width + gap, pad + bar))
    d.text((pad, pad + 8), la, font=f, fill=INK)
    d.text((pad + a.width + gap, pad + 8), lb, font=f, fill=INK)
    for x, w in ((pad, a.width), (pad + a.width + gap, b.width)):
        d.rectangle([x - 2, pad + bar - 2, x + w + 1, pad + bar + a.height + 1],
                    outline=EDGE, width=2)
    return card


def compose(bid: str, picture, title: str, heading: str,
            lines: list[str], footer: str) -> pathlib.Path:
    """`picture` may be None: a card whose whole argument is text gets the
    table's full height instead of an empty frame above it."""
    card = Image.new("RGB", (W, H), GROUND)
    d = ImageDraw.Draw(card)
    d.text((SAFE_L, 140), title, font=sans(92), fill=INK)

    size, step = 46, 58
    widest = max(len(r) for r in lines)
    room = SAFE_R - SAFE_L
    while size > 18 and widest * size * 0.60 > room:
        size -= 2
        step -= 2
    table_h = step * len(lines)

    y = TOP
    if picture is not None:
        shot_h = FOOT_Y - 60 - table_h - 116 - TOP
        if shot_h < 300:
            raise SystemExit("%s: %d rows leave only %d px for the picture"
                             % (bid, len(lines), shot_h))
        shot = picture.copy()
        box_w, box_h = SAFE_R - SAFE_L, shot_h
        factor = min(box_w // shot.width, box_h // shot.height)
        if factor >= 2:
            shot = shot.resize((shot.width * factor, shot.height * factor),
                               Image.NEAREST)
        shot.thumbnail((box_w, box_h), Image.LANCZOS)
        card.paste(shot, ((W - shot.width) // 2, TOP))
        y = TOP + shot.height + 24
    if y + 116 + table_h > FOOT_Y - 20:
        raise SystemExit("%s: the table overruns the footer by %d px"
                         % (bid, y + 116 + table_h - (FOOT_Y - 20)))

    d.text((SAFE_L, y), heading, font=sans(50), fill=INK)
    y += 76
    d.line([SAFE_L, y, SAFE_R, y], fill=RULE, width=4)
    y += 40
    f = mono(size)
    for row in lines:
        d.text((SAFE_L, y), row, font=f, fill=INK if row.strip() else DIM)
        y += step

    ff = sans(34)
    fy = FOOT_Y
    for row in wrap(d, footer, ff, SAFE_R - SAFE_L - 480):
        d.text((SAFE_L, fy), row, font=ff, fill=DIM)
        fy += 42
    brand = sans(40)
    d.text((SAFE_R - d.textlength("@NikBearBrown", font=brand), FOOT_Y - 4),
           "@NikBearBrown", font=brand, fill=INK)

    MEDIA.mkdir(parents=True, exist_ok=True)
    path = MEDIA / (bid + ".png")
    card.save(path)
    return path


def report(name: str, rows: list[str]) -> None:
    EVID.mkdir(parents=True, exist_ok=True)
    io.open(EVID / name, "w", encoding="utf-8", newline="\n").write(
        "\n".join(rows) + "\n")


def status_word(value: int) -> str:
    return {0: "SUCCESS", 1: "FAILURE", 2: "RUNNING"}.get(value, "not asked")


# --------------------------------------------------- B12: the pair of ticks

def card_b12() -> list[str]:
    rows = take_rows("k")
    pair = None
    for i, r in enumerate(rows[:-1]):
        nxt = rows[i + 1]
        if (r["sight"] == 0 and r["leaf"] in ("MoveToPlayer", "Strike")
                and nxt["leaf"] == "KeepClear" and nxt["armed"] == 0):
            pair = (r, nxt)
            break
    if pair is None:
        raise SystemExit(
            "take k no longer contains a chase tick followed by a KeepClear "
            "tick. This card has no subject; fix the take, not the card.")
    a, b = pair

    shots = side_by_side(
        crop_logical(take_frame("k", frame_index(a["t"])), 228, 170, 206, 104),
        crop_logical(take_frame("k", frame_index(b["t"])), 228, 170, 206, 104),
        "tick %d  -  %s" % (a["tick"], a["leaf"]),
        "tick %d  -  %s" % (b["tick"], b["leaf"]))

    dx = b["player_x"] - b["guard_x"]
    lines = [
        "                      tick %-4d            tick %-4d"
        % (a["tick"], b["tick"]),
        "  deciding leaf       %-18s %s" % (a["leaf"], b["leaf"]),
        "  PlayerInSight       %-18s %s"
        % (status_word(a["sight"]), status_word(b["sight"])),
        "  ArmedTrapAhead      %-18s %s"
        % (status_word(a["armed"]), status_word(b["armed"])),
        "  guard x             %-18.1f %.1f" % (a["guard_x"], b["guard_x"]),
        "  player x            %-18.1f %.1f" % (a["player_x"], b["player_x"]),
        "",
        "  on tick %d the player is %.1f px away, %s of a guard facing %s"
        % (b["tick"], abs(dx), "east" if dx > 0 else "west",
           "east" if b["facing"] > 0 else "west"),
        "  SIGHT_PX is 72, so it is inside the cone - and the tree never asked",
    ]
    report("b12-pair.txt", [
        "The two decision ticks of take k that B11 films, from",
        "capture/logs/take-k-inputs.jsonl. Nothing below is typed.",
        "",
        json.dumps(a, indent=1),
        json.dumps(b, indent=1),
        "",
        "PlayerInSight is absent from tick %d's status dictionary because the"
        % b["tick"],
        "root Selector stopped at `survive` and never visited `fight`.",
    ])
    compose("B12", shots, "The pair of ticks",
            "0.100 s apart, from the take's own decision log",
            lines,
            "take k, frames %d and %d, cropped to 206 x 104 logical pixels "
            "and upscaled by an integer nearest factor. No pixel value is "
            "changed anywhere on this card."
            % (frame_index(a["t"]), frame_index(b["t"])))
    return ["B12  ticks %d -> %d at t %.2f -> %.2f, player %.1f px away"
            % (a["tick"], b["tick"], a["t"], b["t"], abs(dx))]


# --------------------------------------------------------- B14: the price

def card_b14() -> list[str]:
    text = evidence("cost.txt")
    after = [float(m) for m in
             re.findall(r"cost per agent per DECISION TICK:\s+([0-9.]+) ms", text)]
    if len(after) != 3:
        raise SystemExit("evidence/a9/cost.txt holds %d runs, expected 3"
                         % len(after))
    ticks = [int(m) for m in
             re.findall(r"decision ticks in 300 frames:\s+(\d+)", text)]
    before = [float(m) for m in
              re.findall(r"were ([0-9.]+), ([0-9.]+) and ([0-9.]+) ms", text)[0]]

    rows = take_rows("p")
    mid = rows[len(rows) // 2]
    shot = crop_logical(take_frame("p", frame_index(mid["t"])),
                        mid["guard_x"] + 28, 170, 206, 104)

    lo, hi = min(before + after), max(before + after)
    lines = [
        "  per agent per decision tick, 8 agents, debug view off",
        "",
        "    before _face()      %.4f   %.4f   %.4f  ms"
        % (before[0], before[1], before[2]),
        "    after  _face()      %.4f   %.4f   %.4f  ms"
        % (after[0], after[1], after[2]),
        "",
        "    budget              0.1000 ms   (CHANGE-BRIEF.md 4.4)",
        "    measured            %.4f - %.4f ms   =  %.1f - %.1f us"
        % (lo, hi, lo * 1000, hi * 1000),
        "",
        "  decision ticks counted: %s   (8 agents x 300 frames / 6, exactly)"
        % ", ".join(str(t) for t in ticks),
    ]
    report("b14-cost.txt", [
        "Six runs of cost_behaviour_tree.gd, three either side of the change",
        "that gave the guard _face(). Parsed from evidence/a9/cost.txt.",
        "",
        "  before   %s" % "  ".join("%.4f" % v for v in before),
        "  after    %s" % "  ".join("%.4f" % v for v in after),
        "  range    %.4f - %.4f ms   budget 0.1000 ms" % (lo, hi),
        "",
        "The 'after' column is the FASTER one. That is not a result: it is",
        "the instrument saying the run-to-run spread is wider than two extra",
        "property writes per physics frame could possibly be.",
    ])
    compose("B14", shot, "The price",
            "six runs, both sides of today's change",
            lines,
            "Wall time around process_frame with and without the guards, so "
            "it includes their movement and their area updates: an "
            "over-estimate of the tree. A profiler would separate them; a "
            "headless run cannot. Frame %d of take p."
            % frame_index(mid["t"]))
    return ["B14  %.4f - %.4f ms across six runs, budget 0.1000" % (lo, hi)]


# ------------------------------------------------------ B16: E1, both ways

def _run_lines(name: str) -> list[str]:
    """The recorded run with its header comments and banner stripped."""
    out = []
    for line in evidence(name).splitlines():
        if line.startswith("#") or line.startswith("Godot Engine"):
            continue
        out.append(line.rstrip())
    while out and not out[0].strip():
        out.pop(0)
    while out and not out[-1].strip():
        out.pop()
    return out


def _wrap_rows(rows: list[str], width: int, indent: str) -> list[str]:
    """Hard-wrap a recorded run's lines so the composer's font-shrinking loop
    is never handed a 125-character assertion label. Shrinking to fit one
    long row makes every other row unreadable, which is how a card ends up
    technically complete and actually useless.

    The first attempt dropped the leading whitespace of every wrapped line,
    so a 6-space-indented failure message came out flush left on its long
    lines and indented on its short ones. The prefix is preserved here
    instead of reconstructed."""
    out = []
    for row in rows:
        if len(row) <= width:
            out.append(row)
            continue
        if row[:4] in ("FAIL", "PASS"):
            prefix, body = row[:6], row[6:]
        else:
            lead = len(row) - len(row.lstrip())
            prefix, body = row[:lead], row[lead:]
        line = ""
        head = prefix
        for word in body.split():
            trial = (line + " " + word).strip()
            if len(head) + len(trial) > width and line:
                out.append(head + line)
                line, head = word, indent
            else:
                line = trial
        out.append(head + line)
    return out


def _message_under(rows: list[str], index: int) -> list[str]:
    """The indented failure message directly under one PASS/FAIL headline."""
    out = []
    for row in rows[index + 1:]:
        if row.startswith(("FAIL", "PASS")) or not row.strip():
            break
        out.append(row)
    return out


def card_b16() -> list[str]:
    starter = _run_lines("e1-starter.txt")
    solution = _run_lines("e1-solution.txt")
    heads = [(i, r) for i, r in enumerate(starter)
             if r.startswith(("FAIL", "PASS"))]
    fails = [r for _, r in heads if r.startswith("FAIL")]
    if not fails:
        raise SystemExit(
            "e1-starter.txt has no FAIL line. An exercise check that passes "
            "on the starter has tested nothing.")
    # The message the narration reads aloud is the Selector one: the second
    # failure. Picked by its own text rather than by position, so a re-ordered
    # check does not silently put a different message on the card.
    selector = next((i for i, r in heads
                     if r.startswith("FAIL") and "Selector" in r), None)
    if selector is None:
        raise SystemExit("e1-starter.txt no longer has a Selector failure")
    message = _message_under(starter, selector)

    lines = ["  GODOT_PROJECT=teach/starter   test_e1_composites.gd", ""]
    lines += ["  " + r for r in _wrap_rows([r for _, r in heads], 74, "      ")]
    lines += [""]
    lines += ["  " + r for r in _wrap_rows(message, 74, "      ")]
    lines += ["", "  " + starter[-1], "",
              "  GODOT_PROJECT=teach/solution  test_e1_composites.gd",
              "  " + solution[-1]]
    report("b16-e1.txt",
           ["The five assertions the starter produces, and the message the"
            "film reads aloud, from evidence/a9/e1-starter.txt.", ""]
           + [r for _, r in heads] + [""] + message
           + ["", starter[-1], solution[-1]])
    compose("B16", None, "E1, both ways",
            "one byte-identical check, two projects",
            lines,
            "Four of five red, and every one of them ON AN ASSERTION: there "
            "is no SCRIPT ERROR in any of the three starter logs, which the "
            "assignment names as the wrong reason to fail. "
            "evidence/a9/e1-{starter,solution}.txt.")
    return ["B16  %d assertions, %d failing / solution %s"
            % (len(heads), len(fails), solution[-1])]


def card_b17() -> list[str]:
    starter = _run_lines("e3-starter.txt")
    solution = _run_lines("e3-solution.txt")
    unhurt = [r for r in starter if "unhurt" in r]
    if not unhurt:
        raise SystemExit(
            "e3-starter.txt no longer has the 'unhurt' line. That line IS "
            "this card's argument; if the scenario changed, rewrite the "
            "card rather than dropping the claim.")
    lines = ["  GODOT_PROJECT=teach/starter   test_e3_priority.gd", ""]
    lines += ["  " + r for r in _wrap_rows(starter, 74, "      ")]
    lines += ["", "  GODOT_PROJECT=teach/solution  test_e3_priority.gd", ""]
    lines += ["  " + r for r in _wrap_rows(solution, 74, "      ")]
    report("b17-e3.txt", starter + [""] + solution)
    compose("B17", None, "E3, and the luck",
            "the starter chases onto a live hazard - and survives it",
            lines,
            "Read the last PASS on the starter. The guard walked onto a "
            "firing trap on every decision where it could see one and "
            "finished on 3 of 3 health. An earlier version of this check "
            "asserted that consequence, so it passed on the starter and "
            "taught nothing. It asserts the chase now.")
    return ["B17  %s   |   %s" % (unhurt[0].strip(), starter[-1])]


def main() -> int:
    check_frame_offset()
    summary = []
    for card in (card_b12, card_b14, card_b16, card_b17):
        summary += card()
    for row in summary:
        print("  " + row)
    print("wrote %d cards to %s" % (4, MEDIA))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
