# FRICTIONAL — honest log of the design thinking

**walker-the-lost-TiantongZhang · Tiantong Zhang · started 2026-10-17**

A dated log of the design as it happens: what I was trying to make the player
see or hear, what I asked the model for, what came back, and what I decided.
Written the same day, not reconstructed at the end.

> **"I" is me. "Claude" is Claude. "the model" is whichever generative model
> produced the asset.** These three are scored apart, so they are never
> blended. Claude writes code, prompts and plans and organises these notes; it
> does not generate images or audio, and it does not write my judgement for me.

## Tracing any entry in this log

**Every entry is dated and names the files it is about.** The commits for a
given entry are one command away, which is why the entries carry prose rather
than a `commit:` field that could go stale:

```bash
git log --since="2026-12-14 00:00" --until="2026-12-14 23:59" --format='%h %s'
```

Where an entry turns on one specific commit, the SHA is in the entry itself -
`52912ff`, `8c48c9c`, `a4b450d`, `366e0df`, `454533d` and the rest.

**Two honest caveats about dates.** Git stores commit dates in UTC here, so an
entry written late in the evening can sit one day off its commits; widen the
window by a day. And **not every entry has a commit at all** - 2026-10-28 and
2026-11-18 are both days where the work was reading, measuring and deciding,
and the thing that came out of them was the entry. A day with no commit is not
a day with no work, and padding the history to make it look otherwise would be
the opposite of what this file is for.

**This section exists because of an audit.** On 2026-12-21 the course's
Frictional tool was run against this repository and reported *Traceable
process 18/24* - six entries where its heuristic found no pointer. Five of the
six name their files in prose and one is the capacities entry, which cites
five commits. Rather than bolt a label onto each, the convention is stated
once, here, where a reader meets it first. The audit also reported *23 of 24
entries without template labels*; its own note says such entries can still
meet the rubric and that a reader has to judge them. **The prose is the
value in this file and it was not converted into a form.**

**This log continues from `walker-ninja-TiantongZhang/FRICTIONAL.md`**, which
covers Assignments 1–3 and stops at the `a3` tag. Nothing in that repository
has been edited since; the first entry below explains why the game changed and
why the old repository was left alone.

---

## 2026-10-17 — the one permitted change of game, used

**The rule, in the assignment's own words:**

> "The cumulative game. From Assignment 2 on, you build one game: the one you
> chose in Assignment 2, in a repository whose name begins `walker-`.
> Assignments 3–10 each add one layer to that same repository and are submitted
> as a git tag on it (`a3` here), so the final project is the sum of the
> semester rather than a restart. **You may change games once, before
> Assignment 4, with a short written justification in FRICTIONAL.md; the tags
> then continue on the new repository, and your submission note says so.**"

**What I am changing from and to.** From the cyber-ninja slice in
`walker-ninja-TiantongZhang` — a 2D side-scroller with a double jump, an air
dash and a sword, against spike traps, slimes and flying horses — to **The
Lost**, a 2D side-view dungeon crawler. Four themed floors, one boss each, and
the thing that makes it worth building: **you do not kill the bosses, you cure
them.** Each boss is an adventurer who went into the dungeon before you and was
corrupted by its miasma. Beating one purifies it; the monster collapses back
into a person, who walks out and takes a place in the hub. The design document
is `design/GDD.md`.

### Why, and I want to be exact about this rather than flattering

The honest reason is **not** that the ninja slice was failing. It passes 113
automated checks, it has tested movement, a level, enemies and a death/retry
loop, and Assignment 3's three assets sit in it correctly. It works.

The reason is that it has **nothing to say**. It is a competent collection of
verbs — jump, dash, hit — attached to no idea. Every assignment from here to
A10 adds a layer to one game, and seven more layers on top of "competent
collection of verbs" produces a bigger competent collection of verbs. When
Assignment 7 asks for something about the *experience*, I would have had
nothing to point at.

The Lost has one idea, and it is small enough to build and strong enough to
carry seven more assignments: **progress is the number of people standing in
the room you come home to.** Every other decision in the GDD is downstream of
that one — the ghosted placeholder figures visible from the first minute, the
hub music gaining a voice per rescue, the boss music cutting dead the instant
the boss is purified rather than playing a victory fanfare over a person waking
up. That is a design I can keep answering questions about for seven more
assignments.

### What it costs, said plainly

- **A working codebase.** The ninja slice's player controller, level and enemy
  code do not come across. I start A4 with an empty Godot project.
- **Assignment 3's three assets.** The spike trap, torch and slime were built
  in Blender for the ninja repository and stay tagged there under `a3`. They
  are dungeon props and would suit this game, but moving them would alter the
  `a3` submission's evidence, and that is not a trade I will make.
- **Time, during the semester's busiest stretch.** This is the real cost and I
  am choosing to pay it now precisely because the deadline for choosing is
  *before Assignment 4*. Making the same decision in November would not be
  allowed.

### What it does not cost

The build machinery carries over in full: the Brutalist film chain, the
headless check harness, the documentation skeleton. See `TOOLCHAIN.md`, which
classifies every copied file as generic, needing reshaping, or kept only as a
reference. That is most of what the last three assignments actually built, and
none of it was game-specific.

### Three decisions about the move itself

**1. The old repository is not touched.** Not one file. The temptation was to
add a pointer line to `walker-ninja-TiantongZhang/FRICTIONAL.md` saying where
the project went. I did not, because this exact move — adding a file to that
repository after a tag — is what silently broke Assignment 2's evidence ledger
when Assignment 3 added eight files under `godot/`. The ledger hashes an
inventory; anything new fails coverage. The pointer is not worth the risk, and
the Canvas submission note is where a reader is actually told.

**2. The tags continue here, they are not re-created.** The rule says "the tags
then continue on the new repository". So this repository's first tag will be
`a4`. There will be no `a2` or `a3` here, and `git tag` showing a sequence that
starts at `a4` is correct, not a mistake.

**3. The GDD stays where it was written, for now.** `the-lost-gdd\` outside
both repositories is where the design document and its two figures live,
because it was written as its own 5-point Canvas assignment before this
decision was made. It belongs in `design/` here and will move when A4 starts —
moving it now, before anything in this repository builds, would just be
shuffling files.

### What is not yet done

- No game code. The Godot project is an empty 640 × 360 shell with the layer
  names set up and no main scene. That is accurate: nothing is built.
- `CONCEPT.md`, `SOURCES.md`, `ASSET-LOG.md` and `PROMPTS.md` are skeletons
  with headings and no content. They are tracked from the start so that the
  commit history shows when each claim was first made, which is the same reason
  the ninja repository committed `CONCEPT.md` v1 before generating anything.
- The collision layer names in `project.godot` (layers 5 and 7, `Interactable`
  and `EnemyAttack`) are **Claude's**, derived from the GDD's chests, NPCs and
  the hitbox/hurtbox split. I have not tested that this is the right split and
  it may change once there is a player to test with.
- The submission note for Assignment 4 must answer "Changed games since
  Assignment 2" with **yes**, and point at this entry.

---

## 2026-10-23 — Assignment 5 begins, and the repository was empty

**The problem, found before any work:** Assignment 5 says to add shaders to
"the game you have been building since Assignment 2", and to do its parts 3 and
4 "in the 3D scene you added in Assignment 3 or 4". This repository had neither.
It was six days old and held documentation, a toolchain and an empty Godot
shell. The game change on 2026-10-17 was correct for the rule, and it left
Assignment 5 with nothing to attach to.

**Checked rather than assumed:** Assignment 4 is the Game Design Document, and
it describes The Lost. So the sequence is coherent — change the game, design it
in A4, build its first layer in A5 — and the "before Assignment 4" rule is
satisfied. The A5 submission note answers **yes** and points at the entry above.

**A mistake of mine, corrected.** The 2026-10-17 entry says Assignment 3's three
Blender assets could not come across because moving them "would alter the a3
submission's evidence". That is wrong: *copying* is not *moving*.
`walker-ninja-TiantongZhang` is untouched and the `a3` tag still hashes exactly
what it hashed. The three `.glb`, their `.import` files, `asset_showcase.tscn`
and `check_assets_3d.gd` were copied in today and credited in `SOURCES.md` §2.
I had been cautious in the wrong direction, and it had made me tell Tiantong the
work was about twice as large as it is.

### What was decided, and by whom

Claude proposed the spike trap's warning as the shader's subject over the
player's dodge-roll i-frames, on the grounds that a trap is multi-instance and
the roll is not — which makes the assignment's own named failure case ("one
enemy's flash appearing on every enemy") a rule that can actually fail. The
room holds **three** traps so that it can. Tiantong chose the trap.

Four decisions are Tiantong's, recorded as revision 5.0.1 of `CHANGE-BRIEF.md`:
Forward+, 0.45 s provisionally, **retrigger restarts** (rejecting Claude's
"ignore"), and `Engine.time_scale` unused.

The retrigger decision inverted one of the brief's own predicted failure cases.
F3 had said restarting was the bug; it now says *failing* to restart is. The
consequence was written down rather than discovered later: a player who steps
off and back on repeatedly restarts the warning and is never hit. That is a real
exploit of "every trigger gets its own warning", and it is accepted knowingly.

`Engine.time_scale` was answered "先不用". That is read as *the game does not use
time_scale*, not as *the warning must ignore it*. The reading is flagged in the
brief, and the test sets `time_scale = 0.5` anyway so the behaviour is recorded
instead of assumed. If the reading is wrong it is a two-line change.

### Three things the work turned up

**The sprite was drawn to the brief, not the brief to the sprite.**
`CHANGE-BRIEF.md` §6 named the trap's colours and two prediction pixels before
any art existed. `tools/make_sprites.py` then drew the trap to those values and
**asserts both pixels**, so a later edit that moves them fails the script rather
than silently invalidating the predictions.

**`ProjectSettings.save()` deleted the renderer line I had just written.**
Setting Forward+ by hand and then running a script that called
`ProjectSettings.save()` removed `renderer/rendering_method` entirely — Godot
omits any setting equal to its default, and Forward+ *is* the default. The
project still runs Forward+ and `config/features` still names it, but
`project.godot` no longer *said* it, and Assignment 5 asks which renderer
project.godot names. The lines were restored with a comment saying the editor
may drop them again. Worth knowing before the editor does it silently.

**The `CLAUDE.md` draft cited four wrong line numbers.** Assignment 5 warns that
this happened in Chapter 6's run, and it happened here too — `player.gd:14`
pointed at a blank line, `run-test.sh:22` at `set -o pipefail` instead of the
`GODOT=` override, `test_trap_warning.gd:28` at an array declaration instead of
`process_priority`, and one reference was written as a bare filename that
resolves to nothing. They were caught by a script that opens every `path:line`
in the file and prints what is actually on that line — not by reading, which is
what let them through in the first place. All ten references now resolve.

**One thing this draft cannot do for Tiantong.** The assignment's shape assumes
a cold agent drafts `CLAUDE.md` by reading an unfamiliar repository, and that
the human catches what it got wrong. This draft came from the session that
*built* the repository, so it is more accurate and the review step is
correspondingly weaker as a check. That is said at the bottom of `CLAUDE.md`
itself, and every line number still needs checking by hand.

### What the tests establish, and what they do not

`test_trap_warning.gd` drives the state with synthesized key events through the
real game loop — the player walks into the trap — and never calls the trap's
update directly. That matters because the assignment records an agent that,
after a 30 fps failure, rewrote its test to call the update function, at which
point the frame rate stopped mattering and the summary still claimed to have
tested 30 and 144.

Measured warning window, 16 checks passing at each rate:

| fps | window | one frame |
|---|---|---|
| 30 | 0.467 s | 0.0333 s |
| 60 | 0.467 s | 0.0167 s |
| 144 | 0.451 s | 0.0069 s |

All within one frame of the specified 0.450 s, which is R2.

None of this says anything about colour. There is no shader yet, and a headless
run draws nothing.

### Still unresolved

- **Forward+ has never run on real hardware here.** Set today; every run since
  has been headless, which uses a dummy renderer and proves nothing. The first
  windowed editor run confirms it or reverts it.
- Whether 0.45 s is enough warning to react to. Nobody has played the slice.
- Whether `source_color` changes the value the shader receives. Predicted both
  ways in the brief; one capture settles it.
- The player has move and jump only. The GDD's combo, magic and dodge roll are
  deliberately absent — Assignment 5 grades shaders, and the brief's boundaries
  say movement and input do not change, so building them now would only give
  that boundary more to not touch. This is a limitation, not an oversight.

---

## 2026-10-24 — Forward+ confirmed, and the check that nearly wasn't one

The open item from yesterday is closed. Forward+ initialises on this machine:
Vulkan 1.4.357, NVIDIA GeForce RTX 5080 Laptop GPU, window 1280 × 720, exit 0.
`CHANGE-BRIEF.md` §6 and §7 keep the Forward+/Mobile assumption their
predictions are written under, and no Compatibility caveat is needed.

**The part worth recording is how nearly this check proved nothing.** My first
instinct was to have Tiantong read the editor's Output panel and tell me what
it said. Two things were wrong with that:

1. They pressed F5 and looked at the **game** window, which has no panels. The
   Output panel is in the editor window. A check that depends on someone
   finding the right pane is a check that can quietly not happen.
2. More seriously — the headless runs had **already been reporting
   `forward_plus` and `vulkan`**. If I had asked for those two lines and got
   them back, I would have "confirmed" Forward+ from a dummy renderer that had
   initialised no device at all.

What distinguishes the two is the **adapter name**: headless leaves it empty
and the window 0 × 0. So `godot/game/main.gd` prints the adapter and the window
size as well as the method, and the real run is the one that names the GPU.
Running it windowed with `--quit-after` made the whole thing a single command
whose output is the evidence, instead of a question about what someone saw.

This is the same shape as the `CLAUDE.md` line numbers yesterday: the thing
that caught it was making the check mechanical, not looking harder.

**Still open after this:** whether 0.45 s is enough warning to react to. That
one genuinely cannot be mechanised — it needs Tiantong to play the slice.

---

## 2026-10-24 (later) — a green suite for a trap that could not hit anyone

Tiantong looked at the trap and said the spikes should come out as the player
approaches, not after they have walked past. That turned out not to be a
preference. **The trap could not hit a walking player at any speed**: the
trigger was 16 px, the player crossed it in 0.27 s, and the warning was
0.45 s. The spikes always arrived after the player had gone.

**Nineteen checks had been passing over this.** Worse, the suite had *printed*
the evidence and I had read past it. R3's scenario logs

```
PASS      player walked out of the trigger mid-window   [warn_amount was 0.630]
```

The player was gone at 63 % of the warning. I had written that line as a
precondition for testing the retrigger rule and never asked why it was
possible.

Every check in the suite measured the **timing of the warning**. Not one asked
whether the trap **worked**. That is the kind of hole a passing test suite
hides best, because the greenness is real — the rules it checks are all
correctly implemented. The specification simply did not contain the rule that
mattered, so nothing was there to fail.

### The fix, and the number that was not chosen

One area could not just be widened: the player would have taken damage from
three tiles away. So detection and damage are now separate — `DetectArea`
48 × 24 px notices the player, `HurtArea` 16 × 20 px is the only thing that
hurts.

The 48 px is derived from the warning length rather than picked:

```
detect half-width = SPEED × WARN_SECONDS − player half-width
                  = 96 × 0.30 − 5 = 23.8 px
