#!/usr/bin/env python3
"""Write the Assignment 10 WALKTHROUGH film's beat_sheet.json.

    python -X utf8 scripts/build_walkthrough_beat_sheet.py

Same two-pass rule as Assignment 7's and Assignment 9's builders. The first
pass writes the sheet with estimated durations so `generate_audio_kokoro.py`
has narration to measure; that script writes `actual_duration_s` and
`audio_file` back. Running this again carries the measured seconds forward.
**Run it twice, and not a third time.**

**`scripts/finalise_beat_timing.py` and `scripts/fit_beat_panels.py` must NOT
be run** -- both are carried-over scripts that `chdir` into
walker-ninja-TiantongZhang.

**Every gameplay window is CHECKED against the capture it names.** A beat
declares `window_s` into a take's MP4; this script probes that MP4's real
duration, refuses a window that runs past the end of it, and prints the keys
the driver actually pressed inside the window, read out of that take's own
input log. A window is a claim about footage, and a claim nobody checked is
how a beat comes to describe a take that was re-rendered shorter.
"""
from __future__ import annotations

import io
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
REEL = ROOT / "youtube/claude-liam-walker-the-lost-walkthrough"
# The outro card clips a title longer than about thirty characters: the
# thirty-two-character version was Gate V's other edge-bleed BLOCKER, off
# the right edge. The five reels that pass run 25 to 30. "Played" is also
# the film's own claim about itself, where "Walkthrough" is the one word
# CAPTURE.md says this film has no right to.
TITLE = "TheLostPlayed_TiantongZhang"
SLUG = "claude-liam-walker-the-lost-walkthrough"
TOPIC = "WALKER - THE LOST, PLAYED"

# Kokoro's measured rate on this project's last three films, used only until
# the real audio exists: about 2.6 words a second at am_onyx.
WORDS_PER_SECOND = 2.6


def seconds_for(text: str) -> float:
    return round(max(3.0, len(text.split()) / WORDS_PER_SECOND), 2)


def footage(take: str, window: list[float], marks: list[tuple[str, str]]) -> dict:
    return {
        "type": "FOOTAGE",
        "class": "SHOW",
        "source": "capture",
        "motion": "gameplay",
        "capture": "take-%s" % take,
        "evidence_media": "capture/take-%s.mp4" % take,
        "window_s": window,
        "show": [{"at": at, "event": event} for at, event in marks],
    }


def graphic(pattern: str, props: dict, motion: str,
            marks: list[tuple[str, str]]) -> dict:
    return {
        "type": "GRAPHIC",
        "class": "SHOW",
        "source": "remotion",
        "motion": motion,
        "show": [{"at": at, "event": event} for at, event in marks],
        "remotion": {"pattern": pattern, "props": props},
    }


# ---------------------------------------------------------------------------
# The gameplay windows, in seconds into each take's own MP4.
#
# **Authored against the input logs, not guessed.** `--windows` prints every
# key the driver pressed in each take with its tick time, which is what these
# were read off; `main()` refuses a window that runs past the real file.
WINDOWS: dict[str, tuple[str, list[float]]] = {
    # **Authored against the input logs, not against a guess.**
    # `--windows` prints every key the driver pressed with the second it was
    # pressed at, and every bound below sits on one of those numbers. The
    # first table in this file was guessed before the takes were rendered and
    # it held a final frame for 43% of the film.
    "B02": ("a", [0.10, 3.60]),    # two DOWNs: 1.2 s, 2.1 s
    "B03": ("a", [3.60, 7.35]),    # UP 3.1 s, ENTER 4.0 s, ESC 5.7 s
    "B04": ("b", [0.10, 2.60]),    # the hall before anyone is spoken to
    "B05": ("b", [2.60, 10.60]),   # E 2.4 s, E 4.7 s, ESC 6.5 s
    "B06": ("c", [0.15, 5.60]),    # first swing 2.9 s, first jump 4.8 s
    "B07": ("c", [5.60, 10.20]),   # four swings, 6.7 .. 9.3 s
    "B08": ("c", [10.20, 15.80]),  # the trap, and the jump at 11.5 s
    "B09": ("d", [3.00, 20.50]),   # E on the chest at 14.2 s
    "B10": ("f", [0.40, 12.30]),   # six E, 1.7 .. 9.5 s
    "B11": ("g", [0.40, 10.50]),   # four bolts, 3.0 .. 5.7 s
    "B12": ("h", [0.20, 14.60]),   # seven E, 2.7 .. 11.4 s
    "B13": ("e", [8.00, 24.00]),  # the arch, then the arena
    "B14": ("n", [0.30, 9.60]),    # walked in 0.7 s, rolled across it 5.08 s
    "B15": ("e", [24.00, 38.50]),  # the fight to zero, and the purification
    "B16": ("e", [38.50, 48.70]),  # the key walked onto, then the door
    "B16B": ("i", [2.00, 17.00]),  # floor two, its crawlers, chest at 15.98 s
    "B17": ("i", [17.00, 36.50]),  # the volley, and the jumps at 27.9 .. 31.4
    "B17B": ("j", [2.00, 17.00]),  # floor three, the climb, chest at 9.80 s
    "B18": ("j", [17.00, 38.70]),  # the pillar and the bolt
    "B18B": ("k", [2.00, 16.00]),  # floor four, the temple, chest at 7.13 s
    "B19": ("k", [16.00, 34.60]),  # the chain and the barrage
    "B20": ("m", [0.30, 12.00]),    # ESC 3.7 s, ESC 6.0 s -- paused, resumed
    "B21": ("m", [21.00, 39.65]),  # the death, and the LOST card at 35.5 s
    "B22": ("l", [0.30, 11.00]),   # four home, the stair sealed
    "B23": ("l", [11.00, 24.80]),  # the last script, and the ascent
}

