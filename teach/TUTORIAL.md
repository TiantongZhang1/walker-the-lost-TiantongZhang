# Writing a behaviour tree from scratch, in Godot 4

**CSYE 7270 · Tiantong Zhang**

---

## Who this is for

This tutorial is for someone who can write GDScript and run a Godot scene
but is new to game AI. I assume you know how to open a project, find a script
and follow a function call. We'll start by tracing a single decision before
changing any code.

## What you will be able to do

After this tutorial you will be able to:

1. Given the statuses returned by a list of child nodes, predict where a
   Sequence and a Selector will stop, then implement both nodes so their
   traces match your prediction.
2. Implement `TargetInSight` so it detects targets within range and in front
   of the guard, and verify that checking sight leaves the guard's movement
   unchanged.
3. Predict what the guard will do when it sees both a live hazard and a
   target, then swap `survive` and `fight` and run the same scenario to check
   your prediction.
4. Given a frame from the debug view, identify which branch ran and point to
   the condition or priority rule that explains it. A learner demonstrates
   this by explaining the trace aloud.

---

## 1. The idea

A behaviour tree is a tree of nodes. You ask the root what to do, it asks
its children, and each one answers with **one of three statuses**:

| Status | Means |
|---|---|
| `SUCCESS` | I finished, and it worked. |
| `FAILURE` | I cannot do this, or the thing I check is not true. |
| `RUNNING` | I have started and I am not finished. Ask me again next tick. |

Two kinds of node have children, and they differ in one word:

```mermaid
graph LR
  SEQ["Sequence · AND<br/>stops at the first child<br/>that is NOT SUCCESS"]
  SEL["Selector · OR<br/>stops at the first child<br/>that is NOT FAILURE"]
```

Everything else is a leaf: a **condition**, which answers a question, or an
**action**, which changes something.

An `if/elif` chain could handle these three rules with less setup. A
behaviour tree lets us put the stopping rules in reusable nodes and read the
branch order directly where we build the guard's tree. That costs a few extra
files, but the same Selector can choose between surviving and fighting at the
root, then choose between striking and approaching inside `fight`.

### Godot does not have one

```gdscript
ClassDB.class_exists("BehaviorTree")   # false
ClassDB.class_exists("BTNode")         # false
ClassDB.class_exists("Blackboard")     # false
```

That is a real probe against the 4.7.2 binary, run on 2026-11-28 and
recorded in `../CHANGE-BRIEF.md` §1. There is no node to drag in. Six small
files is the whole implementation, and you are about to read all of them.

---

## 2. The arena

Open `teach/starter/` in Godot 4.7.2 and press F5.

A grey **guard** walks a beat between two posts. A blue **target** stands to
the east. A grey plate on the floor is a **hazard**: when the *target*
stands on it, it warns for 0.40 s, fires for 0.18 s, then cools down.

| File | What it is |
|---|---|
| `bt/*.gd` | the behaviour tree. Six files, none of which knows this arena exists |
| `guard.gd` | the guard: its tree, its conditions, its actions |
| `hazard.gd`, `target.gd`, `arena.gd` | the world, in about eighty lines |
| `tests/*.gd` | the three checks, one per exercise |

Run all three checks now, before changing anything:

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e1_composites.gd 60
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e2_condition.gd 60
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e3_priority.gd 60
```

All three fail. **Read what they say** — each failure prints the reason
indented under it, and those paragraphs are the tutorial too.

### The tree you are building

```mermaid
graph TD
  ROOT["Selector · root"] --> SURV["Sequence · survive"]
  ROOT --> FIGHT["Sequence · fight"]
  ROOT --> PAT["Action · Patrol"]
  SURV --> C1["Condition · HazardAhead"]
  SURV --> A1["Action · KeepClear"]
  FIGHT --> C2["Condition · TargetInSight"]
  FIGHT --> SEL2["Selector · engage"]
  SEL2 --> S3["Sequence · in range"]
  SEL2 --> A3["Action · MoveToTarget"]
  S3 --> C3["Condition · TargetInStrikeRange"]
  S3 --> A2["Action · Strike"]
