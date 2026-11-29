#!/usr/bin/env python3
"""Write Assignment 9's film beat sheet from the repository as it stands.

    python -X utf8 scripts/build_teach_beat_sheet.py

Same contract as Assignment 7's builder, and the same two-pass rule.

**Every code panel's text is READ OUT OF THE FILE at build time**, never typed
here: a beat names a path and a line range and this script puts the bytes on
the panel. If a source line moves, the panel moves with it.

**Run it twice, and not a third time.** The first pass writes the sheet with
estimated durations so `generate_audio_kokoro.py` has narration to measure;
that script writes `actual_duration_s` and `audio_file` back. Running this
again re-authors every cue and show-marker against the MEASURED seconds,
because the cue times below are fractions of a beat rather than absolute
times. A third pass, after `build_media_clips.py` has refined a duration to
the real file's length, rounds that refined value back down and silently
costs the beat its Remotion stamp.

**`scripts/finalise_beat_timing.py` and `scripts/fit_beat_panels.py` must NOT
be run** -- both are carried-over scripts that `chdir` into
walker-ninja-TiantongZhang, and on 2026-10-28 one of them rewrote that
repository's beat sheet.

Panel capacities, measured off rendered frames in A5, A6 and A7: the
workbench code panel holds **exactly 13 wrapped rows** at `codeFontSize` 24 --
count ROWS, not source lines -- its notes column holds 2 cards and about 160
characters of value text, `ClaudeVerdictArtifact` holds about 8 lines, and the
hesitant writer's context card holds 2 rows of roughly 37 characters.
Overflowing any of them clips SILENTLY, which is why the pilot render exists.

**This film is Explain -> Show -> Try, and Show is the longest act.** The
footage beats are short on purpose: their narration has to end when the action
does, because the walkthrough contract forbids padding a gameplay beat with a
frozen frame or slowing it to fit. The explaining is carried by the code beats
either side of them, which is what makes the act long without making any
single take lie about its own length.
"""
from __future__ import annotations

import io
import json
import pathlib
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
REEL = ROOT / "youtube/claude-liam-walker-the-lost-teach-gameai"
SLUG = "claude-liam-walker-the-lost-teach-gameai"
TITLE = "TheLostGameAI_TiantongZhang"
TOPIC = "WALKER - TEACHING A BEHAVIOUR TREE"

# Kokoro's measured speaking rate, 3.533 words/s, carried from A6's and A7's
# finished sheets. The per-beat estimates are DERIVED from the word count
# rather than typed: hand-typed estimates go stale the moment a narration is
# edited, and the second pass replaces all of them with the measured length.
WORDS_PER_SECOND = 3.533

# `test_guard_bt.gd`'s check count. It is spoken in two beats and printed on
# two cards, and it moved from 29 to 38 during the film's own build -- so it
# is declared once here and `FACTCHECK.md` has the run that produced it.
GUARD_CHECKS = 38


def probe_seconds(path: pathlib.Path) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=nk=1:nw=1", str(path)],
        capture_output=True, text=True, check=True)
    return float(out.stdout.strip())


def code_lines(folder: str) -> int:
    """Lines of actual code in a folder's .gd files - blank and comment
    lines dropped. Counted here so a card cannot claim a size the files do
    not have: B01 said "56 lines of tree" because I guessed, and the real
    figure is 55."""
    total = 0
    for path in sorted((ROOT / folder).glob("*.gd")):
        total += sum(1 for line in path.read_text(encoding="utf-8").splitlines()
                     if line.strip() and not line.strip().startswith("#"))
    return total


def lines_of(rel: str, start: int, end: int) -> str:
    """Source lines start..end inclusive, one-based, exactly as on disk."""
    rows = (ROOT / rel).read_text(encoding="utf-8").split("\n")
    if not (1 <= start <= end <= len(rows)):
        raise SystemExit("%s: %d-%d is outside 1..%d" % (rel, start, end, len(rows)))
    return "\n".join(rows[start - 1:end])


# --------------------------------------------------------------------------
# Beat constructors. `cues` and `show` carry FRACTIONS of the beat; main()
# turns them into seconds once the measured narration length is known.
# --------------------------------------------------------------------------

def workbench(bid, act, note, narration, title, rel, start, end,
              notes, cues, font=24, show=None):
    code = lines_of(rel, start, end)
    return {
        "beat_id": bid,
        "act": act,
        "role_note": note,
        "narration_text": narration,
        "voice": "am_onyx",
        "engine": "kokoro",
        "estimated_duration_s": 0.0,
        "shot": {
            "type": "GRAPHIC",
            "class": "SHOW",
            "source": "remotion",
            "motion": "code-highlight",
            "show": show or [
                {"at": 0.04, "event": "the excerpt is framed"},
                {"at": 0.45, "event": "the named line highlights"},
                {"at": 0.80, "event": "the note column holds"},
            ],
            "remotion": {
                "pattern": "GodotDevWorkbench",
                "props": {
                    "mode": "code",
                    "title": title,
                    "project": "walker-the-lost-TiantongZhang",
                    "path": "%s  lines %d-%d" % (rel, start, end),
                    "source": rel,
                    "code": code,
                    "startLine": start,
                    "codeFontSize": font,
                    "inspectorLabel": "Source notes - not Inspector values",
                    "notes": notes,
                    "cues": cues,
                },
            },
        },
    }


