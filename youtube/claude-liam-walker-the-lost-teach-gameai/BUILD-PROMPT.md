# BUILD-PROMPT.md — how this reel is rebuilt from the repository

Everything runs from the repository root, `walker-the-lost-TiantongZhang`.

```bash
export GODOT="../Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64.exe"
export ART="../brutalist.art-main"
export REEL="$PWD/youtube/claude-liam-walker-the-lost-teach-gameai"
```

`$GODOT` is not on PATH on the machine this was built on;
`scripts/run-test.sh:69` resolves it relative to the repository and `GODOT=`
overrides it.

---

## 0. Start from a clean engine cache

```bash
rm -rf godot/.godot
"$GODOT" --headless --path godot --import
```

Zero import errors is part of the claim, not a precondition.

## 1. The suites behind every number

Always through the wrapper. It is the only thing that fails on a
`SHADER ERROR`, `SCRIPT ERROR` or **`Failed loading resource`** line, all of
which Godot prints while still exiting 0.

```bash
./scripts/run-test.sh test_guard_bt.gd 60                 # 38 checks
./scripts/run-test.sh cost_behaviour_tree.gd 60 300       # x3, fresh processes
python -I tools/check_claude_refs.py                      # 61 assertions
python -I tools/check_reel_tracked.py                     # every reel

for p in solution starter; do for t in e1_composites e2_condition e3_priority; do
  GODOT_PROJECT=teach/$p ./scripts/run-test.sh test_$t.gd 60
done; done
```

**Every exercise check must disagree between the two projects**: PASS on the
solution, FAIL **on an assertion** on the starter. Solution 5/4/4 with zero
failures; starter 5 checks 4 failures, 4 checks 1 failure, 4 checks 1
failure, and **zero `SCRIPT ERROR` lines in all three starter logs** — a
crash there is the wrong reason to fail.

## 2. The recorded evidence files

```bash
mkdir -p evidence/a9
# three fresh cost runs, with the pre-change figures in the header
./scripts/run-test.sh cost_behaviour_tree.gd 60 300 >> evidence/a9/cost.txt
# the six exercise runs, both projects
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh test_e1_composites.gd 60 \
    > evidence/a9/e1-starter.txt
# ... and so on for e2, e3 and the solution side
```

The exact loop that produced these is in this reel's git history; the files
carry their own command line and timestamp in a header comment.

## 3. The four takes — real play, 4K

```bash
python -I scripts/render_takes.py p c k d --out "$REEL/capture" \
    --driver res://tests/capture_guard.gd
python -I scripts/encode_captures.py --frames "$REEL/capture" --reel "$REEL"
```

`render_takes.py` writes a temporary `godot/override.cfg` and removes it
again: Movie Maker fixes its output size from the window size at engine
startup, before `--resolution` and before any script runs, so without the
override the same command silently records 1280 × 720.

**A render is evidence only if it printed `CAPTURE OK`.** Each take asserts
its own outcome; `CAPTURE.md` lists what each one asserts.

**You can use the machine while this runs.** The driver re-presses its held
keys every frame, because Godot releases every pressed key when the window
loses focus and a 4K take needs a real window for minutes.

**Per-driver `--quit-after`.** This driver's takes `p`, `c` and `d` share
their letters with three earlier films' takes and mean different things;
`c` is now in its **fourth** table. A bound that is too low does not fail
loudly — the engine quits mid-take, the frames already written look normal,
and the only symptom is a missing `CAPTURE OK`.

> **Two of these takes wait on the world, not on a clock.** `_leg_until` and
> `_wait_until` hold an input until the guard is somewhere specific and the
> trap is in a specific state. Their length therefore moves a little between
> runs, and a condition that never comes true ends the take with
> `CAPTURE FAILED` rather than hanging the render.

## 4. The evidence cards

```bash
python -X utf8 scripts/compose_teach_evidence.py
```

Writes `media/{B12,B14,B16,B17}.png` and the measurement reports in
`evidence/a9/`. Every figure is read here at build time from the take logs
and the recorded runs; nothing is typed. Delete a frame and the script stops
rather than drawing a stale number.

**This step needs the 4K PNG sequences**, which are not committed. Run step
3 first in a fresh clone.

