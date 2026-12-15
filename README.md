# walker-the-lost-TiantongZhang

**CSYE 7270, Building Virtual Environments — Fall 2026.**
Tiantong Zhang · `zhang.tiant@northeastern.edu` · GitHub `TiantongZhang1`

**The Lost** — a 2D side-view dungeon crawler. Four themed floors, one boss
each, and the boss drops the key to the floor below. You do not kill the
bosses: each is an adventurer who went down before you and was corrupted by the
dungeon's miasma, and beating one purifies them back into a person who joins
your hub. Progress is not a percentage in a save file; it is the number of
people standing in the room you come home to.

| | |
|---|---|
| Repository | <https://github.com/TiantongZhang1/walker-the-lost-TiantongZhang> |
| Engine | Godot **4.7.2.stable.official** `ed1daf0bf` |
| Renderer | **Forward+** — Vulkan 1.4.357, NVIDIA GeForce RTX 5080 Laptop GPU, Windows 11 |
| Resolution | 640 × 360 logical, 1280 × 720 windowed, `canvas_items` stretch, nearest filtering |
| Scale convention | 16 px = 1 m |
| Design document | `../the-lost-gdd/GDD.md` — **still outside this repository, and in no git repository at all.** This line used to say it would move into `design/` when A4 landed; A4 landed and it did not. `pitch/PROJECT-BRIEF.md` §A lists it as a gap rather than letting this line keep promising |
| Current tag | **`a9`** |

---

## What this repository is at the `a9` tag

**Assignment 9 — Teach One Game-AI Technique.** The room gets its **first
enemy**, and a **behaviour tree written from scratch** decides what it does.
Assignment 8's pitch named the first piece of the final project in those
words — *"an enemy the existing hitbox can hit"* — so this is that piece.
The player's `Hitbox` has been built, measured at a 0.133 s window, pinned
at three frame rates and filmed, and **it has never touched anything**.
Now it does.

| | |
|---|---|
| The tree | `godot/features/enemy/bt/` — six files, none of which knows this game exists. Godot 4.7.2 ships no `BehaviorTree`, `BTNode` or `Blackboard`; `ClassDB` was asked, on 2026-11-28 |
| The guard | `godot/features/enemy/guard.gd`, deciding every **6th physics frame** (0.100 s) and moving every frame |
| The debug view | **F10**. Shows the leaf that decided, its status, the sight cone, the trap lookahead and the strike window |
| Teaching | [`teach/`](teach/) — two standalone Godot projects and three exercises, MIT licensed |
| Evidence | **593 checks at 60 fps, 0 failures**, of which 38 are the guard's (29 + the nine section G added when the strike box and the sight cone turned out to be drawn on the wrong side of a guard facing west). Cost **0.0070–0.0087 ms per agent per decision tick** across six runs at 8 agents, against a 0.1000 ms budget |

**The behaviour worth watching**: the spike traps arm when the **player**
walks over them, so a trap the guard must wait out is one you just armed.
Lead it across a trap and it stops. Nothing scripts that; it falls out of
the order of two branches in the tree.

---

## What this repository is at the `a8` tag

**Assignment 8 — Final Project Pitch Film.** A pitch, not a build:
[`pitch/PROJECT-BRIEF.md`](pitch/PROJECT-BRIEF.md) answers the assignment's
seven questions about **The Lost: Floor One** — a vertical slice of floor one
with one boss, shipped as a Windows desktop export — and ends with two lists,
*exists today* with a tag against every row and *will exist* with nothing
started. The film is a 3:54 walk through that document, built with Brutalist's
`godot-gdd` workflow. [`pitch/README.md`](pitch/README.md) holds the film's
filename, length, URL and SHA-256, in the one place they are recorded.

**No game code changed.** `git diff b33b06c..a8 -- godot/` is empty; every
tag's worth of engine work below is exactly as it was at `a7`.

The two gameplay beats in the pitch film are Assignment 7's played captures,
re-used at the same revision rather than re-recorded, and **3.57 s of the film
is a held final frame, labelled on screen for the seconds it is frozen.**

---

## What this repository is at the `a7` tag

Assignment 7 gives the player **two animations on one timeline**, and spends
most of its evidence on the question the assignment is really about: *who is
allowed to write to an animated node.*

