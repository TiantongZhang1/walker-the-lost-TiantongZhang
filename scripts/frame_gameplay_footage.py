#!/usr/bin/env python3
"""Put every gameplay beat of a reel inside a card.

    python -X utf8 scripts/frame_gameplay_footage.py [--reel DIR]

**It was `frame_walkthrough_footage.py` and it served one reel.** The GDD
film's ten footage beats hit the same Gate V wall for the same measured
reason, and a second copy of this file is the fault CHANGE-BRIEF.md section
9.0.16 keeps recording. A name that describes one caller is a name that gets
copied the second time somebody needs it - section 9.0.21, when `EmpWave`
became `EnemyBolt` for this exact reason.

Run AFTER scripts/build_media_clips.py, which cuts each beat's window out of
its 4K take. This step does not cut, crop, brighten, retime, composite or
re-order anything: it insets the clip, unchanged, on the brand ground and
prints beside it what that beat's own input log recorded.

**Why a card and not the full frame.** Gate V counts a pixel as content when
it differs from the background by more than 28 in some channel. This game's
darkest floor is #16242B against a #17141B sky - a largest channel difference
of 16 - so the FLOOR IS NOT CONTENT as far as the checker is concerned, and a
full-frame capture of this game measures underfilled and low-contrast however
it is framed. The first compile of this film proved it: 54 BLOCKERs and 50
MAJORs across 60 sampled frames, one pair for every gameplay beat, on footage
that is exactly what the engine drew. A5 and A6 met the same wall and the two
honest options were the same then as now - brighten the capture, which would
misreport what the engine drew, or frame it. The low contrast is a design
requirement and not an accident: CHANGE-BRIEF.md section 6 puts the armed trap
at 1.12:1 against the floor so a trap is not visible from across the room.

**Why nothing is cropped**, where A5 and A6 cropped three beats each. Their
subject was a 24-pixel burst in a 60-pixel band. This film's subject is the
ROOM - four floors that differ by palette and light direction, a hall whose
four places are the progress bar, an arena carved out of the floor it follows.
Cropping to a band would hide the thing each beat is evidence for.

**Every number on a card is read at build time** from that beat's own window
of `capture/take-<letter>-inputs.jsonl` and from `coverage.json`. Nothing is
typed in, so a re-recorded take or a moved window changes the cards with it.
The key counts are the keys pressed INSIDE the window the viewer is watching,
not the take's totals.

Re-running is safe and does not put a card inside a card. Each beat keeps its
clip at `media/<beat>-unframed.mp4`; the framed output replaces
`media/<beat>.mp4`, and the kept copy is touched afterwards so that a clip
written later by `build_media_clips.py` is recognised as new and picked up.
"""
from __future__ import annotations

import argparse
import io
import json
import pathlib
import re
import shutil
import subprocess
import time

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEFAULT_REEL = ROOT / "youtube/claude-liam-walker-the-lost-walkthrough"
REEL = DEFAULT_REEL          # set by main(); the module keeps one reel open
MEDIA = REEL / "media"
CAPTURE = REEL / "capture"

W, H = 3840, 2160
GROUND = (250, 249, 245)
INK = (32, 30, 28)
DIM = (120, 115, 108)
RULE = (214, 60, 47)
PANEL = (44, 50, 62)

SAFE_L, SAFE_R = 230, 3600
INSET = (SAFE_L, 440, 2440, 1372)
COL_X = 2760

# The driver's key names, in the order a card lists them.
KEY_ORDER = ["A", "D", "Space", "J", "K", "E", "Up", "Down", "Enter"]


def font(names, size):
    for n in names:
        try:
            return ImageFont.truetype(n, size)
        except OSError:
            continue
    return ImageFont.load_default()


def sans(size):
    return font(("segoeui.ttf", "arial.ttf", "DejaVuSans.ttf"), size)


def mono(size):
    return font(("consola.ttf", "cour.ttf", "DejaVuSansMono.ttf"), size)


def log_rows(take: str) -> list[dict]:
    # `shot.capture` is the take's id, "take-d"; the log is named for it.
    stem = take if take.startswith("take-") else "take-" + take
    path = CAPTURE / ("%s-inputs.jsonl" % stem)
    if not path.is_file():
        raise SystemExit("missing %s - render the take first" % path)
    text = io.open(path, encoding="utf-8", newline="").read()
    return [json.loads(l) for l in text.splitlines() if l.strip()]


