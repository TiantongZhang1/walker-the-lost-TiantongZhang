# SOURCES.md — where every frame, number and sentence in this film comes from

Assignment 10 allows Claude throughout and asks what it contributed. This
file is the line-by-line split. `PROMPTS.md` is the sequence of asks;
`FACTCHECK.md` is one row per narrated sentence.

---

## 1. The document

| | |
|---|---|
| File | `GDD.md`, 681 lines, 37,397 bytes, LF |
| SHA-256 | `a40c4c4bc5afe7e13128f323f900fb8b44f46417bc1cf75dbabd1172403a75bd` |
| Recorded in | `gdd-evidence.json` → `document.sha256`, checked on every run |
| Written | 2026-10-17, for Assignment 4, outside this repository |
| Brought in | Assignment 10, with **one factual correction** (the renderer row, §0.4) and a status pass that labelled every feature |

**The design prose is the author's October document unchanged.** What
Assignment 10 added to it is §0 — the labels, the count, the five named
absences, the overrule and the correction — and the per-row status column in
§0.5. The film quotes nine passages; **four of them are from §0**, which is
Claude's structuring of the author's material, and five are from the original
design sections. Every quotation is read out of the file at build time, so
this split can be checked by reading the line numbers in `GDD-COVERAGE.md`
against the document.

## 2. The footage

Fourteen 4K takes, **not rendered for this film**. They are the walkthrough
reel's takes, hardlinked into `capture/` so the evidence ledger's paths stay
inside the reel, and hashed where they sit.

| | |
|---|---|
| Driver | `godot/tests/capture_walkthrough.gd`, the author's own project |
| Engine | Godot 4.7.2.stable.official `ed1daf0bf`, Forward+, Vulkan 1.4.357, RTX 5080 Laptop |
| Resolution | 3840 × 2160, Movie Maker, `--fixed-fps 60` |
| Input | scripted, through the project's **own input map** — `Input.parse_input_event`, never a method call on the player |
| Log | one `-inputs.jsonl` per take, key-down and key-up with timestamps |

**This is not a human playtest and the film does not claim it is.** A driver
presses keys on a schedule; it does not react. What that buys is a take that
can be re-recorded identically, and a window whose key presses can be printed
on the card from the log rather than remembered.

Ten of this film's twenty-eight beats are footage. The windows into each take
are authored — chosen by a person who watched them — and `--windows` prints
them all.

## 3. The numbers

Every count in the narration is derived, and the derivation is runnable:

| Claim | Where it comes from |
|---|---|
| 108 feature rows, 21 never built, **87 built** | `scripts/build_gdd_beat_sheet.py --count`, reading `GDD.md` §0.5 |
| 4,605 headless assertions across 33 suites | the sweep recorded in `TEST-REPORT.md` |
| the roll: 0.300 s committed, i-frames 0.050 → 0.250 | `godot/features/player/player.gd`; `test_roll.gd` C, E |
| step up 39 px, level gap 58, rising gap 44 | `godot/tests/audit_jump_reach.gd`, driving the real player |
| the swing: 18 frames at 30 fps, `LOOP_NONE`, window 0.200–0.333 s | `godot/animations/player.tres`; `test_swing_clip.gd` |
| 266 dialogue lines, 16 roster states, no digit in any | `test_dialogue.gd` A |
| CALDER sees 280 px | `floor_03.tres`; `test_floors.gd` K |
| floor four's boss reaches 28 px | `floor_04.tres`; `test_floors.gd` K |
| the arena is carved out of 1920 px | `CHANGE-BRIEF.md` §9.0.18 |
| three autoloads named, none existing | `godot/project.godot` has no `[autoload]` section |
| the renderer row wrong for two months | `GDD.md` §0.4, and the first commit's `project.godot` |

**One number in the film is explicitly NOT derived and is named as such:**
§3's *fifteen to twenty-five minutes a floor*. Nobody has ever timed a floor.
The film says so.

## 4. What Claude wrote

- the beat sheet, the evidence ledger and the twenty-four narration scripts;
- `scripts/build_gdd_beat_sheet.py` and the `--count` tally;
- the generalisation of `scripts/frame_walkthrough_footage.py` into
  `scripts/frame_gameplay_footage.py`, which now serves both reels;
- every card, board, excerpt panel and verdict line;
- the four predecessors' names and trades — **OREN, VASHTI, CALDER, ISOLDE**,
  a guard, a digger, a bellringer and a priest. The document names nobody.
  They are `[proposal]`, they live in one array in one file, and the film
  says on screen that they are the author's to overwrite.

## 5. What is the author's and was not written by Claude

- **`GDD.md`'s design prose**, all eleven sections, 2026-10-17;
- **the override of §0.3**, 2026-12-11, in the author's own words, quoted in
  `CHANGE-BRIEF.md` §9.0.11 and shown on screen in B21;
- **the decision to build four floors**, and every instruction behind the
  game the footage shows;
- **the play-through verdict.** The author played the finished game from
  launch to ending on 2026-12-20 and reported no problems. B24 states that as
  **his** verdict and does not elaborate on it, because a verdict Claude
  elaborates is a verdict Claude wrote.

## 6. The voice, the music and the look

| | |
|---|---|
| Narration | Kokoro, `am_onyx`, local, $0.00. Durations in `mp3/timings.json` are ground truth |
| Music | none under narration. The only music you hear is the game's own `music-loop.ogg`, inside the capture, and the silence after it stops in B19 |
| `music-loop.ogg` | generated with Suno. **Suno retains ownership**; personal and non-commercial use only. It is in the game, not added to the film |
| Cards and boards | Remotion, the house `claude` palette; ground `#FAF9F5` |
| Typeface | the system's own sans and mono — Segoe UI and Consolas on this machine, with DejaVu fallbacks |

**No named living artist's style, copyrighted character, brand or existing
piece of music appears in any prompt or on any card.**

## 7. What nobody has checked

- whether a viewer who has not read `GDD.md` can follow eleven sections in
  twelve minutes;
- whether the nine quotations are the nine most worth quoting;
- whether the card reveals land on the words they are meant to — they are a
  **proportional estimate**, because Kokoro gives one duration per beat and
  not one per word;
- whether this film's reading of §5 — that four signature techniques is the
  strongest sentence in the document — is the author's reading too.
