# CLAUDE.md

Godot 4 game repository, GDScript, project in `godot/`.

## Project context

Every fact carries the file it came from. Check them; do not trust them.

| Fact | Value | Reference |
|---|---|---|
| Engine, renderer | Godot **4.7.2.stable.official** `ed1daf0bf`, **Forward+** | the banner every `scripts/run-test.sh` run prints; `godot/project.godot:15` |
| Main scene, the room | `res://game/menu.tscn` is the front door; the room is `res://game/main.tscn`. 640 × 360, nearest-neighbour | `godot/project.godot:14` `:19` `:80` |
| **Physics tick** | **60** — `physics_ticks_per_second` is unset, so the engine default | `godot/project.godot`, no `[physics]` section |
| Player | 16 px = 1 m; `SPEED = 96.0`, `JUMP_VELOCITY = -260.0`, `GRAVITY`, `health`, `signal died` | `godot/features/player/player.gd:32` `:51` `:52` `:53` `:108` `:35` |
| Step-dust stride | `stride_px = 24.0` — the cycle's frame rate is derived from it | `godot/game/main.tscn`, node `StepDustDriver` |
| Trap timings | 0.40 + 0.18 + 0.22 + 0.60 = **1.40 s** | `godot/features/traps/spike_trap.gd:39` `:40` `:41` `:42` |
| Guard, decision tick | behaviour tree, **every 6th physics frame = 0.100 s**; sight is a **band** — acquire `SIGHT_PX` 72, release = acquire + `SIGHT_BAND` 12, **derived from the PLAYER's speed so it transfers to any radius** | `godot/features/enemy/guard.gd`; `git show a9:CHANGE-BRIEF.md` §4.4 |
| **Four bosses, one tree (A10)** | Speed/sight/reach/cooldown/dwell are per-floor `@export`s defaulting to floor one's constants; the tree, tick and strike window are not. **`strike_px` sizes the `Attack` box** — one number, two consumers. **Assert what the NODE holds, never what the `.tres` says**: `guard_sight_px` shipped for a whole run with no reader, `volley_burst` nearly did. **A chain and a burst are one idea**: N beats, spacing S, continued by the CLOCK in `_physics_process` and never by the tree, cooldown starting on the LAST beat — so a commitment cannot be walked out of. A stagger breaks a chain and not a burst | `floor_spec.gd`'s boss group; `test_floors.gd` K; `test_chain.gd` A, C |
| **The roll (A10)** | `roll` on K / Shift. 0.300 s committed; i-frames **0.050 → 0.250**, twice `Guard.STRIKE_ACTIVE`. **They are `collision_layer`**: the player leaves layer 2, so every attacker misses without knowing the roll exists | `player.gd`'s `invulnerable`; `test_roll.gd` C, E |
| **The approach and the arena (A10)** | a floor is an approach with small monsters, then an arch at `boss_room_from` and the arena. **`is_boss` decides exactly two things** -- `fell` vs `_purify()` at zero health, and who `run.gd` and `key_drop.gd` watch. **`bulk` scales the `Hurtbox` only**; the body box stays 10 x 28, which every jump number was measured against. All four floors. **One tree, three verbs, three DISJOINT bands** -- `volley` and `pillar` branches below `in range`, so order is readability and the bounds are the guarantee. The pillar starts where the PLAYER is, so backing away is not an answer to it | `guard.gd`; `test_boss_room.gd` B, F; `test_volley.gd` A, D; `test_pillar.gd` A, C |
| **The chest (A10)** | `interact` on E opens it; three states, and the contents eject into the ROOM as `Loot` nodes. **There is no inventory and that is the design**, not a gap — §7.2 is [decided]. `Run.gold` counts up and has nothing to spend it on until a Shrine exists | `godot/features/chest/`; `test_chest.gd` A, F |
| **The weapon (A10)** | talking to the blacksmith swaps `sword.tres` <-> `staff.tres` and writes it to the save; `WeaponRack` is the one list. **A weapon changes what a swing DOES, never the swing** -- A7's clip is untouched, and a BOLT weapon zeroes `Hitbox.collision_mask`, which kills BOTH damage paths at once. **The MERCHANT upgrades the sword twice** -- longer after floor one, throwing the cut after floor three, and a `!` over his head when one is waiting. **A tier is not an id**: three `.tres` all say `sword`, so the save still holds the LINE. **Earning and collecting are two questions** -- `WeaponRack.tier_for()` derives what the ROSTER has earned and no field holds it; what he has HANDED OVER is `weapon_tier`, additive at version 1, because "has the player been to see him" is derivable from nothing. `blade_px` is one number with two consumers -- the picture's `Blade.offset.y` and the `Hitbox`, by the ratio that reproduces +3 .. +35 at 26 px. The HUD draws `Weapon.icon`, a second picture, because the blade sprite is 3 px wide | `godot/features/weapon/`; `test_weapon.gd` C, D; `test_upgrade.gd` A, C, G, H |
| **The Shrine (A10)** | `menu` → **hall** → floor → hall. Three people, four reserved places; a cleared floor fills one. The way down is at the RIGHT-hand end, past everybody in the room. **The room is the progress bar — nothing in it prints a count**, §2 [decided]. Fixed camera, no `CanvasLayer`. **Four of four home is the ENDING**: the stair seals (`floor_build` would otherwise send you back down to floor four), reading the goddess's last script to its end starts `ascension.gd`, and everybody except her goes up | `godot/features/shrine/`; `test_shrine.gd` C, E, J; `test_ending.gd` A, C, D |
| **Dialogue (A10)** | `interact` talks; **an open box swallows that key** and `ui_cancel` closes it rather than quitting. A line may react to WHO is home, **never to how many** — §2 [decided]; no line anywhere holds a digit | `godot/features/dialogue/`; `test_dialogue.gd` A, E |
| **The four floors (A10)** | One scene, four `FloorSpec` resources; the floor you are on is `rescued.size()`, so no save field holds it. `FloorBuild` ships inert. **Floor one's spec reproduces the hand-built scene exactly** | `godot/features/floor/`; `test_floors.gd` B, E |
| **A floor must be crossable** | Measured, not derived: step up **39 px**, level gap **58**, rising gap **44** (`audit_jump_reach.gd`). Budgets 36 / 48 / 40. **A ledge too high to climb AND too low to pass under is a wall** — run 14 shipped three and 82 passing checks said nothing. **Section J walks the player across each floor for real**. **A ledge that seals the floor under it buries a trap there too** -- `buried_traps` asks `blocking_ledges`' own question on the trap's behalf | `floor_spec.gd`'s `unreachable_ledges`, `blocking_ledges`, `buried_traps`; `test_floors.gd` I, J |
| **How a floor is won (A10)** | purify → the key is thrown → carry it to the door. **The guard falling clears a floor only when that floor has no `FloorDoor` in it**, which `run.gd` asks the scene, not a flag | `godot/features/exit/`; `test_floor_exit.gd` G |