def presses_in(take: str, start: float, stop: float) -> list[tuple[str, int]]:
    """Every key-DOWN inside this beat's window, counted.

    An action row (`@ui_cancel`) is a key the driver could not reach through
    `Input.parse_input_event` from a `SceneTree` script, so it was pushed as an
    `InputEventAction` instead; it is printed with its @ so a reader can tell
    the two apart rather than being told they are the same thing."""
    tally: dict[str, int] = {}
    for r in log_rows(take):
        if not r.get("down"):
            continue
        t = float(r["t"])
        if not (start - 1e-9 <= t <= stop + 1e-9):
            continue
        name = r.get("key") or ("@" + r.get("action", "?"))
        tally[name] = tally.get(name, 0) + 1
    known = [(k, tally.pop(k)) for k in KEY_ORDER if k in tally]
    return known + sorted(tally.items())


def title_of(beat: dict) -> tuple[str, str]:
    """The eyebrow and the title, taken off the beat's own role note."""
    note = beat.get("role_note", "")
    # Two houses write this note two ways, and neither is wrong:
    #   walkthrough  "SHOW 7/20. take d. The chest opens and ejects."
    #   gdd          "GDD 7.2. The chest, and the half that is not built."
    m = re.match(r"^(SHOW\s+\d+/\d+)\.\s*take\s+[a-z]\.\s*(.*)$", note)
    if not m:
        m = re.match(r"^(GDD\s+[\d.]+(?:\s+and\s+\d+)?|not in the GDD)\.\s+(.*)$",
                     note)
    if not m:
        return ("", note[:72])
    eyebrow = m.group(1).replace("/", " of ")
    title = m.group(2).strip()
    # The role note often ends by citing where the claim comes from. The
    # citation belongs in FACTCHECK.md, not across the top of the screen.
    title = re.split(r"\s+[-\u2013,]?\s*(?:GDD|CHANGE-BRIEF|section)\b", title)[0]
    title = title.rstrip(" .-")
    if len(title) > 68:
        title = title[:67].rsplit(" ", 1)[0] + "\u2026"
    return (eyebrow, title)


def wrap(d, text, f, width):
    out, line = [], ""
    for word in text.split():
        trial = (line + " " + word).strip()
        if d.textlength(trial, font=f) > width and line:
            out.append(line)
            line = word
        else:
            line = trial
    if line:
        out.append(line)
    return out


def _fold(text: str, width: int) -> list[str]:
    """Fold a phrase to the monospaced column, by words."""
    out, line = [], ""
    for word in text.split():
        trial = (line + " " + word).strip()
        if len(trial) > width and line:
            out.append(line)
            line = word
        else:
            line = trial
    if line:
        out.append(line)
    return out[:3]


def card(eyebrow: str, title: str, lines: list[str], footer: str) -> Image.Image:
    im = Image.new("RGB", (W, H), GROUND)
    d = ImageDraw.Draw(im)
    if eyebrow:
        d.text((SAFE_L, 112), eyebrow.upper(), font=sans(38), fill=DIM)
    for i, row in enumerate(wrap(d, title, sans(92), SAFE_R - SAFE_L)[:2]):
        d.text((SAFE_L, 170 + i * 104), row, font=sans(92), fill=INK)
    x, y, w, h = INSET
    d.rectangle([x - 14, y - 14, x + w + 14, y + h + 14], fill=PANEL)
    d.text((COL_X, y - 6), "ENGINE CAPTURE", font=sans(38), fill=DIM)
    d.line([COL_X, y + 54, SAFE_R, y + 54], fill=RULE, width=4)
    ty = y + 96
    f = mono(38)
    for line in lines:
        d.text((COL_X, ty), line, font=f, fill=INK if line.strip() else DIM)
        ty += 58
    ff = sans(34)
    fy = 1930
    for row in wrap(d, footer, ff, SAFE_R - SAFE_L - 480):
        d.text((SAFE_L, fy), row, font=ff, fill=DIM)
        fy += 42
    d.text((SAFE_R - d.textlength("@NikBearBrown", font=sans(40)), 1925),
           "@NikBearBrown", font=sans(40), fill=INK)
    return im


def features_for(coverage: dict, bid: str) -> list[str]:
    out = []
    for feat in coverage.get("features", []):
        for ev in feat.get("evidence", []):
            if ev.get("beat_id") == bid and feat["id"] not in out:
                out.append(feat["id"])
    return out


