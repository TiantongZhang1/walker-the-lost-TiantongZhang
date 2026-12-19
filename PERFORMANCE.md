# PERFORMANCE.md

**The Lost · walker-the-lost-TiantongZhang · Tiantong Zhang**

Assignment 10 asks for *"the Assignment 6 particle cost script and the
Assignment 9 AI cost script on the final build, against their `a6` and `a9`
numbers"*. Both were re-run on the finished game, and a third script was
written because neither of them measures it.

| | |
|---|---|
| Revision | the commit this file is committed in; the game source is unchanged from the one the films show |
| Engine | Godot **4.7.2.stable.official** `ed1daf0bf` |
| Renderer | **Forward+**, Vulkan 1.4.357 |
| Device | NVIDIA GeForce RTX 5080 Laptop GPU |
| OS | Windows 11 Home China 10.0.26300 |
| Date | 2026-12-19 |
| Physics tick | 60 Hz (`physics_ticks_per_second` unset, the engine default) |
| A 60 fps frame | **16.67 ms**. Every number below is quoted against it |

---

## 1. The behaviour tree — `cost_behaviour_tree.gd`, against `a9`

`./scripts/run-test.sh cost_behaviour_tree.gd 60 300`, three times, in three
fresh processes. Empty-scene control, 60 warm-up frames, 300 timed frames,
debug view off. Assignment 6's method, unchanged since `a9`.

| Run | control, 0 guards | 8 guards | difference | per agent | **per agent per decision tick** |
|---|---|---|---|---|---|
| 1 | 185.5 µs/frame | 251.8 | 66.3 | 8.3 | **0.0062 ms** |
| 2 | 185.7 | 260.0 | 74.2 | 9.3 | **0.0070 ms** |
| 3 | 185.3 | 262.6 | 77.3 | 9.7 | **0.0072 ms** |

Decision ticks counted: **400 in each run**, which is 8 agents × 300 frames ÷ 6
exactly. All eight are still on the 1-in-6 clock and none of them drifted.

| | |
|---|---|
| budget (`CHANGE-BRIEF.md` §4.4) | **≤ 0.1000 ms** |
| `a9` measured, six runs | 0.0070 – 0.0087 ms |
| **`a10` measured, three runs** | **0.0062 – 0.0072 ms** |
| verdict | **about fourteen times under budget**, and inside `a9`'s band at its low end |

### What changed between `a9` and `a10`, and what the number does not say

At `a9` this tree drove **one** guard in **one** room. It now drives
**four bosses and fifteen minions across four floors**, with three verbs
instead of one (`Strike`, `FireVolley`, `CastPillar`) and two kinds of
multi-beat commitment continued outside the tree.

**The number did not move, and that is not a claim that the work was free.**
The tree's shape is identical on all four floors — §9.0.16, §9.0.19, §9.0.21
and §9.0.22 each added a branch or a verb and each kept one tree, which is why
`test_guard_bt.gd` is 53 checks and unedited across all four. What a floor
changes is the numbers a guard carries, not how many nodes get ticked.

**The honest reading of the three runs is the range, not the lowest reading in
it.** `a9` recorded that this instrument's run-to-run spread is about 24% and
that *the control is where the variance lives*; the three controls above sit
within 0.4 µs of each other, which is the quietest this instrument has been in
this project, and the band is still 16% wide.

**This figure is an over-estimate of the tree.** It is wall time around
`process_frame` with and without the guards, so it carries their
`move_and_slide`, their gravity and their area updates — everything a guard
costs. A profiler would separate them; a headless run cannot.

---

## 2. The particle effects — `gpu_cost_effects.gd`, against `a6`

`RUN_TAG=-a10-run1 ./scripts/run-gpu-cost.sh`, twice. **This one cannot be
taken headless** and the script refuses to try: a dummy renderer would return
`0.000 ms` for every condition, which is indistinguishable from three effects
that cost nothing. Evidence: `evidence/a6/gpu-cost-effects-a10-run1.txt` and
`-a10-run2.txt`.

| condition | run 1 median | run 2 median | budget | |
|---|---|---|---|---|
| room, all three effects REMOVED (1) | 0.0200 ms | 0.0210 ms | — | control |
| B only, steady state | 0.0250 | 0.0250 | 0.20 ms | under |
| C only, player running | 0.0290 | 0.0280 | 0.10 ms | under |
| A only, ONE burst held (play peak, 32) | 0.0230 | 0.0280 | 0.30 ms | under |
| A only, at the ceiling of 3 (96) | 0.0230 | 0.0230 | 0.30 ms | under |
| **all three, heaviest** | **0.0240** | **0.0240** | **0.60 ms** | **under** |
| B only, steady state (REPEAT) | 0.0250 | 0.0250 | 0.20 ms | under |
| room, all three effects REMOVED (2) | 0.0200 | 0.0200 | — | control |

| | |
|---|---|
| `a6` measured, whole frame at the design ceiling | **0.022 ms** against 0.60 ms |
| **`a10` measured, whole frame at the design ceiling** | **0.024 ms** against 0.60 ms, both runs |
| verdict | **met with more than an order of magnitude to spare**, as at `a6` |

### The table still does not hold together, and it still says so

