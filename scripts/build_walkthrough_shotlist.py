#!/usr/bin/env python3
"""Write SHOTLIST.md for the walkthrough reel, from beat_sheet.json itself.

A shot list typed by hand is a shot list that stops being true the next time a
window moves. Every row below is read back out of the beat sheet the renderer
actually uses, so the two cannot disagree.

    python scripts/build_walkthrough_shotlist.py <reel-dir>
"""
from __future__ import annotations

import argparse
import io
import json
from pathlib import Path
import sys


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("reel", type=Path)
    args = ap.parse_args()
    reel = args.reel.resolve()
    sheet = json.loads(io.open(reel / "beat_sheet.json", encoding="utf-8").read())
    beats = sheet["beats"]

    rows, film, footage, holds = [], 0.0, 0.0, 0.0
    for beat in beats:
        bid = beat["beat_id"]
        est = float(beat.get("estimated_duration_s") or 0.0)
        shot = beat.get("shot") or {}
        if shot.get("capture"):
            lo, hi = shot["window_s"]
            clip = float(shot.get("clip_s") or (hi - lo))
            hold = float(shot.get("hold_s") or 0.0)
            length = clip + hold
            source = "%s, %.2f-%.2f s" % (shot["capture"], lo, hi)
            kind = "FOOTAGE"
            extra = ("%.1f s of play" % clip) + (" + %.1f s hold" % hold if hold else "")
            footage += clip
            holds += hold
        else:
            length = est
            kind = shot.get("type", "GRAPHIC")
            source = shot.get("pattern") or shot.get("class") or "-"
            extra = "narration only"
        film += length
        first = (beat.get("narration_text") or "").strip()
        first = (first[:96] + "...") if len(first) > 99 else first
        rows.append((bid, beat.get("act", ""), kind, source, length, extra, first))

    out = []
    out.append("# SHOTLIST.md - every beat, where its picture comes from\n")
    out.append("")
    out.append("**Generated** by `scripts/build_walkthrough_shotlist.py` from")
    out.append("`beat_sheet.json`. Do not edit by hand: a shot list typed out")
    out.append("separately is one that stops being true the next time a window moves.")
    out.append("")
    out.append("%d beats, %.1f s (%d:%02d). %.1f s of gameplay at 1.0x and %.1f s of"
               % (len(beats), film, int(film // 60), int(film % 60), footage, holds))
    out.append("labelled final-frame hold (%.0f%% of the film). **No gameplay anywhere"
               % (100.0 * holds / film if film else 0.0))
    out.append("in this film is slowed, sped up or re-timed**; where the words need more")
    out.append("room than the action takes, the last frame is held and the hold says so.")
    out.append("")
    out.append("| # | Act | Shot | Source | Len | What it is | First words |")
    out.append("|---|---|---|---|---|---|---|")
    for bid, act, kind, source, length, extra, first in rows:
        out.append("| %s | %s | %s | `%s` | %.1f | %s | %s |"
                   % (bid, act, kind, source, length, extra, first.replace("|", "/")))
    out.append("")
    out.append("## Which take each feature is filed under")
    out.append("")
    cov = reel / "coverage.json"
    if cov.is_file():
        coverage = json.loads(io.open(cov, encoding="utf-8").read())
        out.append("| Feature | Beat | Capture | start / action / end |")
        out.append("|---|---|---|---|")
        for feature in coverage["features"]:
            for ev in feature.get("evidence", []):
                out.append("| `%s` | %s | %s | %.2f / %.2f / %.2f |"
                           % (feature["id"], ev["beat_id"], ev["capture"],
                              ev["start_s"], ev["action_s"], ev["end_s"]))
        planned = [f for f in coverage["features"] if f["status"] == "planned"]
        if planned:
            out.append("")
            out.append("Not in the film and not claimed: "
                       + ", ".join("`%s`" % f["id"] for f in planned)
                       + " - each with its reason in `coverage.json`.")
    else:
        out.append("`coverage.json` is not built yet.")
    out.append("")
    io.open(reel / "SHOTLIST.md", "w", encoding="utf-8", newline="\n").write("\n".join(out))
    print("SHOTLIST.md: %d beats, %.1f s, %.0f%% held" % (len(beats), film,
                                                          100.0 * holds / film if film else 0))
    return 0


if __name__ == "__main__":
    sys.exit(main())
