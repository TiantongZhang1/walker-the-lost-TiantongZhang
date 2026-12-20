# FACTCHECK.md — every claim the narration makes, checked

Each row is a sentence a viewer hears.

- **MEASURED** — a run produced the number and the run's output is in the
  repository.
- **SOURCE** — the claim is about how a file is written, and the behaviour
  that file produces is on screen while it is said.
- **SHOWN** — the claim is about what is happening in the footage, and the
  footage is the evidence.
- **REASONING** — an argument rather than a measurement, and said as one.
- **NOT CLAIMED** — a thing the film deliberately does not say.

| Beat | Claim | Kind | Behind it |
|---|---|---|---|
| B00 | "The prompt on screen is a reconstruction. It was never sent." | SOURCE | True by construction. The card also carries the label for its whole duration, and the sentence is said before a viewer can finish reading the card |
| B00 | A side-view dungeon crawler in Godot 4, four floors, four bosses | SOURCE | `godot/project.godot:15`; `godot/features/floor/floor_0{1,2,3,4}.tres` |
| B00 | "bosses you cure rather than kill" | SOURCE | `guard.gd`'s `_purify()` against `fell`; `is_boss` decides which |
| B00 | "a guided tour of twenty-five features… not the complete walkthrough" | SOURCE | `coverage.json` holds 25 `implemented` features. The phrase *complete walkthrough* appears nowhere in the film |
| B01 | One room scene and four floor resources | SOURCE | `godot/game/main.tscn` plus four `FloorSpec` `.tres`; `CHANGE-BRIEF.md` §9.0.14 |
| B01 | 85 of the GDD's 108 features are built | MEASURED | Counted off the table rather than remembered. `GDD.md` §0.5 holds **108** rows and §0.4's own tally agrees: TESTED 56 (one of them TESTED as a mechanic and HUMAN as a skill), PROPOSED 21, CHANGED 17, IMPLEMENTED 8, HUMAN 5, CORRECTED 1, OVERRULED 1. Built is everything except PROPOSED (21), CORRECTED (1 — the renderer row in §0.4, a documentation fix rather than a feature) and OVERRULED (1), **less the one row counted under two labels**: 108 − 23 = **85**. **HUMAN counts as built**, because §0.4 defines it that way in those words: *built, and whether it is any good is a verdict only the author can give*. An earlier draft of this film said *80 of 122* and both halves were wrong — 122 was a number nobody had recounted, and 80 dropped the HUMAN rows that the document's own legend calls built |
| B01 | floor two's sinking ground was never built | SOURCE, in the negative | Named as unbuilt in `CHANGE-BRIEF.md` §9.0.14, §9.0.17, §9.0.19 and §9.0.21; `coverage.json` lists it `planned` with that reason |
| B01 | the music is one loop | SOURCE | one `music-loop.ogg`; §9's per-floor music is not built |
| B01 | the merchant sells nothing | SOURCE | the upgrade is free; `Run.gold` has no consumer |
| B02 | The title screen takes a keyboard and nothing else | SHOWN | take a drives DOWN, DOWN, UP, ENTER and ESC through the project's input map; no pointer event is sent |
| B02 | "fourteen point nine three seconds — came off disk" | MEASURED | the menu reads `user://the_lost_save.json`, the author's real save, written by a run he played on 2026-12-11. Take a loads `menu.tscn` with no injected path, so what is on screen is that file |
| B03 | NEW GAME asks before it erases | SHOWN | ENTER at 4.00 s turns the button into the question; ESC at 5.65 s backs out. §9.0.13 is the design, and its check *THE FILE IS UNTOUCHED BY THE FIRST PRESS* is in `test_menu.gd` section E |
| B03 | the relic is a Blender model in a sub-viewport | SOURCE | `menu.tscn` loads `res://assets/models/torch.glb` into `Relic/View`, a `SubViewport`. The take asserts it turned (206.5°) rather than assuming it |
| B04 | The hall is the progress bar; nothing prints a count | SOURCE + SHOWN | GDD §2, [decided] twice. `test_dialogue.gd` section A scans all seven speakers in all sixteen roster states, 266 lines, and fails on a digit; section H scans every `Label` in the room |
| B05 | An open box swallows the same key | SOURCE | `shrine.gd` decides the order: an open conversation first, then a talker in reach, then the stair. `test_shrine.gd` section E moves the stair onto the blacksmith and asserts the order anyway |
| B06 | The jump lands on 39 px of step; the formula says 37.56 | MEASURED | `godot/tests/audit_jump_reach.gd` drives the real player: 39 px lands, 40 fails. `JUMP_VELOCITY²/2·GRAVITY` = 37.56. The budget in the spec is 36, which is the highest step the author has actually played |
| B07 | The swing is 18 frames and cannot be cancelled, restarted or turned | SOURCE | `godot/animations/player.tres`, 18 frames at 30 fps, `LOOP_NONE`; `player.gd`'s `is_locked()` |
| B08 | The plate warns for 0.40 s and arms off the player's own layer | SOURCE | `spike_trap.gd` `WARN_SECONDS := 0.40`; `DetectArea` masks layer 2 |
| B08 | "Watch the driver wait rather than run through the warning" | SHOWN | the pause in the footage is the driver's bounded 1.2 s wait at 46 px, which `CAPTURE.md` documents as a driver behaviour and not a game behaviour |
| B09 | Chests eject physical objects; there is no inventory screen | SOURCE | GDD §4 and §7.2, both [decided]; there is no held-item array anywhere in `godot/features/chest/` |
| B09 | the gold counter moves because the player walked over the coins | SHOWN | take d's own assertion is `gold` strictly increasing after the walk-over; `pickup.gd` polls overlaps every physics frame |
| B09 | the chest opens in two hundred milliseconds, "chosen, not derived", shorter than the roll | SOURCE | `chest.gd`'s `OPENING_SECONDS` 0.200 against `player.gd`'s `ROLL_SECONDS` 0.300. The code says *chosen, not derived* in those words, and `CHANGE-BRIEF.md` §9.0.9 states why the distinction is drawn: the five constants beside it in §9.0.8 WERE derived |
| B10 | The player is already holding the staff on the frame the box opens | SOURCE | `test_weapon.gd` section H asserts both halves of that sentence |
| B10 | "A weapon changes what a swing does. It never changes the swing." | SOURCE | the clip, its active window and `player_anim.gd` are untouched by the weapon; a BOLT weapon zeroes `Hitbox.collision_mask` |
| B11 | 216 px against the sword's 40 | MEASURED | bolt 180 px/s × 1.2 s life = 216; the sword's furthest connection was measured at 39–40 px in §9.0.5 |
| B11 | the bolt masks the world as well as the enemy | SOURCE | layer 6 PlayerAttack masking 1 and 3 |
| B12 | Earned and handed over are two questions | SOURCE | `WeaponRack.tier_for()` derives what the roster has earned; `weapon_tier` in the save is what he has handed over |
| B12 | "three tier files all say sword, so the save holds the line and never the id" | SOURCE | `godot/features/weapon/` holds three `.tres` whose `id` is `sword`; the save field is `weapon_tier`, additive at version 1. A tier is not an id — `CLAUDE.md`'s weapon row, and `test_upgrade.gd` G |
| B13 | No wall moved; 1920 px | SOURCE | the arena is `boss_room_from` inside the room's existing width; no collision shape or camera limit changed in §9.0.18 |
| B13 | `bulk` scales the hurtbox only; the body box stays 10 × 28 | SOURCE | `fit_hurtbox_to_bulk()` duplicates the shape first, because `guard.tscn` points body and hurtbox at one `SubResource`. `test_boss_room.gd` asserts the body box on all four floors |
| B13 | "the box every jump number in this project was measured against" | MEASURED | `audit_jump_reach.gd` drove the real player against the 10 × 28 body box: step up 39 px, level gap 58, rising gap 44. `bulk` scales the `Hurtbox` only, and `test_boss_room.gd` F asserts the body box on all four floors |
| B14 | The roll is 0.300 s and cannot be steered | SOURCE | `player.gd` `ROLL_SECONDS := 0.300`; `is_locked()` covers it |
| B14 | Walked into: it fires and takes a health. Rolled across: nobody is hit | MEASURED | take n's own assertion, printed in its `CAPTURE OK` line: *walked onto the plate: hit 1, health 5 -> 4; rolled across it: hit 0, health 4; 4 rolls, 2 firings*. The trap fired both times, which is what makes the second crossing evidence |
| B15 | At zero health the boss does not die | SOURCE + SHOWN | `_purify()`: texture swap, hurtbox monitoring off, facing the player, music stopped on the frame the hit lands |
| B15 | "one flag decides exactly two things" | SOURCE | `is_boss` decides `fell` vs `_purify()` at zero health, and who `run.gd` and `key_drop.gd` watch. Nothing else reads it; `CHANGE-BRIEF.md` §9.0.18 states the pair and `CLAUDE.md` repeats it |
| B16 | The floor is not cleared until the key goes through the door | SOURCE | `run.gd` clears on `Guard.died` only when the scene holds no `FloorDoor`; `test_floor_exit.gd` section G builds such a scene and asserts it |
| B16B | One scene, four resources: palette, light direction and small monsters per floor | SOURCE | `godot/features/floor/` — one `main.tscn` and four `FloorSpec` `.tres`. `test_floors.gd` B asserts floor one's spec reproduces the hand-built scene exactly, which is how making the floor data was proved harmless rather than argued harmless |
| B16B | floor two's crawlers are smaller than floor one's slimes, and the walker is the same | SOURCE | `minion_bulk` 0.9 against 1.0. §9.0.18's `bulk` scales the `Hurtbox` ONLY — a smaller crawler is a smaller target, never a smaller walker |
| B17 | One tree with one more branch | SOURCE | the `engage` Selector's third child; `has_volley()` reads scene **and** range, so unarmed floors fall through. `test_guard_bt.gd` is 53 checks and unedited across four runs |
| B17 | The three bounds | MEASURED | `volley_px` 160 ≤ `sight_px` 180; `volley_speed` 150 > `Player.SPEED` 96; `volley_cooldown` 1.60 > (160−26)/96 = 1.40. Each is an assertion in `test_volley.gd`, not a comment |
| B17 | "the tree is the same on all four floors — a floor that names no wave falls straight through the branch" | SOURCE | `has_volley()` reads `volley_scene` AND `volley_px`, so `PlayerInVolleyRange` answers FAILURE where neither is named. `test_guard_bt.gd` is 53 checks and unedited across §9.0.19, §9.0.21 and §9.0.22, which is the evidence rather than the claim |
| B17B | seven ledges, and a boss who sees you from 280 px | SOURCE | `floor_03.tres`; `sight_px` 280, the longest in the game. §9.0.19 took that title from CALDER and §9.0.21 gave it back, because `pillar_px` 260 must sit inside what he can see or the number has no reader |
| B17B | "he pays for it with the slowest walk in the game" | SOURCE | 40 px/s, against 48, 56 and 56 on the other three floors |
| B17B | "the light rakes in from the side — four floors, four directions, and no number on screen" | SOURCE + SHOWN | `room_backdrop.gd` draws four light directions; GDD §8 is [decided] that no floor number appears. `test_floors.gd` asserts each floor took its own direction — which is not the same as asserting a player can tell them apart, and §9.0.14 says so in those words |
| B18 | The pillar starts where the player is | SOURCE | `fire_pillar.gd` is parented to the room at the player's x, not to the guard — the mutation that parents it to the guard fails four checks |
| B18 | Half a second of warning is 48 px of walking | MEASURED | `WARN_SECONDS` 0.50 × `SPEED` 96 = 48, against the 15 px that separate a standing player from the column's edge |
| B18 | "the column is forty-eight pixels against a measured apex of thirty-nine" | MEASURED | `fire_pillar.gd`'s `HEIGHT` 48 against `audit_jump_reach.gd`'s measured 39 px. 48 − 39 = **9 px short**, which is the sentence the film says. The arithmetic alone gives 37.56 and would have been wrong in the direction that matters — the body is a 10 × 28 box whose feet catch a lip, and §9.0.15 records that a rule built on 37.56 would have condemned a ledge the game can reach |
| B18B | floor four has no torches and no broken lip | SOURCE | `floor_04.tres`: no alcoves, no torches, and `lip_breaks_at_traps` false — the only floor of the four where it is |
| B18B | "the first small monsters in this game that shoot back" | SOURCE | floor four is the only floor naming a `minion_volley_scene`. `test_volley.gd`'s rule is asked of all four floors: a minion is armed exactly when its floor names one |
| B18B | "the joke the design document asked for" | SOURCE | GDD §7.4's own hazard column for floor four: *looks safe, and is not* |
| B19 | Both commitments are finished by the clock, not the tree | SOURCE | `_advance_chain()` and `_advance_burst()` run from `_physics_process`; the tree is unchanged |
| B19 | 33 px of travel against 28 of reach | MEASURED | `ROLL_SPEED` 168 × `strike_gap` 0.20 = 33.6 against `strike_px` 28. The second half of the same check says 0.200 s of i-frames cannot cover a 0.300 s chain — so the answer is displacement |
| B19 | "a stagger breaks a chain and not a burst, and a broken commitment starts its cooldown" | SOURCE | `guard.gd`'s `_advance_chain()` / `_advance_burst()`. §9.0.22 records the bug this fixed: a chain cut short had no cooldown at all, so hitting the bishop between blows bought the player six frames and a worse rhythm than not hitting it |
| B20 | Nothing in this project had ever paused | SOURCE | `process_mode` had never been set on any node before this assignment |
| B20 | "a prediction before it was a test" | SOURCE | `CHANGE-BRIEF.md` §6 wrote this failure case before the code existed; the check is `pause, step 60 physics frames, assert decisions did not move` |
| B21 | The card sits over the room you died in | SHOWN | take m: no scene change; `Overlay/Panel` goes up over the running room |
| B21 | The gold is lost | SOURCE | `restart()` zeroes gold and keeps everything else |
| B21 | The two doors are not the two a cleared floor offers | SHOWN + SOURCE | take m reads TRY AGAIN / TO THE SHRINE off the card while it is up; a cleared floor offers TO THE SHRINE first — §9.0.10's third dated exception |
| B21 | "the merchant reforges free and sells nothing — so what death takes has nothing to buy" | SOURCE | both reforges are free (§9.0.24, moved to the merchant in §9.0.25); `Run.gold` is earned, counted, zeroed on death and saved, and no node consumes it. `README.md`'s Known limitations says it in the same words |
| B22 | The stair seals | SOURCE | without it `floor_build` reads a roster of four and sends the player back to floor four; `test_ending.gd` asserts the seal |
| B22 | "the four places were reserved from the first launch" | SOURCE | GDD §2, [decided]. True of the shipped game from §9.0.14, when `Shrine.FACES` went from one texture and three nulls to four — §9.0.10 and §9.0.11 record that the hall showed one of four before that, and every frame in this film is post-§9.0.14 |
| B23 | Her protection is the in-fiction reason you respawn | SOURCE | GDD §7.5, [decided]; the dialogue that explains dying is hers for that reason |
| B23 | "reading her last script to its end starts the ascent" | SOURCE + SHOWN | `shrine.gd` starts `ascension.gd` when the goddess's final script runs out; `test_ending.gd` A, C and D. Take l reaches it by pressing E, not by calling the function |
| B24 | Nothing teleported, no health written, no layer switched off | SOURCE | `capture_walkthrough.gd`'s header states it and the file can be read: there is no `global_position =` on a player or guard, no `health =`, and no `collision_layer =` anywhere in it |
| B24 | 4,605 assertions across 33 suites, 0 failures | MEASURED | `TEST-REPORT.md` and `HANDOFF.md`, full sweep at 60 and at 30 and 144 for the sixteen suites that move something. `godot/tests/` holds 34 `test_*.gd`; the 34th is `test_keyboard.gd`, which prints no count because it preloads a `walker-ninja` file that has never existed in this repository, and has failed that way since before this assignment |
| B24 | 25 shown of 85 built | MEASURED | `coverage.json`'s 25 `implemented` features against the count derived in the B01 row above |
| B24 | Two arm keys sit a pixel or two off the new torso | MEASURED | `CHANGE-BRIEF.md` §9.0.27, after the player was redrawn. Shipped knowingly; the author's verdict on it is outstanding |
| B24 | Nobody has played this game from the title screen to the ending in one sitting | MEASURED, in the negative | `TUNING.md` records no such session. The author plays the game; this specific claim is the one the film refuses to make |
| B25 | 82 passing checks called a floor fine that could not be crossed | MEASURED | `CHANGE-BRIEF.md` §9.0.15: `test_floors.gd` was 82 checks, all green, on three floors with uncrossable ledges. The author was stuck in thirty seconds |
| — | Real-time frame rate | NOT CLAIMED | the captures are offline Movie Maker renders; `CAPTURE.md` says so and the film never calls them real-time |
| — | How any commercial game implements any of this | NOT CLAIMED | nothing outside this repository was read for this film and no title is named |
| — | A complete walkthrough | NOT CLAIMED | the phrase appears nowhere; B00 and B24 both say what is left out |

## Two numbers that are rounded, and the rounding is the claim

- **"fourteen point nine three seconds"** is the save file's own value to the
  digit, not a rounding.
- **"thirty-three pixels"** in B19 is 33.6 px rounded down, and it is rounded
  *toward* the thing it is compared against (28 px of reach), so the rounding
  cannot flatter the claim.

## The one claim in the film that no test asserts

B15's *"the music stops on the frame the hit lands"* is a source fact —
`godot/game/room_audio.gd:103` connects the guard's `purified` signal
straight to `_music.stop()`, with no fade and no timer in between — and
**no suite in `godot/tests/` asserts it**. Checked rather than assumed:
`grep -rln music godot/tests/*.gd` returns only the capture driver's own
comments. A dummy audio driver has nothing to listen to, so what a viewer
hears is the engine's own capture audio carried into the MP4 by
`encode_captures.py`, and the frame it stops on is visible in the footage
rather than proven by a headless check.
