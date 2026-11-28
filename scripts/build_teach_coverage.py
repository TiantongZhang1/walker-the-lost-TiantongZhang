#!/usr/bin/env python3
"""Author coverage.json for Assignment 9's reel.

    python -X utf8 scripts/build_teach_coverage.py

**No time in this file is typed.** Every `start_s`, `action_s` and `end_s` is
resolved at build time by running a PREDICATE over the take's own decision log
-- "the first tick whose deciding leaf is KeepClear and whose ArmedTrapAhead
answered SUCCESS", and so on. A predicate that matches nothing stops the
script rather than emitting a stale number, because the whole file is an
evidence claim and a stale number in it is a false one.

That is a step past Assignment 1's builder, which resolved times from text
LABELS the driver wrote into its log. A label is the driver's opinion about
what it was doing. These predicates read the guard's own recorded status
dictionary, so the time of "the branch that outranks the chase won" is the
time the tree actually said so.

Each interval is filed against the gameplay beat whose `shot.window_s`
contains its action, read out of `beat_sheet.json`. Re-cut the body and the
evidence re-files itself instead of pointing at a beat that moved.

**Observations and riffs are written by hand after watching the takes.** The
script will not invent them, and it will not let one be empty.

**Scope.** This is a technique-teaching film, not a complete walkthrough of
The Lost. The inventory below is the behaviour tree's own observable rules
plus the debug view, which is what the film claims to cover; the game's
traps, particles, shaders, audio and the player's move set belong to
Assignments 5, 6 and 7 and were filmed there. `_qc/REPORT.md` states that
scoping in the open, because the checker cannot tell a scoped inventory from
a dishonest one.
"""
from __future__ import annotations

import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
REEL = ROOT / "youtube/claude-liam-walker-the-lost-teach-gameai"
GAME = "walker-the-lost-TiantongZhang"

SUCCESS, FAILURE, RUNNING = 0, 1, 2
NOT_VISITED = -1


# ------------------------------------------------------------- predicates ---
def leaf_is(name):
    return lambda r, rows, i: r["leaf"] == name


def leaf_with_overlay(name):
    """The first tick where this leaf decided AND the debug view was up. The
    film's claim is about what the overlay showed, so an earlier tick with the
    overlay still off would be evidence for a different sentence."""
    return lambda r, rows, i: r["leaf"] == name and r["overlay"]


def overlay_came_on():
    def pred(r, rows, i):
        return r["overlay"] and (i == 0 or not rows[i - 1]["overlay"])
    return pred


def first_turn():
    def pred(r, rows, i):
        return i > 0 and r["facing"] != rows[i - 1]["facing"]
    return pred


def sight_succeeded():
    return lambda r, rows, i: r["sight"] == SUCCESS


def kept_clear_while_armed():
    return lambda r, rows, i: r["leaf"] == "KeepClear" and r["armed"] == SUCCESS


def chased_on_the_tick_before_keeping_clear():
    """The pair the whole film is about. Returns the EARLIER of the two."""
    def pred(r, rows, i):
        if i + 1 >= len(rows):
            return False
        nxt = rows[i + 1]
        return (r["sight"] == SUCCESS and r["leaf"] in ("MoveToPlayer", "Strike")
                and nxt["leaf"] == "KeepClear" and nxt["armed"] == SUCCESS)
    return pred


def cooldown_fallthrough():
    """A Strike tick followed by a MoveToPlayer tick with the player still in
    strike range: the Selector fell through because Strike returned FAILURE."""
    def pred(r, rows, i):
        if i == 0:
            return False
        prev = rows[i - 1]
        return (r["leaf"] == "MoveToPlayer" and prev["leaf"] == "Strike"
                and r["sight"] == SUCCESS
                and abs(r["player_x"] - r["guard_x"]) <= 16.0)
    return pred


def guard_lost_health():
    def pred(r, rows, i):
        return i > 0 and r["guard_hp"] < rows[i - 1]["guard_hp"]
    return pred


def player_lost_health():
    def pred(r, rows, i):
        return i > 0 and r["player_hp"] < rows[i - 1]["player_hp"]
    return pred


def resumed_after_keeping_clear():
    def pred(r, rows, i):
        if r["leaf"] not in ("MoveToPlayer", "Strike"):
            return False
        return any(rows[j]["leaf"] == "KeepClear" for j in range(i))
    return pred


