# TEST-REPORT.md

> **Assignment 9's results are at the bottom of this file**, under
> *Assignment 9 — the guard's behaviour tree*. Everything above it is
> A5, A6 and A7 as they were recorded, unedited.

# TEST-REPORT.md — Assignment 5

**Source revision:** `e8aee89`+ · **Godot** 4.7.2.stable.official `ed1daf0bf` ·
**Renderer** Forward+ *(confirmed on hardware 2026-10-24)* · **OS** Windows 11

Every row below is either a recorded result or an explicit **not yet**. Nothing
is marked done that has not been run.

---

## Baseline

Assignment 5 asks for "every earlier test, before and after, with pinned frame
rate and counts". **This repository had no earlier suite.** It was created on
2026-10-17 for the course's one permitted change of game and held no game until
today. The baseline is therefore the suite as it stands at the start of the
shader work, run from a **fresh clone** of `732b5aa` with one `--import`:

| Test | fps | Exit | Result | `SHADER ERROR` lines |
|---|---|---|---|---|
| `test_input_map.gd` | 60 | 0 | 5 checks, 0 failures | 0 |
| `check_assets_3d.gd` | 60 | 0 | ALL CHECKS PASSED (12 measurements) | 0 |
| `test_trap_warning.gd` | 30 | 0 | 22 checks, 0 failures | 0 |
| `test_trap_warning.gd` | 60 | 0 | 22 checks, 0 failures | 0 |
| `test_trap_warning.gd` | 144 | 0 | 22 checks, 0 failures | 0 |

Added after the baseline, with the driver (`480aa8b`):

| Test | fps | Exit | Result | `SHADER ERROR` lines |
|---|---|---|---|---|
| `test_trap_shader_driver.gd` | 30 | 0 | 24 checks, 0 failures | 0 |
| `test_trap_shader_driver.gd` | 60 | 0 | 24 checks, 0 failures | 0 |
| `test_trap_shader_driver.gd` | 144 | 0 | 24 checks, 0 failures | 0 |

Import errors from a clean clone: **0**.

`check_assets_3d.gd` is Assignment 3's own geometry check, copied with the 3D
scene; it passes here unchanged, which is the evidence that the copy arrived
intact.

## R2 — frame-rate independence

Specified: **0.40 s** (revision 5.0.3), tolerance **one frame period**.

| fps | Modal delta (of 40 frames) | Window | Tolerance | |
|---|---|---|---|---|
| 30 | 0.033333 — 39/40 | **0.433 s** | ±0.0333 | pass |
| 60 | 0.016667 — 40/40 | **0.417 s** | ±0.0167 | pass |
| 144 | 0.006944 — 35/40 | **0.403 s** | ±0.0069 | pass |

The overshoot is bounded by one frame because the ramp is checked once per
`_process`, so the window ends on the first frame at or past `WARN_SECONDS`.
It shrinks as the frame rate rises, which is what it should do.

**The frames at 144 fps are not uniform.** 1/144 s is 6944.44 µs and Godot
works in whole microseconds, so the delta alternates between 0.006944 (144 fps)
and 0.006667 (150 fps) with the occasional 0.008. 30, 60 and 240 divide evenly
and are uniform. The test takes the modal delta over 40 frames for this reason.

**The frame period itself was wrong until 2026-10-24.** The test read
`Engine.max_fps`, which `--fixed-fps` does not set, so every run judged itself
against a 60 fps tolerance — 2× too strict at 30, 2.4× too loose at 144. The
durations recorded in earlier revisions were real; the verdict "within one
frame" was not reliably earned. `scripts/run-test.sh` now exports `TEST_FPS`
and the test cross-checks it against the engine's modal delta within 1 %.

Under `Engine.time_scale = 0.5` the window is unchanged in game time, as R4
says.

## F6 — the trap can actually hit someone

Added 2026-10-24 after the author noticed the trap was firing once the player
had already walked past.

| | |
|---|---|
| Player offset when the trap warns | **−33.6 px** (short of the trap) |
| Player offset when the spikes arrive | **+6.4 px** (hurt box is ±13) |
| Health | **5 → 4** |

Identical at 30, 60 and 144 fps.

## Geometry — the derivation is asserted, not maintained

| | |
|---|---|
| `DetectArea` half-width | 33 px; `SPEED × WARN_SECONDS − 5` = 33.4 px |
| Detection zones | 175–241, 287–353, 399–465 — no overlap |

Changing `WARN_SECONDS` without changing the shape now fails the suite.
**22 checks, 0 failures** at each rate.

## The driver, and the shader's declared interface

`test_trap_shader_driver.gd`, added 2026-10-24 with the driver. **24 checks,
0 failures** at 30, 60 and 144 fps.

