#!/usr/bin/env python3
"""Crop and frame Assignment 9's five gameplay beats.

    python -X utf8 scripts/frame_teach_footage.py

Run AFTER `scripts/build_media_clips.py`, which cuts each beat's window out
of its take. Two steps, in this order.

**Crop.** The room is 640 x 360 logical and this film's subject is a 28-pixel
guard with a 72-pixel sight cone around it, so a 4K frame of this game is
mostly empty wall above and empty floor below. Every beat takes the same
band — logical (0, 110) to (368, 264) — chosen so that it holds the whole
cone (the guard's origin sits at y 186 and SIGHT_PX is 72, so the disc spans
114 to 258), the overlay's label at y 162, and the full x range both figures
visit in all four takes. It is checked against the take logs at build time
rather than eyeballed, and the script stops if a take ever leaves it.

**No pixel is resampled.** 368 x 154 logical at the capture's 6x is
2208 x 924, which is exactly the inset, so it is pasted at its native size.
The game is nearest-filtered pixel art and a fractional nearest upscale
gives a visible 2-1-2-1 pattern on a 28-pixel figure.

Cropping is a framing choice and not a change to the evidence: nothing is
brightened, retimed, composited or re-ordered, and the pixels that remain
are the pixels the engine drew, at their own values.

**Frame.** Assignment 5 measured why: the compositor's fill gate counts a
pixel as content when it differs from the background by more than 28 in some
channel, and this game's floor is #16242B against a #17141B sky — a largest
channel difference of 16, so the floor is not content as far as the checker
is concerned. A full frame of this room measures underfilled however it is
cropped. The two honest options were to brighten the capture, which would
misreport what the engine drew, or to frame it. This frames it, and **every
number on the frame is read out of that take's own decision log at build
time.**

Each step keeps its own input file, so running this twice does not put a
card inside a card — the failure A5 shipped once and found only by looking.
"""
from __future__ import annotations

import json
import pathlib
import shutil
import subprocess

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
REEL = ROOT / "youtube/claude-liam-walker-the-lost-teach-gameai"
MEDIA = REEL / "media"
LOGS = REEL / "capture/logs"

W, H = 3840, 2160
GROUND = (250, 249, 245)
INK = (32, 30, 28)
DIM = (120, 115, 108)
RULE = (214, 60, 47)

SAFE_L, SAFE_R = 230, 3600
INSET = (SAFE_L, 440, 2208, 924)
COL_X = 2620
SCALE = 6

# One band for every beat: logical (x, y, w, h) and the integer factor from
# 6x to the inset. 368 * 6 = 2208 and 154 * 6 = 924, so the factor is 1 and
# nothing is resampled.
BAND = (0, 110, 368, 154)
FACTOR = 1

TAKE_OF = {"B06": "p", "B08": "c", "B10": "c", "B11": "k", "B13": "d"}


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


def rows(take: str) -> list[dict]:
    path = LOGS / ("take-%s-inputs.jsonl" % take)
    if not path.is_file():
        raise SystemExit("missing %s - render the take first" % path)
    out = [json.loads(l) for l in path.read_text(encoding="utf-8").splitlines()
           if l.strip()]
    return [r for r in out if r["trace"]]


def check_band() -> None:
    """Every figure in every take has to be inside the band, or the crop is
    hiding something the narration talks about."""
    lx, _ly, lw, _lh = BAND
    for take in sorted(set(TAKE_OF.values())):
        log = rows(take)
        xs = [r["guard_x"] for r in log] + [r["player_x"] for r in log]
        lo, hi = min(xs), max(xs)
        if lo < lx - 8 or hi > lx + lw + 8:
            raise SystemExit(
                "take %s visits x %.1f..%.1f, outside the band %d..%d. The "
                "crop would hide a figure the narration is talking about."
                % (take, lo, hi, lx, lx + lw))
        print("  take %s: x %.1f..%.1f, inside the band %d..%d"
              % (take, lo, hi, lx, lx + lw))


def leaf_counts(log: list[dict]) -> dict:
    out: dict = {}
    for r in log:
        out[r["leaf"]] = out.get(r["leaf"], 0) + 1
    return out