| | **`run` — the cycle** | **`swing` — the committing action** |
|---|---|---|
| Route | **2D cutout rig** — `Node2D` pivots keyed on rotation and position | **`Sprite2D` + `hframes`/`vframes`, frame track** |
| Plays on | `Rig`, both legs | `Rig/Body`, `Hitbox`, `Rig/SwordArm` |
| Loops | yes, `LOOP_LINEAR`, 0.500 s = two steps | no, `LOOP_NONE`, 0.600 s = 18 frames at 30 fps |

**One authority, and it is a PARTITION.** Two `AnimationPlayer`s:
`LegAnim` owns the two cut-out legs, `AnimationPlayer` owns the body, the
sword arm and the hitbox. **No node is written by both**, and the read-back
asserts that in both directions — a partition checked one way round is only
a subset. `pose_driver.gd` used to write `Sprite2D.texture` every
`_process`; the new clips key the same node. That collision was not
hypothetical — it was in the repository. `pose_driver.gd` is **deleted** and
`player_anim.gd` replaces it: it plays clips and writes **no animated
property**. The `AnimationPlayer` is the single authority for every one of
them. The one honest wrinkle is `Rig.scale.x`, the facing, which no clip
keys, and `CHANGE-BRIEF.md` §5 states it rather than hiding it.

**Both clips advance on the physics tick**, not the engine's idle default,
because gameplay reads `Hitbox.monitoring` on the physics tick.
`godot/tests/measure_clocks.gd` measures what that buys and what it does not
— and found the brief's own prediction was the wrong sign.

**Eight revisions, seven of them started by me playing the game**, none by a
test going red. `TUNING.md` has each one with what I said, in my own words,
before Claude read anything.

## What this repository is at the `a6` tag

**Assignment 6 — Creating Particle Effects with Godot and Claude.** Three
particle effects in the three-trap room, each with an intent block written
before it was built, a frame strip read at the project's own window size, and
a headless suite that proves what a headless suite can prove and says so about
the rest.

| | **A — the grit burst** | **B — the dungeon motes** | **C — the step dust** |
|---|---|---|---|
| Job | one-shot, on the game's own event | ambience | one-shot, on a **derived** event |
| Event or condition | `signal fired`, `spike_trap.gd:98` | starts with the scene, stops on `signal died` | **none exists** — one puff per 24 px travelled |
| Node type | **`GPUParticles2D` × 3** under one `Node2D` | **× 1** | **× 2** under one `Node2D` |
| Scene | `godot/effects/hit_burst.tscn` | `godot/effects/dungeon_motes.tscn` | `godot/effects/step_dust.tscn` |
| Retrigger | **overlap** — one instance per event | n/a | overlap; the trail is 2–3 puffs |
| Feature the others lack | — | **`preprocess = 8.0`**, Box emission | **`amount_ratio`** — 0.6 stride, 1.0 landing |

**What this assignment added**, file by file: three effect scenes and three
preview scenes under `godot/effects/` and `godot/previews/`; two drivers
(`hit_burst_spawner.gd` and `step_dust_driver.gd`) that read game state and
write none; `godot/game/debug_keys.gd`, the F9 vsync toggle; six test suites;
`godot/tests/cost_effects.gd`, which runs the assignment's four named
conditions with an empty-scene control and a twice-run baseline;
`godot/tests/capture_particles.gd`, the film's capture driver; and
`godot/shaders/particles_generated.gdshader`, extracted from a material the
author converted in the editor and loaded by nothing.

**No game script was changed.** `player.gd`, the input map and the trap's
state machine and timings are out of scope in `CHANGE-BRIEF.md` §3 and stayed
out; the effects hang off signals that already existed, or off a position
delta they measure themselves.

**No texture is used by any of the six emitters.** The look is colour ramps,
scale curves and a blend mode, so there is nothing to credit and nothing to
license for this assignment's own work.

**249 checks, 301 results, 0 failures** — the step-dust state suite's 26 run
at 30, 60 and 144 fps, because a cadence measured at one rate has not been
measured.

---

## What this repository is at the `a5` tag

**Assignment 5 — Shaders, Materials, and the Godot Shading Language.** Three
shaders written by hand, a 2D slice for the first one to live in, Assignment
3's 3D scene for the other two, and the measurements that settle what they do.

### Where it started

This repository was created on **2026-10-17** for the course's one permitted
change of game, and held **no game at all**. Assignment 5 assumes a game exists
from Assignment 2, so the 2D slice — a player who walks and jumps, a floor, and
three spike traps — is prerequisite work, built *after* `CHANGE-BRIEF.md` was
committed and before Assignment 5's Step 1. `FRICTIONAL.md` records the change
of game and the reasoning; the shaders themselves were still specified before
they were written, which is what the rule protects.

