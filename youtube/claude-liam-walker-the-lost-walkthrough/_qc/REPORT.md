# Gate V — QC report, and what the film does not show

## 1. The inventory, counted rather than remembered

`GDD.md` §0.5 is **108 rows**, and §0.4's own tally agrees. Built is every
row except PROPOSED (21), CORRECTED (1 — the renderer row in §0.4, a
documentation fix rather than a feature) and OVERRULED (1), less the one row
carrying two labels: **85 built**. §0.4 defines HUMAN as *"built, and whether
it is any good is a verdict only the author can give"*, so those rows are
built.

Counted per section, which is how the 85 was checked a second way:

| Section | Rows | Built |
|---|---|---|
| §1 Name | 1 | 1 |
| §2 Concept | 6 | 6 |
| §3 Game Flow | 8 | 8 |
| §4 Game Elements / Assets | 19 | 16 |
| §5 Main Characters | 6 | 5 |
| §6 Story | 4 | 4 |
| §7.1–7.2 Goal and Mechanics | 10 | 8 |
| §7.3 Abilities and Power-ups | 6 | **2** |
| §7.4 Levels and Challenges | 9 | 7 |
| §7.5 Losing and Restarting | 8 | 7 |
| §7.6 Player Skills | 5 | **2** |
| §8 Graphics and Styling | 6 | 6 |
| §9 Music and Sound | 6 | **3** |
| §10 Technical | 14 | 10 |
| **total** | **108** | **85** |

**The film shows 25 of the 85.** It is a guided tour and it says so twice —
in its first fifteen words and again in the Verdict — and the phrase
*complete walkthrough* appears nowhere in it.

## 2. Built, and not in the film

Sixty rows. The ones a viewer might reasonably expect to have seen:

| Built and not filmed | Where it is |
|---|---|
| The save file's five rules — version read first, validate before assigning, warn and stay playable, temp-file-then-rename, never the real `user://` | `save_file.gd`; `test_save_rules.gd` |
| The three autoloads and the whole menu → hall → floor → hall transition machinery | `game/`; `test_menu.gd`, `test_run_loop.gd` |
| The hit stop — four physics frames of frozen tree on a landed blow, which refuses to fire on the killing blow | `combat_feedback.gd` |
| Step dust, hit burst and dungeon motes — three `GPUParticles2D` drivers | Assignment 6's effect scenes |
| The three shaders: the dungeon surface, the trap's hint bands, the trap warning ramp | `godot/shaders/`, hand-written by the author |
| Health pips over every enemy's head, geometry in `pip_rect()` so it can be asserted | `health_pips.gd`; `test_health_pips.gd` |
| The sight band — acquire 72, release 84, derived from the player's own speed | `guard.gd`; `audit_sight_boundary.gd` |
| The flask, and a flask taken at full health being spent | `test_chest.gd` H |
| Every trap on floors two, three and four, and the buried-trap rule that found a hazard nobody could reach | `floor_spec.gd`; `test_floors.gd` I |
| The second sword upgrade — the cut that throws a blade of air after floor three | `WeaponRack`; `test_upgrade.gd` |
| Four predecessors' names, trades and scripts across sixteen roster states — 266 lines, scanned for digits | `dialogue_lines.gd`; `test_dialogue.gd` A |
| The Windows export preset, an inspected `--export-pack` and a kept `--export-release` error | `export_presets.cfg`; `TEST-REPORT.md` |

Nothing above was relabelled `planned` to make a checker pass.
`coverage.json`'s three `planned` rows are the three things that are **not
built**: floor two's sinking ground, per-floor music, and a merchant who
sells anything.

## 3. The film's own numbers

| | |
|---|---|
| Beats | 30 — four bookends, twenty-five SHOW, one regular outro |
| Length | 7 min 18 s |
| Gameplay at 1.0× | 295.9 s, 68% of the film |
| Labelled final-frame hold | 39.9 s, **9%** |
| Retimed, slowed or sped-up gameplay | **none** |
| Silence under gameplay | 26.2 s, in five stretches, none over 7 s |
| Captures | 14, every one native 3840 × 2160 |
| Evidence intervals | 25, of which 23 resolve to a key press in the take's own input log |

## 4. Gate V — visual QC

*(filled in after the final render)*
