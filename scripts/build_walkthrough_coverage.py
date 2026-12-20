#!/usr/bin/env python3
"""Author coverage.json for the A10 walkthrough reel.

Twenty-three of the twenty-five `action_s` below are NOT typed in: each is a key
press in a take's own input log, named by key and occurrence and resolved at
build time against `capture/take-<letter>-inputs.jsonl`. If a take is re-cut
and a press moves, this moves with it or fails loudly. Two are typed, because
no key marks them: take e's purification (the boss's last pip goes out on a
swing that is one of many) and take b's hall (the claim is what the room
shows, and nobody presses anything to show it). Each carries the reason it is
typed beside it, rather than being anchored to a press that does not mean it.

Beat ids are not typed in either: each interval is filed under the gameplay
beat whose window contains its action, read back from beat_sheet.json. Re-cut
the body and the evidence re-files itself instead of pointing at a beat that
has moved.

Observations and riffs are written by hand against what the takes show; the
script will not invent them.

    python scripts/build_walkthrough_coverage.py youtube/claude-liam-walker-the-lost-walkthrough
"""
from __future__ import annotations

import argparse
import hashlib
import io
import json
from pathlib import Path
import subprocess
import sys

GAME = "walker-the-lost-TiantongZhang"
TAKES = tuple("abcdefghijklmn")


def K(key: str, occurrence: int = 0, offset: float = 0.0) -> dict:
    """A key press in the take's own input log, by key name and occurrence."""
    return {"kind": "key", "key": key, "occurrence": occurrence, "offset": offset}


def T(seconds: float, why: str) -> dict:
    """A typed time. `why` is required: a number with no reason beside it is
    the thing this file exists to avoid."""
    return {"kind": "time", "seconds": seconds, "why": why}