Assignments 1–3 are **not** here. They were submitted from
`walker-ninja-TiantongZhang` under the tags `a2-submitted` and `a3`, and that
repository has not been modified since. Per the assignment rule the tags
continue here, and `a5` is this repository's first.

### What Assignment 5 added

| | |
|---|---|
| **`trap_warning.gdshader`** | `canvas_item`. Mixes the trap sprite toward `#D63C2F` across the 0.40 s before the spikes fire — one line inside `fragment()`, driven by `warn_amount` from the trap's own state machine. |
| **`hint_bands.gdshader`** | `spatial`, `unshaded`. Two samplers bound to the same 3-texel PNG, one with `source_color` and one without, to measure what the hint is worth. |
| **`dungeon_surface.gdshader`** | `spatial`. A colour texture and a data mask, four non-texture uniforms in two `group_uniforms` groups, two materials — the same stone above and below floor 1's waterline. |
| **`standard_generated.gdshader`** | Godot's own output from *Convert to ShaderMaterial*, saved unedited, read and cited in `LANGUAGE-NOTES.md`. |
| The driver | `trap_warning_driver.gd` duplicates the `ShaderMaterial` per instance and writes one uniform at `process_priority = 100`. It reads game state and never writes it. |
| Four test suites | 99 checks, the trap suites at 30, 60 and 144 fps. |
| Four deliberate breakages | each caught by a different net — see `TEST-REPORT.md`. |
| An explainer film, 18 beats | `youtube/claude-liam-walker-the-lost-gamedev/` |

### The two findings worth the trouble

1. **`source_color` does not change the value a 2D `canvas_item` shader
   receives.** All eight predicted pixel values landed exactly, worst channel
   difference 0. H1 held; H2 was out by 20–43 counts per channel.
2. **The engine does not report `source_color` on a sampler at all** — while
   reporting it plainly on a `vec3`. Both come back from
   `get_shader_uniform_list()` as type 24, hint 17, "Texture2D". Deleting
   `source_color` from a sampler is therefore invisible to every runtime check
   and visible only in the source text and in the pixels.

`hint_range` also does not clamp a value set from code: `warn_amount = 2.0`
passed straight through and `mix()` extrapolated, so pixel B went pure
`255, 0, 0` where a clamp would have given `214, 60, 47`.

## Run it

Double-click **`run-game.bat`**, or:

```bash
godot --path godot
```

There is no standalone `.exe` — this is a Godot project, so the editor binary
runs it from `godot/project.godot`. The `.bat` finds Godot by a path relative
to itself, so moving the whole course folder is fine; separating this
repository from the Godot download is not.

The main scene is `res://game/menu.tscn`. It offers **CONTINUE**, **NEW
GAME** and **QUIT**. CONTINUE opens the Shrine with the save as it stands;
NEW GAME asks once — the button becomes `ERASE THE HALL?` — and then empties
the hall and opens it. **A new game keeps your best clear time**: the design
document makes the hall the game's progress and the best time a record, so
starting over throws away the first and not the second. Whichever button
makes sense starts focused: CONTINUE when there is something to continue,
NEW GAME when the save is untouched.

**CONTINUE opens the Shrine** —
`res://features/shrine/shrine.tscn`, the hall with three people and four
reserved places — and **E** on the stair descends to `res://game/main.tscn`,
the floor itself. Clearing it sends you back to the hall with one more
person standing in it, which is the whole of what the game is about.

**A floor is an approach and then an arena.** You come in at the west end
to spikes, ledges and three small slimes that are only in the way; a chest
sits at the far end of it. Then there is a mossy arch, and past the arch a
room nobody has swept in a long time — grass through the floor, vines down
from the dark, and the thing the floor is actually about standing in it.
**Only the boss is a person.** Floor one's is a giant slime, and what it
turns back into is Oren, the guard who went down first. The small ones
turn back into nothing, because they were never anybody.

Floors two to four are still one room with their boss in it; the approach
and the arena are floor one's so far.

**Everybody in the hall talks.** Stand next to the goddess, the blacksmith,
the merchant or anybody you have brought home and press **E**.

