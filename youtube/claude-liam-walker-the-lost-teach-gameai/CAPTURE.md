# CAPTURE.md — how the four takes were recorded

**Engine.** Godot **4.7.2.stable.official** `ed1daf0bf`, Forward+, Vulkan
1.4.357, on an RTX 5080 Laptop under Windows 11. The banner every run prints
is the source for that line, not this file.

**Method.** Godot's Movie Maker, offline. **This is not evidence of
real-time frame rate** and the film does not claim it is; the cost figure on
card B14 comes from `cost_behaviour_tree.gd`, a separate measurement with an
empty-scene control.

```bash
export GODOT="../Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64.exe"
python -I scripts/render_takes.py p c k d \
    --out "$PWD/youtube/claude-liam-walker-the-lost-teach-gameai/capture" \
    --driver res://tests/capture_guard.gd
python -I scripts/encode_captures.py \
    --frames "$REEL/capture" --reel "$REEL"
```

`render_takes.py` writes a temporary `godot/override.cfg` and removes it
again. Movie Maker fixes its output size from the window size at engine
startup — before `--resolution` and before any script runs — so without the
override the same command silently records 1280 × 720. The frames are
written at **native 3840 × 2160**; nothing is upscaled into a 4K container.
The game's own logical canvas is **640 × 360, nearest-filtered**, so the
capture is that canvas at an integer 6×.

**Input.** `godot/tests/capture_guard.gd`. Every key goes through
`Input.parse_input_event` and the project's own input map — the same actions
`README.md` lists for a player. Nothing is teleported, no health is written,
no decision function is called, and no RNG is reseeded. Held keys are
re-pressed **every frame**, because Godot releases every pressed key when the
window loses focus and a 4K take needs a real window for minutes.

**`method` is `scripted-input` in `coverage.json`, and that is not a human
playtest.** Two of the four takes wait on a world condition rather than on a
clock (`_leg_until`, `_wait_until`) — which is what a person playing does,
and is also why their length moves slightly between runs.

**Each take asserts its own outcome.** A completed render is not the claim;
the `CAPTURE OK` line is, and `render_takes.py` treats its absence as a
failed take even when the frames look normal.

| Take | What it is | Its own verdict |
|---|---|---|
| `p` | patrol, the Selector's last child | `120 of 121 decisions were Patrol, 5 turns, sight 0, armed 0, hp 3` |
| `c` | sight, chase, strike, cooldown, recovery | `sight on 35 ticks, 31 MoveToPlayer, 4 Strike, player 5 -> 3, 8 of the last 8 back on Patrol` |
| `k` | the trap branch outranking the chase | `tick 17: MoveToPlayer(sight) -> KeepClear(armed) with the player 57 px away and still inside the cone; unhurt true; resumed true` |
| `d` | the player's swing, and a tree that stops | `guard 3 -> 0 at frame 362, player 5 -> 2, 0 decisions in the 166 frames after` |

**The debug view is on in all four, and it is turned on by pressing F10** —
the key `README.md` gives a player — not by writing `GuardDebug.shown`. The
probe records the debug node's own `visible` every frame and the take fails
if it was down for more than a fifth of them.

**The input log is one row per DECISION, not per frame.** Ten a second, not
sixty: the deciding leaf, its status, the whole trace, the two conditions'
answers, both positions, both healths and the first trap's state. Every time
in `coverage.json` is resolved from these rows by a predicate at build time.

> The probe's very first sample lands **before the guard has decided
> anything** — it triggers on a change of `guard.decisions`, which starts at
> 0 — so each log begins with one row that has an empty trace and no leaf.
> `scripts/build_teach_coverage.py` drops exactly one per take and prints
> the count.

## build_id

`coverage.json`'s `build_id` is the SHA-256 of `SOURCE-SNAPSHOT.json`, which
`scripts/build_source_snapshot.py` builds from `project.godot` and every
`.gd`, `.tscn`, `.json`, `.png` and `.ogg` under `godot/` — 102 files.
**The capture driver is included on purpose**: it decides which inputs the
footage contains, so a change to it invalidates the captures it produced.
`.godot/` and `*.uid` are excluded.

## The takes were rendered twice

The first set was discarded. `guard_debug.gd` drew the sight cone's outline
on the wrong side of a west-facing guard, and — for the length of one commit
— the strike box as well, because `guard.gd` had just started mirroring
`Attack.position` and the overlay was still mirroring it too. **The defect
was found by looking at evidence card B12 at full size**, not by any check.
Both geometry decisions are functions now with assertions behind them
(`test_guard_bt.gd` section G, 38 checks, 0 failures), and all 2899 frames
were recorded again. `FRICTIONAL.md` has the whole entry.
