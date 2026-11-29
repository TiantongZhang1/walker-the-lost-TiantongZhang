#!/usr/bin/env python3
"""Every compiled clip is the length its beat says it is.

    python -I tools/check_film_durations.py [reel ...]
    python -I tools/check_film_durations.py --all

**With no arguments it checks the reel you are building** - the one whose
`beat_sheet.json` was modified most recently. `--all` checks every reel
that has both a `beat_sheet.json` and a `clips/` directory.

That default is not laziness. `clips/` is uncommitted scratch, so an older
reel keeps whatever its last local compile left behind: Assignment 6's
`B11B.mp4` is 44.767 s against a beat that now says 40.100 s, because its
sheet was rebuilt after its master was cut. **That film shipped and is
fine**, and a checker that fails the whole run over it is a checker people
learn to pass `|| true`. The reel being built is the one whose answer
matters.

**Why this exists.** On 2026-11-28 Assignment 9's master was refused with:

    [art] REFUSED: Output duration 652.367s does not match timeline 662.233s

Nine point eight seconds missing out of eleven minutes, and the compiler's
own log had said, three hundred lines earlier:

    [art] compiled B01B  STILL    37.5s  ← B01B.png

**That line is the duration the beat ASKED for, printed before the file was
measured.** The clip on disk was 27.600 s. The compiler caught the total,
which is the important half — but it caught it at the end of a forty-minute
render, and it named the total rather than the beat. This script names the
beat, runs in about a second, and can be run before the expensive step.

It is the same shape as `tools/check_reel_tracked.py`: the build already
knows the right answer, and nothing was comparing it with what landed.
"""
from __future__ import annotations

import json
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
# A clip is conformed to WHOLE FRAMES at the film's rate, so it will not
# land exactly on a beat duration derived from an mp3's length. At 30 fps
# one frame is 0.0333 s and the observed conform is a steady +0.017 s, so
# anything inside one frame and a half is the rounding and not a fault.
#
# The first version of this file used 0.012 s and reported eleven "SHORT"
# clips in a film that was fine, which is the mirror image of the bug it
# was written to catch: a check that fires on correct output teaches you
# to ignore it. The failure it exists for was -9.850 s.
TOLERANCE = 0.050


def probe(path: pathlib.Path) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=nk=1:nw=1", str(path)],
        capture_output=True, text=True)
    text = out.stdout.strip()
    return float(text) if text else 0.0


def want_of(beat: dict) -> float:
    for key in ("render_duration_s", "actual_duration_s", "estimated_duration_s"):
        if beat.get(key):
            return float(beat[key])
    return 0.0


def check(reel: pathlib.Path) -> int:
    sheet_path = reel / "beat_sheet.json"
    clips = reel / "clips"
    if not sheet_path.is_file() or not clips.is_dir():
        return 0
    sheet = json.loads(sheet_path.read_text(encoding="utf-8"))
    beats = sheet.get("beats", [])
    print("%s: %d beats" % (reel.name, len(beats)))

    problems = 0
    total_want = total_got = 0.0
    for beat in beats:
        bid = beat["beat_id"]
        want = want_of(beat)
        total_want += want
        clip = clips / ("%s.mp4" % bid)
        if not clip.is_file():
            print("    MISSING  %-5s has no clip" % bid)
            problems += 1
            continue
        got = probe(clip)
        total_got += got
        if abs(got - want) > TOLERANCE:
            print("    SHORT    %-5s clip %8.3f s, beat says %8.3f s  (%+.3f)"
                  % (bid, got, want, got - want))
            problems += 1
    print("    timeline %.3f s, clips %.3f s, difference %+.3f s"
          % (total_want, total_got, total_got - total_want))
    if problems == 0:
        print("    OK  every clip matches its beat within %.3f s" % TOLERANCE)
    return problems


def buildable() -> list[pathlib.Path]:
    return [p for p in sorted((ROOT / "youtube").iterdir())
            if (p / "beat_sheet.json").is_file() and (p / "clips").is_dir()]


def main() -> int:
    args = [a for a in sys.argv[1:] if a != "--all"]
    if args:
        reels = [pathlib.Path(a) for a in args]
    elif "--all" in sys.argv[1:]:
        reels = buildable()
    else:
        reels = buildable()
        if reels:
            reels = [max(reels, key=lambda r: (r / "beat_sheet.json").stat().st_mtime)]
            print("checking the most recently built reel; --all for every one")
    problems = 0
    checked = 0
    for reel in reels:
        if (reel / "beat_sheet.json").is_file() and (reel / "clips").is_dir():
            checked += 1
            problems += check(reel)
    if checked == 0:
        print("no reel has both a beat_sheet.json and a clips/ directory "
              "(clips/ is not committed; compile a film first)")
        return 0
    print()
    if problems:
        print("FAILED -- %d clip(s) are not the length their beat says. "
              "Delete clips/ and recompile; the compiler's per-beat line "
              "prints the duration it ASKED for, not the one it wrote."
              % problems)
        return 1
    print("OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
