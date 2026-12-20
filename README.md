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
| Design document | **[`GDD.md`](GDD.md) — in this repository as of A10.** It was outside it, and in no git repository at all, from A4 until 2026-12-19. §0 of it is the status pass: every feature labelled TESTED, IMPLEMENTED, CHANGED, PROPOSED or HUMAN, and §0.4 corrects the renderer row that said GL Compatibility for two months |
| Licence | **MIT** for my own contributions — [`LICENSE`](LICENSE). One file is not mine and not MIT: `godot/assets/music-loop.ogg` is Suno's, personal and non-commercial only |
| Current tag | **`a10`** |

---

## What this repository is at the `a10` tag

**Assignment 10 — the final project.** The game the design document describes
is finished: **four floors, four bosses, the hall that fills up, and an
ending.** Around it, the three layers this project had never had — something
that persists, a front door, and an export.

### What A10 added, in the order it was built

| | |
|---|---|
| The win condition | purify the boss → it throws the key → carry the key to the door (§9.0.7) |
| The roll | 0.300 s committed, i-frames 0.050 → 0.250, **twice the guard's strike window**. They are `collision_layer`, so every attacker misses without knowing the roll exists (§9.0.8) |
| The chest | three states, contents eject into the room as physical objects. **There is no inventory and that is the design** (§9.0.9) |
| The Shrine | `menu → hall → floor → hall`. Three people, four reserved places, a fixed camera and no `CanvasLayer`. **The room is the progress bar and nothing in it prints a count** (§9.0.10) |
| Dialogue | everybody talks. A line may react to **who** is home, never to **how many** (§9.0.11, §9.0.12) |
| Two title buttons | CONTINUE and NEW GAME, and NEW GAME asks once before it empties the hall (§9.0.13) |
| Four floors | **one scene and four `FloorSpec` resources**, not four scenes. Floor one's spec reproduces the hand-built scene exactly (§9.0.14) |
| A floor must be crossable | the author was stuck in thirty seconds and 82 checks had nothing to say. `audit_jump_reach.gd` measured 39 / 58 / 44 px, and section J now walks the player across each floor for real (§9.0.15) |
| Four bosses | one tree, four ways of using it. Every number read off that predecessor's trade rather than dialled for difficulty (§9.0.16) |
| The staff | a weapon changes what a swing **does**, never the swing (§9.0.17) |
| Approach and arena | a floor is small monsters, then an arch, then the room the floor is about. **`is_boss` decides exactly two things** (§9.0.18–§9.0.22) |
| Three verbs | blade, bolt, and a pillar of fire that starts where the **player** is. Three disjoint bands, one tree (§9.0.19, §9.0.21) |
| Chains and bursts | *N beats, spacing S, continued by the clock and never by the tree*, so a commitment cannot be walked out of (§9.0.22) |
| The ending | four of four home seals the stair, and everybody except the goddess goes up (§9.0.23) |
| Two sword upgrades | the merchant hands them over, with a `!` over his head when one is waiting (§9.0.24, §9.0.25) |
| Assignment 3, on the title screen | the Blender torch turns beside the title. See *The three Blender assets*, below |

### The pitch ledger

Assignment 8's `pitch/PROJECT-BRIEF.md` §B listed sixteen things under *will
exist*, with the line *"Nothing in this list has been started."*
`CHANGE-BRIEF.md` §5 predicted what would happen to each. **This is what
actually happened.**