def last_decision():
    return lambda r, rows, i: i == len(rows) - 1


def every_trace_begins_at_root():
    """A PROPERTY, not a moment. It holds over the whole take or not at all,
    so the predicate checks every row and then anchors in the middle - the
    interval is where the film points at it, not where it became true."""
    def pred(r, rows, i):
        if i != len(rows) // 2:
            return False
        return all(x["trace"].split(",")[0] == "root" for x in rows)
    return pred


# -------------------------------------------------------------- inventory ---
# (start_offset, action_predicate, end_offset) in seconds around the matched
# tick. The offsets are framing; the ACTION is measured.
FEATURES = [
    {
        "id": "debug-view-toggle", "rule": "CHANGE-BRIEF.md 4.5",
        "capture": "take-p", "at": overlay_came_on(), "before": 0.20, "after": 2.00,
        "observation": "The overlay appears at the third decision tick, "
                       "overlay up: F10 was pressed through the real input "
                       "map before the take began, and the probe records the "
                       "debug node's own `visible` as true on 705 of 721 "
                       "frames, the gap being the settle before the press.",
        "riff": "The overlay is a sibling node that reads `bt_trace` and "
                "draws; it writes nothing and the guard never learns it "
                "exists. The price of that purity is that the trace is built "
                "on every tick whether anyone is looking or not - 10 "
                "PackedStringArray refills a second per guard, invisible at "
                "8 agents and not at 800.",
    },
    {
        "id": "patrol-is-the-last-resort", "rule": "R1",
        "capture": "take-p", "at": leaf_with_overlay("Patrol"), "before": 0.20, "after": 3.00,
        "observation": "120 of the take's 121 decisions end at Patrol, and "
                       "`PlayerInSight` and `ArmedTrapAhead` answered SUCCESS "
                       "on none of them. Patrol is the root Selector's third "
                       "and last child, so every one of those ticks is a tick "
                       "where the two branches above it failed.",
        "riff": "Making the fallback a real branch rather than an else-clause "
                "is what lets the debug view name it: the overlay reads "
                "Patrol RUNNING because Patrol is a node that ran, not "
                "because nothing else did.",
    },
    {
        "id": "patrol-turn-and-dwell", "rule": "R1",
        "capture": "take-p", "at": first_turn(), "before": 0.80, "after": 1.20,
        "observation": "The guard reaches a post and `facing` flips within "
                       "one decision tick; five turns in the take. The dwell "
                       "that follows is DWELL_SECONDS plus a seeded jitter "
                       "from the guard's own RandomNumberGenerator instance, "
                       "never `randomize()`.",
        "riff": "The jitter is per-instance and seeded from an exported "
                "`rng_seed`, which is the difference between eight guards "
                "that look independent and eight guards whose run cannot be "
                "reproduced. A global `randomize()` would have cost R8.",
    },
    {
        "id": "tree-re-entered-from-the-root", "rule": "R7",
        "capture": "take-p", "at": every_trace_begins_at_root(),
        "before": 1.50, "after": 2.00,
        "observation": "Every one of the 121 recorded traces in this take "
                       "begins with `root`. Nothing in the guard remembers "
                       "which branch ran last; the trace is cleared at the "
                       "top of each decision and rebuilt in visit order.",
        "riff": "This is the line between a behaviour tree and a state "
                "machine, and it is the thing a counter cannot tell you - so "
                "it is asserted on the first element of every trace rather "
                "than believed.",
    },
    {
        "id": "sight-is-a-facing-cone", "rule": "R2, revision 9.0.1",
        "capture": "take-c", "at": sight_succeeded(), "before": 0.60, "after": 1.20,
        "observation": "`PlayerInSight` answers SUCCESS for the first time "
                       "with the player 70 px west of the guard and the guard "
                       "facing west. Distance alone is a circle; the rule is "
                       "distance AND side, and the overlay draws the half-"
                       "disc rather than a radius for that reason.",
        "riff": "It became a cone because a raycast could not be tested here: "
                "this room has a floor and two outer walls and no interior "
                "geometry at all, so 'no wall between us' would have been "
                "code returning one answer forever under a check that passed "
                "for an unrelated reason.",
    },
    {
        "id": "chase-within-one-decision-tick", "rule": "R2",
        "capture": "take-c", "at": leaf_is("MoveToPlayer"), "before": 0.40, "after": 1.50,
        "observation": "The deciding leaf changes from Patrol to MoveToPlayer "
                       "on the first tick after the player enters the cone - "
                       "0.100 s, one decision interval, not one frame and not "
                       "one second.",
        "riff": "The guard moves at 56 px/s against the player's 96, which is "
                "a deliberate loss: a guard that can win a footrace removes "
                "the trap from the fight, and the trap is what this room is "
                "about.",
    },
    {
        "id": "strike-window-and-cooldown", "rule": "R3",
        "capture": "take-c", "at": player_lost_health(), "before": 0.60, "after": 1.00,
        "observation": "`Attack.monitoring` opens for STRIKE_ACTIVE 0.100 s - "
                       "six physics frames - and the player's health drops by "
                       "one. The next strike cannot begin for "
                       "STRIKE_COOLDOWN 0.800 s.",
        "riff": "The window is the guard's only write outside itself, and it "
                "goes through the player's own public `take_damage` - the "
                "same call the spike trap already makes. Revision 9.0.2 named "
                "that exception before it was taken, rather than quietly "
                "widening R6 afterwards.",
    },
    {
        "id": "failure-falls-through-to-the-chase", "rule": "R3",
        "capture": "take-c", "at": cooldown_fallthrough(), "before": 0.40, "after": 0.80,
        "observation": "One tick after a strike, with the player still inside "
                       "STRIKE_PX, the deciding leaf is MoveToPlayer: `Strike` "
                       "returned FAILURE because its cooldown is running, and "
                       "the `engage` Selector fell through to its second "
                       "child.",
        "riff": "This is the only place in this tree where the difference "
                "between the three statuses is visible at all. Every action "
                "here is the last child of its Sequence, so SUCCESS and "
                "RUNNING are interchangeable; FAILURE is the one that changes "
                "what you see.",
    },
    {
        "id": "trap-branch-outranks-the-chase", "rule": "R4",
        "capture": "take-k", "at": chased_on_the_tick_before_keeping_clear(),
        "before": 0.50, "after": 1.20,
        "observation": "Tick 16: deciding leaf MoveToPlayer, PlayerInSight "
                       "SUCCESS. Tick 17, 0.100 s later: deciding leaf "
                       "KeepClear, ArmedTrapAhead SUCCESS, and PlayerInSight "
                       "is absent from the status dictionary entirely - the "
                       "Selector stopped at `survive` and `fight` was never "
                       "visited. On that tick the player is 56.8 px away on "
                       "the side the guard faces, which is visible by the "
                       "guard's own rule.",
        "riff": "Nothing in guard.gd says a trap beats a player. The word "
                "priority is not in the file. `survive` is written above "
                "`fight` in the root Selector's child list, and that list "
                "order is the entire mechanism - which is why the claim has "
                "to be made across a PAIR of ticks: on the tick it mattered, "
                "the tree had already stopped asking.",
    },
    {
        "id": "the-player-arms-the-trap", "rule": "R4",
        "capture": "take-k", "at": kept_clear_while_armed(), "before": 0.60, "after": 0.80,
        "observation": "The trap's DetectArea masks layer 2 and the guard's "
                       "body is on layer 3, so the guard cannot arm it. The "
                       "player steps 15 px east across the detect edge at "
                       "x 175 and straight back out - 0.36 s, inside the "
                       "0.40 s warning - and the hazard that stops the guard "
                       "is one the player set.",
        "riff": "That is a mechanic nobody designed. It falls out of a "
                "collision mask written in Assignment 5 and a branch order "
                "written in Assignment 9, and it is the most interesting "
                "thing in the room.",
    },
    {
        "id": "the-hold-ends-and-the-chase-resumes", "rule": "R4",
        "capture": "take-k", "at": resumed_after_keeping_clear(),
        "before": 0.40, "after": 1.20,
        "observation": "The hold lasts 0.58 s - WARN_SECONDS 0.40 plus "
                       "FIRE_SECONDS 0.18, exactly as long as the spikes are "
                       "a threat - and then `ArmedTrapAhead` fails, `survive` "
                       "fails with it, and `fight` is asked again for the "
                       "first time in six ticks.",
        "riff": "Recovery is the half of a feature demos leave out. Nothing "
                "here remembers that it was holding: the tree is re-entered "
                "from the root and the trap simply stops being true.",
    },
    {
        "id": "damage-from-the-players-swing", "rule": "R5",
        "capture": "take-d", "at": guard_lost_health(), "before": 0.60, "after": 1.00,
        "observation": "The guard's health drops from 3 to 2 on the frame the "
                       "player's `Hitbox` reports `body_entered`. The hitbox "
                       "carries `monitorable = false`, so no area in this game "
                       "can see it; the guard subscribes to its signal "
                       "instead, and no player file changes.",
        "riff": "Assignment 7 measured this window at 0.133 s, pinned it at "
                "30, 60 and 144, filmed it, and wrote that it had never "
                "touched anything. It touches something now - but only to the "
                "east: the hitbox is a direct child of Player at (10, -4) and "
                "nothing mirrors it, which is a defect this film states and "
                "does not fix.",
    },
    {
        "id": "a-dead-guard-stops-deciding", "rule": "R5",
        "capture": "take-d", "at": last_decision(), "before": 0.80, "after": 2.80,
        "observation": "The last decision in the log is tick 60 at 5.95 s with "
                       "the guard on 1 health. The third swing takes it to 0 "
                       "at frame 362, and no further decision row exists for "
                       "the remaining 167 frames of the take - the driver's "
                       "verdict line records `0 decisions in the 166 frames "
                       "after`.",
        "riff": "The gate is in `_physics_process`, not in the tree: a dead "
                "guard is not a tree whose branches all fail, it is a tree "
                "that is not asked. Those are different, and only one of them "
                "costs nothing.",
    },
    # ------------------------------------------------------------- planned --
    {"id": "sight-occlusion", "status": "planned",
     "reason": "The room has no interior geometry to be blocked by, so a "
               "raycast could never fail here. Revision 9.0.1 made sight a "
               "cone for that reason. The teaching arena has a pillar waiting "
               "and it is the tutorial's closing challenge."},
    {"id": "flee-at-low-health", "status": "planned",
     "reason": "A fourth branch is one more idea in a tutorial that already "
               "has three. It is the tutorial's second challenge."},
    {"id": "blackboard-shared-between-agents", "status": "planned",
     "reason": "There is one guard. A blackboard is the right answer the "
               "moment two agents must share what they know, and this tree "
               "would have to grow one; `bt_node.gd` says so rather than "
               "implying the context object is the only way."},
    {"id": "eight-guards-in-the-room", "status": "planned",
     "reason": "The design allows eight and cost_behaviour_tree.gd measures "
               "eight. The shipped scene has one, because a 640 x 360 room "
               "with eight guards is a different game."},
    {"id": "stagger-and-hit-reaction", "status": "planned",
     "reason": "Nothing interrupts the strike. There is no stagger and no "
               "hit-reaction clip; the guard's only presentation is its "
               "facing."},
]


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def probe_duration(path: Path) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=nk=1:nw=1", str(path)],
        capture_output=True, text=True, check=True)
    return float(out.stdout.strip())