def frame_beat(beat: dict, coverage: dict) -> None:
    bid = beat["beat_id"]
    shot = beat["shot"]
    take = shot["capture"]
    src = MEDIA / ("%s.mp4" % bid)
    keep = MEDIA / ("%s-unframed.mp4" % bid)
    if not src.is_file():
        raise SystemExit("%s is missing; run build_media_clips.py first" % src)
    # A clip written after the kept copy is a NEW cut, not our framed output.
    if not keep.is_file() or src.stat().st_mtime_ns > keep.stat().st_mtime_ns:
        shutil.copyfile(src, keep)

    start, stop = (float(v) for v in shot["window_s"])
    clip = float(shot.get("clip_s", stop - start))
    hold = float(shot.get("hold_s", 0.0))
    lines = ["%s  -  3840x2160" % take,
             "window  %6.2f - %6.2f s" % (start, start + clip),
             "clip    %6.2f s" % clip]
    if hold > 1e-6:
        lines.append("hold    %6.2f s  (final frame)" % hold)
    lines += ["", "keys pressed in it:"]
    pressed = presses_in(take, start, start + clip)
    if pressed:
        for name, n in pressed[:7]:
            lines.append("  %-10s x %d" % (name, n))
    else:
        lines.append("  none - the room is")
        lines.append("  acting on its own")
    feats = features_for(coverage, bid)
    if feats:
        lines += ["", "evidence for:"]
        for fid in feats[:2]:
            lines += ["  " + s for s in (fid[:22], fid[22:]) if s]
    elif shot.get("show"):
        # A reel with no coverage.json - the GDD film - prints what the beat
        # itself says to watch for.
        #
        # **No times are printed beside these, deliberately.** The beat
        # sheet's `at` is a fraction of the window, authored when the window
        # was chosen, and a widened window rescales it without anybody
        # re-watching the footage. Printing it as a second would be a
        # measurement this reel has not taken - the fault CHANGE-BRIEF.md
        # section 9.0.16 names, where a field is filled in and believed. The
        # ORDER is authored and is what the card claims.
        lines += ["", "what to watch, in order:"]
        for n, ev in enumerate(shot["show"][:3], 1):
            for i, row in enumerate(_fold(str(ev["event"]), 21)):
                lines.append(("  %d. %s" % (n, row)) if i == 0
                             else ("     " + row))

    eyebrow, title = title_of(beat)
    footer = ("capture/%s.mp4, the window %.2f to %.2f s, inset at its own "
              "pixel values - nothing cropped, brightened, retimed or re-ordered. "
              "Scripted input through the project's own input map; CAPTURE.md "
              "records that this is not a human playtest."
              % (take, start, start + clip))

    base = MEDIA / ("%s-cardbase.png" % bid)
    card(eyebrow, title, lines, footer).save(base)
    x, y, w, h = INSET
    tmp = MEDIA / ("%s-framing.mp4" % bid)
    subprocess.run(
        ["ffmpeg", "-y", "-v", "error", "-loop", "1", "-i", str(base),
         "-i", str(keep), "-filter_complex",
         "[1:v]scale=%d:%d:flags=neighbor[g];[0:v][g]overlay=%d:%d:shortest=1[v]"
         % (w, h, x, y),
         "-map", "[v]", "-c:v", "libx264", "-preset", "medium", "-crf", "15",
         "-pix_fmt", "yuv420p", "-an", "-r", "30", str(tmp)], check=True)
    tmp.replace(src)
    base.unlink()
    now = time.time()
    import os
    os.utime(keep, (now, now))
    print("  %-5s %-7s %5.2f-%5.2f s  %d key(s)  %s"
          % (bid, take, start, start + clip, sum(n for _, n in pressed),
             title[:40]))


def main() -> int:
    global REEL, MEDIA, CAPTURE
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--reel", default=str(DEFAULT_REEL),
                    help="the reel directory (default: the walkthrough)")
    a = ap.parse_args()
    REEL = pathlib.Path(a.reel).resolve()
    MEDIA, CAPTURE = REEL / "media", REEL / "capture"
    print("framing %s" % REEL.name)

    sheet = json.loads(io.open(REEL / "beat_sheet.json", encoding="utf-8").read())
    # `coverage.json` is the walkthrough's feature ledger. The GDD reel has a
    # section ledger instead, so the column falls back to the beat's own
    # `show` list rather than this script inventing a coverage file.
    cov_path = REEL / "coverage.json"
    coverage = (json.loads(io.open(cov_path, encoding="utf-8").read())
                if cov_path.is_file() else {})
    n = 0
    for beat in sheet["beats"]:
        if (beat.get("shot") or {}).get("capture"):
            frame_beat(beat, coverage)
            n += 1
    print("\n%d gameplay beat(s) framed; %d remain full-frame by design "
          "(the bookends, which are cards already)."
          % (n, len(sheet["beats"]) - n))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
