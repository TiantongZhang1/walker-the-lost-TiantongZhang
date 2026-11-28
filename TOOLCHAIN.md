# TOOLCHAIN.md — what was carried over from walker-ninja, and what state it is in

This repository is a continuation, not a fresh start. Assignments 4–10 each need
a Brutalist explainer film and a headless check run, and that machinery already
exists in `walker-ninja-TiantongZhang`. Rewriting it would have cost days and
taught nothing, so `scripts/`, `tools/` and the two generic Godot test harness
files were copied across on 2026-10-17.

**None of walker-ninja's game content was copied** — no scenes, no sprites, no
audio, no level data, no `test_game.gd`. Only build and documentation machinery.

## How to read the table

The "ninja refs" column is a mechanical count: occurrences of `ninja`, `slime`,
`spike`, `horse`, `cyber`, `dash`, `b05`, `b09`, `death_laugh`, `a3_` in the
file. It is a signal, not a verdict — a script can score 1 and still be useless
here because its *purpose* was walker-ninja-specific. The status column is the
verdict.

| Status | Meaning |
|---|---|
| **Generic** | Runs here unchanged. Parameterised by arguments or by data files. |
| **Reshape** | The logic is reusable; the data inside it is walker-ninja's and must be replaced. |
| **Reference** | Kept only as a worked example. Its purpose was specific to walker-ninja's A2 or A3 deliverable. |

## scripts/

| File | Lines | ninja refs | Status | What it does |
|---|---|---|---|---|
| `build_source_snapshot.py` | 87 | 0 | **Generic** | Records the exact playable source revision behind a film |
| `encode_captures.py` | 101 | 0 | **Generic** | Encodes raw frame sequences from Movie Maker into capture MP4s |
| `render_takes.py` | 127 | 0 | **Generic** | Drives Godot to render gameplay takes as lossless frames |
| `build_media_clips.py` | 116 | 0 | **Generic** | Builds the compositor's working clips from captures |
| `build_char_sheet.py` | 107 | 0 | **Generic** | Lays a character's poses out into one contact sheet |
| `import_pose.py` | 326 | 0 | **Generic** | Imports a generated pose image into the Godot asset layout |
| `record-build.cjs` | 36 | 0 | **Generic** | Records source + existing evidence without mutating game state |
| `finalise_beat_timing.py` | 117 | 2 | **Reshape, guarded** | Binds beat durations to the narration's `timings.json`. **`chdir`s into walker-ninja** — guarded, see below |
| `fit_beat_panels.py` | 178 | 6 | **Reshape, guarded** | Brings code excerpts down to the workbench panel. **`chdir`s into walker-ninja** — guarded, see below |
| `synth_placeholder_sfx.py` | 201 | 1 | **Reshape** | Synthesises placeholder SFX before real ones exist |
| `check_enemy_visibility.py` | 77 | 2 | **Reshape** | Asserts an enemy is readable against its background |
| `build_beat_bookends.py` | 105 | 17 | **Reshape** | Builds the Walker opening/summary bookend beats |
| `build_beat_sheet.py` | 522 | 25 | **Reshape** | Slices code excerpts by line range into film beats |
| `build_gamedev_ledger.py` | 322 | 27 | **Reshape** | Builds the evidence ledger the checker validates |
| `build_coverage.py` | 494 | 44 | **Reshape** | Builds `coverage.json` — the film's claim-to-evidence map |
| `build_level_map.py` | 123 | 15 | **Reference** | Draws walker-ninja's level as a map image |
| `check_trap_visibility.py` | 73 | 14 | **Reference** | Asserts walker-ninja's spike trap is visible before it fires |
| `mix_death_laugh.py` | 99 | 1 | **Reference** | Mixes one specific walker-ninja death sound |
| `compose_b05_evidence.py` | 83 | 4 | **Reference** | Composed one A2 beat's evidence image |
| `compose_b09_evidence.py` | 106 | 4 | **Reference** | Composed one A2 beat's evidence image |

### Written here, for this repository

Nothing below was carried over, so none of it can reach another repository.
They are listed because `TOOLCHAIN.md` is the file a reader checks before
running anything in `scripts/`, and "it is not in the table" is not an answer.

