#!/usr/bin/env python3
"""Build the GDD explainer reel's beat sheet AND its evidence ledger.

    python -X utf8 scripts/build_gdd_beat_sheet.py [--windows]

**One script writes both files on purpose.** `verify_gdd.py` compares three
things byte for byte: the excerpt in `gdd-evidence.json`, the excerpt in the
beat's `shot.remotion.props.excerpt`, and the lines it names in `GDD.md`. Two
scripts, or a hand-typed quote anywhere, is three copies of one string kept in
step by hand -- this repository's recurring fault, named in `CHANGE-BRIEF.md`
section 9.0.16. Here the line range is the only thing authored: the text is
READ from the document at build time and written to both places.

The film reuses the walkthrough reel's fourteen 4K takes rather than rendering
new ones. They are hardlinked into this reel's `capture/` so that the evidence
ledger's paths stay inside the reel, which the checker requires, and the hashes
are taken from the files as they sit here.
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import io
import json
import math
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
REEL = ROOT / "youtube/claude-liam-walker-the-lost-gdd"
GDD = ROOT / "GDD.md"
FPS = 30
WPS = 2.95          # words per second, am_onyx, measured over the walkthrough reel

TITLE = "TheLostDesign_TiantongZhang"
SLUG = "claude-liam-walker-the-lost-gdd"

COMPOSER = (
    "Please use Walker to explain my game design document for The Lost - a "
    "side-view dungeon crawler where four adventurers went down before you, "
    "the miasma corrupted them rather than killing them, and you cure the "
    "boss instead of killing it. Walk the document itself: what it asked "
    "for, what the game kept, what it quietly dropped, and which sentences "
    "in it are still only proposals."
)

YOUR_TURN = (
    "Please revise one hypothesis in section 7.6 of The Lost's design "
    "document and specify the test that would settle it. Section 7.6 derives "
    "five player skills from the mechanics and marks all five [proposal]; "
    "three of them - knowing when to stop a combo, budgeting MP, and "
    "spending before descending - rest on systems that were never built. "
    "Pick one of the two that survive, say what a player doing it well looks "
    "like, and name the measurement that would show it."
)

# --------------------------------------------------------------------------
# The beats. `excerpt` is a (start_line, end_line) pair into GDD.md, 1-based
# and inclusive; the text is never typed here. `cards` carry the explanation,
# which is labelled as explanation and is not the document's words.
# --------------------------------------------------------------------------
BEATS = [
 {
  "id": "B00", "act": "ASK", "pattern": "ClaudeComposerAsk",
  "note": "WALKER BOOKEND 1/4. The composer card, explicitly reconstructed.",
  "text": "Sawubona - this is Liam, in for Bear. The prompt on screen is a "
          "reconstruction. It was never sent, and it is labelled for the "
          "whole time it is up. This is the design document for The Lost, "
          "and the game built from it. The document is dated the "
          "seventeenth of October. The game was finished yesterday. What "
          "follows is the document, section by section, against what "
          "actually shipped.",
 },
 {
  "id": "B01", "act": "BLUF", "pattern": "BrutalistHesitantWriter",
  "note": "WALKER BOOKEND 2/4. What exists, what is still proposed.",
  "text": "Here is the shape of it. The document has a hundred and eight "
          "numbered features and eighty-five of them are built. Twenty-one "
          "were never built at all, and the document names five of those "
          "itself rather than leaving them to be found. One sentence in it "
          "was overruled by the author, in writing, and the game went the "
          "other way. One row in it was simply wrong for two months. This "
          "film is the document read back to itself.",
 },

 # ---- section 0 --------------------------------------------------------
 {
  "id": "B02", "act": "BODY", "status": "comparison", "pattern": "GodotDesignBoard",
  "note": "GDD 0.1. Two tag systems answering different questions.",
  "excerpt": (20, 23),
  "board": {
    "title": "Two tag systems, not one",
    "section": "\u00a70.1 \u00b7 how to read the labels",
    "source": "Exact excerpt, GDD.md lines 20-23",
    "status": "COMPARISON \u00b7 who chose it, against what happened to it",
    "visualLabel": "The count, taken off the table rather than remembered",
    "cards": [
      ("[decided] / [proposal]", "WHO chose it. The author's, or Claude's and overrulable."),
      ("TESTED 56 \u00b7 CHANGED 17 \u00b7 IMPLEMENTED 8", "WHAT happened to it. 85 of the 108 rows are built."),
      ("PROPOSED 21", "Never built. The document names five of them in \u00a70.2."),
      ("HUMAN 5", "Built, and whether it is any good is the author's call."),
    ],
    "cue_on": ["tags", "eighty-five", "twenty-one", "human"],
  },
  "text": "The document carries two tag systems and they answer different "
          "questions. Decided or proposal says who chose it - the author, or "
          "Claude, and a proposal can be overruled. The status labels say "
          "what became of it. A hundred and eight rows. Twenty-one were "
          "never built at all, one is a proposal the author overruled, and "
          "one is the correction of a row that was simply wrong - which "
          "leaves eighty-five built: fifty-six covered by named checks, "
          "seventeen built differently from what the document describes, "
          "eight with no check on that particular sentence, and five left "
          "to a verdict only the author can give. Those four add to "
          "eighty-six, because one row is counted twice - tested as a "
          "mechanic and human as a skill. The numbers are counted off the "
          "table, not remembered: an earlier cut of this project's other "
          "film said eighty of a hundred and twenty-two, and both halves "
          "were wrong.",
 },
 {
  "id": "B03", "act": "BODY", "status": "implemented",
  "note": "GDD 1 and 2. The one non-generic idea, paid off on screen.",
  "take": "take-e", "window": (24.0, 38.5),
  "marks": [("0.15", "the last pip goes out"), ("0.45", "the monster becomes the man"),
            ("0.80", "he turns to face you")],
  "text": "The title names the bosses and not the player, and section two "
          "says why: you cure them, you do not kill them. That is the one "
          "idea in this document that is not generic, and it is the one the "
          "game had to get right. At zero health the boss does not die. The "
          "monster becomes the person, he turns to face you, and the music "
          "stops on the frame the hit lands. Section six calls the miasma "
          "something that corrupts rather than kills. This is that sentence, "
          "as a state machine.",
 },
 {
  "id": "B04", "act": "BODY", "status": "implemented",
  "note": "GDD 2. Two progress bars; only the invisible one is in the room.",
  "take": "take-b", "window": (0.1, 10.5),
  "marks": [("0.10", "one coloured figure, three grey outlines"),
            ("0.40", "the goddess carries the premise"),
            ("0.85", "nothing in the room prints a number")],
  "text": "Section two says the game has two progress bars and only one of "
          "them is in the interface. The visible one is floors cleared. The "
          "invisible one is how many people are standing in the room you "
          "come home to. Four places are reserved from the first launch, and "
          "the room is the readout: nothing in it prints a count. That is "
          "decided twice in the document, and it is held by a test that asks "
          "all seven speakers what they say in all sixteen roster states - "
          "two hundred and sixty-six lines - and fails if any of them "
          "contains a digit.",
 },
 {
  "id": "B05", "act": "BODY", "status": "comparison", "pattern": "GodotDesignBoard",
  "note": "GDD 3. The loop, and the one line in it nobody has measured.",
  "excerpt": (340, 341),
  "board": {
    "title": "The loop, and the line with no measurement",
    "section": "\u00a73 \u00b7 game flow",
    "source": "Exact excerpt, GDD.md lines 340-341",
    "status": "COMPARISON \u00b7 three rows built differently, one never measured",
    "visualLabel": "What the chart says, against what the game does",
    "cards": [
      ("title \u2192 hall \u2192 floor \u2192 hall", "BUILT. One arrow out of a purification and it goes home."),
      ("\"requires the key from the floor above\"", "CHANGED. The gate is the roster, not a held key."),
      ("\"locked boss door\"", "CHANGED. An unlocked arch. The key is the floor EXIT's."),
      ("\"15-25 minutes\"", "NEVER MEASURED. The save times a boss fight, not a floor."),
    ],
    "cue_on": ["chart", "roster", "arch", "fifteen"],
  },
  "text": "The flow chart is four boxes and the game is those four boxes. "
          "Three of its rows were built differently, and the document's own "
          "status table says so. The descent gate is the roster rather than "
          "a key you hold. The locked boss door is an unlocked arch - the "
          "key is what the floor's exit wants. And the purified boss does "
          "not walk out, because there is nowhere yet for him to walk to. "
          "The last line is the interesting one. Fifteen to twenty-five "
          "minutes a floor is a human verdict and nobody has ever measured "
          "it. The one number this game saves times a boss fight, not a "
          "floor.",
 },
 {
  "id": "B06", "act": "BODY", "status": "comparison",
  "note": "GDD 3. The arch with no lock, and the chest on the approach.",
  "take": "take-e", "window": (8.0, 24.0),
  "marks": [("0.20", "the approach, with small monsters on it"),
            ("0.55", "the arch - no lock, no key, no prompt"),
            ("0.85", "the arena behind it")],
  "text": "Here is that change on screen. A floor is an approach with small "
          "monsters on it, then an arch, then the arena. The arch has no "
          "lock. Nothing is spent to pass it and nothing refuses you. No "
          "wall moved to make the arena either: it is carved out of the "
          "nineteen hundred and twenty pixels the room has always been, and "
          "a single float on the floor's resource decides where it starts. "
          "The three floors that leave that float at zero get no arch, no "
          "arena and no minions at all.",
 },

 # ---- sections 4, 5, 6 -------------------------------------------------
 {
  "id": "B07", "act": "BODY", "status": "comparison", "pattern": "GodotDesignBoard",
  "note": "GDD 4. The build list, and the five rows that did not ship.",
  "excerpt": (362, 368),
  "board": {
    "title": "A build list, not a wish list",
    "section": "\u00a74 \u00b7 game elements and assets",
    "source": "Exact excerpt, GDD.md lines 362-368",
    "status": "COMPARISON \u00b7 most of it shipped; five rows did not",
    "visualLabel": "Row by row, against the repository",
    "cards": [
      ("Chest, contents eject, no menu", "BUILT, and the absence of an inventory is the feature."),
      ("Floor key, distinct per floor", "BUILT. Four keys, four floors."),
      ("MP flask \u00b7 MP bar \u00b7 equipped magic", "NOT BUILT. There is no MP anywhere in the project."),
      ("\"4 tilesets, one per floor\"", "CHANGED. No TileMap exists. Four palettes, four light directions."),
    ],
    "cue_on": ["chest", "key", "flask", "tilesets"],
  },
  "text": "Section four calls itself a build list and not a wish list, and "
          "most of it shipped. The chest is there and its contents eject "
          "into the room, which the document decides twice: the player never "
          "opens a menu to take them. The keys are there, one per floor. "
          "What is not there is MP - no flask, no bar, no equipped magic - "
          "and there is no MP anywhere in this project except three comments "
          "explaining its absence. The four tilesets are not tilesets "
          "either. There is no tile map in this game at all. There are four "
          "palettes and four directions of light, drawn in code.",
 },
 {
  "id": "B08", "act": "BODY", "status": "proposed", "pattern": "GodotDesignBoard",
  "note": "GDD 5. The strongest sentence in the document, and it did not happen.",
  "excerpt": (391, 394),
  "board": {
    "title": "The sentence that did not happen",
    "section": "\u00a75 \u00b7 main characters",
    "source": "Exact excerpt, GDD.md lines 391-394",
    "status": "PROPOSED \u00b7 decided in the document, never built",
    "visualLabel": "What a weapon line actually is",
    "cards": [
      ("Four signature techniques", "PROPOSED. One per predecessor. None exists."),
      ("The smith's sword, and a staff", "BUILT. A free swap, either direction, at the forge."),
      ("Two reforges", "BUILT, and the MERCHANT hands them over, not the smith."),
      ("OREN \u00b7 VASHTI \u00b7 CALDER \u00b7 ISOLDE", "The document names nobody. These four are Claude's, and the author's to overwrite."),
    ],
    "cue_on": ["techniques", "staff", "reforges", "names"],
  },
  "text": "This is the strongest sentence in the document and it did not "
          "happen. Each purified predecessor was to hand you the weapon or "
          "the magic that was theirs, so that you end the game fighting with "
          "four other people's signature techniques. That is the mechanical "
          "version of the story's point, it is marked decided, and none of "
          "it was built. What exists instead is one weapon line: the smith's "
          "sword, a staff that swaps with it for free, and two reforges. "
          "One more thing belongs here. The four predecessors have names in "
          "the game and the document names nobody. Oren, Vashti, Calder and "
          "Isolde are Claude's invention, flagged as such, and the author's "
          "to overwrite by editing one array.",
 },
 {
  "id": "B09", "act": "BODY", "status": "implemented",
  "note": "GDD 6. The clean white temple, and the ending the document left open.",
  "take": "take-k", "window": (2.0, 30.0),
  "marks": [("0.15", "gold light, no torches, no broken lip"),
            ("0.55", "the pilgrims, who shoot back"),
            ("0.85", "it looks safe and it is not")],
  "text": "Section six says the fourth floor is a clean white temple and "
          "that this is the problem with it. It is the friendliest-looking "
          "room in the game: an even gold wash, no torches, and the only "
          "floor of the four whose lit lip is not broken by its own traps. "
          "Its small monsters are the first in the game that shoot back. "
          "Section seven point four puts it in the hazard column in four "
          "words - looks safe, and is not - and that is the whole design of "
          "the floor. The ending the document deliberately left open was "
          "written: everybody except the goddess goes up.",
 },

 # ---- section 7 --------------------------------------------------------
 {
  "id": "B10", "act": "BODY", "status": "comparison", "pattern": "GodotDesignBoard",
  "note": "GDD 7.2. Six of seven inputs are real; two decided rows are not.",
  "excerpt": (451, 452),
  "board": {
    "title": "Six inputs of seven",
    "section": "\u00a77.2 \u00b7 game mechanics",
    "source": "Exact excerpt, GDD.md lines 451-452",
    "status": "COMPARISON \u00b7 both missing rows are marked [decided]",
    "visualLabel": "The input table against the input map",
    "cards": [
      ("Run \u00b7 Jump \u00b7 Attack \u00b7 Roll \u00b7 Interact", "BUILT. Seven actions in the project's input map."),
      ("Hold Attack \u2192 combo", "NOT BUILT. One committed swing: 18 frames, LOOP_NONE, uncancellable."),
      ("Magic, costs MP", "NOT BUILT. The staff exists and costs nothing."),
      ("Three resources: HP, MP, gold", "CHANGED to two. Gold is earned and buys nothing."),
    ],
    "cue_on": ["inputs", "combo", "magic", "resources"],
  },
  "text": "Six of the seven inputs in this table are real. The two that are "
          "not are both marked decided, which is the author's own tag. "
          "Holding attack was to chain the basic attacks automatically; what "
          "was built instead is one committed swing - eighteen frames, no "
          "loop, and it cannot be cancelled, restarted or turned. That "
          "single clip is what every reach number in this project is "
          "measured against, so a combo would not have been an addition, it "
          "would have been a different game. Magic costs MP in this table "
          "and MP does not exist, so the staff costs nothing. Three "
          "resources became two.",
 },
 {
  "id": "B11", "act": "BODY", "status": "observed",
  "note": "GDD 7.2. The one defensive verb, and its window is measured.",
  "take": "take-n", "window": (0.3, 9.6),
  "marks": [("0.20", "walked onto the plate: hit, five to four"),
            ("0.55", "armed again, and rolled across it"),
            ("0.85", "no hit, health unchanged")],
  "text": "The roll is the whole defensive game in this document - no block, "
          "no parry, one verb - and its numbers are measured rather than "
          "argued. Three hundred milliseconds committed, invulnerable from "
          "fifty to two hundred and fifty, which is exactly twice a guard's "
          "strike window: a roll begun on the worst possible frame still "
          "clears one whole attack. And the invulnerability is not a flag "
          "anything checks. The player leaves the collision layer, so every "
          "attacker in the game misses without knowing the roll exists. Here "
          "it is against a trap, twice: walked onto, then rolled across.",
 },
 {
  "id": "B12", "act": "BODY", "status": "comparison",
  "note": "GDD 7.2. The chest, and the half of the loop that is not built.",
  "take": "take-d", "window": (3.0, 20.5),
  "marks": [("0.15", "E opens the lid"), ("0.45", "the contents arc into the room"),
            ("0.80", "the counter moves because they were walked over")],
  "text": "The chest is the clearest case in the document of an absence "
          "being a feature rather than a gap. Contents eject automatically; "
          "the player never opens a menu to take them; no inventory screen "
          "interrupts a run. All of that is decided, twice, and all of it "
          "shipped - there is no array of held items anywhere in the chest's "
          "code. What the player ends up with is gold and health, two "
          "numbers that already existed. But section seven point five calls "
          "carrying four thousand gold down an uncleared floor the real "
          "gamble, and gold buys nothing. This is the earning half of a loop "
          "whose other half was never built.",
 },
 {
  "id": "B13", "act": "BODY", "status": "comparison",
  "note": "GDD 7.3. What a power-up turned out to be.",
  "take": "take-h", "window": (0.2, 14.6),
  "marks": [("0.10", "the mark over his head"), ("0.50", "the tier is handed over"),
            ("0.85", "the mark goes out")],
  "text": "Section seven point three says the blacksmith upgrades weapon "
          "damage for gold and the merchant sells flasks. Neither is true "
          "now, and the change is the author's. The smith swaps the sword "
          "and the staff for free. The merchant hands over two reforges, "
          "also free - longer after the first floor, a thrown cut after the "
          "third - and wears a mark over his head when one is waiting. He "
          "sells nothing. Underneath, two questions the code keeps apart: "
          "what the roster has EARNED is derived and no field holds it, "
          "while what he has HANDED OVER is written to the save.",
 },
 {
  "id": "B14", "act": "BODY", "status": "comparison", "pattern": "GodotDesignBoard",
  "note": "GDD 7.4. Four hazards that were to define four floors.",
  # **Not line 503.** That is the hazard column's own table row, and it
  # carries the floor's Chinese name - the board's typeface has no CJK
  # glyphs, so it would have rendered as boxes, and one row of a table
  # without its header does not read as a quotation anyway. The challenge
  # curve makes the same claim in the document's own prose: one floor, one
  # thing it punishes.
  "excerpt": (512, 515),
  "board": {
    "title": "The hazard that defines the floor",
    "section": "\u00a77.4 \u00b7 levels and challenges",
    "source": "Exact excerpt, GDD.md lines 512-515",
    "status": "COMPARISON \u00b7 two of four are real, one is drawn, one is absent",
    "visualLabel": "Four floors, four defining hazards",
    "cards": [
      ("1 \u00b7 water slows the roll", "DRAWN, NOT BUILT. The water is visible and slows nothing."),
      ("2 \u00b7 the ground is a timer", "NOT BUILT. Named as absent in eight dated revisions."),
      ("3 \u00b7 verticality and sightlines", "BUILT. Seven ledges, and a boss who sees 280 px."),
      ("4 \u00b7 looks safe, and is not", "BUILT. A chain, a barrage, and minions that shoot."),
    ],
    "cue_on": ["water", "timer", "sightlines", "safe"],
  },
  "text": "Four floors, and each was to be defined by one hazard. Two of the "
          "four are real. Floor three is verticality and sightlines, and its "
          "boss sees you from two hundred and eighty pixels, most of a "
          "screen. Floor four looks safe and is not. Floor one's water is "
          "drawn and slows nothing. And floor two's sinking ground - the "
          "ground is a timer - was never built. That one is named as absent "
          "in nine separate dated revisions of this project's change brief, "
          "which is the honest record: floor two is a harder arrangement of "
          "floor one's hazards, plus a boss with a second verb.",
 },
 {
  "id": "B15", "act": "BODY", "status": "observed", "pattern": "GodotDesignBoard",
  "note": "The rule the document never asked for, found by playing.",
  "board": {
    "title": "The rule the document never asked for",
    "section": "not in the GDD \u00b7 found by playing",
    "source": "Measured by godot/tests/audit_jump_reach.gd, driving the real player",
    "status": "OBSERVED \u00b7 measured, then budgeted below the measurement",
    "visualLabel": "A floor must be crossable",
    "cards": [
      ("Step up 39 px \u00b7 gap 58 \u00b7 rising gap 44", "MEASURED. The arithmetic alone says 37.56; the body is a box whose feet catch a lip."),
      ("Budget 36 / 48 / 40", "Chosen BELOW the measurement, after seeing it."),
      ("A wall is a ledge too high to climb and too low to pass under", "Run 14 shipped three of them."),
      ("82 passing checks said nothing", "They asked what a room IS, never whether a player can cross it."),
    ],
    "cue_on": ["measured", "budget", "wall", "checks"],
  },
  "text": "This is the rule the document never asked for, and the author "
          "found it in thirty seconds by playing. Floor two shipped with "
          "three ledges that were walls - too high to jump onto and too low "
          "to walk under - and eighty-two passing checks had nothing to say "
          "about it, because every one of them asked what a room IS and none "
          "asked whether a player can get across it. The numbers were then "
          "measured rather than derived: thirty-nine pixels of step, "
          "fifty-eight of level gap. The arithmetic alone gives thirty-seven "
          "and a half, and would have condemned a ledge the game can reach.",
 },
 {
  "id": "B16", "act": "BODY", "status": "comparison",
  "note": "GDD 7.5. Losing, and the pressure with no stake in it.",
  "take": "take-m", "window": (21.0, 39.6),
  "marks": [("0.20", "health reaches zero"), ("0.50", "THE LOST, over the room itself"),
            ("0.80", "TRY AGAIN and TO THE SHRINE")],
  "text": "Section seven point five says death takes the gold and nothing "
          "else - weapons kept, keys kept, purified bosses stay purified, "
          "nobody is rescued twice. That is exactly what happens. It also "
          "says there is no game-over screen and no run counter. There is a "
          "card, and it sits over the room you died in rather than loading "
          "anything, and it leads with the retry. The two doors it offers "
          "are not the two a cleared floor offers. What is missing is the "
          "stake: the economic pressure this section describes has nothing "
          "to buy.",
 },
 {
  "id": "B17", "act": "BODY", "status": "pending", "pattern": "GodotDesignBoard",
  "note": "GDD 7.6. Five derived skills; three cannot be exercised.",
  "excerpt": (538, 539),
  "board": {
    "title": "Five skills, and three of them cannot be practised",
    "section": "\u00a77.6 \u00b7 player skills",
    "source": "Exact excerpt, GDD.md lines 538-539",
    "status": "PENDING \u00b7 all five are [proposal]; no per-skill verdict exists",
    "visualLabel": "Derived from the mechanics - including the ones that do not exist",
    "cards": [
      ("1 \u00b7 Roll timing", "EXERCISABLE. The roll is built and measured."),
      ("2 \u00b7 Knowing when to stop a combo", "CANNOT. There is no combo."),
      ("3 \u00b7 MP budgeting", "CANNOT. There is no MP."),
      ("5 \u00b7 Reading a room fast", "EXERCISABLE. A hazard that starts where you are."),
    ],
    "cue_on": ["derived", "combo", "budget", "room"],
  },
  "text": "Section seven point six derives five player skills from the "
          "mechanics above it, and marks all five as proposals offered for "
          "correction. That honesty is worth something, because three of the "
          "five cannot be practised. Knowing when to stop a combo needs a "
          "combo. Budgeting MP needs MP. Spending before you descend needs "
          "something to spend on. Two survive - rolling on the attack rather "
          "than the wind-up, and reading a room fast - and whether a player "
          "actually learns either is a question no test in this project "
          "asks. It is the kind of claim a document can make and a suite "
          "cannot close.",
 },

 # ---- sections 8, 9, 10 ------------------------------------------------
 {
  "id": "B18", "act": "BODY", "status": "implemented",
  "note": "GDD 8. Light direction is the rule that holds the four together.",
  "take": "take-j", "window": (2.0, 30.0),
  "marks": [("0.20", "the light rakes in from the side"),
            ("0.55", "seven ledges, and the climb"),
            ("0.85", "no number anywhere on screen")],
  "text": "Section eight gives the art one rule that does real work: light "
          "direction. Cold from above on the flooded floor, orange from "
          "below on the lava, raking in from the side here, an even gold "
          "wash in the temple. Four floors, four directions, and the "
          "document is explicit that no floor number appears on screen - the "
          "light tells you. That is held: the hall runs on a fixed camera "
          "with no canvas layer at all, and a test counts them and expects "
          "zero. What a test cannot assert is whether a player can tell the "
          "four apart, and that one is the author's to answer.",
 },
 {
  "id": "B19", "act": "BODY", "status": "comparison",
  "note": "GDD 9. Four of six ideas unbuilt; the one that shipped carries the theme.",
  "take": "take-e", "window": (38.5, 48.7),
  "marks": [("0.15", "the room, after the hit"), ("0.50", "the key is thrown"),
            ("0.85", "no music under any of it")],
  "text": "Section nine asks for a shrine melody that gains a voice per "
          "rescue, ambience made from each floor's own material, separate "
          "boss music, and about sixteen sound cues. What shipped is one "
          "music loop for the whole game and four cues. But the one idea in "
          "section nine that was built is the one that carries the theme: "
          "the boss music stops on the frame the hit lands. Not a fade, not "
          "a sting. What you are hearing now is that silence - the room, "
          "after. No suite covers the audio, so that claim rests on the "
          "footage and on reading one file.",
 },
 {
  "id": "B20", "act": "BODY", "status": "comparison", "pattern": "GodotDesignBoard",
  "note": "GDD 10. The block nobody corrected, beside the row that was.",
  "excerpt": (645, 653),
  "board": {
    "title": "The block nobody corrected",
    "section": "\u00a710 \u00b7 technical description",
    "source": "Exact excerpt, GDD.md lines 645-653",
    "status": "COMPARISON \u00b7 one row was corrected in place; this block was not",
    "visualLabel": "Checked against the project, line by line",
    "cards": [
      ("Autoloads: GameState, AudioBus, SaveSystem", "THERE ARE NONE. project.godot has no [autoload] section at all."),
      ("UI.tscn - HP, MP, gold, magic, keys", "No such scene. No MP, no equipped magic, no key icons."),
      ("Renderer: GL Compatibility", "WRONG FOR TWO MONTHS. Corrected in place, with a visible note."),
      ("Keyboard and gamepad", "No joypad event is bound to any action."),
    ],
    "cue_on": ["autoloads", "interface", "renderer", "gamepad"],
  },
  "text": "Section ten is where a design document ages fastest, and this one "
          "shows it twice. The renderer row said GL Compatibility from the "
          "day it was written and the project has said Forward Plus since "
          "its first commit - wrong for two months, and corrected in place "
          "with a note rather than quietly. The scene block beside it was "
          "not corrected. It still names three autoloads, and there is no "
          "autoload section in this project at all - deliberately, because "
          "the save path has to be injectable and an autoload is a global "
          "nothing can inject into. It names an interface with MP and magic "
          "and key icons, and none of those exist.",
 },
 {
  "id": "B21", "act": "BODY", "status": "comparison", "pattern": "GodotDesignBoard",
  "note": "GDD 0.3. The sentence the author overruled, and what it bought.",
  "excerpt": (66, 68),
  "board": {
    "title": "The sentence the author overruled",
    "section": "\u00a70.3 \u00b7 the override, dated",
    "source": "Exact excerpt, GDD.md lines 66-68",
    "status": "COMPARISON \u00b7 a [proposal] is Claude's, and the author may overrule it",
    "visualLabel": "What four floors cost, and what two would have cost",
    "cards": [
      ("The proposal", "Cut floor COUNT, not floor QUALITY. Two finished floors tell the same story."),
      ("The override, 2026-12-11", "The author's own words, quoted in CHANGE-BRIEF.md \u00a79.0.11."),
      ("What shipped", "Four floors, four bosses, four light directions, one scene."),
      ("What it cost", "Floor two's hazard, per-floor music, and a shop with stock."),
    ],
    "cue_on": ["proposal", "overruled", "four", "cost"],
  },
  "text": "This is the one sentence in the document that was formally "
          "overruled, and the convention is worth stating. A proposal is "
          "Claude's and the author may overrule it. This proposal said that "
          "if the schedule compressed, the correct cut was floor count and "
          "not floor quality - two finished floors telling the same story as "
          "four. On the eleventh of December the author said otherwise, in "
          "his own words, and four floors shipped from one scene and four "
          "resources. What it cost is on the record too: floor two's own "
          "hazard, music per floor, and a merchant with anything to sell.",
 },

 # ---- what the assignment asks Film 2 for, beyond the document ---------
 # The brief's Film 2 list is three things, not one: walk the GDD, walk the
 # PITCH LEDGER, and explain the technique, the save rules and the export
 # state with evidence. The first cut had only the GDD, which is why B22 and
 # B23 exist. Neither maps to a `## ` heading in GDD.md, so neither appears
 # in SECTIONS - the checker constrains sections, not beats.
 {
  "id": "B22", "act": "BODY", "status": "comparison", "pattern": "GodotDesignBoard",
  "note": "not in the GDD. The Assignment 8 pitch ledger, row counts from README.md.",
  "board": {
    "title": "The pitch, against what happened",
    "section": "Assignment 8 \u00b7 pitch/PROJECT-BRIEF.md \u00a7B",
    "source": "pitch/PROJECT-BRIEF.md \u00a7B; the row-by-row table is in README.md",
    "status": "COMPARISON \u00b7 sixteen promises, none of them started when it was written",
    "visualLabel": "Fifteen delivered, one changed, none dropped",
    "cards": [
      ("The promise", "Sixteen items under 'will exist'. 'Nothing in this list has been started.'"),
      ("The prediction, 2026-11-28", "Six delivered or changed, ten dropped."),
      ("What happened", "Fifteen delivered, one changed, none dropped."),
      ("The useful part", "Four of the ten dropped reasons did not survive being read."),
    ],
    "cue_on": ["sixteen", "ten", "Fifteen", "reasons"],
  },
  "text": "Assignment eight's pitch ended with sixteen things that would "
          "exist, under the line: nothing in this list has been started. "
          "The brief for this assignment predicted six of them delivered or "
          "changed and ten dropped. What actually happened is fifteen "
          "delivered, one changed, and none dropped. The interesting part "
          "is not the score. Four of those ten dropped reasons did not "
          "survive being read back - the roll's reason was false, the "
          "chest's was backwards, the shrine's was a category error, and "
          "the summary line could not add up its own table.",
 },
 {
  "id": "B23", "act": "BODY", "status": "implemented", "pattern": "GodotDesignBoard",
  "note": "not in the GDD. The technique, the save rules and the export state.",
  "board": {
    "title": "The technique, the save rules, the state claimed",
    "section": "CHANGE-BRIEF.md \u00a7\u00a73-4, committed before the code",
    "source": "CHANGE-BRIEF.md \u00a73 and \u00a74, committed 2026-11-28 at a4b450d",
    "status": "IMPLEMENTED \u00b7 each rule was written before the thing it governs",
    "visualLabel": "Source-ready, and the evidence for it is a kept failure",
    "cards": [
      ("The technique", "A9's behaviour tree. Four bosses, 15 minions, three verbs in three disjoint bands."),
      ("One tree", "test_guard_bt.gd is 53 checks and UNEDITED across the four runs that added a verb."),
      ("The save rules", "Version read first. A newer file is never overwritten. Validate, then assign."),
      ("The export", "Pack succeeds: 326 entries. Release fails: no templates. The error is kept."),
    ],
    "cue_on": ["tree", "unedited", "version", "templates"],
  },
  "text": "Three things this assignment's brief specified before any of "
          "them existed. The technique is Assignment nine's behaviour tree, "
          "and it now drives four bosses and fifteen minions with three "
          "verbs in three distance bands that do not overlap - one tree "
          "shape, and its own suite is fifty-three checks, unedited across "
          "all four runs that added a verb to it. The save rules were "
          "committed a month before there was a save file to write them "
          "about: read version first, never overwrite a newer file, "
          "validate the whole file before touching live state. And the "
          "state claimed is source-ready. The pack exports, three hundred "
          "and twenty-six entries. The release does not, because the "
          "templates are not installed, and that failure is kept as the "
          "evidence rather than described.",
 },

 # ---- bookends ---------------------------------------------------------
 {
  "id": "B24", "act": "VERDICT", "pattern": "ClaudeVerdictArtifact",
  "note": "WALKER BOOKEND 3/4 - Verdict. The author's own play-through verdict "
          "is recorded here because he gave it; it is not inferred from a "
          "render succeeding.",
  "text": "The verdict. Claude organised a hundred and eight rows, traced "
          "each one to a file, and ran four thousand six hundred and five "
          "headless assertions across thirty-three suites. Every section of "
          "this document is covered by a narrated beat, and every quotation "
          "you saw was read out of the file at build time rather than typed. "
          "The author has played the finished game from launch to ending and "
          "says it holds up - that is his verdict and this film does not "
          "write it for him. What it still does not settle is the measured "
          "part: nobody has timed a floor against the document's fifteen to "
          "twenty-five minutes, no screen reader has ever been tried, and "
          "there is no gamepad. Those are open, and saying so is the point.",
 },
 {
  "id": "B25", "act": "VERDICT", "pattern": "ClaudeVerdictArtifact",
  "note": "The five Supervisory Capacities, each with one cited moment. The "
          "assignment asks Film 2's Verdict for these by name. Every moment "
          "and every commit here is read off FRICTIONAL.md's own section, "
          "which is the author's writing; this beat quotes it and adds "
          "nothing to it.",
  "text": "The five supervisory capacities, each with one moment and the "
          "commit it happened in. Plausibility auditing: eighty-two passing "
          "checks about four floors, and three of those floors could not be "
          "crossed - found in thirty seconds of play and by no suite. "
          "Problem formulation: the save rules, written and committed "
          "before any save code existed. Tool orchestration: twenty-five "
          "agent runs, each ending by writing the handoff file and each "
          "starting by rerunning what it listed. Interpretive judgment: a "
          "line of dialogue may react to who is home and may never report "
          "how many - no check could have produced that rule, and once it "
          "existed a check enforced it completely. Executive integration: "
          "one tree for four bosses, one scene for four floors, and the "
          "Blender layer that a green check covered for two months while "
          "no scene the game reaches had it in. The author specified and "
          "judged. The models built.",
 },
 {
  "id": "B26", "act": "YOUR-TURN", "pattern": "ClaudeComposerAsk",
  "note": "WALKER BOOKEND 4/4 - Your Turn. A bounded prompt against 7.6.",
  "text": "Your turn, and it is a bounded one. Section seven point six is "
          "five hypotheses about what a good player does, all five marked "
          "proposal, and three of them rest on systems that do not exist. "
          "Take one of the two that survive. Say what doing it well actually "
          "looks like, and name the measurement that would show it - not a "
          "test that the roll has i-frames, which this project already has, "
          "but something that would tell you a player learned to use them. "
          "That is the kind of claim a document can make and a suite cannot "
          "close. I'm Liam, in for Bear. Thanks for watching.",
 },
 {
  "id": "B27", "act": "OUTRO", "pattern": "ClaudeTitleOutro",
  "note": "Locked outro. Jingle only, no narration and no game audio.",
  "text": "",
 },
]

# Eight lines. The Verdict card is a fixed height: thirteen lines overflowed it
# on the walkthrough reel and Gate V called it an edge-bleed BLOCKER. Every
# line is whole and under 75 characters, because the card numbers each line
# and a continuation reads as a finding of its own.
VERDICT_LINES = [
    "COVERED         11 of 11 top-level sections, each by a narrated beat",
    "QUOTED          9 exact excerpts, read from GDD.md at build time",
    "WORKS, HEADLESS 4,605 assertions across 33 suites, 0 failures",
    "BUILT           85 of the document's 108 rows",
    "NOT BUILT       21 rows. The document names five of them itself.",
    "OVERRULED       1 sentence, by the author, in writing, dated",
    "CORRECTED       1 row that was wrong for two months",
    "PLAYED          launch to ending, by the author, 2026-12-20",
]

# The second Verdict card. Five lines, same width rule as above. Every moment
# and every commit is read off FRICTIONAL.md's own "five Supervisory
# Capacities" section - the author's writing - rather than restated from the
# code, so the film and the log cannot drift apart.
CAPACITY_LINES = [
    "PA  82 green checks, and a floor nobody could cross    52912ff",
    "PF  the save rules, committed before any save code     a4b450d",
    "TO  25 runs, each ending and starting in HANDOFF.md",
    "IJ  a line may say WHO is home, never HOW MANY         366e0df",
    "EI  one tree, four bosses; the A3 layer shipped late   454533d",
]

SECTIONS = [
    ("0. Status, 2026-12-19", ["B02", "B21"],
     "The two tag systems and the count (0.1), and the overruled sentence (0.3)."),
    ("1. Name", ["B03"], "The title names the bosses, and why that is the premise."),
    ("2. Concept", ["B03", "B04"], "Cure rather than kill; two progress bars, one of them the room."),
    ("3. Game Flow", ["B05", "B06"], "The loop, the three rows built differently, the unmeasured line."),
    ("4. Game Elements / Assets", ["B07"], "The build list row by row against the repository."),
    ("5. Main Characters", ["B08"], "The four predecessors, and the weapon line that was not built."),
    ("6. Story", ["B09"], "The miasma, the clean white temple, and the ending."),
    ("7. Gameplay", ["B10", "B11", "B12", "B13", "B14", "B15", "B16", "B17"],
     "Inputs, the roll, the chest, services, hazards, crossability, losing, player skills."),
    ("8. Graphics and Styling", ["B18"], "Light direction as the rule, and no number on screen."),
    ("9. Music and Sound Effects", ["B19"], "Four of six ideas unbuilt; the one that shipped."),
    ("10. Technical Description", ["B20"], "The corrected row and the uncorrected block."),
]


def sha(path: pathlib.Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def cues_for(text: str, phrases: list, seconds: float) -> list:
    """Reveal each card as its phrase is spoken.

    **This is a proportional estimate and FACTCHECK.md says so.** Kokoro's
    `timings.json` records one duration per beat, not per word, so there is no
    word-level timing to bind to; the cue is the phrase's word index scaled by
    the measured length of the whole beat. Honest about being an estimate
    beats claiming a word timing nobody measured."""
    words = [w.strip(".,;:-\u2014\"'").lower() for w in text.split()]
    out = []
    for i, phrase in enumerate(phrases):
        key = phrase.lower()
        idx = next((n for n, w in enumerate(words) if w.startswith(key)), None)
        at = round(seconds * (idx / len(words)), 2) if idx is not None else \
            round(seconds * (i + 1) / (len(phrases) + 1), 2)
        out.append({"at": at, "card": i})
    return out


def count_labels(lines: list) -> int:
    """Tally the feature table's labels, so no film has to remember them.

    **This table has now been miscounted twice, in two different
    directions.** The walkthrough reel's first cut said eighty of a hundred
    and twenty-two - a row count nobody had recounted, and a built count
    that dropped the HUMAN rows the document's own legend calls built. Then
    a mid-build "correction" to THIS film said eighty-seven, by counting the
    CORRECTED and the OVERRULED rows as built features. Neither is.

    **CORRECTED is the renderer row** - the document said GL Compatibility
    and the project has said Forward+ since its first commit. That is a fix
    to the document, not a feature delivered. **OVERRULED is the scope cut**
    - a proposal the author rejected, so the thing in that row is precisely
    what did NOT happen.

    So BUILT is rows minus PROPOSED, CORRECTED and OVERRULED, and the
    cross-check is the union of the four built labels less the one row that
    carries two of them (section 7.6's roll timing, TESTED as a mechanic and
    HUMAN as a skill). The two derivations are printed together and the
    command exits nonzero if they disagree, so no film has to trust either
    one alone.
    """
    import collections
    start = next(i for i, l in enumerate(lines) if l.startswith("### 0.5"))
    stop = next(i for i, l in enumerate(lines) if i > start and l.startswith("## "))
    names = ("TESTED", "IMPLEMENTED", "CHANGED", "PROPOSED", "HUMAN",
             "CORRECTED", "OVERRULED")
    tally, rows, twice = collections.Counter(), 0, []
    for line in lines[start:stop]:
        if not line.startswith("|"):
            continue
        cells = [c.strip() for c in line.strip("|").split("|")]
        if len(cells) != 3 or cells[1] == "Label" or set(cells[1]) <= set("- "):
            continue
        rows += 1
        hit = [n for n in names if n in cells[1]]
        if len(hit) != 1:
            twice.append((cells[0][:46], cells[1]))
        for n in hit:
            tally[n] += 1
    print("GDD.md section 0.5: %d feature rows, %d label hits"
          % (rows, sum(tally.values())))
    for n in names:
        print("  %-12s %3d" % (n, tally[n]))
    for what, lab in twice:
        print("  two labels on one row: %s - %s" % (what, lab))
    built = rows - tally["PROPOSED"] - tally["CORRECTED"] - tally["OVERRULED"]
    print("  BUILT        %3d   = %d rows - %d PROPOSED - %d CORRECTED "
          "- %d OVERRULED" % (built, rows, tally["PROPOSED"],
                              tally["CORRECTED"], tally["OVERRULED"]))
    union = (tally["TESTED"] + tally["IMPLEMENTED"] + tally["CHANGED"]
             + tally["HUMAN"] - len(twice))
    print("  cross-check  %3d   = TESTED + IMPLEMENTED + CHANGED + HUMAN, "
          "less %d row(s) carrying two labels" % (union, len(twice)))
    if union != built:
        print("  MISMATCH - the two derivations disagree; do not quote either")
        return 1
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--windows", action="store_true",
                    help="print each footage beat's take and window, then exit")
    ap.add_argument("--count", action="store_true",
                    help="tally GDD.md section 0.5's labels, then exit")
    args = ap.parse_args()

    doc = io.open(GDD, encoding="utf-8", newline="").read()
    lines = doc.splitlines()
    if args.count:
        return count_labels(lines)
    if args.windows:
        for b in BEATS:
            if b.get("take"):
                print("%-5s %-7s %5.1f-%5.1f" % (b["id"], b["take"], b["window"][0], b["window"][1]))
        return 0

    old = {}
    sheet_path = REEL / "beat_sheet.json"
    if sheet_path.is_file():
        for b in json.loads(io.open(sheet_path, encoding="utf-8").read())["beats"]:
            old[b["beat_id"]] = b

    beats, excerpts, used_takes = [], [], set()
    for spec in BEATS:
        bid, text = spec["id"], spec["text"]
        was = old.get(bid)
        measured = was.get("actual_duration_s") if was and was.get("narration_text") == text else None
        est = round(measured if measured else max(1.0, len(text.split()) / WPS), 3)
        # The outro has no narration and is not one second long: the locked
        # `ClaudeTitleOutro` runs for its own `durationSeconds`, and a beat
        # sheet that says otherwise makes SHOTLIST.md disagree with the film.
        if spec["pattern"] == "ClaudeTitleOutro" if spec.get("pattern") else False:
            est = 5.0

        if spec.get("take"):
            start, stop = spec["window"]
            used_takes.add(spec["take"])
            shot = {
                "type": "FOOTAGE", "class": "SHOW", "source": "capture",
                "motion": "gameplay", "capture": spec["take"],
                "evidence_media": "capture/%s.mp4" % spec["take"],
                "window_s": [start, stop],
                "show": [{"at": a, "event": e} for a, e in spec["marks"]],
            }
            # `clip_s` and `hold_s` are `build_media_clips.py`'s to write, and
            # this builder used to WIPE them on every re-run after it - which
            # is why SHOTLIST.md once reported 603 s of a 725 s film and 0 %
            # held. They are reproduced here from the window and the measured
            # narration, which is the same arithmetic that script does, so a
            # rebuild no longer loses them. **It is still not the authority**:
            # `build_media_clips.py` refuses outright if a window is longer
            # than its beat, and only it knows what ffmpeg actually wrote.
            if measured:
                shot["clip_s"] = round(stop - start, 3)
                shot["hold_s"] = round(measured - (stop - start), 3)
        else:
            pat = spec["pattern"]
            props = {"durationSeconds": est}
            if pat == "ClaudeComposerAsk":
                props.update({
                    "greeting": "Sawubona, Liam",
                    "topic": "WALKER - THE LOST, THE DESIGN",
                    "segment": "Your turn" if bid == "B26" else "The Lost, by the document",
                    "command": YOUR_TURN if bid == "B26" else COMPOSER,
                    "modelLabel": "Claude Opus 5", "effortLabel": "High",
                })
                if bid == "B26":
                    props["runningText"] = "YOUR TURN"
            elif pat == "BrutalistHesitantWriter":
                props.update({
                    "text": "The document asks for 108 features.\n85 of them are built.\n"
                            "21 were never built at all.\nEvery section of it is read back here.\n"
                            "One sentence in it was overruled.",
                    "triggerWords": "Every section of it is read back here.",
                    "replacementWords": "Every section, against what shipped.",
                    "charMs": 16, "face": "serif", "fontSize": 62,
                    "lineSpacing": 1.35, "align": "left", "yOffset": -70,
                    "contextTitle": "The document, and the game",
                    "contextItems": [
                        {"label": "Written", "detail": "2026-10-17. The design, and every [decided] tag in it."},
                        {"label": "Built", "detail": "2026-11-28 to 2026-12-19. The code, the tests, this film."},
                    ],
                    "brandLabel": "@NikBearBrown",
                })
            elif pat == "ClaudeVerdictArtifact":
                cap = bid == "B25"
                props.update({
                    "artifactTitle": "Verdict",
                    "artifactHeading": ("The five Supervisory Capacities, "
                                        "each with its commit") if cap else
                                       "The Lost - the document, against the game",
                    "brandLabel": "@NikBearBrown",
                    "artifactLines": CAPACITY_LINES if cap else VERDICT_LINES,
                })
            elif pat == "ClaudeTitleOutro":
                props.update({"title": TITLE, "slug": SLUG, "durationSeconds": 5.0})
            if "board" in spec:
                bd = spec["board"]
                ex = spec.get("excerpt")
                props.update({
                    "title": bd["title"], "section": bd["section"],
                    "source": bd["source"], "status": bd["status"],
                    "visualLabel": bd["visualLabel"], "layout": "cards",
                    "cards": [{"label": l, "text": t} for l, t in bd["cards"]],
                    "cues": cues_for(text, bd["cue_on"], est),
                })
                if ex:
                    exact = "\n".join(lines[ex[0] - 1:ex[1]])
                    props["excerpt"] = exact
                    excerpts.append({"beat_id": bid, "start_line": ex[0],
                                     "end_line": ex[1], "text": exact})
                else:
                    # A board with no GDD line range gets an EMPTY excerpt, not
                    # a missing one. Remotion merges the composition's own
                    # defaultProps into anything a prop file leaves out, and
                    # GodotDesignBoard's default is the literal template string
                    # "Supply an exact document excerpt." - which is what B15,
                    # B22 and B23 printed on screen in the 25-beat cut. These
                    # three beats are deliberately NOT about GDD.md (the jump
                    # rule the document never asked for, the Assignment 8 pitch
                    # ledger, and the technique/save/export state), and
                    # verify_gdd.py refuses any excerpt prop that is not a
                    # GDD.md line range in the ledger, so an empty string is
                    # the only honest value: no excerpt, and none claimed.
                    props["excerpt"] = ""
            shot = {"type": "GRAPHIC", "class": "SHOW", "source": "remotion",
                    "motion": "card-reveal-with-highlight" if "board" in spec else "type-on",
                    "remotion": {"pattern": pat, "props": props}}
            if was:
                r = (was.get("shot") or {}).get("remotion") or {}
                if r.get("pattern") == pat and r.get("props") == props and r.get("rendered"):
                    shot["remotion"]["rendered"] = r["rendered"]

        beat = {"beat_id": bid, "act": spec["act"], "role_note": spec["note"],
                "narration_text": text, "voice": "am_onyx", "engine": "kokoro",
                "estimated_duration_s": est, "shot": shot}
        if spec.get("status"):
            beat["design_status"] = spec["status"]
        # A beat with no words needs `audio_policy` to say so, or the
        # compositor goes looking for an mp3 Kokoro had no reason to write
        # and REFUSES the whole film.
        if not text.strip():
            beat["audio_policy"] = "silence"
        if measured:
            beat["actual_duration_s"] = measured
            beat["render_duration_s"] = math.ceil(measured * FPS - 1e-8) / FPS
            beat["audio_file"] = "mp3/beat-%s.mp3" % bid
        beats.append(beat)

    # The compositor and every runtime script read `metadata`, not a flat
    # header: `generate_audio_kokoro.py` fails with KeyError on its absence.
    # These are the walkthrough reel's own values with the four that name
    # THIS film changed, so the two reels cannot drift apart on brand,
    # ground, voice or channel.
    sheet = {
        "metadata": {
            "title": TITLE, "slug": SLUG,
            "topic": "WALKER - THE LOST, THE DESIGN",
            "kind": "gdd", "playlist": "Brutalist", "brand": "claude-liam",
            "audience": "Course reviewers, and a designer asking what a "
                        "design document is worth once the game exists",
            "register": "Teach", "engine": "kokoro",
            "voice": "am_onyx", "voice_kokoro": "am_onyx",
            "palette": "claude", "style_preset": "claude",
            "ground": "#FAF9F5", "aspect_ratio": "16:9", "fit": "contain",
            "captions": False,
            "channel_title": "@NikBearBrown", "channel": "@NikBearBrown",
            "folderLabel": "@NikBearBrown",
            "greeting": "Sawubona, Liam",
            "greeting_note": "hello lexicon: Sawubona (Zulu), one word. "
                             "Wagwan is Bear's alone.",
            "mode": "walker", "game": "godot",
            "coverage_claim": "ALL 11 top-level sections of GDD.md are "
                              "covered by a narrated beat; 9 passages are "
                              "quoted exactly, read from the file at build "
                              "time. It is not a reading of the whole "
                              "document.",
            "structure": "Ask -> BLUF -> the document section by section "
                         "against the build -> Verdict -> Your Turn -> "
                         "regular outro",
        },
        "beats": beats,
    }
    io.open(sheet_path, "w", encoding="utf-8", newline="\n").write(
        json.dumps(sheet, indent=2, ensure_ascii=False) + "\n")

    evidence = []
    for take in sorted(used_takes):
        pairs = (
            (take + ".mp4",
             "Godot Movie Maker at 3840x2160, driven by godot/tests/"
             "capture_walkthrough.gd. Hardlinked from the walkthrough reel; "
             "the same bytes, hashed here."),
            (take + "-inputs.jsonl",
             "Key-down and key-up events written by the same driver through "
             "the project's own input map. Every window in this film was "
             "authored against it."),
        )
        for name, how in pairs:
            p = REEL / "capture" / name
            if p.is_file():
                evidence.append({
                    "path": "capture/" + name, "sha256": sha(p), "method": how,
                    "supports": "The footage and the input record for %s, used "
                                "by this film's beats." % take})
    ledger = {
        "schema_version": 1,
        "note": "Structural evidence only. It cannot certify that an "
                "explanation is true, and it has no opinion on whether the "
                "design is good.",
        "document": {
            "path": "GDD.md", "sha256": sha(GDD),
            "captured_at": dt.datetime.now(dt.timezone.utc).isoformat(),
            "version_note": "Brought into the repository for A10 with one "
                            "factual correction (the renderer row) and a "
                            "status pass; the design prose is the 2026-10-17 "
                            "document unchanged."},
        "game_source_revision": "a10 line, 2026-12-20",
        "sections": [{"heading": h, "beat_ids": ids, "coverage": why}
                     for h, ids, why in SECTIONS],
        "excerpts": excerpts,
        "evidence": evidence,
    }
    io.open(REEL / "gdd-evidence.json", "w", encoding="utf-8", newline="\n").write(
        json.dumps(ledger, indent=2, ensure_ascii=False) + "\n")

    film = sum(b.get("render_duration_s", b["estimated_duration_s"]) for b in beats)
    done = all("actual_duration_s" in b for b in beats if b["narration_text"].strip())
    print("wrote %s" % sheet_path)
    print("  %d beats, %s %.1f s (%d:%02d)"
          % (len(beats), "measured" if done else "estimated", film, film // 60, film % 60))
    print("  %d sections, %d excerpts, %d evidence files, %d footage beats"
          % (len(SECTIONS), len(excerpts), len(evidence),
             sum(1 for b in beats if (b["shot"] or {}).get("capture"))))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