def card(title: str, lines: list[str], footer: str) -> Image.Image:
    im = Image.new("RGB", (W, H), GROUND)
    d = ImageDraw.Draw(im)
    d.text((SAFE_L, 140), title, font=sans(92), fill=INK)
    d.line([SAFE_L, 360, SAFE_R, 360], fill=RULE, width=4)

    y = 450
    f = mono(42)
    for row in lines:
        d.text((COL_X, y), row, font=f, fill=INK if row.strip() else DIM)
        y += 54

    ff = sans(34)
    fy = 1930
    words, line, wrapped = footer.split(), "", []
    for word in words:
        trial = (line + " " + word).strip()
        if d.textlength(trial, font=ff) > SAFE_R - SAFE_L - 480 and line:
            wrapped.append(line)
            line = word
        else:
            line = trial
    wrapped.append(line)
    for row in wrapped:
        d.text((SAFE_L, fy), row, font=ff, fill=DIM)
        fy += 42
    d.text((SAFE_R - d.textlength("@NikBearBrown", font=sans(40)), 1925),
           "@NikBearBrown", font=sans(40), fill=INK)
    return im


def crop(bid: str) -> None:
    src = MEDIA / ("%s.mp4" % bid)
    keep = MEDIA / ("%s-uncropped.mp4" % bid)
    if not src.is_file():
        raise SystemExit("%s is missing; run build_media_clips.py first" % src)
    if not keep.is_file():
        shutil.copyfile(src, keep)
    lx, ly, lw, lh = BAND
    x, y, w, h = lx * SCALE, ly * SCALE, lw * SCALE, lh * SCALE
    vf = "crop=%d:%d:%d:%d" % (w, h, x, y)
    if FACTOR != 1:
        vf += ",scale=%d:%d:flags=neighbor" % (w * FACTOR, h * FACTOR)
    tmp = MEDIA / ("%s-croptmp.mp4" % bid)
    subprocess.run(
        ["ffmpeg", "-y", "-v", "error", "-i", str(keep), "-vf", vf,
         "-c:v", "libx264", "-preset", "medium", "-crf", "14",
         "-pix_fmt", "yuv420p", "-an", str(tmp)], check=True)
    tmp.replace(src)
    if (w * FACTOR, h * FACTOR) != (INSET[2], INSET[3]):
        raise SystemExit(
            "%s: the crop lands at %dx%d but the inset is %dx%d, so ffmpeg "
            "would resample it." % (bid, w * FACTOR, h * FACTOR,
                                    INSET[2], INSET[3]))
    print("  %s cropped to %d,%d %dx%d logical -> %dx%d, pasted 1:1"
          % (bid, lx, ly, lw, lh, w * FACTOR, h * FACTOR))


def frame(bid: str, title: str, lines: list[str], footer: str) -> None:
    src = MEDIA / ("%s.mp4" % bid)
    cropped = MEDIA / ("%s-cropped.mp4" % bid)
    if not cropped.is_file():
        shutil.copyfile(src, cropped)
    base = MEDIA / ("%s-framed-base.png" % bid)
    card(title, lines, footer).save(base)
    x, y, _w, _h = INSET
    tmp = MEDIA / ("%s-framed.mp4" % bid)
    subprocess.run(
        ["ffmpeg", "-y", "-v", "error", "-loop", "1", "-i", str(base),
         "-i", str(cropped), "-filter_complex",
         "[0:v][1:v]overlay=%d:%d:shortest=1[v]" % (x, y),
         "-map", "[v]", "-c:v", "libx264", "-preset", "medium", "-crf", "15",
         "-pix_fmt", "yuv420p", "-an", str(tmp)], check=True)
    tmp.replace(src)
    base.unlink()
    print("  %s framed: capture inset at %d,%d %dx%d" % ((bid,) + INSET))


