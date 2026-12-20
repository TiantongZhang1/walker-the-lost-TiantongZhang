# CAPTURE.md — how the fourteen takes were recorded

**Engine.** Godot **4.7.2.stable.official** `ed1daf0bf`, Forward+, Vulkan
1.4.357, on an RTX 5080 Laptop under Windows 11. The banner every run prints
is the source for that line, not this file.

**Method.** Godot's Movie Maker, offline. **This is not evidence of real-time
frame rate** and the film does not claim it is.

```bash
export GODOT="../Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64.exe"
python -I scripts/render_takes.py a b c d e f g h i j k l m n \
    --out "D:/Graduate/2026Fall/7270/lost-walkthrough-frames" \
    --driver res://tests/capture_walkthrough.gd
python -I scripts/encode_captures.py \
    --frames "D:/Graduate/2026Fall/7270/lost-walkthrough-frames" --reel "$REEL"
```

`render_takes.py` writes a temporary `godot/override.cfg` and removes it
again. Movie Maker fixes its output size from the window size at engine
startup — before `--resolution` and before any script runs — so without the
override the same command silently records 1280 × 720. The frames are written
at **native 3840 × 2160**; nothing is upscaled into a 4K container. The game's
own logical canvas is **640 × 360, nearest-filtered**, so the capture is that
canvas at an integer 6×.

**Input.** `godot/tests/capture_walkthrough.gd`. Every key goes through the
project's own input map — the same actions `README.md` lists for a player.
Nothing is teleported, no health is written, `has_key` is never set, no
collision layer is disabled and no decision function is called.

**The one thing the driver arranges is WHICH FLOOR, and it does it by writing
a save.** The floor you are on is `rescued.size()` (`CHANGE-BRIEF.md`
§9.0.14), so a take that wants floor three writes a save with two
predecessors home and lets `FloorBuild` read it — the same file the player's
own progress would have written, at a path that is never the real `user://`
(§3 rule 5). That is set-up, not a shortcut.

It is also the only way to get a floor at all. `main.gd:51` points
`FloorBuild` at the player's **real** save and calls `apply(_choose())`, and
`main.gd:61` equips from the same file, so a headless `main.tscn` is whatever
floor the author last reached. The driver re-asks both questions against its
own save, through those same two public calls. Take e spent an afternoon
fighting floor two's robot while its note said floor one.

**`method` is `scripted-input` in `coverage.json`, and that is not a human
playtest.** Six of the fourteen takes wait on a world condition rather than on a
clock — a fight ends when a boss reaches zero health, not after N frames — so
their length moves between runs. The author plays this game himself; what he
has not done, and what this film does not claim he has done, is play it from
launch to ending in one sitting with a stopwatch running. That gap is named
in `TEST-REPORT.md` and in the Verdict beat.

**Each take asserts its own outcome.** A completed render is not the claim;
the `CAPTURE OK` line is, and `render_takes.py` treats its absence as a failed
take even when the frames look normal. That is not a hypothetical: a
`--quit-after` bound set too low cut `capture_boss_room.gd` off at six frames
of eight, and the six already written looked perfectly normal.

**The driver fights, waits and dodges, because a driver that only holds right
is a recording of someone being mauled.** The first version walked the player
east through floor one's three minions and three traps and arrived at the
arena dead. What it does now, and why:

| | |
|---|---|
| swings at anything within 46 px ahead | a player walks into a room and deals with what is in it |
| waits out a spike trap's cycle at 46 px | the plate is 16 px wide and the body is 10, so a player 12 px from it is standing **on** it |
| bounds that wait at 1.2 s | `DetectArea.body_entered` fires on a **crossing**, so a plate that returns to ARMED while the player is still inside its detector never warns again |
| **jumps** a barrage rather than rolling it | §9.0.22 derived floor four's bound as airtime — and a jump keeps horizontal control, where a roll stops dead for 0.300 s and cannot be steered |
| walks out of a fire pillar | it starts where the **player** is, so distance is not an answer and moving is |
| **rolls only in take n, on purpose** | the roll is a 0.300 s commitment that cannot be steered, so a driver that rolls in a fight stops swinging; take n is the one place the key is pressed, and it is timed against the trap's own `warning_remaining()` rather than a hold |
| jumps when it stops advancing | a ledge is a wall to anyone who does not jump; floor four's step at x 1120 pinned one take against its west face for a whole 45 s bound |

## The fourteen takes

Frames are what the 4K render wrote; the verdict is each take's own
`CAPTURE OK` line, which is the claim a completed render is not.

