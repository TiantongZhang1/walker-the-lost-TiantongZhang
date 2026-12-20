#!/usr/bin/env python3
"""Assert that every file a reel's ledger HASHES is actually tracked by git.

    python -I tools/check_reel_tracked.py <reel-dir> [...]

**Why this exists.** Three times now, a file that `gamedev-evidence.json`
hashes has been excluded by `.gitignore` while everything looked right: the
file is on disk, `git status` is clean, the ledger builder hashes it happily,
and the course checker passes — *here*. A reviewer who clones the tag gets
`Missing or escaping source` and can verify nothing.

  2026-10-28  `capture/take-w.mp4`, Assignment 5. Found by cloning the tag.
  2026-11-21  `capture/take-{s,m}.mp4`, Assignment 7. Found by running
              `git check-ignore` by hand before the first commit of the reel.
  2026-11-21  `media/B13.png` and `media/B14.png`, Assignment 7. **Found by
              cloning the tag, because the hand check above covered the takes
              and not the cards.**

The third one is the reason this is a script. A hand check is a thing you
remember to point at some of the files; `.gitignore`'s `youtube/*/media/*`
rule with one `!` line per hashed still is exactly the shape that rewards
forgetting, and B07 and B09 survived **by luck** — Assignment 5's film has
stills with the same two names.

This reads the ledger, collects every path it references, and asks git. It
exits nonzero and names each file, which is what a check is for.
"""
from __future__ import annotations

import json
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent


# --- The one documented exception, and why it is a list and not a flag ---
#
# Assignment 10's walkthrough reel captures fourteen takes as NATIVE 4K
# masters: 290 MB in all, one of them 52 MB. They cannot be committed -- this
# project keeps MP4s and anything over 25 MB out of GitHub -- and they cannot
# be shrunk either, because `verify_walkthrough.py` requires the capture it
# hashes to be at least 2160p. The two rules have no overlap for this film.
#
# So the exception is written down, per file, and PRINTED on every run rather
# than passed over in silence. Anything ignored and NOT on this list is still
# a failure, which is the whole point of the script: the accident this check
# exists to catch is a file nobody decided about.
EXEMPT = {
    "claude-liam-walker-the-lost-walkthrough": (
        {"capture/take-%s.mp4" % letter for letter in "abcdefghijklmn"},
        "4K master, 0.7-52 MB; re-render with BUILD-PROMPT.md section 2",
    ),
    # The GDD reel renders NOTHING. Its takes are hardlinks to the eight of
    # the walkthrough reel's that its ten footage beats use, so the bytes
    # are already waived one directory over and waiving them here waives the
    # same bytes, not a second copy. `gdd-evidence.json` hashes them where
    # they sit because `verify_gdd.py` requires every evidence path to be
    # inside the reel.
    "claude-liam-walker-the-lost-gdd": (
        {"capture/take-%s.mp4" % letter for letter in "bdehjkmn"},
        "4K master, hardlinked from the walkthrough reel and waived there "
        "too; restore with BUILD-PROMPT.md section 0",
    ),
}


def referenced(ledger: dict, sheet: dict) -> list[str]:
    """Every reel-relative media path the ledger hashes OR the sheet needs.

    The ledger only hashes the result half of a code->result pair. **That is
    not the whole set a clone needs** -- Assignment 7's `media/B14.png` is a
    STILL that is not in any pair, so a check built on the ledger alone
    reported it tracked when it was not, and a clone could not recompile the
    film. The beat sheet's `evidence_media` is the authority for what the
    compiler will open.
    """
    out = []
    for pair in ledger.get("code_result_pairs", []):
        media = pair.get("media", {}).get("path")
        if media:
            out.append(media)
    for beat in sheet.get("beats", []):
        media = beat.get("shot", {}).get("evidence_media")
        if media:
            out.append(media)
    return sorted(set(out))