| File | Written for | What it does |
|---|---|---|
| `run-gpu-cost.sh` | A6 | The **windowed** runner for `godot/tests/gpu_cost_effects.gd`. A separate wrapper rather than a flag on `run-test.sh`, which passes `--headless`: `CLAUDE.md` requires that wrapper's diff to stay empty after an agent session, and a headless GPU reading is `0.000` ms for every condition |
| `build_effect_strip.py` | A6 | Lays a revision's kept frames out as one strip, so two revisions are cropped and scaled identically and can be held against each other |
| `build_particles_beat_sheet.py` | A6 film | Authors the beat sheet. Reads every code panel's text out of its file at build time; run it twice, before and after the narration, because its cue times are fractions of a beat |
| `build_particles_ledger.py` | A6 film | Builds `gamedev-evidence.json`. Refuses to write if a panel's text is not what is on disk, or if `godot/override.cfg` exists |
| `compose_particles_evidence.py` | A6 film | Composes the four evidence cards and **measures every figure on them** from the committed capture frames |
| `frame_particles_footage.py` | A6 film | Crops three of the five gameplay beats to the action band and frames all five, with numbers read from the take logs |
| `compose_lost_evidence.py`, `compose_a5_extras.py`, `crop_footage_beats.py`, `frame_footage_beats.py` | A5 film | The previous film's equivalents. Hard-wired to that reel's beat ids |

`encode_captures.py` and `render_takes.py` are in the carried-over table above
and are still **Generic**, but both were extended for A6: a take letter, and a
per-driver `--quit-after` table. Takes `p` and `c` are used by two different
drivers with very different lengths, and the shared bound silently truncated
one of them.

### Two of these rewrite the other repository

`finalise_beat_timing.py` and `fit_beat_panels.py` both begin with

```python
ROOT = r"D:\Graduate\2026Fall\7270\walker-ninja-TiantongZhang"
os.chdir(ROOT)
```

and then edit `youtube/claude-liam-walker-ninja-gamedev/beat_sheet.json`. That
is what **Reshape** meant here and nobody had tested it: run either one from
this repository and it silently modifies walker-ninja, which holds the
submitted `a2-submitted` and `a3` tags.

It happened twice on 2026-10-28 — once from BUILD-PROMPT.md step 6, which named
`finalise_beat_timing.py`, and once while testing a guard that had failed to
insert. Both times `git -C ../walker-ninja-TiantongZhang checkout --` undid it;
`git status --porcelain` is empty there and `a3` still points at HEAD.

Both now `raise SystemExit` before `os.chdir` and BUILD-PROMPT.md no longer
names either. Neither is needed: `generate_audio_kokoro.py` writes
`actual_duration_s` and `audio_file` back itself, and this reel's cue times and
panel sizes are authored in `scripts/build_lost_beat_sheet.py`.

**The rule this earns:** a **Reshape** row means *not yet reshaped*. Read the
first twenty-five lines of any carried-over script before running it, and look
for `os.chdir` or a hardcoded `ROOT`.

## tools/

| File | Lines | ninja refs | Status | What it does |
|---|---|---|---|---|
| `blender/export_glb.py` | 48 | 0 | **Generic** | Saves the Blender scene and exports `.glb` — pass `export_format='GLB'` explicitly, it defaults to an empty string |
| `build_a3_ledger.py` | 210 | 14 | **Reshape** | A3's evidence ledger builder |
| `compose_a3_evidence.py` | 307 | 26 | **Reshape** | A3's evidence image compositor |
| `build_a3_beat_sheet.py` | 408 | 36 | **Reshape** | A3's beat sheet builder |
| `write_a3_reel_docs.py` | 475 | 51 | **Reference** | Wrote A3's reel documentation |
| `blender/build_torch.py` | 167 | 7 | **Reference** | Built A3's wall torch from four primitives |
| `blender/build_slime.py` | 205 | 13 | **Reference** | Built A3's slime; contains the reusable `fit_to_size()` helper |
| `blender/build_spike_trap.py` | 146 | 15 | **Reference** | Built A3's pop-up floor trap |

## godot/tests/

| File | Status | What it does |
|---|---|---|
| `route_driver.gd` | **Generic** | Feeds a scripted input route into a running scene |
| `test_keyboard.gd` | **Generic** | Synthesises key events for headless runs |

`test_game.gd` (49 KB of walker-ninja assertions), `check_assets_3d.gd`,
`capture_*.gd` and `capture_walkthrough.gd` were **not** copied. They assert
against scenes that do not exist here.

## Outside the repository

