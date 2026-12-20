# SUBMISSION.md

> **Assignment 10 is the section immediately below. Assignment 9's answers
> follow it, unchanged, under their own heading.**

---

# Assignment 10 — Final Project: From Brief to Export

**Assignment:** Assignment 10 - Final Project: From Brief to Export

**Student:** Tiantong Zhang · zhang.tiant@northeastern.edu · GitHub `TiantongZhang1`

**Project name:** The Lost

**GitHub repository URL:**
<https://github.com/TiantongZhang1/walker-the-lost-TiantongZhang>

**Tag `a10` commit SHA:** a commit cannot carry its own SHA. It is in the
Canvas note and recoverable with `git rev-list -n 1 a10`.

**Game-source revision shown in both films:** the **`a10` line, 2026-12-20**,
which is the revision every figure in `TEST-REPORT.md` and `PERFORMANCE.md`
was measured on. Both films are cut from the **same fourteen 4K takes**,
rendered once by `godot/tests/capture_walkthrough.gd`; the GDD film
hardlinks them rather than re-recording, so the two reels show two
readings of one run and not two runs.

**Godot version, renderer, and operating system:** Godot
**4.7.2.stable.official** `ed1daf0bf`, **Forward+** (Vulkan 1.4.357),
Windows 11 Home China 10.0.26300, NVIDIA GeForce RTX 5080 Laptop GPU.
Physics tick **60** — `physics_ticks_per_second` is unset, so the engine
default.

**Renderer changed for export (yes/no; if yes, from what):** **No.**
Forward+ was decided in `pitch/PROJECT-BRIEF.md` §6 before this assignment
existed and restated in `CHANGE-BRIEF.md` §4 with its cost. `GDD.md` §10
said *GL Compatibility* from 2026-10-17 and was wrong; §0.4 corrects it.

**Game-AI or systems element (from Assignment 9, or changed and why), in one
sentence:** **Unchanged — the behaviour tree written from scratch at `a9`**
(`godot/features/enemy/bt/`, six files), which now drives **four bosses and
fifteen minions across four floors** with three verbs in three disjoint
distance bands, while keeping one tree shape — `test_guard_bt.gd` is 53
checks and **unedited** across the four runs that added a verb to it.

**Persisted data and save rules (one line):** `user://the_lost_save.json`,
JSON, `version` **1**, holding `best_guard_clear_s` plus three additive
fields (`rescued`, `weapon`, `weapon_tier`) that are **absent from the file
when empty** — read `version` first, never overwrite a newer file, validate
the whole file before touching live state, warn and stay playable, write a
temp file and rename, and **the path is injectable so no test touches the
real `user://`**.

**State claimed (source-ready or export-ready) and its evidence:**
**SOURCE-READY.** `godot/export_presets.cfg` is committed and excludes
`tests/ tools/ previews/ scenes/ *.md`; `--export-pack` **succeeded** (326
entries, 1,011,540 bytes uncompressed, **zero** entries under any excluded
directory — full listing at `evidence/a10/export-pack-listing.txt`);
`--export-release` **failed with exit 1** naming the missing
`4.7.2.stable` templates, and the error is kept verbatim at
`evidence/a10/export-release.log`. `CHANGE-BRIEF.md` §4 predicted both
outcomes on 2026-11-28.

**Export target; templates installed (yes/no):** **Windows Desktop; no.**
The 4.7.2 template file is about 1.3 GB; installing it is the author's call
and `CHANGE-BRIEF.md` §8 has listed it as open since the brief was written.

**Export package filename and SHA-256 (if built):** **no release package
was built.** The inspected pack is `build/pack/game.zip`, which is a `.pck`
in a zip and not a runnable build; `build/` is gitignored and it is not
submitted. Its SHA-256 at the time of writing is recorded beside the
listing in `evidence/a10/export-pack-listing.txt`.

**Pitch ledger (delivered / changed / dropped counts):**
**15 delivered / 1 changed / 0 dropped**, of Assignment 8's sixteen *will
exist* items. The row-by-row table with evidence is in `README.md`.
`CHANGE-BRIEF.md` §5 predicted *six delivered or changed, ten dropped* —
and its own table was six delivered, two changed and eight dropped, so the
prediction could not add up its own rows either.

