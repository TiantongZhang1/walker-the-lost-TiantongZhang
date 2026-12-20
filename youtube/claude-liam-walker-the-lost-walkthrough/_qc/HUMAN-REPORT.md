# The film's own inventory, and what it does not show

**This file was `_qc/REPORT.md` until Gate V claimed that name.**
`runtime/qc/final_frame_check.py` WRITES `_qc/REPORT.md` on every compile,
so anything hand-written there is overwritten by the next run and was. The
generated report beside this one is the gate's own output; this file is the
part a script cannot produce. The teach reel's `_qc/HUMAN-REPORT.md` is the
same split under the same name.

**This project had already written this lesson down and I did not apply it.**
`TEST-REPORT.md` §4, *A QC script that destroyed the other QC script's
report*, records `qc_particles_master.py` writing to `_qc/REPORT.md` and
silently replacing Gate V's result on the A6 reel. Nothing errored then
either. Writing a hand-made report to that same filename on this reel is the
same fault at one remove — not a script overwriting a report, but a report
waiting to be overwritten by a script — and the recovery was `git show`,
which only worked because the file had been committed first.

## 1. The inventory, counted rather than remembered

`GDD.md` §0.5 is **108 rows**, and §0.4's own tally agrees. Built is every
row except PROPOSED (21), CORRECTED (1 — the renderer row in §0.4, a
documentation fix rather than a feature) and OVERRULED (1), less the one row
carrying two labels: **85 built**. §0.4 defines HUMAN as *"built, and whether
it is any good is a verdict only the author can give"*, so those rows are
built.

Counted per section, which is how the 85 was checked a second way:

| Section | Rows | Built |
|---|---|---|
| §1 Name | 1 | 1 |
| §2 Concept | 6 | 6 |
| §3 Game Flow | 8 | 8 |
| §4 Game Elements / Assets | 19 | 16 |
| §5 Main Characters | 6 | 5 |
| §6 Story | 4 | 4 |
| §7.1–7.2 Goal and Mechanics | 10 | 8 |
| §7.3 Abilities and Power-ups | 6 | **2** |
| §7.4 Levels and Challenges | 9 | 7 |
| §7.5 Losing and Restarting | 8 | 7 |
| §7.6 Player Skills | 5 | **2** |
| §8 Graphics and Styling | 6 | 6 |
| §9 Music and Sound | 6 | **3** |
| §10 Technical | 14 | 10 |
| **total** | **108** | **85** |

**The film shows 25 of the 85.** It is a guided tour and it says so twice —
in its first fifteen words and again in the Verdict — and the phrase
*complete walkthrough* appears nowhere in it.

## 2. Built, and not in the film

Sixty rows. The ones a viewer might reasonably expect to have seen:

| Built and not filmed | Where it is |
|---|---|
| The save file's five rules — version read first, validate before assigning, warn and stay playable, temp-file-then-rename, never the real `user://` | `save_file.gd`; `test_save_rules.gd` |
| The three autoloads and the whole menu → hall → floor → hall transition machinery | `game/`; `test_menu.gd`, `test_run_loop.gd` |
| The hit stop — four physics frames of frozen tree on a landed blow, which refuses to fire on the killing blow | `combat_feedback.gd` |
| Step dust, hit burst and dungeon motes — three `GPUParticles2D` drivers | Assignment 6's effect scenes |
| The three shaders: the dungeon surface, the trap's hint bands, the trap warning ramp | `godot/shaders/`, hand-written by the author |
| Health pips over every enemy's head, geometry in `pip_rect()` so it can be asserted | `health_pips.gd`; `test_health_pips.gd` |
| The sight band — acquire 72, release 84, derived from the player's own speed | `guard.gd`; `audit_sight_boundary.gd` |
| The flask, and a flask taken at full health being spent | `test_chest.gd` H |
| Every trap on floors two, three and four, and the buried-trap rule that found a hazard nobody could reach | `floor_spec.gd`; `test_floors.gd` I |
| The second sword upgrade — the cut that throws a blade of air after floor three | `WeaponRack`; `test_upgrade.gd` |
| Four predecessors' names, trades and scripts across sixteen roster states — 266 lines, scanned for digits | `dialogue_lines.gd`; `test_dialogue.gd` A |
| The Windows export preset, an inspected `--export-pack` and a kept `--export-release` error | `export_presets.cfg`; `TEST-REPORT.md` |

