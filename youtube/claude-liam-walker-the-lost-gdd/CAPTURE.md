# CAPTURE.md — where this film's footage came from, and what it is not

**This reel rendered nothing.** Its ten footage beats are windows into the
walkthrough reel's fourteen 4K takes, hardlinked into `capture/` and hashed
where they sit. `youtube/claude-liam-walker-the-lost-walkthrough/CAPTURE.md`
is the primary record of how those takes were made; this file says what that
means for a film that did not make them.

---

## Why borrowed and not re-recorded

Re-driving Godot would have cost about an hour of Movie Maker time and —
more to the point — produced **different footage for the same claims**. A
design document being read against a build is the one place where the
footage ought to be the same footage the other film used, so that a reviewer
comparing the two reels is comparing two readings of one run rather than two
runs.

A hardlink costs no disk. The twenty-eight files (fourteen `.mp4`, fourteen
`-inputs.jsonl`, 293 MB) are inside this reel because `verify_gdd.py`
requires every evidence path to be **relative to the reel** and to hash to
what the ledger says.

## What the footage is

| | |
|---|---|
| Driver | `godot/tests/capture_walkthrough.gd` |
| Engine | Godot 4.7.2.stable.official `ed1daf0bf`, Forward+, Vulkan 1.4.357, RTX 5080 Laptop |
| Resolution | 3840 × 2160, Movie Maker, `--fixed-fps 60` |
| Input | scripted, through the project's **own input map** — `Input.parse_input_event`, never a method call on the player |
| Log | one `-inputs.jsonl` per take, key-down and key-up with timestamps |

## What it is not

**It is not a human playtest and this film does not claim it is.** A driver
presses keys on a schedule; it does not react, does not improvise and cannot
be surprised. What that buys is a take that re-records identically and a
window whose key presses can be **printed on the card from the log** rather
than remembered.

The author's own play-through — launch to ending, 2026-12-20 — is a separate
thing and is recorded as his in `TEST-REPORT.md` and stated as his in B24.
None of it is in this footage.

## Every gameplay beat is INSET, not full-frame

The film runs **12 minutes 4 seconds**, and all ten gameplay beats sit inside
a card rather than filling the frame. The reason is measured: Gate V counts a
pixel as content when it differs from the background by more than 28 in some
channel, and this game's darkest floor is `#16242B` against a `#17141B` sky —
a largest channel difference of **16**. A full-frame capture of this game
therefore measures underfilled and low-contrast however it is framed, on
footage that is exactly what the engine drew.

The low contrast is a design requirement rather than an accident:
`CHANGE-BRIEF.md` §6 puts the armed trap at 1.12:1 against the floor so that
a trap is not visible from across the room.

**Nothing is cropped, brightened, retimed or re-ordered.**
`scripts/frame_gameplay_footage.py` insets the clip at its own pixel values
and prints beside it, from that beat's own input log, the keys pressed inside
the window the viewer is watching.

## The windows, and the one thing the cards deliberately do not say

| Beat | Take | Window | Clip | Held final frame |
|---|---|---|---|---|
| B03 | take-e | 24.0 – 38.5 s | 14.5 s | 7.8 s |
| B04 | take-b | 0.1 – 10.5 s | 10.4 s | 18.0 s |
| B06 | take-e | 8.0 – 24.0 s | 16.0 s | 10.4 s |
| B09 | take-k | 2.0 – 30.0 s | 28.0 s | 2.1 s |
| B11 | take-n | 0.3 – 9.6 s | 9.3 s | 21.1 s |
| B12 | take-d | 3.0 – 20.5 s | 17.5 s | 14.8 s |
| B13 | take-h | 0.2 – 14.6 s | 14.4 s | 15.1 s |
| B16 | take-m | 21.0 – 39.6 s | 18.6 s | 9.9 s |
| B18 | take-j | 2.0 – 30.0 s | 28.0 s | 2.3 s |
| B19 | take-e | 38.5 – 48.7 s | 10.2 s | 19.5 s |

**166.9 s of action and 121.0 s of labelled hold.** The first cut of these
windows had it the other way round — 118.5 s of action against 169.4 s of
frozen frame — because each window was authored to its subject and not to the
length of the sentence over it. They were widened against each take's own
length. **B04 and B11 could not be widened**: take-b is 10.67 s long and
take-n is 9.70 s, so those two beats hold for eighteen and twenty-one
seconds, and the card says so on screen.

**The cards print no timestamps beside *what to watch*.** The beat sheet's
`at` values are fractions of the window, authored against the narrower cut;
widening a window rescales them without anybody re-watching the footage.
Printing them as seconds would be a measurement this reel has not taken, so
the card claims the **order** and nothing else.

## Re-running

```bash
python -X utf8 scripts/frame_gameplay_footage.py --reel "$REEL"
```

Safe to repeat. Each beat keeps its unframed cut at
`media/<beat>-unframed.mp4`; the framed output replaces `media/<beat>.mp4`,
and the kept copy is touched afterwards so that a clip written later by
`build_media_clips.py` is recognised as new and picked up. A card never ends
up inside a card.

`_qc/REPORT.md` is **Gate V's own output and it overwrites that path.** Any
report a person writes belongs at `_qc/HUMAN-REPORT.md`.