The shader itself is hand-written (commit `f28d2de`, author's own). Everything
below is what a headless engine will say about it.

| Asked of the engine | Answer |
|---|---|
| `shader_type` | `canvas_item` (`get_mode()` = 1) |
| `warn_amount` | `TYPE_FLOAT`, `PROPERTY_HINT_RANGE`, hint string `0.0,1.0,0.001` |
| `warn_color` | `TYPE_COLOR`, `PROPERTY_HINT_COLOR_NO_ALPHA` |
| Sampler uniforms | 0, as §2 specifies |

**`source_color` is visible to a headless run**, which was not assumed. A
`vec3` carrying it is reported as `TYPE_COLOR` with `COLOR_NO_ALPHA`; a plain
`vec3` comes back as `TYPE_VECTOR3`. Both hints are therefore asserted from
the engine rather than only from the source text. Defaults still are not
reported, so those two checks read the `.gdshader` file and say so.

| In motion, at each frame rate | |
|---|---|
| Uniform reached 1.0 in | **0.417 s** at 60 fps (want 0.400 ± one frame) |
| State/uniform pairs compared | **408** over 136 frames |
| Worst gap between state and uniform, any frame | **0.000000000** |
| Traps 2 and 3 peak uniform while trap 1 warned | **0.000000** |
| `warn_color` after a full cycle | unchanged — the driver animates one uniform |

**F1 is a real trap that was avoided, not a hypothetical.** A sub-resource
inside a `PackedScene` is shared by every instance of that scene, so without
`duplicate()` in `_ready()` the three traps held one `ShaderMaterial`. The
test asserts three distinct instance ids.

**F5 cannot be caught by a round trip.** `set_shader_parameter` on an
undeclared name writes nowhere and reports nothing, and reading it back
returns the stored value, so set-then-get passes on a broken contract. The
driver asks `get_shader_uniform_list()` at startup and the test asserts the
answer.

## The two shader mutations

Assignment 5 Step 2: break the shader twice, confirm the test exits 1, restore
it. The author made both edits; no agent touched `godot/shaders/`. Logs are in
`evidence/a5-mutations/`, and after the restore
`git diff HEAD -- godot/shaders/` printed nothing — the file is byte-for-byte
`f28d2de` again.

| | **1. semicolon deleted** | **2. uniform renamed** |
|---|---|---|
| Edit | `shader_type canvas_item` loses its `;` | `warn_amount` → `warn_level`, both occurrences, so it still compiles |
| `SHADER ERROR` lines | **2** | **0** |
| `test_trap_shader_driver.gd` | 17 checks, **4 failures**, exit **1** | 17 checks, **2 failures**, exit **1** |
| `test_trap_warning.gd` | 22 checks, 0 failures, exit **1** | 22 checks, 0 failures, exit **0** |

```
SHADER ERROR: Expected a ';' after 'shader_type canvas_item'.
```

**Mutation 1 is caught twice over.** A shader that fails to parse returns an
empty uniform list, so `declares warn_amount`, `declares warn_color` and F5 all
fail. But note the second row: **the state suite passed all 22 of its own
checks with a completely broken shader.** It exited 1 only because
`scripts/run-test.sh` greps for `SHADER ERROR` — Godot prints that line and
still exits 0. Without the wrapper this mutation goes by in silence.

**Mutation 2 is the one that matters, because nothing reports it.** The shader
compiles. There is no error line, the wrapper has nothing to grep, and the
state suite exits **0**. The driver writes `warn_amount` into a material whose
shader declares no such uniform; `set_shader_parameter` accepts it and says
nothing. Two assertions catch it:

```
FAIL      declares warn_amount
FAIL  F5  every driver found its uniform declared
```

**And this is why a set-then-get round trip is worth nothing here.** Under
mutation 2, with the trap unable to turn red at all, these still passed:

```
PASS  R2  the uniform took 0.417 s to reach 1.0 (want 0.400 +- 0.0167)
PASS      the uniform never differed from the state in any frame   [worst gap 0.000000000]
PASS      the uniform is back at 0.0 once the trap re-arms
```

`get_shader_parameter` returns what the material stored. It never asks the
shader whether anything reads it. Assignment 5 lists this exact failure under
"What the agent is likely to get wrong"; mutation 2 reproduces it deliberately,
in its quieter form.

**After the restore:** `test_trap_shader_driver.gd` 24 checks / 0 failures and
`test_trap_warning.gd` 22 / 0, both at 30, 60 and 144 fps, all exit 0.

## Controlled values — measured, and what they settle

**Author's run, 2026-10-24 19:56:26**, real windowed run, Forward+ on an
NVIDIA GeForce RTX 5080 Laptop GPU, window 1280 × 720, logical 640 × 360.
Captured in-engine with `godot/tools/capture_rig.gd` (F5), not with a
screenshot tool. Files and the raw report: `captures/a5/`.

| `warn_amount` | Pixel | Measured | H1 predicted | Δ | H2 predicted |
|---|---|---|---|---|---|
| 0.0 | A | `42, 42, 51` | `42, 42, 51` | **0, 0, 0** | — |
| 0.0 | B | `138, 144, 161` | `138, 144, 161` | **0, 0, 0** | — |
| 0.5 | A | `128, 51, 49` | `128, 51, 49` | **0, 0, 0** | `107, 27, 29` |
| 0.5 | B | `176, 102, 104` | `176, 102, 104` | **0, 0, 0** | — |
| 1.0 | A | `214, 60, 47` | `214, 60, 47` | **0, 0, 0** | `171, 12, 7` |
| 1.0 | B | `214, 60, 47` | `214, 60, 47` | **0, 0, 0** | — |
| 2.0 | A | `255, 78, 43` | `255, 78, 43` | **0, 0, 0** | — |
| 2.0 | B | `255, 0, 0` | `255, 0, 0` | **0, 0, 0** | — |

**Worst channel difference across all eight: 0.** Nothing to explain, which
is only worth saying because the predictions were committed first — §6 on
2026-10-23, the 2.0 row as revision 5.0.4 earlier on 2026-10-24, both before
the rig existed.

Two open questions close here.

**§6 — does `source_color` change the value the shader receives?** No, not in
a 2D `canvas_item` shader with HDR 2D off. **H1 holds; H2 is refuted by 20 to
43 counts per channel**, far outside any rounding. `COLOR` carries the
texture's stored values, the uniform arrives as written, and the mix happens
in one space. Note that this is a statement about the *value*, not about the
hint being inert: the engine still reports the uniform as `TYPE_COLOR` with
`PROPERTY_HINT_COLOR_NO_ALPHA` rather than `TYPE_VECTOR3`.

**§10 — does `hint_range` clamp a value set from code?** No. `2.0` passed
through `set_shader_parameter` untouched and `mix()` extrapolated past
`warn_color` instead of stopping at it. Pixel B is the decisive one: two of
its three channels go negative before the write to `COLOR.rgb` clamps them,
so a real extrapolation produces pure `255, 0, 0` — which is what was
measured. A clamp at 1.0 would have produced `214, 60, 47`.

## In play, and the OS-screenshot comparison

**The author played the slice on 2026-10-24** — walked into all three traps
with A/D and jump, repeatedly, and judged the warning:

> **0.40 s is enough time to react.**

So revision 5.0.3's duration stands, and §11's open question ("whether 0.40 s
is actually enough warning … cannot be made before the slice is playable")
closes. It was unanswerable until today, because the red did not exist.

`captures/a5/os-screenshot_in-play.png` is an OS screenshot of one live frame
during that session, taken by hand with Snipping Tool. It was not posed: it
caught trap 1 mid-strike with the player already past it.

### R6, proved again without any instrument

Three traps in one real frame, sampled out of that screenshot:

| Trap | Measured | |
|---|---|---|
| 1 | `214, 60, 47` — all 28 sampled pixels, one value | `warn_amount` = 1.0 |
| 2 | `138, 144, 161` and `42, 42, 51` | `warn_amount` = 0.0 |
| 3 | `138, 144, 161` and `42, 42, 51` | `warn_amount` = 0.0 |

Traps 2 and 3 are reading §6's `warn_amount = 0.0` row exactly. This is F1
failing to happen in ordinary play, with no capture rig, no headless run and
no synthesized input — the strongest form of that evidence in this report.

### Engine capture against OS screenshot

| | Pixel colour |
|---|---|
| In-engine capture at `warn_amount` = 1.0 | `214, 60, 47` |
| OS screenshot, live frame | **`214, 60, 47`** — 728 pixels, a single value |

**They agree exactly, which was not expected** — the assignment warns that an
OS screenshot goes through the display colour profile and desktop scaling.
Here it did not: 100 % scaling, an sRGB profile with no transform, no HDR, and
nearest filtering at an integer 2× means the tool copied framebuffer values
through unchanged. There is no anti-aliasing in the sample either; 728 pixels
share one value.

**Which is trusted: the engine capture.** Not because the screenshot was
wrong this time, but because its being right depended on four conditions that
are properties of this desktop rather than of the game. Change the scaling,
enable HDR, attach a wide-gamut display or switch capture tools and the same
pixel moves, with nothing announcing it. `get_viewport().get_texture()` reads
the rendered frame before any of that applies. One agreeing sample is not
evidence that a method is sound; it is evidence that it was sound once.

## Part 3 - the textured shader, the materials, the hint experiment

`test_materials.gd`: **48 checks, 0 failures**, run from a **fresh cache** -
`godot/.godot` deleted, reimported, **0 import errors**. `.import` files are
parsed with `ConfigFile`, and an *absent* key fails as well as a wrong one,
because absent means the importer used its own default and the file never
said so.

The full audit - every material's uniform values, every sampler's hints, six
findings - is `godot/MATERIALS.md`.

### The hint experiment, measured

Real windowed run, Forward+ on an RTX 5080, 2026-10-25. Scene:
`godot/scenes/hint_experiment.tscn`; capture and report in `captures/a5/`.

| Stored in the file | With `source_color` | Predicted | Without | Predicted |
|---|---|---|---|---|
| 64 | **64** | 64 | **137** | 137 |
| 128 | **128** | 128 | **188** | 188 |
| 192 | **192** | 192 | **225** | 225 |

**All six exact.** §7's reasoning holds: the decoding sampler and the display
encode are inverses, so the number that comes out is the number that went in;
the other sampler never decodes, the display encodes anyway, and every band
is one sRGB encode too bright.

`capture_hint.gd` asserts the pipeline rather than reading the `.tscn` for it
- Linear tonemap, exposure 1.0, glow / fog / volumetric fog / adjustments /
SSAO / SSR / SDFGI off, no light, `render_mode unshaded`. Every one of those
is a default value, so none is written to the scene file and reading it would
prove nothing.

### The third mutation, done twice

§7 and §8 each have a colour sampler, so both were mutated.

| | **3a** `bands_srgb` | **3b** `stone_albedo` |
|---|---|---|
| Edit | `source_color` deleted from the hint shader's colour sampler | deleted from the textured shader's |
| `SHADER ERROR` | **0** | **0** |
| `get_shader_uniform_list()` | **unchanged** | **unchanged** |
| `test_materials.gd` | 48 checks, **1 failure**, exit **1** | 48 checks, **1 failure**, exit **1** |
| The failing check | `bands_srgb declares source_color` | `F4  the COLOUR sampler declares source_color` |

**3a also broke the measurement, visibly.** With the hint deleted the capture
read **137, 188, 225 on both quads**: the two sides of the experiment became
identical and its entire result disappeared. That capture is
`evidence/a5-mutations/mutation3a-hint-sampler_capture.png`.

Both restored afterwards; `git diff HEAD -- godot/shaders/` prints nothing.

### Why three different checks, not one

| Mutation | `SHADER ERROR` | Caught by |
|---|---|---|
| 1 - semicolon deleted | 2 lines | the wrapper's grep, **and** an empty uniform list |
| 2 - uniform renamed | none | **only** the uniform-list assertion |
| 3 - `source_color` deleted from a sampler | none | **only** the shader source text |

No one of those three catches the other two. Mutation 3 is invisible to the
uniform list because **the engine does not report `source_color` on a sampler
at all** - `stone_albedo` and `wetness_mask` both come back as type 24, hint
17, `"Texture2D"`, identical. On a `vec3` the same keyword *is* visible,
which is what makes the sampler case easy to assume away. `test_materials.gd`
asserts that blindness directly, so a later rewrite that replaces the
source-text check with a uniform-list one fails loudly.

### Import settings

**The editor rewrote none of them.** It has now been opened on this project
several times, including sessions that drew the 3D scene. The only `.import`
change in the whole assignment is the `use_external` block this work added to
`slime.glb.import` by hand.

That is not luck: every texture carries `detect_3d/compress_to=0`, set when
the textures were written, which is the setting that otherwise makes the
editor rewrite `compress/mode` the first time a texture is drawn in 3D. There
is no editor-written diff to explain.

### The interface sweep

`capture_materials.gd`, real windowed run 2026-10-25, under §8's lighting:
one `DirectionalLight3D` at energy 1.0, ambient 0.25, SSAO off. Each of the
four uniforms set to minimum, shipped value and maximum **on
`stone_flooded.tres` only**, one PNG per step in `captures/a5/materials/`.
The number is the mean colour of that slime's middle region.

| Uniform | min | shipped | max |
|---|---|---|---|
| `tint` | `43, 46, 42` at black | `53, 62, 58` at `(0.85, 1, 0.9)` | `57, 62, 61` at white |
| `roughness_dry` | **`32, 43, 39`** at 0.00 | `53, 62, 58` at 0.85 | `52, 60, 56` at 1.00 |
| `water_darkening` | `56, 65, 61` at 0.00 | `53, 62, 58` at 0.55 | `51, 59, 55` at 1.00 |
| `water_roughness` | `53, 61, 57` at 0.00 | `53, 62, 58` at 0.08 | **`41, 50, 46`** at 1.00 |

**The dry slime read `50, 56, 55` in all twelve rows, unchanged to the
count.** One material was being driven and only its object moved — twelve
independent demonstrations of it, not one.

**The setting that changes the look most is `roughness_dry = 0.0`**, and it
changes it in the direction that surprises: the stone gets *darker*, not
shinier. At roughness 0 the surface is a mirror, and what it has to reflect
is a near-black background, so the diffuse response it had is replaced by a
reflection of nothing. `water_roughness = 1.0` darkens for the mirror-image
reason: the sharp highlight that made wet stone read as wet is gone.

**What this measure cannot show.** It is a mean over a region, so it
flattens local contrast — `water_darkening` at 1.00 moves the mean by only 5
counts even though the mortar channels darken a great deal, because the
channels are a small fraction of the visible area. Whether any of these
*breaks* the look rather than merely changing it is a judgement from the
PNGs, and it is the author's.

### One shader, two materials

| | |
|---|---|
| Edit | `stone_flooded.water_darkening` 0.55 → 0.00, at run time, nothing else touched |
| Flooded slime | `53, 62, 58` → `56, 65, 61` — **moved 3** |
| Dry slime | `50, 56, 55` → `50, 56, 55` — **moved 0** |

One material changed; only its object moved. Both materials still reference
the same `Shader` resource, which `test_materials.gd` asserts by object
identity, not by path string.

Then the other half. The author added one line to `dungeon_surface.gdshader`
— `ALBEDO *= 0.5;` at the end of `fragment()` — and nothing else:

| | Before | After | Moved |
|---|---|---|---|
| Dry slime | `50, 56, 55` | `42, 47, 45` | **8** |
| Flooded slime | `53, 62, 58` | `49, 55, 51` | **7** |

**Both moved.** One value in one material moves one object; one line in the
shader moves both. The material holds the parameters, the shader holds the
code, and the two materials hold the same `Shader` object between them.
Capture: `evidence/a5-mutations/shader-edit_both-objects-darken.png`. The
line was removed afterwards and the shader is byte-for-byte its commit.

**That run also found a bug in the measuring tool, not in the thing
measured.** With the scene darkened, the material-edit step moved the mean
3 → 2 and `capture_materials.gd` reported `UNEXPECTED`, because its check
was written as "flooded must move more than 2 counts". Halving the
brightness halved the dynamic range and so tightened a threshold that had
nothing to do with what was being tested. It is now relative — the flooded
slime must move while the dry one does not — which is the comparison the
check was always about. A threshold in absolute counts gets stricter every
time a scene gets darker, and says nothing when it does.

## The film, and the take behind it

`youtube/claude-liam-walker-the-lost-gamedev/`. The evidence ledger passes
the course checker:

```
status PASS · 44 source files · 14 exclusions · 7 components
              5 exact excerpts · 5 code_result_pairs · code-then-result-v1
```

### The take — the warning as real motion

`godot/tests/capture_shader.gd` walks the player east through all three traps
with a held key through the real input map, pausing between them. Nothing is
teleported, no state is written, and nothing is slowed or retimed — the
pauses are the key being released.

| | |
|---|---|
| Rendered | 3840 × 2160, 60 fps, **710 frames**, 11.83 s |
| Traps that fired | **all three** |
| Health | 5 → 2 |
| **Frames with more than one trap lit** | **0 of 709 sampled** |
| Warning onsets | t 1.82 at x 174.4 · t 4.90 at x 286.4 · t 7.98 at x 398.4 |

**That first onset is the geometry, observed.** `DetectArea`'s zone begins at
175 and the warning starts at 174.4 — the derivation in revision 5.0.3 was
computed before the trap existed and is now watched happening.

**R6 in motion.** The headless suite asserts the rule once per scenario;
this take checks every frame of a real run and the red never appears on two
traps at once. `captures/a5/warning-ramp-contact-sheet.png` holds five frames
of one window — armed, 0.23, 0.49, 1.00, firing — with traps 2 and 3 grey in
every one.

### Two mistakes the film work found, both in the measuring, not the measured

**A beat with twenty seconds of narration over one second of footage.** The
first take ran 6.03 s and the result beats were written as essays. A result
beat's job is "watch this". The take now pauses between traps and the two
footage beats were cut to one or two sentences each, so the picture outlasts
the voice: B03 4.54 s of narration against a 4.55 s window, B05 10.73 s
against 10.80 s.

**Props the component does not have.** The scene listing advertises
`treeLabel`, `inspectorLabel`, `notes` and `cues`; the component's actual
schema also has `image` and `tree` but no `lines`, and in `asset` mode it
lays out `{code}{image}` — so the measured tables would have rendered
nowhere. The fix is the previous film's: `code` stays empty on result beats,
because the checker rejects displayed code with no excerpt record, and the
numbers are composed into the picture instead, read verbatim from the
recorded reports and hashed.

The first composite then overflowed its own footer. `compose_lost_evidence.py`
now computes whether the rows fit, shrinks the type, and raises rather than
drawing over the bottom of the card.

### What the film cannot establish

Everything it says about colour came from a windowed capture on this
hardware. The checker verifies hashes, inventory, source lines, excerpt
adjacency and hash-bound media. It does not verify that any explanation is
true, and `FACTCHECK.md` separates the six claims that are reasoning from
the ones that are measurement.

## The evidence table

| Check | Status |
|---|---|
| Baseline | **done** — above |
| Shaders parse | **done** — all three parse, with uniform-list assertions for each and no `SHADER ERROR` line in any passing run. |
| All shader mutations exit 1 | **done** — four: semicolon, rename, and `source_color` deleted from each of the two colour samplers. |
| Driver sampled at 30/60/144 through a real event, incl. retrigger | **partial** — the uniform now is, at all three rates, through a walk-in trigger: 408 pairs, worst gap 0.000000000. **Retrigger is checked on the state only** (`test_trap_warning.gd` R3); no scenario yet samples the uniform across a restart. |
| Controlled values (HUMAN) | **done** — all eight exact, and the OS-screenshot comparison is recorded above with which one is trusted and why. |
| In play (HUMAN) | **done** — played 2026-10-24; 0.40 s judged enough to react; R6 holds in a live frame. |
| Hint experiment (HUMAN) | **done** — all six bands exact, above; capture in `captures/a5/`. |
| Interface sweep (HUMAN) | **measured** — all four uniforms at min/default/max, above, with a PNG each. The judgement of what breaks the look is the author's and is still outstanding. |
| One shader, two materials (HUMAN) | **done** — one material value moved only its own object (3 against 0); one shader line moved both (8 and 7). Both measured above. |
| Material wiring after fresh import; `source_color` mutation exits 1 | **done** — 48 checks from an empty cache, and both colour-sampler mutations exit 1. |
| Texture data — curl ratio | **not applicable as planned** — the brief's material plan uses code-written colour and data textures and no normal map. If that changes, the calibration pair comes with it. |
| Import settings | **done** — the editor rewrote **none**; `detect_3d/compress_to=0` is why. Explained above. |

## Renderer, confirmed

A real windowed run, 2026-10-24. Not a headless run: headless reports
`forward_plus` and `vulkan` while leaving the adapter name empty and the window
0 × 0, because it initialises no device. The adapter name is the evidence.

```
Vulkan 1.4.357 - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce RTX 5080 Laptop GPU
--- renderer check ---
  project.godot asks for : forward_plus
  actually running       : forward_plus
  driver                 : vulkan
  adapter                : NVIDIA GeForce RTX 5080 Laptop GPU
  adapter vendor         : NVIDIA
  window size            : (1280, 720)
----------------------
```

Exit code 0, no errors. §6 and §7 of `CHANGE-BRIEF.md` therefore keep the
Forward+/Mobile assumption their predictions are written under.

## Known limitations

1. ~~Forward+ has never run on real hardware here.~~ **Resolved 2026-10-24** —
   see "Renderer, confirmed" below.
2. **The restart exploit.** R3 restarts the warning on every entry, so a player
   who backs out of the detection zone and re-enters repeatedly is never hit. This is the
   accepted price of "every trigger gets its own warning" and is recorded in
   `CHANGE-BRIEF.md` revision 5.0.1 rather than discovered later. A cooldown on
   re-entry would fix it and is not in scope here.
3. **The player has move and jump only, and the slice has no audio.** No
   combat, no magic, no dodge roll; the sprites are code-drawn blocks. The
   art and audio from `walker-ninja` — eight character poses, four sound
   effects, a music loop, all with provenance already recorded there — are
   **not** carried across in this revision. Deliberate, and dated 2026-10-24
   in `FRICTIONAL.md`: the player, the HUD and the audio are outside this
   change's boundaries, and the port happens after `a5` is tagged, as the
   first work of Assignment 6. The trap's sprite stays code-drawn
   permanently, because §6's predictions were computed before it was drawn.
4. **The human checks are all done.** All five HUMAN rows are measured or
   judged and recorded above. The last one was not a measurement: whether
   any setting in the interface sweep *breaks* the look rather than merely
   changing it, over the twelve sweep captures in `captures/a5/materials/`.

   **Author's verdict, 2026-10-28.** **`tint` at 0 breaks the look; the other three only change it.** Tint at zero is not a darker stone, it is no stone -- the albedo is multiplied to black and the texture goes with it, and the flooded slime reads as a silhouette. `roughness_dry` at 0 is the next most extreme (flooded mean 32, 43, 39, the lowest of the twelve) and it still reads as stone, just a very wet one. `water_darkening` and `water_roughness` move the surface across their whole range without ever leaving it.

   Nothing headless could have produced that line. A passing suite
   establishes that the state behaves; it establishes nothing about what
   the screen shows, which is why this row was carried as open for four
   days rather than filled in from the means.

---

# Assignment 6

Source revision: this commit. Godot **4.7.2.stable.official** `ed1daf0bf`,
**Forward+**, Vulkan 1.4.357, NVIDIA GeForce RTX 5080 Laptop GPU, Windows 11.

## A5's evidence check fails on `main`, by construction

`CHANGE-BRIEF.md` §0.3, verified rather than assumed: clone the `a5` tag into
an empty directory, add **one** file under `godot/`, and the course checker
answers `Inventory coverage mismatch`. A6 adds `godot/effects/`,
`godot/previews/`, `particles_generated.gdshader` and four tests, so this is
certain.

**The `a5` tag is unaffected.** A clone of it still returns
`{"status": "PASS", … "exact_excerpts": 6, "code_result_pairs": 6}`, which was
run from GitHub on 2026-10-28 and is recorded in `SUBMISSION.md`. Only `main`
changes, and that is what a cumulative repository does. Nothing about
Assignment 5's submission was broken to do this.

## Baseline, through Assignment 6's wrapper

Every suite at its pinned mode, before any effect existed — commit `866bd5a`.

| Test | Mode | Result | `SHADER ERROR` |
|---|---|---|---|
| `test_materials.gd` | 60 | 48 checks, 0 failures | 0 |
| `test_trap_shader_driver.gd` | 30 / 60 / 144 | 24 checks, 0 failures each | 0 |
| `test_trap_warning.gd` | 30 / 60 / 144 | 22 checks, 0 failures each | 0 |
| `test_input_map.gd` | 60 | 5 checks, 0 failures | 0 |
| `check_assets_3d.gd` | 60 | ALL CHECKS PASSED | 0 |
| `test_input_map.gd` | **realtime** | 5 checks, 0 failures | 0 |

**99 checks, 0 failures**, and the new `realtime` path exercised rather than
assumed.

## Effect A — configuration

`./scripts/run-test.sh test_hit_burst_config.gd 60` → **80 checks, 0
failures**. It reads every value in `CHANGE-BRIEF.md` §1.3 back out of the
loaded resources, so it fails in both directions: scene drifting from the
brief, and brief revised without the scene.

### The two mutations

Both run against `godot/effects/hit_burst.tscn` and both restored afterwards;
`diff` against the pre-mutation copy is empty.

| # | Mutation | Config test | What it proves |
|---|---|---|---|
| 1 | `initial_velocity_min = 70.0` → **`initial_velocity = 70.0`** on `Grit` | **exit 1** — `FAIL Grit.initial_velocity_min == 70.0 [0.0]` | The Godot 3 name. §0.2 measured that this property **exists** on 4.7.2 as a `Vector2` with usage 12 and is never stored, so the scene loads silently, stores nothing, and the emitter runs at `0.0`. Nothing errors. Only a read-back of the real property can tell. |
| 2 | `lifetime = 0.6` → **`0.9`** on `Grit`, brief untouched | **exit 1** — `FAIL Grit.lifetime == 0.6 [0.9]` | Drift between the brief and the scene, in the direction the brief did not move. |

Mutation 1 is the one the assignment is pointing at, and it is worse than the
assignment describes: the chapter warns the Godot 3 names are wrong, and on
this build one of them is *accepted*. `scale_random` is the other kind — it
does not exist at all, `set()` is a no-op and `get()` returns `<null>`.

## Effect A — frame strip r0 (FIXTURE CAPTURE)

`godot/previews/hit_burst_preview.tscn`, a real stretch of this level: the
same `room_backdrop.gd` the game draws, the same floor tile, and a real
`spike_trap.tscn` standing where the backdrop breaks the lit lip.
`use_fixed_seed` is pinned on the preview's own instance only — the effect
scene does not pin it, and the configuration test asserts that.

```bash
godot --path godot res://previews/hit_burst_preview.tscn \
    --write-movie "$PWD/captures/hit_burst/r0/frame.png" \
    --fixed-fps 30 --quit-after 60
```

Frames 10, 12, 15, 20, 30 and 50 are kept in `captures/hit_burst/r0/`; the
rest of the sequence is deleted. `captures/hit_burst/r0-strip.png` is the
same six laid out.

**One mechanical observation, made before anyone looked at the picture.**
Counting pixels that differ from frame 8 inside a box around the trap:

| frame | 9 | 10 | 11 | 12 | 15 | 20 | 30 | 50 |
|---|---|---|---|---|---|---|---|---|
| changed px | 48 | 114 | 130 | 148 | 182 | 278 | **0** | **0** |

So the burst fires, peaks around frame 20 and is **gone by frame 30**, which
is what §1.5 predicted. It also appears on **frame 9, not 10** — the
preview's `_process` counter runs one frame ahead of the file numbering, and
the strip is read from 10 as the brief says.

This says the effect *fires and clears on time*. It says nothing whatever
about whether it reads as grit, which is `TUNING.md`'s first entry and the
author's verdict.

## Effect A — wired into the game, and A1–A6 as state (Step 3)

`godot/effects/hit_burst_spawner.gd` is a node in `main.tscn`. It connects to
each trap's existing `fired` signal and instances one burst per event, parented
to the room. **No game script was changed**: `spike_trap.gd` already emitted
`fired` at `:98` for Assignment 5's warning driver.

```bash
./scripts/run-test.sh test_hit_burst_state.gd 60
```

**22 checks, 0 failures.** What each scenario establishes:

| Rule | Result |
|---|---|
| A1 nothing on scene load | 0 live bursts on the frame after `_ready()`, and none anywhere in the tree, with all three traps present and ARMED |
| A1 one per event | one walk left to right with synthesized key input → 3 `fired`, 3 instances |
| A2 position | worst error 0.000 px in x against the firing trap, 0.000 px in y against the floor line |
| A5 parent | all three parented to the room |
| A4 ceiling | never exceeded 3 — **observed maximum 1** |
| A3 overlap | two instances alive, the older one's clock at 0.250 s against the younger's 0.017 s |
| A6 frees itself | alive at half life, gone after **0.583 s**, and out of the tree |

### A4's green line was nearly worthless, and the test now says so

`CHANGE-BRIEF.md` revision 6.0.2. The brief's ceiling of 3 bursts is
arithmetically right and **unreachable by playing this room**: the traps are
112 px apart, the player walks at 96 px/s, so two `fired` events are 1.17 s
apart and a burst lives 0.60 s. "Assert the count never exceeds 3" therefore
passes whether the design works or not. The test now prints the **observed
maximum** next to that assertion and separately asserts it is 1, so a reader
sees what the walk actually exercised. A3's overlap is produced by emitting
`fired` directly and is **labelled SYNTHETIC in the test's own output**.

### Two defects this test found, neither of which any other check could

**1. `live_count()` threw on every call once a burst had died.** It was
written as

```gdscript
_live = _live.filter(func(b: Node2D) -> bool: return is_instance_valid(b))
```

A freed object cannot be passed to a parameter typed `Node2D`, and `filter()`
returns an untyped `Array` that will not assign back to `Array[Node2D]`. Both
errors print and Godot carries on. The configuration test never calls it, and
nothing in the game reads it, so **the only thing in the repository that could
have found this is a state test that runs past a burst's lifetime.** Replaced
with an explicit loop.

**2. The state test's own A2 and A5 checks passed having measured nothing.**
The first version stored the burst node in a list and measured its position
after the walk finished. By then all three had freed themselves, and in GDScript
a freed object reference compares equal to `null` — so the loop's
`if row["burst"] == null: continue` skipped every row and both checks reported
`worst 0.000 px` and passed. Three green lines, zero evidence, and 0.000 px is
exactly what a correct result looks like.

What caught it was a check written for a different purpose: "every event
produced an instance", which counted the same `null`s and went red. The fix
records position and parent **at the event**, as plain numbers, and the
scenario now also asserts that three bursts were actually measured rather than
none. This is the same failure shape as Assignment 5's frozen film and the
`const SFX_TRAP` parse error: a suite reporting success about work it never
did.

### What this step does not establish

Nothing about appearance. A headless run draws no particles. The look is
`captures/hit_burst/` and the verdict on it is the author's, in `TUNING.md`.

## Effect A — frame strip r1 (FIXTURE CAPTURE)

`TUNING.md`'s first tuning revision: `Flash.scale_min/scale_max` 1.6 / 2.4 →
5.0 / 7.0, approved before the change and kept after it. Recaptured from the
same preview with the same pinned seed, the same command, the same six frames.

Pixels differing between the r0 and r1 frame of the same number, whole frame,
no threshold:

| frame | 10 | 12 | 15 | 20 | 30 | 50 |
|---|---|---|---|---|---|---|
| differing px | **52** | 0 | 0 | 0 | 0 | 0 |

Claude's prediction, written before the recapture, called frames 10 and 12
different and the rest identical. **Five of six matched; frame 12 was wrong** —
the two frames are bit-identical there. Since `Flash` is additive and is the
only thing that changed, tripling its base scale would have to move at least one
pixel if it contributed any light, so `Flash` contributes nothing at frame 12 in
either revision. The full write-up, including what the strip cannot settle, is
in `TUNING.md`.

`captures/hit_burst/r0-strip.png` and `r1-strip.png` are both laid out by
`scripts/build_effect_strip.py`, written for this revision so that two strips
of the same effect are cropped and scaled identically. r0's strip was
regenerated with it from the same committed frames; the frames are untouched.

## Effect B — configuration, and a third variant of the section 0.2 trap

```bash
./scripts/run-test.sh test_dungeon_motes_config.gd 60
```

**39 checks, 0 failures.** Every value is `CHANGE-BRIEF.md` §2.3's, read back
off the loaded resource. Three checks are about the pair of effects rather than
about Effect B alone, because §2.1's claim — that `preprocess` is the feature
Effect A does not use — is a claim about two scenes: B's `preprocess` is 8.0
and equals its lifetime, all three of A's emitters are at 0.0, and none of A's
emitters uses a Box emission shape.

**The new trap variant, found while building the scene.** §0.2 recorded two
ways a property name can fail silently on 4.7.2. Effect B turned up a third:
on a **live** `ParticleProcessMaterial` whose `emission_shape` is still Point,
`get_property_list()` reports `emission_box_extents` with usage **0** — Godot
hides the shape-specific properties of every inactive shape. So the answer to
"is this property real?" depends on the value of an unrelated property.
`ClassDB.class_get_property_list()` reports usage 6 either way, and reading the
value with `get()` is immune to both. `emission_shape_offset`, which this scene
uses to place the box without moving the node, was checked the same way: usage
6, and it survives a save/load round trip into the resource file.

## Effect B — frame strip r0, and the F4 control (FIXTURE CAPTURES)

```bash
godot --path godot res://previews/dungeon_motes_preview.tscn \
    --write-movie "$PWD/captures/dungeon_motes/r0/frame.png" \
    --fixed-fps 30 --quit-after 350
```

Frames **1, 10, 11, 40, 100, 130, 340** are kept — revision 6.0.3 adds frame 1,
because B1 is a claim about the first drawn frame and frame 10 is not it. The
preview uses the real player and ends the condition by dealing it its whole
health through `take_damage()`, so the `died` signal on the other end is the
real one.

**Why three captures and not one.** A full field and a field that filled
quickly look the same in a single strip, so F4 cannot be shown by one. Taken:
the shipped effect; the same scene with `preprocess` mutated to **0.0** and
reverted straight afterwards; and a third with the field switched off, which
gives an absolute zero to count against. `room_backdrop.gd:28` records that
nothing in this backdrop moves, so the only thing that can differ between two
runs of the same frame is the field.

Mote pixels, against the field-off baseline, player column excluded:

| frame | shipped, `preprocess = 8.0` | mutated, `preprocess = 0.0` |
|---|---|---|
| 1 | **578** | **12** |
| 10 | 558 | 44 |
| 40 | 567 | 108 |

**B1 holds and F4 is demonstrated.** Full density on frame one, flat
afterwards; the mutated scene starts at 2 % and climbs at the rate one lifetime
over eight seconds predicts — 19 % of the way at frame 40, against 17 %
expected. The configuration test and the state test are both green for the
mutated scene too. Nothing but a drawn frame catches it.

**B2's tail, measured.** Mote pixels after the death at frame 100: 412, 400,
409, 315, 288, 191, 144, 76, 49, 16, **0** at frames 100, 110, 130, 160, 190,
220, 250, 280, 310, 330, 340. Empty at exactly 8.0 s, no cut. §2.5 predicted
frame 130 would be thinner; it is not yet — revision 6.0.3 corrects that row
and explains why from §2.2's own alpha ramp.

**One defect the strip found, and no test could.** 14 % of the visible motes on
frame 1, and **22 % by frame 40**, are six or more logical pixels *inside* the
floor slab; the lowest reaches y = 266, sixty-six pixels under the floor line.
The emission box runs down to y = 200, which is the floor line, and a mote
falls up to 112 px in its 8 s life. `visibility_rect` culls the node, it does
not clip particles. Recorded in `TUNING.md` with two candidate one-setting
fixes; the verdict and the choice are the author's.

## Effect B — wired into the game, and B2–B5 as state

```bash
./scripts/run-test.sh test_dungeon_motes_state.gd 60
```

**19 checks, 0 failures**, plus six printed `NOTE` lines that are deliberately
not checks.

| Rule | Result |
|---|---|
| B2 stop | `emitting` false on `died`, node not freed, not hidden, still false half a second later |
| B3 paused | `can_process()` true, false while the tree is paused, true again after — which is what `process_mode = INHERIT` produces |
| B4 hidden | `emitting` stayed true across hide and show; `preprocess` still equals `lifetime`, so nothing called `restart()` |
| B5 no writes | a second of ambience changed no player health, no player position and no trap state or `warn_amount`; the effect is connected to `died` and writes one property |

**What the NOTE lines say, and why they are not checks.** B1 is not checked at
all — a headless run draws no field — and the note points at the two strips
instead. B2's "existing motes finish their lives" is a drawn frame; the state
test can only show that the node was not freed, hidden or restarted, and the
note carries the strip's 412 → 0 measurement. B4's "it keeps simulating while
hidden" has no exposed particle clock to read, so it stays a human check.

Counting those as passes would have put six more green lines under claims
nothing in the run had tested. That is the same failure this assignment has now
produced three times in different shapes, and the cheapest defence against it
is a printed line that says *not checked here*.

## Effect C — the step dust, and four defects the tests found in themselves

`CHANGE-BRIEF.md` revision 6.0.4. A third effect, added on the author's verdict
on Effect B: *dust falling from the sky, but none at the floor*. Ambience does
not react to the player, so this is an event effect and a separate scene rather
than a revision of Effect B.

**The event does not exist, so it is derived.** `player.gd` has no footstep
signal and §3 keeps it out of scope. `step_dust_driver.gd` accumulates measured
position delta while the player is on the floor and spawns one puff per 24 px —
a distance, not a timer and not a per-frame chance. `amount_ratio` scales a
landing's puff to 1.0 against a stride's 0.6; it is the feature §0.1 probed and
the first two effects did not need.

```bash
./scripts/run-test.sh test_step_dust_config.gd 60
./scripts/run-test.sh test_step_dust_state.gd 30
./scripts/run-test.sh test_step_dust_state.gd 60
./scripts/run-test.sh test_step_dust_state.gd 144
```

**63 checks, 0 failures** for the configuration. **26 checks, 0 failures at
each of 30, 60 and 144 fps** for the state.

| Rule | Result |
|---|---|
| C1 cadence | 8 puffs for 192.0 px at 30 fps, 8 for 193.6 px at 60 and 144 |
| C1 never otherwise | nothing standing still, nothing airborne, nothing once dead |
| C2a spacing | consecutive puffs **0.0000 px** from one stride apart, at all three rates |
| C2b position | within two physics steps of the player; **0.000 px** at the collision box's underside |
| C4 landing | exactly one puff per jump, at `amount_ratio` 1.0 |
| C5 | parented to the room; all gone within one lifetime of the key release |
| C6 | a puff's world position does not change while the player walks on |
| C7 | the same walk with the driver deleted ends at the same x and the same health |

### Four defects, and all four were in the tests

This is the part worth reading. The effect itself needed one real change; the
tests needed four.

**1. A check that could not fail.** C7 was written as
`_trap_states(main) == trap_states or true`. The `or true` makes it pass
whatever happens. It was put there because comparing trap states across half a
second is meaningless — they run their own machine — and then left in rather
than replaced. It is now a **differential**: the same walk run with the driver
present, with it deleted, and with it present again. Trajectory and health are
identical to the last float across all three.

**2. A second check that could not fail.** "The player left the floor" was
written as `_seen.size() >= 0`, which is true of every array that has ever
existed. A jump that never happened would have produced zero puffs and the
landing check would have failed for the wrong reason. It now records
`is_on_floor()` across the jump.

**3. A comparison that was not controlled.** The C7 differential first ran with
a room of its own already open, so three `Main`s were in the tree at once and
the key presses reached all of them. The traps came out in different states
between runs that were supposed to be identical, and the difference looked like
the driver writing game state. **A third run, with the driver present again,
is what showed it was not**: the two control runs disagreed with each other, so
the comparator was invalid. The scenario now loads nothing of its own and each
walk is alone in the tree. Where the controls still disagree the test prints
what it saw and makes no claim.

**4. Two windows that were not the same window.** The cadence check counted
puffs over one window and divided the distance measured over a longer one. At
60 and 144 fps the two happened to agree; at 30 fps it reported 7 puffs for 8
strides. The sampler now runs through the wind-down, which is the window the
distance is measured over.

### The one real defect, and the measurement that found it

At 30 fps the puff was **3.2 px** from the player instead of the brief's 2.
Not a tolerance problem: the spawn was at the player's *current* position when
the stride had finished part way through the frame, so the spacing between
puffs depended on the frame rate — which is what C3 exists to forbid, in the
dimension C3 did not mention. The driver now steps the spawn back by the
overshoot, and the measured spacing is **0.0000 px** from one stride at every
rate. Revision 6.0.5.

That revision also records the clock mistake behind it: the first corrected
bound was written in **rendered frames** and failed at 144 fps, because the
player moves in `_physics_process` at 60 Hz whatever the render rate is. Two
render frames at 144 fps is 1.33 px, tighter than anything that can happen.
Same mistake as revision 5.0.3, new place, caught the same way — by running at
three rates instead of one.

### Effect C — frame strip r0 (FIXTURE CAPTURE)

```bash
godot --path godot res://previews/step_dust_preview.tscn \
    --write-movie "$PWD/captures/step_dust/r0/frame.png" \
    --fixed-fps 30 --quit-after 110
```

The preview runs right, turns, runs left and stops, with real key events, and
is bounded so the player never enters a trap's detection zone — a trap firing
mid-strip would put Effect A in the frame. Frames **20, 26, 32, 50, 70, 95**.
A control with `stride_px` set to 9999 gives a dust-free run of the same
movement, so the dust can be counted rather than estimated.

| frame | dust px | below the floor line | brightest delta |
|---|---|---|---|
| 20 | 82 | 14 (17 %) | 111 |
| 26 | 130 | 21 (16 %) | 145 |
| 32 | 74 | 8 (11 %) | 108 |
| 50 | 98 | 12 (12 %) | 111 |
| 70 | 87 | 25 (29 %) | 145 |
| 95 | **0** | 0 | 0 |

**G3 is answered and the answer is yes.** §C.2 refused to assume that
`scale.x = -1` mirrors the emission direction of a `local_coords = false`
emitter, and no test here can see it. Frame 32, running right, throws the dust
to the left of the character; frame 70, running left, throws it to the right.

**Two things the strip shows that no test does**, both in `TUNING.md` awaiting
the author's verdict: the puff is far quieter than "kicked up" implies — a 2–3
pixel smudge against Effect A's burst at four times the brightness — and
11–29 % of the dust ends up under the floor, because C2's spawn point is the
floor line itself and `Kick` carries `gravity` 900.

## Step 7 — the headless price, and the instrument's own resolution

```bash
./scripts/run-test.sh cost_effects.gd 60 300
```

`CHANGE-BRIEF.md` §5 and revision 6.0.4 §C.6 predict that all three effects
read **≈ 0 ms over the control** here, and predict it *by construction*: a
`GPUParticles2D`'s process step is a shader on the graphics card, a headless
run uses a dummy renderer, and a measurement that never reaches the card has
nothing of the card to measure. §5 also says that a clear difference would
mean the script is wrong or the prediction is.

| condition | median µs | mean µs | p90 µs | peak emitters | instances created |
|---|---|---|---|---|---|
| empty scene (control) | 3.0 | 2.6 | 3.0 | 0 | 0 |
| room, effects REMOVED (run 1) | 129.5 | 146.8 | 204.0 | 0 | 0 |
| room, all three live (run 1) | 135.0 | 156.7 | 209.0 | **8** | **25** |
| room, effects REMOVED (run 2) | 122.0 | 139.0 | 199.0 | 0 | 0 |
| room, all three live (run 2) | 128.0 | 147.2 | 209.0 | **8** | **25** |

**Effects on minus effects off: +5.8 µs per frame (+0.0057 ms). Prediction
holds.**

### Two things this script had to be fixed to earn

**1. The load has to be shown, not asserted.** The first version printed a
single snapshot of the emitter count and reported **1** — the ambience node,
and nothing else, at the instant it happened to look. A row labelled "all
three effects live" that never shows more than one emitter has measured a
label. It now reports the **peak** emitter count and the number of distinct
effect instances created across the run: **8** and **25**, which is Effect B's
one node plus a burst's three plus two step-dust puffs' two each, and
twenty-five scenes spawned and freed during a ten-second walk. That is the
heavy state §5 asks to be measured at, and now the table says so.

**2. The difference was smaller than the noise, and the first version did not
know it.** Four runs of the original gave +18.0, +10.0, +1.0 and +8.5 µs —
while the median of the *unchanged* "effects removed" condition wandered from
116 to 131 µs between runs. Reporting "+0.010 ms" off that is reporting the
weather.

The script now runs **each room condition twice, interleaved**, and computes
the spread between two runs of a condition that did not change. That spread is
this instrument's resolution. In the run above it is **7.5 µs against a 5.8 µs
difference**, so the script says what is true:

> The difference is SMALLER THAN THE NOISE. The honest reading is not
> "+0.0057 ms" but "below this instrument's resolution".

A measurement that cannot state its own resolution cannot distinguish a real
effect from a quiet machine, and this project has already shipped three checks
that passed while measuring nothing.

### What Step 7 does not establish

**Every budget in §5 and §C.6 is a GPU budget and none of them is settled
here.** 0.30 ms for Effect A, 0.20 ms for B, 0.10 ms for C — all GPU time,
and nothing headless can move any of them. They were settled separately, on
2026-11-08, by `tests/gpu_cost_effects.gd` in a real windowed run; see
**finding 6** below and `CHANGE-BRIEF.md` revision 6.0.6.

**FPS is not used as an instrument either**, and §7 says why: with vsync on,
the frame rate reads the display's refresh rate with the effects off and the
same with them on, because vsync holds it there until a frame actually misses.
96 particles will not make a 5080 miss.

**~~No vsync toggle was added to demonstrate that in play.~~** ~~It would need
a new action in the input map, and §3 keeps the input map out of scope.~~
**Corrected 2026-11-08: that reasoning was wrong and the key has been added**
— see "The vsync debug key" below. Reading a raw keycode off the event needs
no action in the input map, which is what the assignment's own example does.

## The process shader

`godot/shaders/particles_generated.gdshader` — 384 lines, 41 uniforms.

**How it was produced.** `godot/previews/step6_scratch.tscn` holds one
`GPUParticles2D` whose process material is a verbatim copy of
`hit_burst.tscn`'s `PPM_dust`, lifted by script with its four sub-resources so
that nothing was retyped. A headless check compared twelve settings against the
real `Dust` emitter and found zero mismatches. The author converted that
material to a `ShaderMaterial` in the Godot editor, saved it, and Claude
extracted the generated code from the saved resource.

**`Dust` is the emitter this step needs.** The generated shader includes the
ramp and curve sampling only when the material actually has them, so
converting an emitter without both would have produced a file with two of the
required line references missing — which is exactly what the first attempt
did (see below).

> **Correction, 2026-11-08.** This paragraph originally said `Dust` was *the
> only one of the three* carrying both a `color_ramp` and a `scale_curve`.
> **That is wrong.** Reading the scene files back:
>
> | emitter | `color_ramp` | `scale_curve` |
> |---|---|---|
> | `Flash` | yes, `hit_burst.tscn:45` | yes, `:44` |
> | `Grit` | yes, `:70` | **no** |
> | `Dust` | yes, `:101` | yes, `:100` |
> | `Kick` | yes, `step_dust.tscn:42` | **no** |
> | `Puff` | yes, `:73` | yes, `:72` |
> | `DungeonMotes` | yes, `dungeon_motes.tscn:43` | **no** |
>
> Three of the six emitters carry both, not one. The real reason `Dust` is
> the right emitter to convert is that its curves are the ones a strip can
> read: `scale_curve` rises 0.6 → 1.8 across a 0.45 s life, so the puff
> visibly grows while its alpha falls to zero. `Flash` carries both too and
> lives **0.12 s** — 3.6 frames at 30 fps — with an additive blend and a
> `scale_curve` that falls 1.0 → 0.2, which is why revision 6.0.1's strip
> could not see it on five of its six frames. `Puff` is Effect C's and was
> not built when Step 6 was done.
>
> Found on 2026-11-08 while fact-checking the film's narration, which
> repeated the same claim. `FACTCHECK.md` in the reel records it too. The
> original sentence is replaced rather than struck through because it was a
> statement of fact with no reasoning attached to it; what the correction
> replaces it with is the reasoning that was actually doing the work.

### The line references

Located by the author in the first generated file and carried across to this
one when it was regenerated; every line below was then read back out of the
committed file rather than calculated.

| What | Line | The line itself |
|---|---|---|
| `shader_type` | **3** | `shader_type particles;` |
| `start()` | **230** | `void start() {` |
| `process()` | **282** | `void process() {` |
| Initial velocity from its min and max | **140** | `params.initial_velocity_multiplier = mix(initial_linear_velocity_min, initial_linear_velocity_max, rand_from_seed(alt_seed));` |
| …and where that reaches the particle | **269** | `USERDATA1.xyz = get_random_direction_from_spread(alt_seed, spread) * dynamic_params.initial_velocity_multiplier;` |
| Gravity becomes a force | **316** | `force = gravity;` |
| …and changes velocity | **329** | `USERDATA1.xyz += force * DELTA;` |
| **Colour over life is sampled** | **162** | `parameters.color *= texture(color_ramp, vec2(lifetime));` |
| **Scale over life is applied** | **161** | `parameters.scale *= texture(scale_curve, vec2(lifetime)).rgb;` |
| Per-particle random scale, from min and max | **150** | `params.scale = vec3(mix(scale_min, scale_max, rand_from_seed(alt_seed)));` |
| …and where that reaches the transform | **364–377** | `if (first_frame) { … TRANSFORM[0..2].xyz *= … }` |
| `color_ramp` / `scale_curve` declarations | **45–46** | `uniform sampler2D color_ramp : repeat_disable;` |
| `gravity` declaration | **44** | `uniform vec3 gravity;` |
| `scale_min` / `scale_max` declarations | **30–31** | `uniform float scale_min;` |

**One line tied to a setting in the brief, with its value.** Line **316**,
`force = gravity;`, together with its declaration at **44** and its effect at
**329**, is `CHANGE-BRIEF.md` §1.3's `Dust` column, **`gravity = (0, −30)`**.
That one setting is visible at three separate places in the shader — declared,
read, and applied to the velocity — which is the clearest thing in the file
about how a process setting actually becomes motion.

Two of the brief's settings are *not* separate lines here and that is worth
saying: `scale_min` and `scale_max` (§1.3, `Dust`, **2.0 / 3.5**) are one
`mix()` at line 150, and the curve that reshapes that scale over the
particle's life is a different line entirely, 161. The brief lists them in
adjacent rows; the shader treats them as unrelated steps.

### The first attempt, and what it got wrong

The first conversion took a **default, empty `ParticleProcessMaterial`** — the
one a freshly added `GPUParticles2D` arrives with — rather than one of this
game's. The resulting file had **no `sampler2D` and no `texture()` call at
all**, so "where colour over life is sampled" and "where scale over life is
applied" did not exist in it. Line 157 read:

```glsl
// Compile-time add textures.
```

with nothing after it. That comment is Godot's insertion point, filled in only
when the material carries a ramp or a curve.

**The author found it while counting lines**, reporting that the file had no
`texture()` sampling for the colour curve. Claude had already checked that
file — it loaded, reported `MODE_PARTICLES`, declared 38 uniforms and produced
no `SHADER ERROR` — and all three of those were true while the file was the
wrong one. It is the same failure this report keeps recording: a set of green
checks that measured something other than the thing in question.

The thirteen line references the author produced from that file were all
correct, and all had to be relocated when it was regenerated.

### Which of the brief's settings live in this shader, and which belong to draw

> **Written by Claude at the author's instruction on 2026-11-08.** Assignment 6
> Step 6 asks for the author's own words here and says the agent does not write
> the answers. It is recorded as Claude's so that nothing in this file
> misrepresents who wrote what.

Everything in `CHANGE-BRIEF.md` §7's **process** row is in this file, and
nothing from its **draw** row is.

`direction`, `spread`, `initial_velocity_min/max`, `gravity`, `damping_min/max`,
`scale_min/max`, `scale_curve` and `color_ramp` are all uniforms here, and each
one is read inside `start()` or `process()`. The split §7 drew on paper turns
out to be a split between two different programs: the process settings are
inputs to a shader that runs on the graphics card once per particle per frame,
and that is the whole content of this file.

The draw settings are not here and could not be. The `CanvasItemMaterial` and
its **Add** blend mode on `Flash`, the particle texture, `visibility_rect` and
`local_coords` never appear, because they are not decisions about how a
particle moves — they are decisions about how the result is rasterised, which
happens in a separate `canvas_item` shader, and in the case of
`visibility_rect` and `local_coords`, on the node before any shader runs.

The boundary is visible in one place: `COLOR` at line 357 and `TRANSFORM` at
364–377 are **written** by this shader and **consumed** by the draw step. They
are where the process step hands its result over. That is also why §1.3's
`color_ramp` can be correct while the burst still looks wrong — this shader
would do its job perfectly and an additive blend mode on the wrong emitter
would still ruin the picture, which is a draw decision no line in this file can
reach.

### What this step does not establish

Nothing about the running game. This shader is not used by anything: it is a
copy, converted for reading. `godot/effects/hit_burst.tscn` still carries a
`ParticleProcessMaterial` on all three emitters and its configuration test is
80 checks, 0 failures.

### Step 7, revised to the assignment's four cases

The first version of `cost_effects.gd` measured three conditions: empty, the
room with the effects off, and the room with all three on. The assignment
names four, and the two it named that were missing are the ones that carry the
information — **Effect A at the most bursts the brief says can be alive at
once**, and **Effect B in its heaviest state**. Measuring the three effects as
one lump hid what separates them.

| condition | median µs | mean µs | p90 µs | peak emitters | instances created |
|---|---|---|---|---|---|
| empty scene (control) | 3.0 | 2.8 | 3.0 | 0 | 0 |
| room, all effects REMOVED (1) | 127.0 | 136.8 | 183.0 | 0 | 0 |
| **A only, held at its ceiling of 3** | 136.5 | 155.5 | 240.0 | **9** | **30** |
| **B only, steady state** | 123.5 | 137.8 | 188.0 | **1** | **0** |
| **C only, player running** | 131.5 | 160.6 | 271.0 | **4** | **22** |
| all three, heaviest | 142.5 | 164.5 | 239.0 | 17 | 55 |
| room, all effects REMOVED (2) | 119.0 | 136.5 | 205.0 | 0 | 0 |

Baseline, the mean of the two runs with the effects removed: **123.0 µs**.
Spread between those two runs, which is this instrument's resolution:
**8.0 µs**.

| effect | over baseline | against the noise |
|---|---|---|
| A at its ceiling | **+13.5 µs** | above |
| B at steady state | **+0.5 µs** | below |
| C while running | **+8.5 µs** | above |
| all three | **+19.5 µs** | above |

**Effect A's peak emitter count is 9**, which is three bursts of three
emitters: the ceiling the brief sets the budget against was actually reached,
not assumed. The earlier three-case version reported a peak of 1 at one point
and 8 at another, and neither number told a reader which effect was doing
what.

### What the split between B and the other two is, and is not

**It is not the particle process.** That never runs here; a headless run uses
a dummy renderer. §5 predicted ≈ 0 ms over the control for all three by
construction, and at 13.5 µs — 0.0135 ms against Effect A's 0.30 ms GPU budget
— the prediction holds for every one of them.

**It is node bookkeeping, and the instances column is the evidence.** Effect B
is one persistent node that creates nothing: **0 instances, +0.5 µs, below the
noise floor.** Effects A and C spawn and free a scene per event — **30 and 22
instances** across 400 frames — and that instantiation is ordinary CPU work
that a headless run executes in full. It is the only part of these effects a
headless run can price, and it is what shows above the noise.

That is the sharper form of §7's answer. A GPU effect's headless price is near
zero *because the process step is on the card*; what remains is whatever the
effect does on the CPU, and for a one-shot effect that is the instancing. An
ambience node that allocates once shows nothing at all.

### Still not a budget

Every number in §5 and §C.6 is **GPU time** — 0.30 ms for A, 0.20 for B, 0.10
for C — and none of them is settled by **this** script, which measures CPU
wall clock in a run that draws nothing. Its windowed sibling
`tests/gpu_cost_effects.gd` settles them: finding 6 below.

**Effect A's row here is synthetic and the script says so in its own output.**
Revision 6.0.2 measured that three bursts cannot be alive at once by playing
this room: the traps are 1.17 s apart at walking speed and a burst lives
0.60 s, so play reaches one. Holding three alive means emitting `fired`
directly on a 0.20 s rotation. That is the brief's ceiling, which is the right
thing to budget against, and it is not a load a player produces.

### The vsync debug key

`godot/game/debug_keys.gd`, on the `DebugKeys` node in `main.tscn`. **F9**
toggles the window's vsync mode and prints the mode and the current FPS.

The assignment asks for the FPS comparison to be made with a debug key rather
than a project-setting change, so the shipped game is never running under
different settings than the one that was measured. §7 argues that with vsync
on the frame rate reads the display's refresh rate with the effects off and
the same with them on; the key is what lets that be shown rather than
asserted.

An earlier section of this report said no vsync key had been added because it
would need a new action in the input map, which §3 keeps out of scope. **That
was wrong.** The assignment's own example reads `event.keycode` straight off
the event and adds no action, and so does this. A headless check confirms the
input map still holds exactly three non-`ui_` actions — `move_left`,
`move_right`, `jump` — with `DebugKeys` in the tree.


## The film's own evidence, and the three things it caught

`youtube/claude-liam-walker-the-lost-particles-gamedev/`. Twenty beats, six
code-then-result pairs, game-source revision `31fb5a7`. The course checker
passes:

```json
{"status": "PASS", "source_files": 67, "exclusions": 40, "components": 6,
 "exact_excerpts": 6, "teaching_contract": "code-then-result-v1",
 "code_result_pairs": 6}
```

`source_files` was **66** at tag `a6` and is 67 at `a6.1`: the file added is
`tests/gpu_cost_effects.gd`, placed in the `evidence-harness` component.
**A file added under `godot/` that belongs to no component and to no
exclusion stops the ledger builder outright** — it prints `unassociated
files:` and writes nothing. That is the right failure: the alternative is a
checker failure at handoff with no hint about which file caused it.

That check verifies hashes, inventory, source lines and associations. It does
not verify that a claim is true or that a frame shows what the narration says
it shows. Three things got through it and were caught by looking.

### 1. A take that came back wrong, and said so

`godot/tests/capture_particles.gd` take **p** asserts three traps fired, ≥ 3
distinct bursts, ≥ 12 distinct step-dust instances and both facings. During
one 4K render the author switched to another application. Godot releases every
pressed key when its window loses focus, so the held `D` was released, the
player stopped, and the take recorded **1 burst and 9 puffs** instead of 4 and
25. Every frame written looked perfectly normal. The take failed its own
assertion, which is the only reason it was noticed.

Fixed by re-pressing the held key every frame — safe for `move_left` and
`move_right`, which `player.gd` reads through `Input.get_axis()`, and
deliberately **not** done for `jump`, which is read with
`is_action_just_pressed`.

### 2. A card that captioned an empty room "three bursts alive"

`scripts/compose_particles_evidence.py` extracts a frame of take r for the
cost card. The first version hardcoded **3.0 s**. When take r was re-recorded
longer so the narration would have footage to play over, 3.0 s no longer had a
burst in it, and the card drew a picture of an empty room under the caption
*three bursts alive*. Nothing in the pipeline noticed; the hash matched, the
checker passed.

The timestamp is now read out of `capture/logs/take-r-inputs.jsonl` — the
first frame whose recorded live-burst count is ≥ 3 — and the count is read
back onto the card. A card that cannot find three bursts stops the build.

### 3. Two note panels that clipped mid-sentence

The `GodotDevWorkbench` notes column holds about **165 characters** of value
text across its two cards. Nothing enforces it and overflowing it clips
silently. B04's two notes totalled 207 characters and B10's 174; both second
cards were cut off mid-word in the rendered frame. B06 at 152 and B11A at 167
were fine. Found by extracting one frame per code beat and reading them side
by side, which is the only method that has ever found this class of fault in
this project.

### 4. A QC script that destroyed the other QC script's report

`scripts/qc_particles_master.py` pulls one frame per beat out of the master
so that the film can be read rather than trusted. Its first version wrote
`_qc/REPORT.md` — which is **Gate V's** filename. Gate V is the toolkit's own
visual check, `art final` runs it, and it had already written its result
there: frames sampled, BLOCKER count, MAJOR count. Running my script
afterwards silently replaced it.

Nothing errored and nothing warned. It was noticed only because `git status`
listed both `_qc/contact-sheet.png` (mine) and `_qc/contact_sheet.png`
(Gate V's) and the near-identical names did not look deliberate.

Recovered by re-running `runtime/qc/final_frame_check.py` against the
committed master, which produced the same kind of report over 40 sampled
frames: **BLOCKER 0, MAJOR 0**. My script now writes `_qc/BEAT-FRAMES.md`
and `_qc/beat-contact-sheet.png`, and **asserts at startup that it is not
about to write either of Gate V's two filenames**, so the collision cannot
come back.

This is the same shape as `scripts/finalise_beat_timing.py` rewriting
walker-ninja's beat sheet, recorded in `TOOLCHAIN.md`: a script that is
correct about its own job and destructive about somebody else's output.

### 5. The clean clone, and the file that moved out from under its attribute

The assignment says to clone the tag into a fresh folder, import once, and
run everything there, *because a working local folder is not proof that
everything was posted*. Doing that is what found this, and nothing else
could have.

The first clean clone of `a6` failed the course checker on its first file:

```
Godot gamedev evidence FAIL: Source hash mismatch: game/main.tscn
```

`git status` in the clone was clean. `git diff` printed nothing. Every test
passed there. The repository was not wrong and the clone was not corrupt —
**git had converted the line endings on checkout and knew it had**, so
nothing git reports could see it. Only a tool that reads bytes off disk can,
and in this repository that tool is the evidence checker.

`.gitattributes` has carried a per-file `text eol=crlf` list since A5, for
seven files that were CRLF in the author's working tree while the repository
stored LF. `godot/game/main.tscn` was one of them. Assignment 6 added four
nodes to it — `DungeonMotes`, `HitBurstSpawner`, `StepDustDriver`,
`DebugKeys` — through scripts that write LF, so the working copy became
**3174 bytes, 90 LF, no CR**, while the attribute still asked every checkout
for **3264**. The ledger hashed 3174. Every clone got 3264.

| | bytes | line endings |
|---|---|---|
| working copy, and what the ledger hashed | 3174 | 90 LF |
| what a clone received | 3264 | 90 CRLF |

Fixed by removing that one line, so `* -text` applies and a checkout writes
the committed bytes verbatim. The other six were re-measured the same day and
are all still CRLF on disk, so their lines stand. A5's own comment in that
file anticipated this from the other direction — *if the author ever
renormalises these to LF, rebuild the ledger in the same commit* — and the
case that actually happened needed the attribute dropped instead.

**Verified from a fresh clone of the moved tag**, which is the only place
this is verifiable: `main.tscn` 3174 bytes, zero import errors, every suite
green, and

```json
{"status": "PASS", "source_files": 66, "exclusions": 40, "components": 6,
 "exact_excerpts": 6, "teaching_contract": "code-then-result-v1",
 "code_result_pairs": 6}
```

### And one wrong claim, corrected rather than hidden

B08's note said `Dust` was the only emitter carrying both a `color_ramp` and a
`scale_curve`. **Three of the six do** — `Flash`, `Dust` and `Puff`. The
narration and the note were corrected before the master was rendered, the
process-shader section above carries a dated correction, and the reel's
`FACTCHECK.md` records it as well. The real reason `Dust` is the right emitter
to convert is in that correction.

### What the film does not claim

No price for any single effect. The film states the measured GPU figure as a
**ceiling** — the whole frame at the design ceiling, 0.022 ms against a
0.60 ms combined budget — and says in the same breath that the per-effect
differences are below the instrument's floor, because "all three" measured
cheaper than Effect B alone. `FACTCHECK.md` marks every narrated claim as
MEASURED, SOURCE, REASONING or AUTHOR so that the kinds are not mixed
silently.

---

## Finding 6 — the GPU budgets are met, and the table that proves it does not hold together

**2026-11-08.** `tests/gpu_cost_effects.gd`, run by `scripts/run-gpu-cost.sh`.
`evidence/a6/gpu-cost-effects-run1.txt` and `-run2.txt`. The full record is
`CHANGE-BRIEF.md` revision 6.0.6; this entry is about what it taught.

### The instrument, and why it is not the Visual Profiler

§4 of the brief wrote **HUMAN — Visual Profiler** against the GPU price. The
quantity it wanted is `viewport_get_measured_render_time_gpu()`, which is
what the profiler's "Render Viewport" row displays; reading it from a script
gives the same number at full float precision, over 400 frames per condition
instead of one frame picked off a graph, with the conditions set up
identically every time. **The brief named an instrument when it should have
named a quantity**, and the instrument it named quantises to 0.01 ms — a
tenth of Effect C's entire budget.

The script **refuses to run headless**, and that refusal is the point. A
dummy renderer draws nothing, so every reading would be `0.000` ms, which is
indistinguishable from three effects that cost nothing. It would have been
the fifth green result in this project that measured nothing at all.

### The result

Whole frame, all three effects at the design ceiling: **0.022 ms**, against a
combined budget of **0.60 ms**. A 60 fps frame is 16.67 ms. Every budget is
met with more than an order of magnitude to spare, in both runs, to the last
digit.

### The part that matters

**The per-effect figures are not prices, and two built-in controls say so.**

- Effect B's condition is run a second time near the end of the sequence. It
  drifts by up to **0.0010 ms** — which is the *entire* measured cost of
  Effect A and of Effect C.
- "All three" contains Effect B, so it cannot cost less. **It measures
  0.0220 against B's 0.0240, in both runs.**

A superset that measures cheaper than its subset is not reporting a price.
It is reporting the floor of the instrument. And **each run reproduced itself
to the last digit** — which is the whole lesson: a table can agree with
itself twice and still be measuring nothing. Reproducibility is a property of
the procedure, not evidence about the world.

This is the same shape as findings 1 through 5 and it is the fifth time:
the number was green, the number was stable, and the number was not about
what its label said.

### Two faults the run found in itself

- A condition labelled **"ONE burst held"** was carrying two: the refire
  interval was 0.55 s against a 0.60 s burst lifetime. The `peak emitters`
  column reported 6 where the label implied 3. The interval is now 0.65 s and
  every row asserts its observed peak against the load its label claims —
  revision 6.0.2's mistake, caught by the column that revision added.
- The first explanation offered for the containment anomaly was that the
  walking player dies on the traps, stopping Effect B and draining the mote
  field. **It was checked instead of written down.** The script now reports
  minimum player health and the number of frames Effect B spent not emitting:
  health 2, never 0, and zero frames with B off. The explanation was false.

### A seventh thing, found while verifying the sixth

**Gate V's contact sheet is not a view of the whole film, and that was
measured rather than assumed.** It regenerated byte-for-byte identical after
the master was re-cut 27 seconds longer with a rebuilt B12 card, which should
be impossible. The reason is in `final_frame_check.py`'s `contact_sheet()`:
`frames[::max(1, len(frames)//16)][:16]` takes every second frame and then
truncates to sixteen, so for a twenty-beat film **the last four beats never
appear in the sheet at all** - B12, B13 and B14 among them. The *analysis*
does cover all forty frames and would have reported a defect in any of them;
only the human-eye backstop is truncated. This is why the per-beat sheet in
`_qc/BEAT-FRAMES.md` exists and why it is one frame per beat for all twenty.

### Verified again, from a fresh clone of `a6.1`

The line-ending defect in finding 5 is only visible from a clone, so the
re-cut was verified the same way: `git clone --branch a6.1` into an empty
directory, `--import`, the checker, and every suite.

```
clone HEAD = the a6.1 tag   git status in the clone: clean
import errors: 0
checker: PASS  67 source files, 40 exclusions, 6 components, 6 pairs
80 / 22 / 39 / 19 / 63 / 26 at each of 30, 60, 144 / 5
A5 and A3 unchanged: 48, 22 at each of three rates, 24 at each, ALL PASSED
no SHADER ERROR or SCRIPT ERROR in any log
```

**The first attempt reported every suite as FAILED and the repository was
fine.** `scripts/run-test.sh` resolves the engine relative to the repository
root — `$here/../Godot_v4.7.2-stable_win64.exe/` — and a clone in a temporary
directory has no sibling Godot, so the wrapper exited 127 before running
anything. That is the wrapper's documented behaviour and the reason it checks
at all: *a wrapper that cannot find the engine runs nothing while looking
like it ran.* It looked instead like thirteen broken suites. `GODOT=` is the
documented override and with it every suite is green. Worth recording because
the failure mode was read backwards for a minute, and the thing that settled
it was the wrapper's own comment.

---

# Assignment 7

**The two clips, the one authority, and the two clocks.**
`CHANGE-BRIEF.md` plus revisions 7.0.1 – 7.0.8 is the contract this section
reports against. Every number below was produced by a command in this
repository; where a number is read off a picture instead, it says so.

The through-line of this assignment, stated before the evidence rather than
discovered in it:

> **A read-back only sees the questions it was written to ask.**
> Eight revisions, seven of them started by the author playing the game and
> none by a test going red.

---

## Baseline, through Assignment 7's wrapper

`scripts/run-test.sh` gained one rule for A7, in a commit of its own:
`Failed loading resource` now fails the run. Godot prints it and exits 0, so
without the rule a scene whose texture is missing passes every assertion
about a clip while drawing nothing.

| Suite | Tick | Checks | Failures |
|---|---|---|---|
| `test_hit_burst_config.gd` | 60 | 80 | 0 |
| `test_hit_burst_state.gd` | 60 | 22 | 0 |
| `test_dungeon_motes_config.gd` | 60 | 39 | 0 |
| `test_dungeon_motes_state.gd` | 60 | 19 | 0 |
| `test_step_dust_config.gd` | 60 | 63 | 0 |
| **`test_player_clips.gd`** | 60 | **82** | 0 |
| **`test_swing_clip.gd`** | 60 | **82** | 0 |
| **`test_player_states.gd`** | 60 | **26** | 0 |
| **`test_swing_edges.gd`** | 60 | **37** | 0 |
| **`pin_player_states.gd`** | 60 | **15** | 0 |
| **`measure_clocks.gd`** | 60 | **5** | 0 |
| `test_input_map.gd` | 60 | 13 | 0 |
| `test_materials.gd` | 60 | 48 | 0 |
| `check_assets_3d.gd` | 60 | ALL PASSED | 0 |
| `test_trap_warning.gd` | 30 / 60 / 144 | 22 each | 0 |
| `test_trap_shader_driver.gd` | 30 / 60 / 144 | 24 each | 0 |
| `test_step_dust_state.gd` | 30 / 60 / 144 | 26 each | 0 |

`evidence/a7/suite.txt` is the run.

**One suite is not in that table and does not load.**
`godot/tests/test_keyboard.gd` preloads `res://game/session.gd`, which has
**never existed in this repository** — it is a file from
`walker-ninja-TiantongZhang`. It has been unloadable since `e7b4d1d`
(2026-10-17), the commit that changed the game, and it is unloadable at tag
`a6.1` and at `1d32214`. Nothing in A7 touched it, it is not in the suite
`CLAUDE.md` names, and it is recorded rather than deleted: removing a
previous assignment's file is not this assignment's call.

---

## The evidence split, and what each instrument cannot do

`CHANGE-BRIEF.md` §9 is the table. Restated as capability:

| Instrument | Sees | **Cannot see** |
|---|---|---|
| read-back | key times, values, `step`, `loop_mode`, update mode, every track's node-and-property path | whether the motion reads; whether the numbers describe the right geometry |
| pin | that a sequence of states and the frames they land on did not move | anything about a behaviour the pin does not drive — A7's pin presses no attack |
| edge test | the frame a boundary lands on, driven through real synthesized input | anything drawn |
| structure test | which clip is current in which state | the same |
| measurement | the clocks' offset, in frames and seconds | its own variance, under `--fixed-fps` |
| frame strip | what a windowed run actually drew | nothing invisible — a hitbox contributes zero pixels open or shut |
| **the author** | all of it | — |

**Six of §9's nine HUMAN rows are answered**, in play, and `TUNING.md`
records each verdict verbatim in the author's own words — including the one
that rejected a revision and the one that rejected a whole sheet.

*An earlier draft of this line said "every HUMAN row", which was not true
when it was written.* **And the draft before this one still listed drift
within the cells as outstanding after the author had answered it** — *角色
没有飘逸*, on 2026-11-20. That is the ninth entry in the list above, and it
is in the paragraph whose subject is stale sentences, which is as good an
illustration as this report is going to get: a list of what is outstanding
goes stale exactly as fast as any other sentence, and nothing reads it.

Three rows are outstanding now: both clips over the darkest and lightest
level art; whether a moving swing reads, which revision 7.0.9 changed the
answer to and which has not been re-judged in play since; and whether a
**jumped** swing reads in mid-air, which revision 7.0.10 added. They are
listed as outstanding in `TUNING.md` rather than covered by the author's
closing *都没问题* — **a blanket "it's all fine" is not an answer to a
question nobody asked out loud**, and promoting it into one is exactly how
the stale sentences in this report got started.

---

## The read-backs

### `test_player_clips.gd` — the rig clip, 82 checks

Asserts: every track in every clip resolves to a real node **and** a real
property, branched on track type (a 3D transform track's subname is a bone,
a blend-shape track's a blend shape — the branch is there because the check
is wrong without it, and this project has no 3D tracks); the cycle's length,
`step` and `loop_mode`; that every rotation key is inside the generator's
measured band; the continuous-track seam rule; which clips show the legs and
which show the blade; the held clips' cells, update mode and loop mode.

Three assertions in it exist **because of defects the author found**:

- **antiphase, as arithmetic.** `front + back` must be the same number on
  every key. Measured: `24.0, 24.0, 24.0, 24.0, 24.0`. The cycle this
  replaced had two legs that came within **2.0°** of each other; these
  separate by **52°** at both contacts.
- **both legs resolve to the same texture**, because the trailing-leg cut is
  a stub (below).
- **the hips are the measured joints**, not an assumed (20, 20).

### `test_swing_clip.gd` — the committing action, 82 checks

Asserts the phase table's key times with a tolerance of half a frame period
(never `==`, because key times are 32-bit floats), `LOOP_NONE`, `step`
1/30, the hitbox keys, the legs hidden, and **three rules that exist only
because the author played the game**:

> **R1.** While the blade is visible the arc travels one way.
> **R2.** It finishes below the hand, past ±90°.
> **R3.** The hilt is behind the torso's back edge at full cock, out in
> front of it on the last active frame, and travels ≥ 8 px between them.

R3 and its two consequences — the tip's sweep exceeds the figure's width,
and the tip finishes outside the front edge — are computed from `position`
**and** `rotation_degrees` together. **Neither track alone can answer any of
them**, which is the sharpest thing this assignment produced about what a
rig clip is for: a frame track has one number per frame and no pair of
numbers to reason about.

---

## The pins

`pin_player_states.gd`, 15 checks, unchanged through all eight revisions:

```
FALLING -> IDLE -> RUN -> IDLE -> RISING -> FALLING -> IDLE -> DEAD
frames   1 /  16 /  22 /  52 /  53 /  71 /  88 / 120
```

**It passed unchanged after every one of them, and that is worth reading
carefully rather than as reassurance.** The pin presses no attack, so the
one behaviour A7 alters is outside what it covers. A green pin here means
*the states A7 did not touch did not move* — which is what a pin is for, and
is not evidence about the swing.

---

## The edge tests — `test_swing_edges.gd`, 37 checks

Run at **60**, this project's physics tick, so one table frame at 30 fps is
two physics frames and the boundaries land on even numbers. A frame count is
only meaningful at a pinned rate.

**Section A — the window, traced rather than timed by hand.** One clean
swing is recorded frame by frame: playhead, `Hitbox.monitoring`, the lock,
the player's x. The boundaries are asserted against that trace, which is the
difference between measuring the clip and measuring the test's own reflexes.

```
hitbox opens   physics frame 12   0.2000 s
hitbox closes  physics frame 20   0.3333 s
lock releases  physics frame 36   0.6000 s
```

one frame before, on, and one frame after each boundary, by name.

**Section B — nine interrupts**, one per named frame, each a fresh swing:

| pressed on | expected | got |
|---|---|---|
| startup, first frame | 1 swing (ignored) | 1 |
| startup, one before active | 1 | 1 |
| active, on open / one after / one before close | 1 | 1 |
| recovery, first frame / one in / one before end | 2 (buffered) | 2 |
| one frame after the end | 2 (a fresh swing) | 2 |

**The interrupt assertions were checked against a mutation before being
trusted.** Moving `RECOVERY_START` to 0.0 made five of them fail, exactly
the startup and active cases. A check that cannot fail is this project's
recurring fault and it was looked for rather than hoped about.

**Section C — the swing in the air** (revision 7.0.5). The author asked for
it; until then `player.gd` gated the attack on `is_on_floor()`, **a gate no
test in this repository ever asserted.** Nine interrupt cases, a
frame-by-frame trace, a structure test and a pin, and not one of them
pressed attack in the air. The gate could have been deleted by accident on
any day of A7 and all 23 checks would have stayed green.

**Section D — moving through a swing** (revision 7.0.6). Measured: full
`SPEED` 96.000 on the swing's first frame, **51.2 px travelled over 35
physics frames**, the facing unflipped through a mid-swing reversal, and the
clip still running to its own end rather than to a key release.

One check in section C exists only to keep another honest — *"it entered the
swing moving, so none of this is trivially true"* — because an assertion
that a velocity is unchanged passes beautifully when the velocity is zero.

---

## The two clocks — `measure_clocks.gd`, and §8 predicted the wrong sign

Until this file existed, the only thing in the repository about the two
clocks was an assertion that `callback_mode_process` is PHYSICS. **That is a
check on a setting, not a measurement.** `evidence/a7/clocks.txt` is the run.

| mode | `swing` becomes current | playhead **on that frame** | window opens | playhead there |
|---|---|---|---|---|
| **PHYSICS** (ships) | f1 | **0.0000** | f13 | **0.2000** |
| **IDLE** (engine default) | f1 | **0.0167** | f12 | **0.2000** |

§8 predicted idle would be *"up to one physics step **late**"*. Measured, it
is one physics step **early**, and the cause is not read latency.

**Where the frame goes.** Both modes make `swing` current on the same
physics frame; the difference is the playhead *on* that frame. `player.gd`
starts the swing in `_physics_process` and `player_anim.gd` calls `play()` +
`seek(0, true)` in its own. In physics mode the `AnimationPlayer` is earlier
in the tree, so its advance for that step **already happened** before
`play()` was called — first advance next frame, playhead 0.0000. In idle
mode the mixer advances in the frame's **idle** step, after every
`_physics_process`, so it takes a step on the starting frame — playhead
0.0167. One step, gained at the start, carried for the clip's length.

**§8's actual claim survives, and the measurement is what establishes it:**

> The window opens on the frame whose playhead reads **0.2000, in both
> modes.** Writer and reader share a tick, so the disagreement between the
> clip's write and gameplay's read is **zero seconds.**

The one-frame offset is a *different quantity* — when the clip starts
relative to the button — and §8 did not distinguish the two. Revision 7.0.8
does.

**What the run cannot see, and does not claim.** `run-test.sh` passes
`--fixed-fps`, which locks the render tick to the physics tick on purpose,
so the idle step always falls between the same two physics steps and **every
run of this file is identical.** §8 also predicted the idle figure would
*jitter between runs*, and that is where idle's real unreliability lives: at
a free frame rate the idle step wanders. Not established here. **Running a
deterministic measurement three times is one measurement printed three
times**, and the file says so in its own output.

---

## The mutations

Re-run against `deec1de`, three revisions after their first run at
`1d32214`. Each gets its own `git worktree`, which is **imported** and then
removed; the working tree is never touched. `evidence/a7/mutations.txt`.

| | mutation | exit | the assertion that fired |
|---|---|---|---|
| **M1** | rename the property a track names | 1 | `LegFront has no property rotation_degrres`, in `run` **and** `RESET` |
| **M2** | the cycle set to `LOOP_NONE` | 1 | `run loops (LOOP_LINEAR) [0]` |
| **M3** | a frame key of 8 in a 4 × 2 sheet | 1 | `cell is inside the sheet (< 8)` |
| **M5** | pin `SwordArm:position` to one fixed point | 1 | `the hilt travels forward through the active window` |
| **M4** | delete `godot/.godot` and reimport | **0** | 0 import errors, both read-backs pass |

**The first attempt at the re-run was wrong, and the evidence file records
it rather than only the corrected run.** A fresh worktree has no
`godot/.godot`, so the sheet's `.import` had never run and **every** mutation
exited 1 on `FAIL the sheet is loaded` whether or not its own assertion
fired. M3 exited 1 on that alone. *A mutation that passes for a reason
unrelated to the mutation proves nothing*, which is exactly what mutations
are for. Each worktree is imported first now, and each run names the
assertion that must fire and checks that it did.

**M4 passes, and the assignment asks why.** It is the mutation that catches
an imported rig whose loop mode was set in the scene instead of in the
importer's per-animation settings. This rig is not imported — the glTF probe
on 2026-11-15 found `skins: 0` and no animations in all three `.glb` files —
so there is no per-animation importer setting to lose. What M4 establishes
here is narrower and still worth having: **nothing in either clip depends on
a setting that exists only in the cache**, so a fresh clone gets the clips
this working tree has.

**The `AnimatedSprite2D` fifth mutation does not apply:** that route was
declined in §2.1 and no `SpriteFrames` resource exists to rename.

---

## The frame strips — FIXTURE CAPTURES

`godot/previews/swing_preview.tscn` and `run_preview.tscn`, both over a real
stretch of this level — the same backdrop, floor and three traps the game
draws — with the player clear of `SpikeTrap1`'s detection zone so no trap
fires mid-strip. Captured at **30 fps**, the phase table's own rate, so one
captured frame is one table frame.

**A capture needs a window and is the author's to run.** A headless run
draws nothing.

`tools/build_anim_strips.py` composes them and **measures** the per-frame
pixel change. Across four swing revisions:

| | r1 | r2 | r3 | r4 |
|---|---|---|---|---|
| frames identical to the one before | 4 of 24 | 9 of 24 | 9 of 24 | 9 of 24 |
| the blade appearing (table 2) | — | 146 | 147 | **195** |
| the blade vanishing (table 13) | — | 154 | 157 | **204** |
| mid-arc (tables 7–11) | 165–295 | 165–295 | 279–315 | **375–412** |
| body cell stepping (tables 0, 6, 12, 18) | 1562 / 1394 / 1451 / 1568 | 1524 / 1496 / 1424 / 1524 | 1524 / 1576 / 1566 / 1524 | 1524 / 1672 / 1648 / 1524 |

Three things that are facts rather than readings:

1. **`UPDATE_DISCRETE` holds in a real render.** Frames between keys change
   by 0 on a frame track.
2. **A continuous track moves the picture on every frame between keys.**
   r0's 19-of-24 held frames became 4 the moment a rotation track was added.
   That is the clearest evidence in this assignment that a rig clip and a
   frame clip are different mechanisms, and it came out of a measurement.
3. **The active window closing changes no pixel.** A hitbox is invisible: it
   contributes zero pixels whether open or shut, so **no strip can show that
   boundary at all** and `test_swing_edges.gd` is what checks it. Table 10
   does change in r2–r4, by 280–412 px, and all of it is the blade mid-arc.

**A measurement of the blade's own size, which fell out of a wrong
prediction.** r2 predicted the blade vanishing would be the largest
single-frame change in the visible span. It is one of the smallest: ~150 px
against a body cell's ~1450. **A 3 × 16 blade is about a tenth of the event
that a 32 × 32 cell change is.** The prediction compared the blade to itself
instead of to the rest of the picture.

---

## The tuning loop — eight revisions, seven started by playing

`TUNING.md` holds each one with the author's words verbatim. The table a
reviewer should read:

| | the author said | what was actually wrong | **what no test was asking** |
|---|---|---|---|
| r0 → r1 | can't see the sword | there was no sword — the poses are unarmed martial poses | whether the art contained what the brief claimed |
| r1 → r2 | it spins above the body | the arc reversed direction twice about an overhead pivot: 330° in 0.6 s | which **way** the arc travelled, and how **low** it got |
| r2 → r3 | the centre of rotation is at the back | the pivot sat on the torso's back edge, x = +3, to the pixel | **where the pivot was at all** |
| r3 → r4 | make it longer | nothing — a judgement | the blade's length lived in three files that nothing compared |
| r4 → r5 | let me swing in the air | nothing — a design call | `is_on_floor()` on the attack: **a right thing no test held in place** |
| r5 → r6 | let me move while swinging | nothing — a design call, argued against first | — |
| r6 → r7 | the legs waggle, they don't alternate | **three** defects at once (below) | the band's sign, the back leg's length, the pivot's position |
| — → r8 | — | §8's prediction was the wrong sign | the clocks had never been measured, only asserted |

**r1, r2, r3 and r7 were all fully visible to a headless run before the game
was ever launched** — in the key table, in the sheet, in the generator's own
output. They are all asserted now, and **every one of those assertions was
written after a person said what they saw.**

### r7, the worst of them: three wrong measurements under one complaint

**The safe band was in the wrong sign.** `tools/make_sprites.py` measures
with PIL's `rotate()`, which turns the opposite way from Godot's
`rotation_degrees`. Rendered at the same angles both ways, the two
lowest-row tables are exact mirror images:

```
 deg    PIL rotate()   Godot rotation_degrees
 -34       33.0 THROUGH     23.5
  +0       29.0             29.0
 +34       23.0             33.1 THROUGH FLOOR
```

So the band reported as `−2 .. +34` is really `−34 .. +2`, and the shipped
keys drove the planted foot **3.3 px through the floor** — with
`test_player_clips.gd` asserting every key was inside the band, and passing.
**A test can only be as right as the number it is handed.**

Revision 7.0.1 §4 is worth quoting against itself: *"The paper version of
this had the sign backwards, and a rendered measurement caught it."* The
rendered measurement had it backwards too. **Moving a calculation from paper
into a renderer does not make it right; it makes it harder to check.**

**`leg_back.png` is not a leg.**

| | `leg_front` | `leg_back` |
|---|---|---|
| length, hip to foot | 12.2 px | **4.0 px** |
| lowest inked row | 29 — on the floor | **24 — five px short of it** |
| foot sweep across its range | 5.0 px | **1.6 px** |

A 14 × 4 horizontal stub that can never plant and therefore can never take a
step. One real leg rocking and one stub twitching beside it is precisely
what the author described.

**The pivot was not the hip.** `HIP` was *assumed* to be (20, 20); the cut
surface is row 20, columns 25–29, so the joint is **(27, 20)** — seven
pixels to the side. The leg swung like a pendulum on a bar.

**And the first fix was wrong too, in the same way.** It ran −52 .. 0, which
in Godot's sign is straight-down to 52° **forward**: both feet kicking out
in front, never behind. Every assertion passed — range, antiphase,
separation, seam — because every assertion was about **shape**, and the
shape was right while the **direction** was wrong. The recapture caught it,
by being looked at.

---

## Known limitations, measured and named

1. **The run cycle alternates; it does not stride.** Across 88° of rotation
   the foot moves about **10 px**, against a **24 px** step: an 8.6 px leg
   with its foot almost directly under the hip mostly changes apparent
   length when rotated. No key value fixes this. Drawing a longer leg in the
   generator would, and that is a change to the character's art — which
   revision 7.0.1 exists because the author rejected. §9 carries it as a
   HUMAN row and it is theirs.
2. ~~A moving swing slides.~~ **Fixed in revision 7.0.9**, and what had to
   be fixed first was a sentence in the brief. 7.0.6 §4 called it unfixable
   without an `AnimationTree`; that is only true if the legs and the body
   come from one player, and the rule was always *one authority per NODE*.
   The legs have their own `AnimationPlayer`, the partition is asserted in
   both directions, and `p6`/`p7` are cut legless the way `p2-run` already
   was. **A limitation accepted on an unexamined claim is still a defect**,
   and it is the only one in this report that no measurement would have
   found — it needed someone to re-read a sentence.
3. **The band assertion is weak.** Once the floor rule was corrected — one
   pixel into the floor lip is *contact*, not sinking — the band became the
   whole ±60 scan. The test says so in its own comment. What carries weight
   for that clip is the antiphase and separation arithmetic instead.
4. **The hitbox can hit nothing.** This room has no enemy. The window is
   real, measured at every boundary, and what it would *do* is a later
   assignment. §11 said so before it was built.
5. **The idle-mode jitter is not measured**, only its offset. See the clocks
   section.
6. **`test_keyboard.gd` does not load**, and predates A7. See the baseline.
7. **Two `SceneTree` tests leak at exit** — `ObjectDB instances were leaked`
   and `resources still in use`. Pre-existing: `test_swing_edges.gd` printed
   4 and 2 before any of A7's work and prints 8 and 4 now, scaling with how
   much of the scene a run exercises. `run-test.sh` rule 4b lists
   `SHADER ERROR`, `SCRIPT ERROR` and `Failed loading resource`; these are
   neither.

---

## The four HUMAN CHECKS, and which are answered

Assignment 7's "Use It" table names four checks no headless run can make.
Each one's verdict is the author's, dated, in `TUNING.md`, in the words it
was said in.

| HUMAN CHECK | Status |
|---|---|
| **The cycle seam** — five wraps at normal speed, no stutter, no duplicated frame, no jump | **answered 2026-11-20** — *跑步接缝没问题* |
| **The action in play** — triggered many times, startup / active / recovery reading as distinct | **answered 2026-11-20** — *三段分得开* |
| **Registration** — the cycle's frame strip, no drift within the cells | **answered 2026-11-20** — *角色没有飘逸* |
| **Against the background** — both clips over the darkest and lightest level art | **OPEN.** The unlit trap gap at x 208 and the torch pool at x 320 have not been judged |

Step 7 also asks for the preview played at normal speed **and** at
`--time-scale 0.25`. **Answered 2026-11-22** — *慢放和碰撞形状我看完了,没问题*
— the slowed pass, and the art against the collision shape in every pose.

A fifth question arrived from the work rather than from the assignment and
is also open: **whether a braced stance hanging in mid-air reads**, which
revision 7.0.10 created and §9 carries. And revision 7.0.9 changed the
answer to *does a moving swing read, or does it just slide* without its
being re-judged since.

**Three of the nine rows in `CHANGE-BRIEF.md` §9 are open, and they are
listed as open** rather than covered by the author's closing *都没问题* — a
blanket *it's all fine* is not an answer to a question nobody asked out
loud, and promoting one into an answer is exactly how the stale sentences
below got started.

### On the reference the phase table was measured against

The assignment says *measure your reference, write the phase table*. The
reference here is **inside the game**, and it is named in
`CHANGE-BRIEF.md` §6: the spike trap's own `FIRE_SECONDS = 0.18 s` and its
0.40 s warning window, both read out of `spike_trap.gd`. The swing's active
window is **0.133 s, deliberately narrower than the trap's**, so you cannot
trade with a trap; its startup is **0.200 s, half the trap's warning**, long
enough to read and short enough not to feel broken; and the whole 0.600 s
fits inside the trap's 1.40 s cycle with room to walk out.

**That is a measured reference and it is not filmed motion.** No video or
animation outside this project was measured frame by frame. The distinction
is recorded here rather than left for a reviewer to assume either way.

---

## Eleven sentences that outlived the facts they stated

Each was true when written and false afterwards, and each was found by
something other than a test:

1. `test_input_map.gd` printed a hard-coded check count of 5 while running 7.
2. `build_anim_strips.py` printed *"every other frame is identical to the one
   before it"* — true of a frame clip, false the moment a rotation track was
   added. It counts the frames now.
3. A strip caption said table 10 had *"the same pixels as table 6"* — true of
   one capture, not of the table it claimed to describe.
4. The blade's length, 16, was written in the generator, in the scene's
   `offset` and in the test's `BLADE_PX`, with nothing comparing them.
   `check_sword_reach.py` compares all three now — **and caught
   `TORSO_FRONT` wrong on its first run.**
5. `build_anim_strips.py` captioned the run strip *"the cycle is 0.250 s"*.
   It reads `length` out of `player.tres` now.

A sixth belongs with them: a patch script once **reported RESET as having
nine tracks while the engine saw seven**, because it appended them outside
the `sub_resource` and then counted the text it had just written. *A report
that reads the same wrong text it wrote is not a check.* The read-back caught
it, by asking the engine.

**The seventh is a different kind, and the worst of them.** Revision 7.0.6 §4
stated that showing the legs during a moving swing *"would mean two clips at
once, which means an `AnimationTree`"*. That was never measured; it was
reasoned, written into a design document as a cost, accepted by the author,
and quoted back for a day as settled. It is false — the rule is one authority
per **node**, so a second `AnimationPlayer` over a disjoint set of nodes
breaks nothing — and revision 7.0.9 fixed the slide it had excused. **A
limitation accepted on an unexamined claim looks exactly like a measurement
once it is in a table.**

**The eighth was found while reading a file to change something else.**
`test_swing_edges.gd` §D ended with a NOTE saying a moving swing slides,
which revision 7.0.9 had made false the day before; the note survived the
revision that falsified it because nothing reads a NOTE. Revision 7.0.10
corrected it.

**The ninth is in this report, and its subject is this list.** The paragraph
in §9 above that names which HUMAN rows are outstanding went on naming drift
within the cells after the author had answered it. A list of open questions
is a sentence like any other, it goes stale the same way, and **nothing in
this repository reads one.**

**The tenth and eleventh both came from building the film**, which is worth
noticing: the film's job is to explain what was built, and explaining it is
what found them.

**Ten.** `scripts/encode_captures.py` carried a hard-coded tuple of take
letters — `a b c d p r t w`, the union of four earlier films' takes.
Assignment 7's takes are `c`, `s` and `m`. It encoded `c`, printed "no frames"
for seven letters nobody had asked about, and **silently did not encode `s` or
`m` at all.** The exit code was right; the output was noise, so the two
missing takes were easy to miss. It discovers takes from the render root now.
*This is the same sentence as number one in the list above, in a different
file, four weeks later.*

**Eleven.** The film's narration said the sword's strike was *"five times the
speed of the wind-up"*. It is 2.25 times the wind-up's average and 7.5 times
its slowest segment; "five" came from comparing against only the wind-up's
first segment and rounding. **The figure was not computed for the film — it
was copied out of `CHANGE-BRIEF.md` revision 7.0.2 §4**, which had been
carrying it since 2026-11-18. Writing `FACTCHECK.md`'s row for it is what
found it, which is the entire argument for writing a FACTCHECK: the file
exists to make someone recompute every number instead of trusting the
document it came from. The narration and the brief both say the two true
ratios now.

The count is eleven and **none of the eleven was found by a test**, which is
the one sentence in this report that has not needed correcting.

---

## The evidence table

| Claim | Established by | Where |
|---|---|---|
| every track resolves to a real node and property | read-back | `test_player_clips.gd` |
| the cycle's length, step, loop mode, seam | read-back | same |
| the legs are exact antiphase, 52° apart at contact | read-back | same |
| the swing's phase boundaries | read-back + edge test | `test_swing_clip.gd`, `test_swing_edges.gd` |
| the arc travels one way, finishes low, and the hilt travels | read-back | `test_swing_clip.gd` |
| the window opens 0.2000 and closes 0.3333 | edge test, traced | `test_swing_edges.gd` §A |
| interrupts per phase | edge test, 9 cases | §B |
| the swing works in the air and keeps its facing | edge test | §C |
| movement during a swing, and what is still committed | edge test | §D |
| **a jump mid-swing leaves the floor** | edge test, 3 phases | §E |
| **and does not touch the swing’s clock** | **two full traces compared frame by frame** | §E |
| the right clip in each state | structure test | `test_player_states.gd` |
| the states A7 did not touch did not move | pin | `pin_player_states.gd` |
| **the clocks' offset, in frames and seconds** | **measurement** | `measure_clocks.gd`, `evidence/a7/clocks.txt` |
| every assertion can fail | 5 + 2 mutations | `evidence/a7/mutations.txt` |
| a fresh cache changes nothing | M4 | same |
| what a windowed run actually draws | frame strips | `captures/swing/r1–r4`, `captures/run/r1` |
| **whether any of it reads** | **the author, in play** | `TUNING.md` |


---

# Assignment 9 — the guard's behaviour tree

**Source revision:** the commit this file is in · **Godot**
4.7.2.stable.official `ed1daf0bf` · **Renderer** Forward+ (Vulkan 1.4.357,
NVIDIA GeForce RTX 5080 Laptop GPU) · **OS** Windows 11 ·
**Physics tick** 60

Every row is a recorded run through `scripts/run-test.sh`. Nothing is marked
done that has not been run.

## 1. Baseline, and the same suites after

Assignment 9 asks for every earlier test before and after, with pinned rate
and counts. Both columns are real runs; the "before" column was taken at the
start of this assignment, before the brief was committed.

| Suite | fps | Before | After | Δ |
|---|---|---|---|---|
| `test_player_clips.gd` | 60 | 82 / 0 | **82 / 0** | — |
| `test_swing_clip.gd` | 60 | 79 / 0 | **79 / 0** | — |
| `test_player_states.gd` | 60 | 26 / 0 | **26 / 0** | — |
| `test_swing_edges.gd` | 60 | 60 / 0 | **60 / 0** | — |
| `pin_player_states.gd` | 60 | 15 / 0 | **15 / 0** | — |
| `test_input_map.gd` | 60 | 13 / 0 | **17 / 0** | **+4, predicted** |
| `measure_clocks.gd` | 60 | 5 / 0 | **5 / 0** | — |
| `test_materials.gd` | 60 | 48 / 0 | **48 / 0** | — |
| `test_hit_burst_config.gd` | 60 | 80 / 0 | **80 / 0** | — |
| `test_hit_burst_state.gd` | 60 | 22 / 0 | **22 / 0** | — |
| `test_dungeon_motes_config.gd` | 60 | 39 / 0 | **39 / 0** | — |
| `test_dungeon_motes_state.gd` | 60 | 19 / 0 | **19 / 0** | — |
| `test_step_dust_config.gd` | 60 | 63 / 0 | **63 / 0** | — |
| `test_trap_warning.gd` | 30 · 60 · 144 | 22 / 0 each | **22 / 0 each** | — |
| `test_trap_shader_driver.gd` | 30 · 60 · 144 | 24 / 0 each | **24 / 0 each** | — |
| `test_step_dust_state.gd` | 30 · 60 · 144 | 26 / 0 each | **26 / 0 each** | — |
| **`test_guard_bt.gd`** | 60 | — | **29 / 0** | **new** |

**`test_input_map.gd` 13 → 17 is the crossing `CHANGE-BRIEF.md` §4.2
predicted**, and it is four checks rather than one: the new
`toggle_ai_debug` action, F10 pressed and released through
`Input.parse_input_event`, and a new assertion that the map's non-`ui_`
actions are **exactly** the five expected. The file previously held a list,
and a list is not a count — every check in it passed while the map carried a
sixth action nobody meant to ship.

**584 checks at 60 fps, 0 failures**; 728 results counting the 30 and 144
reruns.

## 2. The technique, rule by rule

`./scripts/run-test.sh test_guard_bt.gd 60 240` — **38 checks, 0 failures**.
Twenty-nine of them on the day the tree was built; section G's nine were
added while the film was being made, and three of those nine FAILED on the
code as committed. See "Section G" below.
One section per observable rule in `CHANGE-BRIEF.md` §4.1.

| § | Rule | Checks | What the output says |
|---|---|---|---|
| A | **R1** patrol | 4 | stays in 126.4 – 238.4 against posts at 128 / 240; covers 112.0 px of 112.0; 4 turns in 10 s; never sees the parked player |
| A | **R7** re-entry from the root | 2 | **597 traces, 597 of them begin at `root`**; 100 decisions in 600 frames = 1 in 6 |
| A | **R8** determinism | 3 | two runs in one process: same x to 4 dp (129.2000), same decision count (100), same final trace |
| B | **R2** sight is a facing cone | 4 | seen at 71 px in front, not at 73 px, **not at 71 px behind** |
| C | **R3** strike window and cooldown | 3 | 35 on-frames across 5 windows; 5 windows in 4 s at a 0.800 s cooldown |
| D | **R4** the trap branch outranks the chase | 3 | 36 warning/firing frames; held from one decision tick after arming; **and `PlayerInSight` was SUCCESS throughout**, so this is priority and not absence |
| E | **R5** damage | 5 | trap 3 → 2; **swing 3 → 0** through a real `attack` press; a dead guard makes no further decisions and does not move |
| F | **R6** what it writes | 5 | strike off: player health 5 → 5, no trap state or `warn_amount` moved, 52 decisions taken, player in strike range throughout. Strike on: 5 → 0 and nothing else |

**R2's three cases are one assertion in three parts.** 71 px alone passes
with `position` instead of `global_position` — H2 in the brief. The behind
case is what revision 9.0.1 added, and a radius would have passed it.

## 3. The price

`./scripts/run-test.sh cost_behaviour_tree.gd 60 300`, **three times, in
three fresh processes**. Empty-scene control, 60 warm-up frames, 300 timed
frames, debug view off. Assignment 6's method exactly.

| Run | control, 0 guards | 8 guards | difference | per agent | **per agent per decision tick** |
|---|---|---|---|---|---|
| 1 | 135.8 µs/frame | 224.7 | 88.8 | 11.1 | **0.0083 ms** |
| 2 | 131.1 | 221.3 | 90.1 | 11.3 | **0.0084 ms** |
| 3 | 135.5 | 227.8 | 92.3 | 11.5 | **0.0087 ms** |

**Budget (`CHANGE-BRIEF.md` §4.4): ≤ 0.1000 ms. Measured 0.0083 – 0.0087 ms,
about twelve times under.** Decision ticks counted: 400 in each run, which is
8 agents × 300 frames ÷ 6 exactly — so all eight are on the 1-in-6 clock and
none of them drifted.

### Re-measured after `_face()`, and the honest finding is a null result

`guard.gd` gained `_face()` while the film was being made — two property
writes per physics frame per guard, which can only cost time. Three more
fresh runs, same method, recorded in `evidence/a9/cost.txt`:

| Run | control, 0 guards | 8 guards | difference | per agent | **per agent per decision tick** |
|---|---|---|---|---|---|
| 4 | 109.3 µs/frame | 188.3 | 79.0 | 9.9 | **0.0074 ms** |
| 5 | 100.7 | 180.3 | 79.6 | 9.9 | **0.0075 ms** |
| 6 | 109.4 | 183.8 | 74.4 | 9.3 | **0.0070 ms** |

**The three runs after the change are all FASTER than the three before it.**
That cannot be what the change did. What it means is that the run-to-run
spread of this instrument — **0.0070 to 0.0087 ms across six runs, a 24%
band** — is wider than two property writes per frame, so the change is below
its resolution.

Two things follow and both are stated rather than quietly adopted:

- **the figure to quote is the range, 0.0070 – 0.0087 ms**, not the lowest
  reading in it. `README.md`, `teach/REPORT.md` and the film's card B14 all
  print both columns for that reason;
- **the control is where the variance lives.** It moved 100.7 to 135.8 µs
  across the six — more than the whole guard cost it is subtracted from.
  A quieter machine would narrow the band; a profiler would remove the need
  for the subtraction entirely, and `CHANGE-BRIEF.md` §4.4's method is the
  one Assignment 6 established, so it is kept and its limit is named.

**What this figure is not.** It is wall time around `process_frame` with and
without the guards, so it includes their `move_and_slide`, their gravity and
their area updates — everything a guard costs, not the tree alone. It is an
**over-estimate** of the tree. A profiler would separate them; a headless run
cannot, and the script says so in its own output.

## 4. The exercise checks, on both projects

| Check | `teach/solution` | `teach/starter` | `SCRIPT ERROR` lines in the starter log |
|---|---|---|---|
| `test_e1_composites.gd` | **5 / 0 — PASS** | **5 / 4 — FAIL** | **0** |
| `test_e2_condition.gd` | **4 / 0 — PASS** | **4 / 1 — FAIL** | **0** |
| `test_e3_priority.gd` | **4 / 0 — PASS** | **4 / 1 — FAIL** | **0** |

Logs: `logs/solution_*_60fps.log` and `logs/starter_*_60fps.log`. The wrapper
names the log after the project for exactly this reason — a shared name would
let the second run overwrite the first, and the pair is the evidence.

**Each starter failure is its own exercise's:**

```
starter test_e1_composites
  FAIL  a Sequence stops at its failed condition: KeepClear never ran
  FAIL  a Selector stops before Patrol only when a branch above it answered
  FAIL  a Selector stops at the branch that answered: Patrol never ran while
        the hazard was live
  FAIL  and the agent stood still, one decision tick after it armed

starter test_e2_condition
  FAIL  TargetInSight on a target 71 px in front: SUCCESS

starter test_e3_priority
  FAIL  on all 16 decisions where the agent saw a live hazard ahead, the
        chase branch never ran (16 did)
```

## 5. Inspect-and-revise, driven by an observation

Assignment 9 asks for at least one cycle driven by something seen rather than
something asserted. There were four. These two were driven by output.

**`teach/solution` failed its own exercise 3.** Branch order correct, and
`and the agent is unhurt: 1 of 3 health`. The hazard cycles, and during its
0.60 s cooldown nothing is live, so the agent advanced 33 px onto the plate
and then **held position on the spikes** when it re-armed. The branch was in
the right place and the action inside it was wrong, and those look identical
from outside. `HoldPosition` became `KeepClear` in **both** the teaching
agent and the game's guard, and it reads the trap's own collision shape for
the clear width rather than copying the number.

**A check failed on the starter with a message about the wrong file.**
`test_e2_condition.gd` counted "`MoveToTarget` is in the trace" as seeing,
which is true on a pristine starter whatever the condition answers, because
the stubbed Selector runs every child. A learner who had not yet done E1
would have been sent to the sight code to fix a composite. It reads the
condition's own published answer now.

## 6. HUMAN CHECKS

No headless run establishes any of these.

| Check | Status |
|---|---|
| **The debug view shows the decision the tests assert** | **not yet** — `F10` in play |
| **The guard reads as a guard, not a thing on rails** | **not yet** |
| **The kite-across-a-trap moment happens in play** | **not yet** — the tests prove the rule; only playing shows whether it is a *moment* |
| **The tutorial works from a fresh clone, followed exactly** | **not done** — `teach/REPORT.md` §3 carries the form it would be recorded in |
| **A real learner works an exercise** | **not done, and not planned.** Assignment 9 allows this and requires the consequence: every effectiveness claim in `teach/REPORT.md` is labelled **predicted** |

## 7. One thing that now fails, and should

```
./art godot-gamedev --check <A7's reel> --game godot
  → Godot gamedev evidence FAIL: Inventory coverage mismatch
```

Assignment 7's film ledger inventories `godot/`, and this assignment added
eleven files to it. **That is correct behaviour**: the ledger describes the
repository at tag `a7`, and a reviewer verifying that film clones that tag.
Verified rather than assumed:

```
git clone --branch a7 --single-branch . /tmp/verify-a7
godot --headless --path /tmp/verify-a7/godot --import
./art godot-gamedev --check /tmp/verify-a7/youtube/...animation-gamedev
  → PASS, 6 code_result_pairs, exit 0
```

`tools/check_reel_tracked.py` reports **OK for all four reels** at this
revision, which is the different question of whether a file a ledger hashes
is actually tracked by git.

## 8. A fourth inspect-and-revise, after the author's prose landed

`test_e1_composites.gd` asserted that a node named `HoldPosition` never ran.
That node had been renamed `KeepClear` in §5's fix. The comparison never
matched, so the assertion **passed on both projects while measuring
nothing** — E1 reported 3 starter failures where the truth was 4.

Found by the author writing the learner-facing message for that assertion,
which made it necessary to check what it observed.

```
before   starter test_e1_composites   5 checks, 3 failures
after    starter test_e1_composites   5 checks, 4 failures
         solution test_e1_composites  5 checks, 0 failures
```

All six teaching runs re-verified at 60 fps after this fix and after the
`Agent` → `Guard` rename, `SCRIPT ERROR` 0 in all three starter logs.

---

## Section G — the assertions that were missing, and what they found

Added while the film was being made, because the Show segment runs with the
debug view on and `guard_debug.gd` was therefore the first file to read.
Nine checks. **Three of them failed on the code as committed.**

### What was wrong

**1. The guard's strike box never mirrored.** `guard.tscn` gives `Attack` a
`position` of `(10, -2)` — east — and nothing in `guard.gd` ever touched it.
A guard facing west opened its window on the correct tick, for the correct
duration, over empty floor behind the player.

**2. The overlay drew that box on the other side.** `guard_debug.gd` drew it
at `attack.position * Vector2(signf(facing), 1)`, mirrored. So the debug
view this assignment requires was drawing a hitbox that did not exist.

**3. The sight cone's outline never mirrored at all.** The filled half-disc
scaled its points by `facing`; the `draw_arc` beneath it was hard-coded
`-PI/2 .. PI/2`. A west-facing guard drew a shaded cone west and its red
outline east. **Found by looking at evidence card B12 at full size**, after
checks 1 and 2 were already fixed.

**4. And the fix for 1 broke 2 again, for one commit.** `guard.gd` started
mirroring `Attack.position` in `_face()` while `guard_debug.gd` was still
mirroring it too. Two mirrors are an identity, so the overlay went back to
drawing the box on the wrong side — inverted by its own repair, with
section G passing throughout, because section G asserts the Area2D and had
nothing to say about the drawing.

### Why twenty-nine checks could not see any of it

**Every strike assertion in this file pinned `guard.facing = 1` first.**
Section C does it three times inside its own loop. So the suite agreed about
a window that no west-facing guard had ever opened. Measured before the fix:

```
PASS  R3 the guard faced west and still opened a window   [7 windows, facing -1]
FAIL  R3 the window is on the side the guard faces        [49 open frames had Attack on the wrong side]
FAIL  R3 a player on that side takes the damage           [5 -> 5]
```

And the two drawing defects were invisible to any test because **both
geometry decisions lived inside `_draw`**. They are functions now —
`cone_arc_angles(facing)` and `strike_rect()` — which is the whole repair:
a geometry decision inside `_draw` is a geometry decision nothing can
assert.

### After

```
PASS  R3 the guard faced west and still opened a window   [5 windows, facing -1]
PASS  R3 the window is on the side the guard faces        [0 open frames had Attack on the wrong side]
PASS  R3 a player on that side takes the damage           [5 -> 0]
PASS  the sight arc's outline points the way a guard facing +1 does   [arc -1.57..1.57 rad, midpoint x 1.00]
PASS  and it spans half a turn, like the filled cone                  [facing +1, 3.142 rad]
PASS  the sight arc's outline points the way a guard facing -1 does   [arc 1.57..4.71 rad, midpoint x -1.00]
PASS  and it spans half a turn, like the filled cone                  [facing -1, 3.142 rad]
PASS  the overlay drew a strike box while the window was open         [21 frames]
PASS  and the box it drew contains the Area2D it claims to show       [0 of 21 drawn frames were on the wrong side]

38 checks, 0 failures
```

### The sprite had the same defect, wearing presentation clothes

`tools/make_guard_sprite.py` puts the single red eye at x 11 and its own
comment says *"facing right"*. Nothing flipped it, so a guard walking west
looked east. `_face()` sets `flip_h` as well, in the same two lines, for the
same reason — and because *does it read as a guard* is a HUMAN row in §6
that a 4K film would otherwise have failed on camera.

### A check that failed for the wrong reason, within ten minutes

The first version of "the overlay drew a strike box" reused the scene
section G had just finished with — where the loop had taken the player from
5 health to 0. A dead player is not in sight, the fight branch is never
reached, no window opens, and the check reported `no open window in 2 s`
about a guard behaving perfectly. **A fresh scene per scenario is the rule
stated at the top of this very file**, and the check added to catch a
presentation bug broke it immediately. It gets its own room now.

### What it cost

All four 4K takes had already been rendered, encoded, hashed into
`coverage.json` and committed. They showed an overlay that no longer exists,
so **2899 frames were recorded again**. That is the price of a visual defect
in a film whose subject is the visualisation, and it is still cheaper than
shipping it.

---

## The baseline, re-run after the guard changed

`guard.gd` gained `_face()` and `guard_debug.gd` gained two geometry
functions while the film was being made, and `main.tscn` instances the
guard — so every earlier suite was re-run rather than assumed. Godot
**4.7.2.stable.official** `ed1daf0bf`, Forward+, Windows 11, through
`./scripts/run-test.sh` at each suite's pinned rate.

| Suite | Rate | Checks | Failures |
|---|---|---|---|
| `test_player_clips.gd` | 60 | 82 | 0 |
| `test_swing_clip.gd` | 60 | 79 | 0 |
| `test_player_states.gd` | 60 | 26 | 0 |
| `test_input_map.gd` | 60 | 17 | 0 |
| `test_trap_warning.gd` | 60 | 22 | 0 |
| `test_step_dust_state.gd` | 30 / 60 / 144 | 26 each | 0 |
| `test_guard_bt.gd` | 60 | **38** | 0 |

**593 checks, 0 failures.** The guard suite is the only count that moved —
29 → 38 — and §"Section G" above says what the nine new ones found.

`python -I tools/check_claude_refs.py`: **61 assertions (26 by line, 35 by
name), 0 problems**, re-run after the line endings of three `godot/` files
were restored to LF. `python -I tools/check_reel_tracked.py`: **OK** for
all five reels.

### The inspect-and-revise cycle Assignment 9 asks for

> *"Include at least one inspect-and-revise cycle driven by an
> observation: a check message the learner misread, or a decision the
> debug view showed was wrong."*

**The debug view showed a decision wrong, twice, and neither was found by a
check.**

1. Reading `guard_debug.gd` in order to film it showed the strike box being
   drawn mirrored while the `Area2D` behind it never moved. The suite had
   twenty-nine checks about that window and every one of them pinned
   `guard.facing = 1` first.
2. **Looking at evidence card B12 at full size** showed the sight cone's
   outline on the opposite side of the guard from its own fill.

The revision is not the two-line arithmetic. Both geometry decisions came
out of `_draw` and became functions — `cone_arc_angles(facing)` and
`strike_rect()` — so that section G can assert them, and the sprite gained
`flip_h` in the same pass because a guard whose eye points east while it
walks west fails a HUMAN row in §6 on camera. All four 4K takes were
recorded again afterwards, because the committed footage showed an overlay
that no longer existed.

A third cycle came from the film's own quality gate: the compositor's frame
sampler refused the master with *"content fills only 23% of the safe
area"*, which traced to a beat whose props were invented rather than read
off the component. `FRICTIONAL.md` has that one, and the two numbers on
that card that were also wrong while nobody could read them.

## The fresh clone

Assignment 9 §5: *"Clone the a9 tag into a fresh folder. Import each
project once."* Run against `fd64aa0`, the commit the tag will point at
once `SUBMISSION.md` carries the film's URL.

```bash
git clone --no-hardlinks . <empty folder>
godot --headless --path godot --import          # 0 error lines
godot --headless --path teach/solution --import
godot --headless --path teach/starter  --import
```

| In the clone | Result |
|---|---|
| `test_guard_bt.gd` at 60 | **38 checks, 0 failures** |
| `test_e1_composites.gd` · solution | **5 checks, 0 failures** |
| `test_e2_condition.gd` · solution | **4 checks, 0 failures** |
| `test_e3_priority.gd` · solution | **4 checks, 0 failures** |
| `test_e1_composites.gd` · starter | **5 checks, 4 failures** |
| `test_e2_condition.gd` · starter | **4 checks, 1 failure** |
| `test_e3_priority.gd` · starter | **4 checks, 1 failure** |
| `SCRIPT ERROR` in the three starter logs | **0, 0, 0** |
| `./art godot-waikthrough --check` | **PASS**, 13 implemented, 5 planned, 13 intervals |

**And the hash reproduced.** `scripts/build_source_snapshot.py` rebuilt in
the clone gives
`293eadab2eb4944711c7f57d2c0771655deb9953beadaa5d8b46efb9bad446a6`, which
is byte for byte the `build_id` committed in `coverage.json`.

That line is the point of the whole exercise. **This check has failed
twice in this repository's history and both times it was line endings** —
`git status` clean, `git diff` empty, and a clone whose bytes differed
from the machine the film was built on. It was worth re-running today
because seven files flipped LF → CRLF this week and three of them are in
the snapshot; they were restored before this commit and the clone proves
it rather than the working tree asserting it.

**What the clone cannot establish**, and is listed as open in §6: whether
the tutorial works when a person follows it from here. That is the
fresh-clone *walkthrough*, a HUMAN row, and it is not done.

---

# Assignment 10 — the finished game, the export, and the clean clone

| | |
|---|---|
| Revision | `454533d` plus this commit. The game source is unchanged from the commit the figures below were measured on |
| Engine | Godot **4.7.2.stable.official** `ed1daf0bf` |
| Renderer | **Forward+**, Vulkan 1.4.357 |
| Device | NVIDIA GeForce RTX 5080 Laptop GPU |
| OS | Windows 11 Home China 10.0.26300 |
| Date | **2026-12-19** |

Every figure below was produced today, by running the thing it describes.
Rows marked **OPEN** were not done and say so.

## A10-1 · Clean clone

```bash
git clone --branch a10 <repo> ../a10-check
cd ../a10-check
godot --headless --path godot --import
git status --short
```

| | |
|---|---|
| Import | **zero errors.** One warning, and it is the known one: `UID duplicate detected between res://previews/swing_preview.tscn and res://previews/swing_move_preview.tscn`. Both are A6 preview scenes, which `CLAUDE.md` puts out of scope for an agent, and both are excluded from the export. It is in `README.md`'s *Known limitations* rather than fixed |
| `git status --short` | **empty.** Every generated file — all 91 `.uid` — is committed. `CHANGE-BRIEF.md` §6 predicted exactly this on 2026-11-28 |
| Game suites in the clone | **4,605 assertions across 33 suites, 0 failures**, at 60 and at 30 and 144 for the sixteen that move something |
| `check_assets_3d.gd` | **ALL CHECKS PASSED**, 12 measurements |
| Main scene | `--quit-after 120`, **exit 0, no error line of any kind** |
| Godot version string in the clone | `Godot Engine v4.7.2.stable.official.ed1daf0bf` |

### What the clean clone found, which nothing else could have

**A clean clone needs THREE imports and the README documented one.**

`teach/solution` and `teach/starter` are separate Godot projects with their
own `.godot/` caches, and GDScript resolves `class_name` out of that cache.
In a fresh clone, with only `godot/` imported, all six exercise checks died
like this:

```
SCRIPT ERROR: Parse Error: Could not find type "Guard" in the current scope.
   at: GDScript::reload (res://tests/test_e1_composites.gd:81)
ERROR: Failed to load script "res://tests/test_e1_composites.gd" with error "Parse error".
```

**That is the one way a starter check is not allowed to fail.** A9's own rule
is that every exercise check must FAIL ON AN ASSERTION on the starter,
because a starter that crashes teaches nothing about the exercise — and in a
clean clone every one of them was crashing instead.

Nothing in the repository was wrong. **The instructions were**, and the only
way to find that was to clone into an empty folder and follow them. The
README now says:

```bash
godot --headless --path godot --import
godot --headless --path teach/solution --import
godot --headless --path teach/starter  --import
```

## A10-2 · The teaching package, in the clone, after the three imports

| Check | `teach/solution` | `teach/starter` | disagrees? |
|---|---|---|---|
| `test_e1_composites.gd` | **5 checks, 0 failures** | **5 checks, 4 failures** | yes |
| `test_e2_condition.gd` | **4 checks, 0 failures** | **4 checks, 1 failure** | yes |
| `test_e3_priority.gd` | **4 checks, 0 failures** | **4 checks, 1 failure** | yes |

**Every starter failure is an assertion.** E2's reads
*"TargetInSight on a target 71 px in front: SUCCESS"*, which is the bug the
exercise is about, printed in the words the author wrote for it.

> **One cosmetic finding.** Six files under `logs/` are committed as A9
> evidence and are rewritten by running the teach checks, so `git status
> --short` is empty after the import and shows six modified logs after step
> A10-2. The `.uid` claim above is about the import, which is what the
> assignment asks.

## A10-3 · The renderer

**Forward+, and it did not change.** `pitch/PROJECT-BRIEF.md` §6 decided it
before this assignment existed and `CHANGE-BRIEF.md` §4 restated the cost: a
reviewer downloads and runs an `.exe` instead of clicking a link.

Because there was no switch, there is no re-run of every earlier suite and
every earlier look check to report — **that row of the assignment's table is
satisfied by the switch not happening**, and `project.godot:15` has said
`Forward Plus` in every commit of this repository.

`GDD.md` §10 said **GL Compatibility** from 2026-10-17 until today. That was
the only document in the project that disagreed, and it was the only one not
under version control here. §0.4 corrects it in place.

## A10-4 · The game-AI element in the finished game

| | |
|---|---|
| Where it works now | four bosses and fifteen minions across four floors, plus `test_guard_bt.gd`'s own hand-built room |
| The tree | **one tree, unchanged in shape across all four floors.** `test_guard_bt.gd` is **53 checks and unedited** across the four runs that added `FireVolley`, `CastPillar`, the strike chain and the volley burst |
| Three verbs, three **disjoint** bands | `away ≤ strike_px` · `strike_px < away ≤ volley_px` · `volley_px < away ≤ pillar_px`. The disjointness is the guarantee; the child order is how a person reads it |
| Hysteresis | `SIGHT_PX` acquires, `+ SIGHT_BAND` releases. **12 px is derived**, from the 0.100 s decision tick and the player's 96 px/s, so it transfers to any radius — floor three's boss sees 280 px and uses the same band |
| Read-only state the tests read | `bt_trace`, `bt_status`, `decisions`, `health`, `facing`, `global_position`. **No test calls a decision function**, which is the A5 trap this course names |
| Time mode | `--fixed-fps 60`, decisions counted in physics frames. The four suites that move a projectile also run at **30 and 144** |
| Cost | **0.0062 – 0.0072 ms per agent per decision tick**, three fresh processes, against a 0.1000 ms budget. `PERFORMANCE.md` §1 |

### The audits — the cases the tests do not cover

Three, all in the style of Module 14's `audit/` scripts: **they print numbers
and assert nothing.**

| Audit | What it found |
|---|---|
| `audit_sight_boundary.gd` | §6's prediction was **half wrong**. A player held *still* at the boundary produced **0 branch changes at all 51 distances** — a hard threshold fed a constant answers the same way every tick. Oscillating ±2 px at 4 Hz: **104** branch changes before the band, **7** after, and the 7 are one legitimate acquisition each |
| `audit_jump_reach.gd` | step up **39 px**, level gap **58**, rising gap **44**, falling gap **70**. The arithmetic says the apex is 37.56 px; the body is a 10 × 28 box whose feet catch a lip. **Its own first version was broken and said so** — it pressed jump 24 frames into the run-up, landed back on the ledge it started from, and reported a 10 px gap for a jump that covers 58 |
| `audit_swing_reach.gd` | the drawn blade tip goes to **+38.6 px** and the hitbox stops at **+35** — 3.6 px short, deliberately |

**And one audit that is a test section, because the rule it checks has to
fail a build.** `test_floors.gd` **J** stands the player west of each floor's
ledges, holds right, jumps when x stops advancing, and asserts they come out
the east side. It exists because four floors shipped that a player could not
cross while 82 assertions passed.

| | |
|---|---|
| **HUMAN CHECK — play against it** | **DONE, and it is the strongest evidence in this report.** The author played every one of the twenty-five runs as it shipped. **Five faults were found that way and none of them by a check**: the sword that only hit eastward, two bugs that existed only in a window, an opening conversation that explained nothing, **three floors nobody could walk across**, and a step standing on floor two's spikes. Each is in `FRICTIONAL.md` with its commit, and each instruction is quoted verbatim at the head of its `CHANGE-BRIEF.md` revision |
| **OPEN** | standing at the exact edge of a boss's sight and reappearing while it searches — the scripted version of that is `audit_sight_boundary.gd`; the played version is not recorded |

## A10-5 · Export

| | |
|---|---|
| Target, renderer | **Windows Desktop, Forward+** |
| Preset | `godot/export_presets.cfg`, committed. `exclude_filter = tests/*, tools/*, previews/*, scenes/*, *.md` |
| Credentials | **none.** `.godot/export_credentials.cfg` is gitignored and does not exist; no field in the preset carries an identity, a certificate path or a password |
| `--export-pack` | **succeeded.** `build/pack/game.zip`, 945,994 bytes on disk, **326 entries, 1,011,540 bytes uncompressed** |
| `--export-release` | **failed, and the error is kept** at `evidence/a10/export-release.log` |
| **State claimed** | **SOURCE-READY, not export-ready** |

### The pack listing, inspected

Full listing at `evidence/a10/export-pack-listing.txt`.

**What must not ship, and does not:**

| pattern | entries |
|---|---|
| `tests/` | **0** |
| `tools/` | **0** |
| `previews/` | **0** |
| `scenes/` | **0** |
| `*.md`, `*.py`, `export_presets`, anything matching `credential` | **0** each |

**What must ship, and does:** every `.gdc`, every `.scn`/`.res` the game
loads, the five `.gdshader` files, the music bed and all four sound effects,
every sprite and texture, the four `FloorSpec` resources, the four weapon
resources, `project.binary`.

**What ships that a reader should know about.** `export_filter` is
`all_resources`, so `assets/models/*.glb` ship **whether or not a scene
instances them** — about half the pack's uncompressed bytes. `torch.glb` is
loaded, by `menu.tscn`'s title relic. `slime.glb` and `spike_trap.glb` are
**not loaded by anything in the shipped build**, because their only consumer
is the excluded showcase scene. That is a known cost, written down rather
than discovered by a reader.

### The release error, verbatim

```
ERROR: Cannot export project with preset "Windows Desktop" due to configuration errors:
在预期路径处未找到导出模板：
C:/Users/Zztian/AppData/Roaming/Godot/export_templates/4.7.2.stable/windows_debug_x86_64.exe
在预期路径处未找到导出模板：
C:/Users/Zztian/AppData/Roaming/Godot/export_templates/4.7.2.stable/windows_release_x86_64.exe
ERROR: Project export for preset "Windows Desktop" failed.
```

Exit code **1**, and `build/win/` is empty afterwards. §4 of
`CHANGE-BRIEF.md`, written 2026-11-28, predicted both commands' outcomes
exactly:

> *"`--export-pack` … **succeeds** — a pack needs no templates. …
> `--export-release` … **fails**, naming the missing `4.7.2.stable`
> templates. The error is kept and quoted as the evidence for
> *source-ready*."*

| | |
|---|---|
| **OPEN** | there is **no exported build**, so nothing here shows the game runs outside the editor binary. Installing 1.3 GB of templates is the author's call and `CHANGE-BRIEF.md` §8 has listed it as the author's since 2026-11-28 |

## A10-6 · Persistence

| Case | Result | Where |
|---|---|---|
| Round trip | best clear, roster, weapon id and weapon tier all survive a write and a fresh read | `test_save_rules.gd`, `test_upgrade.gd` F |
| Missing file | best = null, playable, the first clear writes it | `test_save_rules.gd` |
| Corrupt file | warn, best = null, **not overwritten** until a new best is set | `test_save_rules.gd` |
| **Newer `version`** | warn, best = null in memory, **never written**. `NEW GAME` on an older build erases nothing and says so | `test_save_rules.gd`, `test_menu.gd` E |
| Unwritable | warn, keep playing, keep the in-memory best | `test_save_rules.gd` |
| Temp file then rename | `…json.tmp` → `DirAccess.rename_absolute` | `save_file.gd` |
| **The real `user://` is untouched by tests** | every suite injects its own path; `test_save_rules.gd` asserts the real save folder is unchanged | §3 rule 5 |
| Additive fields at version 1 | `rescued`, `weapon`, `weapon_tier` are **absent from the file when empty**, so a file this build writes before any of them is set is byte-identical to one an older build would have written | `test_upgrade.gd` G reads the file's own text |

**24 checks in `test_save_rules.gd`, 0 failures**, plus the save rules
exercised by `test_menu.gd` (55), `test_shrine.gd` (84) and `test_upgrade.gd`
(153).

| | |
|---|---|
| **The Windows backstop** | `CHANGE-BRIEF.md` §3 said the course's `HOME` trick does nothing on Windows, that the equivalent is `APPDATA`, and that **the brief would not assume it works**. It was never verified, and the primary defence — the injectable path — carried the whole load instead. That is the design working as written, and the unverified backstop is recorded here rather than claimed |
| **HUMAN CHECK — quit, relaunch, confirm** | **DONE.** On 2026-12-11 the author reported the hall already populated on launch and the dialogue on its second-visit branch. That was the save layer working: `the_lost_save.json` held `rescued: [0]` from a clear at 03:54 that morning. It is recorded as a non-defect in `CHANGE-BRIEF.md` §9.0.12, with the file's contents quoted |

## A10-7 · The menu

| | |
|---|---|
| Keyboard alone | **start, play, pause and quit**, no mouse. `test_menu.gd` A, B, C |
| Focus set when the scene starts | **and which button is the save's answer, not a constant** — CONTINUE when there is something to continue, NEW GAME when the file is untouched. A title screen that opens with CONTINUE focused and nothing to continue teaches the wrong habit |
| The focus ring both ways | asserted downward and upward, because a ring checked one way round is a chain |
| Accessible names | all three buttons carry `accessibility_name`; `test_menu.gd` D |
| The destructive button | NEW GAME asks once in place, backs out on **ESC and on arrowing away**, and `test_menu.gd` E asserts *the file is untouched by the first press* |
| Pause | §6 predicted the guard would keep deciding through a pause. Section B is that prediction verbatim, including the unpause half |
| **OPEN — a screen reader** | never tried. Godot's support is experimental and the assignment makes it optional. What a screen reader announces for these three buttons is unknown |

## A10-8 · The whole game

| Layer | Seen working | Where |
|---|---|---|
| Generated art and sound | yes | every sprite is written by a committed script; the music bed and four sfx play |
| **Blender assets from A3** | **yes, as of today** — the torch turns on the title screen in its own `SubViewport`. `test_menu.gd` F asserts the model's `scene_file_path` ends in `torch.glb` | §A10-5 explains what the other two do |
| A GDD, and A4's 3D interaction | `GDD.md` is in the repository with §0's status pass. **The 3D interaction is the showcase scene plus the title relic**, not a 3D gameplay mechanic — this is a 2D game and `GDD.md` §10 has said so since 2026-10-17 |
| A shader and a material | `dungeon_surface`, `hint_bands`, `trap_warning` + two generated; `test_materials.gd` 48 |
| Particle effects | step dust, hit burst, dungeon motes; 223 checks across five suites |
| Animation wired to player actions | `run` is a 2D cutout rig, `swing` an 18-frame track; `test_player_clips.gd` 82 |
| The game-AI technique | §A10-4 |
| `teach/` still passes | §A10-2 |

| | |
|---|---|
| **HUMAN CHECK — one full session, launch to ending** | **DONE, 2026-12-20.** The author played the finished game from launch to ending and reported it in his own words: 「我都完整试玩过了，没有问题」 — *I have played the whole thing through, no problems.* That sentence is his and is quoted rather than paraphrased; nothing is added to it here, because a verdict an agent elaborates is a verdict an agent wrote. **What it is not is a measurement:** no floor was timed against `GDD.md` §3's fifteen to twenty-five minutes, which stays open below. The same message closed `CHANGE-BRIEF.md` §9.0.27's two items with no code change |

## A10-9 · Frame budget

`PERFORMANCE.md`, in full. In one table:

| | `a6`/`a9` | `a10` | budget |
|---|---|---|---|
| Behaviour tree, per agent per decision tick | 0.0070 – 0.0087 ms | **0.0062 – 0.0072 ms** | ≤ 0.1000 ms |
| Three particle effects, whole frame, GPU | 0.022 ms | **0.024 ms** | 0.60 ms |
| **The worst finished room, CPU** | *never measured* | **0.246 – 0.258 ms**, about **1.5 %** of a 60 fps frame | — |

## A10-10 · Pitch ledger

`README.md`, *The pitch ledger*. **Fifteen delivered, one changed, none
dropped**, against a prediction of six delivered-or-changed and ten dropped.

**The prediction's own count did not add up**: §5's prose says *"Six
delivered or changed, ten dropped"* over a table of six delivered, two
changed and eight dropped. Eight and eight. That is the fourth thing in §5
found not to survive being read.

## A10-11 · Inspect-and-revise, driven by an observation

The assignment asks for at least one. This assignment produced **five that
began with the author playing** and several that began with a number.

| Observation | What changed |
|---|---|
| *"第二层直接卡住了"* — stuck on floor two in thirty seconds | `audit_jump_reach.gd` measured 39/58/44 px; `FloorSpec.unreachable_ledges()` and `blocking_ledges()`; `test_floors.gd` **I and J**. 82 → 97 checks. **And the first budget, 32 px, failed floor one — the one room with evidence behind it — so the budget is 36** |
| *"有一个台阶把地刺挡住了"* — a step over the spikes | `buried_traps()`, which asks `blocking_ledges()`'s own question on the trap's behalf. The trap moved, not the ledge |
| A boss "very large robot" that was 34 × 28 | `fit_sprite_to_texture()`; the robot is 44 × 44, **and the body box did not move**, which is what keeps every jump number valid |
| The pack listing showing 0.5 MB of unreachable 3D | the torch on the title screen; `test_menu.gd` F |
| `cost_floors.gd` reading 35 % high | the projectile poll moved out of the timed loop — an instrument that measured itself |

## A10-12 · Human playtest

| | |
|---|---|
| **Recorded** | twenty-five instructions from the author, each quoted verbatim at the head of its `CHANGE-BRIEF.md` revision and its `HANDOFF.md` entry; five faults found by playing, each with its commit |
| **`TUNING.md`** | holds the author's verdicts in their own words through **2026-11-23**. It has **not** been updated for runs 9 – 21, and saying so is cheaper than implying it has |
| **CLOSED, 2026-12-20** | one uninterrupted session from launch to the ending. The author played it and reported it in his own words: 「我都完整试玩过了，没有问题」 - *I have played the whole thing through, no problems.* Quoted rather than paraphrased, and nothing is added to it; §A10-8's HUMAN CHECK row is the same verdict. **What it is not is a measurement** - no floor was timed against `GDD.md` §3's fifteen to twenty-five minutes, which stays open |

## A10-14 · A second model redrew the art, and nothing moved

**2026-12-19**, after `1b0b3fa`. **OpenAI Codex (GPT-6)** redrew the game's
art in two passes - 25 files, then 4 more - by editing the sprite generators
and the backdrop code rather than painting PNGs. What was run here, on the
handed-back working tree:

| check | before the art pass | after |
|---|---|---|
| full sweep, 60 fps | 2027 assertions, 33 suites | **2027, 33** |
| plus 30 and 144 for the sixteen that move | 2578 | **2578** |
| **total** | **4605, 0 failures** | **4605, 0 failures** |
| `tools/check_claude_refs.py` | 64 assertions, 0 problems | **64, 0** |
| `tools/check_reel_tracked.py` | OK | **OK** |
| `CLAUDE.md` | 119 lines | **119** |
| protected paths under `git diff` | empty | **empty** - `godot/shaders/`, `scripts/run-test.sh`, `godot/assets/poses/`, `godot/assets/models/`, `teach/`, `godot/tests/` |
| the six generators rerun | - | **every PNG in `godot/assets/sprites/` byte for byte identical** |
| `tools/check_sword_reach.py` | 0 mismatches | **2, then 0** - see below |

**The generator rerun is the load-bearing line.** It is what separates "the
art was regenerated" from "somebody pasted pictures in", and a hand-painted
PNG cannot pass it.

**The one regression, and the only thing that could see it.** The redrawn
player's solid torso moved two pixels forward in its 32 × 32 cell.
`test_swing_clip.gd` went on reporting **79 checks, 0 failures** the whole
time, because its assertions are inequalities against constants that were
internally consistent and had simply stopped describing the art.
`check_sword_reach.py` measures the committed sheet by column density and
caught it:

```
columns with >= 13 solid px run +5 .. +14
TORSO_BACK   test says 3.0, the source says +5   MISMATCH
TORSO_FRONT  test says 13.0, the source says +14  MISMATCH
```

Fixed by moving the two MEASURED constants to 5.0 and 14.0 -
`CHANGE-BRIEF.md` §9.0.27, the tenth dated exception, the constants and not
the rule. `BLADE_PX` 26 and `Blade.offset.y` `-LEN/2` did **not** drift, so
the hilt is still on the pivot. Afterwards: 0 mismatches,
`test_swing_clip.gd` 79, `test_swing_edges.gd` 67, `test_player_clips.gd` 82,
all green and now about the right body.

**What was looked at, not just run.** All 33 frames in `out/` were
regenerated against the new art and the four arenas, the hall, the title
screen and the swing were opened and inspected. Two findings that no check
produces: the player's dark silhouette has its **worst** contrast on floor
three's purple nave and its **best** on floor four's warm temple, and the
arm keys in `animations/player.tres` did not move with the body, so the
strike's hilt now lands 1 px inside the torso's front edge where it used to
land on it. Both are verdicts for `TUNING.md` and neither is fixed here.

**One claim in this report's own first draft was wrong and is kept.** It said
floor four's arena had never been photographed, because `capture_boss_room.gd`
"writes six frames and stops at floor three". It writes eight. The run behind
that sentence had been given `--quit-after 900` and was cut off mid-script -
the silent-truncation failure `BUILD-PROMPT.md` warns about, read as a
property of the script instead of the run.

## A10-15 · The course Frictional audit

**Run 2026-12-21**, as the instructor's 2026-12-07 announcement asks, against
the working tree at `888c4af` plus this run's changes. Tool:
<https://github.com/nikbearbrown/frictional> at `ad1df6f`. Report kept at
[`evidence/a10/frictional/`](evidence/a10/frictional/) - `report.md`,
`report.json` and the tool's own revision.

**It does not grade, score or rank**, and "no evidence" in it means the tool
found no record, not that the work did not happen. Its own words.

### It had to be run on Linux, and that is the tool's platform and not this project's

| | |
|---|---|
| `frictional_reporting.py` | writes the report through `os.O_DIRECTORY` / `O_NOFOLLOW` / `dir_fd=`. **None exists on Windows**, so the whole audit ran and then died with `AttributeError` at the last step |
| `process_evidence.py` | `directory()` raises *"POSIX safe-open flags unavailable"* outright, which blocks **every process dimension** - commit history, `FRICTIONAL.md`'s rubric rows, README completeness, repository hygiene |
| Giving it a GitHub URL instead | does not help: it clones to a temp folder and walks it the same way |
| What was done | the audit was run in a `python:3.12-slim` container with this repository mounted **read-only**, which is the environment the tool is written for. The Windows run is not quoted anywhere; only the Linux one is |

### What it reported, and what was done about each

| Next step (all P2) | Response |
|---|---|
| *Give the README an Install section with the exact commands* | **Done.** `README.md` now opens its run material with **Install**: clone at the tag, which engine build and where to put it, and the three imports a clean clone needs. **This was a real gap** - the commands existed, spread across two sections, and no heading said *install* |
| *Fill the template rows in the one entry that uses the template* (line 125) | **Not done, deliberately.** That entry is from 2026-10-23 and is prose like the other 23 |
| *Fill "Traceable process" in six entries* | **Answered once rather than six times.** `FRICTIONAL.md` opens with **Tracing any entry in this log**: the `git log --since/--until` command, the UTC caveat, and the two dates that have no commit because the work those days was reading and deciding |
| *23 of 24 entries carry no template labels* | **Left as prose.** The tool's own note says such entries can still meet the rubric and that a reader has to judge them. The prose is the value in that file |

### What it could not see, stated rather than implied

- **`PREDICTIONS.md` does not exist**, so *Y4 Uncertainty calibration* reads
  **no evidence**. This project's predictions are in `CHANGE-BRIEF.md` §6,
  committed before the code at `a4b450d`, and their outcomes are in §9's
  revisions and in this report. **No numeric confidence was ever recorded
  against any of them**, so a calibration figure cannot be computed, and
  inventing confidences now to produce one would be the kind of thing this
  whole file exists to refuse.
- **Y1, Y3, Y6 and Y7** need course data - time on task, transfer items,
  spaced quizzes, hint experiments - that no code repository holds.
- **`--run` was not used.** It installs and runs the project in a Linux
  container; this is a Godot project driven by a Windows editor binary, and a
  container run would have reported a failure about an environment the game
  was never claimed to work in.

## A10-16 · Reading the contact sheet, and the defect no gate could see

**2026-12-21.** Gate V (`runtime/qc/final_frame_check.py`) was run on the
28-beat master with the master's path passed explicitly — it globs the reel
root, and the master lives in `exports/landscape/`, so without `--mp4` it
reports *"No mp4 to inspect; cannot report clean"* rather than failing open.

```
[gate-v] frames=56 BLOCKER=0 MAJOR=0
```

It writes `_qc/REPORT.md` and `_qc/contact_sheet.png`. **It overwrites
`REPORT.md` every run**, which is why the human reading of the walkthrough
reel lives at `_qc/HUMAN-REPORT.md` instead.

### What the contact sheet showed that the gate did not

Fifty-six frames, read by eye. Type legible at every size, no tofu (B20's
box-drawing characters render), nothing bleeding past a card, safe areas
respected — and **three beats printing the words "Supply an exact document
excerpt." in the panel where a quotation belongs.**

| | |
|---|---|
| Which | B15, B22, B23 — the three `GodotDesignBoard` beats that quote no `GDD.md` line range |
| Why | Remotion merges a composition's `defaultProps` into whatever a prop file omits. `GodotDesignBoard`'s default `excerpt` is the toolkit's instruction to its user |
| How long it had shipped | B15 was in the 25-beat cut of 2026-12-20. B22 and B23 arrived with it the same day |
| What the checkers said | `./art godot-gdd --check` **PASS** — it asks whether a *displayed* excerpt has a source record, and these displayed one it could not see. Gate V **BLOCKER=0** — it measures fill, contrast and safe area and does not read text |

**The fix is in this repository and not in the toolkit.**
`scripts/build_gdd_beat_sheet.py` writes `excerpt: ""` for a board with no
line range, so the default is never reached. An empty string is the only
value available: `skills/make/godot-gdd/scripts/verify_gdd.py` refuses any
`excerpt` prop that is not a `GDD.md` line range recorded in the ledger, and
borrowing a quotation from another file to fill the slot would be exactly
what that rule exists to stop.

The three scenes were re-rendered, the master recompiled, Gate V re-run, and
the contact sheet read again.

**One thing is not fixed and is not hidden.** The panel's fixed caption still
reads *"Exact excerpt; interpretation at right"* above an empty slot on those
three beats. That string is in the toolkit's own component, outside this
repository.

## A10-13 · What this report does not show

Carried from every earlier report, because it is still true:

- that the game is **fun**, or fair, or readable to play against;
- that an **exported** build runs anywhere — there is no exported build;
- that a **screen reader** can use the menu;
- that the per-effect GPU figures in `PERFORMANCE.md` §2 are prices. They are
  not, and the containment test in the script's own output says so;
- that **4,605 passing assertions** mean the game is correct. Four floors
  passed 82 of them while being impossible to walk across.