Scenes are referenced **by node name, never by line**; `tools/check_claude_refs.py` asserts both ways.

### The player's two clips (A7)

`run` is a **2D cutout rig** on `LegAnim`; `swing` is a **`Sprite2D` frame track** — 18 frames at
30 fps, `LOOP_NONE`, `Hitbox:monitoring` true from **0.200 s to 0.333 s**. Both live in
`godot/animations/{player,legs}.tres` on `player.tscn`; the sheet is **32 × 32, 4 × 2**, cut by `tools/make_sprites.py`.
`player.gd` owns the states (`IDLE`, `RUN`, `AIRBORNE`, `SWING`, `ROLL`, `DEAD`); **neither a
swing nor a roll can be cancelled, restarted or TURNED**; `is_locked()` covers both,
`is_swinging()` only the first; `player_anim.gd` reads them and writes none. **Cells and phase
table: the `a7` tag's brief.**

**Test commands.** Always through the wrapper: it alone fails on `SHADER ERROR`,
`SCRIPT ERROR` and `Failed loading resource`, which Godot prints while exiting 0.

```bash
godot --headless --path godot --import          # once per project after cloning
./scripts/run-test.sh <test>.gd <fps|realtime> [timeout-seconds]
GODOT_PROJECT=teach/solution ./scripts/run-test.sh <check>.gd 60   # all PASS
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh <check>.gd 60   # all FAIL
```

**Every exercise check runs against both and must disagree**: PASS on the solution, FAIL **on
an assertion** (not a `SCRIPT ERROR`) on the starter.

**Sweep with `ls godot/tests/*.gd`, never a remembered list** — tag `a9` shipped 17 failing
assertions in a suite nobody reran. Everything at **60**; the two trap suites and
`test_{step_dust_state,floor_exit,roll,chest,shrine,dialogue,floors,weapon,boss_room,volley,pillar,chain,ending,upgrade}.gd` also at **30 and 144**;
cost scripts as `60 300`; `realtime` for audio; `gpu_cost_effects.gd` and the `audit_*` scripts
are run by hand. `godot` is not on PATH — `scripts/run-test.sh:69` resolves it.

