# Writing a behaviour tree from scratch, in Godot 4

**CSYE 7270 · Tiantong Zhang**

> ### How to read this file while it is being written
>
> Every block marked **[WRITE THIS]** is the author's to write, in their own
> words, and an agent does not touch them — `CLAUDE.md`'s Ownership section
> says so and Assignment 9 requires it. What is already here is the
> mechanical half: the commands, the diagrams and the file names, all of
> which are read off the real projects.
>
> **Delete this box before submitting.**

---

## Who this is for

> **[WRITE THIS]** One short paragraph. `CHANGE-BRIEF.md` §2 has the
> material: a Godot 4 programmer who can write GDScript and has never
> written game AI. Say what you assume they know and what you do not.

## What you will be able to do

> **[WRITE THIS]** Your learning objectives from `CHANGE-BRIEF.md` §3, in
> your own words, as "after this tutorial you can …". Four of them, and one
> of them — reading a decision off the debug view — has no check, which is
> worth saying out loud here.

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

> **[WRITE THIS]** Why this is worth the ceremony over an `if/elif` chain,
> in your words. The honest answer is not "it is cleaner" — say what you
> actually think it buys and what it costs.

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

A grey **agent** walks a beat between two posts. A blue **target** stands to
the east. A grey plate on the floor is a **hazard**: when the *target*
stands on it, it warns for 0.40 s, fires for 0.18 s, then cools down.

| File | What it is |
|---|---|
| `bt/*.gd` | the behaviour tree. Six files, none of which knows this arena exists |
| `agent.gd` | the agent: its tree, its conditions, its actions |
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

It is already written in `agent.gd`'s `_build_tree()`. Three things in it
are missing or wrong, and they are the three exercises.

---

## 3. Exercise 1 — what a composite does with its children's statuses

**Objective.**

> **[WRITE THIS]** One sentence: what the learner can do after this that
> they could not before.

**What to change.** `bt/bt_sequence.gd` and `bt/bt_selector.gd`. Both
`tick()` bodies currently run every child and return `SUCCESS`.

**The check.**

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e1_composites.gd 60
```

> **[WRITE THIS]** Your explanation. Things worth covering, in whatever
> order you think teaches: that a composite returns the status of the child
> it stopped at, not a status of its own; that "stops" is the whole
> behaviour; and what you see on screen when neither of them stops.

**When it passes**, run it against the solution too and read both outputs:

```bash
GODOT_PROJECT=teach/solution ./scripts/run-test.sh test_e1_composites.gd 60
```

---

## 4. Exercise 2 — a condition reads, and only reads

**Objective.**

> **[WRITE THIS]**

**What to change.** `agent.gd`, `_target_in_sight()`. It returns `false`
today. Return `true` when the target is within `SIGHT_PX` **and** on the
side `facing` points.

**The check.**

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e2_condition.gd 60
```

This check has two halves. Three cases pin the rule — 71 px in front, 73 px
in front, 71 px behind — and then it runs the whole arena twice with an
unseen target parked at two different distances and asserts the agent ends
in the same place to four decimals.

> **[WRITE THIS]** Why that second half is there, in your words. The thing
> it catches is a condition that *works* and also does something, and the
> reason that is a bug is not obvious.

---

## 5. Exercise 3 — where a branch sits is a design decision

**Objective.**

> **[WRITE THIS]**

**What to change.** `agent.gd`, `_build_tree()`. Two lines.

**The check.**

```bash
GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e3_priority.gd 60
```

> **[WRITE THIS]** Your explanation. The thing that makes this exercise
> worth three of anything: **both branches are correct**, nothing is
> broken, and the agent still dies. Say what you predicted before you ran
> it — and if you predicted right, say that too.

---

## 6. When all three pass

```bash
for c in test_e1_composites test_e2_condition test_e3_priority; do
  GODOT_PROJECT=teach/starter ./scripts/run-test.sh $c.gd 60
done
```

Then open the arena and watch it. **The checks cannot tell you whether it
reads as a guard.**

> **[WRITE THIS]** What you want them to look at, and what you think they
> will see.

---

## 7. The challenge

The agent can see through walls, because this arena has nothing to see
through. `arena.tscn` has a `Pillar` node, hidden and disabled, sitting at
x = 300.

Make sight stop at it:

1. show the pillar and enable its collision;
2. give the agent a `RayCast2D` and point it at the target each tick;
3. add the raycast to `_target_in_sight`, **after** the distance and facing
   tests — a raycast is the most expensive thing in the tree and the two
   cheap tests reject most candidates before it runs;
4. write a fourth check: the target behind the pillar, 40 px away, in
   front, and `TargetInSight` must answer `FAILURE`.

The game this came from took the same decision the other way, and
`../CHANGE-BRIEF.md` revision 9.0.1 says why: its room has no interior
geometry at all, so a raycast there could never be blocked and a test of it
would have passed for a reason unrelated to what it claimed to check.

> **[WRITE THIS]** Optional: a second challenge of your own.

---

## Where to look when something is wrong

`DEBUGGING.md`, beside this file. Every entry in it is a failure that
actually happened while this was being built.