ASK = (
    "Please use Walker to convert my game design document about The Lost - a "
    "side-view dungeon crawler where four adventurers went down before you and "
    "the miasma corrupted rather than killed them - into a playable Godot "
    "project. Four themed floors, a boss on each one who is a person "
    "underneath, and a hall upstairs that fills with the people you bring "
    "back. Every hazard announces itself before it can hurt you, and the one "
    "defensive move is a roll."
)

# **Eight lines, and the number is a constraint, not a preference.** The
# ClaudeVerdictArtifact card is a fixed height: thirteen lines overflowed it
# top and bottom and Gate V called it an edge-bleed BLOCKER on the second
# compile of this film. Every passing reel in this repository uses eight or
# nine. Two claims in the thirteen-line version were also WRONG, and both
# were the kind a longer list hides: "58 built features" not shown is 85 - 25
# = **60**, and **MP is not built at all** - it is one of the twenty-one the
# GDD proposes and the game never got, so it could not be a built feature the
# film left out. The examples now come from `_qc/HUMAN-REPORT.md` section 2,
# which counted that list rather than remembering it. The card numbers
# every line, so a continuation line reads as a finding of its own and a
# line much past 75 characters runs off the right edge: eight lines, each
# whole, each short.
VERDICT_LINES = [
    "WORKS, FILMED   25 features, every one driven through the real input map",
    "WORKS, HEADLESS 4,605 assertions across 33 suites, 0 failures",
    "SHOWN           25 of the 85 built. The design table has 108 rows.",
    "NOT SHOWN       60 built rows - the save rules, the hit stop, the shaders",
    "DEFECT, LEFT    the arm keys sit 1-2 px off the redrawn torso",
    "NOT BUILT       floor two's sinking ground; one loop of music, not four",
    "UNTESTED        no launch-to-ending session with a stopwatch on it",
    "NOT CLAIMED     a complete walkthrough. Those words are nowhere in it.",
]

TURN = (
    "Please add floor two's sinking ground to The Lost: a platform that holds "
    "for a count and then drops, so that the ground is a timer rather than a "
    "place. Keep the existing jump numbers - 39 px of step, 58 px of level gap "
    "- and make the floor assert it is still crossable with the platform in "
    "its worst state, not its best."
)