**License for my contributions:** **MIT** — `LICENSE`, and the row in
`README.md`. One file is **not** mine and not MIT:
`godot/assets/music-loop.ogg` was generated on Suno's free tier, Suno
retains ownership, and it is **personal and non-commercial use only**
(`ATTRIBUTION.md` §1.7). Removing it breaks only the music.

**Walkthrough film URL, filename, SHA-256:**
`TheLostPlayed_TiantongZhang.mp4`, **451.07 s (7:31)**,
3840 x 2160 at 30 fps, 166,433,071 bytes.
SHA-256 `e9f0997ef7a30f4539ab1842dd7f197565dac2416ecb80e5c1f8e9310faddd1f`.
**URL:** Northeastern OneDrive, **an Assignment 10 folder of its own** that
carries both films and `CHECKSUM-a10.txt`:
<https://northeastern-my.sharepoint.com/:f:/g/personal/zhang_tiant_northeastern_edu/IgCWFNpU13HsQLAiE5jhMvDaAQ_GaR8yqjCFIprk4rgHnoI?e=RjdVAW>
Microsoft sign-in required. **Download each file to verify its checksum; do
not hash the web preview**, which OneDrive re-encodes. The file
is 159 MB and `.gitignore` keeps masters out of GitHub. In the repository it
is
`youtube/claude-liam-walker-the-lost-walkthrough/exports/landscape/claude-liam-walker-the-lost-walkthrough.mp4`;
the reel, its beat sheet, its ledger and its build chain are at
`youtube/claude-liam-walker-the-lost-walkthrough/`.

**Both films print their own filename on their closing card**, which is why
the uploaded names are `TheLostPlayed_TiantongZhang.mp4` and
`TheLostDesign_TiantongZhang.mp4` rather than the reel slugs.

**GDD film URL, filename, SHA-256:**
`TheLostDesign_TiantongZhang.mp4`, **839.70 s (13:59.7)**, 3840 x 2160 at
30 fps, 135,640,427 bytes.
SHA-256 `ccdeaa107e401e4ee0f08d6cb09a36b53868e33505c61f3f55d978bc76e47a80`.
**URL:** the same Assignment 10 OneDrive folder as above. In the repository
it is
`youtube/claude-liam-walker-the-lost-gdd/exports/landscape/claude-liam-walker-the-lost-gdd.mp4`;
the reel, its beat sheet, its evidence ledger, its fact-check and its build
chain are at `youtube/claude-liam-walker-the-lost-gdd/`.

**28 beats.** Eleven of eleven `GDD.md` sections, each by a narrated beat,
with **nine passages quoted exactly** and re-read from the file at build time
by `./art godot-gdd --check`. Three of the beats answer the assignment rather
than the document: **B22** walks the Assignment 8 pitch ledger, **B23** states
the technique, the save rules and the export state with their evidence, and
**B25 is the Verdict beat that names the five Supervisory Capacities**, each
with one moment and the commit it happened in, quoted from `FRICTIONAL.md`
rather than composed for the film.

**Generative models used, and on what (labor separation):** three, and they
are scored apart. **Claude Code (Opus 5)** wrote the GDScript, the tests, the
tooling and the documentation prose across twenty-five specified runs.
**Suno v6-mini** made the music bed and **GPT-6** the eight character poses,
both in Assignments 5-7 and both carried forward unchanged. On **2026-12-19**,
after the game was feature-complete, **OpenAI Codex (GPT-6)** redrew the
game's art in two passes - the bosses, minions, Shrine residents, the four
floors' scenery, the title screen, the HUD's health displays, and the
player's own sheet. **It wrote Python and GDScript, not pictures:** every
sprite here is the output of a `tools/make_*_sprites.py`, no image model was
called, and no third-party art entered the repository. The claim is
checkable - rerun the six generators and every PNG returns byte for byte
identical. `SOURCES.md`'s *The A10 art pass*, `ATTRIBUTION.md` §1.6 and
`CHANGE-BRIEF.md` §9.0.27 are the full record, including the one regression
it caused and the tenth dated exception that fixed it. **I specified and
judged; the models built.**