**On a save with nobody rescued they introduce themselves and the game** —
what the miasma did, who the four were, why hitting a boss is a rescue, and
why the forge is cold and the shelves are bare. That first conversation is
the only place the game explains itself: §8 of the design document is
[decided] that the UI says nothing, not even a floor number.

After that, **each predecessor you bring home changes what all three of them
say, once.** What changes is keyed on **who** came back — never on how many.

**The blacksmith hands something over.** Talking to him swaps you between
the sword you came in with and a staff that fires a magic bolt straight
forward, and the choice is written into the save and carried down the
stair. **Neither is the upgrade.** The sword reaches 40 px and lands on
the frame the swing's window opens; the bolt reaches about five times
that and has to fly there, so a ledge or a wall stops it and a boss can
roll it. The swing itself is the same either way — same clip, same
window, same commitment.
§2 is explicit that the room itself is the game's only progress readout, so
no line of dialogue anywhere contains a digit, and `test_dialogue.gd` asks
all seven speakers what they say in all sixteen possible states of the
roster and fails if one of them does.

> You will only see the introductions on a fresh save. If `rescued` in
> `the_lost_save.json` already has somebody in it, the hall is correctly
> showing you the second visit.

> The four predecessors' names — OREN, VASHTI, CALDER, ISOLDE — their trades,
> and every word they say are **Claude's [proposal]**, not the author's. The
> design document names nobody. They live in
> `godot/features/dialogue/dialogue_lines.gd` and changing them is editing
> that one file.

### Controls


| | |
|---|---|
| Walk | **A** / **D**, or **←** / **→** |
| Jump | **Space**, **W**, or **↑** |
| **Swing** | **J** — Assignment 7's committing action |
| **Roll** | **K** or **Left Shift** — Assignment 10's committing dodge, with i-frames |
| **Interact** | **E** — open the chest, talk to anybody in the Shrine, take the stair down |
| **Leave the Shrine** | **Esc** — back to the title screen, or out of a conversation |
| **Toggle vsync** | **F9** — prints the mode and the current FPS to the console |
| **Toggle the AI debug view** | **F10** — Assignment 9's behaviour-tree overlay |

**The swing is committed.** Once it starts it plays all 18 frames: no
cancel, no restart, and **no turn** — you may walk out of your own swing, and
jump out of it, but you may not change which way the blade is going.
`CHANGE-BRIEF.md` revision 7.0.6 argues what the walking costs, because an
earlier version locked movement and removing the lock removed the cost of
attacking; **revision 7.0.10 added the jump**, which is a smaller change than
it sounds: the jump writes `velocity.y` and nothing else, so the swing's
clock cannot notice it. That is asserted by running the same swing twice,
once jumped through and once not, and comparing the two playheads frame by
frame.

**F9 is a debug key, not a project setting.** Assignment 6 asks for the frame
rate to be compared with the effects off and on, and for that comparison to be
made without shipping the game under different settings than the one that was
measured. It reads the raw keycode off the event and adds no input action:
`test_input_map.gd` asserts the map's actions with `DebugKeys` in the tree.
**It used to say "exactly three", and Assignment 7 made it four** by adding
`attack` — a change `CHANGE-BRIEF.md` §11 predicted and recorded before it
happened. That test also used to assert only that an action *exists*; an
action can exist carrying the wrong key, or no key, so it presses every one
of them now through `Input.parse_input_event` and releases it again.


Walk into a trap's detection zone and keep walking. The trap turns red for
0.40 s and then fires; a player who does not react is hit, which is the point —
`CHANGE-BRIEF.md` revision 5.0.2 records the version of this trap that could
not hit anybody and the arithmetic that proved it.

The 3D scene is `godot/scenes/asset_showcase.tscn` (two slimes, two materials)
and the hint experiment is `godot/scenes/hint_experiment.tscn`.

## Run the checks

```bash
godot --headless --path godot --import     # once after cloning
./scripts/run-test.sh test_materials.gd 60
./scripts/run-test.sh test_trap_warning.gd 30
./scripts/run-test.sh test_trap_shader_driver.gd 144
```

**Always through the wrapper.** It is the only thing that fails on a
`SHADER ERROR` or `SCRIPT ERROR` line, which Godot prints while still exiting
0. `godot` is not on PATH on the machine this was built on; the wrapper
resolves it relative to the repository and `GODOT=` overrides it.