```

It is already written in `guard.gd`'s `_build_tree()`. Three things in it
are missing or wrong, and they are the three exercises.

---

## 3. Exercise 1 — what a composite does with its children's statuses

**Objective.**

Implement `Sequence` and `Selector` and use the trace to show which child
made each node stop.

**What to change.** `bt/bt_sequence.gd` and `bt/bt_selector.gd`. Both
`tick()` bodies currently run every child and return `SUCCESS`.

**The check.**

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e1_composites.gd 60
```

A Sequence moves to the next child after SUCCESS. A Selector tries the next
child after FAILURE. When either node stops early, return the status of the
child that stopped it. In the starter, both nodes keep going, so the trace can
show a failed hazard check followed by a hold action, or patrol running after
a branch has already claimed the tick.

**When it passes**, run it against the solution too and read both outputs:

```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_composites.gd 60
```

---

## 4. Exercise 2 — a condition reads, and only reads

**Objective.**

Implement and test a sight condition that checks the target's distance and
the guard's facing without changing either character's state.

**What to change.** `guard.gd`, `_target_in_sight()`. It returns `false`
today. Return `true` when the target is within `SIGHT_PX` **and** on the
side `facing` points.

**The check.**

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e2_condition.gd 60
```

This check has two halves. Three cases pin the rule — 71 px in front, 73 px
in front, 71 px behind — and then it runs the whole arena twice with an
unseen target parked at two different distances and asserts the guard ends
in the same place to four decimals.

The first half of the check asks whether the guard can see targets at three
specific positions. The second half parks the target at two different
positions where it should be unseen and compares where the guard finishes.
Both runs should follow the same patrol. If one finishes somewhere else, look
for a state change inside the sight check, such as turning the guard while
calculating the target's direction.

---

## 5. Exercise 3 — where a branch sits is a design decision

**Objective.**

Predict which branch will run when danger and a visible target compete, then
change the root's child order and verify the result.

**What to change.** `guard.gd`, `_build_tree()`. Two lines.

**The check.**

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e3_priority.gd 60
```

Before running the check, write down which branch you expect to act first
when the guard sees both the target and the hazard. With `fight` first, a
successful or running `fight` branch ends the root's search for that tick, so
`survive` never runs. Move `survive` above `fight` and repeat the same setup.
Compare the trace and the guard's health across the two runs to see what the
order changed.

---

## 6. When all three pass

```bash
for c in test_e1_composites test_e2_condition test_e3_priority; do
  GODOT_PROJECT=teach/starter ./scripts/run-test.sh $c.gd 60
done
```

Then open the arena and watch it. **The checks cannot tell you whether it
reads as a guard.**

Watch what the guard does when the hazard becomes active during a chase, and
use the trace to identify the tick where it switches to `survive`. Then watch
which branch runs when the hazard clears.

---

## 7. The challenge

The guard can see through walls, because this arena has nothing to see
through. `arena.tscn` has a `Pillar` node, hidden and disabled, sitting at
x = 300.

Make sight stop at it:

1. show the pillar and enable its collision;
2. give the guard a `RayCast2D` and point it at the target each tick;
3. add the raycast to `_target_in_sight`, **after** the distance and facing
   tests — a raycast is the most expensive thing in the tree and the two
   cheap tests reject most candidates before it runs;
4. write a fourth check: the target behind the pillar, 40 px away, in
   front, and `TargetInSight` must answer `FAILURE`.

The game this came from took the same decision the other way, and
`../CHANGE-BRIEF.md` revision 9.0.1 says why: its room has no interior
geometry at all, so a raycast there could never be blocked and a test of it
would have passed for a reason unrelated to what it claimed to check.

Move the target out of sight while the guard is holding, and predict which
branch will take over after the hazard clears. Run the scene and use the first
tick after the switch to check your prediction.

---

## Where to look when something is wrong

`DEBUGGING.md`, beside this file. Every entry in it is a failure that
actually happened while this was being built.
