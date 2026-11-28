# SHOTLIST.md — every beat, what is on screen, and where it came from

21 beats. **Explain → Show → Try**, with the bookends Assignment 9's film
brief and the `walker` modifier both ask for. Durations are the measured
Kokoro narration, not estimates.

| # | Segment | Shot | Source | What is on screen |
|---|---|---|---|---|
| B00 | bookend | GRAPHIC | `ClaudeComposerAsk` | The reconstructed Walker prompt, labelled RECONSTRUCTION on screen and said aloud to be one in the first ten seconds. |
| B01 | bookend | GRAPHIC | `BrutalistHesitantWriter` | What was actually built, and the slice's limits — one guard, sight through walls, no tryout. |
| B02 | EXPLAIN | GRAPHIC | `bt_node.gd` 30–38 | The three statuses, read out of the file. |
| B03 | EXPLAIN | GRAPHIC | `bt_sequence.gd` 18–23 | Sequence: stop at the first child that is not SUCCESS. |
| B04 | EXPLAIN | GRAPHIC | `bt_selector.gd` 14–19 | Selector: stop at the first child that is not FAILURE — and the order IS the priority. |
| B05 | EXPLAIN | GRAPHIC | `guard.gd` 111–118 | The tree's top half: the root Selector and `survive`. |
| B06 | SHOW | FOOTAGE | take p, 0.20–11.53 s | Patrol between the posts, with the overlay up. |
| B07 | SHOW | GRAPHIC | `guard.gd` 186–193 | The decision clock, counted in frames. |
| B08 | SHOW | FOOTAGE | take c, 6.60–11.12 s | The player enters the cone; the label changes; the strike box flashes. |
| B09 | SHOW | GRAPHIC | `guard.gd` 319–329 | `_strike` returns FAILURE during the cooldown. |
| B10 | SHOW | FOOTAGE | take c, 9.40–13.97 s | The fall-through between strikes, then the player outrunning it. **Second window from one take; see below.** |
| B11 | SHOW | FOOTAGE | take k, 0.90–8.07 s | The guard stops with the player in plain sight. |
| B12 | SHOW | STILL | `media/B12.png` | The two decision ticks, frames 95 and 101 of take k, beside the log rows that describe them. |
| B13 | SHOW | FOOTAGE | take d, 1.70–8.76 s | Three swings, the guard dies, the tick counter stops. |
| B14 | SHOW | STILL | `media/B14.png` | Six cost runs, both sides of today's change. |
| B15 | TRY | GRAPHIC | `teach/starter/bt/bt_sequence.gd` 16–19 | The stub that parses, runs, and claims everything worked. |
| B16 | TRY | STILL | `media/B16.png` | E1's five assertions on the starter, the message in full, and the solution's tally. |
| B17 | TRY | STILL | `media/B17.png` | E3 on both projects — including the PASS that says the starter's guard is unhurt. |
| B18 | bookend | GRAPHIC | `ClaudeVerdictArtifact` | Observed / fixed / defect-left / limits / untested / planned. |
| B19 | bookend | GRAPHIC | `ClaudeComposerAsk` | Your Turn, one experiment. Liam signs off here. |
| B20 | bookend | GRAPHIC | `ClaudeTitleOutro` | The locked card. **No narration.** |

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
