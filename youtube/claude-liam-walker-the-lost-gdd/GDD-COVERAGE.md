# GDD-COVERAGE.md — every section of the document, and the beat that carries it

The document is **`GDD.md`**, 681 lines, brought into this repository for
Assignment 10 with one factual correction (the renderer row) and a status
pass. It has **eleven `## ` sections** and **all eleven are covered**. There
are no exclusions in `gdd-evidence.json`.

`./art godot-gdd --check` compares this mapping with the document's actual
headings as a **set**, and compares each quoted passage against the file
byte for byte. A heading reworded in `GDD.md` and not here fails the check —
it does not quietly drop out of the film. A quotation retyped by hand fails
it too, which is why **no quotation in this reel is typed anywhere**:
`scripts/build_gdd_beat_sheet.py` holds a line range and reads the text out
of the document at build time, into the beat and into the ledger at once.

---

| § | Section | Beats | Status | What the beat actually does |
|---|---|---|---|---|
| 0 | Status, 2026-12-19 | **B02**, **B21** | `comparison` | B02 quotes §0.1's two tag systems and counts the status table off the document — 108 rows, 21 never built. B21 quotes §0.3, the one sentence the author formally overruled, and names what four floors cost |
| 1 | Name | **B03** | `implemented` | The title names the bosses and not the player. Over **real captured play**: the purification, where the monster becomes the person and the music stops on the frame the hit lands |
| 2 | Concept | **B03**, **B04** | `implemented` | Cure rather than kill, then the two progress bars — and the invisible one is the hall itself, filmed with nothing in it printing a count |
| 3 | Game Flow | **B05**, **B06** | `comparison` | B05 quotes the flow chart's own line and marks the three rows built differently plus the one — fifteen to twenty-five minutes a floor — **nobody has ever measured**. B06 walks the arch that has no lock |
| 4 | Game Elements / Assets | **B07** | `comparison` | The build list row by row against the repository. The chest shipped; the MP flask, the MP bar and equipped magic did not; the four tilesets are not tilesets |
| 5 | Main Characters | **B08** | `proposed` | The strongest sentence in the document — four signature techniques, one per predecessor — quoted, and marked as never built. Also names the four predecessors as Claude's invention |
| 6 | Story | **B09** | `implemented` | The clean white temple, over play. The friendliest-looking room in the game is the one whose minions shoot back |
| 7 | Gameplay | **B10**–**B17** | mixed | Eight beats. The input table (two `[decided]` rows missing), the roll measured, the chest, the two services, the four defining hazards, **the rule the document never asked for**, losing, and five derived player skills of which three cannot be practised |
| 8 | Graphics and Styling | **B18** | `implemented` | Light direction as the one rule that does real work, and the decision that no floor number appears on screen, held by a test that counts canvas layers and expects zero |
| 9 | Music and Sound Effects | **B19** | `comparison` | Four of six ideas unbuilt; the one that shipped is the one that carries the theme, and you hear it — the silence after the hit |
| 10 | Technical Description | **B20** | `comparison` | The row that was wrong for two months and was corrected in place, beside the scene block that was not: three autoloads this project does not have |

**Zero exclusions.** Every section is narrated.

## Beats that are not sections