def footage(bid, act, note, narration, take, window, show):
    """`window` is [start, preferred_end]. main() moves the END to wherever
    the MEASURED narration finishes, clamped to the take's own length, so a
    beat never asks build_media_clips.py to drop footage and never pads a long
    narration with a frozen frame."""
    return {
        "beat_id": bid,
        "act": act,
        "role_note": note,
        "narration_text": narration,
        "voice": "am_onyx",
        "engine": "kokoro",
        "estimated_duration_s": 0.0,
        "shot": {
            "type": "FOOTAGE",
            "class": "SHOW",
            "source": "capture",
            "motion": "gameplay",
            "capture": "take-" + take,
            "evidence_media": "capture/take-%s.mp4" % take,
            "window_s": window,
            "show": show,
        },
    }


def still(bid, act, note, narration, media, title, path, label, show):
    return {
        "beat_id": bid,
        "act": act,
        "role_note": note,
        "narration_text": narration,
        "voice": "am_onyx",
        "engine": "kokoro",
        "estimated_duration_s": 0.0,
        "shot": {
            "type": "STILL",
            "class": "SHOW",
            "source": "capture",
            "motion": "hold",
            "evidence_media": media,
            "title": title,
            "path": path,
            "image_label": label,
            "show": show,
        },
    }


def graphic(bid, act, note, narration, pattern, props, motion, show):
    return {
        "beat_id": bid,
        "act": act,
        "role_note": note,
        "narration_text": narration,
        "voice": "am_onyx",
        "engine": "kokoro",
        "estimated_duration_s": 0.0,
        "shot": {
            "type": "GRAPHIC",
            "class": "SHOW",
            "source": "remotion",
            "motion": motion,
            "show": show,
            "remotion": {"pattern": pattern, "props": props},
        },
    }


