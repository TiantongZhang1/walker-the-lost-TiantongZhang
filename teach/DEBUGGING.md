# DEBUGGING.md — failures that actually happened

Every entry below is a real failure from building this, on 2026-11-28, with
the output that revealed it. Nothing here is invented and nothing is a
hypothetical: Assignment 9 asks for a debugging guide built from real
failures, and a guide of plausible-sounding mistakes would be a worse
document that looked the same.

Each entry is **symptom → what showed it → fix**.

---

## 1. Every condition answers FAILURE and the guard only patrols

**Symptom.** In the editor the guard behaves perfectly. Headless, eleven of
twenty-nine checks fail, and not one failure message mentions the same
thing: sight never succeeds, the trap branch never fires, damage never
lands.

**What showed it.** The pattern, not any single line. Every failing check
was one that needed the guard to have found *something else* in the scene.

**The cause.** The guard looked for the player and the hazards under
`get_tree().current_scene`. **That is `null` for a scene a test
instantiated itself**, and every check in this repository builds its world
with:

```gdscript
var arena := load(ARENA).instantiate()
root.add_child(arena)
```

`current_scene` is the scene the *engine* loaded at startup. A headless
`--script` run has not loaded one.

**The fix.** Walk up from the node itself:

```gdscript
func _scene_root() -> Node:
	var node: Node = self
	while node.get_parent() != null and node.get_parent() != get_tree().root:
		node = node.get_parent()
	return node
```

**The lesson.** "It works in the editor" and "it works headless" are two
different claims, and a headless check is the only one of the two that a
reviewer can rerun.

---

## 2. A check passes on the starter

**Symptom.** `test_e3_priority.gd` reported `3 checks, 0 failures` against
`teach/starter/`, where nothing had been implemented.

**What showed it.** Running it against both projects, which the build does
every time:

```
solution   test_e3_priority       3 checks, 0 failures
starter    test_e3_priority       3 checks, 0 failures
```

**The cause.** The check asserted the *consequence* — "the guard is unhurt"
— and on the starter the guard was unhurt by accident. With the composites
stubbed to return `SUCCESS`, every branch runs every tick, so `KeepClear`
ran too and stepped the guard off the plate.

**The fix.** Assert the thing only the ordering can change: on every
decision where the guard's own `HazardAhead` answered `SUCCESS`, the trace
must not contain `MoveToTarget`. A Selector that stopped cannot have
reached it.

**The lesson.** A check that passes on the starter has tested nothing, and
a learner who runs it learns nothing from the PASS. **Run every check
against both projects, every time.**

---

## 3. A check fails on the starter with a message about the wrong file

**Symptom.** `test_e2_condition.gd` on a pristine starter:

```
FAIL  a target 73 px in front is not seen
FAIL  a target 71 px behind is not seen
```

Both messages talk about `_target_in_sight`, which is exercise 2. But the
condition was stubbed to return `false`, so it was not seeing anything.

**The cause.** The check counted "`MoveToTarget` is in the trace" as
*seeing*. On a pristine starter the stubbed Selector runs every child, so
`MoveToTarget` is in the trace whatever the condition answered.

**The fix.** Judge the condition by the condition's own published answer,
`bt_status[&"TargetInSight"]`, and nothing else.

**The lesson.** A failure message is the only part of a check most people
read. One that sends you to the wrong file costs more than no message.

---

## 4. The trace says the guard did something it did not do

**Symptom.** A check counted `Patrol` running while a hazard was live, on a
tree that was provably stopping at `survive`.

**The cause.** `bt_trace` is the **last decision's** trace and it sits there
for the five physics frames until the next decision. A check reading it
every physics frame counts one decision six times — including decisions
taken *before* the thing it is measuring began.

**The fix.** Sample per decision, not per frame:

```gdscript
if guard.decisions == seen_decision:
	continue
seen_decision = guard.decisions
```

**The lesson.** A decision clock slower than the physics clock means every
published value has an age. Ask how old it is before you count it.

---

## 5. A counter inside a lambda stays at zero

**Symptom.** `the hazard fired while the guard was near it (0 times)` — in
a run where it had fired three times.

**The cause.** GDScript lambdas capture locals **by value**:

```gdscript
var fired_near := 0
hazard.fired.connect(func() -> void:
	fired_near += 1)          # increments a copy
```

**The fix.** Capture something mutable:

```gdscript
var fired_near: Array[int] = [0]
hazard.fired.connect(func() -> void:
	fired_near[0] += 1)
```

**The lesson.** This one fails *quietly and in the safe direction*: the
counter reads zero, which looks like "it did not happen" rather than like a
bug.

---

## 6. The guard holds position, on the spikes

**Symptom.** `teach/solution`'s exercise-3 check, on the finished solution,
with the branch order correct: `and the guard is unhurt: 1 of 3 health`.

**What showed it.** That check, and nothing else. Watching the arena, the
guard stops when the plate lights up and it looks exactly right.