BEATS: list[dict] = [
    {
        "id": "B00", "act": "ASK",
        "note": "WALKER BOOKEND 1/4 - ClaudeComposerAsk. The prompt is a "
                "reconstruction and is said aloud to be one.",
        "text": "Sawubona - this is Liam, in for Bear. The prompt on screen "
                "is a reconstruction. It was never sent, and I am telling you "
                "that before you read it. What is underneath it is real: a "
                "side-view dungeon crawler in Godot four, four floors, four "
                "bosses you cure rather than kill, and a hall that fills up "
                "with the people you bring back. This is a guided tour of "
                "twenty-five features. It is not the complete walkthrough, and "
                "I will tell you what is missing before the end.",
        "shot": ("graphic", "ClaudeComposerAsk", "type-on", [
            ("0.03", "composer card fades in"),
            ("0.14", "greeting lands"),
            ("0.34", "the Walker prompt types on"),
            ("0.84", "RECONSTRUCTION label holds"),
        ]),
    },
    {
        "id": "B01", "act": "RESULT",
        "note": "WALKER BOOKEND 2/4 - what was actually built, with the "
                "slice's limits rather than the document's promises.",
        "text": "Here is what exists. One room scene and four floor "
                "resources, so a floor is an argument rather than a copy of "
                "the room. Eighty-five of the design document's hundred "
                "and eight features are built; this film shows twenty-five "
                "of them. The limits "
                "are real and I will name them now rather than at the end: "
                "floor two's sinking ground was never built, the music is one "
                "loop instead of one per floor, and the merchant upgrades a "
                "sword but sells nothing.",
        "shot": ("graphic", "BrutalistHesitantWriter", "type-on", [
            ("0.08", "the overview types on"),
            ("0.52", "the correction lands"),
            ("0.86", "the context card holds"),
        ]),
    },
    {
        "id": "B02", "act": "SHOW", "take": "a",
        "note": "SHOW 1/25. take a. The title screen, by keyboard alone.",
        "text": "The title screen takes a keyboard and nothing else. The "
                "focus ring is visible, and the best clear under it - "
                "fourteen point nine three seconds - came off disk, from a "
                "run that happened.",
        "marks": [("0.05", "the focus ring sits on CONTINUE"),
                  ("0.35", "DOWN moves it to NEW GAME"),
                  ("0.75", "DOWN again, to QUIT")],
    },
    {
        "id": "B03", "act": "SHOW", "take": "a",
        "note": "SHOW 2/25. take a. The destructive button asks first, and "
                "the A3 Blender asset turns behind it.",
        "text": "NEW GAME asks before it erases: the button becomes the "
                "question, and arrowing away backs out of it. Behind the "
                "card, that turning relic is a Blender model in a "
                "sub-viewport.",
        "marks": [("0.10", "UP returns the ring to NEW GAME"),
                  ("0.36", "the button becomes ERASE THE HALL?"),
                  ("0.72", "ESC backs out and the hall is untouched")],
    },
    {
        "id": "B04", "act": "SHOW", "take": "b",
        "note": "SHOW 3/25. take b. The hall IS the progress bar - GDD 2, "
                "[decided] twice.",
        "text": "This is the hall, and it is the progress bar. One coloured "
                "figure, three grey outlines. Nothing in this room prints a "
                "count.",
        "marks": [("0.08", "one coloured figure among three outlines"),
                  ("0.50", "the player walks past all four places"),
                  ("0.88", "no number appears anywhere")],
    },
    {
        "id": "B05", "act": "SHOW", "take": "b",
        "note": "SHOW 4/25. take b. One key, three meanings, and the room "
                "decides the order.",
        "text": "E talks, and an open box swallows that same key to advance "
                "the line. A line may notice who is home. No line is "
                "allowed to say how many.",
        "marks": [("0.08", "E opens the box"),
                  ("0.42", "E again advances the script"),
                  ("0.78", "ESC closes the box, not the game")],
    },
    {
        "id": "B06", "act": "SHOW", "take": "c",
        "note": "SHOW 5/25. take c. Movement, measured rather than derived.",
        "text": "Floor one. The jump lands on thirty-nine pixels of step - "
                "measured by driving the real player, not derived. The "
                "formula says thirty-seven and a half, and that pixel and a "
                "half decides whether a ledge is reachable.",
        "marks": [("0.10", "the player accelerates east"),
                  ("0.55", "a jump clears the first ledge")],
    },
    {
        "id": "B07", "act": "SHOW", "take": "c",
        "note": "SHOW 6/25. take c. The swing is a commitment.",
        "text": "The swing is eighteen frames and it cannot be cancelled, "
                "restarted or turned. That commitment is the whole combat "
                "system.",
        "marks": [("0.15", "the first minion is cut down"),
                  ("0.60", "the swing plays to its end before anything else")],
    },
    {
        "id": "B08", "act": "SHOW", "take": "c",
        "note": "SHOW 7/25. take c. The hazard announces itself - the pitch's "
                "own promise.",
        "text": "The plate warns for four tenths of a second before it "
                "strikes, and it arms off the player's own collision layer. "
                "Watch the driver wait rather than run through the warning.",
        "marks": [("0.20", "the plate lights and the bands run"),
                  ("0.50", "the spikes come up on empty ground"),
                  ("0.80", "the player crosses during the cooldown")],
    },
    {
        "id": "B09", "act": "SHOW", "take": "d",
        "note": "SHOW 8/25. take d. The absence of an inventory IS the "
                "feature - GDD 7.2, [decided].",
        "text": "Chests open on interact and spit their contents into the "
                "room as physical objects. There is no inventory screen, and "
                "the absence is the feature: the gold counter moves because "
                "the player walked over the coins. Opening takes two "
                "hundred milliseconds - chosen, not derived: shorter than "
                "the roll, so a chest is never a bigger commitment than "
                "this game's one defensive move.",
        "marks": [("0.15", "the lid opens"),
                  ("0.35", "the coins arc out into the room"),
                  ("0.70", "the counter moves as they are walked over")],
    },
    {
        "id": "B10", "act": "SHOW", "take": "f",
        "note": "SHOW 9/25. take f. A weapon changes what a swing DOES.",
        "text": "The blacksmith hands over a staff. Notice the order - "
                "the player is already holding it on the frame the box "
                "opens, so the line confirms a change rather than promising "
                "one. A weapon changes what a swing does. It never changes "
                "the swing.",
        "marks": [("0.25", "the box opens on the forge, not on the gift"),
                  ("0.60", "the blade on the player's back has already gone")],
    },
    {
        "id": "B11", "act": "SHOW", "take": "g",
        "note": "SHOW 10/25. take g. Neither weapon is the upgrade.",
        "text": "The staff reaches two hundred and sixteen pixels against "
                "the sword's forty, on the same clip. The bolt masks the "
                "world as well as the enemy - so a floor with ledges in it "
                "is a floor where the staff misses.",
        "marks": [("0.20", "the bolt leaves on the swing's own frame"),
                  ("0.65", "it travels far past the sword's reach")],
    },
    {
        "id": "B12", "act": "SHOW", "take": "h",
        "note": "SHOW 11/25. take h. Earning and collecting are two "
                "questions.",
        "text": "The mark over the merchant's head means a sword upgrade "
                "is owed. What the roster has earned and what he has handed "
                "over are two different questions - one derived, one written "
                "to the save - and the mark goes out when he hands it over. "
                "Three tier files all say sword, so the save holds the "
                "line and never the id.",
        "marks": [("0.08", "the mark is up before anyone speaks"),
                  ("0.55", "the tier is handed over"),
                  ("0.90", "the mark is gone")],
    },
    {
        "id": "B13", "act": "SHOW", "take": "e",
        "note": "SHOW 12/25. take e. The approach and the arena.",
        "text": "Past the arch the room changes. No wall moved - the "
                "arena is carved out of the nineteen hundred and twenty "
                "pixels the room "
                "has always had. The boss is scaled by widening its hurtbox "
                "and nothing else; the body box stays ten by twenty-eight, "
                "the box every jump number in this project was measured against.",
        "marks": [("0.15", "the arch, and the weeds past it"),
                  ("0.55", "the boss is the size of the thing it is")],
    },
    {
        "id": "B14", "act": "SHOW", "take": "n",
        "note": "SHOW 13/25. take n. One property on one node.",
        "text": "The roll is three tenths of a second and it cannot be "
                "steered. The same plate, crossed twice. Walked into: it "
                "warns, fires, and takes a health. Rolled across: the "
                "spikes come up through nobody.",
        "marks": [("0.16", "walked into it: a health gone"),
                  ("0.51", "rolled across it: untouched"),
                  ("0.77", "three more, on open ground")],
    },
    {
        "id": "B15", "act": "SHOW", "take": "e",
        "note": "SHOW 14/25. take e. The premise, paid off.",
        "text": "At zero health the boss does not die. The monster "
                "becomes the person, he turns to face you, and the music "
                "stops on the frame the hit lands - not a fade, not a "
                "stinger. The miasma corrupts rather than kills. Nothing else "
                "about the fight changes: one flag decides exactly two "
                "things.",
        "marks": [("0.20", "the last pip goes out"),
                  ("0.40", "the monster becomes the man"),
                  ("0.60", "the music stops")],
    },
    {
        "id": "B16", "act": "SHOW", "take": "e",
        "note": "SHOW 15/25. take e. Falling is not winning.",
        "text": "The key is thrown rather than placed, and the floor is "
                "not cleared until it goes through the door at the far end. "
                "Falling is not winning - the game asks the scene whether "
                "there is a door in it rather than trusting a flag.",
        "marks": [("0.10", "the key is thrown and lands"),
                  ("0.40", "the player walks onto it"),
                  ("0.85", "the door takes it")],
    },
    {
        "id": "B16B", "act": "SHOW", "take": "i",
        "note": "SHOW 16/25. take i. A floor is its own place, not a recolour.",
        "text": "Each floor is one scene and a different resource: its own "
                "palette, its own light direction, its own small monsters. "
                "Floor two is lit from below over basalt seams and its "
                "crawlers are smaller than floor one's slimes - smaller "
                "hurtbox, same walker, because scaling a monster must not "
                "change the box the jump numbers were measured against.",
        "marks": [("0.15", "lit from below, which no other floor is"),
                  ("0.55", "the crawlers, and a chest on the way"),
                  ("0.85", "the arch into a second arena")],
    },
    {
        "id": "B17", "act": "SHOW", "take": "i",
        "note": "SHOW 17/25. take i. One tree, a second verb.",
        "text": "Floor two is the same behaviour tree with one more "
                "branch. The robot swings and it fires, and three bounds "
                "make the wave a phase rather than a wall: it cannot shoot "
                "further than it sees, the wave outruns you, and the "
                "cooldown is longer than the band takes to cross - so "
                "walking at it is always an answer. The tree is the same on "
                "all four floors - a floor that names no wave falls "
                "straight through the branch.",
        "marks": [("0.20", "the wave leaves the cannon's own bore"),
                  ("0.50", "the player closes through the gap"),
                  ("0.85", "the robot becomes Vashti")],
    },
    {
        "id": "B17B", "act": "SHOW", "take": "j",
        "note": "SHOW 18/25. take j. Verticality and sightlines.",
        "text": "Floor three is the one with height in it: seven ledges, "
                "raking light, and a boss who sees you from two hundred and "
                "eighty pixels - most of a screen. Being noticed early is "
                "the hazard here, and he pays for it with the slowest walk "
                "in the game. The light rakes in from the side - four "
                "floors, four directions, and no number on screen.",
        "marks": [("0.20", "the climb, and the light across it"),
                  ("0.60", "the skeletons on the approach"),
                  ("0.90", "he has seen you from the far end")],
    },
    {
        "id": "B18", "act": "SHOW", "take": "j",
        "note": "SHOW 19/25. take j. An attack that is not aimed at a "
                "distance.",
        "text": "Floor three has the first attack in this game that is not "
                "aimed at a distance. A blade reaches and a bolt flies, and "
                "both of them start where the enemy is. The pillar starts "
                "where the player is. Backing away does not answer it; moving "
                "does, and half a second of warning is forty-eight pixels of "
                "walking. A jump does not clear it either: the column is "
                "forty-eight pixels against a measured apex of thirty-nine, "
                "so the top of your jump is still nine pixels short of "
                "clearing it.",
        "marks": [("0.25", "the floor lights under the player"),
                  ("0.45", "the player walks out of the column"),
                  ("0.70", "the fire comes up on empty ground")],
    },
    {
        "id": "B18B", "act": "SHOW", "take": "k",
        "note": "SHOW 20/25. take k. It looks safe, and it is not.",
        "text": "Floor four is a clean white temple with an even gold wash, "
                "no torches and no broken lip - the friendliest-looking room "
                "in the game. Its pilgrims are the first small monsters in "
                "this game that shoot back, and that is the joke the design "
                "document asked for.",
        "marks": [("0.20", "the temple, and nothing menacing in it"),
                  ("0.55", "a pilgrim opens its book"),
                  ("0.88", "the bishop, twice the reach of floor one")],
    },
    {
        "id": "B19", "act": "SHOW", "take": "k",
        "note": "SHOW 21/25. take k. A commitment the tree cannot walk out "
                "of.",
        "text": "The bishop swings twice and fires three times, and both "
                "commitments are finished by the clock rather than by the "
                "tree - so a chain cannot be walked out of. The answer to "
                "the chain is the roll as a distance: thirty-three pixels of "
                "travel against twenty-eight of reach. The answer to the "
                "barrage is airtime. A stagger breaks a chain and not a "
                "burst, and a broken commitment starts its cooldown.",
        "marks": [("0.20", "two blows, two tenths apart"),
                  ("0.55", "three shots in a row"),
                  ("0.90", "the bishop becomes Isolde")],
    },
    {
        "id": "B20", "act": "SHOW", "take": "m",
        "note": "SHOW 22/25. take m. Nothing in this project had ever paused.",
        "text": "Nothing in this project had ever paused before this "
                "assignment. The guard decides on a frame counter rather "
                "than on accumulated time, so a pause that stops physics is "
                "invisible to it - a prediction before it was a test.",
        "marks": [("0.25", "ESC stops the room"),
                  ("0.75", "ESC again, and it resumes where it was")],
    },
    {
        "id": "B21", "act": "SHOW", "take": "m",
        "note": "SHOW 23/25. take m. Losing, and three things the game "
                "refuses to do about it.",
        "text": "And this is losing, with the sword down on purpose. "
                "There is no game-over screen - the card sits over the room "
                "you died in, and the gold is lost rather than dropped. The "
                "two doors are not the two a cleared floor offers. Gold is "
                "the earning half of a loop whose other half is not built - "
                "the merchant reforges free and sells nothing - so what "
                "death takes has nothing to buy, and the gamble this "
                "design names has no stake in it.",
        "marks": [("0.25", "health reaches zero"),
                  ("0.50", "THE LOST, over the room itself"),
                  ("0.80", "TRY AGAIN and TO THE SHRINE")],
    },
    {
        "id": "B22", "act": "SHOW", "take": "l",
        "note": "SHOW 24/25. take l. Four of four, and the room still prints "
                "no number.",
        "text": "Four of four. The stair seals - the builder would otherwise "
                "send you back down to floor four - and the hall still prints "
                "no count. It just has four people standing in it instead of "
                "none - and the four places were reserved from the first "
                "launch.",
        "marks": [("0.10", "four coloured figures, no outlines left"),
                  ("0.55", "the stair reads NO WAY DOWN")],
    },
    {
        "id": "B23", "act": "SHOW", "take": "l",
        "note": "SHOW 25/25. take l. The ending.",
        "text": "Everybody except the goddess goes up. She does not come down "
                "and she does not fight; her protection is the in-fiction "
                "reason you respawn, which is why the character who explains "
                "dying is the one the design made responsible for it. "
                "Reading her last script to its end starts the ascent.",
        "marks": [("0.20", "the last script runs out"),
                  ("0.45", "the four rise"),
                  ("0.85", "the veil comes up and she stays")],
    },
    {
        "id": "B24", "act": "VERDICT",
        "note": "WALKER BOOKEND 3/4 - Verdict. Observed working features are "
                "separated from defects, untested claims and planned work.",
        "text": "The verdict. Everything in this film was played through the "
                "real input map - nothing was teleported, no health was "
                "written, no collision layer was switched off. Four thousand "
                "six hundred and five headless assertions pass across "
                "thirty-three suites. Twenty-five features shown of eighty-five "
                "built, which is why the words complete walkthrough appear "
                "nowhere in it. One defect is shipped knowingly: after the "
                "character was redrawn, two arm keys sit a pixel or two off "
                "the new torso. And the largest untested claim is not in the "
                "code at all - nobody has played this game from the title "
                "screen to the ending in one sitting.",
        "shot": ("graphic", "ClaudeVerdictArtifact", "artifact-reveal", [
            ("0.06", "the artifact card opens"),
            ("0.40", "the NOT SHOWN rows land"),
            ("0.80", "the UNTESTED row holds alone"),
        ]),
    },
    {
        "id": "B25", "act": "TURN",
        "note": "WALKER BOOKEND 4/4 - Your Turn. One concrete experiment, "
                "from this repository's own unbuilt list. Liam signs off "
                "here, before the final card.",
        "text": "Your turn. The design document asks for one thing this build "
                "never got: floor two's ground is supposed to be a timer. "
                "Here is the prompt, and the hard part is in its second half "
                "- keep the jump numbers, and make the floor prove it is "
                "still crossable with the platform in its worst state rather "
                "than its best. A floor that is only crossable at the right "
                "moment is a floor that eighty-two passing checks will call "
                "fine. That happened here once already. This has been Liam, "
                "in for Bear.",
        "shot": ("graphic", "ClaudeComposerAsk", "type-on", [
            ("0.05", "the composer card returns"),
            ("0.30", "the prompt types on"),
            ("0.82", "the sign-off lands")],
        ),
    },
    {
        "id": "B26", "act": "OUTRO",
        "note": "Regular outro, OUTRO-LOCK.md. No narration, no gameplay "
                "audio, the existing slug-seeded jingle only.",
        "text": "",
        "shot": ("graphic", "ClaudeTitleOutro", "hold", [
            ("0.10", "the locked card holds, jingle only")]),
    },
]


