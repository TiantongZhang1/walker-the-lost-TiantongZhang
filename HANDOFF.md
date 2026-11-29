# HANDOFF.md

Written at the end of every agent run. The next run **reads this first and
reruns every test listed here** before changing anything.

---

## Run 5 — a bigger map, and a guard that flinches · 2026-11-29

### What this run did

The floor went from **one screen to three** and the guard stopped
absorbing sword blows without noticing.

```
x  0 ──────────── 640 ──────────── 1280 ─────────── 1920
   entrance          gauntlet          guard arena
   trap @208      trap @880 + 3 ledges   trap @1420 + the guard
```

### Why the map and not more furniture in the old room

Before this, the room was 640 wide, the guard patrolled 128–240, and
**two of the three traps were scenery** — the fight never went near them.
The jump was decorative for a different reason: the floor was one flat
640 × 160 rectangle and nothing on the player's route needed clearing.

Both are fixed by the same change. The player now walks 1,300 px to reach
the guard, the traps are on that route, and **the jump was always able to
clear a trap** — span 55.5 px against a 16 px hurt cell — it simply never
had to.

### Files changed

| File | What |
|---|---|
| `godot/game/main.tscn` | floor 640 → 1920, right wall to 1928, traps to 208 / 880 / 1420, guard to 1400, three ledges, camera limits + script |
| `godot/game/follow_camera.gd` | **new.** Horizontal follow, 40 px look-ahead, clamped to the room |
| `godot/game/room_backdrop.gd` | `ROOM_W` 640 → 1920; torches 3 → 8, every 256 px |
| `godot/features/enemy/guard.gd` | `POST_*` to the arena; **`reel`, a fourth branch**, with `STAGGER_SECONDS` and `STAGGER_PUSH` |
| `godot/tests/test_guard_bt.gd` | **section H**, 4 checks |
| `godot/tests/test_hit_burst_state.gd` | the walk is derived from the traps; guard and ledges freed |

### The ordering claim, and the trace that proves it

`reel` sits **between `survive` and `fight`**. A struck guard reels; a
struck guard standing on a trap that is about to fire steps off first.
Section H asserts both, and the first one's detail line is the evidence:

```
trace was root,survive,ArmedTrapAhead,reel,Staggered,Reel
KeepClear on 32 ticks, Reel on 0        (while a trap was live)
```

If `reel` were above `survive` the guard would flinch backwards onto the
spikes — the same shape as Assignment 9's `HoldPosition` bug, arrived at
from the other side.

**The patrol is 160 px and not wider on purpose.** Section A asserts at
least three turns in ten seconds, which at 56 px/s caps a leg at about
186 px. The arena is wider than the patrol so the guard has somewhere to
chase you to.

### Exact commands, and the real results

Every test file, enumerated: **740 checks at 60 fps, 0 failures**, plus
`check_assets_3d` and step-dust at 30 and 144.
`tools/check_claude_refs.py`: 64 assertions, 0 problems.

Two suites needed their scenarios widened with the room, and **no
assertion in either was changed**:

- `test_hit_burst_state.gd` stopped at a literal `520.0` finish line
  chosen when the last trap was at 432, so it walked past one trap and
  failed five assertions about bursts that never got a chance. The finish
  is read off the traps now. It also frees the guard and the ledges: a
  guard striking every 0.8 s through a 1,364 px walk kills the player
  before the third trap, and a 24 px ledge stops a walk that only holds D.
- `test_swing_edges.gd` already frees the guard, from run 3.

### What is unverified, and what is not done

1. **Nobody has walked the new floor.** Three screens, a follow camera
   with look-ahead, three ledges and a shake were all added without a
   human seeing any of it. Headless draws nothing. **This is the biggest
   open item in the project.**
2. **`capture_guard.gd` is now stale.** Its four takes hard-code x
   positions from the 640-wide room (166, 204–240, 250). They are
   Assignment 9's film evidence, rendered and tagged at `a9`; the driver
   will not reproduce them against this map and A10 needs its own films
   anyway.
3. **Hysteresis is still owed.** `CHANGE-BRIEF.md` §6 names `SIGHT_PX`'s
   missing hysteresis as the gap the audit will probe, and A10's option
   table asks for *"hysteresis where a boundary could flicker"*. Neither
   the fix nor `audit/sight_boundary.gd` exists yet.
4. **The ledges are untested.** Nothing asserts the player can clear
   them, or that they are reachable at all. The jump envelope says 37.6 px
   high and 55.5 px across and the ledges are 24 px — the arithmetic says
   yes and nothing has tried it.
5. A3's `.glb` files are still in no scene.

