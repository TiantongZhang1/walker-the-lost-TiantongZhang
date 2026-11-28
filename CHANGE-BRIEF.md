# CHANGE-BRIEF.md — Assignment 9 specification

**The Lost · walker-the-lost-TiantongZhang · Tiantong Zhang**

Drafted 2026-11-28. Committed **before the first build prompt of this
assignment**, which is what Step 1 asks for. Assignment 8's brief stays in
history at tag `a8`; `CLAUDE.md` imports this file with `@CHANGE-BRIEF.md`,
so it is the contract the agent works to.

> **Tags.** **[decided]** — chosen by the author. **[proposal]** — derived by
> Claude and not yet confirmed. Anything the author adopts from a
> **[proposal]** is typed in by them and recorded in `SOURCES.md` and
> `FRICTIONAL.md`. Same convention as A5 through A8.
>
> **One section of this brief is stricter than that.** Assignment 9 says the
> learning objectives, the exercise designs and the tutorial's prose are the
> author's own words, and that presenting agent-written tutorial prose as
> your own misrepresents authorship. §3 and §6 below are therefore marked
> **[AUTHOR]** where the words have to be theirs, and the **[proposal]**
> inside them is a starting point to rewrite, not text to adopt.

---

## 0. What this change is, in one paragraph

The room gets its **first enemy**, and a **behaviour tree written from
scratch** decides what it does. Assignment 8's pitch named the first piece of
the final project in those words — *"an enemy the existing hitbox can hit"* —
and this is it, so this assignment is that pitch's first piece and
`pitch/PROJECT-BRIEF.md` §5 is where it was promised. The player's `Hitbox`
has been built, measured at a 0.133 s window, pinned at three frame rates and
filmed, and **it has never touched anything**. After this change it does.
**[decided]**

---

## 1. The technique

**A behaviour tree, written from scratch in GDScript.**

| | |
|---|---|
| What it is | A tree of nodes, re-entered from the root on every decision tick. Each node returns one of three statuses — `SUCCESS`, `FAILURE`, `RUNNING` — and composites (`Selector`, `Sequence`) combine their children's statuses into their own. Behaviour emerges from the shape of the tree rather than from a graph of transitions |
| Why it is worth teaching | It is the standard structure for NPC decision-making in shipped games, and **Godot 4 has no built-in behaviour tree**, so there is no node to drag in and nothing to hide behind. The three-status contract is small enough to hold in your head and subtle enough that the usual first attempt is wrong in a way the learner can see on screen |
| Why not an FSM | Assignment 7 already built a five-state machine, for the **player**. Rebuilding one for an NPC would be the same lesson twice. A behaviour tree is a different idea: priority, re-entry and `RUNNING` have no counterpart in `player.gd` |
| Built into Godot? | **No, and that was probed rather than assumed.** Every line is in `godot/features/enemy/bt/` and the tutorial reads the real file |

> **The probe, 2026-11-28.** `ClassDB.class_exists()` against the 4.7.2
> binary, and a sweep of `ClassDB.get_class_list()` for any class name
> containing *behavi*, *blackboard* or *btnode*:
>
> ```
> BehaviorTree no · BehaviourTree no · BTNode no · BTComposite no
> Blackboard   no · StateMachine  no
> NavigationAgent2D YES · AStarGrid2D YES · AnimationTree YES
> classes matching behavi/blackboard/btnode: []
> ```
>
> Recorded because Assignment 9 asks the question and because this
> repository has been wrong once before about what an engine provides —
> A5 found that `get_shader_uniform_list()` does not report `source_color`
> on a sampler at all. *"I am fairly sure Godot has no behaviour tree"* is
> not the same kind of sentence as the block above.

### Where it does real work

| | |
|---|---|
| The character | **`Guard`**, a new `CharacterBody2D` in `godot/game/main.tscn` — the three-trap room |
| What it replaces | **Nothing.** There is no enemy in this project and there never has been: `grep -ril "enemy\|boss" godot/**/*.tscn` is empty at tag `a8`. This is not a refactor, so there is no earlier behaviour to pin — the pin in Step 2 is the **player's**, unchanged |
| What it decides | Where the guard walks, whether it stops, whether it chases, whether it strikes |
| Not a side demo | The guard patrols the room the player plays in, is armed against by the same traps, and dies to the swing that A7 measured |

