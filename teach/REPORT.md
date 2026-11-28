# REPORT.md — the pedagogical report

**Assignment 9 · The Lost · Tiantong Zhang**

Three parts, as Assignment 9 asks: the learner and why the progression is
shaped this way, an analysis of the implementation with its measured cost
and its limits, and the predicted learner challenges.

> **No tryout and no fresh-clone walkthrough were run.** Assignment 9:
> *"Without a tryout, effectiveness claims are labelled as predicted."*
> Part 2 — architecture, cost, limits — is measurement and stands on its
> own. **Part 3 is prediction only, and nothing in this report should be
> read as evidence that the tutorial teaches anyone anything.**

> **Part 1's rationale and Part 3's verdicts are the author's.** Part 2 is
> an analysis of code and measurements and is Claude's, as `SOURCES.md`
> records. Part 1 is written. The one block still marked **[WRITE THIS]** —
> why this progression — is waiting for the author, and Part 3's verdicts
> wait for the tryout.

---

## 1. The learner, the objectives, and why this order

### Who

A Godot 4 programmer who can write GDScript and has never written game AI.
`CHANGE-BRIEF.md` §2 has the full table of what is assumed and what is not.
The starter opens on its own and never mentions *The Lost*, because a
teaching package that requires the author's game is a teaching package for
one person.

### The objectives

Written by the author; `CHANGE-BRIEF.md` §3 is the same four with their
exercise and check beside them.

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

**Three of the four name their own verification**, which is what makes them
objectives rather than topics: *so their traces match your prediction*,
*verify that … movement unchanged*, *run the same scenario to check your
prediction*. LO4 names a person doing something instead, because no file can
hold the evidence for it.

### Why this progression

> **[WRITE THIS]** Why composites → condition → priority, and not some
> other order. Some material to argue with or against:
>
> - E1 first because nothing else in the tree means anything until a
>   composite stops. With both of them returning SUCCESS the tree is not a
>   tree, it is a list that runs every tick.
> - E2 second because it is the smallest possible leaf and the one place a
>   learner's instinct — "I already computed the direction, I'll just turn
>   while I'm here" — is wrong in a way the tree cannot defend against.
> - E3 last because it needs both of the others working before it shows
>   anything at all, and because it is the only one whose answer is not in
>   the code. **Both branches are correct and the agent still walks onto a
>   firing hazard** — on every one of the 16 decisions where it can see one
>   ahead, per `evidence/a9/e3-starter.txt`. It is *unhurt* at the end of
>   that run, which is the point: the check asserts the chase, not the
>   funeral, because an earlier version asserted the funeral and passed.
>
> That last point is the one I would build the whole tutorial around if I
> could only keep one.

### What has no check, and why that is deliberate

LO4 — reading a decision off the debug view — has no check and cannot have
one. Whether a person looking at a screen can tell which branch ran is not
a property of any file. `TEST-REPORT.md` §6 lists it with the other HUMAN
rows.

---

## 2. The implementation

### Architecture

Six files, none of which knows the game exists:

| File | Lines of code | What it is |
|---|---|---|
| `bt_node.gd` | ~20 | the three statuses, `run()` (instrumentation) and `tick()` (abstract) |
| `bt_composite.gd` | ~10 | children, and an assert that there is at least one |
| `bt_sequence.gd` | 5 | stop at the first non-SUCCESS |
| `bt_selector.gd` | 5 | stop at the first non-FAILURE |
| `bt_condition.gd` | ~8 | a `Callable` returning bool |
| `bt_action.gd` | ~8 | a `Callable` returning a status |

The agent is the context object every leaf is handed. **There is no
blackboard**, and that is a teaching decision with a cost: a blackboard is
the right answer the moment two agents must share what they know, and this
tree would have to grow one. It is stated in `bt_node.gd` rather than
implied to be the only way.

**`run()` versus `tick()`** is the one piece of ceremony that is not the
algorithm. `run()` appends the node's name to `ctx.bt_trace` and records its
status, then calls `tick()`. Composites call `run()` on their children. That
is how `test_guard_bt.gd` asserts R7 — *the tree is re-entered from the
root* — by a machine rather than by belief: **597 traces in a ten-second
run, 597 of them beginning at `root`.** It is also how the debug view draws
the deciding leaf without the tree knowing a debug view exists.

### The decision clock

Every **6th physics frame**, counted in frames rather than in accumulated
`delta`. An accumulator drifts, and a drifting decision interval makes a
seeded run stop being reproducible — which is the difference between R8
being testable and not. Movement applies every frame from the last decision;
only the decision is throttled.

Assignment 7 established the two-clocks argument for this project: a writer
and a reader on the same tick disagree by **0 s**. The guard's movement, the
hitbox overlap that kills it, and its decisions are all on physics.

### Cost

Three fresh processes, empty-scene control, 60 warm-up frames, 300 timed
frames, debug view off:

| | before `_face()` | after `_face()` |
|---|---|---|
| Run 1 | 0.0083 ms | 0.0074 ms |
| Run 2 | 0.0084 ms | 0.0075 ms |
| Run 3 | 0.0087 ms | 0.0070 ms |
| **Budget** | **0.1000 ms** | **0.1000 ms** |

**0.0070 – 0.0087 ms across the six**, about twelve times under at the worst
reading, at 8 agents on an RTX 5080 Laptop / Windows 11. 400 decision ticks
per run, which is 8 × 300 ÷ 6 exactly — all eight agents on the 1-in-6
clock, none drifting.

**The "after" column is the faster one, and that is not a result.**
`_face()` added two property writes per physics frame per guard, so the
change can only have cost time. The measurement says it came out quicker,
which means the run-to-run spread is wider than the effect — so the honest
figure is the whole range rather than the newer half of it, and this table
prints both columns rather than replacing the first with the second.