| Suite | fps | Checks |
|---|---|---|
| `test_hit_burst_config.gd` | 60 | 80 |
| `test_hit_burst_state.gd` | 60 | 22 |
| `test_dungeon_motes_config.gd` | 60 | 39 |
| `test_dungeon_motes_state.gd` | 60 | 19 |
| `test_step_dust_config.gd` | 60 | 63 |
| `test_step_dust_state.gd` | 30 · 60 · 144 | 26 each |
| `cost_effects.gd` | `60 300` | a table, not a pass/fail |
| `test_materials.gd` | 60 | 48 |
| `test_trap_shader_driver.gd` | 30 · 60 · 144 | 24 each |
| `test_trap_warning.gd` | 30 · 60 · 144 | 22 each |
| `test_input_map.gd` | 60 | 5 |
| `check_assets_3d.gd` | 60 | ALL PASSED, 12 measurements |

**Assignment 6's own suites are 249 checks and 301 results, 0 failures**;
Assignment 5's are 99 more and still pass unchanged. All of it from a fresh
cache with zero import errors. The step-dust and trap suites run at three
pinned frame rates because a duration or a cadence measured at one rate has
not been measured. Never add `--rendering-driver` to a test command.

**`cost_effects.gd` is not a budget.** It measures CPU wall clock in a run
that draws nothing, which is the control on a prediction — `CHANGE-BRIEF.md`
§5 predicts every effect reads ≈ 0 ms over an empty scene *by construction*,
because a `GPUParticles2D`'s process step is a shader on the card. The budgets
are GPU time, and they are read by **`gpu_cost_effects.gd`** instead — the
one test in this repository that must **not** run headless:

```bash
./scripts/run-gpu-cost.sh          # opens a real window for about ten seconds
```

It reads `RenderingServer.viewport_get_measured_render_time_gpu()`, which is
the same timestamp query the editor's Visual Profiler shows as its "Render
Viewport" row. Run headless it would report `0.000` ms for every condition
and look exactly like three effects that cost nothing, so it checks
`DisplayServer.get_name()` and refuses.

A headless run uses a dummy renderer and draws nothing: it can show that a
shader parses, what it declares, and a float on a given frame — never colour.
Everything about colour in this repository was measured in a real windowed run
and the captures are in `captures/a5/`.

## The film

`youtube/claude-liam-walker-the-lost-teach-gameai/` —
**TheLostGameAI_TiantongZhang.mp4**, 3840 × 2160, 30 fps, 26 beats,
**11:04**. Built with the course's `godot-waikthrough` workflow and the
`walker` modifier. **Explain → Show → Try**, with Show the longest act:

| Segment | Length | |
|---|---|---|
| **Show** | **3:12** | four played takes, the debug view on in all of them |
| Try | 2:49 | E1 failing, the fix, E1 passing, then E2 and E3 |
| Explain | 2:36 | the three statuses, both composites, the tree |
| bookends | 2:25 | the Walker ask, what was built, the verdict, the outro |

Five beats are engine footage from four 4K Movie Maker takes, **all four
scripted input and labelled as such on screen** — held and conditional keys
through the real input map, nothing teleported, no state written — and each
asserted its own outcome before a frame of it counted. Seven are code
panels whose text is read out of the files at build time. Seven are
evidence cards whose every figure is recomputed from the take logs and the
recorded runs; one of them carries the author's four learning objectives
**verbatim**, parsed out of `CHANGE-BRIEF.md` §3 so that an agent cannot
reword them. Its coverage contract passes the course checker at native 4K —
13 implemented features, 5 planned, 13 evidence intervals.

**What it is about is not the behaviour tree.** It is that the order of a
Selector's children is the only thing in the repository that says what the
guard cares about most — and that the one surface whose whole job is to be
looked at, the debug overlay, was drawing two things on the wrong side of a
west-facing guard while thirty-eight checks said nothing. Both are in the
film, and so is the one defect it did not fix.

**The film:** <https://northeastern-my.sharepoint.com/:v:/g/personal/zhang_tiant_northeastern_edu/IQBKVT0PYRcsRZDhS2gsI-ELAVjjoSeWCfm0Ina9DqtkdmA?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=8GcoxB>
— Northeastern OneDrive, Microsoft sign-in required. **Download the
file rather than using the web preview**: the preview re-encodes and
its bytes will not match the SHA-256 in
[`SUBMISSION.md`](SUBMISSION.md), which is the one place the link, the
exact length and the hash are recorded so they cannot disagree. A
`CHECKSUM-a9.txt` carrying the same figure sits beside it in
<https://northeastern-my.sharepoint.com/:f:/g/personal/zhang_tiant_northeastern_edu/IgDHgQ0R7sLJTr02MgVq327vAQBkZWJTQbZtVEsDHau3ajw?e=jYQ8eL>.

