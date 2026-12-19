# SOURCES.md — where everything in this repository came from

Every tracked file falls into exactly one section below. A reader should be
able to take any file and find it here.

**"I" is Tiantong Zhang. "Claude" is Claude Code.** They are scored apart, so
they are never blended.

---

## 1. Starter code

None in this repository. The Assignment 1 starter,
[walker-jumpman](https://github.com/nikbearbrown/walker-jumpman), is credited in
`walker-ninja-TiantongZhang`, which is where it was actually used. Its
`SOURCES.md` states that public availability is not a licence grant for its
inherited art; nothing of its art is here.

## 2. Carried over from walker-ninja-TiantongZhang

My own earlier work in this course, **copied, not moved**.
`walker-ninja-TiantongZhang` has not been modified, and the `a3` tag still
hashes exactly what it hashed at submission.

| File | What it is | When |
|---|---|---|
| `godot/assets/models/slime.glb` | Assignment 3 asset, built by me in Blender through the MCP | copied 2026-10-23 |
| `godot/assets/models/spike_trap.glb` | Assignment 3 asset, same | copied 2026-10-23 |
| `godot/assets/models/torch.glb` | Assignment 3 asset, same | copied 2026-10-23 |
| `godot/assets/models/*.glb.import` | their import settings | copied 2026-10-23 |
| `godot/scenes/asset_showcase.tscn` | the Assignment 3 3D scene | copied 2026-10-23 |
| `godot/tests/check_assets_3d.gd` | Assignment 3's geometry check | copied 2026-10-23 |
| `scripts/`, `tools/` | the film and evidence build chain | copied 2026-10-17 |
| `run-game.bat`, `.gitignore` | infrastructure | copied 2026-10-17 |
| `godot/assets/poses/p{1,2,3,4,8}-*.png` | the five usable character poses — **generated art**, `ATTRIBUTION.md` §1.6 | copied 2026-11-05 |
| `godot/assets/poses/p{5,6,7}-*.png` | dash, windup and live — the three A6 left behind. A7 needed windup and live: they are a real startup pose and a real active pose for the committing action, so the swing's art already existed | copied 2026-11-18 |
| `godot/assets/music-loop.ogg` | the music bed — **generated, and Suno's not mine**, `ATTRIBUTION.md` §1.7 | copied 2026-11-05 |
| `godot/game/room_backdrop.gd` | the dungeon drawing, re-derived from `session.gd::_draw*()` for this room | written 2026-11-05 |

Assignment 5 says to do its parts 3 and 4 "in the 3D scene you added in
Assignment 3 or 4", so this is that scene. `TOOLCHAIN.md` classifies every
copied script as generic, needing reshaping, or kept only as a reference.

The Blender build scripts that produced the three `.glb`
(`tools/blender/build_*.py`) came across too; they were written by Claude and
run by me in Blender during Assignment 3, and are documented there.

## 3. Original work — mine, not generated

| File | |
|---|---|
| `CHANGE-BRIEF.md` | **Assignment 6's specification as of `a6`**; A5's stays in history at tag `a5`. Drafted by Claude on 2026-11-05 with every item tagged **[proposal]** or **[decided]**, reviewed item by item and adopted by me on 2026-11-06. The tags are left in the committed file so a reader can see which numbers were proposed and which were mine. Section 0's three findings are not proposals: they were probed on this machine and the commands are in the brief. |
| `CHANGE-BRIEF.md` @ `a5` | the Assignment 5 specification. The colour line and several rules were proposed by Claude and are tagged **[proposal]** in the file; I adopted them, typed them in, and must be able to explain them. The decisions in Revision 5.0.1 are mine. |
| `../the-lost-gdd/GDD.md` | the game's design (Assignment 4). Not yet in this repository; it moves into `design/`. |
| `godot/shaders/trap_warning.gdshader` | **written by me, 2026-10-24, commit `f28d2de`** — on its own, before the driver existed. Four lines of my own typing from `CHANGE-BRIEF.md` §2; the colour line is the **[proposal]** I adopted there and can explain. Claude reviewed a draft of it in chat and listed six errors (a misspelt `shader_type`, a shader *mode* filled in as if it were a name, a stray backtick, `==` for `=`, and `warm_` for `warn_` twice); I fixed all six and typed the file myself. It did not write or edit the file. |
| `godot/shaders/hint_bands.gdshader` | **written by me**, the same way — the two samplers of `CHANGE-BRIEF.md` section 7, one with `source_color` and one without. |
| `godot/shaders/dungeon_surface.gdshader` | **written by me**, the same way — two samplers and four non-texture uniforms in two `group_uniforms` groups, to section 8's table. Its comments are in Chinese, which is why the toolkit's checker needs `PYTHONUTF8=1`. |
| All four `.gdshader` | No agent creates, edits or reformats one. `CLAUDE.md` states this; `git diff --stat godot/shaders/` across any agent commit is the check, and `git log --format='%h %an' -- godot/shaders/` returns four commits, all mine, with no co-author trailer. |
| `LANGUAGE-NOTES.md` | **written by me**, in my own words, partly in Chinese. An agent may check that its line references point where it says; it does not write the answers. |
| `godot/shaders/standard_generated.gdshader` | **neither mine nor Claude's — Godot wrote it.** Produced by the editor's *Convert to ShaderMaterial* on a StandardMaterial3D with albedo, normal-map and roughness textures enabled, as Assignment 5 Step 4 instructs, and saved unedited. Nothing in the game loads it; it exists to be read and cited in `LANGUAGE-NOTES.md`. The scratch scene that produced it was discarded. |

## 4. Written by code

Not "generated" in the generative-model sense — these are drawn by a script
that is committed, so their provenance is the source.

| File | Written by | Why |
|---|---|---|
| `godot/assets/sprites/spike_trap.png` | `tools/make_sprites.py` | `CHANGE-BRIEF.md` §6 fixed the trap's colours *before* anything was drawn, so the hand-computed pixel predictions describe the sprite rather than the reverse. The script asserts both prediction pixels and fails if a future edit moves them. |
| `godot/assets/sprites/spike_trap_fired.png` | same | the spikes driven out |
| `godot/assets/sprites/floor_tile.png` | same | flat `#16242B`, the background §6 assumes |
| `godot/assets/sprites/player.png` | same | 16 × 28 px = 1.75 m at 16 px = 1 m |
| `godot/assets/textures/stone_albedo.png` | `godot/tools/write_textures.gd` | the wet dungeon stone's colour; sampled as colour, with `source_color` |
| `godot/assets/textures/wetness_mask.png` | same | where water pools; a scalar per texel, sampled as **data**, deliberately without `source_color` |
| `godot/assets/textures/hint_bands.png` | same | 3 x 1 px, texels 64 / 128 / 192, imported lossless with no mipmaps — the hint experiment's whole input |
| `godot/assets/sfx-{trap,death,jump,slash}.ogg` | `scripts/synth_placeholder_sfx.py` | four **placeholder** effects, closed-form waveforms plus one PCG64 noise array at seed 727001. Re-running reproduces the WAVs byte for byte; the OGG headers carry a random stream serial, so only the decoded PCM is identical. Section 6. |
| the dungeon itself | `godot/game/room_backdrop.gd` | masonry, blind arches, wall torches and the torchlit floor lip, drawn as Godot vector geometry. Not a texture at all: there is no file to credit, only the code. |

No normal map, by the decision in `CHANGE-BRIEF.md` section 8: code-written
textures forgo the Poly Haven calibration pair, so Step 3's curl check does
not apply. That cost is in the specification rather than discovered here.

## 5. Generated by a model

**Nothing up to the `a5` tag. Two things as of `a6`**, both carried in by the
Assignment 6 port and both recorded in full in `ATTRIBUTION.md`:

| | Model | Licence |
|---|---|---|
| `godot/assets/poses/p{1..8}-*.png` | **GPT-6** | OpenAI Terms of Use — *"all its right, title, and interest, **if any**"*. §1.6 |
| `godot/assets/music-loop.ogg` | **Suno `v6-mini`**, free Basic tier | **Suno retains ownership.** Personal and non-commercial use only. §1.7 |

Every prompt for both is logged verbatim in `ATTRIBUTION.md` §1.6 and §1.7,
as the assignment requires, rather than left in the repository they came from.

**No texture is generated.** Every texture and sprite is still written by the
committed scripts in section 4, every 3D model is still my own Blender work,
and no asset library or 3D generator was used in this repository at any
point.

**One generative model is used in the film**, and it is the narration:
**Kokoro** text-to-speech, voice `am_onyx`, run locally through the course
toolkit at no cost. It supplies a voice and nothing else — every sentence is
written by hand in the film's `beat_sheet.json` and checked line by line in
its `FACTCHECK.md`. The outro card's mascot and jingle come from the toolkit
and are the instructor's.

`ATTRIBUTION.md` is the full licence accounting and keeps the game and the
film apart, because the answer differs between them. No prompt anywhere here
names a living artist, a brand, a copyrighted character or existing music.

## 6. Placeholders

**Four, all audio, added by the Assignment 6 port.** The sound effects in
`godot/assets/sfx-*.ogg` are written by arithmetic in
`scripts/synth_placeholder_sfx.py`, and that script's own docstring calls
them placeholders: they are not generated audio and they satisfy no
"generate sound" requirement. They exist so the slice is audible, because
the check that needs them cannot be run against silence — whether a 124 bpm
bed masks a 0.40 s trap warning and makes a fair hazard read as unfair is a
perceptual check with a human ear.

Everything else here is the real one.

## 7. Written by Claude, reviewed by me

Claude Code assistance is expected for everything except the shaders and the
language notes. What it wrote:

| File | |
|---|---|
| `godot/features/traps/spike_trap.gd` | the trap's state machine, to `CHANGE-BRIEF.md` |
| `godot/features/player/player.gd` | move, jump, `take_damage` |
| `godot/features/*/**.tscn`, `godot/game/main.tscn` | the scenes |
| `godot/tests/test_trap_warning.gd` | the R1–R6 test |
| `godot/features/traps/trap_warning_driver.gd` | the driver: reads `warn_amount`, writes the uniform. Never writes game state. |
| `godot/tests/test_trap_shader_driver.gd` | the driver and uniform-interface test, 24 checks |
| `godot/tests/test_input_map.gd` | the input-map smoke test |
| `godot/tools/setup_input_map.gd` | one-off, wrote the input map through the engine |
| `tools/make_sprites.py` | the sprite script |
| `scripts/run-test.sh` | adapted from the assignment's version for this machine |
| `CLAUDE.md` | **the agent draft.** My review and corrections are committed separately, as the assignment requires. |
| `TOOLCHAIN.md`, `README.md`, this file | documentation |

## 7a. Assignment 6 — the particle effects

Same split. Every file below is Claude Code's work under my review, except
where the row says otherwise. The one exception to the shader rule is dated
and recorded in `CLAUDE.md`.

| File | |
|---|---|
| `godot/effects/hit_burst.tscn`, `.gd`, `hit_burst_spawner.gd` | Effect A: three emitters, the lifecycle, and the spawner that connects to the trap's existing `fired` signal |
| `godot/effects/dungeon_motes.tscn`, `.gd` | Effect B: one emitter, and a script that writes `emitting` and nothing else |
| `godot/effects/step_dust.tscn`, `.gd`, `step_dust_driver.gd` | Effect C: two emitters, and the driver that derives a footstep event from distance travelled |
| `godot/previews/*.tscn`, `*.gd` | the three preview fixtures the frame strips are captured from, and `step6_scratch.tscn` |
| `godot/game/debug_keys.gd` | the F9 vsync toggle. Adds no input action |
| `godot/tests/test_{hit_burst,dungeon_motes,step_dust}_{config,state}.gd` | 249 checks |
| `godot/tests/cost_effects.gd` | the four named conditions, an empty-scene control and a twice-run baseline. Headless, CPU wall clock |
| `godot/tests/gpu_cost_effects.gd`, `scripts/run-gpu-cost.sh` | the GPU price the budgets are actually set against. **Windowed**, and it refuses to run headless. Added 2026-11-08, after the film's code panels were taken, and shown in none of them |
| `godot/tests/capture_particles.gd` | the film's capture driver: three takes, each asserting its own outcome |
| `scripts/build_particles_beat_sheet.py`, `build_particles_ledger.py`, `compose_particles_evidence.py`, `frame_particles_footage.py` | the A6 film build chain |
| `godot/shaders/particles_generated.gdshader` | **Godot's output, not anyone's prose.** Produced by converting Effect A's `Dust` material in the editor — my action — and extracted from the saved resource by Claude under the dated exception in `CLAUDE.md`. Nothing loads it |
| `CHANGE-BRIEF.md` revisions 6.0.1–6.0.6, `TUNING.md`'s readings, `TEST-REPORT.md`'s A6 sections | drafted by Claude; **every `TUNING.md` verdict and every prediction is mine**, quoted verbatim where it was said in Chinese |

**No texture, model, sound or music was added by Assignment 6.** None of the
six emitters has a texture: the look is a `color_ramp`, a `scale_curve` and a
blend mode. There is nothing new to credit or license.

## 7b. Assignment 7 — the two clips

Same split. Every file below is Claude Code's work under my review.

| File | |
|---|---|
| `godot/animations/player.tres` | both clips as **resource text**, never built in code at runtime: `run` (rig, `LOOP_LINEAR`), `swing` (frame track, `LOOP_NONE`), the four held clips, and `RESET` |
| `godot/features/player/player.tscn` | the `Rig` — `Body`, two legs, `SwordArm`/`Blade` — plus the `AnimationPlayer` on the **physics** tick and the new `Hitbox` |
| `godot/features/player/player.gd` | the state machine. Locking is gameplay, not presentation, so it lives here |
| `godot/features/player/player_anim.gd` | **replaces `pose_driver.gd`.** Reads state, plays clips, writes no animated property. Runs on the physics tick |
| `godot/tests/test_player_clips.gd`, `test_swing_clip.gd` | the two read-backs, 164 checks |
| `godot/tests/test_player_states.gd`, `test_swing_edges.gd` | the structure test and the four-section edge test, 63 checks |
| `godot/tests/measure_clocks.gd` | §8's measurement, which found the brief's own prediction was the wrong sign |
| `tools/check_sword_reach.py` | measures the torso's edges from the committed sheet and asserts the test's constants against them. It caught `TORSO_FRONT` wrong on its first run |
| `tools/build_anim_strips.py` | composes the frame strips **and measures** the per-frame pixel change |
| `godot/previews/swing_preview.tscn`, `run_preview.tscn`, `swing_move_preview.tscn`, `.gd` | the three fixtures the strips are captured from. The third holds a direction through the swing, which is the only way to capture the thing revision 7.0.9 fixes |
| `godot/animations/legs.tres` | the leg clips, on their own `AnimationPlayer`. Revision 7.0.9 |
| `godot/tests/capture_animation.gd` | the film's capture driver. Three takes, **all PLAYED**, each asserting its own outcome before a frame of it counts |
| `scripts/build_animation_beat_sheet.py`, `compose_animation_evidence.py`, `frame_animation_footage.py`, `build_animation_ledger.py` | Assignment 7's film chain. Every code panel is read from the file at build time and re-read by the ledger |
| `CHANGE-BRIEF.md` revisions 7.0.1–7.0.10, `TUNING.md`'s A7 entries, `TEST-REPORT.md`'s A7 section | drafted by Claude; **every `TUNING.md` verdict and every prediction is mine**, quoted verbatim in the Chinese they were said in |

**The sheet is CUT, not drawn.** `tools/make_sprites.py` gained a cutter
that slices `p2-run` into a torso and two legs and **asserts the cut is
lossless** — `assert_lossless_cut()` recomposites the three layers and fails
unless they equal the source pixel for pixel. The first version of A7's
sheet *was* drawn by code, in the existing 16 × 28 silhouette style, and I
rejected it on sight; it is in history at `d303899` so the comparison is
checkable rather than asserted. `CHANGE-BRIEF.md` revision 7.0.1 is that
reversal.

## 7c. Assignment 7's film

`youtube/claude-liam-walker-the-lost-animation-gamedev/`. Drafted by Claude
under my review, at game-source revision **`b33b06c`**. Its own `SOURCES.md`
is the full record; what matters here is the division:

| | |
|---|---|
| **Mine** | every verdict quoted in it, the ten revision requests it is built around, and the decision to make the film's subject the tuning loop rather than the clips |
| **Claude's** | the narration, the beat sheet, the four evidence cards, the capture driver, the three framing cards, the ledger, and all seven of the reel's documents |
| **Audited, by Claude, in `FACTCHECK.md`** | every factual claim the narration makes, marked MEASURED, READ or REASONING |

**One figure in the narration was wrong and was corrected before the film
shipped.** The strike's speed was given as *"five times the wind-up"*; it is
2.25× the wind-up's average and 7.5× its slowest segment. The figure had been
copied out of `CHANGE-BRIEF.md` revision 7.0.2 §4 rather than recomputed, and
writing the `FACTCHECK.md` row for it is what found it. Both the film and the
brief carry the correction. It is the eleventh entry in `TEST-REPORT.md`'s
running list of sentences that outlived the facts they stated.

**The film's audit is written by the same person who wrote its narration**,
and `FACTCHECK.md` says so in its own closing section. That is worth knowing
while reading it.

**One thing in the sheet is drawn rather than cut: the sword.** `sword()` in
`tools/make_sprites.py` draws a 3 × 20 blade in **two greys that are already
in every pose** — `#9AA7BD` and `#5E6472` — so the steel reads as this
character's rather than as something pasted on. No pose file is edited; the
blade is a separate sprite on a separate node, which is what a cutout rig is
for. `walker-ninja`'s character fought unarmed, so there was no sword to
cut.

**No texture, model, sound or music was added by Assignment 7.** The three
new PNGs — `player_sheet.png`, `leg_front.png`, `leg_back.png` — are
`make_sprites.py`'s output from poses already credited in
`ATTRIBUTION.md` §1.6, and `sword.png` is drawn from this game's own
palette. There is nothing new to credit or license.

## 8. Tools

| | |
|---|---|
| Godot | 4.7.2.stable.official `ed1daf0bf`, Forward+ |
| Blender | 5.2.2 LTS — used in Assignment 3; the three `.glb` it produced are here, carried across with `asset_showcase.tscn` |
| Python | with Pillow, for `tools/make_sprites.py` |
| Claude Code | Claude Opus 5 |
| Kokoro `am_onyx` | the films' narration, run locally. No API call, no key, $0.00 |
| Brutalist toolkit | `brutalist.art-main`, the course-provided `godot-gamedev` skill and its Remotion runtime |

## 9. What a reader should check first

1. `git log --oneline` — the order the work happened in, which is the evidence
   of who wrote which lines.
2. `git diff --stat godot/shaders/` across any agent commit — must be empty.
3. `tools/make_sprites.py` — run it; it re-derives every sprite, asserts the
   cut of `p2-run` is lossless, re-measures each leg's hip joint and rotation
   band from the pixels, and prints the one thing it cannot fix: that
   `leg_back.png` never reaches the floor.
4. `tools/check_sword_reach.py` — run it; it measures the torso's edges and
   the blade's length from the committed art and fails if
   `test_swing_clip.gd`'s constants have drifted from them.
4. `CHANGE-BRIEF.md`'s commit date against the first `.gdshader` commit date.


---

# Assignment 9 — the behaviour tree, the teaching package, and who wrote what

## The technique, and what is cited about it

**Nothing is cited, because nothing is claimed about a shipped game.**

Assignment 9 says that if the film or tutorial states how a commercial game
uses the technique, the source must be a talk, a postmortem or an interview,
and that claims about a shipped game's AI are often folklore. The honest
position here is that **I have not read a primary source on any specific
game's behaviour tree**, so neither the tutorial nor the film names one.
Where a general statement is made — that behaviour trees are a common
structure for NPC decision-making — it is presented as a general statement
and not attached to a title.

The one engine claim that *is* made is probed rather than remembered:
`ClassDB.class_exists()` against the 4.7.2 binary on 2026-11-28, output in
`CHANGE-BRIEF.md` §1.

## Assets

| Asset | Origin | Licence |
|---|---|---|
| `godot/assets/sprites/guard.png` | drawn by `tools/make_guard_sprite.py` in this repository — rectangles, in the room's own palette | **mine** |
| Everything under `teach/` | greybox `ColorRect`s written into `arena.tscn` by `scripts/build_teach_projects.py` | **mine**, MIT (`teach/LICENSE`) |
| The six `bt/*.gd` files | written here; copied unchanged into both teaching projects | **mine** |

**No asset was downloaded, generated by a model, or taken from a library for
this assignment.** The guard is drawn by code for a specific reason recorded
in that script: `teach/` has to carry a licence a learner can use, and
rectangles in my own palette need no attribution chain.

Everything the earlier assignments credit — the GPT-6 poses, Suno's
`music-loop.ogg`, the synthesised SFX — is unchanged and `ATTRIBUTION.md`
remains the full record.

## Who wrote what

Assignment 9 puts three things in the author's own words and everything else
is Claude's to build. `CLAUDE.md`'s Ownership section states it and this is
the record of how it went.

### The author's, and an agent did not edit them

| | |
|---|---|
| **The learning objectives** | `CHANGE-BRIEF.md` §3 |
| **The exercise designs** | §6 — what each exercise is *about* and the wording of each failure message |
| **`teach/TUTORIAL.md`'s explanations** | every block the scaffold marked `[WRITE THIS]` |
| **The tryout** | arranging it, running it, and recording what was actually said |
| **Every HUMAN verdict** | `TUNING.md` and `TEST-REPORT.md` §6 |

**How the proposals were handled.** Claude drafted §3 and §6 as
**[proposal]** — a shape to argue with — and the brief says so in a box at
the top. The author rewrote them, in English, themselves. Claude's drafts
remain in this file's history at the commit before the rewrite, which is the
only way a reader can tell which words are whose.

**What landed, exactly.**

| | Author's | Claude's |
|---|---|---|
| `CHANGE-BRIEF.md` §3 | all four objectives | the two paragraphs of commentary under the table |
| Exercise failure messages | `WHY_SEQUENCE`, `WHY_SIDE_EFFECT`, `WHY_HURT` | the other **seven** `WHY_` constants |
| `teach/TUTORIAL.md` | every one of the eleven authored blocks | commands, diagrams, file lists, section headings |
| `teach/REPORT.md` §1 | the objectives and the note on verification | Part 2 entire |
| `teach/REPORT.md` §3 | the tryout template and its Pending status | — |

**One block is still the author's to write:** `teach/REPORT.md` §1's *why
this progression*. It is marked `[WRITE THIS]` and nothing has been written
into it.

**The author chose to write in English rather than draft in Chinese for
translation**, which was offered. No sentence of theirs passed through
Claude.

**A rename the author's words caused.** Their prose called the teaching
actor *the guard*; the project called it `Agent`. Rather than edit their
words, which `CLAUDE.md` forbids, the code was renamed to match.
`FRICTIONAL.md` has what that broke.

### Claude's

| | |
|---|---|
| Implementation | the six `bt/*.gd` files, `guard.gd`, `guard_debug.gd`, `guard.tscn` |
| Tests | `test_guard_bt.gd` (29 checks), `cost_behaviour_tree.gd`, the three exercise checks |
| Teaching projects | `scripts/build_teach_projects.py` and `scripts/teach_checks.py`, which generate both projects |
| Tooling | `tools/make_guard_sprite.py`, `godot/tools/add_debug_action.gd`, the `GODOT_PROJECT` support in `scripts/run-test.sh`, the `gdd-evidence.json` shape in `tools/check_reel_tracked.py` |
| Documents | `teach/DEBUGGING.md`, `teach/README.md`, this section, `TEST-REPORT.md`'s A9 section, and the **scaffold** of `teach/TUTORIAL.md` — its commands, diagrams and file lists |
| The film | beat sheet, narration script, capture driver, render |

### Decisions that were the author's and not derived

- **The technique.** Claude offered four and recommended one; the author
  picked the behaviour tree.
- **That the tryout would happen.** Claude designed the exercises to fit
  twenty minutes *because* the author said they could arrange one.
- **The deadline, and the shape of the work under it.**

### Four things Claude got wrong, which the author did not have to catch

Recorded because "Claude assisted" is not a useful sentence on its own.
All four were caught by a check that Claude also wrote, which is the
argument for writing the checks first and not the argument for trusting the
agent.

1. `get_tree().current_scene` is null for a scene a test instantiates — the
   whole tree ran blind, headlessly, while working perfectly in the editor.
2. `Patrol` walked in the direction it faced rather than toward the post.
3. `HoldPosition` held the agent **on** the hazard.
4. Three test probes were standing inside a trap's detect area, so a check
   passed while measuring nothing.

`teach/DEBUGGING.md` is built out of these.

### Two more things Claude got wrong, both found while making the film

Recorded beside the four above, because the pattern is now the point rather
than the count. All six were Claude's, and the first four were caught by a
check Claude also wrote. **These two were not caught by any check**, which
is the new information.

5. **The guard's strike box never mirrored**, and the debug overlay drew it
   mirrored anyway — so the visualisation the assignment requires was
   drawing a hitbox that did not exist. Twenty-nine checks had nothing to
   say, because every strike assertion pinned `guard.facing = 1` first.
   Found by *reading `guard_debug.gd` in order to film it.*
6. **The sight cone's outline never mirrored at all.** Found by *looking at
   evidence card B12 at 4K*, after 5 had already been fixed and two new
   assertions were green. And the fix for 5 re-broke the overlay for one
   commit, because `guard.gd` and `guard_debug.gd` were briefly mirroring
   the same offset.

The repair that matters is not either diff. It is that both geometry
decisions came out of `_draw` and became functions — `cone_arc_angles()`
and `strike_rect()` — so that `test_guard_bt.gd` section G can assert them.
**A geometry decision inside `_draw` is a geometry decision nothing can
assert**, and this repository had two of them in the one file whose whole
job is to be looked at.

### The film's own authorship

| | |
|---|---|
| Beat sheet, narration, capture driver, evidence cards, render | Claude |
| The decision not to run a tryout, and to label the consequence | the author |
| Every sentence of `teach/TUTORIAL.md` and `CHANGE-BRIEF.md` §3 | the author |

**No sentence of the author's is read aloud in the film.** That is
deliberate rather than convenient: their prose is theirs, and a synthetic
voice reading it would blur exactly the line `CLAUDE.md`'s Ownership section
draws. The film points at the artefacts instead — the tutorial, the failure
messages, the objectives — and lets a viewer open them.

---

# Assignment 10 — the final project, and who did what

## Assets made for A10

Every one of them is **written by code**, by a script in `tools/` that is
committed beside its output. Nothing in this assignment was generated by a
model, and nothing was downloaded.

| Script | What it writes |
|---|---|
| `tools/make_shrine_sprites.py` | goddess, blacksmith, merchant, outline, altar, guard_human |
| `tools/make_chest_sprites.py` | chest closed / open, coin, flask |
| `tools/make_exit_sprites.py` | floor key, door locked / open |
| `tools/make_boss_sprites.py` | `boss_02/03/04.png`, `boss_human_02/03/04.png` |
| `tools/make_slime_sprites.py` | slime boss, slime minion |
| `tools/make_robot_sprites.py` | robot boss, robot crawler, EMP wave |
| `tools/make_undead_sprites.py` | necromancer, skeleton, ice bolt, fire pillar + its warning |
| `tools/make_clergy_sprites.py` | bishop, pilgrim, prayer bolt, hymn bolt |
| `tools/make_weapon_sprites.py` | staff, magic bolt |
| `tools/make_blade_sprites.py` | `sword_long`, `sword_keen`, `sword_wave` |
| `tools/make_weapon_icons.py` | the four 16 × 16 HUD icons |

**Each of these hashes every PNG that already existed, before and after it
runs, and asserts none of them moved.** `make_undead_sprites.py` introduced
that in `7e35745` and every script after it carries it. The last one checked
47 files.

**`make_boss_sprites.py` copies `make_guard_sprite.py`'s geometry rather than
importing it**, so that a change to floor one's boss cannot silently repaint
three others, and it asserts the duplication is faithful: each monster's ink
bounds and feet row match `guard.png` exactly.

**Nothing in `godot/assets/models/` or `godot/assets/poses/` changed.** The
three Blender assets are the ones carried over at `a5` (§2 above); the torch
is now instanced by `godot/game/menu.tscn` as well as by the showcase scene.

## Tools used, all of them

| | |
|---|---|
| **Claude Code** (Opus 5), through Northeastern access | every agent run from `a4b450d` to the final commit |
| **Godot 4.7.2.stable.official** `ed1daf0bf` | the engine, and the test runner |
| **Python 3** | the sprite scripts, `check_claude_refs.py`, `check_sword_reach.py`, the film build chain |
| **Git Bash** | `scripts/run-test.sh`, `scripts/run-gpu-cost.sh`, the mutation sweeps |
| **Blender**, via MCP | Assignment 3 only. No Blender work in A10 |
| **Suno v6-mini**, **GPT-6** | Assignment 5/6 — the music bed and the character poses |
| **OpenAI Codex (GPT-6)** | A10, 2026-12-19, the art pass only. It wrote **Python and GDScript**, not pictures: no image model was called and no third-party art entered the repository. See *The A10 art pass* below |

No addon, no plugin and no third-party GDScript is in this project.
**LimboAI and Beehave were available and were not used**: the behaviour tree
is `godot/features/enemy/bt/`, six files, written from scratch at `a9`.

## The A10 art pass — what a second model did, and what it did not

On 2026-12-19, after the game was feature-complete and tagged, the author had
**OpenAI Codex (GPT-6)** redraw the game's art in two passes. This section
exists because the three contributors in this project are scored apart, and
a second model is a fourth thing that has to be named rather than folded into
"Claude's".

**It wrote code, not pictures.** Every sprite in this repository is the output
of a `tools/make_*_sprites.py`, so the instruction was to edit the generator
and rerun it. **No image model was called, and no third-party art was
imported.** The claim is checkable and was checked: the six generators were
rerun here and every PNG in `godot/assets/sprites/` came back byte for byte
identical. A hand-painted PNG cannot survive that.

| pass | what | files |
|---|---|---|
| one | four bosses, four minions and three Shrine residents redrawn; the four floors' scenery rebuilt in `room_backdrop.gd`; the title screen and hall dressed by a new `sanctum_art.gd`; player and boss health displays added to the HUD | 25 |
| two | the player's own sheet and leg cycle | 4 |

**The four boss titles shown in the HUD** — THE DROWNED KING, FURNACE WARDEN,
THE BONE ORACLE, ECLIPSED BISHOP — are **Codex's words**, new fiction on top
of the four predecessor names that were Claude's **[proposal]** at §9.0.11.
Both sets are the author's to overwrite and both live in one array in one
file. No title holds a digit, which §2 forbids; `test_dialogue.gd` section A
still scans every speaker in all sixteen roster states and asserts it.

**What Codex was told not to touch, and did not:** `godot/shaders/`,
`scripts/run-test.sh`, `godot/assets/poses/`, `godot/assets/models/`,
`teach/`, `godot/tests/`, and every gameplay number — collision layers and
shapes, `SPEED`, `JUMP_VELOCITY`, `GRAVITY`, the input bindings and the trap
timings. Verified clean under `git diff`. It was also told not to commit, tag
or package, and did not.

**What it broke, and how it was found.** Redrawing the player moved the solid
torso two pixels forward in its 32 × 32 cell. `test_swing_clip.gd` went on
passing all 79 checks against the old numbers, and only
`tools/check_sword_reach.py` — which MEASURES the committed sheet instead of
trusting it — could see it. `CHANGE-BRIEF.md` §9.0.27 is the record and the
tenth dated exception.

**The floors were not made more complex, though the author asked for that
too.** The recommendation was to defer it until after the films were shot,
because the guardrails catch a floor that is impossible and cannot catch one
that is merely worse, and §9.0.15 is this project's record of what shipping
unplayed floors costs. The author accepted the deferral.

## Labor separation — the stage actually reached

The syllabus asks which stage of the human/AI split this work actually
reached, rather than which one was aimed at. **The honest answer for A10 is
that the author specified and judged, and Claude built and checked.** That
is one stage, held for twenty-five runs, and it is visible in the shape of
the repository: `CHANGE-BRIEF.md` is specification committed before code,
`TUNING.md` is verdicts, and `HANDOFF.md` is the build record between them.

### The author's, and an agent did not edit them

| | |
|---|---|
| **`GDD.md` §1–§10** | written 2026-10-17, before this repository existed. §0's status labels are Claude's; the design prose is the author's and is unchanged |
| **Every instruction that started a run** | twenty-five of them, in Chinese, quoted verbatim at the head of each `CHANGE-BRIEF.md` revision and each `HANDOFF.md` entry |
| **Every HUMAN verdict** | `TUNING.md`, and `TEST-REPORT.md`'s HUMAN rows |
| **`teach/TUTORIAL.md`'s prose, and `CHANGE-BRIEF.md` §3's objectives** | A9's, and out of scope for an agent ever since |
| **The decision to build four floors** | against the design document's own **[proposal]** to cut floor count. `GDD.md` §0.3 |
| **The decision to remove the arena ledge** | *删掉吧*, 2026-12-15 — §9.0.20 had found it, refused to enforce the rule because floor one had one too, and left the call to the author. `7e35745` made it the seventh dated exception |
| **The decision to move the upgrades to the merchant** | 2026-12-19, `7ba40db` |

### Claude's

The GDScript, the shaders' *drivers* (not the shaders), the scenes, the
resources, the tests, the audits, the cost scripts, the sprite scripts, the
documentation's prose, the mutation sweeps, and §0 of `GDD.md`.

**`godot/shaders/` is hand-written by the human and no agent has edited it.**
`git diff --stat godot/shaders/` printing nothing is checked at the end of
every run, and so is `scripts/run-test.sh`, which has been changed twice ever.

### What the author caught that no check did

Five, and each one is in `FRICTIONAL.md` with its commit: the sword that only
hit eastward (`b5391dc`), two bugs that existed only in a window
(`1df72c9`), the opening conversation that explained nothing (`b8f4c20`),
**three floors nobody could walk across** (`8c48c9c`), and a step standing on
floor two's spikes (`51a9aad`). **All five were found by playing.**

### The five capacities

`FRICTIONAL.md`'s last section gives each of the five one moment with its
commit, in more detail than a film beat can carry. In one line each:

| | |
|---|---|
| **PA** | 82 passing checks and a floor nobody could cross (`52912ff` → `8c48c9c`) |
| **PF** | the save rules written and committed before any save code (`a4b450d`) |
| **TO** | twenty-five runs, each ending in `HANDOFF.md` and starting by rerunning it |
| **IJ** | *a line may react to who is home, never to how many* (`366e0df`) |
| **EI** | one tree for four bosses, one scene for four floors — and the A3 layer that was covered for two months and in the build for one day (`454533d`) |

## What a reader should check first, at `a10`

1. `git clone --branch a10`, then `godot --headless --path godot --import`,
   then `git status --short`. **It is empty**, which means every generated
   file is committed.
2. `./scripts/run-test.sh test_floors.gd 60` — section J walks the player
   across all four floors.
3. `GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e2_condition.gd 60`
   — it must fail on an **assertion**, and the message is the bug the
   exercise is about.
4. `GDD.md` §0.2 — the five things the design document asks for that do not
   exist.