def beats():
    out = []

    # ---------------------------------------------------- WALKER BOOKEND 1/4
    out.append(graphic(
        "B00", "ASK",
        "WALKER BOOKEND 1/4 - ClaudeComposerAsk. The prompt is a "
        "reconstruction and is said aloud to be one. Liam is named in the "
        "first breath.",
        "Sawubona - this is Liam, in for Bear. The prompt on screen is a "
        "reconstruction. It was never sent, and I am telling you that before "
        "you read it. The game underneath is real: a dungeon slice in Godot "
        "four where every hazard announces itself before it can hurt you. "
        "What is new is one enemy, and a behaviour tree written from scratch "
        "that decides what it does. This is a teaching film. Explain, then "
        "show, then try.",
        "ClaudeComposerAsk",
        {
            "greeting": "Sawubona, Liam",
            "topic": TOPIC,
            "segment": "The Lost, deciding",
            "command": "Please use Walker to convert my game design document "
                       "about The Lost - a side-view dungeon crawler where "
                       "every hazard announces itself before it can hurt you "
                       "- into a playable Godot project, and give the room "
                       "its first enemy. Decide what it does with a behaviour "
                       "tree written from scratch, not a plugin. Then teach "
                       "the technique: a standalone starter and solution, "
                       "three exercises, and a check that fails on the "
                       "starter for a reason a learner can read.",
            "runningText": "RECONSTRUCTION - this prompt was never sent",
            "modelLabel": "Claude Opus 5",
            "effortLabel": "High",
        },
        "type-on",
        [
            {"at": 0.03, "event": "composer card fades in"},
            {"at": 0.14, "event": "greeting lands"},
            {"at": 0.34, "event": "the Walker prompt types on"},
            {"at": 0.84, "event": "RECONSTRUCTION label holds"},
        ]))

    # ---------------------------------------------------- WALKER BOOKEND 2/4
    out.append(graphic(
        "B01", "RESULT",
        "WALKER BOOKEND 2/4 - what was actually built, in plain language, "
        "with the slice's limits said out loud rather than the GDD's "
        "promises.",
        "Here is what exists. One room, six hundred and forty by three "
        "hundred and sixty. Three spike traps that warn for four tenths of a "
        "second before they fire. A player who walks, jumps and swings a "
        "sword. And now one guard, sixteen pixels wide, whose every decision "
        "comes out of fifty-five lines of behaviour tree. Six small files, "
        "none of which knows this game exists. There is one guard, not "
        "eight. It "
        "can see through walls, because the room has nothing to see through. "
        "And the tutorial that teaches it has never been put in front of a "
        "learner - I will come back to that at the end, because it is the "
        "part of this that is not evidence.",
        "BrutalistHesitantWriter",
        {
            # **These are the component's own prop names**, read out of
            # `runtime/remotion/src/scenes/BrutalistHesitantWriter.tsx`.
            # The first version of this beat invented `title`, `body`,
            # `correction`, `detail` and `measuredLabel`; the component
            # ignored all five, rendered its defaults, and Gate V refused
            # the master with `content fills only 23% of the safe area`.
            # That is the fourth time in this repository that props were
            # written without reading the component.
            "text": "One room. Three traps. One guard.\n"
                    "Six files decide what it does,\n"
                    "and none of them knows this game exists.\n"
                    "%d lines of tree. %d checks, 0 failures.\n"
                    "And a tutorial nobody has read."
                    % (code_lines("godot/features/enemy/bt"), GUARD_CHECKS),
            # The hesitation IS the correction: the writer types "read",
            # strikes it, and puts "tried" in its place. Anyone can read a
            # tutorial. Nobody has tried this one, and that is the single
            # most important caveat in the film.
            "triggerWords": "read",
            "replacementWords": "tried",
            "charMs": 16,
            "face": "serif",
            "fontSize": 62,
            "lineSpacing": 1.35,
            "align": "left",
            # Five lines at fontSize 62 put the last line's descenders over
            # the top border of the two context cards. `yOffset` is a
            # translate in the component's own scaled space; -70 lifts the
            # block clear without shrinking the type, which is the right
            # trade when the gate that refused this beat measured FILL.
            "yOffset": -70,
            "contextTitle": "What was built",
            "contextItems": [
                {"label": "By hand",
                 "detail": "The objectives, the exercise designs, "
                           "every verdict."},
                {"label": "By Claude",
                 "detail": "The tree, the tests, two teaching projects, "
                           "this film."},
            ],
            "brandLabel": "@NikBearBrown",
        },
        "write-on",
        [
            {"at": 0.05, "event": "the overview card opens"},
            {"at": 0.40, "event": "the two context rows land"},
            {"at": 0.70, "event": "the correction is struck through and rewritten"},
        ]))

    out.append(graphic(
        "B01A", "RESULT",
        "EXPLAIN 1/6. Why games reach for this structure - and the one "
        "thing this film is NOT allowed to claim, said before the claim "
        "would have been made.",
        "Why a game wants this, on the left - and they are all the same "
        "reason. Priority stops being code and becomes a list you can point "
        "at. Now the part I am not going to do. I am not going to tell you "
        "that some famous game's enemies run on a behaviour tree, because I "
        "have not read a talk, a postmortem or an interview that says so, "
        "and claims about a shipped game's AI are mostly folklore passed "
        "between blog posts. Behaviour trees are a common structure for NPC "
        "decision-making. That is a general statement and I am attaching it "
        "to no title.",
        "ClaudeVerdictArtifact",
        {
            # `artifactTitle` / `artifactHeading` / `brandLabel` are the
            # component's names. `title`, `subtitle` and `verdictLabel`
            # were mine and were silently dropped.
            "artifactTitle": "Why a tree",
            "artifactHeading": "and what this film will not claim",
            "brandLabel": "@NikBearBrown",
            "artifactLines": [
                "PRIORITY IS READABLE   child order IS the priority. No weights, no scores.",
                "BRANCHES COMPOSE       a branch does not know what the others are",
                "RE-ENTRY IS FREE       the root is asked again every tick, so a higher",
                "                       branch interrupts a lower one with no extra code",
                "SMALL VOCABULARY       three return values, two composites",
                "",
                "NOT CLAIMED            no commercial game's AI is named in this film.",
                "                       No talk, postmortem or interview was read.",
            ],
        },
        "artifact-reveal",
        [
            {"at": 0.06, "event": "the four reasons land"},
            {"at": 0.74, "event": "the NOT CLAIMED row holds alone"},
        ]))

    out.append(still(
        "B01B", "RESULT",
        "EXPLAIN 2/6. The learner, and the four learning objectives - the "
        "author's own words, ON SCREEN and not spoken, read out of "
        "CHANGE-BRIEF.md section 3 at build time.",
        "Who this is for. A Godot four programmer who can write GDScript and "
        "has never written game AI - so loops and signals and the scene tree "
        "are assumed, and every AI idea is not. The four objectives are on "
        "screen. They are the author's own words and I am not going to read "
        "them to you, because the assignment puts the objectives in the "
        "student's hands and a synthetic voice reading them would blur that. "
        "Read them yourself, and notice that three of the four name, inside "
        "themselves, the thing that would show they had been met. That is "
        "what makes them objectives and not topics. The fourth names a "
        "person instead - and it has no check, on purpose, because whether "
        "someone looking at a screen can tell which branch ran is not a "
        "property of any file.",
        "media/B01B.png", "The learner and the objectives",
        "CHANGE-BRIEF.md section 3",
        "the author's four objectives, parsed from the brief at build time",
        [
            {"at": 0.10, "event": "the learner line holds"},
            {"at": 0.40, "event": "the four objectives are framed"},
            {"at": 0.86, "event": "LO4's missing check holds"},
        ]))

    # ================================================================ EXPLAIN
    out.append(workbench(
        "B02", "BUILD",
        "EXPLAIN 1/4. The whole contract: three statuses. Read out of "
        "bt_node.gd so the film cannot drift from the file.",
        "A behaviour tree has exactly three answers. SUCCESS - I finished, "
        "and it worked. FAILURE - I cannot do this, or the thing I check is "
        "not true. RUNNING - I have started and I am not finished, ask me "
        "again next tick. That is the entire vocabulary. Godot four point "
        "seven ships none of this. I asked ClassDB on the twenty-eighth of "
        "November for BehaviorTree, BTNode, Blackboard and StateMachine and "
        "swept the whole class list for anything containing behavi, "
        "blackboard or btnode. Empty. Every line you are about to read is in "
        "this repository.",
        "The three statuses", "godot/features/enemy/bt/bt_node.gd", 30, 38,
        [
            {"label": "Status", "value": "SUCCESS, FAILURE, RUNNING - and nothing else"},
            {"label": "Probed", "value": "ClassDB, 4.7.2, 2026-11-28: no BT of any kind"},
        ],
        [
            {"at": 0.20, "line": 30, "text": "three, and only three"},
            {"at": 0.70, "line": 34, "text": "a StringName: it is a dict key every tick"},
        ]))

    out.append(workbench(
        "B03", "BUILD",
        "EXPLAIN 2/4. Sequence. Five lines, and the AND is the whole idea.",
        "A Sequence runs its children in order and stops at the first one "
        "that is not SUCCESS, returning that child's status. It is an AND. "
        "Look at the stopping, because that is where a first behaviour tree "
        "goes wrong. If this returned SUCCESS after a child FAILED, the "
        "branch would run its later children with its own precondition "
        "untrue - and what that looks like on screen is a guard attacking "
        "nobody.",
        "Sequence is an AND", "godot/features/enemy/bt/bt_sequence.gd", 18, 23,
        [
            {"label": "Stops at", "value": "the first child that is not SUCCESS"},
            {"label": "Returns", "value": "that child's status, not its own"},
        ],
        [
            {"at": 0.35, "line": 21, "text": "the stop IS the semantics"},
            {"at": 0.80, "line": 23, "text": "every child succeeded"},
        ]))

    out.append(workbench(
        "B04", "BUILD",
        "EXPLAIN 3/4. Selector, and the sentence the whole film is built "
        "around: the order of its children IS the priority.",
        "A Selector is the mirror image. It stops at the first child that is "
        "not FAILURE. An OR. But read the second line of that comment, "
        "because it is the thing I most want you to leave with. The order of "
        "a Selector's children is the agent's priority, and nothing else in "
        "the tree encodes it. There is no priority field. No weight. No "
        "score. Move one branch below another and every node is still "
        "individually correct while the agent walks onto a firing trap.",
        "Selector is a priority list",
        "godot/features/enemy/bt/bt_selector.gd", 14, 19,
        [
            {"label": "Stops at", "value": "the first child that is not FAILURE"},
            {"label": "Priority", "value": "is the child order. There is no other field."},
        ],
        [
            {"at": 0.45, "line": 17, "text": "not FAILURE - so it stops"},
            {"at": 0.85, "line": 19, "text": "nobody could do it"},
        ]))

    out.append(workbench(
        "B05", "BUILD",
        "EXPLAIN 4/4. The actual tree. Top half: the root Selector and the "
        "branch that outranks everything.",
        "Here is the guard's whole mind. A root Selector with three children, "
        "and the one at the top is called survive. It is a Sequence: is there "
        "an armed trap ahead of me, and if so, keep clear of it. Because that "
        "Sequence is the root Selector's first child, it is asked first every "
        "single tick - and if it answers anything other than FAILURE, nothing "
        "below it is asked at all.",
        "The tree, top half", "godot/features/enemy/guard.gd", 111, 118,
        [
            {"label": "survive", "value": "first child of the root: asked before anything else"},
            {"label": "Composites", "value": "Selector of Sequences. That is the shape."},
        ],
        [
            {"at": 0.30, "line": 112, "text": "the root, and its order is the priority"},
            {"at": 0.75, "line": 113, "text": "asked first, every tick"},
        ]))

    # =================================================================== SHOW
    out.append(footage(
        "B06", "RESULT",
        "SHOW 1/8. take p. The debug view is turned on with F10, through the "
        "real input map, on camera. Patrol is the Selector's LAST child.",
        "The overlay is on. F10, the same key a player presses. Patrol is "
        "the root Selector's last child, so every tick that reads Patrol is "
        "a tick where survive and fight both answered FAILURE.",
        "p", [0.20, 12.03],
        [
            {"at": 0.05, "event": "the sight cone and the lookahead box are drawn"},
            {"at": 0.45, "event": "the guard reaches a post and turns"},
            {"at": 0.80, "event": "the leaf label still reads Patrol"},
        ]))

    out.append(workbench(
        "B07", "BUILD",
        "SHOW 2/8. The decision clock, counted in frames and not in "
        "accumulated delta - and the reason is testability, not taste.",
        "What you just watched was a hundred and twenty-one decisions in "
        "twelve seconds. The guard walks between two posts, a hundred and "
        "twenty-eight and two hundred and forty, dwelling at each one, and "
        "it decides on every sixth physics frame. A tenth of a second. Count "
        "the frames - do not accumulate delta. An accumulator drifts, and a "
        "drifting decision interval means the same seed and the same spawns "
        "stop producing the same run, which is the difference between this "
        "behaviour being testable and not. Movement applies every frame from "
        "the last decision; only the decision is throttled. And everything "
        "on that overlay came out of the guard's own trace - delete the "
        "debug node and the guard behaves identically.",
        "Every 6th physics frame", "godot/features/enemy/guard.gd", 186, 193,
        [
            {"label": "Interval", "value": "6 physics frames = 0.100 s at 60"},
            {"label": "Why frames", "value": "an accumulator drifts, and drift kills R8"},
        ],
        [
            {"at": 0.40, "line": 191, "text": "frames, not seconds"},
            {"at": 0.80, "line": 193, "text": "one decision"},
        ]))

    out.append(footage(
        "B08", "RESULT",
        "SHOW 3/8. take c. Sight is a facing CONE, not a radius, and the "
        "deciding leaf changes within one tick of the player entering it.",
        "The player walks back into the cone. Watch the label, and then "
        "the strike box.",
        "c", [6.60, 11.20],
        [
            {"at": 0.08, "event": "the player enters the half-disc"},
            {"at": 0.35, "event": "the leaf label becomes MoveToPlayer"},
            {"at": 0.75, "event": "the strike box flashes at sixteen pixels"},
        ]))

    out.append(workbench(
        "B09", "BUILD",
        "SHOW 4/8. The honest surprise: in THIS tree SUCCESS and RUNNING are "
        "interchangeable, and the status that changes behaviour is FAILURE.",
        "That cone is seventy-two pixels, and only on the side the guard "
        "faces - a half-disc, not a circle, and the overlay draws it that "
        "way because that is the rule. The strike box is open for six "
        "frames, a tenth of a second, which is why it reads as a flash. Now "
        "here is something I did not expect to find, and it is the most "
        "useful thing in this film. In this tree, SUCCESS and RUNNING are "
        "interchangeable - every action is the last child of its Sequence, "
        "so nothing runs after it either way. The status that actually "
        "changes what you see is FAILURE. Look at line three two six. "
        "During the eight tenths of a second cooldown Strike returns "
        "FAILURE, so the Selector above it falls through to MoveToPlayer and "
        "the guard closes the distance instead of standing there waiting. "
        "One return value is the difference between a guard and a statue.",
        "FAILURE is the one that matters", "godot/features/enemy/guard.gd",
        319, 329,
        [
            {"label": "Cooldown", "value": "0.800 s. Strike FAILS, so engage falls through."},
            {"label": "SUCCESS vs RUNNING", "value": "interchangeable here. Every action is a last child."},
        ],
        [
            {"at": 0.55, "line": 326, "text": "FAILURE - and the guard keeps coming"},
            {"at": 0.85, "line": 329, "text": "the window is open"},
        ]))

    out.append(footage(
        "B10", "RESULT",
        "SHOW 5/8. take c again, a later window: the cooldown made visible. "
        "SHOTLIST.md records that two beats draw from one take.",
        "Strike fails during the cooldown, so the guard closes instead "
        "of freezing.",
        "c", [9.40, 14.32],
        [
            {"at": 0.15, "event": "the strike box disappears"},
            {"at": 0.60, "event": "the guard closes rather than holding"},
        ]))

    out.append(footage(
        "B11", "RESULT",
        "SHOW 6/8. take k, the beat the whole film exists for. The guard "
        "stops with the player in plain sight, and only the branch ORDER "
        "says it should.",
        "The important one. The guard is chasing. The player taps the "
        "trap's detect area and steps straight back out - and watch the "
        "label.",
        "k", [0.90, 8.22],
        [
            {"at": 0.10, "event": "MoveToPlayer, the guard closing"},
            {"at": 0.45, "event": "the lookahead box turns red"},
            {"at": 0.60, "event": "the leaf label becomes KeepClear"},
            {"at": 0.90, "event": "the spikes fire on empty plate"},
        ]))

    out.append(still(
        "B12", "RESULT",
        "SHOW 7/8. The assertion behind B11, on screen. The tree never asks "
        "both questions on one tick, so the claim is made across a PAIR.",
        "That was short, and it is supposed to be. The hold lasts fifty-"
        "eight hundredths of a second, because that is exactly how long the "
        "spikes are a threat - four tenths of warning and eighteen "
        "hundredths of firing. Here are the two decision ticks, out of the "
        "take's own log. On tick sixteen the deciding leaf is MoveToPlayer "
        "and PlayerInSight is SUCCESS. On tick seventeen it is KeepClear and "
        "ArmedTrapAhead is SUCCESS - and look at the sight column on that "
        "row. It is empty. Not false. Never asked. The Selector stopped at "
        "survive and fight was never visited, so the tree does not know "
        "whether it can see the player. The driver has to measure it from "
        "the outside: on that tick the player was fifty-seven pixels away, "
        "on the side the guard faces, visible by the guard's own rule. "
        "Nothing in that file says a trap beats a player. The word priority "
        "is not in it. survive is written above fight, and that is the whole "
        "mechanism.",
        "media/B12.png", "The pair of ticks", "capture/take-k-inputs.jsonl",
        "take k decision log - read at build time, not typed",
        [
            {"at": 0.10, "event": "the two decision rows are framed"},
            {"at": 0.50, "event": "the sight column is highlighted on tick 16"},
            {"at": 0.80, "event": "the armed column is highlighted on tick 17"},
        ]))

    out.append(footage(
        "B13", "RESULT",
        "SHOW 8/8. take d. Assignment 7's hitbox, measured and filmed and "
        "never used, finally touching something - and a tree that stops.",
        "Three swings. Assignment seven's sword, which had never touched "
        "anything, finally touching something. Watch the tick counter.",
        "d", [1.70, 8.82],
        [
            {"at": 0.25, "event": "the first swing lands"},
            {"at": 0.70, "event": "the guard's health reaches zero"},
            {"at": 0.90, "event": "the tick counter stops moving"},
        ]))

    out.append(still(
        "B14", "RESULT",
        "SHOW, the price. Measured three times in three fresh processes, "
        "with the spread stated rather than the best number.",
        "The price. Three fresh processes, an empty-scene control, sixty "
        "warm-up frames, three hundred timed frames, debug view off, eight "
        "guards. Seven to nine microseconds per agent per decision tick, "
        "against a budget of a hundred. Twelve times under at the worst "
        "reading. Two things this figure is not. It is wall time around the "
        "whole frame, so it includes the guards' movement and their area "
        "updates, which makes it an over-estimate of the tree. And when I "
        "changed the guard today the numbers came out LOWER, which is not a "
        "result - it is the instrument telling me that the spread between "
        "runs is wider than anything that change could have done. The honest "
        "figure is the range, not the best number in it.",
        "media/B14.png", "Cost, and what it is not",
        "evidence/a9/cost.txt",
        "cost_behaviour_tree.gd - six runs, both sides of the change",
        [
            {"at": 0.12, "event": "the six runs are framed"},
            {"at": 0.45, "event": "the budget line holds"},
            {"at": 0.82, "event": "the over-estimate caveat lands"},
        ]))

    # ==================================================================== TRY
    out.append(workbench(
        "B15", "BUILD",
        "TRY 1/3. The starter's Sequence. It parses, it runs, and it claims "
        "everything worked - which is the failure the learner has to see "
        "from the outside first.",
        "Now the trying. There are two standalone Godot projects in the "
        "teach folder - a starter and a solution - and neither of them knows "
        "this game exists. Both are generated from one source file, and the "
        "checks in them are asserted byte-identical, because an exercise "
        "whose check differs between the two projects is not an exercise. "
        "Here is the starter's Sequence. Read what it does. It calls every "
        "child and then says SUCCESS whatever they answered. It parses. It "
        "runs. It is wrong in a way you cannot see by reading it.",
        "The starter stub", "teach/starter/bt/bt_sequence.gd", 16, 19,
        [
            {"label": "Generated", "value": "both projects from scripts/build_teach_projects.py"},
            {"label": "Checks", "value": "asserted byte-identical by filecmp"},
        ],
        [
            {"at": 0.70, "line": 18, "text": "the status is thrown away"},
            {"at": 0.88, "line": 19, "text": "and it says this regardless"},
        ]))

    out.append(still(
        "B16", "TURN",
        "TRY 2/3. Exercise 1's check, failing on the starter ON AN "
        "ASSERTION, with the message a learner actually reads - then passing "
        "on the solution.",
        "So here is the check. Five assertions, four of them red on the "
        "starter, and not one of them a crash - the assignment is explicit "
        "that a script error is the wrong reason to fail, because a learner "
        "who gets one has only learned that the starter is broken. Now read "
        "the message. A Selector must stop at the first child that does not "
        "fail. Here the hazard branch answered, and the trace shows Patrol "
        "ran anyway, so every branch in the tree is acting on the same tick "
        "and the last one to write the move direction wins. That is not a "
        "stack trace. It names what was observed, and then what to change.",
        "media/B16.png", "E1: four red, then five green",
        "evidence/a9/e1-starter.txt",
        "both runs of one byte-identical check",
        [
            {"at": 0.08, "event": "the starter run is framed"},
            {"at": 0.40, "event": "the failure message is read"},
            {"at": 0.82, "event": "the solution run replaces it, 5 of 5"},
        ]))

    out.append(workbench(
        "B16A", "TURN",
        "TRY, the fix. Four lines, and the diff against the stub is the "
        "whole of exercise one.",
        "Here is the fix, and it is four lines. Keep the child's status in a "
        "variable. If it is not SUCCESS, return it - immediately, without "
        "running the rest. Only if every child succeeded do you fall out of "
        "the loop and return SUCCESS yourself. That is the entire difference "
        "between a tree and a list, and the Selector's fix is the same four "
        "lines with FAILURE in place of SUCCESS.",
        "The fix", "teach/solution/bt/bt_sequence.gd", 18, 23,
        [
            {"label": "The change", "value": "keep the status, and return it the moment it is not SUCCESS"},
            {"label": "Selector", "value": "the same four lines with FAILURE for SUCCESS"},
        ],
        [
            {"at": 0.35, "line": 20, "text": "keep it"},
            {"at": 0.70, "line": 22, "text": "and return it, now"},
        ]))

    out.append(still(
        "B16B", "TURN",
        "TRY, the check passing. The SAME file, byte for byte, that printed "
        "four failures a minute ago.",
        "And the same check again. Not a different check, not a relaxed one "
        "- the same file, byte for byte. A script generates both projects "
        "from one source and asserts with filecmp that the two copies are "
        "identical, because an exercise whose check differs between the "
        "starter and the solution is not an exercise. Five of five.",
        "media/B16B.png", "E1 on the solution",
        "evidence/a9/e1-solution.txt",
        "the same byte-identical check, on the other project",
        [
            {"at": 0.12, "event": "the five PASS lines are framed"},
            {"at": 0.72, "event": "the byte-identical note holds"},
        ]))

    out.append(still(
        "B17", "TURN",
        "TRY 3/3. E2 and E3. E3 is the one worth the whole tutorial: both "
        "branches correct, and the agent still dies.",
        "Two more. Exercise two is one function - does this agent see that "
        "target - and the thing it is really about is that a condition reads "
        "and only reads. Compute the direction inside it, turn while you are "
        "there, and the tree has no defence at all. Exercise three is the one "
        "I would keep if I could only keep one. Swap survive and fight. Both "
        "branches are still correct. Every node still does exactly what it "
        "says. And on all sixteen decisions where it could see a live hazard "
        "ahead of it, the guard chased anyway, because fight answered first "
        "and the Selector never asked survive. Now read the fourth line of "
        "that run. The guard is unhurt. Three of three health. It walked onto "
        "a firing trap sixteen times and got away with it - and an earlier "
        "version of this check asserted exactly that, the consequence, so it "
        "passed on the starter and taught nobody anything. It asserts the "
        "chase now. Assert the behaviour, not the luck.",
        "media/B17.png", "E2 and E3", "teach/TUTORIAL.md",
        "the two exercises, and the one whose answer is not in the code",
        [
            {"at": 0.10, "event": "E2's card is framed"},
            {"at": 0.52, "event": "E3's card replaces it"},
            {"at": 0.86, "event": "the swapped order holds on screen"},
        ]))

    # ---------------------------------------------------- WALKER BOOKEND 3/4
    out.append(graphic(
        "B18", "VERDICT",
        "WALKER BOOKEND 3/4 - ClaudeVerdictArtifact. Observed working, "
        "defects, untested claims and planned work, separated. About 8 lines "
        "is the measured capacity of this card.",
        "The verdict, split four ways. Working and observed on camera: the "
        "patrol, the cone, the strike and its cooldown, the priority hold, "
        "and the death. Thirty-eight headless checks, zero failures. Defects "
        "found today, both on the wrong side of a guard facing west. The "
        "strike box pointed east whichever way it faced, and the overlay "
        "drew it on the other side - so the debug view this assignment "
        "requires was showing a hitbox that did not exist. And the sight "
        "cone's outline never mirrored at all, which I found by looking at "
        "one of the cards in this film rather than by any check. Both fixed, "
        "both now asserted. The player's sword has the same defect and is "
        "NOT fixed, because that file belongs to a tagged assignment and "
        "moving it needs a brief that is already written. Untested: whether "
        "any of this teaches anyone "
        "anything. No learner has touched the tutorial. Every claim about "
        "what a learner will find hard is predicted, and labelled predicted. "
        "Planned, and not built: occlusion, and a flee branch.",
        "ClaudeVerdictArtifact",
        {
            "artifactTitle": "Verdict",
            "artifactHeading": "The Lost - a behaviour tree from scratch",
            "brandLabel": "@NikBearBrown",
            "artifactLines": [
                "WORKS, FILMED   patrol / cone / strike + cooldown / priority hold / death",
                "WORKS, HEADLESS 38 checks, 0 failures. Cost 7-9 us per agent per tick vs 100 us",
                "FIXED TODAY     the strike box never mirrored; the overlay drew it mirrored anyway",
                "FIXED TODAY     the sight cone's outline never mirrored either - found by LOOKING",
                "DEFECT, LEFT    the player's sword only hits east. A7's file, tagged and shipped.",
                "LIMIT           one guard, no occlusion, no blackboard, no RUNNING memory",
                "UNTESTED        no tryout. Every teaching claim here is PREDICTED.",
                "PLANNED         occlusion in the teaching arena; a flee branch at low health",
            ],
        },
        "artifact-reveal",
        [
            {"at": 0.06, "event": "the artifact card opens"},
            {"at": 0.38, "event": "the defect rows land"},
            {"at": 0.74, "event": "the UNTESTED row holds alone"},
        ]))

    out.append(still(
        "B18A", "VERDICT",
        "The close Assignment 9 asks for: the human and AI contributions, "
        "and the revision shown. The revision is read from git at build "
        "time, not typed.",
        "Who did what. The author chose the technique, wrote the four "
        "objectives, designed the three exercises and the wording of their "
        "failure messages, wrote every explanation in the tutorial, and made "
        "every human verdict - including the decision not to run a tryout, "
        "and to label what follows from that. I wrote the tree, the tests, "
        "the two teaching projects, the capture driver and this film, and I "
        "got six things wrong along the way that are all written down - two "
        "of them in the last few hours, and neither caught by a check. The "
        "game source you have been watching is the revision on screen, and "
        "the submission's own check is that a diff between it and the tag "
        "prints nothing for the game and the teaching projects.",
        "media/B18A.png", "Who wrote what", "SOURCES.md",
        "the revision read from git at build time",
        [
            {"at": 0.08, "event": "the author's column is framed"},
            {"at": 0.52, "event": "Claude's column lands"},
            {"at": 0.86, "event": "the revision holds"},
        ]))

    # ---------------------------------------------------- WALKER BOOKEND 4/4
    out.append(graphic(
        "B19", "TURN",
        "WALKER BOOKEND 4/4 - Your Turn. One concrete experiment, read "
        "aloud. Liam signs off HERE, before the final card.",
        "Your turn, and I want one thing from you, not five. Clone the "
        "starter, finish the two composites, and then do exercise three "
        "backwards: put fight above survive on purpose and run the check. "
        "Watch a tree where every single node is correct kill its own agent. "
        "That is a lesson you cannot get from reading. If you want the "
        "harder one, the teaching arena has a pillar in it that nothing "
        "currently looks at - make sight stop at a wall. Sawubona, and thank "
        "you for watching. This has been Liam, in for Bear.",
        "ClaudeComposerAsk",
        {
            "greeting": "Your turn",
            "topic": "ONE EXPERIMENT",
            "segment": "break it on purpose",
            "command": "Open teach/starter, finish BTSequence and BTSelector "
                       "so the composites stop, then open guard.gd and move "
                       "the `fight` Sequence ABOVE `survive` in _build_tree. "
                       "Run: GODOT_PROJECT=teach/starter ./scripts/run-test.sh "
                       "test_e3_priority.gd 60 - and read what it says about "
                       "an agent whose every node is correct.",
            "runningText": "one change, one check, one surprise",
            "modelLabel": "teach/starter",
            "effortLabel": "20 minutes",
        },
        "type-on",
        [
            {"at": 0.05, "event": "the Your Turn card opens"},
            {"at": 0.30, "event": "the command types on"},
            {"at": 0.88, "event": "Liam signs off"},
        ]))

    # ------------------------------------------------------------- the outro
    out.append(graphic(
        "B20", "OUTRO",
        "LOCKED. OUTRO-LOCK.md: ClaudeTitleOutro, the exact episode title, "
        "@NikBearBrown, one crisp-safe mascot below the handle, no subline, "
        "the existing slug-seeded jingle. NO narration over this card.",
        "",
        "ClaudeTitleOutro",
        {
            # `slug` seeds the mascot, the polarity and the jingle
            # (OUTRO-LOCK.md, Randomness). The component's comment says a
            # new beat sheet MUST set it and that falling back to the
            # title hash is legacy compatibility only -- which is what
            # Assignment 7's outro did. `handle` was never a prop of this
            # component and was ignored; the channel comes from the slug.
            "title": TITLE,
            "slug": SLUG,
            "durationSeconds": 5.0,
        },
        "hold",
        [{"at": 0.10, "event": "the locked card holds, jingle only"}]))

    return out