**The one thing that makes this room worth putting a guard in.** The spike
traps arm when the **player** walks into their detect area — `spike_trap.gd`'s
`_on_detect_body_entered` masks layer 2 only. So a trap the guard must wait
out is a trap **the player just armed by running over it**. The guard's
highest-priority branch therefore depends on where the player has been, and
the interesting behaviour — *the player kites the guard across a trap* — is
not scripted anywhere. It falls out of the tree's priority order.
**[decided — that this is the behaviour worth building]**

---

## 2. The learner

**A Godot 4 programmer who can write GDScript and has never written game AI.**
**[decided]**

| They already know | They do not know |
|---|---|
| GDScript syntax, `_physics_process`, signals, scenes and nodes | What a behaviour tree is |
| How to run a scene and read the output panel | That a tree is re-entered from the root every tick |
| That an NPC needs *some* way to decide | That `RUNNING` exists, or why an action needs it |
| Enough to recognise an `if/elif` chain growing out of control | Why priority order is a design decision rather than a detail |

**Specifically not assumed:** that they have taken this course. The starter
project opens on its own and the tutorial does not refer to `The Lost`.
A classmate who has finished Assignments 1–7 is a *second* audience and the
tutorial's closing challenge is aimed at them. **[decided]**

---

## 3. Learning objectives

> **[AUTHOR] — written by Tiantong Zhang, 2026-11-28.** Assignment 9:
> *"You write the learning objectives … in your own words."* Claude's
> **[proposal]** draft is in this file's history at the commit before this
> one; `FRICTIONAL.md` records what changed between the two and why.

| # | After the tutorial, the learner can… | Exercise | Check |
|---|---|---|---|
| **LO1** | Given the statuses returned by a list of child nodes, predict where a Sequence and a Selector will stop, then implement both nodes so their traces match your prediction. | **E1** | `test_e1_composites.gd` |
| **LO2** | Implement `TargetInSight` so it detects targets within range and in front of the guard, and verify that checking sight leaves the guard's movement unchanged. | **E2** | `test_e2_condition.gd` |
| **LO3** | Predict what the guard will do when it sees both a live hazard and a target, then swap `survive` and `fight` and run the same scenario to check your prediction. | **E3** | `test_e3_priority.gd` |
| **LO4** | Given a frame from the debug view, identify which branch ran and point to the condition or priority rule that explains it. A learner demonstrates this by explaining the trace aloud. | — | **human only.** §9 |

**LO4 has no check and that is the point.** A headless run can assert which
branch ran; it cannot assert that a person looking at the screen can tell.
Assignment 9 asks which objectives only a real learner can show, and this is
the one. The author's last sentence names how it is demonstrated instead —
*by explaining the trace aloud* — which is a thing a person does and not a
thing a file has.