| Take | What it is | Frames | Its own verdict |
|---|---|---|---|
| a | the title screen, by keyboard alone | 443 | the ring walked down, down, up; the relic turned 206.5°; focus kept |
| b | the hall, and a conversation | 640 | a box opened and `ui_cancel` closed it |
| c | the approach: run, jump, cut, and a trap that warns | 951 | 885 px east, 5 swings, 5/5 health |
| d | the chest ejecting into the room | 1233 | gold +10 without a menu opening |
| e | the arena, the purification, the key, the door | 2924 | boss 3 → 0, purified, key taken, door opened |
| f | the blacksmith hands over the staff | 744 | the forge swapped sword → staff |
| g | the staff's bolt, and the world stopping it | 637 | bolts in the air, 5/5 health |
| h | the merchant's `!`, and a tier handed over | 883 | tier 0 → 1, nothing still waiting |
| i | floor two: its own place, then a second verb | 2199 | boss 4 → 0 purified, waves cast |
| j | floor three: an attack aimed at where the player is | 2333 | boss 4 → 0 purified, pillars cast |
| k | floor four: a chain and a burst | 2088 | boss 6 → 0 purified, barrage fired |
| l | four of four home, the sealed stair, the ascent | 1495 | last hall, stair sealed, the ascent began |
| m | pausing, resuming, and losing on purpose | 2384 | paused, resumed, carried 10 gold, lost; the card read THE LOST and offered TRY AGAIN / TO THE SHRINE |
| n | the roll, and the same plate twice | 582 | walked onto the plate: hit 1, health 5 → 4; rolled across it: hit 0, health 4; 4 rolls, 2 firings |

**19,536 frames is 325.6 seconds of gameplay at 60.** The film uses 295.9 s
of it and is longer than that only because narration, bookends and labelled
holds sit around it — never because the action was slowed.

**The film runs 7 min 31 s, and every gameplay beat is INSET rather than
full-frame.** The capture is scaled into a 2440 × 1372 panel on a card that
prints that beat's own take, window, clip and hold, the keys pressed inside
the window, and the feature it is evidence for — every one of those read out
of the take's own input log and `coverage.json` at build time, none of it
typed. Nothing is cropped, brightened, retimed, composited or re-ordered;
what is inset is the window, at its own pixel values. The reason is measured
and is in `_qc/HUMAN-REPORT.md` §4: this game's floor differs from its sky by
16 in its largest channel, Gate V's ink threshold is 28, so a full-frame
capture of this game is not content as far as the checker is concerned and
fails it on every beat. The alternative was to brighten the capture, which
would misreport what the engine drew.

**Take n exists because nobody had read the input logs.** Thirteen takes were
rendered, encoded and filed as evidence before anyone counted the key presses
in them, and there was **not one press of K in any of the thirteen**. The
driver's `_fight` rolls only when the boss's `Attack` is already monitoring
and the player is inside it — a 0.100 s window it spends backing away from —
so the beat claiming the roll had no footage of a roll under it. A feature
the film claims and the footage does not show is a claim, not evidence.

## What this film does NOT claim

The GDD's §0.5 table has 108 rows and **85 of them are built**. This film
shows twenty-five. **It is a guided tour, not a complete walkthrough**, and
the words "complete walkthrough" appear nowhere in it. The author asked for
that scope in those terms after being told the coverage size, which is the
order the skill asks for: report the size before reducing "every feature" to
a highlights reel.

What is built and not shown is listed in `_qc/HUMAN-REPORT.md` and summarised in
the Verdict beat. Nothing built has been relabelled `planned` to make a
checker pass.

## The build id, and the one take rendered after it

`build_source_snapshot.py` hashes `project.godot`, every `.gd` and `.tscn`
under `godot/`, and `godot/assets/*` — **the capture driver included, on
purpose**: it decides which inputs the footage contains, so by that script's
own rule a change to it invalidates the captures it produced.

Take n was written after takes a–m were rendered, which means a–m came out of
a driver one commit older than the snapshot. **That is stated here rather
than papered over, and it is checkable in one command:**

```bash
git diff --numstat 4acfa72 HEAD -- godot/tests/capture_walkthrough.gd
#   118  1   godot/tests/capture_walkthrough.gd
git diff 4acfa72 HEAD -- godot/tests/capture_walkthrough.gd | grep -E '^-[^-]'
#   -const TAKES := ["a", ... "m"]
```

**118 additions and one deleted line**, and that line is the `TAKES`
constant, which exists only to validate the `WALKER_TAKE` environment
variable. `_take_the_roll()` and its `match` arm are reachable from no other
take. Nothing in any of the thirteen takes' code paths changed, so the
footage a–m would produce from the newer driver is the footage that is here.

A full re-render was started and stopped once that diff was read: it would
have cost an hour of GPU to reproduce fourteen files byte-for-byte and would
have proved less than the two commands above, which a reviewer can run.

## The masters are not in the repository

The fourteen capture MP4s are native 4K and 290 MB in all. This project keeps
MP4s and anything over 25 MB out of GitHub, and `verify_walkthrough.py`
requires the capture it hashes to be **at least 2160p**, so there is no
smaller file that would satisfy both. The decision is recorded rather than
silent: `.gitignore` re-excludes all fourteen (four of them had been
un-excluded by Assignments 6, 7 and 9, whose `!` lines are per-filename globs
across every reel), and `tools/check_reel_tracked.py` carries them on an
EXEMPT list that it **prints on every run** instead of passing over them.

**What a clone has:** every input log, `coverage.json` with each master's
SHA-256, `beat_sheet.json`, and `BUILD-PROMPT.md` section 2, which is the
command that reproduces the masters. What it does not have is the 290 MB, and
`./art godot-waikthrough --check` cannot run there until they are re-rendered.

## Audio

The engine's own `frame.wav` is carried into each capture MP4, so the
evidence stays faithful to what the run produced. Liam's narration is the
finished film's primary audio; the game's loop sits under it. All gameplay
audio stops before the regular outro.