def main() -> int:
    REEL.mkdir(parents=True, exist_ok=True)
    path = REEL / "beat_sheet.json"

    measured: dict[str, float] = {}
    previous_props: dict[str, dict] = {}
    if path.is_file():
        old = json.load(io.open(path, encoding="utf-8"))
        for b in old.get("beats", []):
            rem = b.get("shot", {}).get("remotion")
            if rem and rem.get("props") is not None:
                carried = dict(rem["props"])
                if rem.get("rendered"):
                    carried["rendered"] = rem["rendered"]
                previous_props[b["beat_id"]] = carried
            if b.get("actual_duration_s"):
                measured[b["beat_id"]] = float(b["actual_duration_s"])

    takes = {}
    capture_dir = REEL / "capture"
    if capture_dir.is_dir():
        for mp4 in sorted(capture_dir.glob("take-*.mp4")):
            takes[mp4.stem] = probe_seconds(mp4)

    sheet_beats = []
    holds = []
    for b in beats():
        bid = b["beat_id"]
        words = len(b["narration_text"].split())
        # The locked outro has no narration and keeps its own fixed length.
        # It also needs `audio_policy: silence`, or the compiler refuses the
        # cut over a missing `mp3/beat-B20.mp3` that must never exist:
        # OUTRO-LOCK.md forbids narration over the final card, so the
        # absence of that file is the requirement, not an omission.
        b["estimated_duration_s"] = (round(words / WORDS_PER_SECOND, 1)
                                     if words else 5.0)
        if not words:
            b["audio_policy"] = "silence"
        seconds = measured.get(bid, float(b["estimated_duration_s"]))

        take = b["shot"].get("capture")
        if take is not None and take in takes:
            start, preferred = (float(v) for v in b["shot"]["window_s"])
            end = min(start + seconds, takes[take], preferred)
            b["shot"]["window_s"] = [round(start, 3), round(end, 3)]
            hold = seconds - (end - start)
            note = "fits" if hold < 0.05 else "HOLD %.2f s" % hold
            if hold >= 0.05:
                holds.append((bid, hold))
            print("  %-5s %-7s %6.2f-%6.2f of %5.2f s   narration %5.2f s  %s"
                  % (bid, take, start, end, takes[take], seconds, note))
        elif take is not None:
            print("  %-5s %-7s  NO CAPTURE YET - window left as authored" % (bid, take))

        props = b["shot"].get("remotion", {}).get("props")
        if props is not None:
            props["durationSeconds"] = round(seconds, 2)
            for cue in props.get("cues", []):
                cue["at"] = round(float(cue["at"]) * seconds, 2)
            was = previous_props.get(bid)
            if was is not None:
                stamp = was.pop("rendered", None)
                if stamp is not None and was == props:
                    b["shot"]["remotion"]["rendered"] = stamp
        for mark in b["shot"].get("show", []) or []:
            mark["at"] = "%.2f" % float(mark["at"])
        if bid in measured:
            b["actual_duration_s"] = round(seconds, 2)
            if (REEL / "mp3" / ("beat-%s.mp3" % bid)).is_file():
                b["audio_file"] = "mp3/beat-%s.mp3" % bid
            else:
                b.pop("audio_file", None)
        sheet_beats.append(b)

    sheet = {
        "metadata": {
            "title": TITLE,
            "slug": SLUG,
            "topic": TOPIC,
            "kind": "walkthrough",
            "playlist": "Brutalist",
            "brand": "claude-liam",
            "audience": "Course reviewers, and a Godot programmer who has "
                        "never written game AI",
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
            "teaching_contract": "code-then-result-v1",
            "game": "godot",
            "structure": "Explain -> Show -> Try, with Show the longest act",
        },
        "beats": sheet_beats,
    }
    io.open(path, "w", encoding="utf-8", newline="\n").write(
        json.dumps(sheet, ensure_ascii=False, indent=2) + "\n")

    total = sum(float(b.get("actual_duration_s") or b["estimated_duration_s"])
                for b in sheet_beats)
    # The assignment's structure, which is not the same as the beat `act`
    # labels the chassis uses: a code beat can belong to Show.
    segment_of = {
        "B00": "bookend", "B01": "bookend",
        "B01A": "EXPLAIN", "B01B": "EXPLAIN",
        "B02": "EXPLAIN", "B03": "EXPLAIN", "B04": "EXPLAIN", "B05": "EXPLAIN",
        "B06": "SHOW", "B07": "SHOW", "B08": "SHOW", "B09": "SHOW",
        "B10": "SHOW", "B11": "SHOW", "B12": "SHOW", "B13": "SHOW",
        "B14": "SHOW",
        "B15": "TRY", "B16": "TRY", "B16A": "TRY", "B16B": "TRY",
        "B17": "TRY",
        "B18": "bookend", "B18A": "bookend",
        # B19 is the Walker "Your Turn" bookend AND the Try segment's last
        # required part -- Assignment 9: "Try: one exercise from the
        # starter, its check failing with its teaching message, the fix,
        # the check passing, and a challenge the viewer can attempt from
        # the repository." B19 IS that challenge, so it is counted there.
        "B19": "TRY",
        "B20": "bookend",
    }
    acts: dict[str, float] = {}
    for b in sheet_beats:
        seconds = float(b.get("actual_duration_s") or b["estimated_duration_s"])
        key = segment_of.get(b["beat_id"], "?")
        b["segment"] = key
        acts[key] = acts.get(key, 0.0) + seconds
    print("wrote %s" % path)
    print("  %d beats, %s %.1f s (%d:%02d)"
          % (len(sheet_beats), "measured" if measured else "estimated",
             total, total // 60, total % 60))
    for act in ["bookend", "EXPLAIN", "SHOW", "TRY"]:
        print("    %-8s %6.1f s" % (act, acts.get(act, 0.0)))
    teach = {k: v for k, v in acts.items() if k in ("EXPLAIN", "SHOW", "TRY")}
    if teach and max(teach, key=lambda k: teach[k]) != "SHOW":
        print("  SHOW IS NOT THE LONGEST ACT - the assignment asks that it be.")
    code = [b["beat_id"] for b in sheet_beats
            if b["shot"].get("remotion", {}).get("props", {}).get("mode") == "code"]
    print("  %d code beats: %s" % (len(code), ", ".join(code)))
    if total > 900:
        print("  OVER 15 MINUTES - the assignment's ceiling. Cut narration.")
    if holds:
        print("  HOLDS, which the walkthrough contract forbids on gameplay:")
        for bid, hold in holds:
            print("    %s  %.2f s" % (bid, hold))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