**The figure is an over-estimate of the tree.** It is wall time around
`process_frame` with and without the guards, so it includes their movement
and their area updates. A profiler would separate them; a headless run
cannot.

### Limits, stated

- **The guard can see through walls**, because the room has no interior
  geometry to see through. Revision 9.0.1 made sight a facing cone for that
  reason and the tutorial's closing challenge is to add occlusion — in the
  teaching arena, which *does* have a pillar waiting.
- **One guard in the room.** The design allows eight and the cost script
  runs eight; the shipped scene has one, because a room this size with
  eight guards is a different game.
- **No blackboard, no `RUNNING` memory across ticks.** An action that wants
  to remember something stores it on the agent, which works and does not
  scale to two agents sharing a plan.
- **The strike can be interrupted by nothing.** There is no stagger, no
  hit-reaction and no flee branch. The flee branch is the second challenge.
- **`bt_trace` allocates.** A `PackedStringArray` cleared and refilled every
  decision, 10 times a second per agent. At 8 agents that is invisible
  against the measurement above; at 800 it would not be, and the fix is to
  build it only when the debug view is on.
- **The player's sword only hits east**, so half of R5 is unreachable by a
  player facing the other way. `player.tscn` puts `Hitbox` at (10, -4) as a
  direct child of `Player`, `player.tres` keys only `Hitbox:monitoring`, and
  the mirror `player_anim.gd` applies is `Rig.scale.x`, which the hitbox is
  not inside. Measured, not read; `FRICTIONAL.md` has the probe's two lines.
  **It is not fixed here**: the file is Assignment 7's, tagged and
  submitted, and moving a gameplay hitbox from a presentation node needs a
  named exception in a brief that is already committed. The guard's own
  strike had the same defect and that one *is* fixed, because it is this
  assignment's code and the debug view was drawing the box on the mirrored
  side while the Area2D stayed east.

---

## 3. Predicted challenges — **not verified against a learner**

> **No tryout was run.** Assignment 9: *"Without a tryout, effectiveness
> claims are labelled as predicted."* Every row below is therefore a
> prediction made before anything was built, with **nothing on the other
> side of it**. None of them is evidence that the tutorial teaches.

`CHANGE-BRIEF.md` §7 predicted four, before anything was built. They are
reproduced here unchanged, and the third column stays empty on purpose.

| # | Predicted | What a learner showed |
|---|---|---|
| **C1** | `RUNNING` is skipped — SUCCESS returned from a move that has not finished, and the symptom looks like a movement bug | **nothing — no tryout was run** |
| **C2** | The tree is read as a state machine — a flag added to "stay" in a branch, which then outranks the tree | **nothing — no tryout was run** |
| **C3** | A condition is given a side effect, because it already computed the direction | **nothing — no tryout was run** |
| **C4** | E3's reorder is not believed until it is run | **nothing — no tryout was run** |

### The tryout

**No tryout was run, and this report claims none.** Assignment 9 allows
this and says what follows from it: *"Without a tryout, effectiveness claims
are labelled as predicted."* Every claim in this document about what a
learner will do, find hard, or understand is **predicted** and is marked so
where it appears.

**What that costs, stated plainly.** Nothing in this package is evidence
that it teaches. The three checks establish that a learner's code can be
made to pass them; the measurements establish what the tree costs; neither
establishes that an explanation landed. That gap is not closed anywhere else
in this report, and a reader should not read the care taken over the
exercises as a substitute for it.

If a tryout is run later, this is the form it is recorded in — every bracket
is a thing only the tryout can fill:

> On [date], [learner alias], who had [relevant experience], worked through
> [exercise or tutorial version]. They paused at [specific step] and said,
> "[verbatim quote, if recorded]." The check displayed [actual output]. I
> changed [file and section] from [previous wording or instruction] to
> [revised wording or instruction] because [what the observation showed]. On
> a second attempt, [observed result, or "This change has not been retested
> yet."].

Assignment 9: *"Do not invent a learner."* The template is here rather than
a paragraph, because a paragraph is exactly what could have been written
today without anyone having sat down with the starter.

### The fresh-clone walkthrough

**Status: not done.** It is a HUMAN row in `TEST-REPORT.md` §6 and no
headless run substitutes for it. The form it will be recorded in:

> Cloned tag `a9` into [empty folder]. Imported both teaching projects with
> [command]. Followed `TUTORIAL.md` from the top. It broke at [step] because
> [missing command / wrong path from a clone / something only this machine
> has]. I changed [file and section]. Remaining breaks: [list, or none].

### What I learned that I had not predicted

**The four defects in `FRICTIONAL.md` were all mine, not a learner's**, and
three of the six entries in `DEBUGGING.md` are about *checks* being wrong
rather than code. I had predicted learner mistakes and written no
predictions about my own.

The one I would add to §7 if I were writing it again: **a check can fail for
the right reason and say the wrong thing.** `test_e2_condition.gd` failed
correctly on the starter and told the learner to go and fix a file that was
not the problem. Nothing in the assignment's list of likely agent mistakes
covers that, and it is the mistake most likely to cost a learner an hour.

---

## 4. What the checks establish, and what they do not

A passing exercise check establishes exactly one thing: **this learner's
code makes this assertion pass.** It does not establish that they
understood, and a learner can pass all three by pattern-matching the failure
messages — which are deliberately written to be followable, so that is not
a hypothetical.

What would carry the rest: the tryout, the fresh-clone walkthrough, and the
HUMAN rows in `TEST-REPORT.md` §6. None of them can be earned by a check,
which is why Assignment 9 gives them points no check can earn — **and none
of them was done.** The honest summary of this package is that its
implementation is measured and its teaching is not.