> **LOOK at B12 before you go on.** It is two frames of take k with the
> overlay's own label in them, and the label is how you verify the frame
> offset: the frame chosen for log tick 16 must read `tick 16`. It is also
> where the sight cone's mirrored-outline defect was found, after two checks
> had already passed on the same overlay.

## 5. The beat sheet, the audio, the clips

```bash
python -X utf8 scripts/build_teach_beat_sheet.py        # first pass
cd "$ART" && PYTHONUTF8=1 python -X utf8 \
    runtime/scripts/generate_audio_kokoro.py "$REEL"
cd - && python -X utf8 scripts/build_teach_beat_sheet.py  # second pass
python -X utf8 scripts/build_source_snapshot.py "$REEL"
python -X utf8 scripts/build_teach_coverage.py
python scripts/build_media_clips.py "$REEL"
```

**Run the beat sheet builder twice, and not a third time** once the Remotion
batch has stamped it. Its cue times and `show` markers are fractions of a
beat, not absolute seconds, and the second pass turns them into seconds
against the measured narration. A pass after `build_media_clips.py` rounds a
refined duration back down and the beat silently loses its Remotion stamp,
so the batch will not re-render it and the compiler will refuse it.

**If you edit a narration mid-flow the order is build → audio → build**, not
audio → build. The builder carries the previous sheet's `actual_duration_s`
forward, so a changed sentence keeps the old length until the audio for it
has been regenerated and the sheet re-read.

**There is no timing step, and `scripts/finalise_beat_timing.py` must not be
run.** It and `scripts/fit_beat_panels.py` are carried-over scripts that
`chdir` into **walker-ninja-TiantongZhang**; on 2026-10-28 running one of
them rewrote that repository's beat sheet. Both refuse to run now and
`TOOLCHAIN.md` marks them **Reshape**.

`-I` is wrong for the toolkit's scripts: it implies `-E`, which drops
`PYTHONUTF8`. Use `-X utf8` and no `-I`.

**Every footage beat must print `fits`.** The builder prints one line per
gameplay beat and a `HOLDS` block at the end if any of them would need a
frozen frame. The fix is to shorten the narration, move its content into the
code beat beside it, or open the window earlier onto real action — never to
pad the beat and never to slow the footage.

## 6. The official check — before rendering and again at handoff

```bash
cd "$ART"
PYTHONUTF8=1 bash art godot-waikthrough --check "$REEL"
```

Expected:

```json
{"status": "PASS", "game": "walker-the-lost-TiantongZhang",
 "implemented_features": 13, "planned_features": 5,
 "evidence_intervals": 13}
```

It validates the coverage contract, the clip hashes, the dimensions, the
time ranges, the input-log presence and the beat references at native
3840 × 2160. **It cannot tell whether a described action occurs, whether an
input log is truthful, or whether the inventory is complete.** Those are
`_qc/REPORT.md`'s job and they are done by looking.

`godot/override.cfg` must not exist when the snapshot is built. It is
written at the start of a render and removed at the end, and committing it
would put a file in the film's evidence that no clone has.

## 7. Pilot, batch, master

```bash
cd "$ART"
PYTHONUTF8=1 python -X utf8 runtime/scripts/remotion_scenes.py "$REEL" --only B04 --force
PYTHONUTF8=1 python -X utf8 runtime/scripts/remotion_scenes.py "$REEL"
bash art final "$REEL" --height 2160 --fps 30 --out "$REEL/exports/landscape"
```

The flag is `--only <BID>`, not `--beat`. Without `--force`,
`remotion_scenes.py` skips any beat that already has a `media/<BID>.mp4`,
whatever changed in its props.

**Check the clips before you trust the master.**

```bash
python -I tools/check_film_durations.py
```

The compiler's per-beat line prints the duration the beat **asked for**,
measured before the file exists. On this film's first clean compile one
still came out 9.85 s short of its own beat while the log said 37.5 s, and
the only thing that noticed was the total, at the end of a forty-minute
render:

```
[art] compiled B01B  STILL    37.5s  ← B01B.png
[art] REFUSED: Output duration 652.367s does not match timeline 662.233s
```

It did not reproduce on a clean rebuild — `rm -rf clips/` and compile
again. The checker runs in a second and names the beat rather than the
total.

**Do not re-run the beat sheet builder after the Remotion batch.** The batch
stamps `shot.remotion.rendered.at` into the sheet and `compile.py:485`
refuses a beat that has a pattern and no stamp.