**Summary of my work:**

The game the design document describes is finished. Four themed floors,
four bosses who are the people you came to rescue, a hall that fills up as
you bring them home, and an ending when all four are back. Around it, the
three layers this project had never had: **persistence** under rules written
before any save code existed, a **front door** usable by keyboard alone, and
an **export preset with an inspected pack**.

Twenty-five agent runs between `a4b450d` and the tag, each one specified in
`CHANGE-BRIEF.md` before it started, each ending by writing `HANDOFF.md`,
and each beginning by rerunning what the last one listed. **The author's
instruction that started each run is quoted verbatim at the head of its
revision**, so the specification and the record cannot drift apart.

The suite is **4,605 assertions across 33 suites, 0 failures** at 60 fps,
with sixteen of them also run at 30 and 144. A clean clone of this tag
imports with **zero errors** and `git status --short` **empty**, and
Assignment 9's teaching package still passes on `teach/solution` and fails
**on an assertion** on `teach/starter`.

The single most useful thing in the project is not in the test counts. It is
that **five of the faults that mattered were found by playing and none of
them by a check** — most sharply on 2026-12-14, when four floors shipped
with 82 passing assertions about them and three of those floors contained
ledges that were simply impossible to get past. What came out of it is
`audit_jump_reach.gd`, which measures the jump instead of deriving it, and
`test_floors.gd` section J, which walks the player across every floor for
real.

**Known limitations:**

- **Neither film is a complete walkthrough, and the first one says so on
  screen.** The walkthrough shows 25 of the game's 85 built features; the
  author was told the full set would run well over half an hour and chose
  the scope. The GDD film covers all eleven sections of the design document
  and quotes nine passages exactly, but it is not a reading of the whole
  document.
- **Neither film contains a human playtest.** Every frame of gameplay in
  both is driven by `godot/tests/capture_walkthrough.gd` through the
  project's own input map. The author's own launch-to-ending session is
  recorded in `TEST-REPORT.md` in his words and stated as his in the GDD
  film's verdict; it is not footage.
- **Every gameplay beat in both films is inset in a card rather than
  full-frame.** This game's darkest floor differs from its sky by 16 in the
  largest channel, against the quality gate's threshold of 28, so a
  full-frame capture measures underfilled however it is framed. The two
  honest options were to brighten the capture, which would misreport what
  the engine drew, or to frame it. Nothing is cropped, brightened, retimed
  or re-ordered.
- **There is no exported build.** The claim is source-ready and the evidence
  is a kept failure.
- **Twenty-one of the design document's 108 features were never built.**
  `GDD.md` §0.2 names the five that matter: the three-hit combo on hold, MP
  and magic that costs it, the four signature weapons the predecessors were
  meant to hand over, floor two's sinking ground, and the music that grows
  with the hall. None is claimed at partial credit.
- **Gold buys nothing.** It is earned, counted, zeroed on death and saved,
  and no one in the hall takes it.
- **No single launch-to-ending session is recorded**, and `TUNING.md` holds
  the author's verdicts only through 2026-11-23.
- **A screen reader was never tried**, and there is **no gamepad support**
  although `GDD.md` §10 names one.
- **`test_keyboard.gd` prints no check count** and has not since before this
  assignment — it preloads a `walker-ninja` file that never existed here.
- **`godot --headless --import` warns of a UID duplicate** between two A6
  preview scenes, which are out of scope for an agent and excluded from the
  export.
---

# Assignment 9 — Teach One Game-AI Technique

**Assignment:** Assignment 9 - Teach One Game-AI Technique: Explain, Show, Try

**Student:** Tiantong Zhang · zhang.tiant@northeastern.edu · GitHub `TiantongZhang1`

**Project name:** The Lost

**GitHub repository URL:**
<https://github.com/TiantongZhang1/walker-the-lost-TiantongZhang>

**Git tag and submitted commit SHA:** tag **`a9`**. A commit cannot carry
its own SHA; it is in the Canvas note and recoverable with
`git rev-list -n 1 a9`.