`a6`'s Finding 6 recorded that the per-effect figures are **not separable at
this scale**, and gave the containment test as the proof: *"all three"*
contains B, so it cannot cost less than B alone. It does, again:

```
all three 0.0240 ms, B alone 0.0250 ms -- DOES NOT HOLD.
```

So the row to quote is the whole frame, and the per-effect columns are
printed because a reader is entitled to see what was discarded. **Repeatable
is not the same as true** — B measured 0.0250 ms in both runs of both
assignments, to the last digit, and is still not a price.

**What the 2 µs between `a6` and `a10` is.** It is not the game having grown.
The room these conditions run in is `main.tscn` with the effects switched on
and off, and `a6`'s controls read 0.020–0.021 ms where `a10`'s read the same.
2 µs is inside this instrument's own spread.

---

## 3. The finished floors — `cost_floors.gd`, which nobody had measured

Neither script above is the game. `cost_behaviour_tree.gd` puts eight guards
in a bare room and subtracts a control; `gpu_cost_effects.gd` holds three
particle effects at a ceiling the author set in A6. **A floor as it ships —
an approach with minions, an arch, an arena, a boss with up to three verbs and
live projectiles — had never been measured at all.** That is the room a frame
rate would actually drop in, so this assignment wrote the script.

`./scripts/run-test.sh cost_floors.gd 60 300`, three times, in three fresh
processes. Same method: empty-scene control, 60 warm-up frames, 300 timed
frames, `--fixed-fps 60`.

**Two conditions per floor**, because they are two rooms:

- **approach** — the player where the floor spawns them, nobody engaged;
- **arena** — the player **pinned 100 px west of the boss**, inside floor
  three's 260 px pillar band and floor two's 160 px volley band, outside every
  boss's blade (the longest is ISOLDE's 28 px), with `health` topped up every
  frame.

| floor, condition | run 1 | run 2 | run 3 | % of 16.67 ms | minions | peak projectiles |
|---|---|---|---|---|---|---|
| empty scene (control) | 5.5 µs | 3.0 | 6.4 | — | — | — |
| floor 1, approach | 209.5 | 200.2 | 189.9 | 1.14 – 1.26 % | 3 | 0 |
| floor 1, arena | 208.2 | 205.9 | 201.4 | 1.21 – 1.25 % | 3 | 0 |
| floor 2, approach | 235.0 | 220.2 | 216.0 | 1.30 – 1.41 % | 4 | 0 |
| **floor 2, arena** | **246.1** | **257.6** | **246.5** | **1.48 – 1.55 %** | 4 | 1 |
| floor 3, approach | 224.6 | 234.2 | 225.2 | 1.35 – 1.40 % | 4 | 0 |
| floor 3, arena | 233.4 | 230.5 | 231.8 | 1.38 – 1.40 % | 4 | 1 |
| floor 4, approach | 220.8 | 218.9 | 223.4 | 1.31 – 1.34 % | 4 | 0 |
| floor 4, arena | 235.5 | 234.6 | 248.1 | 1.41 – 1.49 % | 4 | 2 |

**The worst room in the finished game costs 0.246 – 0.258 ms of CPU per frame,
which is about 1.5 % of a 60 fps frame.** It is floor two's arena, and the
reason is in the last column rather than in the boss: the robot's wave is the
only projectile in the game that is airborne for a long time at close range.

**The last column is the evidence that the arena condition does what it
claims.** Floor one reads 0 and should: its slime has a blade and nothing
else. Floors two and three carry one wave or one bolt; floor four carries two
at once, which is its three-shot barrage overlapping itself.

### Two methodological faults, both found by watching the numbers

1. **The instrument measured itself.** The first version polled
   `find_children` twice per frame *inside the timed loop* to count
   projectiles, and every row came out about **35 % high** — 280 µs where the
   clean run reads 206. A counter that costs more than the thing it counts is
   not an observation.
2. **Moving the poll into the warm-up broke the column instead.** 60 warm-up
   frames is one second, and floor four's bishop has not finished its first
   cooldown by then, so every row read `0` and the column said nothing. The
   count is taken **after the clock stops**, over 240 untimed frames — long
   enough for floor three's 1.50 s pillar cooldown to come round twice.

This is `a6`'s own lesson arriving in a third place. There it was *a headless
GPU reading is `0.000` for every condition, which looks like three free
effects*; here it is **a zero in an observation column looks exactly like a
boss that never fires, to a window that ends before it does.**

### What this does not measure

**GPU time.** Every number in §3 is wall time in a process that draws nothing,
so the backdrop shader, the three particle effects and the arena's dressing
are all absent from it. §2 is that half and it needs a window. **Neither half
is the whole price**, and nothing in this file claims a total.

---

## 4. What is still a human check

| | |
|---|---|
| the Visual Profiler cross-check | §2's quantity is `viewport_get_measured_render_time_gpu()`, read from a script at full float precision. Whether it is literally the same timestamp query as the editor's *Render Viewport* row **has not been checked against engine source** and is not claimed. `a6` left this open and `a10` leaves it open |
| frame rate as played | every number here is a median over 300 or 400 frames. **A dropped frame a player feels is a p99 event**, and the p90 columns in §2's own output are the closest this project comes to looking at one |
| the exported build | there is no exported build. §4 of `CHANGE-BRIEF.md` claims **source-ready**, and every number here was measured on the source running under the editor binary |
