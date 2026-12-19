# GDD.md

> **This file is `../the-lost-gdd/GDD.md`, brought into the repository for
> Assignment 10, with one factual correction and a status pass over every
> feature in it. The design prose from §1 down is the document as it was
> written on 2026-10-17 and is unchanged**, except for §10's renderer row,
> which was wrong and is corrected in place with a visible note. §0 is the
> status pass and is the only thing added.

**Course:** CSYE 7270 Building Virtual Environments, Fall 2026
**Author:** Tiantong Zhang
**Design document written:** 2026-10-17 · **Status pass:** 2026-12-19

---

## 0. Status, 2026-12-19

### 0.1 How to read the labels

The original document tags every decision **[decided]** (the author's) or
**[proposal]** (Claude's, derived, overrulable). **Those tags say who chose
it. The labels below say what happened to it.** Both are kept because they
answer different questions.

| Label | Means |
|---|---|
| **TESTED** | in the finished game and covered by named checks that run in the sweep |
| **IMPLEMENTED** | in the finished game; no check asserts this particular sentence |
| **CHANGED** | built, but not as this document describes it. Every row says how, and the reason is in `CHANGE-BRIEF.md` §9 |
| **PROPOSED** | in this document and **not built**. No partial credit is claimed |
| **HUMAN** | built, and whether it is any good is a verdict only the author can give. `TUNING.md` is where those go |

**A count, because a reader is entitled to one.** §0.5 enumerates **108
features**:

| | |
|---|---|
| **TESTED** | **56** (one of them TESTED as a mechanic and HUMAN as a skill) |
| **PROPOSED — in this document and not built** | **21** |
| **CHANGED** | **17** |
| **IMPLEMENTED** | **8** |
| **HUMAN — the author's verdict** | **5** |
| **CORRECTED** | 1 — the renderer row, §0.4 |
| **OVERRULED by the author** | 1 — the scope cut, §0.3 |

**Twenty-one of a hundred and eight were never built, and §0.2 names the
five that matter.** They are listed as PROPOSED rather than quietly dropped
because §5 of `CHANGE-BRIEF.md` is this project's record of what happens to a
promise, and three of its rows were already found to carry reasons that did
not survive being read (§9.0.8, §9.0.9, §9.0.10).

### 0.2 The five things this document asks for that do not exist

Named here rather than left to be found by reading 78 rows.

| | Where | Why not |
|---|---|---|
| **The three-hit combo on hold** | §7.2, **[decided]** | A7 built one committed swing instead — 18 frames, `LOOP_NONE`, uncancellable. A combo would have been three clips and a chain, and the swing is what every reach number in this project is measured against |
| **MP, and magic that costs it** | §4, §7.2, §7.6, **[decided]** | The staff exists (§9.0.17) and costs nothing. Two of this document's five player skills are about MP budgeting and neither can be exercised |
| **Each purified predecessor hands you their weapon or magic** | §5, §7.3, **[decided]** | The weapon line is the smith's sword, its two reforges and the staff. Four signature techniques were never built, and §7.3's "you end the game fighting with four other people's techniques" is the strongest sentence in this document that did not happen |
| **Floor two's sinking ground — "the ground is a timer"** | §7.4, **[decided]** | Named as unbuilt in `CHANGE-BRIEF.md` §9.0.14, §9.0.17, §9.0.19, §9.0.21, §9.0.22, §9.0.23, §9.0.24 and §9.0.25. Floor two is a harder arrangement of floor one's hazards plus a boss with a second verb |
| **The music that grows with the hall, and per-floor ambience** | §9 | One loop, on every floor and in the hall. The one audio idea in §9 that *was* built is the one that carries the theme: the music stops on the frame the purifying hit lands |

### 0.3 The sentence this document was overruled on, and by whom

> §10, **[proposal]**: *"If the schedule compresses, the correct cut is floor
> count, not floor quality — two finished floors with two rescued
> predecessors tell the same story as four."*

**The author decided otherwise on 2026-12-11** — *"神殿里的人要能够对话，而且
咱们要做四层呢不是只有一层"* — and four floors shipped. `CHANGE-BRIEF.md`
§9.0.11 quotes the paragraph once and records the override; §9.0.14 built all
four. That is the convention this project has run on since A5: a **[proposal]**
is Claude's and the author may overrule it.

### 0.4 The renderer row was wrong for two months

§10's table said **GL Compatibility** from 2026-10-17. `godot/project.godot:15`
has said `Forward Plus` since the first commit of this repository, and every
number in `TEST-REPORT.md` and `PERFORMANCE.md` was measured on Forward+,
Vulkan 1.4.357. The row is corrected in place with a visible note rather than
silently; `CHANGE-BRIEF.md` §4 promised exactly that, and also said what a Web
target would have put at risk — three shaders and three `GPUParticles2D`
drivers, none of which has ever run under Compatibility.

### 0.5 The feature table

**§1 · Name**

| Feature | Label | Evidence |
|---|---|---|
| **The Lost**, and the title changing meaning as the hall fills | TESTED | `menu.tscn`'s `Title`; `test_menu.gd` D |

**§2 · Concept**

| Feature | Label | Evidence |
|---|---|---|
| Four themed floors, a boss each, the boss drops the key below | TESTED | `test_floors.gd` B/E, `test_floor_exit.gd` |
| You cure the bosses, you do not kill them | TESTED | `guard.gd::_purify()`; `test_boss_room.gd` C |
| The purified boss takes a place in the hall | TESTED | `test_shrine.gd` C, `test_ending.gd` A |
| Two progress bars, and only the invisible one is in the room | TESTED | `test_dialogue.gd` A — 7 speakers × 16 roster states, fails on a digit |
| Four silhouettes ghosted in from the first minute | TESTED | `Shrine.FACES` holds four textures; `test_shrine.gd` C |
| Non-goals: no open world, no procgen, no multiplayer, no crafting, no permadeath | IMPLEMENTED | none of the five exists |

**§3 · Game Flow**

| Feature | Label | Evidence |
|---|---|---|
| Title → hub → floor → hub | TESTED | `test_menu.gd` A, `test_shrine.gd`, `test_run_loop.gd` |
| Descent gated on having cleared the floor above | CHANGED | the gate is the roster, not a held key: the floor you are on **is** `rescued.size()` (§9.0.14), so no save field holds it. Floor one needs nothing, as specified |
| Combat rooms → treasure room → **locked** boss door | CHANGED | approach with minions → an arch at `boss_room_from` → the arena (§9.0.18). The chest sits on the approach rather than in a room of its own, and the arch has no lock — the key is what the **floor's exit** door wants |
| Death: all gold lost, floor resets, purified stay purified | TESTED | `test_run_loop.gd`, `test_save_rules.gd` |
| Boss music stops the moment the hit lands | IMPLEMENTED | `room_audio.gd`, driven by `purified`; §9.0.7 |
| The purified boss **walks out** | CHANGED | he stands where he fell and is in the hall on the next visit. §9.0.7 recorded it: "there is nowhere yet for him to walk to" |
| After floor four → ending | TESTED | `test_ending.gd` A/C/D — the stair seals, the goddess's last script starts `ascension.gd`, everybody but her goes up |
| A floor clearable in 15–25 minutes | HUMAN | **never measured.** `best_guard_clear_s` times a boss fight, not a floor |

**§4 · Game Elements / Assets**

| Feature | Label | Evidence |
|---|---|---|
| Player: idle, run, roll, death | TESTED | `test_player_states.gd`, `test_roll.gd` |
| Player: **3-hit combo** | PROPOSED | one committed swing. §0.2 |
| Player: cast | CHANGED | the staff fires a bolt on the swing clip's own active window; no separate cast state (§9.0.17) |
| Player: hurt | CHANGED | damage and knockback, not a state the machine can be in |
| Four bosses, each in two forms | TESTED | `test_floors.gd` K, `test_boss_room.gd` F2 |
| Goddess, blacksmith, merchant — idle + talk | TESTED | `test_dialogue.gd`, `test_shrine.gd` |
| 3–4 regular enemy types **per floor** | CHANGED | **one** type per floor — slime, crawler, skeleton, pilgrim — three or four of them on each approach |
| Four tilesets | CHANGED | no `TileMap` anywhere. Four palettes and four light directions drawn by `room_backdrop.gd`; TESTED as palettes (`test_floors.gd` A) |
| One hub tileset | CHANGED | the hall is drawn, same as the floors |
| Props: chests, torches, pews, pillars, altar | IMPLEMENTED | chest TESTED; torches on floor one; pillars on floor four; the altar in the hall; broken pews never built |
| Chest: closed / opening / open, contents eject, no menu | TESTED | `test_chest.gd` A/F |
| Floor key, **visually distinct per floor** | CHANGED | one key sprite on all four |
| Pickups: gold, health flask | TESTED | `test_chest.gd` H |
| Pickups: **MP flask** | PROPOSED | §0.2 |
| UI: HP | TESTED | `test_health_pips.gd` |
| UI: equipped weapon | TESTED | `test_upgrade.gd` H — a 16 × 16 icon, run 21 |
| UI: gold counter | IMPLEMENTED | `hud.gd` |
| UI: **MP bar, equipped magic, key icons** | PROPOSED | none of the three exists |
| Dialogue box for hub NPCs | TESTED | `test_dialogue.gd` A/E |

**§5 · Main Characters**

| Feature | Label | Evidence |
|---|---|---|
| The player is expendable and the goddess's protection is why | TESTED | the premise is in the goddess's empty-hall script; `test_dialogue.gd` A |
| Four lost adventurers, each the boss of the floor they fell on | TESTED | `test_floors.gd` K, `test_shrine.gd` C |
| Each purified predecessor **hands you their weapon or magic** | PROPOSED | §0.2 |
| The goddess does not come down and does not fight | IMPLEMENTED | she has no scene outside the hall |
| Blacksmith and merchant are in the Shrine when the game opens | TESTED | `test_shrine.gd` C |
| The four are named OREN, VASHTI, CALDER, ISOLDE — a guard, a digger, a bellringer, a priest | IMPLEMENTED | **invented by Claude**, flagged **[proposal]** in `dialogue_lines.gd`; this document names nobody (§9.0.11) |

**§6 · Story**

| Feature | Label | Evidence |
|---|---|---|
| The miasma corrupts rather than kills | TESTED | carried entirely by dialogue; `test_dialogue.gd` A |
| Four went down before you; the guild found the one the dungeon could not keep | TESTED | the one number a line may state, because it never changes (§9.0.11) |
| The last floor is a clean white temple and that is the problem with it | TESTED | floor four's palette and front wash; `test_floors.gd` A |
| The ending is "a one-scene payoff to be written with the final boss" | TESTED | `ascension.gd`; `test_ending.gd` |

**§7.1–7.2 · Goal and Mechanics**

| Feature | Label | Evidence |
|---|---|---|
| Stated goal: bring all four home | TESTED | `test_ending.gd` A |
| Felt goal: fill the room | TESTED | the room is the progress bar and nothing in it prints a count |
| Run, jump, interact, roll | TESTED | `test_input_map.gd` — seven actions |
| **Hold Attack → combo** | PROPOSED | §0.2 |
| Magic **costs MP** | PROPOSED | §0.2 |
| Three resources: HP, MP, gold | CHANGED | two. HP and gold |
| Gold is earned in the dungeon and spent in the Shrine | CHANGED | the earning half only. **Nothing in the hall takes gold** — §9.0.9 shipped saying so |
| The roll is the one defensive verb; no block, no parry | TESTED | `test_roll.gd` — 0.300 s committed, i-frames 0.050 → 0.250 |
| Chests eject physical objects; no inventory screen | TESTED | `test_chest.gd` A/F. §7.2 is **[decided]** and the absence of an inventory is the feature (§9.0.9) |
| Combat shape: "when to stop attacking and roll" | HUMAN | there is no combo to stop. `TUNING.md` |

**§7.3 · Abilities and Power-ups**

| Feature | Label | Evidence |
|---|---|---|
| Four permanent weapons/magics, one per boss | PROPOSED | §0.2 |
| One small NPC service per rescued predecessor | PROPOSED | the three residents have one service between them |
| Blacksmith upgrades weapon damage **for gold** | CHANGED | the **merchant** hands over two reforges, free, when the roster has earned them (§9.0.25). Longer steel after floor one, a thrown cut after floor three |
| Merchant sells flasks and consumables | PROPOSED | he sells nothing |
| Chests hold gold and flasks | TESTED | `test_chest.gd` |
| Chests hold a floor-specific trinket | PROPOSED | never built |

**§7.4 · Levels and Challenges**

| Feature | Label | Evidence |
|---|---|---|
| Five areas: the Shrine plus four floors | TESTED | `test_shrine.gd`, `test_floors.gd` |
| **Hand-built** rooms, instanced | CHANGED | one scene and four `FloorSpec` resources. Floor one's spec reproduces the hand-built scene exactly, which is how the change is proved harmless rather than argued harmless (§9.0.14) |
| Four floors, their themes and their light directions | TESTED | `test_floors.gd` A — each floor took its own light direction |
| Floor 1: water slows the roll, deep water hides the floor | PROPOSED | the water is drawn; it does not slow anything |
| Floor 2: **sinking platforms, the ground is a timer** | PROPOSED | §0.2 |
| Floor 3: verticality and sightlines | TESTED | seven ledges up to y 104, and CALDER sees 280 px (§9.0.21) |
| Floor 4: looks safe and is not | TESTED | ISOLDE reaches 28 px where every other boss reaches 16 (§9.0.16) |
| A floor must be crossable | TESTED | **the document never asked for this and the author found it by playing.** `audit_jump_reach.gd` measured 39/58/44 px; `test_floors.gd` I and J (§9.0.15) |
| Challenge curve: 1 teaches the roll, 2 punishes standing still, 3 punishes position, 4 is the fight | HUMAN | `TUNING.md` |

**§7.5 · Losing and Restarting**

| Feature | Label | Evidence |
|---|---|---|
| HP zero loses | TESTED | `test_run_loop.gd` |
| The soul returns to the Shrine | TESTED | `test_run_loop.gd`, `test_menu.gd` C |
| All gold lost, not dropped | TESTED | `run.gd::restart()` |
| Weapons, keys and rescued NPCs kept | TESTED | `test_save_rules.gd`, `test_menu.gd` E |
| Enemies and rooms reset | TESTED | `test_floors.gd` |
| **No game-over screen** | CHANGED | there is a LOST card, and it leads with the retry. §9.0.10 moved the CLEARED card's lead to `TO THE SHRINE` for the same reason this row exists |
| No run counter | TESTED | no digit counts anything, anywhere |
| Economic pressure: "carrying 4,000 gold down an uncleared floor is the real gamble" | PROPOSED | **gold buys nothing**, so the gamble has no stake |

**§7.6 · Player Skills**

| Feature | Label | Evidence |
|---|---|---|
| 1 · Roll timing | TESTED as a mechanic, HUMAN as a skill | `test_roll.gd` C/E |
| 2 · Knowing when to stop a combo | PROPOSED | there is no combo |
| 3 · MP budgeting across a floor | PROPOSED | there is no MP |
| 4 · Spending before descending | PROPOSED | there is nothing to spend on |
| 5 · Reading an unfamiliar room fast | HUMAN | `TUNING.md` |

**§8 · Graphics and Styling**

| Feature | Label | Evidence |
|---|---|---|
| 2D pixel art, side view, dark, one strong colour per floor | TESTED | `test_floors.gd` A |
| The light direction changes on every floor | TESTED | `test_floors.gd` A |
| The four palettes, by hex | TESTED | `test_floors.gd` A reads the resource's own values |
| The Shrine on one fixed camera that never changes | TESTED | `test_shrine.gd` E counts `CanvasLayer`s and expects **zero** |
| Four empty places visible from the first visit | TESTED | `test_shrine.gd` C, F |
| **No floor number on screen — the light tells you** | TESTED | `test_dialogue.gd` A and `test_shrine.gd` E scan every line and every `Label` for a digit |

**§9 · Music and Sound**

| Feature | Label | Evidence |
|---|---|---|
| **The boss music stops the moment the hit lands** — not a fade, not a stinger | IMPLEMENTED | `room_audio.gd`; the one §9 idea that carries the theme |
| Shrine music gains a voice per rescue | PROPOSED | one loop |
| Per-floor ambience, four different materials | PROPOSED | one loop |
| Separate boss music | PROPOSED | one loop |
| The SFX list — 16 or so cues | CHANGED | **four**: jump, slash, trap, death |
| Every asset originally made or licence-clear, licence recorded | TESTED | `ATTRIBUTION.md`, `LICENSE`, `SOURCES.md`. The one limit is the Suno music bed: **personal and non-commercial only** |

**§10 · Technical**

| Feature | Label | Evidence |
|---|---|---|
| Godot 4.7.2.stable.official | TESTED | every suite prints the banner |
| **Renderer** | **CORRECTED** | said GL Compatibility; is and always was **Forward+**. §0.4 |
| GDScript, 2D side view, 640 × 360, 16 px = 1 m | TESTED | `project.godot`; `test_floors.gd` |
| Windows desktop export | IMPLEMENTED | `godot/export_presets.cfg`, an inspected `--export-pack`, and a kept `--export-release` error. **Source-ready, not export-ready** — `TEST-REPORT.md` §A10-5 |
| **Gamepad** | PROPOSED | keyboard only; no joypad event is bound to any action |
| Autoloads: `GameState`, `AudioBus`, `SaveSystem` | CHANGED | **there are no autoloads.** The save is an injectable `SaveFile` plus a `Progress` node, because §3 rule 5 requires a test-settable path and an autoload is a global nothing can inject into |
| Player state machine owning the i-frame timer | TESTED | `player.gd`; `test_roll.gd` B |
| Combo on hold, advancing on animation-finished | PROPOSED | §0.2 |
| Hitbox / hurtbox on separate layers; i-frames one property on one node | TESTED | `test_roll.gd` C/E. Used four times since: the roll's `collision_layer`, the trap's detector, the staff's `Hitbox.collision_mask`, the fire pillar's hazard layer |
| Death handler zeroes gold, keeps everything else | TESTED | `test_run_loop.gd` |
| Save: JSON in `user://` | TESTED | `test_save_rules.gd` — 24 checks over missing, corrupt, newer-version and unwritable |
| Save: written **on every Shrine entry** | CHANGED | written when something changes — a best clear, a rescue, a weapon, a reforge. Writing on entry would rewrite a file that nothing had changed |
| Headless check scripts asserting measurable properties | TESTED | **4600 assertions across 34 suites** |
| Scope risk: cut floor count, not floor quality | OVERRULED | §0.3 |

---

**Course:** CSYE 7270 Building Virtual Environments, Fall 2026  
**Author:** Tiantong Zhang  
**Date:** 2026-10-17

> **How to read the tags.** Every design decision in this document is marked
> **[decided]** — chosen by the author — or **[proposal]** — derived by Claude
> from the decided parts and not yet confirmed. The tags are here so a reader
> can tell the design from the guesswork, and so the author can overrule any
> **[proposal]** without hunting for it.

---

## 1. Name

**The Lost.** **[decided]**

The title names the bosses before it names the player. The four people you fight
on the way down are *the lost* — adventurers who went into the dungeon first,
were beaten, and were corrupted by its miasma. By the end of the game they are
standing in your hub, and the title has quietly changed meaning: they were lost,
and then they were found.

---

## 2. Concept

A 2D side-view dungeon crawler. You descend four themed floors; each floor ends
in a boss; the boss drops the key to the floor below. Between runs you return to
a safe hall where a goddess, a blacksmith and a merchant wait.

The one thing that makes it not a generic crawler: **you do not kill the bosses,
you cure them.** Each boss is a named predecessor driven mad by the dungeon's
miasma. Defeating one purifies it — the monster collapses back into a human, who
walks out and takes a place in your hall. **[decided]**

So the game has two progress bars and only one of them is in the UI. The visible
one is floors cleared. The invisible one is **how many people are standing in
the room you come home to.** **[decided]** Four silhouettes are ghosted into the
hall from the first minute of the game, so the player can see how many are still
missing before they know who any of them are. **[proposal]**

**Non-goals.** Not an open world, not procedurally generated, not multiplayer,
no crafting tree, no permadeath. **[proposal]**

---

## 3. Game Flow

```
Title screen
   |
HUB — the Shrine
   - goddess (respawn point, save)
   - blacksmith (upgrade weapons with gold)
   - merchant (consumables with gold)
   - rescued predecessors (one service + dialogue each, as they are freed)
   |  [descend — requires the key from the floor above; floor 1 needs no key]
FLOOR n
   - combat rooms  ->  treasure room (chest)  ->  locked boss door
   |
BOSS FIGHT
   |- player dies     -> soul returns to the Shrine, all gold lost, floor resets
   |                     (purified bosses stay purified) -> back to HUB
   |
   \- boss purified   -> boss music stops mid-bar
                      -> boss reverts to human, walks out
                      -> drops the KEY to floor n+1
                      -> player returns to the Shrine; the hall has one more person
   |
After floor 4 -> ending
```

The loop is deliberately short: a floor should be clearable in 15–25 minutes by
a player who knows it, so a death costs a session, not an evening. **[proposal]**

---

## 4. Game Elements / Assets

Everything that has to exist before the game runs. This is a build list, not a
wish list.

**Characters**
- Player adventurer — idle, run, roll, 3-hit combo, cast, hurt, death. **[decided]**
- 4 bosses, each in two forms: corrupted (combat) and human (hub NPC). **[decided]**
- Goddess, blacksmith, merchant — idle + talk. **[decided]**
- 3–4 regular enemy types per floor, reskinned and re-tuned across floors. **[proposal]**

**Environment**
- 4 tilesets, one per floor: flooded dungeon, lava, ruined churches, temple. **[decided]**
- 1 hub tileset — the Shrine. **[decided]**
- Props: chests, torches, broken pews, pillars, bonfire/altar. **[proposal]**

**Objects**
- Chest (closed / opening / open). Contents **eject automatically** on open —
  the player never opens a menu to take them. **[decided]**
- Floor key — one per boss, visually distinct per floor. **[decided]**
- Pickups: gold, health flask, MP flask. **[proposal]**

**UI**
- HP bar, MP bar, equipped weapon, equipped magic, gold counter, key icons. **[proposal]**
- Dialogue box for hub NPCs. **[proposal]**

**Audio** — see §9.

---

## 5. Main Characters

### The player — an adventurer under contract

You are **not** stronger than the people you are going down to rescue. The guild
sent you for one reason: **you have the goddess's protection, so you can die and
come back, and they could not.** **[decided]** Expendability is the job
description, and the game never pretends otherwise.

You were hired by the guild to recover the four missing adventurers. **[decided]**
That makes the rescue a *commission*, not a crusade — which is why the game can
afford to make every one of the four more impressive than you are.

### The four lost

Each was a strong adventurer who went in, lost, and was taken by the miasma.
Each is the boss of the floor they fell on, and each, once purified, joins the
Shrine and hands you **the weapon or the magic that was theirs.** **[decided]**
You end the game fighting with four other people's signature techniques — which
is the mechanical version of the story's point.

### The goddess

She holds the thread that pulls your soul back to the Shrine when you die.
**[decided]** She does not come down with you and does not fight.

### Blacksmith and merchant

Already in the Shrine when the game opens. They spend your gold — which matters
because death takes all of it (§7.5). **[decided]**

---

## 6. Story

The dungeon exhales **miasma** (瘴气). It does not kill what it touches; it
corrupts it. **[decided]**

Four adventurers went down before you, and none came back. The guild stopped
sending heroes after the fourth, and started looking for someone the dungeon
could not keep. It found you — not the strongest applicant, the only one the
goddess had already marked. **[decided]**

You descend. On each floor you meet something that fights like a person and
looks like it used to be one, because it did. When you win, the miasma breaks
and the thing on the floor in front of you sits up as a human being who has been
down here, aware, for a long time. They take the key they have been carrying,
hand it to you, and walk up to the Shrine to wait.

The last floor is a clean white **temple**, and that is the problem with it.
Three floors of filth and ruin, and the source of the miasma lives somewhere
that looks safe. **[decided]** What is at the bottom is left open in this
document on purpose; the four rescues are the game, and the ending is a
one-scene payoff to be written with the final boss. **[proposal]**

---

## 7. Gameplay

### 7.1 Goal — why the player is playing

**Stated goal:** fulfil the guild contract — bring all four missing adventurers
home. **[decided]**

**Felt goal:** fill the room. The Shrine starts with three people and four grey
outlines. Every outline that becomes a person is a boss the player beat, a
weapon they now own, and a conversation they can go have. The player is playing
to walk back into a room that has changed. **[proposal — this restates the
author's "progress = people in the room" idea as a goal]**

### 7.2 Game Mechanics — what the player actually does

| Input | Action |
|---|---|
| Left / Right | Run |
| Jump | Jump |
| **Hold Attack** | **Normal combo** — holding the attack key chains the basic attacks automatically **[decided]** |
| Magic | Cast equipped spell, **costs MP** **[decided]** |
| Dodge | **Roll with invincibility frames** **[decided]** |
| Interact | Open chest, talk to NPC, use the floor door |

Three resources: **HP**, **MP**, **gold**. HP and MP refill at the Shrine.
Gold does not refill — it is only earned in the dungeon and only spent in the
Shrine. **[proposal, built on the decided death rule]**

**Combat shape.** Hold-to-combo means the player is not mashing; their attention
is free for the two decisions that matter — *when to stop attacking and roll*,
and *whether this is worth MP*. The combo is committed: once a swing starts it
finishes, so holding attack is a real risk and letting go is a real choice.
**[proposal]**

**The roll** is the defensive answer to everything. There is no block and no
parry in this design — one defensive verb, used well. **[proposal]**

**Chests** open on interact and spit their contents out as physical objects the
player walks over. No inventory screen interrupts a run. **[decided]**

### 7.3 Abilities and Power-ups

**Permanent, from bosses.** Each purified predecessor gives you their own weapon
or their own magic — four permanent additions, one per floor, each carrying its
owner's personality into your moveset. **[decided]** They are not strictly
upgrades; they are *options*, so a player can finish the game using the starting
sword if they want to. **[proposal]**

**Permanent, from NPC services.** Each rescued predecessor also opens one small
service in the Shrine — a passive, an enchant, a one-off item. **[decided — the
author's option C: "a small service plus dialogue, with the weight on the
dialogue"]** The service is deliberately minor so that the reward for rescuing
someone reads as *the person*, not the stat.

**Bought.** Blacksmith upgrades weapon damage; merchant sells HP and MP flasks
and utility consumables. Both cost gold, and gold is what death takes. **[proposal]**

**Found.** Chests hold gold, flasks, and occasionally a floor-specific trinket.
**[proposal]**

### 7.4 Levels and Challenges

Five areas: the Shrine plus four floors. Each floor is a hand-built sequence of
combat rooms, one treasure room, and a boss arena behind a locked door.
**[proposal — the room structure is Claude's; the four floors and their themes
are the author's]**

| # | Floor | Theme | Hazard that defines it | Light |
|---|-------|-------|------------------------|-------|
| 0 | **The Shrine** | Safe hall, no combat | — | Warm, from the altar fire |
| 1 | **积水地牢 / Flooded Dungeon** | Ankle-deep standing water, arcades, seeping stone | Water depth slows the roll; deep water hides the floor | **Cold, from above** |
| 2 | **熔岩 / Lava** | Black basalt lit orange from beneath | Sinking platforms; the ground is a timer | **Orange, from below** |
| 3 | **破败教堂群 / Ruined Churches** | Half-collapsed naves, broken stained glass, fallen crosses | Verticality and sightlines | **Coloured, raking in** |
| 4 | **神殿 / Temple** | Clean pillars and gold light; the source of the miasma | Looks safe, and is not | **Gold, from the front** |

The four floors and their themes are the author's. **[decided]** The hazards and
the lighting rule are Claude's: **the light direction changes on every floor** —
down, up, across, front — so the player always knows how deep they are without
reading the UI. **[proposal]**

**Challenge curve.** Floor 1 teaches the roll. Floor 2 punishes standing still.
Floor 3 punishes bad positioning. Floor 4 takes away the grime the player has
been reading the world by, makes everything bright and legible, and puts the
difficulty entirely into the fight. **[proposal]**

![The four floors — style, palette and light direction. The blue-violet figure in each panel is the player silhouette, drawn identically in all four so the lighting can be compared.](design/images/floors.png)

### 7.5 Losing or Restarting

**Losing condition: HP reaches zero.** **[decided]**

On death:
- The soul returns to the Shrine. The goddess's protection is the in-fiction
  reason the player respawns at all. **[decided]**
- **All gold is lost.** **[decided]** Not dropped as a recoverable pile — gone.
- Weapons, magic, floor keys and rescued NPCs are **kept**. Purified bosses stay
  purified; nobody has to be rescued twice. **[proposal]**
- The floor's regular enemies and rooms reset. **[proposal]**

**There is no game-over screen and no run counter.** The player cannot lose the
game, only lose time and money. The pressure the design actually applies is
economic: carrying 4,000 gold down a floor you have not cleared is the real
gamble, and the correct answer is often to go spend it first. **[proposal]**

### 7.6 Player Skills — what a good player is good at

Derived from the mechanics above rather than invented; all **[proposal]** and
offered for correction.

1. **Roll timing.** The i-frame window is the whole defensive game. A good player
   rolls on the attack, not on the wind-up, and is comfortable rolling *toward*
   a boss.
2. **Knowing when to stop a combo.** Hold-to-attack makes committing easy and
   disengaging deliberate. Good players finish two hits and leave; weak players
   always want the third.
3. **MP budgeting across a floor, not a fight.** MP only refills at the Shrine,
   so every spell cast in a corridor is a spell unavailable at the boss.
4. **Spending before descending.** Since death zeroes gold, the player who banks
   their money into permanent upgrades before trying something risky keeps more
   of their progress than the one who hoards.
5. **Reading an unfamiliar room fast.** Hand-built floors reward recognising a
   hazard's shape — sinking platform, deep water, bad sightline — before walking
   into it.

---

## 8. Graphics and Styling

**Direction:** 2D pixel art, side view, dark and low-saturation, with each floor
allowed exactly one strong colour. **[proposal, built on the author's four
themes]** The player silhouette is drawn to stay readable against all four
palettes — that is why it is the same blue-violet figure in every panel of the
study below, and why it was drawn into the style study at all.

**The rule that holds the four floors together: light direction.**
01 cold from above → 02 orange from below → 03 coloured and raking →
04 gold from the front. **[proposal]**

![Floor style studies with palettes. Each panel carries its three key hex values.](design/images/floors.png)

**Palettes**

| Floor | Base | Mid | Accent |
|---|---|---|---|
| 01 Flooded | `#0e1a20` | `#16303a` | `#2d6b74` |
| 02 Lava | `#14090a` | `#2a1210` | `#ff7a1e` |
| 03 Churches | `#1a1a22` | `#2b2a33` | `#9b6ad0` / `#e6b45a` |
| 04 Temple | `#1d1c26` | `#3a3545` | `#d9cfb4` / `#ffe9ad` |

**The Shrine, and why it is a graphics decision as much as a design one.**
The hall is drawn from one fixed camera position that never changes for the
whole game, so the only thing that differs between visits is the number of
people standing in it. The four empty places are visible from the first visit as
faint silhouettes.

![The Shrine at the start (left) and after all four predecessors are rescued (right). Same room, same camera. The faint figures on the left are the four reserved places.](design/images/hub.png)

**UI styling.** Minimal and in-world: no floor number on screen — the light
tells you. **[proposal]**

---

## 9. Music and Sound Effects

**[proposal — these were offered by Claude as defaults and accepted by the
author, rather than designed by the author]**

**Shrine.** One quiet instrument, close-miked, almost no reverb. It is the only
melody in the game. It gains one additional voice each time a predecessor is
rescued, so the hall's music grows with the hall's population.

**Dungeon floors.** Near-melodyless ambience, built from each floor's own
material: dripping and a low hollow tone (01), a constant low roar and the
occasional crack (02), wind through broken glass and distant collapsing stone
(03), a clean sustained pad that is too clean (04).

**Boss fights.** Full music — the only aggressive track on each floor.

**And the one sound cue that carries the whole theme:**
**when the boss is purified, the boss music stops the moment the hit lands** —
not a fade, not a stinger. Silence, then the floor ambience returning. The game
does not play a victory fanfare over a person waking up.

**SFX list (first pass).** Footsteps on 5 surfaces, roll, 3 combo swings + hit,
cast ×4 spells, chest open, items ejecting, gold pickup, flask drink, damage
taken, death, key pickup, door unlock, NPC dialogue blip.

**Licensing constraint carried over from this course's earlier work:** every
asset must be originally made or confirmed licence-clear, with the licence
recorded. No existing recordings, and no prompt naming a living artist, a brand,
or a copyrighted character. **[decided — course constraint]**

---

## 10. Technical Description

**[proposal — the stack is carried over from the author's existing coursework
rather than chosen fresh]**

| | |
|---|---|
| **Engine** | Godot **4.7.2.stable.official** |
| **Renderer** | **Forward+** — *corrected 2026-12-19; this row said **GL Compatibility** from 2026-10-17 until today and was wrong the whole time. `godot/project.godot:15` has said `Forward Plus` since the first commit in this repository, and `CHANGE-BRIEF.md` §4 promised to correct the row rather than leave the contradiction for a reader to find. See §0.4* |
| **Language** | GDScript |
| **Dimension** | 2D, side view |
| **Logical resolution** | 640 × 360, integer-scaled to the window |
| **Scale convention** | 16 px = 1 m, matching the author's existing walker-ninja project |
| **Target platform** | Windows desktop export; keyboard and gamepad |
| **Version control** | Git, one public repository |

**Scene structure**

```
Main  (autoloads: GameState, AudioBus, SaveSystem)
├─ Shrine.tscn            — hub; NPC slots filled from GameState
├─ Floor01.tscn … Floor04.tscn
│    └─ Room*.tscn        — hand-built rooms, instanced
├─ Player.tscn            — CharacterBody2D + state machine
│    ├─ Hitbox / Hurtbox  — Area2D on separate collision layers
│    └─ i-frame timer     — drives the roll's invulnerability window
├─ Enemy*.tscn / Boss*.tscn
└─ UI.tscn                — HP, MP, gold, equipped weapon/magic, keys
```

**Key systems**

- **Player state machine** — idle / run / jump / roll / combo-1,2,3 / cast /
  hurt / dead. The roll state owns the i-frame timer, so invulnerability cannot
  leak into another state.
- **Combo on hold** — each attack state advances to the next on
  animation-finished if the key is still down, and returns to idle if it is not.
- **Hitbox / hurtbox layers** — attacker and victim never share a collision
  layer, so i-frames are one property on one node and not a special case written
  into every enemy.
- **GameState autoload** — gold, MP, unlocked weapons and magic, keys held, and
  **which predecessors have been rescued**, which is what the Shrine reads to
  decide who is standing in it.
- **Death handler** — zeroes gold, keeps everything else, reloads the Shrine.
- **Save** — JSON in `user://`, written on every Shrine entry.

**Testing.** Headless Godot check scripts, the pattern already used in this
course's Assignment 3: load a scene with no window and assert its measurable
properties — i-frame duration, combo timings, that every chest has contents,
that every floor's exit door checks for the right key.

**Scope risk, stated honestly.** Four floors with distinct tilesets and four
two-form bosses is the largest part of this design by a wide margin. If the
schedule compresses, the correct cut is **floor count, not floor quality** — two
finished floors with two rescued predecessors tell the same story as four and
leave the hub mechanic intact. **[proposal]**