The Brutalist film toolkit itself is not vendored. It lives at
`D:\Graduate\2026Fall\7270\brutalist.art-main\` and is driven by the `./art`
CLI and the `godot-gamedev` skill. The scripts above are the glue between this
repository and that toolkit.

Also outside: Godot **4.7.2.stable.official** and Blender **5.2.2 LTS**, both
beside this repository in the course folder. `run-game.bat` finds Godot by a
path relative to itself, so moving the whole course folder is fine and
separating this repository from the Godot download is not.

---

## Assignment 7's film chain

| Script | What it does | Status |
|---|---|---|
| `godot/tests/capture_animation.gd` | three takes, each asserting its own outcome before a frame counts | **Keep** |
| `scripts/build_animation_beat_sheet.py` | the beat sheet. Run it **twice, not three times** | **Keep** |
| `scripts/compose_animation_evidence.py` | the four evidence cards and `evidence/a7/*.txt` | **Keep** |
| `scripts/frame_animation_footage.py` | crops and frames the three gameplay beats, at integer scale only | **Keep** |
| `scripts/build_animation_ledger.py` | `gamedev-evidence.json` | **Keep** |

Two carried-over scripts were **fixed** rather than carried:

- `scripts/encode_captures.py` had a hard-coded tuple of take letters and
  silently skipped two of this film's three takes. It discovers takes from
  the render root now, with `--takes` to override.
- `tools/check_sword_reach.py` had been crashing since revision 7.0.9 — the
  legless cut dropped the tallest torso column below its hard-coded
  threshold. The threshold is derived from the cell now.

`tools/check_reel_tracked.py` is new: it reads every reel's evidence file
and beat sheet and asks git whether each media path is actually tracked.
Three times in this repository a file the evidence needed was silently
`.gitignore`d, and a clean `git status` cannot tell you.

`scripts/finalise_beat_timing.py` and `scripts/fit_beat_panels.py` remain
**Reshape** and must not be run: both `chdir` into
`walker-ninja-TiantongZhang`.

## Written for Assignment 9's film, 2026-11-28

| Script | What it does | Status |
|---|---|---|
| `godot/tests/capture_guard.gd` | four takes, each asserting its own outcome; two of them wait on the world rather than on a clock | **Keep** |
| `scripts/build_teach_beat_sheet.py` | the beat sheet. Run it **twice, not three times**, and after an edited narration run build → audio → build | **Keep** |
| `scripts/build_teach_coverage.py` | `coverage.json`, with every time resolved by a **predicate over the take's own decision log** | **Keep** |
| `scripts/compose_teach_evidence.py` | the four evidence cards and `evidence/a9/*.txt` | **Keep** |
| `scripts/frame_teach_footage.py` | crops and frames the five gameplay beats, one band for all of them, checked against every take's x range | **Keep** |

**`scripts/render_takes.py` gained a fourth per-driver `--quit-after`
table.** Takes `p`, `c` and `d` now mean four different things across four
drivers — `c` is in its fourth table — which is why these are keyed by
driver path and never merged. A bound that is too low does not fail loudly:
the engine quits mid-take and the only symptom is a missing `CAPTURE OK`.

**`scripts/build_source_snapshot.py` was carried from Assignment 1's
walkthrough unchanged and worked first time.** It is what makes
`coverage.json`'s `build_id` a content hash of the source rather than a
number somebody typed, and it includes the capture driver on purpose: the
driver decides what the footage contains.

**A note on the predicate idea, because it is the one new thing here.**
Assignment 1's `scripts/build_coverage.py` resolved evidence times from text
LABELS the driver wrote into its log. A label is the driver's opinion about
what it was doing. `build_teach_coverage.py` instead runs a predicate over
the guard's own recorded status dictionary — "the first tick whose deciding
leaf is KeepClear and whose ArmedTrapAhead answered SUCCESS" — so the time
of a claim is the time the tree actually said so, and a predicate that
matches nothing stops the build instead of emitting a stale number.

**`tools/check_film_durations.py` is new, and it exists because of one
line.** The compositor refused Assignment 9's master with *"Output duration
652.367s does not match timeline 662.233s"* — nine point eight seconds
missing out of eleven minutes — and three hundred lines earlier its own log
had said `compiled B01B  STILL  37.5s`. **That is the duration the beat
asked for, printed before the file was measured**; the clip on disk was
27.600 s. The compiler caught the total, which is the important half, but
it caught it at the end of a forty-minute render and it named the total
rather than the beat. This script names the beat and runs in a second. It
is the same shape as `tools/check_reel_tracked.py`: the build already knew
the right answer and nothing was comparing it with what landed.