**Render a pilot and extract a frame and LOOK at it before batching** —
and **pick the pilot for its risk, not for how interesting it is.** The
panel capacities below are measured off rendered frames, none of them is
enforced by a schema, and overflowing any of them clips silently.

> **Pilot the beat whose props you INVENTED.** This film piloted B04, a
> `GodotDevWorkbench` code panel, and it was perfect — because its props
> were copied wholesale from Assignment 7's sheet. The beat that was broken
> was B01, whose props I had made up: the component takes `text`,
> `triggerWords` and `contextItems`, I passed `title`, `body` and
> `correction`, it rendered its defaults, and Gate V refused the master
> three compiles later with `content fills only 23% of the safe area`.
>
> Before batching, **diff your prop keys against a sheet that is known to
> render**, or open `runtime/remotion/src/scenes/<Pattern>.tsx` and read the
> `zod` schema at the top. Either takes under a minute. Two further
> components were wrong in this film and one of them, `ClaudeTitleOutro`'s
> missing `slug`, has been wrong in Assignment 7 since November.

| Surface | Holds | What overflowing looks like |
|---|---|---|
| `GodotDevWorkbench` code panel | **exactly 13 wrapped rows** at `codeFontSize` 24 — count ROWS, not source lines | the excerpt stops mid-file and a cue points at a line nobody can see |
| `GodotDevWorkbench` notes column | **2** cards, about 160 characters of value in total | the second card is cut off mid-sentence |
| `ClaudeVerdictArtifact` | about **8** `artifactLines` | the card grows past 1080 and clips top and bottom |
| `BrutalistHesitantWriter` context card | **2** rows of `detail` at about 37 characters | the third row sets below the card's border |

Do not shrink `codeFontSize` below 23 to fit more in. Remotion accepts a
smaller value without complaint and the panel clips anyway.

## 8. What must be true at handoff

- `./art godot-waikthrough --check` passes again, after the render.
- `git diff --stat godot/shaders/ scripts/run-test.sh` prints nothing for
  every agent commit.
- `python -I tools/check_claude_refs.py` reports 0 problems and `CLAUDE.md`
  is under 120 lines.
- **`python -I tools/check_film_durations.py` reports OK.** Every clip is
  the length its beat says it is. With no argument it checks the reel you
  just built; `--all` checks every reel and will report Assignment 6's
  `B11B.mp4`, whose uncommitted `clips/` predates a sheet rebuild and whose
  shipped master is fine.
- **`python -I tools/check_reel_tracked.py` reports OK for every reel.** It
  checks the thing a clean `git status` cannot tell you. `.gitignore`'s `!`
  exceptions are per-filename globs, and a file that is present here,
  hashed by the ledger and missing from every clone has got through **four
  times** in this repository's history.
- The master plays: code at reading size, highlights on the lines the cues
  name, every gameplay beat labelled and fitting its window, and the outro
  the locked card with no narration over it.
- `FACTCHECK.md` still matches what the narration says, including the rows
  marked REASONING rather than MEASURED and the two corrections it records.
- **The checker passes in a FRESH CLONE of the tag, not only here.** That is
  a different check and it has failed twice in this repository's history,
  both times on line endings that `git status` and `git diff` cannot show
  you.

  ```bash
  git clone --branch a9 --single-branch <repo> /tmp/verify-a9
  cd /tmp/verify-a9 && "$GODOT" --headless --path godot --import
  cd "$ART" && PYTHONUTF8=1 bash art godot-waikthrough --check \
      /tmp/verify-a9/youtube/claude-liam-walker-the-lost-teach-gameai
  ```

## Not done, and not implied

- **No tryout.** Nobody has worked through `teach/TUTORIAL.md`. Every claim
  in this film about what a learner will find hard is predicted, the Verdict
  beat says so out loud, and `teach/REPORT.md` labels it in six places.
- **This is not a complete walkthrough of The Lost.** The inventory is the
  behaviour tree's rules plus the debug view. The traps, particles, shaders,
  audio and the player's move set are Assignments 5, 6 and 7 and have their
  own reels.
- **The player's sword only hits east**, and this film states that and does
  not fix it. `player.tscn` puts `Hitbox` at (10, −4) as a direct child of
  `Player` and nothing mirrors it. Take `d` is arranged so the film does not
  depend on the defect.
- **No real-time frame rate is claimed.** Movie Maker renders offline.
