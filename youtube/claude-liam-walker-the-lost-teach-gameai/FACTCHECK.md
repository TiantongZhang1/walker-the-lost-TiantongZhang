# FACTCHECK.md — every claim the narration makes, checked

Each row is a sentence a viewer hears. **MEASURED** means a run produced the
number and the run's output is in the repository. **SOURCE** means the claim
is about how a file is written and the file is on screen while it is said.
**REASONING** means it is an argument, not a measurement, and is said as
one. **PREDICTED** means nobody has checked it and the film says so.

| Beat | Claim | Kind | Behind it |
|---|---|---|---|
| B00 | "The prompt on screen is a reconstruction. It was never sent." | SOURCE | True by construction; the card also carries the label for its whole duration |
| B01 | One room, 640 × 360 | SOURCE | `godot/project.godot:14` `:19` |
| B01 | Three spike traps that warn for 0.40 s | SOURCE | `spike_trap.gd` `WARN_SECONDS`; `main.tscn` has three instances |
| B01 | Guard 16 px wide | SOURCE | `tools/make_guard_sprite.py` `W, H = 16, 28` |
| B01 | Six files, none of which knows the game exists | SOURCE | `godot/features/enemy/bt/` holds six `.gd` and none of them references a game class, scene or preload. `grep` does hit `Player` twice — in `bt_action.gd:10` and `bt_condition.gd:8`, both **comments** naming the guard's own leaf names (`MoveToPlayer`, `PlayerInSight`) to illustrate a status. Checked rather than assumed, because the first version of this row said "none names Player" and that was false as written |
| B01 | 38 checks, 0 failures | MEASURED | `./scripts/run-test.sh test_guard_bt.gd 60` |
| B01 | One guard, not eight | SOURCE | `main.tscn` instances one `Guard` |
| B01 | It can see through walls | REASONING | The room has no interior geometry; revision 9.0.1 states this and made sight a cone for it |
| B01 | The tutorial has never been put in front of a learner | MEASURED, in the negative | No tryout was run; `teach/REPORT.md` §3 |
| B01A | Priority is the child order; branches compose; re-entry is free; three return values | SOURCE | `bt_selector.gd`, `bt_node.gd`, both on screen earlier in the film |
| B01A | "No commercial game's AI is named in this film. No talk, postmortem or interview was read." | SOURCE, in the negative | True by construction, and the assignment's own fallback: *"Otherwise, say it's your own reading of the game."* `SOURCES.md` |
| B01B | A Godot 4 programmer who has never written game AI | SOURCE | `CHANGE-BRIEF.md` §2 |
| B01B | The four objectives, verbatim | SOURCE | Parsed out of `CHANGE-BRIEF.md` §3 by `compose_teach_evidence.py` at build time. The script stops if the table no longer yields exactly four |
| B01B | Three of the four name their own verification; the fourth has no check | SOURCE | The three clauses are in the objectives themselves; LO4's Check column is "human only" |
| B02 | SUCCESS / FAILURE / RUNNING and nothing else | SOURCE | `bt_node.gd:30`, on screen |
| B02 | Godot 4.7.2 ships none of this | MEASURED | `ClassDB` probe, 2026-11-28, output in `CHANGE-BRIEF.md` §1 |
| B03 | A Sequence stops at the first child that is not SUCCESS | SOURCE | `bt_sequence.gd:18-23`, on screen |
| B04 | A Selector stops at the first child that is not FAILURE | SOURCE | `bt_selector.gd:14-19`, on screen |
| B04 | The order of its children is the priority, and nothing else encodes it | SOURCE | `guard.gd` contains no priority field, weight or score; `grep -i priority godot/features/enemy/guard.gd` finds only comments |
| B05 | `survive` is the root Selector's first child | SOURCE | `guard.gd:113`, on screen |
| B06 | F10, the same key a player presses | SOURCE | `project.godot` binds `toggle_ai_debug` to physical keycode 4194341; `README.md` lists it |
| B06 | Patrol is the root Selector's last child | SOURCE | `guard.gd:127`, and B05's panel |
| B07 | 121 decisions in 12 seconds | MEASURED | `capture/logs/take-p-inputs.jsonl`, 121 rows over 11.95 s |
| B07 | Posts at 128 and 240 | SOURCE | `guard.gd` `POST_WEST`, `POST_EAST` |
| B07 | Every 6th physics frame, a tenth of a second | SOURCE | `guard.gd` `DECISION_FRAMES := 6`; physics tick 60 |
| B07 | An accumulator drifts and that would cost R8 | REASONING | Stated as an argument; `CHANGE-BRIEF.md` §9 makes the same one |
| B07 | Delete the debug node and the guard behaves identically | SOURCE | `guard_debug.gd` writes nothing; `test_guard_bt.gd` runs with it present and asserts only the guard |
| B09 | The cone is 72 px and only on the facing side | SOURCE | `guard.gd` `SIGHT_PX`, `_player_in_sight` |
| B09 | The strike box is open for six frames | SOURCE | `STRIKE_ACTIVE := 0.100` at 60 |
| B09 | SUCCESS and RUNNING are interchangeable **in this tree** | REASONING | Every `BTAction` in `_build_tree()` is the last child of its Sequence. Stated with "in this tree", because it is not true of behaviour trees in general |
| B09 | Strike returns FAILURE during the 0.800 s cooldown | SOURCE | `guard.gd:326`, on screen |
| B11 | The guard is chasing, the player taps the detect area, the label changes | MEASURED | `capture/logs/take-k-inputs.jsonl` ticks 16 and 17; card B12 |
| B12 | The hold is 0.58 s | SOURCE | `spike_trap.gd` 0.40 + 0.18 |
| B12 | On tick 17 `PlayerInSight` is absent, not false | MEASURED | The log row's `sight` is −1, the probe's value for "not in `bt_status`" |
| B12 | 56.8 px away, on the side the guard faces | MEASURED | Same two rows; 232.8 − 176.0, facing −1 |
| B13 | Assignment 7's sword had never touched anything | SOURCE | A7's own `BUILD-PROMPT.md`: "The hitbox hits nothing. This room has no enemy." |
| B13 | The tick counter stops | MEASURED | 0 decisions in the 166 frames after death, per the take's verdict |
| B14 | 7–9 µs per agent per decision tick, budget 100 µs | MEASURED | `evidence/a9/cost.txt`, six runs, 0.0070–0.0087 ms |
| B14 | An over-estimate of the tree | REASONING | Wall time around `process_frame`, so it includes movement and area updates |
| B14 | The numbers came out lower after the change | MEASURED | And said to be noise, not a result |
| B15 | Both teaching projects are generated from one source | SOURCE | `scripts/build_teach_projects.py` |
| B15 | The checks are byte-identical | MEASURED | `filecmp` assertion inside that script |
| B16 | Four of five red, none a script error | MEASURED | `evidence/a9/e1-starter.txt`; `grep -c "SCRIPT ERROR"` is 0 in all three starter logs |
| B16A | The fix is four lines, and the Selector's is the same with FAILURE for SUCCESS | SOURCE | `teach/solution/bt/bt_sequence.gd` 18–23 and `bt_selector.gd` 14–19, both on screen |
| B16B | The same file, byte for byte | MEASURED | `filecmp` assertion in `scripts/build_teach_projects.py` |
| B16B | 5 checks, 0 failures | MEASURED | `evidence/a9/e1-solution.txt` |
| B17 | 16 decisions where it could see a live hazard, and it chased on all of them | MEASURED | `evidence/a9/e3-starter.txt` |
| B17 | The guard is unhurt, 3 of 3 | MEASURED | Same file, last PASS |
| B17 | An earlier version asserted the consequence and passed | SOURCE | `FRICTIONAL.md`, "Two checks that were wrong about their own subject" |
| B18 | Two defects found today, both on the wrong side of a west-facing guard | MEASURED | `test_guard_bt.gd` section G failed before the fix; `FRICTIONAL.md` has both |
| B18 | The player's sword has the same defect and is not fixed | MEASURED | Throwaway probe, `hitbox world dx +10.0` in both facings |
| B18 | No learner has touched the tutorial | PREDICTED claims labelled | `teach/REPORT.md` §3 |
| B18A | Who wrote what | SOURCE | `SOURCES.md` and `CLAUDE.md`'s Ownership section |
| B18A | The game-source revision shown | MEASURED | `git log -1 --format=%h -- godot teach`, run by the card's own builder. The submission's check is that `git diff <rev>..a9 -- godot teach` prints nothing |
| B19 | The challenge, and the command that runs it | SOURCE | `teach/starter` exists, and `GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e3_priority.gd 60` is the command `teach/TUTORIAL.md` gives |

## One correction this document already forced

**B01 and B18 said "32 checks".** They were written when the suite had 32,
and the two overlay assertions added later took it to 38. The film would
have under-reported its own evidence — a harmless direction to be wrong in,
and still wrong. Caught by building this table rather than by watching the
film.

> This is the same shape as Assignment 7's correction, which was a figure
> in the narration copied out of a brief rather than computed. **A number in
> narration goes stale silently**, because the narration is the one artefact
> no checker reads.

## What this document cannot do

It checks that each sentence is supported. It does not check that the
sentences add up to a fair picture, that the inventory in `coverage.json` is
complete, or that the explanation is any good. The first two are
`_qc/REPORT.md`'s; the third is the tryout nobody ran, and the film says so
out loud in its Verdict.