**The cause.** The hazard cycles: 0.40 s warning, 0.18 s firing, 0.60 s
cooldown. **During the cooldown nothing is live**, so the guard advances —
0.60 s at 56 px/s is 33 px, which is enough to put it on the plate before
the hazard re-arms. Then the hazard warns, the `survive` branch wins
correctly, and the guard holds **where the spikes are**.

**The fix.** `HoldPosition` became `KeepClear`: if standing inside the
hazard's lethal width, step away; otherwise stand still.

**The lesson.** The branch was in the right place and the action in it was
wrong, and those are different bugs that look identical from outside. It
also means the name was lying: `HoldPosition` described the implementation,
not the intent.

---

## 7. A hard-to-see one: the probe was standing in a trap

**Symptom.** In the game's own suite, `R2 does NOT see the player at 73 px`
passed — while `PlayerInSight` had never been evaluated once.

**The cause.** The probe placed the player at a spot that happened to be
inside a trap's detection area. The player armed the trap, the `survive`
branch outranked `fight`, and the tree never reached the sight condition.
The check asserted "the guard did not chase" and the guard had not chased,
for a reason that had nothing to do with sight.

**The fix.** A named constant with the arithmetic beside it:

```gdscript
## The traps sit at x 208, 320 and 432 and each DetectArea is 66 px wide,
## so they own 175-241, 287-353 and 399-465.
const CLEAR_X := 560.0
```

**The lesson.** A green check is evidence that an assertion held, not that
the thing you meant was measured. Ask what else could make it pass.

---

## 8. The debug view and the thing it draws disagree

**Symptom.** The overlay says the guard is striking and the strike box is
drawn on the side it faces — and the target standing exactly there takes no
damage. Every assertion about the strike window passes.

**What showed it.** Nothing in the suite. It was found by *reading* the
overlay in order to film it, and then a second instance of the same thing
was found by *looking at a rendered 4K frame* after the first had been
fixed and two new assertions were green.

**The cause, twice.**

```gdscript
# the Area2D, in the scene, never moved:
[node name="Attack" type="Area2D" parent="."]
position = Vector2(10, -2)          # east. always.

# the overlay, mirroring something nothing else mirrored:
var at: Vector2 = attack.position * Vector2(signf(float(facing)), 1.0)

# and the sight cone, mirroring its FILL and not its OUTLINE:
points.append(Vector2(cos(a) * r * facing, sin(a) * r))   # mirrored
draw_arc(Vector2.ZERO, r, -PI / 2.0, PI / 2.0, 24, ...)   # not
```

**Why no check could see it.** Every strike assertion in the suite pinned
`guard.facing = 1` before it looked — one section did it three times inside
its own loop — so twenty-nine checks agreed about a window no west-facing
guard had ever opened. And the two drawing bugs were invisible to any test
because **both geometry decisions lived inside `_draw`**, where nothing can
reach them.

**The fix, and it is not the arithmetic.** The arithmetic is two lines. The
fix is that both decisions came *out* of `_draw` and became functions, so
that a check can ask them:

```gdscript
static func cone_arc_angles(facing: int) -> Vector2:
	if facing < 0:
		return Vector2(PI / 2.0, 3.0 * PI / 2.0)
	return Vector2(-PI / 2.0, PI / 2.0)

func strike_rect() -> Rect2:
	...
	return Rect2(attack.position - size * 0.5, size)
```

and then:

```
PASS  the sight arc's outline points the way a guard facing -1 does   [midpoint x -1.00]
PASS  and the box it drew contains the Area2D it claims to show       [0 of 21 wrong]
```

**One more thing happened while fixing it**, and it is the part worth
remembering. Making the Area2D mirror itself meant the overlay was now
mirroring an *already mirrored* offset — two mirrors are an identity — so
for one commit the box went back onto the wrong side, reintroduced by its
own repair, with the new assertions passing throughout because they ask the
Area2D and say nothing about the drawing.

**The lesson.** A debug view is a claim about the program, and an unasserted
claim is a decoration. If your overlay computes a position, a side or an
angle, put that computation in a function with a name and point a check at
it — otherwise the one thing in your project whose whole job is to be
looked at is the one thing nothing checks.

---

## When your own check fails and you do not know why

1. **Read the whole log, not the summary.** The wrapper prints every
   assertion; the count at the end tells you how many, not which.
2. **Print the trace.** `guard.bt_trace` is the visit order of the last
   decision. If a node you expected is missing, a composite above it
   stopped; if one you did not expect is there, a composite did not.
3. **Run it against the solution.** If it fails there too, the check is
   wrong, not your code. Three of the eight entries above are that case.
4. **Check the age of what you are reading.** Entry 4.
5. **Turn the debug view on and look.** `F10` in the game. A counter
   reaching the right number while nothing visible happens is not evidence
   — that one cost this repository an assignment to learn. And then ask
   whether the overlay itself is checked: entry 8.