| # | §B item | Predicted | **Actual** | Evidence |
|---|---|---|---|---|
| 1 | Enemy | delivered | **delivered** | `features/enemy/guard.gd`; `test_guard_bt.gd` 53 |
| 2 | Enemy behaviour | delivered | **delivered** | a behaviour tree from scratch, four bosses on one tree |
| 3 | A title screen | delivered | **delivered** | `game/menu.tscn`; `test_menu.gd` 55 |
| 4 | State that survives them | delivered | **delivered** | `features/save/`; `test_save_rules.gd` 24 |
| 5 | Any export at all | delivered | **delivered** | a preset, an inspected pack, a kept release error |
| 6 | The corrected GDD renderer row | delivered | **delivered** | `GDD.md` §0.4 |
| 7 | Scene transitions | **changed** — "menu → room → menu only. Not floor to floor." | **delivered in full** — menu → hall → floor → hall, four floors, plus the ending. **The prediction that narrowed it was wrong** | `test_shrine.gd`, `test_floors.gd`, `test_ending.gd` |
| 8 | An end screen | changed — on the menu, not its own scene | **changed, exactly as predicted** | `features/ui/overlay.gd` |
| 9 | The roll and its i-frame window | dropped — "a new player state invalidates `test_swing_edges.gd`'s 60 checks" | **delivered.** The stated reason was checked and was false: that suite is **67 checks and all 67 pass** (§9.0.8) | `test_roll.gd` 64 |
| 10 | A boss in two forms | dropped — "no time" | **delivered ×4** | `test_boss_room.gd`, `test_floors.gd` K |
| 11 | The purification beat | dropped — "depends on the boss" | **delivered** | `guard.gd::_purify()` |
| 12 | The floor key and a door that checks for it | dropped — "depends on a second floor" | **delivered** | `test_floor_exit.gd` G |
| 13 | A chest that ejects | dropped — "no inventory exists to eject into" | **delivered.** The reason was backwards: the absence of an inventory is the feature, [decided] twice in the GDD (§9.0.9) | `test_chest.gd` |
| 14 | The shrine, the goddess and the four outlines | dropped — "art and narrative scope, not systems" | **delivered.** A category error: the four outlines are the readout of a persisted roster (§9.0.10) | `test_shrine.gd` 84 |
| 15 | The outline that becomes a person | dropped — "depends on 14" | **delivered ×4** | `Shrine.FACES`, four textures |
| 16 | The flooded tileset and its cold light | dropped — "a tileset is not a system" | **delivered**, and three more besides | `test_floors.gd` A |

**Fifteen delivered, one changed, none dropped.**

**The prediction's own count was wrong, and that is worth saying.** §5's prose
reads *"Six delivered or changed, ten dropped"* under a table whose rows are
six delivered, two changed and eight dropped. **Eight and eight.** That is the
fourth thing in §5 found not to survive being read — rows 9, 13 and 14 each
carried a reason that was false, backwards or a category error, and the
summary line could not add up its own table. §5's header says *"the prediction
is not the grade"*; this is the strongest evidence for that sentence in the
file.

### The state claimed, and the evidence for it

**SOURCE-READY, not export-ready.** `CHANGE-BRIEF.md` §4 predicted exactly
this before any of it was run, and all three predictions held.

| | |
|---|---|
| Target, renderer | **Windows Desktop, Forward+.** No renderer switch, decided in `pitch/PROJECT-BRIEF.md` §6 before this assignment existed |
| `export_presets.cfg` | committed at `godot/export_presets.cfg`. Excludes `tests/`, `tools/`, `previews/`, `scenes/` and `*.md`. **No credentials** — `.godot/export_credentials.cfg` is gitignored and nothing in the preset carries an identity |
| `--export-pack` | **succeeds.** 326 entries, 1,011,540 bytes uncompressed. Verified: zero entries under any excluded directory |
| `--export-release` | **fails, and the error is kept** at `evidence/a10/export-release.log`: *"在预期路径处未找到导出模板 … 4.7.2.stable/windows_release_x86_64.exe"*. Export templates for 4.7.2 are about 1.3 GB and are not installed on this machine |
| What this does **not** show | that an exported build runs anywhere. There is no exported build. Every number in `TEST-REPORT.md` and `PERFORMANCE.md` was measured on the source under the editor binary |

### The three Blender assets

Assignment 3's `slime.glb`, `spike_trap.glb` and `torch.glb` have been in this
repository since `a5`, measured by `check_assets_3d.gd`, and instanced only by
`scenes/asset_showcase.tscn` — **a scene the game never navigates to.**

**The export pack is what turned that from an argument into a number.**
`export_filter` is `all_resources`, so all three ship whatever any scene does,
while the one scene that used them is excluded. The player's build carried a
megabyte of 3D that nothing could load.

So **the torch is on the title screen**, turning once every twelve seconds in
its own `SubViewport`, from the first frame of every session. It takes no
focus and ignores the mouse, so the keyboard-only three-button ring is
unchanged; `test_menu.gd` F asserts both, and asserts that the model's
`scene_file_path` ends in `torch.glb` rather than trusting that something
3D-shaped is there.