# ------------------------------------------------------------------ shown ---
FEATURES = [
    {
        "id": "title-screen-driven-by-keyboard", "status": "implemented",
        "evidence": [{
            "capture": "take-a",
            "start": T(0.40, "the title is up and the focus ring is already on CONTINUE"),
            "action": K("Down"),
            "end": T(3.40, "the ring has walked the whole column and come back"),
            "observation": "DOWN at 1.20 s and again at 2.13 s walk the focus ring CONTINUE -> NEW GAME -> QUIT, and the best clear under the title reads 14.93 s, which came off the save file rather than out of the scene.",
            "riff": "Which button starts focused is the save's answer and not a constant: with nothing to continue the ring opens on NEW GAME. A title screen that opens on CONTINUE with nothing to continue teaches you that the top button is the one to press, and that is the wrong thing to have learned the first time you come back to a save you care about.",
        }],
    },
    {
        "id": "new-game-asks-before-it-erases", "status": "implemented",
        "evidence": [{
            "capture": "take-a",
            "start": T(3.60, "the ring is on NEW GAME"),
            "action": K("Enter"),
            "end": T(7.20, "ESC has backed out and the ring is where it started"),
            "observation": "ENTER at 4.00 s does not erase anything: the button becomes ERASE THE HALL? and waits. ESC at 5.65 s backs out, and the roster on disk is untouched.",
            "riff": "The confirmation backs out two ways -- ESC, and simply arrowing off the button, because `focus_exited` is wired to the same disarm. A player who changes their mind should not have to know that ESC was the way to.",
        }],
    },
    {
        "id": "the-hall-is-the-progress-bar", "status": "implemented",
        "evidence": [{
            "capture": "take-b",
            "start": T(0.30, "the hall, before anyone has been spoken to"),
            "action": T(1.20, "the fixed camera has settled and all four places are on screen at once; no key marks this -- the claim is what the room shows"),
            "end": T(2.55, "the player has started walking and the room is still the whole readout"),
            "observation": "One coloured figure and three grey outlines, four reserved places, and no number anywhere in the room. The camera is fixed at (320, 180) in a 640 x 360 viewport and there is no CanvasLayer in the scene at all.",
            "riff": "The game has two progress bars and only one of them is in the UI. The visible one is floors cleared; the invisible one is how many people are standing in the room you come home to -- and the room being the readout is why a label here would have been a second place for the truth to live.",
        }],
    },
    {
        "id": "dialogue-notices-who-never-how-many", "status": "implemented",
        "evidence": [{
            "capture": "take-b",
            "start": T(2.70, "the player reaches the first speaker"),
            "action": K("E", 1),
            "end": T(10.50, "the box is closed and the player walks on"),
            "observation": "E at 2.42 s opens the box and E at 4.67 s advances the line -- one key doing two jobs, because an open box swallows it. ESC at 6.52 s closes the box instead of quitting to the title.",
            "riff": "A line may react to who is home and no line may report how many: the test asks all seven speakers in all sixteen roster states, 266 lines, and fails if any of them contains a digit. The way to break that rule was never a label -- it was the goddess saying 'three of them are still down there', which is the counter with extra steps and a voice.",
        }],
    },
    {
        "id": "run-jump-and-a-measured-reach", "status": "implemented",
        "evidence": [{
            "capture": "take-c",
            "start": T(0.30, "the spawn on floor one"),
            "action": K("Space"),
            "end": T(5.50, "the step is cleared and the run continues"),
            "observation": "96 px/s on the ground, and the jump at 4.85 s lands on a step the floor's own spec is allowed to be 36 px high, against the 39 px the audit measured by driving the real player.",
            "riff": "The arithmetic says 37.56 px. The measured answer is 39, because the body is a 10 x 28 box whose feet catch a lip, and the first budget written from the arithmetic condemned a ledge in the one room this project has evidence about. The threshold is a decision made after seeing the number.",
        }],
    },
    {
        "id": "minions-are-the-same-guard-with-one-flag-off", "status": "implemented",
        "evidence": [{
            "capture": "take-c",
            "start": T(5.70, "the first small monsters on the approach"),
            "action": K("J", 1),
            "end": T(10.10, "the approach is clear"),
            "observation": "Four swings between 6.67 s and 9.33 s put down the approach's minions; each falls and leaves the room rather than turning into a person.",
            "riff": "`is_boss` decides exactly two things: what happens at zero health, and who the run and the key watch. A minion is a Guard with that flag off -- one class, one behaviour tree, one decision tick, because a separate Minion type would have been a second thing to prove in order to deliver a smaller monster.",
        }],
    },
    {
        "id": "the-spike-plate-warns-before-it-strikes", "status": "implemented",
        "evidence": [{
            "capture": "take-c",
            "start": T(10.30, "the plate is ahead and armed"),
            "action": K("Space", 1),
            "end": T(15.75, "the trap is behind the player"),
            "observation": "The plate's detector is a band sized by the player's own speed, so the warning starts west of the spikes and ramps for 0.40 s before they come up. The driver waits it out rather than running through it.",
            "riff": "The driver's reach for a hot plate is 46 px and not 32, because the plate is 16 px wide and the player's body is 10: a route that stops 12 px short is a route that stops standing on it. That number was found by watching a take take damage, not by reading the scene.",
        }],
    },
    {
        "id": "the-chest-ejects-into-the-room", "status": "implemented",
        "evidence": [{
            "capture": "take-d",
            "start": T(3.20, "the walk toward the chest"),
            "action": K("E"),
            "end": T(20.45, "the gold counter has moved and no menu ever opened"),
            "observation": "E at 14.22 s opens the lid and the contents arc out as physical objects. The player walks over them and Run.gold counts up; nothing interrupts the run.",
            "riff": "There is no inventory and that is the design, not a gap. The absence is the feature: the chest ejects into the room because a menu that stops a run to show you two numbers is a worse answer than two things on the floor.",
        }],
    },
    {
        "id": "the-blacksmith-swaps-the-weapon", "status": "implemented",
        "evidence": [{
            "capture": "take-f",
            "start": T(0.60, "the walk to the forge"),
            "action": K("E", 2),
            "end": T(12.20, "the staff is held and the save carries it"),
            "observation": "The sword becomes the staff on the frame the box opens -- blade sprite, HUD icon and the weapon id written to the save -- and the smith's line confirms a change that has already happened.",
            "riff": "A weapon changes what a swing does and never the swing. The staff uses the same eighteen-frame clip and the same active window; what it changes is that a BOLT weapon zeroes the hitbox's mask, which kills both of this game's damage paths with one assignment and without a single `if weapon ==` written into any enemy.",
        }],
    },
    {
        "id": "the-staff-fires-a-bolt", "status": "implemented",
        "evidence": [{
            "capture": "take-g",
            "start": T(0.60, "the staff is held and nothing is in reach"),
            "action": K("J"),
            "end": T(10.40, "four bolts have been fired and flown"),
            "observation": "Four swings between 3.00 s and 5.70 s each put exactly one bolt in the room, on the rising edge of the clip's own hitbox window. The bolt flies 180 px/s for 1.2 s.",
            "riff": "The trade is the last row of the table, not the first: the bolt masks the world as well as the enemy, so a floor with ledges in it is a floor where the staff misses. Neither weapon is the upgrade, which is the only reason the swap can be free.",
        }],
    },
    {
        "id": "the-merchant-upgrades-the-sword", "status": "implemented",
        "evidence": [{
            "capture": "take-h",
            "start": T(0.40, "the mark is already over his head"),
            "action": K("E", 2),
            "end": T(14.50, "the tier is handed over and the mark is gone"),
            "observation": "The exclamation mark is up before anyone speaks, the conversation hands over the longer blade, and the mark goes out in the same conversation. The HUD icon changes with it.",
            "riff": "Earning and collecting are two different questions. What the roster has earned is derived and no field holds it; what he has actually handed over is a tier in the save -- because 'has the player been to see him' is derivable from nothing.",
        }],
    },
    {
        "id": "the-arch-and-the-arena", "status": "implemented",
        "evidence": [{
            "capture": "take-e",
            "start": T(8.20, "the last of the approach"),
            "action": K("J", 3),
            "end": T(23.80, "the boss is engaged in its own room"),
            "observation": "Past the arch the room changes -- palette, dressing and light -- and the boss is visibly larger than anything on the approach. No wall moved: the arena is carved out of the 1920 px the room has always been.",
            "riff": "`bulk` scales the hurtbox only. The body box stays 10 x 28, which is the box every jump number in this game was measured against -- a boss whose body doubled would be a boss who could not fit where the room says he stands.",
        }],
    },
    {
        "id": "the-roll-and-its-i-frames", "status": "implemented",
        "evidence": [{
            "capture": "take-n",
            "start": T(0.40, "the walk at the armed plate"),
            "action": K("K"),
            "end": T(9.55, "three more rolls on open ground"),
            "observation": "The same plate twice. Walked into at 0.70 s it warns, fires and takes a health, 5 -> 4. Rolled across at 5.08 s the spikes come up through nobody and the health stays at 4; the trap fired both times.",
            "riff": "The invulnerability is not a flag anything checks -- the player leaves their collision layer for 0.200 s, exactly twice the guard's strike window, so the trap misses without knowing the roll exists. The same property is why a rolling player cannot open a chest: they are in no Area2D's overlap list at all.",
        }],
    },
    {
        "id": "purification-is-not-death", "status": "implemented",
        "evidence": [{
            "capture": "take-e",
            "start": T(24.20, "the fight at full health"),
            "action": T(36.00, "the last pip goes out. No key marks this: the killing blow is one swing among many, and the walk to the key begins at 37.50 s"),
            "end": T(38.40, "the person is standing where the monster was"),
            "observation": "At zero health the boss does not fall. The monster sprite becomes the predecessor, the hurtbox stops monitoring, he turns to face the player, and the music stops on the frame the hit lands.",
            "riff": "The miasma corrupts rather than kills, and that premise is load-bearing rather than decorative: it is why the thing you have been fighting is a person you came to rescue, and why the hall fills up instead of a counter going up.",
        }],
    },
    {
        "id": "the-key-is-thrown-and-the-door-checks", "status": "implemented",
        "evidence": [{
            "capture": "take-e",
            "start": T(38.50, "the key is in the air"),
            "action": K("E", 0),
            "end": T(48.60, "the floor is cleared and the hall is next"),
            "observation": "The key is thrown rather than placed, the player walks onto it, and the floor is not cleared until E at 46.07 s takes it through the door at the far end.",
            "riff": "Falling is not winning. The guard reaching zero clears a floor only when that floor has no door in it, and the game asks the scene that question rather than trusting a flag -- which is what lets every hand-built test world stay a one-room world.",
        }],
    },
    {
        "id": "a-floor-is-its-own-place", "status": "implemented",
        "evidence": [{
            "capture": "take-i",
            "start": T(2.20, "floor two, from its own spawn"),
            "action": K("J", 1),
            "end": T(16.90, "the approach is behind the player"),
            "observation": "Floor two is lit from below over basalt seams, where floor one is lit from above; its small monsters are mechanical crawlers at 0.9 bulk, smaller than floor one's slimes, and its chest is at a different place on a different layout.",
            "riff": "One scene and four resources, not four scenes. `main.tscn` is a room plus the run, the save, the overlay, the HUD, three particle drivers and the hit stop -- copied four times, every one of those becomes four places to fix and three places to forget. The price is that a floor can only differ in what the resource is allowed to carry, which is why floor two's sinking ground is still not built.",
        }],
    },
    {
        "id": "verticality-and-sightlines", "status": "implemented",
        "evidence": [{
            "capture": "take-j",
            "start": T(2.20, "floor three's first climb"),
            "action": K("J", 1),
            "end": T(16.90, "the top of the ledge field"),
            "observation": "Seven ledges, the highest at y 104, raking light drawn behind the arches, and a boss whose sight is 280 px -- most of the 640 px the camera shows.",
            "riff": "Being noticed early is the hazard, and he pays 40 px/s and a 1.10 s cooldown for it. A floor that is only crossable at the right moment is a floor that 82 passing checks will call fine: this one was uncrossable when it shipped, and the check that walks a player across it exists because the author was stuck in thirty seconds.",
        }],
    },
    {
        "id": "it-looks-safe-and-is-not", "status": "implemented",
        "evidence": [{
            "capture": "take-k",
            "start": T(2.20, "the temple floor"),
            "action": K("J", 1),
            "end": T(15.90, "the approach is clear"),
            "observation": "Floor four is an even gold wash with drawn pillars, no torches and an unbroken lit lip -- the only floor whose lip does not break at its traps. Its pilgrims are the first small monsters in this game that fire anything.",
            "riff": "Everything about the fourth floor reads ordinary except the numbers: the bishop reaches 28 px against floor one's 16, so the distance that was safe on three floors is not on his. The bound on that is the player's own 40 px blade, asserted, so he never outranges you -- a boss who did would be a difficulty dial rather than a character.",
        }],
    },
    {
        "id": "the-second-verb-a-ranged-volley", "status": "implemented",
        "evidence": [{
            "capture": "take-i",
            "start": T(2.20, "floor two, its own palette and its own light"),
            "action": K("Space", 4),
            "end": T(36.40, "the robot is purified"),
            "observation": "Floor two's crawlers, its chest at 15.98 s, and then a boss that both swings and fires. The jumps at 27.88 s, 29.65 s and 31.42 s are the player answering waves that the walk cannot outrun.",
            "riff": "One tree, still. The volley is a third child of the same selector and it answers FAILURE on every floor that names no wave, so the three unarmed floors fall through to exactly the tree they had before. Its three bounds are the design: it cannot shoot further than it can see, you cannot outwalk the wave, and the cooldown is longer than the time it takes to walk at it.",
        }],
    },
    {
        "id": "a-hazard-that-starts-where-you-are", "status": "implemented",
        "evidence": [{
            "capture": "take-j",
            "start": T(2.20, "floor three, raking light and seven ledges"),
            "action": K("Space", 4),
            "end": T(38.60, "the necromancer is purified"),
            "observation": "Floor three's skeletons, and a boss with three verbs in three bands: a blade, an ice bolt, and a pillar of fire that comes up out of the floor where the player is standing.",
            "riff": "A blade reaches and a bolt flies, and the answer to both is a fact about the distance between two bodies. The pillar starts where the PLAYER is, so backing away is not an answer to it -- moving is. Its 0.50 s warning is 48 px of walking against the 15 px that separate you from the column's edge.",
        }],
    },
    {
        "id": "a-commitment-the-clock-finishes", "status": "implemented",
        "evidence": [{
            "capture": "take-k",
            "start": T(2.20, "floor four, the temple, even gold light"),
            "action": K("Space", 6),
            "end": T(34.50, "the bishop is purified and the fourth key is thrown"),
            "observation": "Floor four's pilgrims are the first armed minions in the game. The bishop swings twice and fires three, and the jumps at 26.85 s and 27.60 s are the player clearing a barrage rather than rolling it.",
            "riff": "A chain and a burst are one idea -- N beats, spacing S, continued by the clock in `_physics_process` and never by the tree -- so a commitment cannot be walked out of. The roll's bound here is displacement, not invulnerability: 0.200 s of i-frames cannot cover a 0.300 s chain however it is spaced, and what saves you is being 33 px away.",
        }],
    },
    {
        "id": "pause-and-resume", "status": "implemented",
        "evidence": [{
            "capture": "take-m",
            "start": T(0.40, "a run in progress"),
            "action": K("@ui_cancel"),
            "end": T(11.90, "the run continues where it stopped"),
            "observation": "ESC at 3.72 s puts up a card offering RESUME and QUIT TO MENU; ESC at 5.97 s takes it down and the run goes on. Nothing in this game had ever paused before this assignment.",
            "riff": "The guard decides on a frame counter rather than on accumulated delta, so a pause that stops `_physics_process` is invisible to it -- but `process_mode` had never been set on anything in this project, and the default is inherited. That was written down as a predicted failure case before it was checked.",
        }],
    },
    {
        "id": "losing-is-a-card-and-the-gold-goes", "status": "implemented",
        "evidence": [{
            "capture": "take-m",
            "start": T(21.20, "the last of the player's health"),
            "action": K("Down"),
            "end": T(39.60, "the card is up and waiting"),
            "observation": "The player walks unarmed into floor one's monsters, having carried 10 gold, and dies. The card reads THE LOST and offers TRY AGAIN and TO THE SHRINE; DOWN at 35.55 s walks its focus ring.",
            "riff": "A cleared floor and a lost run get different cards, because a cleared floor offering a retry is the card arguing with the game. The death handler zeroes gold and keeps everything else -- the hall is progress, the record is not, and gold was never either.",
        }],
    },
    {
        "id": "four-home-and-the-stair-seals", "status": "implemented",
        "evidence": [{
            "capture": "take-l",
            "start": T(0.50, "the hall with four people in it"),
            "action": K("E"),
            "end": T(10.90, "every reserved place is filled"),
            "observation": "Four coloured figures and no outlines. The stair at the right-hand end is sealed: there is no fifth floor to send the player down to, and the way down stops being a way down.",
            "riff": "Without the seal `floor_build` would read a roster of four and send the player back to floor four forever. The room is the progress bar right to the end -- four of four is not a number on screen, it is that nobody is missing.",
        }],
    },
    {
        "id": "the-ending", "status": "implemented",
        "evidence": [{
            "capture": "take-l",
            "start": T(11.10, "the goddess's last script"),
            "action": K("E", 6),
            "end": T(24.70, "everybody except her goes up"),
            "observation": "Reading the goddess's last line to its end starts the ascent: the four rise and she stays. The ending is a scene the hall starts, not a screen the game cuts to.",
            "riff": "Four of four is the ending and the hall is where it happens, which is the same decision as the sealed stair arriving at its conclusion -- the room that counted for you is the room that finishes.",
        }],
    },

    # ------------------------------------------------------------ planned ---
    {
        "id": "floor-two-sinking-ground", "status": "planned",
        "reason": "The design document gives floor two 'the ground is a timer' -- platforms that sink under the player -- as its defining hazard. It was named as unbuilt in four successive change-brief revisions and it is still unbuilt. Floor two is a harder arrangement of floor one's hazards plus a ranged boss, which is not the same thing.",
    },
    {
        "id": "per-floor-music", "status": "planned",
        "reason": "Section 9 of the design document asks for music that gains a voice per rescue and a palette per floor. There is one loop, and it stops on the frame a purification lands. The stopping is built; the gaining is not.",
    },
    {
        "id": "the-merchant-sells-things", "status": "planned",
        "reason": "Gold is earned in the dungeon and the design document says it is spent in the Shrine. The merchant upgrades the sword for free and sells nothing, so the earning half of that loop is built and the spending half is not. The shop being empty is said out loud by the people in the room rather than hidden.",
    },
]