**Three of the four name the verification in the objective itself**
(*"so their traces match your prediction"*, *"verify that … movement
unchanged"*, *"run the same scenario to check your prediction"*). That was
not in the draft and it is why these are testable: each one says what would
show it had been met.

---

## 4. The implementation specification

### 4.1 Observable rules

Measurable, each with a number. **One decision tick = 0.100 s = 6 physics
frames at 60 Hz.** **[proposal — the rules; the tick length is [decided]]**

| # | Rule |
|---|---|
| **R1** | The guard patrols between `POST_WEST` x = 128 and `POST_EAST` x = 240, turning within one decision tick of reaching a post, and dwelling `DWELL_SECONDS` ± a seeded jitter at each |
| **R2** | When the player is within `SIGHT_PX` = 72 px **and** no wall lies between them, the guard leaves Patrol for Chase **within one decision tick** |
| **R3** | When the player is within `STRIKE_PX` = 16 px the guard strikes: its `Attack` area is monitoring for `STRIKE_ACTIVE` = 0.100 s and off otherwise, and it cannot strike again for `STRIKE_COOLDOWN` = 0.800 s |
| **R4** | When a trap within `TRAP_LOOKAHEAD_PX` = 40 px ahead of the guard is `WARNING` or `FIRING`, the guard **holds position** — zero horizontal velocity — and resumes within one decision tick of that trap leaving those states. **This outranks Chase** |
| **R5** | The guard takes one damage when a trap fires while its `Hurtbox` overlaps that trap's `HurtArea`, and one damage when the player's `Hitbox` overlaps its `Hurtbox`. At zero health it stops deciding |
| **R6** | The guard writes **no** player state and **no** trap state. It reads `player.global_position`, `player.health`, `trap.state` and `trap.warning_remaining()`, and writes only its own nodes |
| **R7** | The tree is re-entered **from the root** on every decision tick. No node holds a reference to "the branch we were in" |
| **R8** | With the same seed, the same spawn positions and a pinned frame rate, two runs of the same scenario produce an identical decision trace |

### 4.2 Boundaries

Unchanged by this work: **player movement, collision, input bindings, the
game-state authority of Assignment 7** (both `AnimationPlayer`s and the
partition), every A5 shader, every A6 effect scene, the trap's state machine
and all four of its timings, and every existing test's expectations.

**Two crossings this brief names in advance**, as A7 named three:

1. **A new input action `toggle_ai_debug`.** Assignment 9 requires the debug
   view to be toggled by an input action. The map goes from four actions to
   five, so `test_input_map.gd`'s count assertion **changes from 4 to 5** and
   its key-press loop gains one entry. That is a predicted change to an
   existing test, recorded here before it happens. **[decided]**
2. **`godot/game/main.tscn` gains a `Guard` instance.** Adding a node to the
   room is what "doing real work in the game, not a side demo" means, and A6
   added effect nodes to the same scene.

**Not crossed, and it would have been easier to cross.** The trap's
`HurtArea` masks layer 2 only, so it cannot damage the guard. Widening that
mask is one number in `spike_trap.tscn` and `CLAUDE.md` forbids it
(*"collision layers and existing shapes"*). Instead the guard owns a
`Hurtbox` on layer 3 `Enemy` masking layer 4 `Hazard`, connects to each
trap's existing `fired` signal, and asks **its own** area whether it overlaps
that trap's hurt cell. Same outcome; the damage rule lives with the thing
being damaged. **[decided]**

### 4.3 The evidence split

| Rule | Checked by | How |
|---|---|---|
| R1 patrol and turn | **headless** | drive the scene 10 s, assert the x range and ≥ 3 turns |
| R2 sight, and the wall case | **headless** | place the player at 71 px and at 73 px, and once behind a wall |
| R3 strike window and cooldown | **headless** | sample `Attack.monitoring` every physics frame across one strike |
| R4 trap hold outranks chase | **headless** | drive the **player** over trap 1 through the real input map, then assert the guard's velocity is 0 while that trap warns |
| R5 damage, both sources | **headless** | one test per source; the swing one presses `attack` through `Input.parse_input_event` |
| R6 writes nothing | **headless + review** | snapshot every player and trap property before and after 10 s, plus `grep` for writers |
| R7 re-entry from the root | **headless** | the tree records the node path it ran; assert it starts at the root every tick |
| R8 determinism | **headless** | run the same scenario twice in one process and compare the traces byte for byte |
| Cost | **measurement** | §4.4's script |
| **Does the debug view show the decision the tests assert?** | **HUMAN** | play with it on |
| **Does the guard read as a guard, or as a thing on rails?** | **HUMAN** | play the room several times |
| **Does the kite-across-a-trap moment happen in play?** | **HUMAN** | the tests prove the rule; only playing shows whether it is a *moment* |
| **Does the tutorial work from a fresh clone?** | **HUMAN** | follow it exactly, record every break |
| **Where does a real learner get stuck?** | **HUMAN** | §7's tryout |

**No headless run establishes any HUMAN row.** That is the point of the split
and it is the same split A5 through A7 used.

### 4.4 The budget

| | |
|---|---|
| Agents the design allows | **8** guards in one room |
| Decision clock | a **0.100 s interval counted on the physics tick** — the tree is evaluated every 6th `_physics_process`, movement is applied every frame from the last decision |
| Target | 60 fps, so 16.67 ms per frame |
| **Budget** | **≤ 0.10 ms per agent per decision tick** at 8 agents, which is ≤ 0.8 ms every 6th frame, ≤ 0.8 % of the frame |
| Measured by | `godot/tests/cost_behaviour_tree.gd`, Assignment 6's method: an empty-scene baseline, 60 warm-up frames, 300 timed frames, **three repeats in three fresh processes**, all at `--fixed-fps 60`, debug visualization **off** |

**[proposal — the number. It is an estimate until the script runs, and the
measurement goes in `TEST-REPORT.md` whether or not it agrees.]**

### 4.5 The debug visualization

Toggled by `toggle_ai_debug`. It draws, above each guard: the **name of the
leaf that returned `RUNNING` or `SUCCESS` this tick**, the sight radius, the
line to the player when sight succeeds, and the trap lookahead box in the
colour of the trap's state. **[proposal]**

It is drawn by a separate node that **reads** the tree's last trace and writes
nothing — the same presentation/state rule as `trap_warning_driver.gd` and
`player_anim.gd`.

---

## 5. The tree

```mermaid
graph TD
  ROOT["Selector (root)"] --> SURV["Sequence · survive"]
  ROOT --> FIGHT["Sequence · fight"]
  ROOT --> PAT["Action · Patrol"]
  SURV --> C1["Condition · ArmedTrapAhead"]
  SURV --> A1["Action · HoldPosition"]
  FIGHT --> C2["Condition · PlayerInSight"]
  FIGHT --> SEL2["Selector"]
  SEL2 --> S3["Sequence · in range"]
  SEL2 --> A3["Action · MoveToPlayer (RUNNING)"]
  S3 --> C3["Condition · PlayerInStrikeRange"]
  S3 --> A2["Action · Strike (RUNNING while active)"]
```

Five node types, written from scratch: `BTNode` (the base and the status
enum), `Sequence`, `Selector`, `Condition`, `Action`. **No blackboard class** —
the guard itself is the context object every leaf is handed, which is one
fewer idea for a first behaviour tree and is stated as a simplification in the
tutorial rather than presented as the only way. **[proposal]**

---

## 6. The exercise plan

> **[AUTHOR] — the three failure messages below were written by Tiantong
> Zhang, 2026-11-28**, and are installed verbatim as `WHY_SEQUENCE`,
> `WHY_SIDE_EFFECT` and `WHY_HURT` in `scripts/teach_checks.py`. The
> mechanics (what the starter stubs, what the check drives) are
> implementation and are Claude's.
>
> **There are ten messages, not three.** Each exercise's check has several
> assertions and each has its own `WHY_`. The author owns one per exercise;
> the remaining seven are Claude's and `SOURCES.md` says so. The one a
> learner meets first in E2 is `WHY_BLIND`, not the author's
> `WHY_SIDE_EFFECT` — the starter's sight condition is blind, not
> side-effecting, so the author's message is the one a learner reaches after
> their own first fix.

`teach/starter/` and `teach/solution/` are **standalone Godot projects** —
greybox rectangles, no art from the game, openable without the rest of the
repository. Each has the same three scenarios and the same `tests/` folder.

### E1 — what a composite does with its children's statuses · LO1

| | |
|---|---|
| Starter provides | `BTNode`, the status enum, the leaves, a working scene, and `Sequence.tick()` / `Selector.tick()` **stubbed to return `SUCCESS` unconditionally** |
| The learner writes | both composites: `Sequence` stops on the first non-`SUCCESS`; `Selector` stops on the first non-`FAILURE` |
| The check asserts | with the player out of sight, the guard patrols and **never** enters Chase; with a condition failing inside `survive`, the tree falls through to `fight` rather than holding |
| A typical wrong answer | returning `SUCCESS` from `Sequence` after a child `FAILURE` |
| Its failure message **[AUTHOR]** | `HazardAhead returned FAILURE, but the sequence still ran its action. Check where Sequence.tick() returns the child's status.` |

### E2 — a condition reads, and only reads · LO2

| | |
|---|---|
| Starter provides | `PlayerInSight.tick()` **returning `FAILURE` unconditionally**, plus a working `MoveToPlayer` |
| The learner writes | the distance test, the wall test, and nothing else |
| The check asserts | the guard switches to Chase **within one decision tick** at 71 px, does not at 73 px, does not through a wall — **and** that the player's position and velocity are byte-identical before and after the tick in which the condition ran |
| A typical wrong answer | moving the guard inside the condition, so the first tick both decides and acts |
| Its failure message **[AUTHOR]** | `The guard ended up in different places when both targets were out of sight. Check whether _target_in_sight() changes movement or facing while it checks visibility.` |

### E3 — where a branch sits is a design decision · LO3

| | |
|---|---|
| Starter provides | the finished tree with `survive` and `fight` **in the wrong order**, and a scenario that kites the guard across an armed trap |
| The learner writes | the one line that reorders them, and a sentence in a comment saying what they predicted |
| The check asserts | the guard survives the kite: it holds while trap 1 is `WARNING` or `FIRING`, and its health is unchanged at the end of the scenario |
| A typical wrong answer | leaving the order and adding a distance check inside `MoveToPlayer` |
| Its failure message **[AUTHOR]** | `The guard chased the target onto a firing hazard. Check whether survive comes before fight in _build_tree().` |

**Every check runs in both projects and must behave differently:**

```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_composites.gd 60   # PASS
GODOT_PROJECT=teach/starter  ./scripts/run-test.sh test_e1_composites.gd 60   # FAIL, on an assertion
```

A check that fails on the starter with a `SCRIPT ERROR` has failed for the
wrong reason and teaches the learner only that the starter is broken. Every
stub therefore **parses and runs**.

---

## 7. Three predicted learner challenges

Compared against what the tryout actually shows, in `teach/REPORT.md`.
**[proposal]**

| # | Prediction |
|---|---|
| **C1** | **`RUNNING` is skipped.** The learner returns `SUCCESS` from `MoveToPlayer` on the tick it starts moving, because the move "worked". The guard then re-decides from the root every tick, the Sequence advances to `Strike` out of range, and the symptom — a guard that twitches instead of walking — looks like a movement bug, not a status bug |
| **C2** | **The tree is read as a state machine.** The learner expects the guard to *stay* in Chase, and writes a flag to make it so. The symptom is that the trap branch stops working, because the flag outranks the tree |
| **C3** | **A condition is given a side effect.** `PlayerInSight` sets `facing`, or starts the chase, because it already computed the direction. The tree still looks right and the guard acts one tick early |
| **C4** | **E3's reorder is believed before it is run.** The learner reads the tree, sees that both branches are correct, and cannot predict that order alone changes the outcome. This is the one I most expect the tryout to contradict, in either direction |

## 8. Four predicted implementation failures

Each with the check that catches it. **[proposal]**

| # | What could go wrong | The check that catches it |
|---|---|---|
| **H1** | The tree ticks every physics frame instead of every 6th, because the interval accumulator is reset in the wrong place. Nothing looks wrong — the guard behaves *better* — and the cost is six times the budget | `cost_behaviour_tree.gd` against §4.4, plus a tick-count assertion in R7's test |
| **H2** | `PlayerInSight` uses `position` instead of `global_position`, so sight is measured from the guard's parent. In this room the parent is at the origin and the test at 71 px still passes | the wall case and the 73 px case, which only agree with the 71 px case if the origin is right |
| **H3** | The guard writes `player.velocity` or calls `trap.disarm()` to "help" a branch succeed | R6's before/after snapshot, plus `grep -n "player\.\|trap\." godot/features/enemy/` in review |
| **H4** | The seeded `RandomNumberGenerator` is created but never seeded, or seeded from `randomize()`. Two runs differ and nobody notices because each run passes on its own | R8's two-runs-in-one-process trace comparison. **A test that runs a thing once cannot see this** |
| **H5** | A check passes on the starter because solution code was copied into it to make it behave | every check is run against **both** projects and both logs are recorded; `git diff teach/starter/` in review |

## 9. The four brief answers

**Is the technique built into Godot? If so, what will the tutorial show of
what it does underneath?**
**No.** Godot 4.7.2 ships `Node`, `NavigationAgent2D`, `AStarGrid2D` and no
behaviour tree of any kind — no `BTNode`, no composite, no blackboard. Every
line of the tree is in this repository and the tutorial reads the real file.
There is nothing underneath to reveal, because there is nothing on top.

**On which clock does the AI decide, and what does that cost at your agent
count?**
On the **physics tick**, every **6th** one — a 0.100 s decision interval
counted in `_physics_process`, not a `Timer` and not `_process`. Physics,
because the guard's movement and the hitbox overlap that kills it are both
read on the physics tick, and A7's measurement is what established that a
writer and a reader on the same tick disagree by **0 s**. Movement applies
every frame; only the *decision* is throttled. The budget is §4.4's and the
measurement is `TEST-REPORT.md`'s.

**What makes the behaviour deterministic enough to test?**
Four things, and the test fails without any one of them: a
`RandomNumberGenerator` **instance** per guard, seeded from an exported
`rng_seed` (never `randomize()`); fixed spawn positions declared in the
scenario scene rather than computed; `--fixed-fps` through
`scripts/run-test.sh`; and a decision interval counted in **physics frames**
rather than in accumulated `delta`, so it cannot drift. R8 asserts the result
by running the same scenario twice in one process and comparing traces.

**Which objectives can a headless check verify, and which can only a real
learner show?**
LO1, LO2 and LO3 each have a check, and each check establishes exactly one
thing: *this learner's code makes this assertion pass*. **LO4 has none** —
whether a person can read a decision off the debug view is not a property of
any file. Nor is whether the explanation landed: a learner can pass all three
checks by pattern-matching the failure messages, which is why the tryout and
the fresh-clone walkthrough carry points no check can earn.

---

## 10. What this brief does not settle

- Whether 72 px of sight and 16 px of strike range make a guard that is fun
  to fight. They make one that is testable; §4.3 leaves the rest to play.
- Whether three exercises is the right number. It is the assignment's
  minimum, and the tutorial's closing challenge carries what did not fit.
- Whether the guard should flee at low health. A fourth branch is one more
  idea in a tutorial that already has three, and it is the challenge.
- **Whether the author's rewrite of §3 and §6 keeps the shape above.** It may
  not, and if it does not, this brief gets a dated revision rather than a
  quiet edit.


---

# Revision 9.0.1 — 2026-11-28 — sight is a facing cone, because this room has nothing to hide behind

**Supersedes §4.1's R2 and the wall row in §4.3.** Written **before the first
line of the behaviour tree**, which is the only reason it is a revision and
not a correction.

## 1. Why

R2 said the guard sees the player *"within `SIGHT_PX` = 72 px **and** no wall
lies between them"*, and §4.3 promised a headless test of the wall case.

Then the room was inspected. `godot/game/main.tscn` holds a `Floor`
(640 × 160, centred at y = 280, so entirely **below** the walkway), a
`WallLeft` at x = −8 and a `WallRight` at x = 648. Three trap instances, a
player, and emitters. **There is no interior geometry of any kind.** Every
collider on layer 1 is either under the floor or outside the room.

So a raycast between guard and player, in this room, **cannot ever be
blocked**. R2's second clause would have been code that runs, returns the
same answer every time, and is covered by a test that passes for a reason
unrelated to what it claims to check. That is the shape of
`test_input_map.gd` before Assignment 7 — an assertion that an action exists,
passing happily while the action carried no key.

## 2. What R2 becomes

> **R2.** When the player is within `SIGHT_PX` = 72 px **and on the side the
> guard is facing**, the guard leaves Patrol for Chase **within one decision
> tick**. A player behind the guard is not seen at any distance.

**[decided]** A facing cone needs no new geometry, is exercised by this room
every time the guard turns at a post, and gives the player something to do
with the information: you can get behind a guard. An always-true clause gives
them nothing.

## 3. What it costs, stated rather than hidden

**Occlusion is now untested and unimplemented.** A guard in this room can see
through a pillar, because there is no pillar. That is a limitation of the
level, not of the tree, and it is the tutorial's **closing challenge**: the
learner adds a `RayCast2D` against layer 1 and a scenario with something to
hide behind. The starter and solution projects, which are greybox and build
their own scenarios, **do** get an occluder — so the exercise the challenge
extends has somewhere to run.

## 4. What this changes in the tests

| | before | after |
|---|---|---|
| §4.3 R2 row | 71 px, 73 px, and once behind a wall | 71 px, 73 px, and once **behind the guard** |
| `PlayerInSight` | distance + raycast | distance + `sign(to_player.x) == facing` |

Everything else in §4 stands: the tick, the budget, the boundaries, the
evidence split and R1 and R3 through R8 are untouched.


---

# Revision 9.0.2 — 2026-11-28 — R6's one exception, named before it is taken

**Amends §4.1's R6.** Also written before the first line of the tree.

R6 says the guard *"writes no player state and no trap state … and writes
only its own nodes."* As written that forbids the guard from hurting the
player, because `health` is player state — and a guard that cannot hurt you
is a patrol animation, not an opponent.

This is the same shape as Assignment 7's one exception, and it gets the same
treatment: **named in the brief, not discovered in the diff.**

> **R6 (amended).** The guard writes no player or trap **property**, and
> calls no trap method. Its one write outside itself is
> **`player.take_damage(1)`**, the player's own public damage method —
> the same call `spike_trap.gd:101` already makes. Everything else is a
> read: `player.global_position`, `player.health`, `trap.state`,
> `trap.warning_remaining()`.

**What the test asserts, therefore, is narrower and more useful than "writes
nothing".** It snapshots the player's `global_position`, `velocity`,
`facing` and every trap's `state`, `warn_amount` and `_elapsed` across ten
seconds of guard activity **with the strike disabled**, and asserts they are
untouched. With the strike enabled it asserts `health` is the **only** thing
that moved. A test for "writes nothing at all" would have had to be deleted
the moment the guard became dangerous; this one survives it.

**Why not route damage the other way.** The player's `Hitbox` could own both
directions, or a referee node could. Both put the decision to hurt someone
somewhere other than the thing that decided to swing, and A7's authority
rule is about exactly that: the node that owns a fact writes it.
