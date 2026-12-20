# RIFF.md — Liam's commentary, and what it is allowed to claim

Liam, in for Bear. Kokoro `am_onyx`, local. Greeting **Sawubona** (Zulu, one
word); *Wagwan* is Bear's alone.

## The three registers, kept apart

A source-code fact and an untested judgment have to be tellable apart by ear.
In this film they are separated by what is on screen while they are said:

| Register | When | On screen |
|---|---|---|
| **Measured** | a number a run produced | the run that produced it, playing |
| **Source fact** | how the code is written | the behaviour the code produces, playing |
| **Judgment** | what it is like to build this way | nothing new — Liam says it over the thing he is judging |

Every gameplay beat is the third kind sitting on top of the first two, and
the rule for the third is that it must name a **cost**. A riff that only
restates the observation beside it has been cut; there are twenty-five of
them, one per implemented feature, and each one says what the decision gave
up.

## Where each riff comes from

They were written after watching the fourteen takes and reading the files,
and they live in `coverage.json` beside the observation they answer, so the
claim and the opinion about the claim cannot drift apart. A few examples of
the shape:

| The observation | The riff's cost |
|---|---|
| the chest ejects into the room | there is no inventory, so there is nowhere to put a flask you cannot drink |
| a weapon swap is free | neither weapon is an upgrade, which is the only reason it **can** be free |
| the roll's i-frames are `collision_layer = 0` | the same property means a rolling player cannot open a chest |
| the hall is the progress bar | nothing prints a count, so a player who wants a number does not get one |
| one behaviour tree for four bosses | four bosses that fight differently are four sets of numbers, not four trees — and a fifth verb would be a fifth branch in everybody's tree |

## What Liam does not say

- **No commercial game is named**, and no claim is made about how any
  shipped game implements any of this. Nothing was read for this film beyond
  this repository.
- **No frame-rate claim.** The captures are Movie Maker renders, which are
  offline; the film says so in `CAPTURE.md` and never calls them real-time.
- **No claim that the game was played from launch to ending in one sitting.**
  The author plays it; that specific session has not been recorded, and the
  Verdict beat says so rather than leaving the viewer to assume otherwise.
- **No "complete walkthrough".** The phrase appears nowhere. The film opens
  by saying it is a tour of twenty-five features and closes by naming what is
  built and not shown, and what is not built at all.

## The one place the register is deliberately blurred, and why it is labelled

B00's prompt card is a **reconstruction**. It is labelled on screen for its
whole duration and the narration says so in its first fifteen words, before
a viewer has had time to read it. No prompt from this project's history is
quoted as though it were a transcript.