Nothing above was relabelled `planned` to make a checker pass.
`coverage.json`'s three `planned` rows are the three things that are **not
built**: floor two's sinking ground, per-floor music, and a merchant who
sells anything.

## 3. The film's own numbers

| | |
|---|---|
| Beats | 30 — four bookends, twenty-five SHOW, one outro card |
| Length | **7 min 31 s** (451.07 s), 3840 × 2160 at 30 fps, 159 MB |
| Gameplay at 1.0× | 295.9 s, **66%** of the film |
| Labelled final-frame hold | 52.2 s, **12%** |
| Retimed, slowed or sped-up gameplay | **none** |
| Silence under gameplay | **none.** Every beat's narration runs its whole length |
| Captures | 14, every one native 3840 × 2160 |
| Evidence intervals | 25, of which 23 resolve to a key press in the take's own input log |
| Narrated beats | 29. The outro card carries the jingle and no voice |

**The length and the holds are the honest version of a number this file got
wrong twice.** An earlier draft of this table said 7:18 with 39.9 s of hold,
and both came from summing the authored WINDOWS rather than from what fits.
`build_media_clips.py` refuses to drop recorded footage, and it refused:
eleven beats had windows longer than their narration, 180 s of capture that
would have been silently centre-cut. The fix was more words, not a shorter
window — eleven beats gained a sentence each, every one of them a fact
already in the repository and every one of them now a row in `FACTCHECK.md`.

## 4. Gate V — visual QC

`runtime/qc/final_frame_check.py`, 60 frames sampled off the finished master:
**0 BLOCKER, 0 MAJOR.** The generated report is `_qc/REPORT.md` beside this
file and `_qc/contact_sheet.png` is the frame strip it was read off.

It took three compiles, and the two failures are worth keeping.

**54 BLOCKERs and 50 MAJORs, one pair per gameplay beat.** Gate V counts a
pixel as content only when it differs from the background by more than 28 in
some channel. This game's darkest floor is `#16242B` against a `#17141B` sky
— a largest channel difference of **16** — so the floor is not content as far
as the checker is concerned, and a full-frame capture measures underfilled and
low-contrast however it is framed. **The low contrast is a requirement and not
an accident**: `CHANGE-BRIEF.md` §6 puts the armed trap at 1.12:1 against the
floor so that a trap is not visible from across the room. A5 and A6 met the
same wall. The two honest options were to brighten the capture, which would
misreport what the engine drew, or to frame it; `scripts/frame_walkthrough_footage.py`
frames it. Nothing is cropped, where A5 and A6 cropped three beats each —
their subject was a 24 px burst, and this film's subject is the room.

**4 BLOCKERs left, both bookends, and one of them was hiding two wrong
numbers.** The Verdict card is a fixed height and thirteen lines overflowed it
top and bottom; every passing reel in this repository uses eight or nine.
Cutting it to eight forced each claim to be read on its own, and two did not
survive that: **"58 built features" not shown is 85 − 25 = 60**, and **MP was
listed as a built feature the film left out when MP is not built at all** — it
is one of the twenty-one the GDD proposes and the game never got. The examples
now come from section 2 above, which counted the list rather than remembering
it. The outro card was the other: a 32-character title ran off the right edge,
against 25 to 30 on the five reels that pass.

**What this gate does not check.** It is a pixel gate. It has no opinion on
whether the narration is true, whether the footage shows what the narration
says, or whether the film is worth watching. `FACTCHECK.md` is the first,
`coverage.json` and `SHOTLIST.md` are the second, and the third is the
author's.
