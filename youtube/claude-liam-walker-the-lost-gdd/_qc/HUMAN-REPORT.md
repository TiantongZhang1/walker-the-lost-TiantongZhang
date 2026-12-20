# Reading the contact sheet, and the one thing it caught

**This file is the part Gate V cannot produce.**
`runtime/qc/final_frame_check.py` writes `_qc/REPORT.md` on every compile and
overwrites whatever is there, which is why this reading lives under its own
name. The walkthrough reel's `_qc/HUMAN-REPORT.md` is the same split for the
same reason.

## What the gate said

```
[gate-v] frames=56 BLOCKER=0 MAJOR=0
```

Fifty-six sampled frames, measured for fill, contrast and safe area. **The
gate does not read text.** That matters here more than usual: this film is
mostly type.

## What reading the sheet found

Fifty-six frames, looked at one by one.

| | |
|---|---|
| Legibility | type readable at every size the sheet shows, including the engine-capture side panels, which are the smallest type in the film |
| Tofu | none. B20's box-drawing characters (`─ │ └ ├`) render |
| Bleed | nothing runs past a card edge or off the frame. The longest card text in the beat sheet is 84 characters and B23's first card was trimmed from 87 to 82 to stay inside that |
| Safe area | respected. The lower-left source line and the lower-right brand mark are the closest things to an edge and both clear it |
| Gameplay insets | all ten read as play, not as stills. Each carries its own take id, window and key log |

### And one real defect, which no automatic check could see

**B15, B22 and B23 printed "Supply an exact document excerpt." on screen**,
in the panel where a quotation belongs, for their whole duration. That string
is `GodotDesignBoard`'s own `defaultProps` value — the toolkit's instruction
to whoever uses it — and Remotion merges `defaultProps` into anything a prop
file leaves out.

Those three beats quote no `GDD.md` line range **on purpose**: B15 is the
jump rule the document never asked for, B22 is Assignment 8's pitch ledger,
B23 is the technique and the save rules and the export state. None of them is
a reading of the design document.

**Both checkers were green on it.** `./art godot-gdd --check` asks whether a
*displayed* excerpt has a source record and cannot see one it was never
handed. Gate V reported `BLOCKER=0`.

Fixed in `scripts/build_gdd_beat_sheet.py`: a board with no line range is now
given `excerpt: ""`, so the default can never be reached. The three scenes
were re-rendered, the master recompiled, the gate re-run (`frames=56
BLOCKER=0 MAJOR=0`), and the sheet read again — the three panels are now
empty, which is the truth about them.

**One thing is not fixed.** The panel's fixed caption still reads *"Exact
excerpt; interpretation at right"* above an empty slot on those three beats,
and its heading still reads *"GDD · DOCUMENT EXCERPT"* above a line that says
the beat is not in the GDD. Both strings live in the toolkit's component,
outside this repository. Editing a dependency to improve three frames of one
film is a change nobody downstream asked for; it is written down here
instead.

## What this reading does not show

- **that the film is good to watch.** Fifty-six still frames are not a cut.
- **that the narration matches the cards it is under.** The sheet is silent.
  Timing is `build_gdd_beat_sheet.py`'s measured Kokoro durations and the
  `cues` derived from the narration text; nobody has watched all 13:59 of it
  against a stopwatch.
- **that the engine captures are the right moments.** The windows into each
  take were chosen by a person watching them, and that judgment is in
  `CAPTURE.md`, not here.