def load_log(take: str) -> list[dict]:
    path = REEL / "capture" / "logs" / ("%s-inputs.jsonl" % take)
    rows = [json.loads(line) for line in
            path.read_text(encoding="utf-8").splitlines() if line.strip()]
    if not rows:
        raise SystemExit("%s is empty" % path)
    # The probe samples on a change of `guard.decisions`, and that counter
    # starts at 0 - so its very first sample lands BEFORE the guard has
    # decided anything, with an empty trace and no leaf. It is dropped here
    # rather than filtered at each predicate, and the count is printed, so a
    # take that somehow produced two of them would be visible instead of
    # quietly shortening every claim by one tick.
    real = [r for r in rows if r["trace"]]
    dropped = len(rows) - len(real)
    if dropped:
        print("  %s: dropped %d pre-decision sample(s)" % (take, dropped))
    return real


def match(take: str, rows: list[dict], pred, fid: str) -> float:
    for i, row in enumerate(rows):
        if pred(row, rows, i):
            return float(row["t"])
    raise SystemExit(
        "%s: no tick in %s satisfies its predicate. The take changed and this "
        "claim is now unsupported - fix the claim, do not relax the "
        "predicate." % (fid, take))


def beat_for(sheet: dict, take: str, action: float) -> str:
    """The gameplay beat whose window contains this moment."""
    for beat in sheet["beats"]:
        shot = beat["shot"]
        if shot.get("capture") != take:
            continue
        start, end = (float(v) for v in shot["window_s"])
        if start <= action <= end:
            return beat["beat_id"]
    raise SystemExit(
        "no %s beat's window contains %.3f s. Either the body stopped "
        "covering this moment or the evidence is filed against footage the "
        "film does not show." % (take, action))