def probe_seconds(path: Path) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=nw=1:nk=1", str(path)],
        capture_output=True, text=True)
    if out.returncode != 0 or not out.stdout.strip():
        raise SystemExit("ffprobe could not read %s" % path)
    return float(out.stdout.strip())


def log_rows(take: str) -> list[dict]:
    path = REEL / "capture" / ("take-%s-inputs.jsonl" % take)
    if not path.is_file():
        return []
    rows = []
    for line in io.open(path, encoding="utf-8"):
        line = line.strip()
        if line:
            rows.append(json.loads(line))
    return rows


def print_windows() -> int:
    """Print every input the driver pressed, per take, so the windows above
    can be authored against the footage instead of against a guess."""
    for take in sorted({t for t, _ in WINDOWS.values()}):
        rows = log_rows(take)
        print("--- take %s: %d inputs ---" % (take, len(rows)))
        for row in rows:
            # `ui_cancel` cannot be delivered as a keycode from a SceneTree
            # script, so the pause is logged under its ACTION name and the
            # row has no "key" at all. The first version of this loop raised
            # KeyError on take m and printed nothing for any take after it.
            name = row.get("key") or ("@" + str(row.get("action", "?")))
            print("   %7.3f  %-10s %s" % (row["t"], name,
                                          "down" if row["down"] else "up"))
    return 0