The reel's `BUILD-PROMPT.md` rebuilds the film from this repository.

---

## Assignment 7's film

`youtube/claude-liam-walker-the-lost-animation-gamedev/` —
**TheLostAnimation_TiantongZhang.mp4**, 3840 × 2160, 30 fps, 18 beats,
**9:30.57**. Built with the course's `godot-gamedev` workflow and the
`walker` modifier. Six code-then-result pairs: every code panel is followed
by the thing those lines produce, and no beat shows both at once. Three
beats are engine footage from three 4K Movie Maker takes, **all three
PLAYED** — held keys through the real input map, nothing teleported, no clip
seeked — and each asserted its own outcome before a frame of it counted.
Four are evidence cards whose every figure is recomputed at build time from
the committed resources, take logs and recorded runs. Its evidence ledger
passes the course checker — 72 source files, 64 exclusions, 6 components.

**What it is about is not animation.** Ten tuning revisions, nine of them
reported by the author playing the game, **none started by a test that had
been passing and started failing** — and three of those nine were facts
sitting in committed data that a read-back could have printed before the
game was ever launched. A read-back only sees the questions it was written
to ask.

**The film:** <https://northeastern-my.sharepoint.com/:v:/g/personal/zhang_tiant_northeastern_edu/IQBbhx4mHl8cSrUqTIlVUgHwAdybE_PeGflgaAEsYJrXI2Q?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=GojodN>
— Northeastern OneDrive, Microsoft sign-in required. Download the file
rather than using the web preview: the preview re-encodes and its bytes will
not match the SHA-256 in `SUBMISSION.md`, which is the one place the link,
the exact length and the hash are recorded so they cannot disagree.

Rebuild it with that reel's `BUILD-PROMPT.md`, which includes the two
carried-over scripts that must **not** be run.

**Assignment 7's film (particle effects, tagged `a6.1`) is still here:**
`youtube/claude-liam-walker-the-lost-particles-gamedev/` —
**TheLostParticles_TiantongZhang.mp4**, 3840 × 2160, 30 fps, 20 beats,
**10:19.00**.
Six code-then-result pairs: every code panel is followed by the thing those
lines produce, and no beat shows both at once. Five beats are engine footage
from three 4K Movie Maker takes, each of which asserted its own outcome before
a frame of it counted; four are evidence cards whose every figure is
recomputed from committed capture frames at build time. Its evidence ledger
passes the course checker — 67 source files, 40 exclusions, 6 components. (66 at tag `a6`; the 67th is `tests/gpu_cost_effects.gd`.)

The link, the exact length and the SHA-256 are in `SUBMISSION.md`, which is
the one place they are recorded so they cannot disagree. Rebuild it with that
reel's `BUILD-PROMPT.md`.

**Assignment 5's film is also still here:**
`youtube/claude-liam-walker-the-lost-gamedev/` —
**TheLostShaders_TiantongZhang.mp4**, 3840 × 2160, 30 fps, 18 beats. Six
code-then-result pairs: every code panel is followed by the thing those lines
produce, and no beat shows both at once. Its evidence ledger passes the course
checker.

The link, the exact length and the SHA-256 are in `SUBMISSION.md`, which is the
one place they are recorded so they cannot disagree.

Rebuild it with `youtube/claude-liam-walker-the-lost-gamedev/BUILD-PROMPT.md`,
which is the actual command sequence, including the two carried-over scripts
that must **not** be run.

## Ownership — who wrote what

**`godot/shaders/` is written by hand by the author and never by an agent.** No
agent creates, edits or reformats a `.gdshader`;
`git diff --stat godot/shaders/` across any agent commit must print nothing,
and `git log --format='%h %an' -- godot/shaders/` returns four commits, all
mine, with no co-author trailer. `LANGUAGE-NOTES.md` is mine too.

Everything else — the trap's state machine, the driver, the four test suites,
the capture rigs, the film's beat sheet and these documents — is Claude Code's
work under my review, and `SOURCES.md` §7 lists it file by file.

## Layout

