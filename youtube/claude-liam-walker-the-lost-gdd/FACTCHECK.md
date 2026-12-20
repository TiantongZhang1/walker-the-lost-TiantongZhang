# FACTCHECK.md — every claim the narration makes, checked

Each row is a sentence a viewer hears. Where two sentences make one claim
they share a row; no claim is omitted.

- **MEASURED** — a run produced the number and the run's output is in the
  repository.
- **SOURCE** — the claim is about how a file is written.
- **QUOTED** — the claim is the document's own words, read out of `GDD.md` at
  build time and checked byte for byte by `./art godot-gdd --check`.
- **SHOWN** — the claim is about what is happening in the footage.
- **REASONING** — an argument rather than a measurement, and said as one.
- **THE AUTHOR'S** — a verdict only the author can give, and quoted as his.
- **NOT CLAIMED** — a thing the film deliberately does not say.

| Beat | Claim | Kind | Behind it |
|---|---|---|---|
| B00 | "The prompt on screen is a reconstruction. It was never sent." | SOURCE | True by construction. The card carries the label for its whole duration, and the sentence is said before a viewer can finish reading the card |
| B00 | a side-view dungeon crawler; four adventurers went down before you | SOURCE | `GDD.md` §2; `DialogueLines.PREDECESSOR_NAMES` holds four |
| B00 | "the miasma corrupted them rather than killing them" | QUOTED in substance | `GDD.md` §6; `guard.gd::_purify()` is the mechanic |
| B00 | "you cure the boss instead of killing it" | SOURCE | `is_boss` decides `_purify()` against `fell`; `test_boss_room.gd` C |
| B00 | "The document is dated the seventeenth of October." | SOURCE | `GDD.md`'s own date; `gdd-evidence.json` → `document.version_note` |
| B00 | "The game was finished yesterday." | SOURCE | the last gameplay commit is 2026-12-19; this film is built 2026-12-20 |
| B01 | "a hundred and eight numbered features and eighty-five of them are built" | MEASURED | `python -X utf8 scripts/build_gdd_beat_sheet.py --count`. 108 rows − 21 PROPOSED − 1 CORRECTED − 1 OVERRULED = 85, cross-checked against TESTED + IMPLEMENTED + CHANGED + HUMAN less the one row carrying two labels. The command exits nonzero if the two disagree |
| B01 | "Twenty-one were never built at all" | MEASURED | the PROPOSED count, same command |
| B01 | "the document names five of those itself" | SOURCE | `GDD.md` §0.2, a table of five |
| B01 | "One sentence in it was overruled by the author, in writing" | SOURCE | `GDD.md` §0.3; the author's words are quoted in `CHANGE-BRIEF.md` §9.0.11, dated 2026-12-11 |
| B01 | "One row in it was simply wrong for two months." | SOURCE | `GDD.md` §0.4; `godot/project.godot:15` has said `Forward+` since the first commit |
| B01 | "This film is the document read back to itself." | REASONING | the film's own thesis, said as one |
| B02 | the two tag systems, quoted | QUOTED | `GDD.md` lines 20–23, verbatim, checked by the ledger |
| B02 | "Decided or proposal says who chose it… a proposal can be overruled" | SOURCE | the convention is stated in the document and used in `CHANGE-BRIEF.md` since A5 |
| B02 | twenty-one never built, one overruled, one a correction, "which leaves eighty-five built" | MEASURED | `--count`, both derivations |
| B02 | 56 checked, 17 built differently, 8 with no check on that sentence, 5 left to the author | MEASURED | the document's own labels, tallied |
| B02 | "Those four add to eighty-six, because one row is counted twice" | MEASURED | §7.6's *Roll timing* is TESTED as a mechanic and HUMAN as a skill. `--count` prints the row |
| B02 | "an earlier cut of this project's other film said eighty of a hundred and twenty-two, and both halves were wrong" | SOURCE | recorded in the walkthrough reel's `FACTCHECK.md` |
| B03 | "The title names the bosses and not the player" | SOURCE | `GDD.md` §1 |
| B03 | "you cure them, you do not kill them… the one idea in this document that is not generic" | QUOTED + REASONING | §2 is the document's; *not generic* is the film's judgement and is said as one |
| B03 | "At zero health the boss does not die." | SHOWN + SOURCE | take e, 24.0–38.5 s; `guard.gd::_purify()`; `test_boss_room.gd` C |
| B03 | "the music stops on the frame the hit lands" | SHOWN | audible in the clip. §9 of the document asks for it by name |
| B03 | "Section six calls the miasma something that corrupts rather than kills." | SOURCE | `GDD.md` §6 |
| B04 | "two progress bars and only one of them is in the interface" | QUOTED in substance | `GDD.md` §2, `[decided]` twice |
| B04 | "Four places are reserved from the first launch" | SHOWN | take b, 0.1–10.5 s: one coloured figure, three grey outlines |
| B04 | "nothing in it prints a count" | SOURCE + SHOWN | `test_dialogue.gd` A asks all seven speakers in all sixteen roster states — 266 lines — and fails on a digit; section H scans every `Label` with each conversation open |
| B04 | "two hundred and sixty-six lines" | MEASURED | the count the suite itself prints |
| B05 | the flow chart's own line, quoted | QUOTED | `GDD.md` lines 340–341 |
| B05 | "Three of its rows were built differently, and the document's own status table says so." | SOURCE | the CHANGED rows in §0.5 under §3 |
| B05 | "The descent gate is the roster rather than a key you hold." | SOURCE | the floor you are on is `rescued.size()`; no save field holds a key. `CHANGE-BRIEF.md` §9.0.14 |
| B05 | "the locked boss door is an unlocked arch" | SOURCE + SHOWN | `floor_spec.gd`'s `boss_room_from`; shown in B06 |
| B05 | "the purified boss does not walk out, because there is nowhere yet for him to walk to" | SOURCE | `CHANGE-BRIEF.md` §9.0.7, §9.0.10 |
| B05 | "fifteen to twenty-five minutes a floor… nobody has ever measured it" | NOT CLAIMED, stated as unmeasured | no test asserts it and no human has timed a floor. The only number the save holds is `best_guard_clear_s`, which times a boss fight |
| B06 | "a floor is an approach with small monsters on it, then an arch, then the arena" | SHOWN | take e, 8.0–24.0 s |
| B06 | "The arch has no lock. Nothing is spent to pass it and nothing refuses you." | SOURCE + SHOWN | no key check anywhere in the arch's code; the footage walks through it |
| B06 | "carved out of the nineteen hundred and twenty pixels the room has always been" | SOURCE | `CHANGE-BRIEF.md` §9.0.18 — no collision shape, camera limit or wall moved |
| B06 | "a single float on the floor's resource decides where it starts" | SOURCE | `FloorSpec.boss_room_from` |
| B06 | "The three floors that leave that float at zero get no arch, no arena and no minions at all." | SOURCE | asserted by `test_boss_room.gd` A as a rule over all four floors. **Note:** by the finished game all four floors have arenas; the sentence describes the rule, which is what the suite checks |
| B07 | the build list, quoted | QUOTED | `GDD.md` lines 362–368 |
| B07 | "The chest is there and its contents eject into the room" | SOURCE + SHOWN | `godot/features/chest/`; shown in B12 |
| B07 | "the player never opens a menu to take them" | SOURCE | there is no array of held items anywhere in the chest's code; §7.2 is `[decided]` |
| B07 | "The keys are there, one per floor." | SOURCE | four `FloorSpec` resources, four keys |
| B07 | "there is no MP anywhere in this project except three comments explaining its absence" | SOURCE | a repository-wide search for `MP`/`mana` finds comments only |
| B07 | "There is no tile map in this game at all." | SOURCE | no `TileMap` node in any scene; `room_backdrop.gd` draws four palettes and four light directions in code |
| B08 | the four signature techniques, quoted | QUOTED | `GDD.md` lines 391–394 |
| B08 | "it is marked decided, and none of it was built" | SOURCE | the row's label in §0.5 is PROPOSED |
| B08 | "This is the strongest sentence in the document" | REASONING | the film's judgement, labelled as one in `RIFF.md` |
| B08 | "the smith's sword, a staff that swaps with it for free, and two reforges" | SOURCE | `WeaponRack`'s three `.tres`; `test_weapon.gd` C, D; `test_upgrade.gd` A, C |
| B08 | "Oren, Vashti, Calder and Isolde are Claude's invention, flagged as such" | SOURCE | `DialogueLines.PREDECESSOR_NAMES`, one array, `[proposal]` in `CHANGE-BRIEF.md` §9.0.11 |
| B08 | "the document names nobody" | SOURCE | §6 says *a named predecessor*; §7.4's table names themes |
| B09 | "the fourth floor is a clean white temple and… this is the problem with it" | SOURCE | `GDD.md` §6 and §7.4 |
| B09 | "an even gold wash, no torches, and the only floor of the four whose lit lip is not broken by its own traps" | SOURCE + SHOWN | `floor_04.tres` sets `lip_breaks_at_traps` false; the other three set it true. `lip_gaps()` is the readable form, `CHANGE-BRIEF.md` §9.0.14 |
| B09 | "Its small monsters are the first in the game that shoot back." | SOURCE + SHOWN | floor four is the only floor naming a `minion_volley_scene`; `test_volley.gd` asks all four |
| B09 | "looks safe, and is not" | QUOTED | §7.4's four words |
| B09 | "everybody except the goddess goes up" | SOURCE + SHOWN | `ascension.gd`; `test_ending.gd` A, C, D |
| B10 | the input table's two missing rows, quoted | QUOTED | `GDD.md` lines 451–452 |
| B10 | "Six of the seven inputs in this table are real." | SOURCE | seven actions in the project's input map; `test_input_map.gd` |
| B10 | "one committed swing — eighteen frames, no loop, and it cannot be cancelled, restarted or turned" | MEASURED | `godot/animations/player.tres`; `player.gd::is_locked()`; `test_player_clips.gd` |
| B10 | "That single clip is what every reach number in this project is measured against" | SOURCE | `audit_swing_reach.gd` and `check_sword_reach.py` both read it |
| B10 | "Magic costs MP in this table and MP does not exist, so the staff costs nothing." | SOURCE | the staff's swap and its bolt take no resource |
| B10 | "Three resources became two." | SOURCE | HP and gold exist; MP does not |
| B11 | "no block, no parry, one verb" | SOURCE | `GDD.md` §7.1 and §7.2 |
| B11 | "Three hundred milliseconds committed, invulnerable from fifty to two hundred and fifty" | MEASURED | `player.gd`'s `ROLL_SECONDS`, `IFRAME_FROM`, `IFRAME_TO`; `test_roll.gd` C, E |
| B11 | "exactly twice a guard's strike window" | MEASURED | 0.200 s against `Guard.STRIKE_ACTIVE` 0.100 s |
| B11 | "the invulnerability is not a flag anything checks… the player leaves the collision layer" | SOURCE | `player.gd` writes `collision_layer`; `test_roll.gd` B enumerates every other state |
| B11 | "Here it is against a trap, twice: walked onto, then rolled across." | SHOWN | take n, 0.3–9.6 s. The card prints the keys pressed inside that window from the take's own input log |
| B12 | "Contents eject automatically; the player never opens a menu" | SOURCE + SHOWN | take d, 3.0–20.5 s |
| B12 | "there is no array of held items anywhere in the chest's code" | SOURCE | `godot/features/chest/` |
| B12 | "What the player ends up with is gold and health, two numbers that already existed." | SOURCE | `Run.gold`, `Player.health` |
| B12 | "section seven point five calls carrying four thousand gold down an uncleared floor the real gamble, and gold buys nothing" | SOURCE | §7.5 is the document's; `Run.gold` has no consumer |
| B12 | "the earning half of a loop whose other half was never built" | REASONING | follows from the row above; `CHANGE-BRIEF.md` §9.0.9 says it first |
| B13 | "the blacksmith upgrades weapon damage for gold and the merchant sells flasks. Neither is true now" | SOURCE | `GDD.md` §7.3 against `godot/features/weapon/` |
| B13 | "and the change is the author's" | SOURCE | the author's instruction is quoted in `CHANGE-BRIEF.md` §9.0.26 |
| B13 | "longer after the first floor, a thrown cut after the third" | SOURCE | `WeaponRack.tier_for()`; `test_upgrade.gd` A, C |
| B13 | "wears a mark over his head when one is waiting" | SHOWN | take h, 0.2–14.6 s |
| B13 | "what the roster has EARNED is derived and no field holds it, while what he has HANDED OVER is written to the save" | SOURCE | `tier_for()` against `weapon_tier`; `test_upgrade.gd` G, H |
| B14 | §7.4's challenge curve, quoted | QUOTED | `GDD.md` lines 512–515. **Line 503 — the hazard column's own table row — was rejected**: it carries the floor's Chinese name, the board's typeface has no CJK glyphs, and one row of a table without its header does not read as a quotation |
| B14 | "Two of the four are real." | SOURCE | floor three's verticality and floor four's *looks safe* are built; floor one's water and floor two's sinking ground are not |
| B14 | "its boss sees you from two hundred and eighty pixels" | MEASURED | `floor_03.tres`'s `boss_sight_px`; `test_floors.gd` K asserts the **node's** value, not the resource's |
| B14 | "Floor one's water is drawn and slows nothing." | SOURCE | no movement modifier anywhere in floor one's build |
| B14 | "floor two's sinking ground… was never built… named as absent in nine separate dated revisions" | MEASURED | `awk '/^### 9\.0\./{sec=$2} /sinking ground/{print sec}' CHANGE-BRIEF.md \| sort -u` returns **nine**: §9.0.14, §9.0.17, §9.0.19, §9.0.21, §9.0.22, §9.0.23, §9.0.24, §9.0.25, §9.0.26. The draft said eight and the beat was re-recorded |
| B14 | "floor two is a harder arrangement of floor one's hazards, plus a boss with a second verb" | SOURCE | `floor_02.tres`; `test_volley.gd` |
| B15 | "the author found it in thirty seconds by playing" | SOURCE | `CHANGE-BRIEF.md` §9.0.15 records the report and the date |
| B15 | "three ledges that were walls — too high to jump onto and too low to walk under" | MEASURED | `blocking_ledges()`; the failing run is quoted in §9.0.15 |
| B15 | "eighty-two passing checks had nothing to say about it" | MEASURED | `test_floors.gd` was 82 checks and green at the time |
| B15 | "thirty-nine pixels of step, fifty-eight of level gap" | MEASURED | `godot/tests/audit_jump_reach.gd`, driving the real player |
| B15 | "The arithmetic alone gives thirty-seven and a half, and would have condemned a ledge the game can reach." | MEASURED | `JUMP_VELOCITY²/2·GRAVITY` = 37.56; the body is a 10 × 28 box whose feet catch a lip |
| B16 | "death takes the gold and nothing else — weapons kept, keys kept, purified bosses stay purified, nobody is rescued twice" | SOURCE + SHOWN | `Run.restart()`; `save_rescued` merges and never removes; take m, 21.0–39.6 s |
| B16 | "there is no game-over screen and no run counter" | SOURCE + SHOWN | the card sits over the room rather than loading anything |
| B16 | "it leads with the retry" | SHOWN | `TRY AGAIN` then `TO THE SHRINE`; `test_menu.gd` C |
| B16 | "The two doors it offers are not the two a cleared floor offers." | SOURCE | the CLEARED card offers `TO THE SHRINE` first; `CHANGE-BRIEF.md` §9.0.10 |
| B16 | "the economic pressure this section describes has nothing to buy" | REASONING | follows from B12's row |
| B17 | §7.6's five skills, quoted | QUOTED | `GDD.md` lines 538–539 |
| B17 | "marks all five as proposals offered for correction" | SOURCE | the `[proposal]` tags in §7.6 |
| B17 | "three of the five cannot be practised" | REASONING | there is no combo, no MP and nothing to spend gold on — each established earlier in the film |
| B17 | "whether a player actually learns either is a question no test in this project asks" | NOT CLAIMED | stated as the film's limit, not as a finding |
| B18 | "Cold from above on the flooded floor, orange from below on the lava, raking in from the side here, an even gold wash in the temple" | SOURCE + SHOWN | four `FloorSpec` light directions; `test_floors.gd` E; take j, 2.0–30.0 s |
| B18 | "the document is explicit that no floor number appears on screen" | SOURCE | `GDD.md` §8, `[decided]` |
| B18 | "the hall runs on a fixed camera with no canvas layer at all, and a test counts them and expects zero" | SOURCE | `test_shrine.gd` E |
| B18 | "What a test cannot assert is whether a player can tell the four apart, and that one is the author's to answer." | THE AUTHOR'S | `CHANGE-BRIEF.md` §9.0.14 raised it first, in these terms |
| B19 | "a shrine melody that gains a voice per rescue, ambience made from each floor's own material, separate boss music, and about sixteen sound cues" | SOURCE | `GDD.md` §9 |
| B19 | "What shipped is one music loop for the whole game and four cues." | SOURCE | one `music-loop.ogg`; four cue files |
| B19 | "the boss music stops on the frame the hit lands. Not a fade, not a sting." | SHOWN | audible in take e, 38.5–48.7 s |
| B19 | "No suite covers the audio, so that claim rests on the footage and on reading one file." | NOT CLAIMED | stated as the film's limit |
| B20 | §10's scene and autoload block, quoted | QUOTED | `GDD.md` lines 645–653 |
| B20 | "The renderer row said GL Compatibility… the project has said Forward Plus since its first commit" | SOURCE | `godot/project.godot:15`; `GDD.md` §0.4 records the correction with a visible note |
| B20 | "It still names three autoloads, and there is no autoload section in this project at all" | SOURCE | `godot/project.godot` has no `[autoload]` section |
| B20 | "deliberately, because the save path has to be injectable and an autoload is a global nothing can inject into" | SOURCE | `CHANGE-BRIEF.md` §3 rule 5; `Progress.save_path`, `Shrine.save_path`, `menu.gd`'s `save_path` |
| B20 | "It names an interface with MP and magic and key icons, and none of those exist." | SOURCE | no such scene; the HUD draws `Weapon.icon` and health only |
| B21 | §0.3's overruled proposal, quoted | QUOTED | `GDD.md` lines 66–68 |
| B21 | "A proposal is Claude's and the author may overrule it." | SOURCE | the convention, used since A5 |
| B21 | "On the eleventh of December the author said otherwise, in his own words" | SOURCE | quoted verbatim in `CHANGE-BRIEF.md` §9.0.11 |
| B21 | "four floors shipped from one scene and four resources" | SOURCE | `main.tscn` plus four `FloorSpec`; `test_floors.gd` B, E |
| B21 | "floor two's own hazard, music per floor, and a merchant with anything to sell" | SOURCE | all three named as unbuilt in §9 of the brief |
| B22 | "sixteen things that would exist", under "nothing in this list has been started" | QUOTED | `pitch/PROJECT-BRIEF.md` §B, the author's Assignment 8 pitch |
| B22 | "predicted six of them delivered or changed and ten dropped" | SOURCE | `CHANGE-BRIEF.md` §5's prose line, committed 2026-11-28 |
| B22 | "fifteen delivered, one changed, and none dropped" | MEASURED | the row-by-row table in `README.md`, sixteen rows each carrying its evidence |
| B22 | "Four of those ten dropped reasons did not survive being read back" | SOURCE | rows 9, 13 and 14 of that table, plus §5's own summary line; `CHANGE-BRIEF.md` §§9.0.8, 9.0.9, 9.0.10 |
| B22 | "the summary line could not add up its own table" | MEASURED | §5's prose says six and ten; its rows are six delivered, two changed, eight dropped |
| B23 | "four bosses and fifteen minions with three verbs in three distance bands that do not overlap" | SOURCE | `guard.gd`'s `engage` Selector; `test_floors.gd` K, `test_volley.gd`, `test_pillar.gd` |
| B23 | "fifty-three checks, unedited across all four runs that added a verb to it" | MEASURED | `test_guard_bt.gd`; `git diff --stat` on it prints nothing across §§9.0.19-9.0.22 |
| B23 | "committed a month before there was a save file to write them about" | SOURCE | `CHANGE-BRIEF.md` §3, in commit `a4b450d`, 2026-11-28 |
| B23 | "read version first, never overwrite a newer file, validate the whole file before touching live state" | SOURCE | §3's five rules; `test_save_rules.gd` |
| B23 | "the state claimed is source-ready" | SOURCE | `SUBMISSION.md`; the evidence table in `README.md` |
| B23 | "The pack exports, three hundred and twenty-six entries." | MEASURED | `evidence/a10/export-pack-listing.txt` |
| B23 | "The release does not, because the templates are not installed, and that failure is kept as the evidence" | MEASURED | `evidence/a10/export-release.log`, kept verbatim |
| B24 | "a hundred and eight rows, traced each one to a file" | SOURCE | `GDD.md` §0.5's Evidence column |
| B24 | "four thousand six hundred and five headless assertions across thirty-three suites" | MEASURED | the sweep recorded in `TEST-REPORT.md` |
| B24 | "Every section of this document is covered by a narrated beat" | MEASURED | `./art godot-gdd --check`: 11 of 11, zero exclusions |
| B24 | "every quotation you saw was read out of the file at build time rather than typed" | SOURCE | `scripts/build_gdd_beat_sheet.py` holds line ranges only; the checker compares three copies byte for byte |
| B24 | "The author has played the finished game from launch to ending and says it holds up" | THE AUTHOR'S | said by the author on 2026-12-20, recorded in `PROMPTS.md` §3 in his own words. **The film does not elaborate on it**, because a verdict Claude elaborates is a verdict Claude wrote |
| B24 | "nobody has timed a floor against the document's fifteen to twenty-five minutes, no screen reader has ever been tried, and there is no gamepad" | NOT CLAIMED ×3 | no timing exists; no assistive-technology pass has been run; no joypad event is bound to any action in `godot/project.godot` |
| B25 | PA - "eighty-two passing checks about four floors, and three of those floors could not be crossed" | SOURCE | `FRICTIONAL.md`'s PA section, the author's own; `CHANGE-BRIEF.md` §9.0.15; commit `52912ff` |
| B25 | PF - "the save rules, written and committed before any save code existed" | SOURCE | `FRICTIONAL.md`'s PF section; commit `a4b450d` |
| B25 | TO - "twenty-five agent runs, each ending by writing the handoff file and each starting by rerunning what it listed" | SOURCE | `FRICTIONAL.md`'s TO section; `HANDOFF.md` runs from **Run 1** to **Run 25**, the entry this film's own build is written in (28 headings in all: Run 4 was never written, and runs 14 and 16 each carry lettered continuations) |
| B25 | IJ - "a line of dialogue may react to who is home and may never report how many" | SOURCE | `FRICTIONAL.md`'s IJ section; `test_dialogue.gd` A scans 266 lines for a digit; commit `366e0df` |
| B25 | EI - "the Blender layer that a green check covered for two months while no scene the game reaches had it in" | SOURCE | `FRICTIONAL.md`'s EI section; `test_menu.gd` F; commit `454533d` |
| B25 | "The author specified and judged. The models built." | THE AUTHOR'S | `SOURCES.md`'s labor-separation section, in the author's own framing. **Every moment in this beat is read off `FRICTIONAL.md` and none of it is new** |
| B26 | "five hypotheses… three of them rest on systems that do not exist" | REASONING | restates B17 |
| B26 | "not a test that the roll has i-frames, which this project already has" | SOURCE | `test_roll.gd` C, E |
| B26 | "I'm Liam, in for Bear." | SOURCE | the house bookend |
| B27 | — | NOT CLAIMED | the locked outro. No narration, `audio_policy: silence` |

## Three things on the cards rather than in the narration, checked here

| | Kind | Behind it |
|---|---|---|
| The *what to watch* list on every footage card | REASONING | **Authored, in order, and printed with no times.** The beat sheet's `at` is a fraction of the window; when the windows were widened those fractions rescaled without anybody re-watching. Printing them as seconds would be a measurement this reel has not taken, so the card claims the **order** and nothing else |
| The key counts on every footage card | MEASURED | read out of that take's own `-inputs.jsonl`, counting key-DOWN events **inside the window the viewer is watching** — not the take's totals. A `@`-prefixed row is an action pushed as an `InputEventAction` because the driver could not reach it through `Input.parse_input_event` |
| The card reveals on the ten boards | REASONING | a **proportional estimate** from the phrase's word index times the beat's measured length. `mp3/timings.json` holds one duration per beat, not one per word, so there is no word timing to bind to. Said here rather than implied |

## What this file cannot do

It checks sentences against files. It cannot tell you whether eleven
sections in twelve minutes is followable, whether the nine quotations are the
nine worth quoting, or whether this film's reading of §5 is the author's
reading. Those are in `RIFF.md` as judgements, and in the end they are his.