### Next run

**The audit and the hysteresis**, together: implement the boundary
hysteresis and write `audit/sight_boundary.gd` to measure flicker per
0.5 px step, printing the number rather than asserting a threshold.

---

## Run 3 — the front door · 2026-11-29

### What this run did

The game can now be started, paused and quit from a keyboard, and a run
that ends offers a way back. **And it found that tag `a9` shipped with 17
failing assertions** — see below; that is the important half.

### Files changed

| File | What |
|---|---|
| `godot/game/menu.tscn` · `menu.gd` | **new.** The front door. Title, best clear, START, QUIT. Focus on START, deferred |
| `godot/features/ui/overlay.tscn` · `overlay.gd` | **new.** Pause and the end card — the only node that stops the tree or changes scene. `process_mode = ALWAYS` |
| `godot/project.godot` | `run/main_scene` → `res://game/menu.tscn` |
| `godot/game/main.tscn` | **+1 ext_resource, +1 node** (`Overlay`) |
| `godot/game/main.gd` | switches `Overlay.pauses_on_end` on in a real run, beside the save path |
| `godot/tests/test_menu.gd` | **new.** 21 checks |
| `godot/tests/test_swing_edges.gd` | the guard is freed at the top. **No assertion changed** |
| `godot/tests/test_save_rules.gd` | the isolation check now compares BYTES, not existence |

### Exact commands, and the real results

**Every test file, enumerated rather than listed** — `ls godot/tests/*.gd`:

```
check_assets_3d          ALL CHECKS PASSED      test_player_clips      82 / 0
measure_clocks            5 / 0                 test_player_states     26 / 0
pin_player_states        15 / 0                 test_run_loop          15 / 0
test_dungeon_motes_config 39 / 0                test_save_rules        24 / 0
test_dungeon_motes_state 19 / 0                 test_step_dust_config  63 / 0
test_guard_bt            38 / 0                 test_step_dust_state   26 / 0
test_hit_burst_config    80 / 0                 test_swing_clip        79 / 0
test_hit_burst_state     22 / 0                 test_swing_edges       60 / 0
test_input_map           17 / 0                 test_trap_shader_driver 24 / 0
test_materials           48 / 0                 test_trap_warning      22 / 0
test_menu                21 / 0
```

**725 checks at 60 fps, 0 failures.** `test_step_dust_state` also 26 / 0 at
30 and at 144. `python -I tools/check_claude_refs.py`: 64 assertions, 0
problems.

`test_keyboard.gd` does not load — it preloads `res://game/session.gd`, a
`walker-ninja` file that has never existed here, and has been unloadable
since 2026-10-17. Known, documented in `README.md`, **and it is a file
that fails to parse sitting in a submission's `tests/`. Deleting it is the
author's call and has not been made.**

### Two things this run found

1. **`a9` shipped with `test_swing_edges.gd` at 17 of 60 failing**, while
   its test report says 0. The guard Assignment 9 added kills the player
   partway through Assignment 7's edge suite. Nothing caught it because
   every sweep I ran, including the clean-clone verification, iterated a
   **hand-written list** that did not contain it. `FRICTIONAL.md` has the
   full entry. Fixed by freeing the guard in that suite's setup; all 60
   assertions untouched.
2. **The save-isolation check was passing for the wrong reason.** It
   asserted the real save "was not created" by comparing existence — and
   once a real save exists, that is true no matter what a test writes into
   it. There is one on this machine now (a human cleared the floor in
   **26.80 s** on 2026-11-29 and it persisted, which is the round trip
   working end to end). The check compares bytes now.

### A design rule this run established

**A node in the shipped scene does not change the tree's mode until
something outside it says so.** `Overlay.pauses_on_end` defaults to
`false` and `main.gd` turns it on, exactly as `Progress.save_path` is
empty until `main.gd` names one. The first version defaulted to true and
froze 15 assertions across three suites whose only assumption was that
killing an actor does not stop the world's clock — true until the game
grew an end state.

### What is unverified, and what is not done

1. **No scene change has been exercised by a check.** `retry()` and
   `to_menu()` are asserted to exist and to be reachable from the focused
   button; `change_scene_to_file` inside a `SceneTree` test tears down the
   tree the test stands in. Menu → room → menu is a **HUMAN CHECK**.
2. **Nobody has looked at the menu or the end card.** Headless draws
   nothing.
3. **`test_keyboard.gd` still does not parse.**
4. **The `.glb` assets from A3 are still not in any scene** —
   `CHANGE-BRIEF.md` §7 names this and it is still true.

### Next run, in the brief's order