| Beat | Act | Why it is in the film |
|---|---|---|
| B00 | ASK | Walker's reconstructed Claude composer, labelled as a reconstruction for the whole time it is on screen. Establishes in the first fifteen seconds that this is the document against the build |
| B01 | BLUF | The shape of the answer before the evidence: 108 rows, 85 built, 21 never built, one sentence overruled, one row wrong for two months |
| B15 | BODY | **The only board with no excerpt.** It is the rule the document never asked for — a floor must be crossable — found by the author in thirty seconds of play while 82 checks said nothing. A film about a design document that only covered the document would miss it |
| B22 | BODY | **The pitch ledger**, which is not a GDD section at all. The assignment asks Film 2 for it by name: Assignment 8's sixteen *will exist* items, and what happened to each. Fifteen delivered, one changed, none dropped — against a prediction of ten dropped whose reasons mostly did not survive being read |
| B23 | BODY | **The technique, the save rules and the export state**, the other three things the assignment asks Film 2 for beyond the document. Each was specified in `CHANGE-BRIEF.md` before the thing it governs existed, and the export claim's evidence is a kept failure |
| B24 | VERDICT | Recapitulation only. **No claim appears here that has not already been made and labelled.** It records the author's own play-through verdict as his, and names what is still unmeasured |
| B25 | VERDICT | **The five Supervisory Capacities**, each with one moment and the commit it happened in, as the assignment requires of Film 2's Verdict. Every one is read off `FRICTIONAL.md`'s own section — the author's writing — rather than composed for the film |
| B26 | YOUR TURN | A bounded prompt against §7.6: revise one of the two surviving player-skill hypotheses and name the measurement that would settle it |
| B27 | OUTRO | The locked `ClaudeTitleOutro`. No narration, `audio_policy: silence` |

## The nine exact quotations

Each is a line range into `GDD.md`, read at build time. The ledger stores the
range, the text, and the beat that displays it; the checker re-reads the file
and fails on any difference.

| Beat | Lines | What is quoted |
|---|---|---|
| B02 | 20–23 | the two tag systems, §0.1 |
| B21 | 66–68 | the overruled proposal, §0.3 |
| B05 | 340–341 | the flow chart's gate and its fifteen-to-twenty-five minutes |
| B07 | 362–368 | the build list, §4 |
| B08 | 391–394 | four signature techniques, §5 |
| B10 | 451–452 | the input table's combo and magic rows, §7.2 |
| B14 | 512–515 | the challenge curve — one floor, one thing it punishes, §7.4 |
| B17 | 538–539 | five derived player skills, §7.6 |
| B20 | 645–653 | the scene and autoload block, §10 |

## What the coverage check cannot tell you

It is a set comparison and a hash. It does **not** know whether a beat
explains its section well, whether a `comparison` verdict is fair, or whether
the film's reading of a sentence is the reading its author meant. Those are
`FACTCHECK.md`'s business, one row per sentence, and in the end the author's.

It also cannot see the one thing this film is most exposed on: **the status
counts.** The document's own table reads TESTED 56, PROPOSED 21, CHANGED 17,
IMPLEMENTED 8, HUMAN 5, CORRECTED 1, OVERRULED 1 — **109 label hits across
108 rows**, because one row (§7.6's roll timing) is TESTED as a mechanic and
HUMAN as a skill.

**BUILT is 85**, and it is worth writing down why, because this table has now
been miscounted twice in two different directions:

| | |
|---|---|
| 108 − 21 PROPOSED − 1 CORRECTED − 1 OVERRULED | **85** |
| TESTED + IMPLEMENTED + CHANGED + HUMAN, less the one row counted twice | **85** |

**CORRECTED is not a delivered feature.** It is the renderer row: the
document said GL Compatibility and the project has said Forward+ since its
first commit. That is a fix to the document. **OVERRULED is not one either** —
it is the scope cut the author rejected, so the thing in that row is
precisely what did not happen.

The walkthrough reel's first cut said *eighty of a hundred and twenty-two*:
a row count nobody had recounted, and a built count that dropped the HUMAN
rows the document's own legend calls built. Then a mid-build "correction" to
**this** film said *eighty-seven*, by counting CORRECTED and OVERRULED as
built. It was caught by reading the other reel's `FACTCHECK.md`, which had
already derived 85 and said how.

**The tally is now a command rather than a memory:**

```bash
python -X utf8 scripts/build_gdd_beat_sheet.py --count
```

It reads §0.5 out of `GDD.md`, prints every label and the row that carries
two of them, prints **both** derivations of BUILT, and **exits nonzero if
they disagree** — so no film has to trust either one alone.