# ------------------------------------------------------------ machinery ---
def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with io.open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def probe_duration(path: Path) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=nk=1:nw=1", str(path)],
        capture_output=True, text=True, check=True)
    return float(out.stdout.strip())


class Logs:
    """The takes' own input logs. A row is {"t", "down", "key"} for a key and
    {"t", "down", "action"} for an action pushed as an InputEventAction --
    `ui_cancel` cannot be delivered as a keycode from a SceneTree script, so
    the pause is logged under its action name and is named here as @ui_cancel."""

    def __init__(self, reel: Path):
        self.rows: dict[str, list[dict]] = {}
        for letter in TAKES:
            path = reel / "capture" / ("take-%s-inputs.jsonl" % letter)
            if not path.is_file():
                raise SystemExit("missing input log: %s" % path)
            self.rows["take-%s" % letter] = [
                json.loads(line) for line
                in io.open(path, encoding="utf-8").read().splitlines() if line.strip()]

    def at(self, capture: str, mark: dict) -> float:
        if mark["kind"] == "time":
            return round(float(mark["seconds"]), 3)
        want = mark["key"]
        hits = []
        for row in self.rows[capture]:
            if not row.get("down"):
                continue
            name = row.get("key") or ("@" + str(row.get("action", "")))
            if name == want:
                hits.append(row)
        if len(hits) <= mark["occurrence"]:
            raise SystemExit("%s: key %r occurrence %d not in the log (%d press%s)"
                             % (capture, want, mark["occurrence"], len(hits),
                                "" if len(hits) == 1 else "es"))
        return round(float(hits[mark["occurrence"]]["t"]) + mark["offset"], 3)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reel", type=Path)
    parser.add_argument("--build-id", default=None,
                        help="source-snapshot SHA-256; read from "
                             "SOURCE-SNAPSHOT.json in the reel when omitted")
    args = parser.parse_args()
    reel = args.reel.resolve()

    build_id = args.build_id
    if build_id is None:
        snap = reel / "SOURCE-SNAPSHOT.json"
        if not snap.is_file():
            raise SystemExit("no SOURCE-SNAPSHOT.json: run "
                             "scripts/build_source_snapshot.py first")
        build_id = json.loads(io.open(snap, encoding="utf-8").read())["build_id"]

    logs = Logs(reel)
    sheet = json.loads(io.open(reel / "beat_sheet.json", encoding="utf-8").read())
    windows = []
    for beat in sheet["beats"]:
        shot = beat.get("shot", {})
        if shot.get("capture") and shot.get("window_s"):
            if not (beat.get("narration_text") or "").strip():
                raise SystemExit("%s owns gameplay but has no narration" % beat["beat_id"])
            windows.append((shot["capture"], float(shot["window_s"][0]),
                            float(shot["window_s"][1]), beat["beat_id"]))

    def beat_for(capture: str, action_s: float) -> str:
        hits = [bid for cap, lo, hi, bid in windows if cap == capture and lo <= action_s < hi]
        if len(hits) != 1:
            raise SystemExit("%s at %.3f s is owned by %d beats (%s): the action "
                             "a feature is filed under must be inside exactly one "
                             "beat's window" % (capture, action_s, len(hits), hits or "none"))
        return hits[0]

    captures, durations = {}, {}
    for letter in TAKES:
        cid = "take-%s" % letter
        video = reel / "capture" / ("%s.mp4" % cid)
        if not video.is_file():
            raise SystemExit("missing capture: %s" % video)
        durations[cid] = probe_duration(video)
        captures[cid] = {
            "path": "capture/%s.mp4" % cid,
            "sha256": sha256_file(video),
            "build_id": build_id,
            "method": "scripted-input",
            "input_log": "capture/%s-inputs.jsonl" % cid,
        }

    features, intervals, typed = [], 0, 0
    for feature in FEATURES:
        entry = {"id": feature["id"], "status": feature["status"]}
        if feature["status"] == "planned":
            entry["reason"] = feature["reason"]
            entry["evidence"] = []
            features.append(entry)
            continue
        evidence = []
        for ev in feature["evidence"]:
            cid = ev["capture"]
            start = logs.at(cid, ev["start"])
            action = logs.at(cid, ev["action"])
            end = logs.at(cid, ev["end"])
            typed += sum(1 for m in (ev["start"], ev["action"], ev["end"])
                         if m["kind"] == "time" and m is ev["action"])
            if not (0.0 <= start < action < end <= durations[cid] + 1e-9):
                raise SystemExit(
                    "%s/%s: need 0 <= start < action < end <= %.3f, got %.3f / %.3f / %.3f"
                    % (feature["id"], cid, durations[cid], start, action, end))
            evidence.append({
                "capture": cid, "beat_id": beat_for(cid, action),
                "start_s": start, "action_s": action, "end_s": end,
                "observation": ev["observation"], "riff": ev["riff"],
            })
            intervals += 1
        entry["evidence"] = evidence
        features.append(entry)

    coverage = {
        "schema_version": 1,
        "game": {"name": GAME, "build_id": build_id},
        "captures": captures,
        "features": features,
    }
    io.open(reel / "coverage.json", "w", encoding="utf-8", newline="\n").write(
        json.dumps(coverage, indent=2, ensure_ascii=False) + "\n")

    implemented = sum(1 for f in features if f["status"] == "implemented")
    print("coverage.json: %d implemented, %d planned, %d evidence intervals"
          % (implemented, len(features) - implemented, intervals))
    print("  %d of %d action times are typed; the rest are key presses in the logs"
          % (typed, intervals))
    used = {ev["capture"] for f in features for ev in f["evidence"]}
    for cid in sorted(captures):
        print("  %-8s %6.2f s  %s%s" % (cid, durations[cid], captures[cid]["sha256"][:16],
                                        "" if cid in used else "   <-- no feature cites it"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