**Game-source revision shown in the film:** **`b1c08cf`**. Every code panel,
every capture and every figure in the film is taken at it, and
**`git diff b1c08cf..a9 -- godot teach` prints nothing** — commits after it
add film documentation, film scripts and the reel only. The revision is
read out of git by `scripts/compose_teach_evidence.py` and printed on the
film's own closing card, so the film states it rather than this file
asserting it alone.

**Godot version, renderer, and operating system:** Godot
**4.7.2.stable.official** `ed1daf0bf`, **Forward+** (Vulkan 1.4.357),
Windows 11, RTX 5080 Laptop. Physics tick **60** —
`physics_ticks_per_second` is unset, so the engine default.

**Technique, and where it works in the game:**
**A behaviour tree, written from scratch in GDScript.** Godot 4.7.2 ships
none: `ClassDB` was probed on 2026-11-28 for `BehaviorTree`,
`BehaviourTree`, `BTNode`, `BTComposite`, `Blackboard` and `StateMachine`,
and `ClassDB.get_class_list()` swept for any name containing *behavi*,
*blackboard* or *btnode* — all empty, output in `CHANGE-BRIEF.md` §1.

Six files, `godot/features/enemy/bt/`, about 56 lines of tree in total, and
none of them knows this game exists. They decide **the room's first enemy**
(`godot/features/enemy/guard.gd`), which replaces nothing — before this
assignment the room had no enemy at all and the player's measured 0.133 s
hitbox had never touched anything. The root Selector's three children are
`survive` (a live trap ahead → step clear), `fight` (player in the facing
cone → close and strike) and `Patrol`, and **that child order is the
guard's entire priority system**; the word *priority* appears in no
executable line of the file.

It decides on **every 6th physics frame — 0.100 s**, counted in frames and
not in accumulated delta, because an accumulator drifts and a drifting
decision interval makes a seeded run stop being reproducible. Movement
applies every frame from the last decision. The debug visualization is
toggled by the input action `toggle_ai_debug`, bound to **F10**, and draws
the deciding leaf and its status, the sight cone, the trap lookahead box and
the strike window — all of it read out of the guard's own `bt_trace`, which
is why deleting the overlay changes nothing about the guard.

**Learner (target audience):** A **Godot 4 programmer who can write
GDScript and has never written game AI**. Loops, signals, the scene tree and
`_physics_process` are assumed; every AI idea is not. `CHANGE-BRIEF.md` §2
has the full table of what is assumed and what is not. The two teaching
projects open on their own and never mention *The Lost*, because a teaching
package that requires the author's game is a teaching package for one
person.

**Exercises and their checks (starter: all FAIL; solution: all PASS):**

| Exercise | Objective | Check | Starter | Solution |
|---|---|---|---|---|
| **E1** — what a composite does with its children's statuses | LO1 | `test_e1_composites.gd` | **5 checks, 4 failures** | **5 checks, 0 failures** |
| **E2** — a condition reads, and only reads | LO2 | `test_e2_condition.gd` | **4 checks, 1 failure** | **4 checks, 0 failures** |
| **E3** — where a branch sits is a design decision | LO3 | `test_e3_priority.gd` | **4 checks, 1 failure** | **4 checks, 0 failures** |

**Every starter failure is on an assertion.** `grep -c "SCRIPT ERROR"` is
**0** in all three starter logs; a crash would teach a learner only that the
starter is broken. The six recorded runs are in `evidence/a9/e{1,2,3}-{starter,solution}.txt`
and the wrapper's own logs in `logs/`. `scripts/build_teach_projects.py`
generates both projects from one source and asserts with `filecmp` that the
checks are **byte-identical**, because an exercise whose check differs
between the two projects is not an exercise.

LO4 — reading a decision off the debug view — deliberately has **no check**.
Whether a person looking at a screen can tell which branch ran is not a
property of any file.

**Measured cost per agent, at how many agents, on what machine:**
**0.0070 – 0.0087 ms per agent per decision tick at 8 agents**, against a
**0.1000 ms** budget — twelve times under at the worst reading. Six runs in
six fresh processes, empty-scene control, 60 warm-up frames, 300 timed
frames, debug view off, on an RTX 5080 Laptop / Windows 11. 400 decision
ticks per run, which is 8 × 300 ÷ 6 exactly, so all eight agents are on the
1-in-6 clock and none drifted. Output: `evidence/a9/cost.txt`.

