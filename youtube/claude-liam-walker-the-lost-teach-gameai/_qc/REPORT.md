# _qc/REPORT.md — what was checked by looking

`./art godot-waikthrough --check` validates structure: the coverage
contract, the clip hashes, the dimensions, the time ranges, the input-log
presence and the beat references. **It cannot tell whether a described
action occurs, whether an input log is truthful, or whether the inventory is
complete.** This file is those three, and they were done by opening the
images and watching the film.

## The scoping decision, said in the open

**This is a technique-teaching film, not a complete walkthrough of The
Lost.** The assignment asks for Explain → Show → Try about one game-AI
technique in fifteen minutes; a complete walkthrough of this game's traps,
particles, shaders, audio and player move set would be a different film and
three of those already have one.

So `coverage.json`'s inventory is the behaviour tree's own observable rules
— `CHANGE-BRIEF.md` §4.1, R1 through R8 — plus the debug view. Thirteen
implemented features, five planned, thirteen evidence intervals. **Nothing
implemented is listed as planned to make the count work**, and nothing
outside the scope is listed at all, because an unrelated feature marked
*planned* would be a false claim in the other direction.

A reviewer who wants the rest: `claude-liam-walker-the-lost-gamedev`,
`-particles-gamedev` and `-animation-gamedev`, at tags `a5`, `a6` and `a7`.

## Defects this QC pass found, before the master existed

**1. The sight cone's outline was drawn on the wrong side.** Found by
opening `media/B12.png` at full size. The filled half-disc scaled its points
by `facing`; the `draw_arc` under it was hard-coded `-PI/2 .. PI/2`. A
west-facing guard had a shaded cone west and a red arc east. Fixed, asserted
(`test_guard_bt.gd` section G), **and all four takes re-rendered** — the
committed footage showed an overlay that no longer existed.

**2. The strike box was mirrored twice.** `guard.gd` had just started
mirroring `Attack.position` in `_face()` while `guard_debug.gd` was still
mirroring it too, so the box went back onto the wrong side — the exact
defect that commit claimed to fix, reintroduced by the fix. Found in the
same card.

**3. `MoveToPlayer RUNNIN`.** The first crop of B12 was centred at logical
x 200 and the overlay writes its label starting at `guard.x - 30`, so the
left panel's label ran off the edge. Widened to 206 logical px centred at
228.

**4. B16 was half a card.** The first version showed one failure and two
tallies — correct, and a thirty-second hold on a page that is two-thirds
empty. It carries all five assertions and the full message the narration
reads now.

**5. "32 checks" in two beats.** Written when the suite had 32; section G
took it to 38. Caught by building `FACTCHECK.md`, which is the only
artefact in this repository that reads the narration. A number in narration
goes stale silently.

## The frame offset, verified by what the overlay itself draws

A decision logged at *t* seconds is movie frame `round(t * 60) + 2` — the
driver's clock starts after two `await process_frame` calls in `_init`.
`compose_teach_evidence.py` has a programmatic check for this, and it is a
weak one: two frames six apart differ anyway while the guard is walking.

**The real verification is visual and it is exact.** The overlay draws
`tick N` into the frame. On `media/B12.png`, the frame chosen for log tick
16 reads **`hp 3  tick 16`** and the frame chosen for log tick 17 reads
**`hp 3  tick 17`**. The mapping is confirmed by the game's own annotation,
not by arithmetic.

## Every card, opened and read

| Card | Checked |
|---|---|
| `B12.png` | both labels fit; the cone's outline is on the same side as its fill in both panels; the trap plate is pale on tick 16 and red on tick 17; the table's six rows match the log |
| `B14.png` | six runs, two columns, the budget line, and the caveat; the guard sprite's eye points the way it is walking |
| `B16.png` | five assertions, the message in full, both tallies; the wrapped lines keep their indentation |
| `B17.png` | the starter's four lines including the `unhurt` PASS, and the solution's tally |

## Every gameplay beat, cropped and framed

One band for all five — logical (0, 110) to (368, 264) — chosen so it holds
the whole 72-pixel sight disc (the guard's origin is at y 186), the
overlay's label at y 162, and the full x range both figures visit in all
four takes. **The band is checked against every take's logged x range at
build time**, not eyeballed:

```
take c: x 5.0..238.4, inside the band 0..368
take d: x 5.0..238.4, inside the band 0..368
take k: x 6.4..238.4, inside the band 0..368
take p: x 5.0..238.4, inside the band 0..368
```

368 × 154 logical at the capture's 6× is 2208 × 924, which is exactly the
inset, so every clip is pasted at its native size and **nothing is
resampled**. Nothing is brightened, retimed, composited or re-ordered.

## Timing

Every gameplay slot's clip is cut to its beat deliberately by
`build_media_clips.py` rather than handed to the compositor's centre-cut
path, and the measured holds are **0.003 to 0.013 s** — a fraction of one
frame each, from rounding the narration up to a whole frame:

```
B06  11.330 + hold 0.003    B08   4.520 + hold 0.013
B10   4.567 + hold 0.000    B11   7.170 + hold 0.013
B13   7.060 + hold 0.007
34.65 s of action + 0.04 s of labeled hold
```

**No beat is retimed and no beat holds a frozen frame anyone could see.**
Three beats were changed to get there rather than padded: B06's and B13's
windows were opened earlier onto real action, and B10 lost a sentence.

## Audio

Liam's narration (Kokoro `am_onyx`, local) is the only audio under the body.
**Gameplay audio is muted** — the takes' `frame.wav` files are captured and
kept beside the frames, simply not mixed. The final card carries only the
existing slug-seeded stock jingle, with no narration over it, per
`OUTRO-LOCK.md`.

## The master

*Filled in after the final render.*