def main() -> int:
    if "--windows" in sys.argv:
        return print_windows()

    old = {}
    sheet_path = REEL / "beat_sheet.json"
    if sheet_path.is_file():
        for beat in json.load(io.open(sheet_path, encoding="utf-8"))["beats"]:
            old[beat["beat_id"]] = beat

    beats = []
    measured = False
    problems = []
    for spec in BEATS:
        bid = spec["id"]
        text = spec["text"]
        # **The hold is sized against the MEASURED narration once there is
        # one.** `seconds_for()` is a words-per-minute guess and it is only
        # right by luck; the first version of this loop sized every hold
        # against the guess even on a second pass, so a beat whose real
        # narration came in four seconds short held four seconds too long
        # and the beat sheet said nothing. Kokoro's number is ground truth
        # and it is used the moment it exists for THIS text.
        was_now = old.get(bid)
        measured_s = None
        if was_now and was_now.get("narration_text") == text:
            measured_s = was_now.get("actual_duration_s")
        estimate = float(measured_s) if measured_s else (
            seconds_for(text) if text else 5.0)

        if "take" in spec:
            take, window = WINDOWS[bid]
            if take != spec["take"]:
                problems.append("%s: WINDOWS says take %s, the beat says %s"
                                % (bid, take, spec["take"]))
            clip = REEL / "capture" / ("take-%s.mp4" % take)
            if clip.is_file():
                real = probe_seconds(clip)
                if window[1] > real + 0.001:
                    problems.append(
                        "%s: window ends at %.2f s but take %s is %.2f s long"
                        % (bid, window[1], take, real))
            else:
                problems.append("%s: capture/take-%s.mp4 is not there yet"
                                % (bid, take))
            shot = footage(take, window, spec["marks"])
            shot["clip_s"] = round(window[1] - window[0], 6)
            # **A labelled hold on the final frame, never a slower clip.**
            # The capture contract is explicit: keep the real precondition ->
            # input -> result interval at normal simulation speed, and if the
            # narration needs more time, extend a labelled hold rather than
            # the action. The stock compiler's ordinary footage path will
            # centre-cut and SLOW video to fit a longer narration window,
            # which on gameplay evidence is a retime of the thing being
            # claimed. So the hold is authored here and the ratio is the
            # beat's own.
            hold = round(max(0.0, estimate - shot["clip_s"]), 6)
            shot["hold_s"] = hold
            if hold > 0.0:
                shot["hold_note"] = (
                    "final-frame hold, %.1f s. The action runs at 1.0x; only "
                    "the last frame is held." % hold)
        else:
            kind, pattern, motion, marks = spec["shot"]
            props = {"durationSeconds": estimate}
            if pattern == "ClaudeComposerAsk":
                props.update({
                    "greeting": "Sawubona, Liam",
                    "topic": TOPIC,
                    "segment": ("The Lost, played" if bid == "B00"
                                else "Your turn"),
                    "command": ASK if bid == "B00" else TURN,
                    "runningText": ("RECONSTRUCTION - this prompt was never sent"
                                    if bid == "B00" else "YOUR TURN"),
                    "modelLabel": "Claude Opus 5",
                    "effortLabel": "High",
                })
            elif pattern == "BrutalistHesitantWriter":
                # **The card is not the narration.** `text` here is what is
                # TYPED on screen, and the first version passed the whole
                # narration string, which is a wall of words nobody reads
                # while Liam is already saying them. Short lines, and the
                # one correction the pattern exists for is the film's own
                # thesis: it types "the complete walkthrough" and takes it
                # back. `triggerWords` and `replacementWords` are STRINGS --
                # arrays render as nothing and fail silently.
                props.update({
                    "text": "One room scene. Four floor resources.\n"
                            "Four bosses you cure, not kill.\n"
                            "85 of the design's 108 features are built.\n"
                            "What follows is the complete walkthrough.\n"
                            "Floor two's ground still never sinks.",
                    "triggerWords": "the complete walkthrough",
                    "replacementWords": "a guided tour of twenty-five",
                    "charMs": 16,
                    "face": "serif",
                    "fontSize": 62,
                    "lineSpacing": 1.35,
                    "align": "left",
                    "yOffset": -70,
                    "contextTitle": "What was built",
                    "contextItems": [
                        {"label": "By hand",
                         "detail": "The design, every tuning verdict, "
                                   "and the game actually played."},
                        {"label": "By Claude",
                         "detail": "The code, the tests, the captures, "
                                   "this film."},
                    ],
                    "brandLabel": "@NikBearBrown",
                })
            elif pattern == "ClaudeVerdictArtifact":
                props.update({
                    "artifactTitle": "Verdict",
                    "artifactHeading": "The Lost - twenty-five features, played",
                    "brandLabel": "@NikBearBrown",
                    "artifactLines": VERDICT_LINES,
                })
            elif pattern == "ClaudeTitleOutro":
                props.update({"title": TITLE, "slug": SLUG})
            shot = graphic(pattern, props, motion, marks)

        beat = {
            "beat_id": bid,
            "act": spec["act"],
            "role_note": spec["note"],
            "narration_text": text,
            "voice": "am_onyx",
            "engine": "kokoro",
            "estimated_duration_s": estimate,
            "shot": shot,
        }
        # **A beat with no words needs `audio_policy` to say so.** Without it
        # the compositor goes looking for `mp3/beat-<id>.mp3`, does not find
        # the file Kokoro had no reason to write, and REFUSES the whole film.
        # It is the one key that distinguishes a silent card from a beat
        # whose narration failed to render.
        if not text.strip():
            beat["audio_policy"] = "silence"
        # Carry the measured seconds forward for any beat whose words did not
        # change; drop the render stamp of any beat whose words did.
        was = old.get(bid)
        if was and was.get("narration_text") == text:
            if was.get("actual_duration_s"):
                beat["actual_duration_s"] = was["actual_duration_s"]
                # **The outro has no narration and must not claim an mp3.**
                # Naming one for a beat with no words made the compositor
                # refuse the whole film with `missing required audio or
                # media: mp3/beat-B26.mp3` -- a file Kokoro had no reason to
                # write, for a card OUTRO-LOCK.md says carries the jingle and
                # nothing else.
                if text.strip():
                    beat["audio_file"] = was.get(
                        "audio_file", "mp3/beat-%s.mp3" % bid)
                    measured = True
            if was.get("render_duration_s"):
                beat["render_duration_s"] = was["render_duration_s"]
        # **Carry a slate's render stamp, but only if its PROPS are identical.**
        # `remotion_scenes.py` writes `shot.remotion.rendered` and this builder
        # was dropping it on every rebuild, so four already-rendered cards
        # looked unrendered while their MP4s sat in `media/`. Comparing the
        # narration alone is not enough: B01's card text lives in its props and
        # changed without a word of narration moving, and a stamp carried over
        # that change would point at a picture of the old card.
        if was:
            old_rem = ((was.get("shot") or {}).get("remotion") or {})
            new_rem = (beat["shot"].get("remotion") or {})
            if (old_rem.get("rendered") and new_rem
                    and old_rem.get("pattern") == new_rem.get("pattern")
                    and old_rem.get("props") == new_rem.get("props")):
                new_rem["rendered"] = old_rem["rendered"]
            if was.get("build"):
                beat["build"] = was["build"]
        beats.append(beat)

    sheet = {
        "metadata": {
            "title": TITLE,
            "slug": SLUG,
            "topic": TOPIC,
            "kind": "walkthrough",
            "playlist": "Brutalist",
            "brand": "claude-liam",
            "audience": "Course reviewers, and a Godot programmer deciding "
                        "whether a design document survived contact with a "
                        "build",
            "register": "Teach",
            "engine": "kokoro",
            "voice": "am_onyx",
            "voice_kokoro": "am_onyx",
            "palette": "claude",
            "style_preset": "claude",
            "ground": "#FAF9F5",
            "aspect_ratio": "16:9",
            "fit": "contain",
            "captions": False,
            "channel_title": "@NikBearBrown",
            "channel": "@NikBearBrown",
            "folderLabel": "@NikBearBrown",
            "greeting": "Sawubona, Liam",
            "greeting_note": "hello lexicon: Sawubona (Zulu), one word. "
                             "Wagwan is Bear's alone.",
            "mode": "walker",
            "game": "godot",
            "coverage_claim": "GUIDED TOUR, NOT A COMPLETE WALKTHROUGH. 22 of "
                              "85 built features are shown; the author agreed "
                              "to that scope after being told the size.",
            "structure": "Ask -> what was built -> 22 played features -> "
                         "Verdict -> Your Turn -> regular outro",
        },
        "beats": beats,
    }
    REEL.mkdir(parents=True, exist_ok=True)
    io.open(sheet_path, "w", encoding="utf-8", newline="\n").write(
        json.dumps(sheet, ensure_ascii=False, indent=2) + "\n")

    # **The film is longer than the narration.** A gameplay beat runs for as
    # long as its window, even when the words run out first -- four of them do
    # -- so summing `estimated_duration_s` alone under-reports the film and
    # under-reports it exactly where the footage is richest. Length is
    # clip + hold where there is footage, and the narration where there is not.
    def beat_seconds(b: dict) -> float:
        words = float(b.get("actual_duration_s") or b["estimated_duration_s"])
        shot = b.get("shot") or {}
        if shot.get("type") == "FOOTAGE":
            return float(shot["clip_s"]) + float(shot["hold_s"])
        return words

    total = sum(beat_seconds(b) for b in beats)
    gameplay = sum(b["shot"]["clip_s"] for b in beats
                   if b["shot"]["type"] == "FOOTAGE")
    print("wrote %s" % sheet_path)
    print("  %d beats, %s %.1f s (%d:%02d)"
          % (len(beats), "measured" if measured else "estimated",
             total, total // 60, total % 60))
    print("  %d gameplay beats, %.1f s of footage" % (
        sum(1 for b in beats if b["shot"]["type"] == "FOOTAGE"), gameplay))
    if total > 900:
        print("  OVER 15 MINUTES - the assignment's ceiling. Cut narration.")
    holds = [(b["beat_id"], b["shot"]["hold_s"], b["shot"]["clip_s"])
             for b in beats
             if b["shot"]["type"] == "FOOTAGE" and b["shot"]["hold_s"] > 0.05]
    if holds:
        held = sum(h for _, h, _ in holds)
        print("  %d beats hold a final frame, %.1f s in total (%.0f%% of the "
              "film):" % (len(holds), held, 100.0 * held / total))
        for bid, hold, clip in sorted(holds, key=lambda r: -r[1]):
            flag = "  <-- TRIM THE WORDS" if hold > clip else ""
            print("    %-4s %5.1f s held on %5.1f s of footage%s"
                  % (bid, hold, clip, flag))
    if problems:
        print("  WINDOW PROBLEMS:")
        for line in problems:
            print("    " + line)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
