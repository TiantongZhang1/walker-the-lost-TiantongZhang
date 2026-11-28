# SHOTLIST.md — every beat, what is on screen, and where it came from

21 beats. **Explain → Show → Try**, with the bookends Assignment 9's film
brief and the `walker` modifier both ask for. Durations are the measured
Kokoro narration, not estimates.

| # | Segment | Shot | Source | Len | What is on screen |
|---|---|---|---|---|---|
| B00 | bookend | GRAPHIC | `ClaudeComposerAsk` | 20.9 | The reconstructed Walker prompt, labelled RECONSTRUCTION on screen and said aloud to be one in the first fifteen words. |
| B01 | bookend | GRAPHIC | `BrutalistHesitantWriter` | 33.1 | What was actually built, and the slice's limits — one guard, sight through walls, no tryout. |
| B01A | EXPLAIN | GRAPHIC | `ClaudeVerdictArtifact` | 29.1 | Why a game wants this structure — and the line saying no commercial game's AI is named here, because no talk, postmortem or interview was read. |
| B01B | EXPLAIN | STILL | `media/B01B.png` | 37.4 | The learner, and the author's four learning objectives **verbatim**, parsed out of `CHANGE-BRIEF.md` §3 at build time and credited on the card. |
| B02 | EXPLAIN | GRAPHIC | `bt_node.gd` 30–38 | 30.5 | The three statuses, read out of the file. |
| B03 | EXPLAIN | GRAPHIC | `bt_sequence.gd` 18–23 | 19.9 | Sequence: stop at the first child that is not SUCCESS. |
| B04 | EXPLAIN | GRAPHIC | `bt_selector.gd` 14–19 | 21.2 | Selector: stop at the first child that is not FAILURE — and the order IS the priority. |
| B05 | EXPLAIN | GRAPHIC | `guard.gd` 111–118 | 18.2 | The tree's top half: the root Selector and `survive`. |
| B06 | SHOW | FOOTAGE | take p, 0.20–11.53 s | 11.3 | Patrol between the posts, overlay up, F10 pressed on camera. |
| B07 | SHOW | GRAPHIC | `guard.gd` 186–193 | 36.0 | The decision clock, counted in frames. |
| B08 | SHOW | FOOTAGE | take c, 6.60–11.12 s | 4.5 | The player enters the cone; the label changes; the strike box flashes. |
| B09 | SHOW | GRAPHIC | `guard.gd` 319–329 | 41.4 | `_strike` returns FAILURE during the cooldown. |
| B10 | SHOW | FOOTAGE | take c, 9.40–13.97 s | 4.6 | The fall-through between strikes, then the player outrunning it. **Second window from one take; see below.** |
| B11 | SHOW | FOOTAGE | take k, 0.90–8.07 s | 7.2 | The guard stops with the player in plain sight. |
| B12 | SHOW | STILL | `media/B12.png` | 44.2 | The two decision ticks, frames 95 and 101 of take k, beside the log rows that describe them. |
| B13 | SHOW | FOOTAGE | take d, 1.70–8.76 s | 7.1 | Three swings, the guard dies, the tick counter stops. |
| B14 | SHOW | STILL | `media/B14.png` | 35.5 | Six cost runs, both sides of the change, and the budget. |
| B15 | TRY | GRAPHIC | `teach/starter/bt/bt_sequence.gd` 16–19 | 27.8 | The stub that parses, runs, and claims everything worked. |
| B16 | TRY | STILL | `media/B16.png` | 31.2 | E1's five assertions on the starter and the failure message in full. |
| B16A | TRY | GRAPHIC | `teach/solution/bt/bt_sequence.gd` 18–23 | 18.7 | **The fix**, four lines. |
| B16B | TRY | STILL | `media/B16B.png` | 17.1 | The same byte-identical check, passing. |
| B17 | TRY | STILL | `media/B17.png` | 48.1 | E3 on both projects — including the PASS that says the starter's guard is unhurt. |
| B18 | bookend | GRAPHIC | `ClaudeVerdictArtifact` | 52.0 | Observed / fixed / defect-left / limits / untested / planned. |
| B18A | bookend | STILL | `media/B18A.png` | 33.6 | Who wrote what, and the game revision shown — read from git at build time. |
| B19 | TRY | GRAPHIC | `ClaudeComposerAsk` | 26.4 | Your Turn: the challenge a viewer can attempt from the repository. Liam signs off here. |
| B20 | bookend | GRAPHIC | `ClaudeTitleOutro` | 5.0 | The locked card. **No narration.** |

**26 beats, 11:01.** The segments the assignment names:

| Segment | Length | |
|---|---|---|
| **SHOW** | **191.7 s** | the longest, as the assignment asks |
| TRY | 169.2 s | |
| EXPLAIN | 156.3 s | |
| bookends | 144.6 s | B00, B01, B18, B18A, B20 |

**B19 is counted in TRY, not with the bookends.** It is the Walker "Your
Turn" card *and* the Try segment's last required part — Assignment 9 asks
Try to end with "a challenge the viewer can attempt from the repository",
and B19 is that challenge.

## Two beats draw from one take, and that is a framing choice

B08 takes `take-c` 6.60–11.12 and B10 takes 9.40–13.97. They overlap by
**1.72 s**, which covers the second strike and the fall-through after it.
The alternative was to cut B10 at 11.12 and give it 2.85 s for a 4.57 s
narration — a 1.7 s frozen frame, which the walkthrough contract forbids on
gameplay and which this film does not use anywhere.

## Every footage beat fits its window

No beat holds a frozen frame and no beat is retimed. The builder prints a
`fits` or a `HOLD` line for each one on every run and refuses to go quiet
about it:

```
B06   take-p    0.20- 11.53 of 12.03 s   narration 11.33 s  fits
B08   take-c    6.60- 11.12 of 14.32 s   narration  4.52 s  fits
B10   take-c    9.40- 13.97 of 14.32 s   narration  4.57 s  fits
B11   take-k    0.90-  8.07 of  8.22 s   narration  7.17 s  fits
B13   take-d    1.70-  8.76 of  8.82 s   narration  7.06 s  fits
```

Three of those five needed a change to get there. B06's window was opened
0.6 s earlier so the F10 press is on camera and the narration still ends
with the action; B13's was opened 1.9 s earlier onto the approach; and
B10 **lost a sentence**, because the honest way to close a 1.14 s gap is to
say less, not to freeze the picture.

## The code panels

Seven, all `GodotDevWorkbench` in `code` mode, all of them the code half of
a code-then-result pair. **No panel's text is typed into the beat sheet:**
each beat names a path and a line range and `build_teach_beat_sheet.py` puts
the bytes on the panel at build time. The panel holds **exactly 13 wrapped
rows** at `codeFontSize` 24 and overflowing it clips silently, which is what
the pilot render is for.

## What is not in this film

The room's traps, its particles, its shaders, its audio and the player's
whole move set. They are Assignments 5, 6 and 7 and they have their own
reels. `coverage.json` states that scoping rather than leaving a reader to
infer it, and `_qc/REPORT.md` says it again in the open: **this is a
technique-teaching film, not a complete walkthrough of The Lost.**