**The slime and the trap are still only in the showcase scene**, and that is
a decision rather than an oversight: both have 2D counterparts the player
meets in the dungeon, and a lit 3D copy of either beside the title would read
as the same thing drawn twice.

### The save rules, in one table

Written in `CHANGE-BRIEF.md` §3 **before any save code existed**, which is the
design work Module 15 says must come first.

| | |
|---|---|
| Path | `user://the_lost_save.json`, and **the path is injectable** |
| Fields | `version`, `best_guard_clear_s`, `rescued`, `weapon`, `weapon_tier` — the last three **additive at version 1**, absent when empty |
| Rule 1 | **read `version` before any other field.** A newer file is never overwritten |
| Rule 2 | validate the whole file before changing live state |
| Rule 3 | warn and stay playable on any failure. No modal, no stop |
| Rule 4 | write `…json.tmp`, then rename over the old file |
| Rule 5 | **tests never touch the real `user://`.** Every suite sets its own path, and `test_save_rules.gd` asserts the real save folder is unchanged |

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

## Install

Three steps on a clean machine. There is nothing to `pip install` and no
package manager: this is a Godot project and the engine binary is the
toolchain.

```bash
# 1. the source
git clone --branch a10 https://github.com/TiantongZhang1/walker-the-lost-TiantongZhang
cd walker-the-lost-TiantongZhang

# 2. the engine - Godot 4.7.2.stable, standard build (NOT .NET/Mono).
#    https://godotengine.org/download/archive/4.7.2-stable/
#    Put the extracted binary beside this repository, so that
#    ../Godot_v4.7.2-stable_win64.exe/ sits next to it. run-game.bat and
#    scripts/run-test.sh both resolve it by that relative path; set
#    GODOT=/path/to/godot to override.

# 3. import the three Godot projects once each
godot --headless --path godot            --import
godot --headless --path teach/solution   --import
godot --headless --path teach/starter    --import
```

After step 3, `git status --short` is **empty**: every file an import
generates is committed. If it is not, something is wrong with the clone.