```

Predicted offset when the spikes arrive: −0.2 px. Measured: +3.2 px. Both
inside the ±13 px hurt box.

Tiantong chose 0.30 s over 0.45 s. **I had given them the wrong numbers to
choose from** — I wrote `half-width = d + 5` instead of `d − 5` and quoted
48/96/125 px for the three options when the right answers were 48/76/105. The
direction of the choice was unaffected, but the table was wrong and I corrected
it before implementing rather than quietly building to the right number.

### What is now checked that was not

Scenario **F6** drives the player in with real input, does not react, and
asserts the player is short of the trap when it warns, over it when the spikes
arrive, and one life down afterwards. −25.6 px, +3.2 px, health 5 → 4,
identical at 30, 60 and 144 fps. 19 checks, 0 failures at each rate.

### And a check that could not fail

Fixing the scenes moved two lines that `CLAUDE.md` cites. Yesterday's reference
checker said both were fine, because all it verified was that the line number
*existed* — and it did, pointing at the wrong node. A reference check that
cannot fail when the target moves is not a check.

`tools/check_claude_refs.py` now pairs every reference with a substring the
target line must contain, and fails on drift, on a reference missing from its
table, and on the file going over 120 lines. It caught both drifted references
immediately. Same lesson as the renderer check this morning: the fix is to make
the check mechanical, not to look harder.

---

## 2026-10-24 (later still) — 0.40 s, and a test that did not know what speed it was running at

Tiantong moved the warning from 0.30 s to 0.40 s. `DetectArea` follows by the
derivation set up in the last entry — 66 px — and that is now **asserted** by
the suite rather than maintained by hand: one check that the shape equals
`SPEED × WARN_SECONDS − 5`, another that the three detection zones do not
overlap. The second one earned itself immediately: at the old 80 px spacing the
wider zones left 4 px of clearance, so the traps moved to 112 px apart.

### The frame rate the test believed in was wrong

Making that change turned up something worse than the trap bug.

The test read `Engine.max_fps` to work out its frame period. **`--fixed-fps`
does not set `Engine.max_fps`.** It was zero on every run, so the test fell
back to 60 and judged all three rates against a 60 fps tolerance:

| Run at | Tolerance used | Should have been | |
|---|---|---|---|
| 30 | 0.0167 | 0.0333 | 2× too strict |
| 60 | 0.0167 | 0.0167 | right by accident |
| 144 | 0.0167 | 0.0069 | 2.4× too loose |

Everything had passed, so nothing drew attention to it. It surfaced only
because 0.40 s at 30 fps finally overshot the bogus tolerance and failed — a
**correct** result failing a **wrong** check. If the duration had stayed at
0.30 I would still not know.

The measured durations in the last two entries were real. The verdict "within
one frame of specification" was not reliably earned at 30 or 144.

### Then the fix was wrong too

First attempt: read `--fixed-fps` from `OS.get_cmdline_args()`. It is not there
— the engine consumes it. Second attempt: measure the delta from the engine
over two frames. That reported **120 fps** on a `--fixed-fps 144` run.

Not a cap. 1/144 s is 6944.44 µs and Godot works in whole microseconds, so at
144 the frames are **not uniform**: 0.006944 (144 fps) 35 times in 40,
0.006667 (150 fps) four times, 0.008 once. 30, 60 and 240 divide evenly into a
second and are perfectly uniform. My two-frame sample had landed on an outlier.

So: `run-test.sh` exports `TEST_FPS`, the test takes the **modal** delta over
40 frames, and the two are cross-checked within 1 %. A tolerance derived from
the wrong number is worse than no tolerance at all, so the test now fails if
they disagree.

With the real frame periods, R2's tolerance went back to **one frame period**,
which is what this brief said all along — the 1.5× was slack I had added to
make a wrong number work.

### What I keep relearning

Three times in two days: the renderer check that would have passed on a dummy
device, the reference checker that only verified a line number existed, and now
a frame-rate tolerance computed from a constant nobody set. Each one looked
green. Each was caught by making the check compute something it could be wrong
about, not by reading more carefully.

---

## 2026-10-24 — I wrote the shader, and the tooling fought me before the language did

Four lines. The language was the easy part; getting the file to exist was not.

My first draft had six errors and Claude listed all six: `shader_typt` for
`shader_type`; `shader_test_1` where the **mode** goes, because I had read that
keyword as a name field when it only takes one of five fixed values; a stray
backtick I had copied along with the Markdown; `==` for `=`; and `warm_` for
`warn_` in both uniform names while `fragment()` still said `warn_`.

That last one is **F5 from my own §9**, and I wrote it by accident on the first
try. This time the compiler would have caught it, because `fragment()`
referenced an undeclared name. The dangerous direction is the other one — had
the *driver* been the file with the typo, nothing would have reported anything.

Then two dead ends in the editor, both from advice that was wrong about this
version of Godot:

- FileSystem → right-click → **新建** has only 文件夹 / 场景 / 脚本 / 资源 /
  文本文件. There is no Shader entry.
- 文本文件 refuses `.gdshader`: its filter is `*.txt, *.md, *.cfg, *.ini,
  *.log`, so the dialog answered "扩展名无效".

I made the file outside Godot in the end. Worth writing down because the
correct in-editor route is not where you would look for it: it is on the
**node**, not in the file browser — Sprite2D → Inspector → Material → New
ShaderMaterial → its Shader property → New Shader, and the "Built-in" box must
stay unchecked or the shader goes inside the `.tscn` and
`git diff --stat godot/shaders/` can never see it again.

Committed on its own as `f28d2de`, before the driver existed.

### Opening the editor cost two things

`project.godot` lost `renderer/rendering_method` — `ProjectSettings.save()`
drops every line equal to the engine default, and Forward+ **is** the default.
The comment above those lines had predicted exactly this. Restored.

And the editor rewrote `spike_trap.tscn` with `uid=` and `unique_id=`
attributes, moving three nodes down the file. `CLAUDE.md` cited their old line
numbers. `tools/check_claude_refs.py` caught all three by content — then caught
them again when adding the driver node shifted them a second time. Five and six
on its tally. I have still never caught one by reading.

### The two mutations, and which one frightened me

| | semicolon deleted | uniform renamed |
|---|---|---|
| `SHADER ERROR` | 2 lines | **none** |
| `test_trap_warning.gd` | 22/0, exit **1** | 22/0, exit **0** |
| `test_trap_shader_driver.gd` | 4 failures, exit 1 | 2 failures, exit 1 |

The first one is the textbook case and the suite handled it. But look at the
second row: **the state suite passed all 22 of its own checks against a shader
that did not parse.** It only failed because `run-test.sh` greps for
`SHADER ERROR`, which Godot prints while exiting 0. I had copied that grep out
of the assignment without really believing it was load-bearing.

Mutation 2 is worse and quieter. The shader compiles, nothing is printed, the
state suite exits 0, and the trap simply never turns red. What still passed:

```
PASS  the uniform never differed from the state in any frame  [worst gap 0.000000000]
```

Perfect agreement, on a trap that cannot light up. `get_shader_parameter`
returns what the *material* stored; it never asks the shader whether anything
reads it. A set-then-get test would have called this healthy — which is the
failure the assignment lists under "What the agent is likely to get wrong",
reproduced here on purpose.

### A decision about scope, mine

I asked whether this repository should be carrying across the art and audio
from `walker-ninja` — eight character poses, four sound effects, a music loop —
instead of the code-drawn blocks it uses now. It should: the assignment says
"you build one game" and that Assignments 3–10 each add a layer, so whatever is
missing now stays missing through A10.

**But not during Assignment 5.** The brief's own boundaries put the player,
the HUD and the audio outside this change, and "boundaries kept" is a scored
line. Porting them now would buy a prettier film at the cost of the thing the
film is about. So: finish A5, tag it, submit it, and port the art and audio
immediately afterwards as the first work of Assignment 6.

One thing does **not** come across even then. The trap's sprite stays
code-drawn, because §6 fixed its two pixels before anything was drawn and the
predictions describe the sprite rather than the reverse. Swapping it would
void the measurement this assignment is built on.

---

## 2026-10-24 — the capture rig, and a bug that looked like a working shader

**Claude's work, verified before handing it over.** On its first real windowed
run the rig reported this, four times identically:

```
  0.0 | A |  23,  20,  27        2.0 | B |  23,  20,  27