### Headless facts

- A dummy renderer **draws nothing** but **advances clips and reads their structure** —
  whether the motion *reads* is not observable here. **So lift geometry out of `_draw`**:
  `pip_rect`, `row_rect`, `sight_radius`, `lip_gaps`, `arena_palette`, the ascent's four curves — a flag a test reads is not the
  flag the drawing uses, and that gap let one mutation live.
- **Key times are 32-bit floats; compare with a tolerance**, never `==`.
- **Branch on track type.** `value_track_get_update_mode` is for value tracks; on a transform
  track it errors and answers `UPDATE_CONTINUOUS`.
- **Frame strips come from a windowed Movie Maker run the author starts**, and the verdict is
  theirs. Never add `--rendering-driver`.
- **An AI test drives the real loop** — never call a decision function directly. Input through
  `Input.parse_input_event`, a seeded `RandomNumberGenerator` **instance** per agent, `--fixed-fps`,
  decisions counted in physics frames. **Bound every `while` that walks a state machine** — the mutation that breaks the exit hangs the suite instead of failing it.
- **`--fixed-fps` is the RENDER rate; `physics_ticks_per_second` stays 60.** A suite that MOVES
  something must `await physics_frame` and bound itself in seconds, or it goes red at 144 on a
  room that is fine.

## Current change — @CHANGE-BRIEF.md

Every run ends by writing `HANDOFF.md`; the next reads it and reruns its tests.

## Ownership

**`godot/shaders/` is hand-written by the human and never edited by an agent**; if one looks
wrong, say so and stop. `git diff --stat godot/shaders/` must print nothing after any agent
session; so must `scripts/run-test.sh`, changed twice ever, each alone in its own commit.
**Clips are resources** in `godot/animations/`, never built in code.

**`teach/TUTORIAL.md`'s prose and `git show a9:CHANGE-BRIEF.md` §3's objectives are the human's own
words; an agent reviews and never edits them** — every prediction and `TUNING.md` verdict too. Adopted suggestions: `SOURCES.md`.

## One authority

**Exactly one node writes to each animated node**, and with TWO `AnimationPlayer`s that is
a PARTITION: `LegAnim` owns `Rig/LegFront` and `Rig/LegBack`, `AnimationPlayer` owns
everything else it touches (`Rig:position:y`, `Rig/Body:frame`, `Rig/SwordArm`,
`Blade:visible`, `Hitbox:monitoring`). `test_player_clips.gd` asserts it **both ways** — a
partition checked one way round is only a subset. `player_anim.gd` plays both and writes
`Rig`'s `scale.x`, `rotation` and `modulate` — **the three properties no clip in either
library keys**. All on the physics tick. **A10: `player.gd` owns `facing` and
`Hitbox.position`, and section E of `test_swing_edges.gd` asserts they agree** — `Hitbox` is
a child of `Player`, not `Rig`, so the mirror never reached it: a leftward swing hit 2 px.

## Godot 4 names

Godot 3's boolean `loop`, `playback_speed` and `AnimatedSprite` load **without complaint** at the
default: use `loop_mode`, `speed_scale`, `AnimatedSprite2D`. `ParticlesMaterial`/`Particles2D`
fail loudly; their *property* names do not. **If unsure it exists, probe it**; `ClassDB` settles it.

## Out of scope

Do not touch: existing collision layers and shapes, `SPEED`, `JUMP_VELOCITY`, `GRAVITY`, the
input bindings, the trap's state machine or its timings, the `.glb` files (probed 2026-11-15:
`skins: 0`, no animations), `godot/shaders/`, every A6 effect scene, `godot/assets/poses/`, and
any test's expectations except `test_input_map.gd`'s action count. **Ten dated exceptions, in
`CHANGE-BRIEF.md` §9:** 9.0.1 the `Hitbox`; 9.0.7 the win moved to the door; 9.0.10 a cleared
floor goes home; 9.0.13 three title buttons; 9.0.18 floor one's scene moved; 9.0.19 and 9.0.22
`test_boss_room.gd` A became a rule and then ran out of bare floors; 9.0.21 floor one's arena ledge; 9.0.25 `test_upgrade.gd` C and F, one day old, when the service moved; 9.0.27 `test_swing_clip.gd`'s two MEASURED torso constants, when the player was redrawn and `check_sword_reach.py` said so. **Presentation and AI read
game state and never write it** — A7's exception: the `swing` clip writes `Hitbox.monitoring`.