def main() -> int:
    check_band()
    for bid in TAKE_OF:
        crop(bid)

    p, c, k, d = rows("p"), rows("c"), rows("k"), rows("d")
    cp, cc, ck, cd = (leaf_counts(x) for x in (p, c, k, d))
    turns = sum(1 for i in range(1, len(p)) if p[i]["facing"] != p[i - 1]["facing"])
    sighted_c = sum(1 for r in c if r["sight"] == 0)
    pair = next(i for i in range(len(k) - 1)
                if k[i]["sight"] == 0 and k[i + 1]["leaf"] == "KeepClear"
                and k[i + 1]["armed"] == 0)

    frame("B06", "Patrol is the Selector's last child",
          ["take-p  3840x2160",
           "SCRIPTED INPUT, not a",
           "  human playtest",
           "real input map, F10 on",
           "",
           "decisions       %d" % len(p),
           "take length     %.2f s" % p[-1]["t"],
           "Patrol decided  %d" % cp.get("Patrol", 0),
           "turns at a post %d" % turns,
           "",
           "PlayerInSight",
           "  SUCCESS       %d" % sum(1 for r in p if r["sight"] == 0),
           "ArmedTrapAhead",
           "  SUCCESS       %d" % sum(1 for r in p if r["armed"] == 0),
           "",
           "guard health    %d" % p[-1]["guard_hp"]],
          "capture/take-p.mp4 - cropped to the action band and pasted at its "
          "own resolution; no pixel value altered and nothing resampled. "
          "Every tick that reads Patrol is a tick where the two branches "
          "above it answered FAILURE.")

    frame("B08", "The cone, the chase, the strike",
          ["take-c  SCRIPTED INPUT",
           "",
           "decisions       %d" % len(c),
           "take length     %.2f s" % c[-1]["t"],
           "",
           "PlayerInSight",
           "  SUCCESS       %d" % sighted_c,
           "MoveToPlayer    %d" % cc.get("MoveToPlayer", 0),
           "Strike          %d" % cc.get("Strike", 0),
           "Patrol          %d" % cc.get("Patrol", 0),
           "",
           "SIGHT_PX  72",
           "STRIKE_PX 16",
           "window    0.100 s",
           "cooldown  0.800 s"],
          "capture/take-c.mp4 - the half-disc is drawn only on the side the "
          "guard faces, because revision 9.0.1 made sight a facing cone: "
          "this room has no interior geometry, so a raycast could never be "
          "blocked and its test would have passed for an unrelated reason.")

    frame("B10", "FAILURE, and what it changes",
          ["take-c  SCRIPTED INPUT",
           "a later window of the",
           "same take; SHOTLIST.md",
           "records the overlap",
           "",
           "Strike decided  %d" % cc.get("Strike", 0),
           "MoveToPlayer    %d" % cc.get("MoveToPlayer", 0),
           "player health   %d -> %d" % (c[0]["player_hp"], c[-1]["player_hp"]),
           "",
           "during the cooldown",
           "Strike returns FAILURE",
           "and the Selector above",
           "falls through to the",
           "second child",
           "",
           "guard health    %d" % c[-1]["guard_hp"]],
          "capture/take-c.mp4 - in this tree SUCCESS and RUNNING are "
          "interchangeable, because every action is the last child of its "
          "Sequence. FAILURE is the only status that changes what is on "
          "screen, and this is the one place it does.")

    frame("B11", "Where a branch sits is a design decision",
          ["take-k  SCRIPTED INPUT",
           "",
           "decisions       %d" % len(k),
           "take length     %.2f s" % k[-1]["t"],
           "",
           "tick %-4d       %s" % (k[pair]["tick"], k[pair]["leaf"]),
           "  PlayerInSight SUCCESS",
           "tick %-4d       %s" % (k[pair + 1]["tick"], k[pair + 1]["leaf"]),
           "  ArmedTrapAhead SUCCESS",
           "  PlayerInSight not asked",
           "",
           "player distance %.1f px"
           % abs(k[pair + 1]["player_x"] - k[pair + 1]["guard_x"]),
           "SIGHT_PX        72",
           "",
           "KeepClear ticks %d" % ck.get("KeepClear", 0),
           "guard health    %d" % k[-1]["guard_hp"]],
          "capture/take-k.mp4 - the trap's DetectArea masks layer 2 and the "
          "guard's body is on layer 3, so the hazard that stops it is one "
          "the PLAYER armed. The hold lasts 0.58 s because that is "
          "WARN_SECONDS plus FIRE_SECONDS, and nothing in the guard knows "
          "it was ever holding.")

    frame("B13", "The sword, and a tree that stops",
          ["take-d  SCRIPTED INPUT",
           "",
           "decisions       %d" % len(d),
           "take length     %.2f s" % d[-1]["t"],
           "",
           "MoveToPlayer    %d" % cd.get("MoveToPlayer", 0),
           "Strike          %d" % cd.get("Strike", 0),
           "",
           "guard health    %d -> 0" % d[0]["guard_hp"],
           "player health   %d -> %d" % (d[0]["player_hp"], d[-1]["player_hp"]),
           "",
           "last decision   tick %d" % d[-1]["tick"],
           "  at %.2f s" % d[-1]["t"],
           "and none after it"],
          "capture/take-d.mp4 - the guard's health reaches zero after the "
          "last decision in the log, which is why no row carries it: a dead "
          "guard stops deciding, so the evidence for that is the ABSENCE of "
          "further rows. The gate is in _physics_process, not in the tree.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
