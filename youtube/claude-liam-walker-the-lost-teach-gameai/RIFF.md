# RIFF.md — Liam's commentary, and what it is allowed to claim

Liam, in for Bear. Kokoro `am_onyx`, local. Greeting **Sawubona** (Zulu, one
word); *Wagwan* is Bear's alone.

## The three registers, kept apart

The `riff` skill's rule is that a source-code fact and an untested judgment
must be identifiable as such. In this film they are separated by what is on
screen behind them:

| Register | When | On screen |
|---|---|---|
| **Measured** | a number from a run | the recorded output, on a card or in a code panel's note column |
| **Source fact** | how the code is written | the file itself, at the line range named in the panel's header |
| **Judgment** | what it is like to work this way | nothing new — Liam says it over the thing he is judging |

## Where each riff comes from

Every `riff` string in `coverage.json` is a trade-off, not a restatement of
the observation beside it. Thirteen of them, one per implemented feature.
They were written after watching the takes and reading the files; the
builder refuses to emit an empty one.

A representative pair, from the feature the whole film is about:

> **observation** — Tick 16: deciding leaf MoveToPlayer, PlayerInSight
> SUCCESS. Tick 17, 0.100 s later: deciding leaf KeepClear, ArmedTrapAhead
> SUCCESS, and PlayerInSight is absent from the status dictionary entirely.
>
> **riff** — Nothing in `guard.gd` says a trap beats a player. The word
> priority is not in the file. `survive` is written above `fight` in the
> root Selector's child list, and that list order is the entire mechanism —
> which is why the claim has to be made across a PAIR of ticks: on the tick
> it mattered, the tree had already stopped asking.

## What Liam is not allowed to say in this film

- **That any commercial game's AI works this way.** `SOURCES.md` records
  that no primary source on any shipped game's behaviour tree was read, so
  no title is named anywhere in the narration. Where the film says behaviour
  trees are a common structure for NPC decision-making, it says it as a
  general statement and attaches it to nothing.
- **That the tutorial teaches.** No learner has worked through it. The
  Verdict beat says so in those words — *"Untested: whether any of this
  teaches anyone anything"* — and `teach/REPORT.md` labels every
  effectiveness claim as predicted, in six places.
- **That the frame rate in the footage is real.** Movie Maker renders
  offline. The cost figure comes from a separate measurement and card B14
  states what that figure is not.
- **That the game is bug-free.** The Verdict names two defects found on the
  day of filming, says which one was fixed and which was left, and says why.

## Gameplay audio

**Muted.** Liam's narration is the only audio under the body, and the final
card carries only the existing stock jingle — no narration, no gameplay
audio, no invented sound. The takes' own `frame.wav` files are captured and
kept beside the frames; they are simply not mixed in. `OUTRO-LOCK.md`
governs the last five seconds and nothing in this film overrides it.