**The export preset.** `export_presets.cfg` for Windows Desktop excluding
`tests/`, then `--export-pack` and an inspected listing, then
`--export-release` kept failing as the evidence for *source-ready*.

---

## Run 2 — persistence · 2026-11-29

### What this run did

Gave the game something that outlives it: **the fastest clear of the
guard**. `CHANGE-BRIEF.md` §3 wrote the five rules before any of this
existed and this run implements them, starting with the check for the
failure §6 predicted in writing.

### Files changed

| File | What |
|---|---|
| `godot/features/save/save_file.gd` | **new.** `class_name SaveFile`, a RefCounted with a path. The five rules. No singleton, no hard-coded `user://` |
| `godot/features/save/progress.gd` | **new.** `class_name Progress`. Owns the best, listens to `Run.state_changed`. **`save_path` is empty by default and empty means never write** |
| `godot/game/main.gd` | the one place in the project that names a save path, inside the branch that already runs only in a real window |
| `godot/game/main.tscn` | **+1 ext_resource, +1 node** (`Progress`). No existing node touched |
| `godot/tests/test_save_rules.gd` | **new.** 23 checks, seven sections |
| `tools/check_claude_refs.py` · `CLAUDE.md` | `stride_px` moved from a LINE assertion to a NAME one — see below |

### Exact commands, and the real results

```
./scripts/run-test.sh test_save_rules.gd 60          23 checks, 0 failures
./scripts/run-test.sh test_run_loop.gd 60            15 checks, 0 failures
./scripts/run-test.sh test_guard_bt.gd 60            38 checks, 0 failures
./scripts/run-test.sh test_player_clips.gd 60        82 checks, 0 failures
./scripts/run-test.sh test_swing_clip.gd 60          79 checks, 0 failures
./scripts/run-test.sh test_player_states.gd 60       26 checks, 0 failures
./scripts/run-test.sh test_trap_warning.gd 60        22 checks, 0 failures
./scripts/run-test.sh test_hit_burst_state.gd 60     22 checks, 0 failures
./scripts/run-test.sh test_dungeon_motes_state.gd 60 19 checks, 0 failures
python -I tools/check_claude_refs.py                 64 assertions, 0 problems
godot --headless --path godot --import               0 error lines
```

**Zero `ERROR:` lines of any kind** in the save suite's log. The corrupt
section feeds five malformed files on purpose, and `JSON.parse_string`
*pushes* an engine error on each — so the parse was moved to
`JSON.new().parse()`, which returns the code instead of raising it. A
handled, expected condition should not print an error.

### The prediction, and how it came out

`CHANGE-BRIEF.md` §6 said, before any of this was written:

> *`test_guard_bt.gd` section E already kills the guard, so it will start
> writing to the real `user://` the moment a save hook exists unless
> saving is behind a session flag that is off by default.*

**Section A of `test_save_rules.gd` is that check and it passes.** It
instantiates the shipped room, kills the guard exactly the way section E
does, confirms the floor really cleared and the best really was tracked
(0.033 s in memory), and asserts the real save path was not created. It
was not — and a direct look at `%APPDATA%/Godot/app_userdata/` after the
whole suite agrees: the file does not exist.

### What the next run may rely on

- `Progress` is `./Progress` in `main.tscn`, found by type by anything
  that needs it. `progress.best_s` is `-1.0` when there is no best.
- `progress.last_message` is the save layer's last word, verbatim — the
  menu can show it, which is how a failure becomes visible instead of
  swallowed.
- `SaveFile` is independent of the scene tree. A test can build one with
  any path.
- `progress.record_clear(seconds)` is the public door; the retry path and
  the tests use the same one.

### What is unverified, and what is not done

1. **Nobody has quit and relaunched.** The round trip is asserted
   headlessly against a sandbox path. *"HUMAN CHECK: quit, relaunch,
   confirm"* is a row in A10's Use It table and it is **not done**.
2. **The `APPDATA` override is still unverified**, as `CHANGE-BRIEF.md` §3
   said it would have to be. It is not relied on: the defence is the empty
   path, and the headless refusal behind it. Nothing in this repository
   reads `APPDATA`.
3. **The best time is never shown.** `Progress.best_changed` fires and the
   HUD does not listen yet; the end card shows the run's time, not the
   best. That is the menu's job, next run.
4. **Nobody has looked at the HUD.** Still true from run 1.

### Next run, in the brief's order

**The front door.** A start/pause menu, keyboard only, focus set when the
scene starts (`$StartButton.grab_focus.call_deferred()`), showing
`progress.best_s`. It is also what closes the loop: `run.restart()` exists
and nothing calls it.

