# PROMPTS.md — what was asked, in order, and in whose words

Assignment 10 allows Claude throughout and asks what it contributed.
`SOURCES.md` §4 and §5 are the line-by-line split; this is the sequence.

**The author's words are quoted exactly, in the language they were written
in.** Everything else is a paraphrase of a Claude-side instruction.

---

## 1. The scope, decided before the first film

The author pasted the full Canvas text of *Assignment 10 — Final Project* and
wrote:

> 按照要求可以补齐作业要求的东西了
> *(now go and fill in what the assignment requires)*

Two films are on that list. Claude costed a complete walkthrough — eighty-five
built features — at well over half an hour and said so. The author chose the
scope:

> 继续，就按你说的20个特性12分钟
> *(go ahead, do it the way you said — twenty features, twelve minutes)*

**That decision is the walkthrough reel's and it is recorded there.** It
matters here only because it is why this film exists as a separate piece: the
walkthrough shows what was built, and the document needed its own reading.

## 2. The ask for this film

After watching the walkthrough master end to end:

> 看完了没问题，做第二部 GDD 片子，顺便告诉我要做多久
> *(watched it, no problems — make the second film, the GDD one, and tell me
> how long it will take while you're at it)*

Claude estimated about three hours, plus or minus one, and said where the
time goes: scripting about ninety minutes, narration two, clips and framing
eight, the Remotion boards twenty, and roughly three compiles at nine minutes
each. **The large saving was stated up front** — the fourteen 4K takes are
reused, not re-rendered, which is an hour of Movie Maker time not spent.

Then:

> 你继续录，我一会儿要用电脑的时候会让你暂停，告诉我除了这两个还要做什么
> *(keep going; I'll tell you to pause when I need the computer. And tell me
> what else is left besides these two)*

So every long step in this reel runs in the background and is interruptible,
and the remaining-work list was answered in chat rather than in the film.

## 3. The one instruction that changed the film's content

> 我都完整试玩过了，没有问题；6里提到的那两点没问题不用动
> *(I've played the whole thing through, no problems. And those two points
> you raised in item 6 are fine, leave them alone)*

**This arrived while B24 was being written and it made the drafted line
false.** The draft read *"Nobody has played it from launch to ending in one
sitting."* That sentence had been true for the whole project and it stopped
being true in the middle of writing the beat.

What was changed, and what deliberately was not:

| | |
|---|---|
| B24's narration | now reads *"The author has played the finished game from launch to ending and says it holds up — that is his verdict and this film does not write it for him."* |
| The verdict card | gained `PLAYED  launch to ending, by the author, 2026-12-20` |
| What was **not** added | any elaboration. The author said it holds up; Claude did not write what *holds up* means, because a verdict Claude elaborates is a verdict Claude wrote. `CLAUDE.md` is explicit that `TUNING.md` verdicts are the human's own words |
| What was kept | the three things still unmeasured — no floor has been timed against §3's fifteen to twenty-five minutes, no screen reader has been tried, there is no gamepad. A play-through is not a measurement |

The second clause closed `CHANGE-BRIEF.md` §9.0.27's two open items — the
redrawn player's two measured torso constants — with no code change.

## 4. The question that caught the schedule honestly

> 片子在录了吗
> *(is the film being recorded yet?)*

It was not. The answer given was that the reel was still in the authoring
stage — twenty-five beats of narration, an eleven-section ledger and nine
line ranges — and that the previous command had been rejected by the Windows
shell for being too long to pass as a heredoc. **Reporting "not yet" is the
only useful answer to that question**, and it is in `PROMPTS.md` because the
assignment asks what Claude actually did, which includes the hour it had not
yet done anything visible in.

## 5. What Claude decided on its own

- the twenty-five-beat structure, and which eleven sections share which
  beats;
- the nine passages quoted, and their line ranges;
- the ten footage windows, chosen by watching the takes;
- **B15** — a board for a rule the document never asked for. Nobody asked for
  a beat about the uncrossable floors; it is there because a film about a
  design document that only covers the document would miss the most
  instructive failure in the project;
- the decision to write **both** JSON files from one script, so the three
  copies of each quotation cannot drift;
- the decision to print the card's *what to watch* list **without
  timestamps**, once the windows were widened — the `at` values are fractions
  authored against the old windows, and printing them as seconds would be a
  measurement this reel has not taken.

## 5a. Three beats added after the assignment brief was re-read

**2026-12-20, after a complete 25-beat master had already been built and
compiled.** The author asked for everything except the submission itself to
be finished, and the standing rule in this project is to re-read the
assignment and check the deliverable against it line by line before calling
it done. That re-reading is what produced these three beats, and the master
was rebuilt for them.

The assignment asks Film 2 for **four** things, and the first cut had one:

| Asked for | First cut |
|---|---|
| Walk the GDD with game evidence, status labels kept apart | **done** - 11 of 11 sections |
| Walk the pitch ledger | **missing** - now **B22** |
| Explain the technique, the save rules and the export state, with evidence | **missing** - now **B23** |
| The Verdict names the five Supervisory Capacities, each with a cited moment | **missing** - now **B25** |

**The three bookends moved from B22-B24 to B24, B26 and B27**, which is why
every document in this reel carries renumbered references; their narration is
unchanged, and their audio was regenerated only because the files are keyed
by beat id.

**Nothing in B25 is new writing.** `FRICTIONAL.md` already carried all five
capacities with a commit against each, in the author's own words and in more
detail than a beat can hold. The beat quotes that section and adds nothing to
it, which is the same rule this reel applies to every other verdict the
author gave.

## 6. What Claude got wrong, and when it was caught

| | |
|---|---|
| **87 built** | the first draft said **85**, which is correct. A mid-build "correction" raised it to 87 by counting the CORRECTED row (the renderer — a fix to the document) and the OVERRULED row (the scope cut the author rejected) as delivered features. Caught by reading the walkthrough reel's own `FACTCHECK.md`, which had already derived 85 and said how. The tally is now `--count`, which prints **two** independent derivations and exits nonzero if they disagree |
| **three of Film 2's four requirements** | the first cut walked the design document thoroughly and did not walk the **pitch ledger**, did not state the **save rules** or the **export state** with their evidence, and its Verdict did not name the **five Supervisory Capacities** - which the assignment asks of Film 2's Verdict by name and scores separately. A complete 25-beat master had already been compiled. Caught on 2026-12-20 by re-reading the assignment against the finished film rather than against the plan it was built from. §5a is what came of it |
| **169 s of frozen frame** | the first cut of the windows gave the ten footage beats more held final frame than moving picture. Caught by reading `build_media_clips.py`'s own summary line. The windows were widened against each take's length; action went 118.5 s → 166.9 s and hold 169.4 s → 121.0 s |
| **a missing `metadata` block** | the beat sheet was written with a flat header and Kokoro refused it with a `KeyError`. Caught on the first narration run |
| **"nobody has played it"** | §3 above |