```
godot/            the Godot project
  game/           menu.tscn (the front door), main.tscn (the floor), the backdrop
  scenes/         asset_showcase.tscn, hint_experiment.tscn
  features/       player, traps, enemy, chest, exit, shrine, dialogue, save,
                  floor/  -- four FloorSpec resources; one scene becomes any of them
                  weapon/ -- the sword and the staff, and the bolt the staff fires
  shaders/        the four .gdshader files      (hand-written; see Ownership)
  assets/         sprites, textures, models
  tests/          headless check scripts
  tools/          in-engine capture and texture rigs
captures/a5/      the windowed-run captures and their reports
evidence/         the four deliberate breakages and what each one printed
scripts/          film and evidence build chain      (see TOOLCHAIN.md)
tools/            sprite, Blender and audit scripts  (see TOOLCHAIN.md)
youtube/          the explainer film and its documents
```

## The documents, and what each is for

| File | What is in it |
|---|---|
| `SUBMISSION.md` | The assignment's answers, the film link and its SHA-256 |
| `CHANGE-BRIEF.md` | Each assignment's specification, committed **before** its first agent prompt, with dated revisions appended rather than edited in place. A5's four, A6's six, A7's eight |
| `TEST-REPORT.md` | Every suite, every rate, every count, and every mutation — A5's four, A6's two, A7's five plus the fresh-cache one |
| `TUNING.md` | The tuning loop. One revision per entry, each with **what I saw in the running game, in my own words, before Claude read anything**, and my verdict at the end |
| `LANGUAGE-NOTES.md` | The language answers, in the author's own words |
| `ATTRIBUTION.md` | Every asset, its origin and its licence |
| `SOURCES.md` | Where every file came from — mine, Claude's, or Godot's |
| `FRICTIONAL.md` | Dated log of the design thinking, written the same day |
| `TOOLCHAIN.md` | What was carried over from walker-ninja and what state it is in — **two of those scripts rewrite the other repository; read it before running anything in `scripts/`** |
| `CLAUDE.md` | The agent brief. Drafted by the session that built the repository; the author's review is a separate commit, and `tools/check_claude_refs.py` asserts all **64** claims in it by content, in both directions |
| `CONCEPT.md` | The game in one page, with dated revisions appended |
| `ASSET-LOG.md` | Per-asset log. Empty by fact, not by neglect: every asset here is code-written or the author's own, so there is no prompt or licence to log |
| `PROMPTS.md` | The build prompts used, archived |

## Known limitations

### Assignment 9

- **No tryout.** Nobody has worked through `teach/TUTORIAL.md`. Every claim
  in this repository about what a learner will find hard is **predicted**,
  and `teach/REPORT.md` labels it so in six places. The assignment allows
  this and states the consequence; nothing here is evidence that the
  package teaches.
- **The player's sword only hits east.** `player.tscn` puts `Hitbox` at
  (10, −4) as a direct child of `Player`, `player.tres` keys only
  `Hitbox:monitoring`, and the mirror `player_anim.gd` applies is
  `Rig.scale.x`, which the hitbox is not inside. Measured, not read.
  **Not fixed**: that file is Assignment 7's, tagged and submitted, and
  moving a gameplay hitbox out of a presentation node needs a named
  exception in a brief that is already committed. The guard's own strike had
  the same defect and that one *is* fixed, because it is this assignment's
  code.
- **The guard can see through walls**, because the room has no interior
  geometry to see through. Revision 9.0.1 made sight a facing cone for that
  reason, and adding occlusion is the tutorial's closing challenge — in the
  teaching arena, which has a pillar waiting.
- **One guard in the room.** The design allows eight and the cost script
  measures eight; a 640 × 360 room with eight guards is a different game.
- **No blackboard and no `RUNNING` memory across ticks.** An action that
  wants to remember something stores it on the guard. That works and does
  not scale to two agents sharing a plan.
- **Nothing interrupts the strike.** No stagger, no hit reaction, no flee
  branch. The flee branch is the tutorial's second challenge.
- **The cost figure is an over-estimate with a wide band.** 0.0070–0.0087 ms
  per agent per decision tick across six runs against a 0.1000 ms budget —
  and the empty-scene control itself moved 100.7 to 135.8 µs across those
  six, which is more than the whole guard cost it is subtracted from. It is
  wall time around `process_frame`, so it includes the guards' movement and
  their area updates.

### Assignment 7

- **The run cycle alternates; it does not stride.** Measured: across 88° of
  rotation the foot moves about **10 px**, against a **24 px** step. The leg
  is 8.6 px long with its foot almost directly under the hip, so rotating it
  mostly changes its apparent length. No key value fixes this — drawing a
  longer leg would, and that is a change to the character's art.