**Versions matter.** The engine must be **4.7.2.stable**; a different 4.x
re-serialises `.tres` and `.tscn` files on import and `git status` stops
being empty. Export templates are **not** needed to run or test the game -
see [the state claimed](#the-state-claimed-and-the-evidence-for-it).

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

**All four floors have an approach and an arena**, and each boss fights
differently inside the same behaviour tree. Floor two's robot swings a blade
and fires an electromagnetic wave; floor three's necromancer adds a pillar of
fire that starts where **you** are standing, so backing away is not an answer
to it; floor four's bishop swings twice in a row and fires a three-shot
barrage. The small monsters change with the floor — slimes, mechanical
crawlers, skeletons, and pilgrims who pray at you from a distance.

**Everybody in the hall talks.** Stand next to the goddess, the blacksmith,
the merchant or anybody you have brought home and press **E**.

**On a save with nobody rescued they introduce themselves and the game** —
what the miasma did, who the four were, why hitting a boss is a rescue, and
why the forge is cold and the shelves are bare. That first conversation is
the only place the game explains itself: §8 of the design document is
[decided] that the UI says nothing, not even a floor number.

After that, **each predecessor you bring home changes what all three of them
say, once.** What changes is keyed on **who** came back — never on how many.

**The blacksmith swaps your weapon.** Talking to him moves you between the
sword you came in with and a staff that fires a magic bolt straight forward,
and the choice is written into the save and carried down the stair.
**Neither is the upgrade.** The sword reaches 40 px and lands on the frame
the swing's window opens; the bolt reaches about five times that and has to
fly there, so a ledge or a wall stops it and a boss can roll it. The swing
itself is the same either way — same clip, same window, same commitment.

**The merchant reforges it, twice.** When the roster has earned an upgrade a
yellow **`!`** appears over his head; talk to him and he hands it over. The
first makes the blade longer, after floor one. The second throws the cut —
the swing launches a crescent that flies on past the steel — after floor
three. A reforge is not a new weapon: the save still records which *line* you
chose, and which tier you have actually collected is a second number, because
"has the player been to see him" is derivable from nothing else.

**The weapon you are holding is drawn in the corner of the HUD**, under the
health pips. It is a second 16 × 16 picture per weapon rather than the blade
sprite, because the blade is three pixels wide and scales to a line.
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

## Run the checks (the tests)

```bash
godot --headless --path godot --import            # once after cloning
godot --headless --path teach/solution --import   # and these two, or
godot --headless --path teach/starter  --import   # the teach checks will not parse
./scripts/run-test.sh test_materials.gd 60
./scripts/run-test.sh test_trap_warning.gd 30
./scripts/run-test.sh test_trap_shader_driver.gd 144
```

> **A clean clone needs three imports, not one, and this line is new at
> `a10`.** `teach/solution` and `teach/starter` are separate Godot projects
> with their own `.godot/` caches, and `class_name` resolution comes out of
> that cache. Without their own import the exercise checks fail with
> `Could not find type "Guard"` — **a `SCRIPT ERROR`, not an assertion**,
> which is the one way a starter check is allowed not to fail. It was found
> by cloning this repository into an empty folder on 2026-12-19 and running
> the documented steps, which is the only way it could have been found.

**Always through the wrapper.** It is the only thing that fails on a
`SHADER ERROR` or `SCRIPT ERROR` line, which Godot prints while still exiting
0. `godot` is not on PATH on the machine this was built on; the wrapper
resolves it relative to the repository and `GODOT=` overrides it.

| Suite | fps | Checks |
|---|---|---|
| `test_boss_room.gd` | 30 · 60 · 144 | 189 each |
| `test_upgrade.gd` | 30 · 60 · 144 | 153 each |
| `test_floors.gd` | 30 · 60 · 144 | 145 each |
| `test_volley.gd` | 30 · 60 · 144 | 111 each |
| `test_dialogue.gd` | 30 · 60 · 144 | 93 each |
| `test_weapon.gd` | 30 · 60 · 144 | 93 each |
| `test_ending.gd` | 30 · 60 · 144 | 85 each |
| `test_shrine.gd` | 30 · 60 · 144 | 84 each |
| `test_chest.gd` | 30 · 60 · 144 | 64 each |
| `test_roll.gd` | 30 · 60 · 144 | 64 each |
| `test_floor_exit.gd` | 30 · 60 · 144 | 48 each |
| `test_chain.gd` | 30 · 60 · 144 | 45 each |
| `test_pillar.gd` | 30 · 60 · 144 | 43 each |
| `test_step_dust_state.gd` | 30 · 60 · 144 | 26 each |
| `test_trap_shader_driver.gd` | 30 · 60 · 144 | 24 each |
| `test_trap_warning.gd` | 30 · 60 · 144 | 22 each |
| `test_player_clips.gd` | 60 | 82 |
| `test_hit_burst_config.gd` | 60 | 80 |
| `test_swing_clip.gd` | 60 | 79 |
| `test_swing_edges.gd` | 60 | 67 |
| `test_step_dust_config.gd` | 60 | 63 |
| `test_menu.gd` | 60 | 55 |
| `test_guard_bt.gd` | 60 | 53 |
| `test_materials.gd` | 60 | 48 |
| `test_dungeon_motes_config.gd` | 60 | 39 |
| `test_input_map.gd` | 60 | 31 |
| `test_player_states.gd` | 60 | 26 |
| `test_save_rules.gd` | 60 | 24 |
| `test_hit_burst_state.gd` | 60 | 22 |
| `test_combat_feedback.gd` | 60 | 20 |
| `test_dungeon_motes_state.gd` | 60 | 19 |
| `test_run_loop.gd` | 60 | 16 |
| `test_health_pips.gd` | 60 | 14 |
| `check_assets_3d.gd` | by hand | ALL PASSED, 12 measurements |
| `cost_effects.gd`, `cost_behaviour_tree.gd`, `cost_floors.gd` | `60 300` | tables, not pass/fail — `PERFORMANCE.md` |
| `gpu_cost_effects.gd` | `./scripts/run-gpu-cost.sh` | **windowed only** |
| `audit_jump_reach.gd`, `audit_sight_boundary.gd`, `audit_swing_reach.gd` | by hand | they print numbers and assert nothing |

**The whole sweep is 4,605 assertions across 33 suites, 0 failures** — 2,027
at 60, and 2,578 more at 30 and 144 for the sixteen suites that move
something. Sweep with `ls godot/tests/*.gd`, never a remembered list.

> **`test_keyboard.gd` prints no count and has not since before this
> assignment.** It preloads `res://game/session.gd`, a `walker-ninja` file
> that has never existed in this repository. It is listed here rather than
> left out of the count.

### Assignment 9's teaching package

```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_composites.gd 60
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh test_e1_composites.gd 60
```

**Every exercise check must disagree between the two**, and all three do:

| Check | `teach/solution` | `teach/starter` |
|---|---|---|
| `test_e1_composites.gd` | **5 checks, 0 failures** | **3 assertion failures** |
| `test_e2_condition.gd` | **4 checks, 0 failures** | **4 checks, 1 failure** |
| `test_e3_priority.gd` | **4 checks, 0 failures** | **4 checks, 1 failure** |

Every starter failure is **an assertion**, not a `SCRIPT ERROR` — a starter
that crashes teaches nothing about the exercise. `teach/starter`'s E2 prints
*"TargetInSight on a target 71 px in front: SUCCESS"*, which is the bug the
exercise is about.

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

## The two Assignment 10 films

**Both are built.** They are 4K masters and `.gitignore` keeps masters out
of GitHub, so each reel directory holds its beat sheet, its evidence ledger,
its fact-check and the build chain that reproduces the film; the files
themselves go to Canvas with their SHA-256 in
[`SUBMISSION.md`](SUBMISSION.md).

| | `godot-waikthrough` | `godot-gdd` |
|---|---|---|
| Reel | `youtube/claude-liam-walker-the-lost-walkthrough/` | `youtube/claude-liam-walker-the-lost-gdd/` |
| Title | **TheLostPlayed_TiantongZhang** | **TheLostDesign_TiantongZhang** |
| Length | **7:31** (451.07 s) | **13:59.7** (839.70 s) |
| Beats | 30, of which 25 are played capture | 28, of which 10 are played capture |
| What it is | 25 of the 85 built features, played. **Not a complete walkthrough**, and it says so on screen | all **11** sections of `GDD.md` against the build, with **9 passages quoted exactly**; then the pitch ledger (B22), the technique, save rules and export state (B23), and a Verdict beat naming **the five Supervisory Capacities** with a commit each (B25) |
| Its ledger | `coverage.json` — one feature, its evidence interval, its take | `gdd-evidence.json` — every heading, every excerpt's line range, every file hashed |
| Its checker | `./art godot-waikthrough --check` | `./art godot-gdd --check --gdd GDD.md` |

**Both films:** <https://northeastern-my.sharepoint.com/:f:/g/personal/zhang_tiant_northeastern_edu/IgCWFNpU13HsQLAiE5jhMvDaAQ_GaR8yqjCFIprk4rgHnoI?e=RjdVAW>
— Northeastern OneDrive, Microsoft sign-in required. `CHECKSUM-a10.txt` is
in the same folder. **Download each file to verify its checksum; do not hash
the web preview**, which OneDrive re-encodes. The masters are 159 MB and
129 MB and `.gitignore` keeps them out of GitHub.

**The GDD film's last three additions are the assignment's questions, not the
document's.** The brief asks Film 2 for four things and the first cut answered
one of them well; B22, B23 and B25 were written and rendered afterwards, which
took the film from 25 beats to 28. `FRICTIONAL.md`'s 2026-12-20 entry and the
reel's own `PROMPTS.md` §5a are the record of that, including what it cost.

**The GDD film rendered no footage.** Its ten gameplay beats are windows
into the walkthrough reel's fourteen 4K takes, hardlinked so that a reviewer
comparing the two reels is comparing two readings of **one run** rather than
two runs.

`GDD.md` §0's 108-row status table is the second film's spine. The count is
not remembered anywhere: `python -X utf8 scripts/build_gdd_beat_sheet.py
--count` reads §0.5, prints every label, prints **two independent
derivations** of the built total and exits nonzero if they disagree. Both
films say **85 built of 108**.

The three earlier films are below, each with its link, its length and its
SHA-256 in [`SUBMISSION.md`](SUBMISSION.md).

---

## Assignment 9's film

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
  tests/          headless check scripts, the capture rigs, the audits, the cost scripts
  tools/          in-engine capture and texture rigs
  export_presets.cfg   the Windows Desktop preset; excludes tests/ tools/ previews/ scenes/
design/images/    the GDD's two figures
evidence/a10/     the kept --export-release error, the inspected pack listing, every cost run
captures/a5/      the windowed-run captures and their reports
evidence/         the four deliberate breakages and what each one printed
scripts/          film and evidence build chain      (see TOOLCHAIN.md)
tools/            sprite, Blender and audit scripts  (see TOOLCHAIN.md)
youtube/          the explainer film and its documents
```

## The documents, and what each is for

| File | What is in it |
|---|---|
| `GDD.md` | **The design document**, with §0's status pass over all 108 features and the corrected renderer row |
| `LICENSE` | MIT for my contributions, and the one file that is not mine |
| `PERFORMANCE.md` | A6's particle cost and A9's AI cost re-run on the final build against their `a6` and `a9` numbers, plus `cost_floors.gd` — what a finished floor costs, which nothing had measured |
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

### Assignment 10

**The two films are not built.** See the section above; 26 points.

**There is no exported build.** The claim is **source-ready**, the evidence is
a kept `--export-release` error, and §4 of `CHANGE-BRIEF.md` predicted exactly
that before anything was run. Export templates for 4.7.2 are about 1.3 GB and
installing them is the author's call.

**Twenty-one of the design document's 108 features were never built**, and
`GDD.md` §0.2 names the five that matter: the three-hit combo on hold, MP and
magic that costs it, the four signature weapons the predecessors were meant to
hand over, floor two's sinking ground, and the music that grows with the hall.
None of them is claimed at partial credit.

**Gold buys nothing.** It is earned, counted, zeroed on death and saved — the
whole economic half of §7.5's "the real gamble" has no stake in it, because
the merchant sells nothing. He reforges instead, free.

**No floor has ever been timed.** `GDD.md` §3 says a floor should take fifteen
to twenty-five minutes and nobody has measured one. The only duration this
game saves is `best_guard_clear_s`, which times a boss fight, not a floor.

**No screen reader has ever been tried, and there is no gamepad.** Every
input in `godot/project.godot` is a key or a mouse button; no joypad event is
bound to any action.

**`test_keyboard.gd` prints no check count** and has not since before this
assignment: it preloads `res://game/session.gd`, a `walker-ninja` file that
has never existed here.

**`godot --headless --import` warns of a UID duplicate** between
`previews/swing_preview.tscn` and `previews/swing_move_preview.tscn`. Both are
A6 preview scenes, which `CLAUDE.md` puts out of scope for an agent, and both
are excluded from the export. It is recorded rather than fixed.

**A screen reader was never tried.** The buttons carry `accessibility_name`
and `test_menu.gd` D asserts it; what a screen reader actually announces is
untested, and Godot's support for it is experimental.

**No gamepad.** §10 of the GDD says "keyboard and gamepad". No joypad event is
bound to any action.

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


## License

**MIT**, for my own contributions - the full text is in
[`LICENSE`](LICENSE).

**One file is not mine and not MIT.** `godot/assets/music-loop.ogg` was
generated on Suno's free tier; Suno retains ownership and it is **personal
and non-commercial use only**, recorded in [`ATTRIBUTION.md`](ATTRIBUTION.md)
section 1.7. Deleting it breaks only the music. Every upstream licence the
project inherited is kept and named in [`SOURCES.md`](SOURCES.md).

## AI use

Three generative models were used and they are scored apart:
**Claude Code (Opus 5)** wrote the GDScript, the tests, the tooling and the
documentation prose across twenty-five specified runs; **Suno v6-mini** made
the music bed; **GPT-6** made eight character poses in Assignment 7, and on
2026-12-19 **OpenAI Codex (GPT-6)** redrew the game's sprites by writing
Python generators rather than images.

The full disclosure - what each model did, what I specified, what I accepted,
modified or rejected, and the five Supervisory Capacities - is in
[`SOURCES.md`](SOURCES.md) and [`FRICTIONAL.md`](FRICTIONAL.md). The short
version is in [`SUBMISSION.md`](SUBMISSION.md): **I specified and judged; the
models built.**