def coverage_media(cov: dict) -> list[str]:
    """Every capture a walkthrough reel's coverage.json hashes, plus its
    input log. A `godot-waikthrough` reel has no gamedev-evidence.json; its
    evidence file is coverage.json and its media are the takes."""
    out = []
    for cap in cov.get("captures", {}).values():
        if cap.get("path"):
            out.append(cap["path"])
        if cap.get("input_log"):
            out.append(cap["input_log"])
    return out


def gdd_media(led: dict) -> list[str]:
    """Every file a `godot-gdd` reel's gdd-evidence.json hashes.

    A fourth ledger shape, added for Assignment 8. The first version of this
    script knew two -- `gamedev-evidence.json` and `coverage.json` -- and on
    the pitch reel it printed `no gamedev-evidence.json or coverage.json` and
    exited 1. **A check that cannot read your ledger is not a passing check
    and it is not a failing one either**; it is the same dead end as the
    three `.gitignore` incidents this file exists for, reached from the other
    side."""
    return [item["path"] for item in led.get("evidence", []) if item.get("path")]


def check(reel: pathlib.Path) -> int:
    led = reel / "gamedev-evidence.json"
    cov = reel / "coverage.json"
    gdd = reel / "gdd-evidence.json"
    if not led.is_file() and not cov.is_file() and not gdd.is_file():
        print("  no gamedev-evidence.json, coverage.json or gdd-evidence.json "
              "in %s" % reel.name)
        return 1
    ledger = json.load(led.open(encoding="utf-8")) if led.is_file() else {}
    sheet_path = reel / "beat_sheet.json"
    if not sheet_path.is_file():
        print("  no beat_sheet.json in %s" % reel.name)
        return 1
    sheet = json.load(sheet_path.open(encoding="utf-8"))
    paths = referenced(ledger, sheet)
    if cov.is_file():
        paths += coverage_media(json.load(cov.open(encoding="utf-8")))
    if gdd.is_file():
        paths += gdd_media(json.load(gdd.open(encoding="utf-8")))
    paths = sorted(set(paths))
    if not paths:
        print("  %s: the ledger references no media at all" % reel.name)
        return 1

    # The ledger itself, the beat sheet and the take logs are evidence too: a
    # reviewer needs all of them. Checking only what is hashed would have let
    # the input logs through, and every number on three cards is computed
    # from those.
    extra = ["beat_sheet.json"]
    for name in ("gamedev-evidence.json", "coverage.json",
                 "gdd-evidence.json", "SOURCE-SNAPSHOT.json"):
        if (reel / name).is_file():
            extra.append(name)
    extra += [p.relative_to(reel).as_posix()
              for p in sorted((reel / "capture" / "logs").glob("*.jsonl"))]

    allowed, why = EXEMPT.get(reel.name, (set(), ""))
    bad, missing, waived = [], [], []
    for rel in paths + extra:
        f = reel / rel
        if not f.is_file():
            missing.append(rel)
            continue
        r = subprocess.run(["git", "check-ignore", "-q",
                            str(f.relative_to(ROOT).as_posix())],
                           cwd=ROOT)
        if r.returncode == 0:
            (waived if rel in allowed else bad).append(rel)

    print("  %s: %d referenced + %d supporting file(s)"
          % (reel.name, len(paths), len(extra)))
    for rel in missing:
        print("    MISSING   %s" % rel)
    for rel in bad:
        print("    IGNORED   %s   <-- the ledger needs it; a clone will not have it"
              % rel)
    if waived:
        print("    NOT TRACKED BY DECISION, %d file(s): %s" % (len(waived), why))
        for rel in waived:
            print("      %s" % rel)
    if not bad and not missing:
        print("    all tracked" if not waived
              else "    everything else tracked")
    return 1 if (bad or missing) else 0


def main(argv: list[str]) -> int:
    reels = [pathlib.Path(a) for a in argv[1:]]
    if not reels:
        reels = sorted(p for p in (ROOT / "youtube").iterdir() if p.is_dir())
    rc = 0
    for reel in reels:
        rc |= check(reel if reel.is_absolute() else (ROOT / reel))
    print("\n%s" % ("OK" if rc == 0 else
                    "FAILED -- add a `!` line to .gitignore for each file above"))
    return rc


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