- **A swing with a direction held used to slide, and no longer does.** The
  legs have their own `AnimationPlayer` since revision 7.0.9, so a moving
  swing keeps its gait. It needed no `AnimationTree` — what it needed was to
  notice that the rule is *one authority per node*, not one player per
  scene, and that `p6-windup` and `p7-live` could be cut legless the same
  way `p2-run` already was.
- **The hitbox can hit nothing.** This room has no enemy. The window is
  real, opened and closed by a discrete track on the clip's own timeline and
  asserted at every boundary; what it would *do* is a later assignment.
- **`roll`, `cast` and combo-2/3** from `GDD.md:393` are not built. One
  swing is one committing action. **A10 built the roll** — `test_roll.gd`,
  64 checks — so of the three only `cast` and combo-2/3 are still missing.
  The line is corrected rather than rewritten: it was true when written.
- **The idle-mode clock's jitter is not measured**, only its one-step
  offset. `--fixed-fps` locks the render tick to the physics tick, so every
  run of the measurement is identical; the variance needs a windowed run.
- **`godot/tests/test_keyboard.gd` does not load.** It preloads
  `res://game/session.gd`, a file from `walker-ninja` that has never existed
  here, and has been unloadable since the game changed on 2026-10-17. It is
  not in the suite `CLAUDE.md` names. Recorded rather than deleted.

### Assignment 6

1. **The GPU figures are a ceiling, not a price.** The budgets are met —
   the whole frame at the design ceiling is 0.022 ms against a combined
   0.60 ms, `CHANGE-BRIEF.md` revision 6.0.6 — but the per-effect
   differences are below the instrument's own floor, and the run proves it
   twice: Effect B measured twice drifts as much as A and C cost in total,
   and "all three" measures cheaper than Effect B alone. One by-eye
   cross-check in the Visual Profiler, of the instrument rather than of the
   effects, is still outstanding.
2. **Effect B and Effect C have not completed a tuning revision.** B's r0
   verdict was *keep*, with no setting changed; C has a reading and no author
   verdict. The assignment asks for at least one observation-driven revision
   per effect, and only Effect A has one.
3. **Both B and C drift dust below the floor line** — 14–22 % of the motes
   and 11–29 % of the step dust, measured against a field-off control.
   Neither is visible in play; both are in `TUNING.md` with candidate
   one-setting fixes.
4. **Three effects instead of the two the assignment asks for**, and Effect C
   is the least settled of them.
5. **A5's evidence checker fails on `main` by construction**, from the first
   file this assignment added under `godot/`. The `a5` tag is unaffected and a
   clone of it still passes; `CHANGE-BRIEF.md` §0.3 verified this by
   experiment before any of A6 was built.
6. **One claim in the A6 film overstates its reason.** `FACTCHECK.md` in the
   reel records it: three of the six emitters carry both a colour ramp and a
   scale curve, not one. The narration was corrected; `TEST-REPORT.md`, which
   said the same thing, carries a dated correction rather than a silent edit.

### Assignment 5, carried forward

1. **The slice has no audio and no art beyond code-drawn blocks.** Assignment
   5's boundaries put the player, the HUD and the audio outside this change,
   and "boundaries kept" is a scored line. The port from `walker-ninja` is
   Assignment 6's first work.
2. **No normal map, so no curl check.** `CHANGE-BRIEF.md` §8 chose code-written
   textures, which forgoes the Poly Haven calibration pair the check needs.
   Said in the specification, not discovered afterwards.
3. ~~**One human judgement is still open.**~~ **Closed 2026-10-28:**
   `tint` at 0 breaks the look — the albedo is multiplied to black and the
   flooded slime reads as a silhouette rather than as stone. The other three
   uniforms only change it. `TEST-REPORT.md` limitation 4 carries the full
   wording, and the film says it too.
4. **The retrigger exploit.** A player who steps off the detection zone and
   back on restarts the warning every time and is never hit. Accepted in
   revision 5.0.1 as the price of "every trigger gets its own full warning".
5. **Six claims in the film are reasoning, not measurement**, and
   `FACTCHECK.md` lists them in one place rather than leaving them mixed in.
   It was four until B03A and B11A were written on 2026-10-28, each of
   which added one; the list is the authority and the film's own verdict
   panel was corrected to match it, not the other way round.