```

`23, 20, 27` is `Color(0.09, 0.08, 0.105)` — `default_clear_color` from
`project.godot`. It was sampling empty background, so every value came back
the same, and the first reading of that table was "the shader does nothing".

The cause: `get_viewport().get_texture()` returns the **window**, 1280 × 720,
not the 640 × 360 logical surface. `canvas_items` stretch scales on the way
out, so logical pixel `(208, 204)` is image pixel `(416, 408)`. The rig now
derives the factor from the image rather than assuming it, and prints both
coordinates so the mapping is visible in the report.

Worth recording because of how it failed. A wrong sample point does not throw,
does not warn, and does not look empty — it returns a plausible colour, four
consistent rows, and a confident conclusion about someone's shader. The only
reason it was caught is that the rig printed predictions beside measurements
instead of just saving PNGs. Had it saved four files and left the comparison
to a human eye, "the trap looks the same in all four" is exactly what a broken
sample point and a broken shader have in common.

Second, smaller: `simplify_path()` strips a trailing slash, so the first run
wrote `captures/a5warn_0_0.png` in the parent directory rather than
`captures/a5/warn_0_0.png`.

After the fix, from a real run on the RTX 5080 with Forward+: **all eight
predicted values exact, worst channel difference 0.** The author's own run is
what gets recorded in `TEST-REPORT.md`; this one existed to find the bug.

---

## 2026-10-26 — the film, and a builder that kept throwing away finished work

**Claude's work.** The film is built by two scripts that regenerate
`beat_sheet.json` and `gamedev-evidence.json` from the repository, so a code
panel can never quote source that has moved. That part worked on the first
try, and the official checker passed: 44 source files, 7 components, 5 exact
excerpts, 5 code-then-result pairs.

The same regeneration then cost about forty minutes of compute, twice, for
the same reason.

**First the narration.** Kokoro writes `actual_duration_s` and `audio_file`
back into the beat sheet. Rebuilding the sheet to widen a camera window by
half a second dropped all fourteen, so the fix was a full re-synthesis. The
builder now carries those fields for any beat whose spoken words are
byte-identical: 15 of 15 on the next run.

**Then the render stamps**, which is the same bug I had just fixed, one field
along. `remotion_scenes.py` stamps `shot.remotion.rendered` into each beat.
The next rebuild dropped those too, and the compiler then refused the reel
because it could not find the media it had just produced. Carrying them needs
one more condition than the audio did — the stamp is only still true if the
pattern, the props **and** the measured duration are unchanged, because any
of those three moving means the mp4 on disk is stale. Carrying it
unconditionally would have been worse than dropping it: the reel would have
claimed a render that no longer matched its own beat.

**What I keep relearning, now in a fourth place.** A tool that regenerates a
file has to decide what to do with everything downstream of it, and "start
clean" is only correct for inputs. The renderer check, the reference checker,
the frame-rate tolerance, the capture sample point — and now this — all
failed the same way: something looked finished and was not, and nothing threw.

**One thing I did not have to debug**, and it is worth saying why. The reel
refused to compile for a missing `mp3/beat-B14.mp3` on a card that is
required to be silent. Walker-ninja's beat sheet had the answer in its own
`role_note`: *"`audio_policy: silence` is what keeps the card mute; without
it the compiler refuses the reel for a missing mp3/beat-B14.mp3, which is how
this was found."* Someone wrote down a dead end at the moment they escaped
it, and it cost me one grep instead of an afternoon. That is the whole
argument for this file.

**Two mistakes the film work found in the film itself**, both in the
measuring rather than the measured, and both recorded in `TEST-REPORT.md`: a
result beat with twenty seconds of narration over one second of footage, and
a set of component props that the scene listing advertises but the component
does not have.

---

## 2026-10-26, later — four times I wrote props without reading the component

**Claude's.** The skill's instruction about reusing a scene component is one
sentence: *"Reuse `GodotDevWorkbench` when its props fit; extend the shared
component only for a real missing teaching need. **Read its source/props
first.**"* I did that for the component I used ten times. For the four I used
once each, I wrote the prop names I expected and rendered.

| What I passed | What the component took | What the audience would have seen |
|---|---|---|
| `lines` on an asset beat | there is no `lines`; `asset` lays out `{code}{image}` | an empty left half and a squeezed table |
| `title`, `correction`, `lines` | `text`, `triggerWords`, `replacementWords` | **the component's demo text — "The quick brown wolf jumps over the lazy bear"** |
| `title`, `columns` | `artifactTitle`, `artifactHeading`, `artifactLines` | the demo verdict about chat, Cowork and Code |
| `label: "RECONSTRUCTION"` | the notice belongs in `runningText` | **no reconstruction label at all**, on the one beat the assignment requires it on |
| `triggerWords` alone | it pairs positionally with `replacementWords` | "a spike trap that **wolf** red before it fires" |

A Zod schema with defaults does not fail on an unknown prop. It drops it and
renders the default, and the default is a plausible-looking card. Nothing
warned. The evidence checker passed throughout - it verifies hashes, line
numbers and adjacency, not what a frame says. Gate V flagged these beats, but
for *underfill*: the demo text is short, so the card measured empty. The
number was right and the diagnosis it suggested was wrong.

**Every one of those was found by extracting a frame and looking at it.** Not
by a checker, and not by reading the beat sheet back - the beat sheet said
exactly what I had written, which was the problem.

The fifth prop discovery was the fix rather than a fault: `contextTitle` and
`contextItems` exist on the hesitant writer and are its own way to carry a
heading and a row of cards. Four lines of serif on an empty page measures 4 %
to 18 % of the safe area; with the context props it measures clean. I would
have found that in the first minute by reading the schema.

**Other things Gate V and the compiler caught that I had not:**

- the result beats showed a card nested inside a card, because the framing
  script read its own output. Gate V **passed** that - a nested card still
  fills the frame and still has contrast. Only looking caught it.
- the clip cutter refused a window 0.07 s longer than its beat rather than
  silently dropping recorded footage.
- the compiler refused the reel for a missing `mp3/beat-B14.mp3` on a card
  that must be silent; walker-ninja's own beat sheet had the answer written
  in its `role_note` by whoever hit it first.

**And one finding that is about the game, not the film.** Gate V called the
gameplay beats 47 % filled and 0.11 contrast. Cropping tighter moved neither
number, and the reason is in the palette: the floor is `#16242B` against a
`#17141B` sky, a largest-channel difference of 16, and the checker counts a
pixel as content at 28. **The floor is not content as far as the checker is
concerned.** The low contrast is not a defect to fix - `CHANGE-BRIEF.md` §6
puts the armed trap at 1.12:1 deliberately, so that a trap is not visible
from across the room. Brightening the capture would have misreported what the
engine drew. The beats are framed on the brand ground instead, with the
take's own numbers beside them, and not one pixel of the capture is altered.


---

## 2026-10-28 — the day a green check was wrong four times

Deadline is tomorrow. The plan was to fill four gaps the spec audit had found
— the controlled-value captures, Godot's own generated shader beside mine, an
answer to "what is the Godot shading language" with a line reference, and the
sweep showing all four uniforms rather than two — and then recompile. The
filling took an hour. Everything below is what turned up on the way, and
every single one of it passed `./art godot-gamedev --check`.

### 1. The master that already existed was rendered from a failing beat sheet

The previous session had put the measured tables into the `code` prop of a
`GodotDevWorkbench` beat so the frame would not measure empty.
`verify_gamedev.py:68` forbids exactly that: a workbench beat with a non-empty
`code` must carry a source-excerpt record **and** be the code half of a
code-then-result pair, and a table of measurements is neither. Diffing HEAD
against the working tree showed HEAD passing with `code: ""` and the tree
failing with `Displayed code lacks an excerpt record`.

And `code: ""` renders **half a blank frame** — an empty dark panel with a
stray gutter "1" in it. Gate V was happy with the version that failed the
checker and the checker was happy with the version that looked broken.

The way out was to stop using the workbench for result beats. The five
evidence cards are now full-frame 3840 × 2160 composites — an engine capture
above the recorded report that goes with it, every figure read out of the
report at build time. That also removed a label that had been quietly wrong:
the workbench chrome reads "Godot editor reconstruction", and these are frames
a real GPU drew. `SHOTLIST.md` had said so all along.

### 2. A script in this repository rewrites a *different* repository

`BUILD-PROMPT.md` step 6 said to run `scripts/finalise_beat_timing.py`. I ran
it. It begins:

```python
ROOT = r"D:\Graduate\2026Fall\7270\walker-ninja-TiantongZhang"
os.chdir(ROOT)
```

and it rewrote **walker-ninja's** beat sheet — the repository that holds the
submitted `a2-submitted` and `a3` tags and is under a standing instruction not
to be touched. `git checkout --` undid it. Then, while testing a guard meant
to stop it happening again, the guard failed to insert and I ran both that
script and `fit_beat_panels.py` a second time, with the same result and the
same undo. `git status --porcelain` is empty over there and `a3` still points
at `830dd0b`.

`TOOLCHAIN.md` had both marked **Reshape**, which I had read as "reusable" and
which actually means "not yet reshaped". Both now `raise SystemExit` before
the `chdir`, BUILD-PROMPT.md no longer names either, and TOOLCHAIN.md says
what happened. Neither was needed in the first place: Kokoro writes
`actual_duration_s` back itself.

**The rule this earns:** read the first twenty-five lines of a carried-over
script before running it, and when you install a guard, watch it fire before
you trust it.

### 3. Half of a code panel was off the bottom of the screen

B11A asks you to compare two lines of Godot's generated shader. I wrote the
excerpt as lines 3–20 at font 20 — below the component's own `min(23)`, which
Remotion accepted without complaint — and extracted a frame. The panel had
clipped at line 17. The second half of the comparison was not on screen, two
of three notes were cut off mid-sentence, and the cue pointing at line 19 was
highlighting a line nobody could see.

Narrowed to 3–15 at font 23. Extracted another frame: still clipping, because
the panel counts **visual rows** and this file's long uniform declarations
wrap to two rows each, so thirteen source lines came out as sixteen.

Narrowed to 3–12. Third frame: clean, and a better beat than either earlier
one — line 12's `texture_metallic : hint_default_white` is the *same hint
family* as the `hint_default_black` on line 4 of my own shader, so the pair is
now an exact parallel instead of a loose one.

`scripts/fit_beat_panels.py` — the script from §2 — already recorded "the code
panel holds about 14 lines at the schema's minimum 23 px font, and the notes
column holds 2 cards". The knowledge was sitting in this repository, in a file
I had not read, and I rediscovered it three renders later.

### 4. Every graphic beat in the film froze after fifteen seconds

This is the one that mattered most, and it had been true of every version of
this film.

Each Remotion composition computes `durationInFrames = ceil(durationSeconds *
30)`. Nothing in this repository was setting `durationSeconds`, so every beat
rendered at its composition's **default** — 15 s for `GodotDevWorkbench`, 34
for `ClaudeVerdictArtifact` — and `remotion_scenes.py` then freeze-held the
last frame for the rest of the narration. B02 is 36.60 s of audio over a 15 s
composition. B11A was 56.56 s over 15. B12 was 69.81 s over 34.

So a frame pulled from B02 at t = 30 s shows the beat frozen on the *line 3*
highlight, and its third cue — line 6, `COLOR.rgb = mix(...)`, the one line
that changes a colour and the entire point of the beat — never fires at all.

Worse, `build_lost_beat_sheet.py` listed `durationSeconds` under
`RENDERER_INJECTED`, on the belief that the renderer wrote it. It does not; it
reads it. That exclusion also meant a change to it would not have invalidated
a render stamp, so the fix would have been skipped silently.

While fixing it I found the smaller version of the same bug. Cue times were
written by hand against *estimates* and never reconciled with the measured
narration: **B04's third cue sat at 28.0 s in a 27.19 s beat and B08's at 22.0
s in a 21.33 s beat.** Both highlights were unreachable even before the freeze.
`bind_timing_to_audio` now sets `durationSeconds` from the measured narration
and places every cue at the fraction of it the beat's own `show` entry claims,
and it refuses to write a cue at or past the end of its beat.

Eleven beats re-rendered. This is the first cut of this film in which the
second half of a code beat is on screen.

### 5. The film contradicted itself about a number

B09 says the dry slime held across "twelve sweep captures". B11B said
"sixteen frames … sixteen times". Twelve is right — 4 uniforms × 3 values, and
twelve `sweep-*.png`. Sixteen was a count of every PNG in the folder,
including the baseline, the two material-edit frames and the composed grid.
Corrected, re-synthesised, and written down in `FACTCHECK.md` rather than
quietly changed.

### 6. Two honesty repairs that nothing would have flagged

`SOURCES.md` said "no generative model has produced any asset in this
repository" two rows above a row reading "Narration: local Kokoro, voice
`am_onyx`". Kokoro is a generative model. The claim that holds without
qualification is the narrower one — no generative model produced any asset in
**the game** — and that is now what the documents say, with the narration
recorded as what it is. `ATTRIBUTION.md` was written to keep the game and the
film apart, because the answer genuinely differs between them.

And `FACTCHECK.md`'s list of claims that are reasoning rather than
measurement went from four to six, because B03A and B11A each added one. The
easy move was to leave the list at four so B12's on-screen panel stayed
accurate. The list is the authority; the panel was corrected to match it.

### What I take from the day

The evidence checker, Gate V and the automated suites were green through all
six of these. They verify hashes, line numbers, adjacency, fill and contrast.
**None of them measures whether a frame says the right thing, and none of
them measures motion at all** — a beat frozen for 70 % of its length passes
every check in the chain, because a frozen frame is still a full, contrasty,
correctly-hashed frame.

Every one of the six was found the same way: pull a frame out and look at it.
That was already the lesson of 2026-10-26, written at the bottom of the
previous entry. I had read it and still spent the morning trusting a green
check. The practice that actually works is cheap — `ffmpeg -ss <t> -i
media/<bid>.mp4 -frames:v 1` — and the only thing that makes it work is doing
it at a time *inside* the part you have not looked at yet.


## 2026-11-08 — Assignment 6: I was sent to look for something that was not there

**Written on 2026-11-08, retrospectively, from the session record of
2026-11-06 and 11-07.** It is labelled that way rather than presented as a
note taken at the time. The quoted lines are what I actually said in the
session, in Chinese, with an English gloss in brackets; they are also in
`TUNING.md`, which is where the tuning loop keeps them.

### What I tried, and what happened

Claude finished Step 2 and told me to go and look at the grit burst in the
running game. I ran it, watched a trap fire, and this is what I said:

> 扎出来的的时候我没看到碎石
> [when it stabs out I don't see any grit]

**My feeling at that point was confusion** — 很疑惑. I had just been told the
effect was built, I was looking at the exact moment it was supposed to
appear, and there was nothing there.

### What I did in response

I did not try to debug it and I did not accept the explanation I had been
given. **My method was to hand it back and make Claude re-check it.**

The re-check is what found the answer: at commit `fb04465` — *Step 2: Effect A
built in a scene file, read back by 80 checks, strip r0 taken* — the effect
existed in `godot/effects/hit_burst.tscn` and in a preview scene, and
**nothing connected it to `main.tscn` at all**. The spawner that listens for
the trap's `fired` signal, `godot/effects/hit_burst_spawner.gd`, does not
appear in this repository until the next commit, `b2d1aed` — *Step 3: Effect A
wired to `fired`*. `git log --diff-filter=A -- godot/effects/hit_burst_spawner.gd`
returns that one commit.

So the burst could not have been in the game when I was told to look for it.
Eighty configuration checks were green at `fb04465` and every one of them was
true: they read the settings back out of a scene file that nothing loaded.

With the spawner in place I looked again:

> 效果没问题
> [the effect is fine]

### What I learned

**AI makes mistakes too, and it has to go through human review.** That is
what I took from it, in my own words, and it is the whole of what I took
from it.

> **The paragraph below was written by Claude on 2026-11-08 and is labelled
> as Claude's.** It is an observation about the shape of the mistake, not
> about what I thought or felt at the time; the assignment allows an agent to
> organise these notes and forbids it to manufacture experience or
> understanding, so it is marked rather than folded into my voice. Delete it
> if it is not useful.
>
> The mistake was not a wrong *fact*. Everything in the Step 2 report was
> true — the effect was built, the scene was correct, the 80 checks passed.
> What was wrong was an instruction about **where to look**, and no test in
> this repository could have caught it, because the suite was reading the
> scene file and the author was watching the screen. That is the same split
> `CHANGE-BRIEF.md` §4 draws between the headless rows and the HUMAN rows,
> arriving a day early and from the wrong direction.

### Human and AI contributions, for this entry

I want to be exact rather than generous to myself. **On this item the only
thing I did was order the re-check.** I did not find the cause, I did not
write the spawner, and I did not write the state test that now asserts a
burst appears on every `fired` and never on scene load. Claude did all of
that. What I contributed was refusing to accept a result I could not see,
and sending it back.

That is a small action and it is the one that mattered, so it is recorded as
what it is. The full file-by-file split for Assignment 6 is in `SOURCES.md`
§7a; `CLAUDE.md`'s Ownership section records the one dated exception to the
rule that no agent touches a `.gdshader`.

### Traceability

| What | Where |
|---|---|
| Both quoted lines, in context | `TUNING.md`, 2026-11-06 — Effect A, r0 |
| The effect built but not wired | commit `fb04465` |
| The spawner's first appearance | commit `b2d1aed`, `git log --diff-filter=A -- godot/effects/hit_burst_spawner.gd` |
| The 80 checks that were green and irrelevant | `godot/tests/test_hit_burst_config.gd` |
| The rule that now covers this | `CHANGE-BRIEF.md` §1.4, A1: a burst appears on every `fired` **and not on scene load** |

### Still open, as of writing

Three things, none of them resolved by this entry and none of them hidden:
no GPU time has been read, so every budget in `CHANGE-BRIEF.md` §5 is still a
prediction; Effect B and Effect C have each had an author verdict but no
tuning revision; and both of them drift dust below the floor line, 14–22 %
and 11–29 %, which is in `TUNING.md` and which I could not see in play.

**Update, later on 2026-11-08, after this entry was written.** The first of
those three is closed: the GPU time has been measured, and every budget is
met — the whole frame at the design ceiling is 0.022 ms against a combined
0.60 ms. It is not a clean win, and the way it is not is in
`CHANGE-BRIEF.md` revision 6.0.6: the same run measures "all three" as
cheaper than Effect B alone, which cannot be true, so the per-effect figures
are below the instrument's floor and only the ceiling can be claimed. The
other two are still open and are still mine to close.

---

## 2026-11-15 — Assignment 7 begins, and the collision it is about was already in the repository

I did not have to invent the conflict this assignment teaches. It was sitting
in `player.tscn`: `pose_driver.gd` writes `Sprite2D.texture` and `flip_h`
every `_process`, and the clip I was about to add keys the same node. Two
writers, and whichever runs last in the frame wins — which depends on node
order, which is not a design.

So `CHANGE-BRIEF.md` §1 is a table of what exists, measured from the files
rather than remembered, and §5 is the resolution: `pose_driver.gd` is
**deleted**, not disabled. I want to be exact about why. Disabling it would
have left a second writer in the scene that happens to be asleep, and the
next person to wake it would get a bug with no error message. Deleting it
makes the `AnimationPlayer` the only thing that can write those properties,
which is a fact about the scene rather than a promise about behaviour.

The part I got wrong on day one was which clip should be which route. I
wrote the run as a sprite-sheet cycle and the swing as a rig, because that
is the obvious split and the assignment even says it is the natural one.
Three days later I swapped them, for a reason that had nothing to do with
animation and everything to do with art, below.

---

## 2026-11-18 — I rejected a sheet Claude had already built, and it was the right call for a reason I did not state well at the time

§3 said the sheet would be written by code. It was. I looked at it and said:

> 这个人物模型也太简陋了，不能做到保持之间咱们用gpt做好的人物形象码

What I meant, and did not say clearly, is that this game already has a face.
The hooded figure with the cyan visor and the purple scarf came out of
`walker-ninja` and it is the only thing in this repository a stranger would
recognise. Replacing it with a silhouette to make one assignment's sheet
easier would have been spending the game's identity to save a day of work.

The honest part of this entry is that **the first version is still in
history at `d303899`.** I did not want it quietly removed, because "I
rejected it" is a claim and a commit is evidence, and a reviewer should be
able to see the thing I rejected and disagree with me.

**What it cost, said plainly.** A frame cycle needs several drawings of a
run and this project has one. So the two clips swapped routes — the run
became the cutout rig, because a rig needs no new drawing at all, and the
swing became the frame clip, because `p6-windup` and `p7-live` already
exist. That is a worse fit for the assignment's suggested split and a better
fit for the art I have. Revision 7.0.1 records it as a trade, not as a free
win.

And a consequence I did not see coming: cutting a rig out of one drawn pose
turns out not to work very well. That is 2026-11-19, below.

---

## 2026-11-18 (later) — three times I said "that's wrong" and three times nothing was asking

This is the entry I would keep if I could only keep one.

I played the game and said, on three separate occasions:

> 跑步还行，但挥刀的时候根本看不见刀
> 刀不太对，他不是挥出去的，而是在身子上面转圈
> 刀没挥出去，以刀把为中心在旋转，而且旋转的中心点在人物背部

Every one of those was right. Every one of them was **fully visible to a
headless run before I ever launched the game** — in the key table, in the
sprite sheet, in the generator's own printed output. And not one test was
asking.

- There was no sword in the art. Two cells I had been told carried a weapon
  are `walker-ninja`'s **unarmed** martial poses. A pixel count settled it
  afterwards: 113 and 98 light-grey pixels against idle's 78 is a difference
  of *stance*, not of weapon.
- The restored blade's arc reversed direction twice about a pivot two pixels
  above the waist: 330° in 0.6 s, tip never below y = −3. "Spinning above
  the body" is not an impression, it is the range of the function.
- The pivot sat at x = +3, which a column profile of the sheet says is the
  torso's **back edge**, to the pixel.

**The lesson is not "write more tests".** All three facts were derivable
from files that were already committed. The lesson is that a read-back only
ever sees the questions somebody thought to ask it, and in this project the
questions keep arriving from a person holding a keyboard. All three are
asserted now, and **every one of those assertions was written after I said
what I saw**, which is the wrong order if you believe tests prevent defects
and the right order if you believe they preserve what somebody noticed.

**The uncomfortable corollary**, and I want it in writing: pasting the old
angles back into the new test fails it in nine places. The defect was in
reach of a headless run the whole time. I do not get to feel good about the
nine green checks that were there instead.

---

## 2026-11-19 — I asked for something the assignment argues against, and the brief says so before it says yes

I asked to be able to move while swinging. Claude pushed back before
building it, which is what I want it to do: Assignment 7 asks for a
**committing action**, and `CHANGE-BRIEF.md` §0 grounded that in this game's
own GDD — *"holding attack is a real risk"*. The movement lock **was** the
risk.

I asked for it anyway. That is mine to decide and I am not going to pretend
otherwise in a document whose whole purpose is not pretending.

What I do think is right is the shape of the compromise, and it was not
mine. A movement lock is one way to make a commitment read; it is not what
makes a clip a committing action. The swing still cannot be cancelled,
cannot be restarted, always plays all 18 frames, forbids jump — and
**forbids turning.** `Rig.scale.x` mirrors the whole sword arm, so a turn
mid-arc would teleport the blade across the body in a single frame.
Direction is what the arc depends on, so direction is what the swing commits
you to. That is a smaller commitment than before and it is a real one, and
it is in the brief with the argument against it printed above it.

The cost is named too: a moving swing **slides**, because the clip hides the
cut-out legs while the step dust keeps spawning every 24 px. That is the
exact complaint the leg rig was built to answer, arriving from the other
direction. Fixing it needs two clips at once, which needs an
`AnimationTree`, which §7 declined for reasons that still hold. Not done,
and written down rather than left to be found.

---

## 2026-11-19 (later) — the legs, and a measurement that was backwards *inside a renderer*

> 跑步的时候腿部姿势有点奇怪，不是两个腿交替着跑而是两个腿在各自晃悠

Three defects under one sentence, and the first one is the worst thing in
this assignment.

**Revision 7.0.1 §4 contains this sentence, which I was pleased with at the
time:** *"The paper version of this had the sign backwards, and a rendered
measurement caught it."* The rendered measurement had it backwards too. PIL's
`Image.rotate()` turns the opposite way from Godot's `rotation_degrees`, and
rendering the same leg at the same angles both ways produces tables that are
exact mirror images. So the "safe band" the generator printed was in the
wrong sign, the cycle's keys drove the planted foot **3.3 px through the
floor**, and `test_player_clips.gd` asserted every key was inside the band
and passed.

**Moving a calculation off paper and into a renderer does not make it right.
It makes it harder to check.** I had treated "measured by rendering" as a
category that does not need checking, which is exactly the habit this course
keeps catching me in, one level up each time.

The other two: `leg_back.png` is a 14 × 4 horizontal stub whose foot is five
pixels short of the floor and sweeps 1.6 px — it can never plant, so it can
never take a step. And the pivot was *assumed* to be texture (20, 20) when
the leg's cut surface is at (27, 20), seven pixels to the side, so the leg
swung like a pendulum on a bar.

**And then the first fix was wrong in the same family.** It swung −52 .. 0,
which in Godot's sign is straight-down to 52° *forward* — both feet kicking
out in front, never behind. Every assertion passed, because every assertion
was about **shape** — range, antiphase, separation, seam — and the shape was
right while the **direction** was wrong. The recapture caught it, by being
looked at. Twice in one assignment the defect has been a sign, and twice the
thing that found it was a picture.

**What I am keeping from this.** The limitation that remains is measured and
stated rather than apologised for: across 88° of rotation the foot moves
about 10 px against a 24 px step, so **this cycle alternates and does not
stride**, and no key value changes that. Making it stride means drawing a
longer leg, which is a change to my character's art, which is the thing I
rejected a sheet over four days ago. So it is a HUMAN row in §9 and it stays
my decision rather than becoming a quiet fix.

---

## 2026-11-19 (later still) — the brief predicted the clocks wrong, and the tag is why that is fine

`CHANGE-BRIEF.md` §8 predicted the idle-mode clip would run **up to one
physics step late**. `measure_clocks.gd` says it runs one step **early**, and
the cause is not read latency: an idle-mode mixer takes an extra advance
during the idle step of the frame the clip starts, which the physics-mode
mixer does not get until the next frame.

I am recording this as a correction rather than patching the prediction, and
the reason is the tag. §8's prediction is **[proposal]** — "derived by Claude
and not yet confirmed". It was not confirmed. The convention did its job
three weeks after I adopted it: the number was never treated as a fact, the
measurement was built to test it rather than to agree with it, and the
disagreement is in the file instead of being rewritten to match.

§8's actual *claim* survives, and the measurement is what establishes it:
the window opens on the frame whose playhead reads 0.2000, in both modes.
Writer and reader share a tick. The disagreement between the clip's write
and gameplay's read is **zero seconds**, which is the thing shipping on the
physics tick was for.

And the file says what it cannot see. `--fixed-fps` locks the render tick to
the physics tick, so every run is identical and the jitter §8 also predicted
is **not** established. **Running a deterministic measurement three times is
one measurement printed three times**, and I would rather that sentence be in
the output than have a reader count three identical numbers as replication.

---

## 2026-11-21 — making the film is what audited the film

The film for this assignment was supposed to be the last step. It turned out
to be an instrument, and it found three things.

**One.** A script that has encoded every take of every film in this repository
since Assignment 1 carried a hard-coded list of take letters. This
assignment's takes are `c`, `s` and `m`. It encoded `c`, complained about
seven letters nobody had asked for, and **silently did not encode the other
two.** That is the same fault as the very first entry in this repository's
list of sentences that outlived their facts — a hard-coded count in
`test_input_map.gd` — in a different file, four weeks later. I do not think
the lesson is "stop hard-coding lists". I think it is that a list typed once
and consulted forever is a *claim about the world*, and claims need something
that re-derives them.

**Two.** Two of the three takes were `.gitignore`d, and the third was not —
by luck, because Assignment 6's take `c` shares the letter. Everything looked
right: the files were there, `git status` was clean, the ledger hashed them.
A fresh clone of the tag would have been able to verify nothing. That exact
failure already happened once, on 2026-10-28, with `take-w.mp4`, and the
`.gitignore` carries a paragraph about it. **The paragraph did not stop it
happening again**, because the paragraph was about a file and the problem is
about a pattern. What stopped it was running `git check-ignore -v` over every
file the ledger would hash, before the first commit.

**Three, and this is the one I want to keep.** The narration said the sword's
strike was *five times the speed of the wind-up*. It is 2.25 times. The
number came out of `CHANGE-BRIEF.md` revision 7.0.2 §4, which has been
carrying it since 2026-11-18, where it was computed against only the wind-up's
first segment and rounded up.

**Nothing would have caught it.** The ledger checks that the code on a panel
matches the file; it does not check arithmetic in a sentence. The test suite
has no opinion about the narration. The only thing that found it was writing
the row in `FACTCHECK.md` that says *what establishes this claim* — because
to write that row you have to go and compute the number, and computing it is
when you find out.

That is the whole case for a FACTCHECK file, and I had been treating it as
paperwork. It is not paperwork. **It is the only instrument in this
repository that is pointed at the sentences rather than at the code**, and it
is the eleventh time a sentence here has outlived the fact it stated.

The film's thesis is that a read-back only sees the questions it was written
to ask. Building the film produced three more questions nobody had been
asking, which I suppose is the thesis being true about itself.

---

## 2026-11-22 — a day spent on the wrong assignment

I asked Claude to check the deliverable against the specification before I
submitted, which is a rule I made after Assignment 3. It did. It found the
specification in `NikbearbrownGit/`, a clone of the course repository sitting
beside my project, read `08-animation-and-state.md`, and told me this was
Assignment 8 and the tag should be `a8`.

It was not. My assignment is **Assignment 7 — Doing Animation with Claude and
Godot**, tag `a7`, film `godot-gamedev`. The clone is a different version of
the course.

**What I want recorded is that the evidence was all there and pointed the
other way.** The file Claude found disagreed with my repository on three
things at once — the number, the tag, and the required film workflow — and
my previous assignment disagreed with it in the same direction. Three
disagreements, all consistent with *this is not his assignment*. Claude read
them as *he has been mis-numbering since Assignment 6*, wrote that into a
commit message, and spent a day acting on it.

A single mismatch is a typo. Three mismatches that all lean the same way are
a signal that the premise is wrong, and the moment to stop is before the
first commit, not after the eleventh.

**What it cost, and what it did not.** A day. A `godot-walkthrough` film I did
not need, built from scratch, now deleted. A decorative pickup and its
read-back, added to satisfy an item that does not exist in my assignment,
now reverted. Twelve commits of churn. What it did not cost is the work
itself: the brief, the two clips, the state machine, the pins, the edge
tests, the four mutations, the frame strips, my ten verdicts and the
`godot-gamedev` film were all correct the whole time and are what I am
submitting.

**And the check that caught it was me reading the thing.** Not a test, not a
checker, not the agent re-reading its own work. I looked at what it had
written, thought *this is assignment seven*, and said so. That is the same
shape as every other finding in this assignment: nine of the ten tuning
revisions started with me playing the game and saying something was wrong.
The apparatus is good at holding a decision once it is made. It is not what
makes the decision.


---

# Assignment 8 — Final Project Pitch Film, 2026-11-23

**The log for this assignment is `pitch/FRICTIONAL.md`**, because the
assignment asks for one inside that folder and a second copy here is how a
sentence outlives its facts. What is recorded there, in one line each:

| | |
|---|---|
| **One day, not five** | the assignment says five days from release; Canvas said tomorrow. Nothing was played, because nothing new was built — and that is why this assignment has no HUMAN rows |
| **I asked for the due date rather than inferring it** | the standing rule after Assignment 7's wrong-specification day. The text said five days and the answer was one |
| **The fact-check changed three numbers** | "four assignments" → three; "eleven things at a tag" → ten, and the eleventh is in no repository at all; "sixty checks written around cannot turn" → the suite *has that rule written through it*. **All three are a true number attached to the wrong quantity** — revision 7.0.3 §2's failure, for the fourth time, in the film about honesty |
| **The toolkit's own component failed the toolkit's own gate** | `GodotDesignBoard` draws its footer outside the title-safe inset: 14 BLOCKER `edge-bleed` defects, one per board frame. There is a per-beat `qc.full_bleed: true` that would have silenced it; **it was not used**, because the component is not full-bleed by design and writing that down would have been writing down something false. The component was fixed instead |
| **ffmpeg's `drawtext` crashed instead of failing** | no fontconfig in this build; an access violation, not an error. A label that vanishes silently is worse than no label, so the hold label is a drawn PNG. Its first version then encoded forever, because only one of two overlays carried `shortest=1` |
| **No `show-tell` skill in this checkout** | the assignment names it as the right format. This clone of `brutalist.art` has 22 skills and that is not one of them; `godot-gdd` with the `walker` modifier was used instead, and it is the closer shape anyway |
| **The outro handle is a toolkit lock** | `OUTRO-LOCK.md` hardcodes `@NikBearBrown` on the final card. The **narration** complies with the assignment in full — first person, as me, no "Liam, in for Bear", the instructor's name and persona in no spoken line — and the card is named rather than left to be found |
| **A contradiction that had been sitting in two committed files since October** | `GDD.md:369` says GL Compatibility, `godot/project.godot:15` says Forward Plus, and every number in `TEST-REPORT.md` was measured on Forward+. **No check in this project could ever have caught it**: `tools/check_claude_refs.py` checks `CLAUDE.md` against the repository, and the GDD is in no repository at all. Writing the risk section found it |

**The shape is the same one this repository keeps finding.** The checker
passed on all three wrong numbers, because it compares hashes and coverage
and does not know what a sentence means. The gate caught a real defect that
no human had noticed, and offered a switch that would have made it go away
without fixing anything. And the thing nothing could have caught — two
documents disagreeing about the renderer — was found by a person writing a
paragraph about risk.


---

# Assignment 9 — Teach One Game-AI Technique, 2026-11-28

A behaviour tree written from scratch, driving the room's first enemy.
`teach/DEBUGGING.md` is the learner-facing version of several of these; this
is the log.

## The brief changed twice before a line of code was written, and both times for a measurement

**9.0.1 — sight.** R2 promised a headless test of "no wall between guard and
player". Then the room was inspected: `main.tscn` has a floor entirely below
the walkway, a wall at x −8 and a wall at x 648, and **no interior geometry
at all**. A raycast between guard and player in that room can never be
blocked, so the clause would have been code returning one answer forever
under a test that passed for an unrelated reason. Sight became a facing
cone.

**9.0.2 — R6.** R6 said the guard "writes no player state". That forbids
`player.take_damage()`, which makes a guard a patrol animation. Named as the
one exception, the way A7 named the swing clip writing `Hitbox.monitoring`.
The test is better for it: with the strike disabled, assert **nothing**
moved; with it enabled, assert health is the **only** thing that moved. A
"writes nothing at all" test would have had to be deleted the moment the
guard became dangerous.

**Neither is a correction.** Both are dated revisions on a committed brief,
written before the thing they govern existed, which is the only reason they
are not corrections.

## Four defects, all found by a check, none by reading

I wrote all four. A check also written by Claude found all four. That is the
argument for writing the checks, not for trusting the agent.

1. **`get_tree().current_scene` is null for a scene a test instantiates.**
   The guard looked for the player and the traps there. In the editor it was
   perfect. Headless, eleven of twenty-nine checks failed and **not one
   message said why** — the tree was running with every condition answering
   FAILURE. This is the single most useful thing I learned today and it is
   entry 1 of `teach/DEBUGGING.md`.
2. **`Patrol` walked in the direction it faced, not toward the post.**
   Identical inside the patrol range and wrong everywhere else.
3. **`HoldPosition` held the guard on the spikes.** The trap cycles; during
   its 0.60 s cooldown nothing is live, so the guard advances 33 px onto the
   plate and then correctly holds there when it re-arms. **The branch was in
   the right place and the action inside it was wrong**, and from outside
   those look the same. Found by `teach/solution` failing its own exercise 3
   with the ordering already correct.
4. **Three probes were standing inside a trap's detect area.** The traps own
   x 175–241, 287–353 and 399–465, and the *player* arms them. So a probe
   armed a trap, `survive` outranked `fight`, and "the guard does not see
   the player" passed while `PlayerInSight` was never visited once.

## Two checks that were wrong about their own subject

5. **A check that passed on the starter.** `test_e3_priority.gd` asserted
   the consequence — "the agent is unhurt" — and on the starter the agent
   was unhurt by accident, because the stubbed Selector runs every child so
   `KeepClear` ran too. A check that passes on the starter has tested
   nothing and a learner learns nothing from the PASS. It asserts the thing
   only the ordering can change now.
6. **A failure message that pointed at the wrong file.**
   `test_e2_condition.gd` counted "`MoveToTarget` is in the trace" as
   seeing. On a pristine starter that is true whatever the condition
   answers. A learner who had not done E1 would have been sent to the sight
   code to fix a composite.

## Two line references went stale inside the commits that broke them

The wrapper gaining `GODOT_PROJECT` pushed `GODOT:=` from line 51 to 69.
Instancing the Guard pushed `stride_px` from 78 to 82. Adding the input
action pushed `default_texture_filter` from 65 to 69.
`tools/check_claude_refs.py` reported all three as DRIFT on the next run.
**Nothing a human reads would have shown any of them** — the edits were
correct and the pointers to them rotted in the same commit.

## A thing that now fails, and should

`./art godot-gamedev --check` on Assignment 7's reel reports
`Inventory coverage mismatch`, because that ledger inventories `godot/` and
this assignment added eleven files to it. Rather than assume that is fine, I
cloned tag `a7` into an empty directory, imported it and ran the checker
there: **PASS, 6 code_result_pairs, exit 0.** The ledger describes `a7` and
a reviewer verifying that film clones `a7`.

## CLAUDE.md hit its line limit and I did not raise it

The file is capped at under 120 lines by `tools/check_claude_refs.py`, a
limit set in Assignment 5 when this repository held one assignment. Adding
A9's context took it to 132.

The tempting move was to raise the cap. Assignment 9 says **"do not delete a
failing assertion or weaken an expected result to obtain a green report"**,
and a line-count check is an expected result. So A7's clip section was
compressed to the standing facts, with the cells, cycle spec and phase table
left in the `a7` tag's brief, and the file came back to 119.

**That compression found a twelfth stale sentence.** CLAUDE.md's Unconfirmed
list said *"`CHANGE-BRIEF.md` §6's phase numbers are [proposal] until the
author plays it."* `CHANGE-BRIEF.md` is Assignment 9's now and its §6 is the
exercise plan. The sentence had been pointing at a section that no longer
meant what it said.

## What the shell kept doing to me

Three separate edits failed because a quoted heredoc in this tool collapses
`\\` to `\`, which Python then reads as a line continuation inside a
triple-quoted string. The fix was `chr(92)`. It cost twenty minutes and it is
here because the symptom — a replacement that silently matches nothing —
looks exactly like a typo in the pattern.

## What is still open

- Every HUMAN row in `TEST-REPORT.md` §6. The debug view, whether the guard
  reads as a guard, whether the kite is a *moment*, the fresh-clone
  walkthrough, and the tryout.
- The author's rewrite of `CHANGE-BRIEF.md` §3 and §6 and of
  `teach/TUTORIAL.md`'s nine `[WRITE THIS]` blocks. Until those land, the
  tutorial is a scaffold and the film cannot honestly claim a tutorial
  exists.

## A third check that was not testing its own subject

`test_e1_composites.gd` looked for a node called `HoldPosition` in the
trace. **That node was renamed `KeepClear` days earlier**, in the fix for
the agent that held position *on* the spikes. The string never matched, so
`saw_hold` was always false, so the assertion

```
a Sequence stops at its failed condition: HoldPosition never ran
```

**passed on the starter and on the solution alike, having measured
nothing.** E1 reported 3 failures on the starter where it should have
reported 4.

It was found by the author writing their own failure message for it. They
wrote *"HazardAhead returned FAILURE, but the sequence still ran its
action"*, which sent me to check what the assertion actually observed — and
it observed a name that no longer exists.

**This is the third defect of exactly this shape** in this assignment: a
check that passes for a reason unrelated to what it claims. The other two
are above. None of the three was found by reading code; this one was found
by someone writing the sentence a learner would read.

Fixed in `scripts/teach_checks.py`, both projects regenerated, both
re-imported. Starter E1 now **5 checks, 4 failures**, solution **5 / 0**,
`SCRIPT ERROR` 0 in all three starter logs.

## The teaching projects' actor was renamed Agent → Guard

The author's tutorial prose called it *the guard*; the teaching project
called it `Agent` in every file. A learner opening the starter would have
read a tutorial about a guard in a project that had none.

`CLAUDE.md` forbids an agent editing the author's prose, so the code moved
instead: `class_name Agent` → `Guard`, `agent.gd` → `guard.gd`, and the word
throughout `teach_checks.py`, `build_teach_projects.py`, `TUTORIAL.md` and
`DEBUGGING.md`. **`REPORT.md` and `SOURCES.md` were left alone**, because
*agent* there means Claude, not the thing in the arena.

**A blanket rename would have broken that distinction**, and it half did:
`TUTORIAL.md`'s own header box said *"an agent does not touch them"* about
Claude and came out as *"an guard"*. The box was obsolete anyway — every
`[WRITE THIS]` in that file is now filled — and was removed. One further
article, *"a floor, an guard, a target"*, was caught by grepping for
`an guard` rather than by reading.

All six teaching runs re-verified after the rename.

## The tryout was dropped, and the report says so in five places

The author decided not to run a tryout. Assignment 9 allows it and states
the consequence: *"Without a tryout, effectiveness claims are labelled as
predicted."*

**The work was making that label hold everywhere, not writing it once.** A
disclaimer in one section and confident teaching claims in the others is
worse than no disclaimer, because a reader who finds the second kind stops
believing the first. So the sweep covered:

| | |
|---|---|
| `teach/REPORT.md` top | the three-part framing now says Part 3 is prediction only |
| `teach/REPORT.md` §3 | heading, framing box, and all four C-rows read **nothing — no tryout was run** |
| `teach/REPORT.md` §3 tryout | what it costs, stated: *"nothing in this package is evidence that it teaches"* |
| `teach/REPORT.md` §4 | the closer now ends *"its implementation is measured and its teaching is not"* |
| `teach/README.md` | a learner opening the package is told before they start |
| `TEST-REPORT.md` §6 | **not yet** became **not done, and not planned** |

**"not yet" was the dishonest word.** It had been there since the row was
written, and it implies a plan. Once there was no plan it became a promise
nobody intended to keep, which is the same failure as a check that passes
while measuring nothing — the text reports a state that is not the state.

What survives the drop: everything in Part 2. Architecture, the decision
clock, the measured 0.0083–0.0087 ms, and the stated limits are measurements
and do not depend on a learner existing.

## The film began by finding a fourth check that was not testing its subject

Making the film is what audited the film in Assignment 6, and it happened
again before a single frame was captured.

The Show segment runs with the debug view on, so the first thing to read was
`guard_debug.gd`. It draws the strike box at
`attack.position * Vector2(signf(facing), 1)` — **mirrored**. `guard.tscn`
gives `Attack` a `position` of `(10, -2)` and nothing in `guard.gd` ever
touched it, so the Area2D was east, always.

Two things were wrong and only one of them was visible:

- **the guard striking west hit nothing.** The window opened on the correct
  tick for the correct duration over empty floor behind the player;
- **the overlay drew that window on the other side**, which is a hitbox that
  does not exist, about to be filmed in 4K.

**The suite could not see it, and the reason is in the suite.** Every strike
assertion pinned `guard.facing = 1` first — section C does it three times
inside its own loop — so twenty-nine checks agreed about a window no
west-facing guard had ever opened. Measured before the fix:

```
PASS  R3 the guard faced west and still opened a window   [7 windows, facing -1]
FAIL  R3 the window is on the side the guard faces        [49 open frames had Attack on the wrong side]
FAIL  R3 a player on that side takes the damage           [5 -> 5]
```

The sprite is the same defect wearing presentation clothes:
`tools/make_guard_sprite.py` puts the single red eye at x 11 and its own
comment says *"facing right"*, and nothing flipped it. A guard whose eye
points east while it walks west is the HUMAN row *does it read as a guard*
failing on camera.

`guard.gd` gained `_face()`, the suite gained section G, and the suite went
from 29 checks to 32 with 0 failures. **This is the fourth defect of this
exact family in this assignment and the second found by writing the thing a
reader would see** — the third was found by writing a learner's failure
message.

## The player's sword only hits east, and that one is left alone

Measured, not read, with a throwaway probe deleted in the same command that
ran it:

```
facing +1  rig.scale.x +1  hitbox world dx +10.0  guard 3 -> 2
facing -1  rig.scale.x -1  hitbox world dx +10.0  guard 3 -> 3
```

`player.tscn` puts `Hitbox` at `(10, -4)` as a direct child of `Player`, not
under `Rig`; `godot/animations/player.tres` keys only `Hitbox:monitoring`;
and `player_anim.gd` mirrors `Rig.scale.x`, which the hitbox is not inside.
So a west-facing swing cannot damage anything.

**Assignment 7 could not have caught this**, and said so in its own words:
its hitbox *"has never touched anything"*. It touches something now.

**It is not fixed here.** The file is Assignment 7's, tagged, filmed and
submitted; the fix moves a gameplay hitbox from a presentation node, which
needs a named exception in a brief, and this assignment's brief is already
committed. It is recorded as a stated limit instead, and take `d` is
arranged so the film does not depend on it: the player approaches from the
west and swings east, which is the only direction that does anything.

## Take k failed, and the log said why in one line

The take that is the whole point of the film — the guard stopping with the
player in plain sight because a trap went live between them — did not
happen on the first render attempt:

```
CAPTURE FAILED  take k: no tick had KeepClear decide with the player in sight on the tick before
```

The first design ran the player east *through* trap 1 to x 252 and then
tried to arm it again from the far side. The decision log shows the race:
the player's own crossing had started the trap's 1.40 s cycle, and the guard
walked through the 180–200 band — the only place trap 1 is inside
`TRAP_LOOKAHEAD_PX` ahead of it — while the trap was still in COOLDOWN.
**By 0.16 seconds.** A fixed `_hold(0.6)` before the trigger had eaten the
window.

The take would have rendered either way. Seven hundred 4K frames of a guard
walking calmly past a dead trap, and the only thing that said so was an
assertion the driver makes about itself.

The fix was to stop crossing the trap at all: the player stands at x 166,
west of the detect edge at 175, dips 15 px east and steps straight back —
0.36 s, inside the 0.40 s warning, so the spikes come up behind them. The
trigger now waits on three things at once, the guard's facing, its position
and `trap1.state == ARMED`, because an entry while the trap is busy does
nothing at all.

**And the assertion got stronger while it was being fixed.** It used to
check that the player had not moved much between the two ticks. It now
reproduces `_player_in_sight` on the tick the guard held — inside
`SIGHT_PX`, on the side it faces — so the claim is not *the player was
around somewhere* but **the player was visible by the guard's own rule and
the tree never asked**:

```
CAPTURE OK  take k: tick 17: MoveToPlayer(sight) -> KeepClear(armed) with the
player 57 px away and still inside the cone; unhurt true; resumed true
```

That is the lesson of the whole tutorial, asserted by a machine.

## The cost was re-measured, and the honest finding is that it did not move

`_face()` adds two property writes per physics frame per guard. Three fresh
runs after the change, against the three before it:

| | before `_face()` | after |
|---|---|---|
| Run 1 | 0.0083 ms | 0.0073 ms |
| Run 2 | 0.0084 ms | 0.0078 ms |
| Run 3 | 0.0087 ms | 0.0083 ms |

**The "after" column is faster, which is not a result.** It is the same
instrument saying that the run-to-run spread across six runs, 0.0073 to
0.0087 ms, is wider than anything this change could have done. The right
sentence is that the change is below the resolution of the measurement, and
the right figure to quote is the whole range rather than the newer half of
it.

## Looking at one evidence card found two more wrong-side drawings, and one of them was mine from an hour earlier

`BUILD-PROMPT.md` has said since Assignment 5: **render a pilot and LOOK at
it before batching.** Card B12 is the film's whole thesis — two frames of
take k, 0.100 s apart, with the overlay's label changing from
`MoveToPlayer RUNNING` to `KeepClear RUNNING`. It composed cleanly, every
number on it came out of the take's own log, and the first thing visible at
4K was a thin red arc on the **wrong side of the guard**.

**The sight cone's fill mirrored and its outline did not.**

```gdscript
draw_colored_polygon(points, CONE)                       # points scaled by facing
draw_arc(Vector2.ZERO, r, -PI / 2.0, PI / 2.0, 24, ...)  # -PI/2..PI/2, always
```

A west-facing guard drew a shaded half-disc to the west and the red outline
of that half-disc to the east. The colour was right — the arc goes red
exactly when `PlayerInSight` answered SUCCESS — so the one part of it a
reader would check was correct and the geometry was not.

**And the strike box was wrong again, inverted by its own repair.** An hour
earlier `guard.gd` gained `_face()`, which mirrors `Attack.position`. This
node had been mirroring that same position itself, because until then
nothing did:

```gdscript
var at: Vector2 = attack.position * Vector2(signf(float(_guard.facing)), 1.0)
```

Two mirrors make an identity. For one commit the overlay drew the strike box
on the wrong side of a west-facing guard *again* — the exact defect the
commit message claimed to have fixed, reintroduced by the fix, and the
suite's new section G passed throughout because it asserts the Area2D and
had nothing to say about the drawing.

**The repair is the shape of the repair, not just the numbers.** Both
geometry decisions came out of `_draw` and became functions —
`cone_arc_angles(facing)` and `strike_rect()` — because *a geometry decision
that lives inside `_draw` is a geometry decision nothing can assert*. Four
new checks in section G, and the suite went 32 → 38, 0 failures:

```
PASS  the sight arc's outline points the way a guard facing -1 does   [arc 1.57..4.71 rad, midpoint x -1.00]
PASS  the overlay drew a strike box while the window was open         [21 frames]
PASS  and the box it drew contains the Area2D it claims to show       [0 of 21 drawn frames were on the wrong side]
```

**The first version of that last check failed for the wrong reason**, which
is worth its own line. It reused the scene section G had just finished with
— where the loop had taken the player from 5 health to 0 — so
`PlayerInSight` answered false, the fight branch was never reached, no
window opened, and the check reported `no open window in 2 s` about a guard
behaving perfectly. A fresh scene per scenario is the rule this file states
at the top, and the check that was added to catch a presentation bug broke
it within ten minutes.

**Cost of finding it here rather than earlier:** all four 4K takes were
already rendered, encoded, hashed into `coverage.json` and committed. They
show an overlay that no longer exists, so all 2899 frames were rendered
again. That is the price of a visual defect in a film whose subject IS the
visualisation — and it is still cheaper than shipping it.

## I built the film from a summary of the brief, and the brief said four more things

The assignment text had scrolled out of the working context, so the first
cut of the film was built from my own notes: *Explain → Show → Try, ≤ 15
min, Show longest, walker bookends.* That is accurate and it is not the
requirement. When the full text came back, four things in it were simply
absent from a finished 21-beat cut:

| The brief says | The cut had |
|---|---|
| Explain covers "why games use it, and real examples, **with sources as the provenance rules require**" | the concept only |
| Explain then covers "**your learner and the learning objectives**" | neither |
| Try shows the failing check, **the fix**, and the check passing | the stub, the failure, and a tally — no fix |
| Close with "the **human and AI contributions**, and the **revision shown**" | neither |
| "Clearly label **scripted-input captures** as such" | every card said `take-k - PLAYED` |

**None of those is a judgment call.** They are five sentences in the
assignment, and a cut that satisfies a summary of it is a cut built against
the wrong document. The lesson is not "re-read the brief" — I would have
said I had. It is that **a summary of a requirement is a different artefact
from the requirement**, and the only safe move is to put the real text
beside the work and go through it line by line, which is what produced the
table above.

### The objectives are the one that had a real tension in it

Explain has to cover the learning objectives. The objectives have to be the
author's own words, and `CLAUDE.md` says an agent reviews them and never
edits them. Reading someone's prose aloud in a synthetic voice is not
editing it, but it is performing it, and the line this assignment draws is
about whose understanding the tutorial shows.

The resolution: **they are on screen, verbatim, credited, and nobody reads
them.** `compose_teach_evidence.py` parses the four rows out of
`CHANGE-BRIEF.md` §3 at build time and stops if the table no longer yields
exactly four, so an agent cannot reword them even by accident. Liam says he
is not going to read them and says why, then talks about what three of the
four have in common. Both requirements hold and neither is bent.

### The builder caught me gaming my own structure

Adding two beats to Explain pushed it to 192.8 s against Show's 191.7, and
`build_teach_beat_sheet.py` printed:

```
SHOW IS NOT THE LONGEST ACT - the assignment asks that it be.
```

That check went in earlier in the day for exactly this and I had forgotten
it existed. The fix was not to pad Show. **B01B was reading its own slide
aloud** — the four objectives are on the card and Liam was reciting them —
so cutting that was an improvement the constraint found for me. B01A lost
its enumeration of four reasons that are already listed beside it.

`B19` also moved from *bookend* to *TRY*, and that is a reclassification
rather than a number being massaged: the assignment's Try segment ends with
"a challenge the viewer can attempt from the repository", and B19 is that
challenge. It is the Walker *Your Turn* card and the Try segment's last
required part at the same time.

Final: **Show 191.7 s > Try 169.2 s > Explain 156.3 s**, 26 beats, 11:01.

### Two defects the new cards found about themselves

**B18A said "four defects of its own"** under a repository that by then
recorded six. The count is read out of `SOURCES.md` now and the build fails
below six. A card that undercounts its own author's mistakes is the one
direction of wrong that nobody ever catches, because nobody is looking for
it.

**And the git subject was sliced at 48 characters**, putting *"the sight
cone's outlin"* on a 4K card. Found by opening the PNG — the same way the
sight cone itself was found, two hours earlier, on the card next to it.

## I converted seven files to CRLF without touching a single line of them

`.gitattributes` in this repository opens with *"Line endings are part of the
evidence here"* and sets `* -text`: **no conversion, anywhere; what is
committed is what lands on disk.** That rule exists because a clone on
Windows once rewrote every LF to CRLF and the course checker failed on the
first file it hashed.

I spent today editing files with Python:

```python
pathlib.Path("teach/DEBUGGING.md").write_text(s, encoding="utf-8")
```

`write_text` opens with `newline=None`, which on Windows **translates every
`\n` to `\r\n`**. Seven files flipped LF → CRLF with no line of their
content changed:

```
README.md                            LF -> CRLF
TOOLCHAIN.md                         LF -> CRLF
teach/DEBUGGING.md                   LF -> CRLF
scripts/render_takes.py              LF -> CRLF
godot/features/enemy/guard.gd        LF -> CRLF
godot/features/enemy/guard_debug.gd  LF -> CRLF
godot/tests/test_guard_bt.gd         LF -> CRLF
```

**Nothing failed.** `* -text` means a clone gets exactly these bytes, so
`SOURCE-SNAPSHOT.json` — which hashes `godot/`'s bytes on disk — still
reproduces, `coverage.json`'s `build_id` still verifies, every test still
passes and `tools/check_claude_refs.py` still reports 0 problems. This is
not a broken build.

**It is a broken diff, which is worse in one specific way.** `git diff
61f2845..HEAD -- godot/features/enemy/guard.gd` came back as **825 changed
lines on a 440-line file** — a complete rewrite — when the actual change is
one function and its comment. The most interesting thing in this
assignment, the fix for a strike box that pointed the wrong way, was
unreviewable. A reviewer cannot tell a formatting flip from a hidden edit
without taking the whole file apart, and "you cannot see what changed" is
exactly the state this repository's rules exist to prevent.

**What I did about it, and the part I did not do.** Four of the seven are
hashed by nothing, so they went straight back to LF and the cumulative
diffs collapsed from 1,874 changed lines to 165 real ones. The three under
`godot/` are inside `SOURCE-SNAPSHOT.json`, so flipping them changes the
`build_id` in `coverage.json` and the revision the film prints on its own
closing card — which means rebuilding the snapshot, the coverage file and
that card, and recompiling an eleven-minute 4K master. **They are being
left until the master has been watched**, so that the expensive step
happens once, after every other correction is known.

**The actual lesson is about my tools, not about git.** `write_text` is the
obvious way to write a file in Python and it is the wrong one in a
repository that treats bytes as evidence. The right call is
`open(path, "w", encoding="utf-8", newline="\n")`, which
`scripts/build_teach_beat_sheet.py` already uses for the beat sheet —
copied from Assignment 7's builder, where somebody had evidently learned
this before me and I did not notice the `newline="\n"` sitting in the line
I copied.

## Gate V refused the master, and the reason was three components I never opened

The compile produced all twenty-six beats and then stopped:

```
### B01_50.png
- MAJOR `underfill` — content fills only 23% of the safe area (min 55%)
```

**Every prop on B01 was invented.** `BrutalistHesitantWriter`'s schema —
sixty lines of `zod` at the top of its own `.tsx` — takes `text`,
`triggerWords`, `replacementWords`, `charMs`, `face`, `fontSize`,
`lineSpacing`, `align`, `contextTitle`, `contextItems` and `brandLabel`. I
passed `title`, `body`, `correction`, `detail` and `measuredLabel`. Not one
of them exists. The component rendered its defaults, the card was a quarter
full, and **nothing between the beat sheet and the final frame sampler said
a word about it** — not the Remotion render, which succeeded; not the
compile, which succeeded; not my own reading of the sheet, where five
plausible keys sat next to a pattern name.

Comparing all four patterns against Assignment 7's working sheet found two
more:

| Component | What it takes | What I passed |
|---|---|---|
| `BrutalistHesitantWriter` | `text`, `triggerWords`, `contextItems`, … | `title`, `body`, `correction`, `detail` |
| `ClaudeVerdictArtifact` | `artifactTitle`, `artifactHeading`, `brandLabel` | `title`, `subtitle`, `verdictLabel` |
| `ClaudeTitleOutro` | `title`, **`slug`** | `title`, `handle` |

So **both verdict cards had been rendering with the component's own
placeholder heading** instead of mine, through three full compiles, and
nobody noticed because `artifactLines` — the part with all the content — is
spelled the same in both.

`ClaudeTitleOutro` is the interesting one. There is no `handle` prop; there
is `slug`, and its comment says *"New beat sheets MUST set this. Omitting
it falls back to the title hash (legacy compat only)."* `slug` seeds the
mascot, the polarity and the jingle under `OUTRO-LOCK.md`. **Assignment 7's
outro omitted it too**, so that film has been running on the legacy
fallback since November, and I copied the mistake forward by copying the
beat.

**This is the fourth time.** `FRICTIONAL.md`'s entry of 2026-10-26 is
titled *"four times I wrote props without reading the component"*. I read
that entry this week. I then did it again, in the same repository, against
the same runtime, and was caught by a frame sampler rather than by
noticing.

The only real defence is the one the entry already named and I skipped:
**open the `.tsx` and read the schema, or diff your prop keys against a
sheet that is known to render.** Both take under a minute. The pilot render
I did do — B04, inspected at 4K before batching — was a `GodotDevWorkbench`
beat, whose props I had copied wholesale from A7 and which were therefore
right. **Piloting the beat whose props you copied tells you nothing about
the beat whose props you invented**, and I picked the pilot for its code
panel rather than for its risk.

### And two numbers on that card were wrong while nobody could read them

`"6 files, 56 lines of tree"` — the real figure is **55**, and I had typed
it. The narration said *"twenty lines of behaviour tree"*, which is
`_build_tree()`'s eighteen spoken as though it were the whole technique.
Both are computed from the files now, and the guard suite's check count —
spoken in two beats, printed on two cards, and moved from 29 to 38 during
this film's own build — is one constant declared once.

**The card nobody could read was wrong in three places.** That is not a
coincidence: an invisible surface is an unchecked one.

### And then I fixed the props and rendered nothing

With all three components corrected I re-ran the batch, and it printed:

```
[remotion] B01: filled already (skip)
[remotion] B01A: filled already (skip)
[remotion] B18: filled already (skip)
[remotion] B20: filled already (skip)
```

**All four of the beats I had just fixed.** `remotion_scenes.py` skips any
beat that already has a `media/<BID>.mp4`, whatever changed in its props —
and `BUILD-PROMPT.md`, in this very reel, in a paragraph I wrote earlier
today, says exactly that in bold. The compile was already running behind it
on the identical broken B01; I stopped it and re-rendered the four with
`--only <BID> --force`.

So within one hour: I ignored a FRICTIONAL entry about reading components,
and then I ignored a BUILD-PROMPT line about `--force` that I had typed
myself. **Writing the warning down is not the same as reading it at the
moment it applies**, and both of these were caught by a machine — the frame
sampler and the skip log — rather than by me remembering.

The thing that would actually have worked, in both cases, is the same: look
at the artefact. Four extracted frames would have shown an empty card, a
placeholder heading, and a stale render, in about ninety seconds.

---

# Assignment 10 — Final Project, 2026-11-29

## Tag `a9` shipped with 17 failing assertions and a report that said zero

Found on 2026-11-29, during Assignment 10's third run, by doing the one
thing I had not done all week: running **every** test file instead of a
list.

```
a9:  test_swing_edges     60 checks, 17 failures
```

`TEST-REPORT.md` and `SUBMISSION.md` at tag `a9` both say **593 checks, 0
failures**. That was not true when it was written, and I wrote it.

**How it happened.** `test_swing_edges.gd` is Assignment 7's edge suite —
60 assertions, the pitch calls it *"this project's best evidence"*. It
instantiates `main.tscn` **once** and steps about 1,200 frames through it,
pressing attack at named frames of the swing: frame 0, 11, 12, 13, 19, 20,
21, 35, 37. Assignment 9 put a guard in that room. The guard walks over,
strikes every 0.800 s, and **the player is dead by the fifth sub-case** —
so every case after it pressed attack at a corpse and got `0 swing(s)`.
One failure message just reads `[dead]`.

**Why nothing caught it.** Because I rean a *curated list*. Every sweep I
did in the A9 session — and the clean-clone verification I was most proud
of, the one that proved `build_id` reproduced — ran the same hand-written
sequence of suite names, and `test_swing_edges.gd` was not in it. The
clean clone imported, ran what I asked it to run, and passed. **A clean
clone that runs a subset is a subset that runs cleanly.**

That is the fourth time in this repository a check has been green for the
wrong reason, and the first time the wrong reason was *which checks I
chose to run*. The others were all about a single assertion measuring
nothing; this one is about the set.

**The fix, and what it deliberately is not.** The guard is freed at the
top of the suite, with the reason in a comment beside it. **All 60
assertions are byte-identical to the ones A7 wrote.** The scenario changed
— this suite's subject is the player's swing state machine frame by frame,
and a second character hitting the player mid-case makes it measure
nothing deterministic — and not one expected value moved. The assignment's
line is *"never delete a failing assertion or weaken an expected value to
get green"*, and removing interference is neither.

**What it costs `a9`, stated rather than quietly fixed here.** The tag is
submitted. Its test report overstates it. This entry is the correction,
and `TEST-REPORT.md`'s A10 section carries the true figure for both tags.
Whether to issue an `a9.1` is the author's call; the repository's history
already has the honest version either way.

**What changed in how I work.** Every sweep from here runs
`ls godot/tests/*.gd` and iterates it, so the set cannot be curated by
accident. Today's full run: **725 checks at 60 fps, 0 failures**, plus
`check_assets_3d` (which prints `ALL CHECKS PASSED` rather than a tally)
and `test_step_dust_state` at 30 and 144.

---

## 2026-12-19 — three things the paperwork found that the game had hidden

Written on the last day, while bringing in the documents the assignment
asks for. All three were found by producing evidence rather than by
reading code.

### The pitch ledger could not add up its own table

`CHANGE-BRIEF.md` §5 lists Assignment 8's sixteen promised items with a
prediction against each, and ends: **"Six delivered or changed, ten
dropped."** The table above that line is six delivered, two changed and
eight dropped. **Eight and eight.**

I only noticed because the A10 README needed the final column and I had to
count the rows to write it. Three of §5's rows had already been found to
carry reasons that did not survive being read — row 9's was false, row
13's was backwards, row 14's was a category error — and this makes the
summary line a fourth. §5's own header says *"the prediction is not the
grade"*; nothing in this project is better evidence for that sentence.

**The final count is fifteen delivered, one changed, none dropped.**

### The cost script measured itself, 35% high

`cost_floors.gd` is new: neither of the two scripts the assignment asks me
to re-run measures a finished floor, so I wrote one that does. Its first
version counted live projectiles by calling `find_children` twice per
frame **inside the timed loop**, and every row came out about a third
high — 280 µs where the clean run reads 206.

Moving the count into the warm-up broke it the other way: 60 warm-up
frames is one second, and floor four's bishop has not finished its first
cooldown by then, so every row read `0` and the column said nothing at
all. It runs after the clock stops now, over 240 untimed frames.

**A zero in an observation column looks exactly like a boss that never
fires, to a window that ends before it does.** That is A6's own lesson —
*a headless GPU reading is 0.000 for every condition, which looks like
three free effects* — arriving in a third place.

### The renderer row was wrong for two months and nothing in the repository disagreed with it

`GDD.md` §10 said **GL Compatibility** from 2026-10-17 until today.
`godot/project.godot:15` has said `Forward Plus` since the first commit
here, every shader and every `GPUParticles2D` in this project was built
under Forward+, and every number in `TEST-REPORT.md` was measured on it.
The GDD was the only document that said otherwise, and **it was the only
one not in the repository**, so nothing could ever be checked against it.

`CHANGE-BRIEF.md` §4 promised on 2026-11-28 to correct that row rather
than leave the contradiction for someone else to find. It is corrected in
place, with the note visible in the table rather than in a changelog.


---

## 2026-12-19 — the five Supervisory Capacities, each with one cited moment

The syllabus makes the final week the week of all five. These are not
summaries of the entries above; each is one moment, with the commit it
happened in, and in more detail than a film beat can carry.

---

### PA · Plausibility Auditing — *a wrong note I caught that seemed fine until I played it*

**2026-12-14. `52912ff`, four floors from one scene. 82 checks, 0 failures,
and floor two was unplayable.**

I opened floor two and could not get past the first ledge. Thirty seconds.
The message I sent was six words long: *第二层直接卡住了，第一个高台人物跳不过去.*

It was worse than I reported. Three of floor two's five ledges were walls —
44 px up against a jump that reaches 39, with an underside 20 px above a
player who is 28 tall. Too high to climb, too low to pass under. Floor
three had one. **Floor four's three platforms were all unreachable.**

The thing I want on the record is not the bug. It is that
`test_floors.gd` had eighty-two passing assertions about those floors —
palette, light direction, ledge count, ledge height, trap position, boss
health, posts, textures, the save mapping — and **not one of them asked
whether a player could cross the room.** The suite asked what the room
*is*. Nobody asked what it *does*.

And the revision written the same day had already said the sentence, about
something else: *"`test_floors.gd` asserts that each floor took its own
light direction, which is not the same as asserting that a player can tell
them apart."* It was written about the **light** and not applied to the
**ground**.

What came out of it is in `8c48c9c`: `audit_jump_reach.gd`, which drives
the real player and prints **39 px / 58 px / 44 px** rather than deriving
them — the arithmetic says the apex is 37.56 px, and the body is a 10 × 28
box whose feet catch a lip, so the true answer is 1.44 px higher *in the
direction that would have condemned a ledge the game can reach*. Then
`test_floors.gd` section **J**, which walks the player across each floor
for real and asserts they come out the other side.

I set the first budget at 32 px and **floor one failed it** — its middle
ledge has been 36 px up since run 5 and I have played it every run since.
A rule that condemns the one room I have evidence about is a wrong rule.
The budget is 36.

**Four more faults in this project were found by playing and not by the
suite** — the mirrored hitbox that reached 2 px to the left while sixty
checks passed (`b5391dc`), two bugs that only existed in a window
(`1df72c9`), the opening conversation that explained nothing (`b8f4c20`),
and a step standing on floor two's spikes (`51a9aad`). **Every one of them
was found the same way.** That is the pattern, and it is the reason I kept
play-testing every run instead of reading the check counts.

---

### PF · Problem Formulation — *a task I defined before the agent saw it*

**2026-11-28. `a4b450d` — "A10: the brief, committed before the first agent
run."**

`CHANGE-BRIEF.md` was written and committed as its own commit, before any
A10 code existed, and `CLAUDE.md` imports it so the agent works to it. The
part I care about is **§3, the save rules, written before there was a save
file to write them about** — path, format, version field, and what happens
for a missing file, a corrupt one, a newer one and an unwritable one.

Three things in that brief turned out to matter more than the code they
governed:

1. **"Read `version` before any other field. A file whose `version` is
   greater than the running game's is never overwritten."** Module 15's
   agent checked `level` before `version` and overwrote a newer file. Mine
   could not, because the rule was written first. It has since paid for
   itself in a place I did not predict: when `rescued` was added as an
   additive field at version **1** rather than bumping to 2, the argument
   for not bumping was that **rule 1 would otherwise turn against this
   game's own save** and make every older build refuse to write.

2. **§6's three predicted failure cases.** One of them — *"the guard keeps
   deciding while the game is paused; `process_mode` has never been set on
   anything in this project"* — is now `test_menu.gd` section B, written
   from the prediction verbatim, including the unpause half, because a
   pause that never ends is not a pause.

3. **§6's prediction about `SIGHT_PX` was half wrong, and the audit said
   which half.** I predicted a player held at the sight boundary would
   flicker once per decision tick. The audit held the player perfectly
   still at 51 distances and found **0 branch changes at every one of
   them** — a hard threshold fed a constant answers the same way every
   time. The flicker needed a *moving* input: oscillating ±2 px at 4 Hz
   gave **104 branch changes** before the band and **7** after (`3b5e09d`).

**The design document is the older half of this.** `GDD.md` was written on
2026-10-17, before this repository existed, and it is the thing the game
was built against for twenty-five agent runs. §0.5 of it is now 108 rows
of what happened to each feature in it.

---

### TO · Tool Orchestration — *an order of tasks, and the context each run got*

**Twenty-five agent runs between `a4b450d` and `454533d`, every one of them
ending by writing `HANDOFF.md` and every one of them starting by reading
it and rerunning the tests it lists.**

The context each run got was three files and a wrapper:

| | |
|---|---|
| `CLAUDE.md` | 119 lines, hard-capped. Every fact in it carries the file it came from, and `tools/check_claude_refs.py` asserts all **64** claims by content **in both directions** — the line says what the file says, and the file still says it |
| `CHANGE-BRIEF.md` | the specification, with dated revisions appended below the original rather than edited into it. It is 25 revisions long now, and the oldest one still reads as it did on 2026-11-28 |
| `HANDOFF.md` | what the last run changed, the exact commands, the real results, and what is **unverified** |
| `scripts/run-test.sh` | the gate. It is the only thing that fails a run on `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource`, which Godot prints while exiting 0. **It has been changed twice ever, each time alone in its own commit**, and `git diff --stat scripts/run-test.sh` printing nothing is a condition of every run finishing |

**The ordering decision I am most glad about** is the one in §9.0.11: the
four floors were planned as **three runs** — 14, the floor becomes data;
15, the other three floors; 16, the descent gate and the four faces — and
each was written to be shippable alone *so that stopping early stopped
somewhere whole*. They all landed in one run (`52912ff`). The estimate was
three times the work, and I left the record of that rather than quietly
letting the row go.

**The ordering decision that cost me** is in the same place. Run 14 shipped
three unplayed floors because the plan put *building* them before
*crossing* them. The three-run plan had no row in it called "walk across
each floor", and §9.0.15 is what that omission cost.

**And one gate caught a thing no ordering would have.** Mutation M16 in run
21 replaced `top_tier()` with a value one past the end of the array. The
suite printed *143 checks, 0 failures* against an expected 146 — the index
went out of range, **GDScript raised, and the section stopped**. The
wrapper caught it, which is what the wrapper is for, but **no assertion
did**, and a reader comparing 143 to 146 has to notice three missing
numbers rather than read one red line. The rule that came out of it is one
line: **the bound goes first.**

---

### IJ · Interpretive Judgment — *meaning I supplied that no check could detect*

**2026-12-11. `366e0df`, the Shrine talks back.**

§2 of the design document is mine and it is one sentence:

> *"The game has two progress bars and only one of them is in the UI. The
> visible one is floors cleared. The invisible one is **how many people are
> standing in the room you come home to.**"*

When the hall got dialogue, I had to say what that sentence forbids, and
the answer is not obvious. It is **not** a label — run 12 had already kept
it by refusing to add one. The way to break it with dialogue is the
goddess saying *"three of them are still down there"*, which is the counter
§2 forbids with extra steps and a voice.

So the rule I wrote is: **a line may react to WHO is home. No line may
report HOW MANY.**

**No check could have produced that rule, and once it existed a check
could enforce it completely.** `test_dialogue.gd` section A asks all seven
speakers what they say in **all sixteen possible roster states** — 266
lines — and fails if any one of them contains a digit. Section H repeats
the scan over every `Label` in the hall with each conversation open.

The distinction it rests on is finer than it looks, and I had to decide
where the line was twice more:

- **The goddess branches on the DEEPEST rescue, and that is legitimate.**
  The flow chart gates every descent on the floor above, so the four
  arrive in order and the deepest index *is* the most recent arrival.
  Branching on who arrived last is not reporting a head count.
- **"Four went down" is allowed**, because it is the story's premise and
  never changes, so it reports no progress. That one sentence is the only
  number any line in this game may say.

**The other judgment of this kind is the one I made against my own
document.** §10 of `GDD.md` says, as a **[proposal]**: *"If the schedule
compresses, the correct cut is floor count, not floor quality — two
finished floors tell the same story as four."* With nine days left I said
do four. The reason is not in any check: **the hall showing "one of four"
with three permanent ghosts in it is a different game from a hall that is
full.** The room is the progress bar, and a progress bar that can never
fill is not one.

---

### EI · Executive Integration — *how I held the semester's layers toward one game*

**2026-12-19, `454533d` — and the honest version of this capacity is that
one layer nearly did not make it.**

Assignment 3's three Blender models have been in this repository since
`a5`. They were measured by `check_assets_3d.gd` every run — twelve
geometry assertions, all green, for two months. They were instanced by
exactly one scene, `scenes/asset_showcase.tscn`, which **no part of the
game navigates to.** For two months "the A3 layer is covered" and "the A3
layer is in the game" looked identical, because the check I had asked the
right question of the files and no question at all of the build.

**The export pack is what turned that into a number.** `export_filter` is
`all_resources`, so all three models ship whether or not a scene instances
them, while the one scene that used them is excluded from the build. The
player's build was carrying about half a megabyte of 3D that nothing in it
could load. Not an argument any more — a line in a listing.

So the torch is on the title screen now, turning in its own `SubViewport`
from the first frame of every session, and `test_menu.gd` section F
asserts that the model's `scene_file_path` **ends in `torch.glb`** rather
than trusting that something 3D-shaped is in the box.

**The two integration decisions I made earlier and would make again:**

1. **One behaviour tree for four bosses.** A9's deliverable is the tree,
   and four trees would have been four things to prove instead of one.
   Four runs added a verb or a branch — the volley, the pillar, the chain,
   the burst — and every one of them kept the shape. `test_guard_bt.gd` is
   **53 checks and unedited across all four**, which is the evidence for
   that sentence rather than the claim of it.
2. **One scene and four resources, not four scenes.** `main.tscn` is not a
   room; it is a room plus the run, the save, the overlay, the HUD, three
   particle drivers, the hit stop and the capture rig. Copied four times,
   every one of those becomes four places to fix. **Floor one's spec
   reproduces the hand-built scene exactly**, and that is how the change is
   *proved* harmless rather than argued harmless: eight suites that build
   `main.tscn` still pass unedited.

**What integration did not reach.** Gold is earned on all four floors,
counted in the HUD, zeroed on death and written to the save — and buys
nothing, because the merchant's shop was never built. That is half a loop,
shipped saying so since `4c5061f`, and it is the clearest thing in this
project that is *present at every layer and finished at none of them*.


---

## 2026-12-20 — a finished film that answered one of its brief's four questions

**The GDD film was built, narrated, rendered and compiled — 25 beats, 12:04,
every slot filled, every checker green — before anybody read the assignment
against it.**

I had read the assignment. I had built the film from a plan written off that
reading. What I had not done is re-read the brief *with the finished film in
front of me*, which is a different act, and the standing rule in this project
is to do exactly that before calling a deliverable done.

The brief asks Film 2 for four things. The film did one of them well:

| Asked | In the 25-beat cut |
|---|---|
| Walk the GDD with game evidence, status labels kept apart | **yes** — eleven of eleven sections, nine exact quotations |
| Walk the pitch ledger | **no** |
| The technique, the save rules, the export state, with evidence | **no** |
| **The Verdict names the five Supervisory Capacities, each with a cited moment** | **no** |

The third row is the one that stings. **`FRICTIONAL.md` already had all five
capacities, each with its commit, written the day before** — the entry
directly above this one. The material the film needed was finished, in this
repository, and the film did not use it. The gap was not research. It was
never having asked the film what the assignment asked of it.

**What it cost and what it bought.** Three beats added (B22 the pitch ledger,
B23 the technique and the save rules and the export state, B25 the five
capacities), the three bookends renumbered to B24, B26 and B27, five
narration tracks regenerated, six scenes re-rendered, and the master rebuilt
from 25 beats and 12:04 to 28 beats and about 14 minutes. About two hours.

**Nothing in B25 is new writing**, and that is deliberate. It quotes the
capacities entry above and adds nothing to it. A film beat that re-argued
those five moments in its own words would be the film writing my record for
me, which is the same line this project has held every time a verdict was
mine to give.

**The lesson is not "re-read the assignment".** I did read it. It is that
*a plan checked against a brief and a deliverable checked against a brief
are two different checks*, and only the second one can see what the plan
left out. It is the same shape as the five faults in this project that were
found by playing: a suite that asks what a room **is** will pass on a room
nobody can cross, and a plan that asks what a film **covers** will pass on a
film that never answered the question.


## 2026-12-21 — a template's own placeholder, on screen, in three beats

**Three beats of the finished GDD film printed the words "Supply an exact
document excerpt." on screen**, in the panel where a quotation belongs, for
their whole duration. B15 had shipped that way in the 25-beat cut the day
before. B22 and B23 were added yesterday and arrived with the same fault.

It is not a typo. `GodotDesignBoard` is a two-column layout: a document
excerpt on the left, the design reading on the right. Remotion merges a
composition's `defaultProps` into whatever a prop file leaves out, and that
composition's default `excerpt` is the instruction to the person using it.
**A beat that passed no excerpt did not get an empty panel. It got the
instruction, set in the quotation's own type.**

These three beats have no excerpt on purpose. B15 is the jump rule the
document never asked for; B22 is Assignment 8's pitch ledger; B23 is the
technique, the save rules and the export state. None of them is a reading of
`GDD.md`, and `verify_gdd.py` refuses any `excerpt` prop that is not a line
range recorded in the ledger — which is the right rule, and is why the
honest value is an empty string rather than a borrowed quotation from some
other file.

### What found it, and what could not

**Nothing automatic found it, and two things that look like they should have
did not.**

| | |
|---|---|
| `./art godot-gdd --check` | PASS. It asks whether every *displayed* excerpt has a source record. A beat with no excerpt prop displays no excerpt as far as it can see |
| Gate V (`final_frame_check.py`) | `frames=56 BLOCKER=0 MAJOR=0`. It measures fill, contrast and safe area. **It does not read text** |
| The contact sheet | **this.** Fifty-six frames in one image, looked at by eye, which is the step that is not a command |

**The gate was green on a frame that said "supply an excerpt".** That is the
same shape as the five faults in this project that were found by playing
rather than by the suite: a check that asks whether the picture is *legible*
will pass a picture that is legible and wrong.

### The fix, and the one thing it does not fix

`scripts/build_gdd_beat_sheet.py` now writes `excerpt: ""` for a board with
no line range, so the default can never be reached; the three scenes were
re-rendered and the master recompiled. The left panel on those three now
carries its heading, the beat's own "not in the GDD" line, and nothing
else — an empty slot, which is the truth.

**The panel's fixed caption still reads "Exact excerpt; interpretation at
right" under an empty slot.** That string lives in the toolkit's component,
not in this repository, and editing a dependency to improve three frames of
one film would be a change nobody downstream asked for and nobody here
recorded. It is left as it is, and written down here instead.