> **The range is the figure, not the best number in it.** Three of those six
> runs were taken after a change that can only have cost time, and they came
> out *faster*. The run-to-run spread is wider than the change, and the
> empty-scene control alone moved 100.7 to 135.8 µs across the six — more
> than the whole guard cost it is subtracted from. It is wall time around
> `process_frame` with and without the guards, so it includes their movement
> and their area updates: an over-estimate of the tree.

**Tryout (who, date, which exercise; or "none, effectiveness labelled
predicted"):**
**None. Every effectiveness claim in this submission is labelled as
predicted.** No person has worked through `teach/TUTORIAL.md` or any
exercise. `teach/REPORT.md` says so in its framing box, in its §3 heading,
in all four predicted-challenge rows, in its tryout section, in its closing
paragraph and in `teach/README.md`, and the film's Verdict beat says it
aloud. The cost is stated rather than softened: **nothing in this package is
evidence that it teaches.** The three checks establish that a learner's code
can be made to pass them; they do not establish that an explanation landed.

**Final film URL and filename:** `TheLostGameAI_TiantongZhang.mp4`
(`youtube/claude-liam-walker-the-lost-teach-gameai/exports/landscape/claude-liam-walker-the-lost-teach-gameai.mp4`),
built with the course's **`godot-waikthrough`** workflow and the **`walker`**
modifier, 3840 × 2160, 30 fps. **11:04.83** (664.833 s), 19,944 frames, **41.0 MB**, 26 beats.
Explain 2:36, **Show 3:12**, Try 2:49, bookends 2:25 — Show the
longest act, as the assignment asks. Eight code panels, **five of
them the code half of a code-then-result pair**: the tree → patrol,
the clock → the chase, FAILURE → the fall-through, the stub → the
failing check, and the fix → the same check passing. The other three
are the Explain segment, where the result is the next idea rather
than a behaviour.

URL: <https://northeastern-my.sharepoint.com/:v:/g/personal/zhang_tiant_northeastern_edu/IQBKVT0PYRcsRZDhS2gsI-ELAVjjoSeWCfm0Ina9DqtkdmA?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=8GcoxB>

Folder (film + `CHECKSUM-a9.txt`): <https://northeastern-my.sharepoint.com/:f:/g/personal/zhang_tiant_northeastern_edu/IgDHgQ0R7sLJTr02MgVq327vAQBkZWJTQbZtVEsDHau3ajw?e=jYQ8eL>

Northeastern OneDrive; Microsoft sign-in required. The same folder
carries Assignments 5 through 8's films.

The file is **not in this repository** — `.gitignore` keeps MP4s out — so
the SHA-256 below is how a reviewer checks the download is the film this tag
describes. **Download it; do not hash the web preview.** OneDrive's preview
re-encodes and the hash will not match what the preview plays. A
`CHECKSUM.txt` carrying the same figures sits beside the film.

**Final film SHA-256:**

```
928b3ecd1fc68b4cf40b7ebbbc936cc632ad6d23a373961274c1e000bc8e1f5b
```

**Summary of my work:**

`CHANGE-BRIEF.md` was replaced with this assignment's brief and committed
**before the first build prompt**, with two dated revisions below it
(9.0.1, sight became a facing cone because this room has no interior
geometry to be blocked by; 9.0.2, R6's one named exception for
`player.take_damage()`). Both are revisions on a committed brief, written
before the thing they govern existed, which is the only reason they are not
corrections.

Then: six behaviour-tree files and the guard; `test_guard_bt.gd`, which
drives the real loop and never calls a decision function — **38 checks, 0
failures**; `cost_behaviour_tree.gd`; a debug overlay on F10; two standalone
teaching projects generated from one source; three exercises with
byte-identical checks; `teach/TUTORIAL.md`, `teach/DEBUGGING.md` and
`teach/REPORT.md`; and an 11-minute Explain → Show → Try film from four 4K
played takes.

**What the author wrote, and what an agent did not touch:** the four
learning objectives (`CHANGE-BRIEF.md` §3), the three exercise designs and
the wording of their failure messages (§6), every explanation in
`teach/TUTORIAL.md`, and every HUMAN verdict including the decision not to
run a tryout. `SOURCES.md` records which sentences are whose, and the film
puts the objectives on screen **verbatim and credited rather than reading
them in a synthetic voice**.

**Six defects of Claude's are recorded in `FRICTIONAL.md`**, and the pattern
in them is the point rather than the count. Four were caught by a check
Claude also wrote. The last two were not caught by any check:

1. `get_tree().current_scene` is null for a scene a test instantiates — the
   whole tree ran blind headlessly while working perfectly in the editor.
2. `Patrol` walked in the direction it faced rather than toward the post.
3. `HoldPosition` held the guard **on** the hazard; the branch was in the
   right place and the action inside it was wrong.
4. Three probes stood inside a trap's detect area, so a check passed while
   measuring nothing.
5. **The guard's strike box never mirrored**, and the debug overlay drew it
   mirrored anyway — the visualization this assignment requires was drawing
   a hitbox that did not exist. Twenty-nine checks had nothing to say
   because every strike assertion pinned `guard.facing = 1` first. Found by
   reading `guard_debug.gd` in order to film it.
6. **The sight cone's outline never mirrored either.** Found by *looking at
   evidence card B12 at 4K*, after 5 was already fixed — and the fix for 5
   had re-broken the overlay for the length of one commit, because
   `guard.gd` and `guard_debug.gd` were briefly mirroring the same offset.

**The inspect-and-revise cycle the assignment asks for is 5 and 6**: a
decision the debug view showed was wrong, found by eye, fixed, and then
asserted. The repair that matters is not either diff — it is that both
geometry decisions came out of `_draw` and became functions
(`cone_arc_angles()`, `strike_rect()`), because *a geometry decision inside
`_draw` is a geometry decision nothing can assert*. Nine checks were added;
the suite went 29 → 38. All four 4K takes — 2899 frames — were recorded
again, because the committed footage showed an overlay that no longer
existed.

Earlier suites at their baseline counts, unchanged: `test_player_clips.gd`
82, `test_swing_clip.gd` 79, `test_player_states.gd` 26, `test_input_map.gd`
17, `test_trap_warning.gd` 22, `test_step_dust_state.gd` 26 at each of 30,
60 and 144. **593 checks at 60 fps, 0 failures** across the repository.

**Known limitations:**

- **No tryout, so every effectiveness claim is predicted.** Stated above and
  in six places in `teach/`. This is the one the assignment prices
  explicitly, and it is not softened anywhere.
- **The player's sword only hits east.** Measured with a throwaway probe:
  `hitbox world dx +10.0` in both facings, guard `3 -> 3` when swung west.
  `Hitbox` is a direct child of `Player` at (10, −4) and nothing mirrors it.
  **Not fixed** — Assignment 7's file is tagged and submitted, and moving a
  gameplay hitbox out of a presentation node needs a named exception in a
  brief that is already committed. The film's take `d` is arranged so that
  it does not depend on the defect: the player approaches from the west and
  swings east.
- **The guard can see through walls**, because the room has no interior
  geometry. Revision 9.0.1 made sight a facing cone for that reason and
  occlusion is the tutorial's closing challenge.
- **One guard in the room**, though the design allows eight and the cost
  script measures eight.
- **No blackboard, no `RUNNING` memory across ticks, and nothing interrupts
  the strike.** The flee branch is the tutorial's second challenge.
- **The cost band is wide and the figure is an over-estimate**, as described
  above.
- **The film names no commercial game.** No talk, postmortem or interview
  about any shipped game's behaviour tree was read, so none is cited and
  none is claimed; the film says that out loud in its Explain segment.
- **`godot/tests/test_keyboard.gd` still does not load.** It preloads a
  `walker-ninja` file that has never existed here, and has been unloadable
  since 2026-10-17. It is excluded from every count above and is not part of
  this assignment.

**Changed games since Assignment 2 (yes/no; if yes, FRICTIONAL.md entry):**
**No.** The game chosen in Assignment 2 is the one built here, in a
repository whose name begins `walker-`, and the tag line `a5 → a6 → a6.1 →
a7 → a8 → a9` is continuous.