def main() -> int:
    snapshot = REEL / "SOURCE-SNAPSHOT.json"
    if not snapshot.is_file():
        raise SystemExit(
            "no SOURCE-SNAPSHOT.json: run scripts/build_source_snapshot.py first")
    build_id = json.loads(snapshot.read_text(encoding="utf-8"))["build_id"]

    sheet = json.loads((REEL / "beat_sheet.json").read_text(encoding="utf-8"))

    takes = sorted(p.stem for p in (REEL / "capture").glob("take-*.mp4"))
    captures = {}
    durations = {}
    logs = {}
    for take in takes:
        mp4 = REEL / "capture" / ("%s.mp4" % take)
        log = "capture/logs/%s-inputs.jsonl" % take
        if not (REEL / log).is_file():
            raise SystemExit("%s has no input log at %s" % (take, log))
        durations[take] = probe_duration(mp4)
        logs[take] = load_log(take)
        captures[take] = {
            "path": "capture/%s.mp4" % take,
            "sha256": sha256_file(mp4),
            "build_id": build_id,
            "method": "scripted-input",
            "input_log": log,
            "driver": "godot/tests/capture_guard.gd",
            "note": "Movie Maker, --fixed-fps 60, native 3840x2160. Offline "
                    "rendering: this is not evidence of real-time frame rate. "
                    "Scripted input through Input.parse_input_event and the "
                    "project's own input map; not a human playtest.",
        }

    features = []
    intervals = 0
    for spec in FEATURES:
        if spec.get("status") == "planned":
            features.append({"id": spec["id"], "status": "planned",
                             "reason": spec["reason"], "evidence": []})
            continue
        take = spec["capture"]
        rows = logs[take]
        action = match(take, rows, spec["at"], spec["id"])
        start = max(0.0, action - spec["before"])
        end = min(durations[take], action + spec["after"])
        if not (start < action < end):
            raise SystemExit(
                "%s: start %.3f < action %.3f < end %.3f does not hold"
                % (spec["id"], start, action, end))
        bid = beat_for(sheet, take, action)
        for key in ("observation", "riff"):
            if not spec.get(key, "").strip():
                raise SystemExit("%s: %s is empty" % (spec["id"], key))
        features.append({
            "id": spec["id"], "status": "implemented",
            "rule": spec["rule"],
            "evidence": [{
                "capture": take,
                "beat_id": bid,
                "start_s": round(start, 3),
                "action_s": round(action, 3),
                "end_s": round(end, 3),
                "observation": spec["observation"],
                "riff": spec["riff"],
            }],
        })
        intervals += 1
        print("  %-38s %-7s %6.3f s -> %s" % (spec["id"], take, action, bid))

    coverage = {
        "schema_version": 1,
        "game": {"name": GAME, "build_id": build_id},
        "scope": "A technique-teaching film, not a complete walkthrough of "
                 "The Lost. The inventory is the behaviour tree's observable "
                 "rules (CHANGE-BRIEF.md 4.1, R1-R8) plus the debug view. The "
                 "room's traps, particles, shaders, audio and the player's "
                 "move set are Assignments 5, 6 and 7 and were filmed in "
                 "those reels; they are not claimed here and are not listed "
                 "as planned, because they are neither.",
        "times": "Every start_s/action_s/end_s is resolved at build time by a "
                 "predicate over the take's own decision log by "
                 "scripts/build_teach_coverage.py. None is typed.",
        "captures": captures,
        "features": features,
    }
    out = REEL / "coverage.json"
    out.write_text(json.dumps(coverage, ensure_ascii=False, indent=2) + "\n",
                   encoding="utf-8", newline="\n")
    implemented = sum(1 for f in features if f["status"] == "implemented")
    planned = sum(1 for f in features if f["status"] == "planned")
    print("wrote %s" % out)
    print("  %d captures, %d implemented, %d planned, %d evidence intervals"
          % (len(captures), implemented, planned, intervals))
    return 0


if __name__ == "__main__":
    sys.exit(main())