---

## Run 1 — the run loop · 2026-11-29

### What this run did

Gave the game a beginning and an end. Before it, *The Lost* had neither:
you could walk, jump, swing and be hurt, and nothing in the project was
watching. Both terminal events already existed and were connected to
nothing — `Player.died` and `Guard.died`.

### Files changed

| File | What |
|---|---|
| `godot/features/run/run.gd` | **new.** `class_name Run`. One attempt at the floor: `PLAYING / CLEARED / LOST`, a frame-counted clock, two signals |
| `godot/features/ui/hud.gd` · `hud.tscn` | **new.** The first thing this game draws that is not the world: health, timer, end card |
| `godot/game/main.tscn` | **+2 ext_resources, +2 nodes** (`Run`, `HUD`). No existing node touched |
| `godot/tests/test_run_loop.gd` | **new.** 15 checks |
| `CLAUDE.md` | `main.tscn:82` → `:84` — the scene edit moved `stride_px` |
| `tools/check_claude_refs.py` | the same line in its EXPECT table |
| `.gitignore` | two churning logs un-tracked; see below |
| three `.uid` files | see **What was unverified**, item 1 |

### Exact commands, and the real results

```
./scripts/run-test.sh test_run_loop.gd 60            15 checks, 0 failures
./scripts/run-test.sh test_guard_bt.gd 60            38 checks, 0 failures
./scripts/run-test.sh test_player_clips.gd 60        82 checks, 0 failures
./scripts/run-test.sh test_swing_clip.gd 60          79 checks, 0 failures
./scripts/run-test.sh test_player_states.gd 60       26 checks, 0 failures
./scripts/run-test.sh test_trap_warning.gd 60        22 checks, 0 failures
./scripts/run-test.sh test_hit_burst_state.gd 60     22 checks, 0 failures
./scripts/run-test.sh test_step_dust_state.gd 60     26 checks, 0 failures
./scripts/run-test.sh test_dungeon_motes_state.gd 60 19 checks, 0 failures
python -I tools/check_claude_refs.py                 61 assertions, 0 problems
python -I tools/check_reel_tracked.py                OK
godot --headless --path godot --import               0 error lines
```

**Every suite that instantiates `main.tscn` was rerun**, because this run
edited it. That is the whole regression surface of this change.

### What the next run may rely on

- `Run` is in `main.tscn` as `./Run` and is found by type, not by path, so
  a test that instantiates `main.tscn` gets one for free.
- `run.state`, `run.frames`, `run.elapsed_s` are the read-only surface.
  **The test contract in `CHANGE-BRIEF.md` §2 covers them**; nothing else
  in `run.gd` is for reading.
- `run.restart()` exists and is tested. The retry path can call it.
- `Run.State.CLEARED` is deliberately **not** called `KILLED`. Whether
  reducing the guard to zero is a death or a purification is the author's
  narrative decision and is still open.
- A finished run **cannot be re-finished**. Section D asserts that the
  guard dying after the player does not overwrite `LOST`.

### What is unverified, and what is not done

1. **Three `.uid` files were missing from the repository and are committed
   by this run** — `capture_guard.gd`, `cost_behaviour_tree.gd`,
   `test_guard_bt.gd`. They were generated by an import here, which means
   **tag `a9` is missing them too**. `a9` still imports and still passes
   everything; what it does not do is leave `git status --short` clean
   after an import, which A10's rubric asks for by name. This falsifies
   `CHANGE-BRIEF.md` §6's prediction that the status would be empty — the
   prediction was written yesterday and was wrong today, which is what
   predictions are for.
2. **Nobody has looked at the HUD.** Every check in `test_run_loop.gd` is
   headless and a headless run draws nothing. Whether `HP 5/5` and the
   timer are legible at 640 × 360, and whether the end card sits where it
   should, is a HUMAN CHECK and is **not done**.
3. **The run clock has never been seen counting.** Same reason.
4. **No save, no menu, no retry input.** `restart()` exists and nothing
   calls it. The game ends and stays ended.
5. **Two wrapper logs were un-tracked** — `godot_test_guard_bt_60fps.log`
   and `godot_cost_behaviour_tree_60fps.log`. They were tracked for `a9`
   and they churn on every run. The six `teach/` logs the assignment names
   stay tracked.

### Next run, in the brief's order

**Persistence.** `CHANGE-BRIEF.md` §3's rules are written; nothing
implements them. Note §6's named prediction before starting: *
`test_guard_bt.gd` section E already kills the guard, so it will start
writing to the real `user://` the moment a save hook exists unless saving
is behind a session flag that is off by default.* Write that check first.
