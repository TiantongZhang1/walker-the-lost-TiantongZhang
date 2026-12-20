# RIFF.md — the commentary, and the evidence under each line

Riff is commentary led by evidence, not opinion laid over pictures. Each line
below is something the narration says *about* what is on screen rather than
describing it, with the thing that entitles it to be said.

---

## The through-line

**A design document is a set of promises, and the only honest way to read one
is next to the thing it promised.** So the film never reads a section and
moves on. Every section arrives with a verdict already attached — built,
changed, or never built — and the verdict is the point of the beat.

That is why ten of the twenty-eight beats are real captured play rather than
diagrams, why nine passages are quoted **exactly** rather than paraphrased,
and why the film spends a whole beat (B08) on a sentence that did not happen
and another (B15) on a rule the document never thought to ask for.

The shape it is arguing against is the one every design document drifts
into: a document that is right because nobody checked it against anything.

## The riffs, in order

**B01 — "one row in it was simply wrong for two months."**
The BLUF leads with the document's failure rather than its success, because a
film that opens by praising a document it also wrote half of has already lost
the reader. Evidence: `GDD.md` §0.4, and `godot/project.godot:15`, which has
said `Forward+` since the first commit.

**B02 — "those numbers are counted off the table, not remembered."**
The strongest claim in the film is a count, and counts are what this project
keeps getting wrong. An earlier cut of the walkthrough reel said *eighty of a
hundred and twenty-two*; the first draft of **this** film said *eighty-five
built*, having summed four categories and dropped the corrected row and the
overruled one. The narration now names its own draft's error, and
`build_gdd_beat_sheet.py --count` is the tally. Saying the number without
saying where it came from would have been the third version of the same
mistake.

**B03 — "that is the one idea in this document that is not generic, and it
is the one the game had to get right."**
A verdict about a *design*, not about code, and the footage is what entitles
it: at zero health the monster becomes the person, he turns, the music stops.
Evidence: `guard.gd::_purify()`; `test_boss_room.gd` C; and §9 of the
document, which asks for the music to stop by name.

**B04 — "nothing in it prints a count."**
The riff is that an *absence* is the feature. Shown rather than asserted: the
camera sits in a hall that is the progress bar, and the number it refuses to
print is the one a HUD would have printed. Evidence: `test_dialogue.gd` A —
266 lines across sixteen roster states, failing on a digit — and
`test_shrine.gd` E, which counts canvas layers and expects zero.

**B05 — "nobody has ever measured it."**
The only beat in the film whose verdict is *unknown*. The document's flow
chart is four boxes and three of its rows were built differently; the fourth
is a number — fifteen to twenty-five minutes a floor — that no test asserts
and no human has timed. Naming one unmeasured line is what makes the other
three verdicts worth anything.

**B06 — "the arch has no lock."**
A change, shown at the exact moment it would be noticed. The document says a
locked boss door; the game has an arch you walk through. Nothing is spent and
nothing refuses you. Evidence: `floor_spec.gd`'s `boss_room_from`, and
`test_boss_room.gd` A, which asserts the structure fills from the top floor
down.

**B07 — "there is no tile map in this game at all."**
The build list is read row by row *against the repository*, and the row that
matters is not the missing MP but the four tilesets: they were delivered as
four palettes and four light directions drawn in code. A document can be
wrong about its own implementation and still have got the *game* right.

**B08 — "this is the strongest sentence in the document and it did not
happen."**
The film's hardest judgement, and it is labelled as a judgement. Four
signature techniques — one per rescued predecessor — is the mechanical
version of the story's point, it is marked `[decided]`, and none of it exists.
Evidence: `WeaponRack`'s three `.tres` files, which are one weapon line.

**B09 — "it looks safe, and is not."**
Four words from §7.4, quoted and then *paid off* on screen: the friendliest
room in the game is the only floor whose lit lip is unbroken by its own
traps, and its minions are the first in the game that shoot back.

**B10 — "a combo would not have been an addition, it would have been a
different game."**
Why two `[decided]` rows went unbuilt, in terms of what they would have cost
rather than of time. The swing is 18 frames, `LOOP_NONE`, uncancellable, and
**every reach number in this project is measured against that clip**.

**B11 — "every attacker in the game misses without knowing the roll
exists."**
The riff is architectural and the footage proves the behaviour: the i-frames
are not a flag anything checks, they are `collision_layer`. Evidence:
`player.gd`'s `invulnerable`; `test_roll.gd` B, which enumerates every other
state and asks each whether it is invulnerable.

**B12 — "this is the earning half of a loop whose other half was never
built."**
Gold is counted and buys nothing. The riff is that §7.5 calls carrying four
thousand gold down an uncleared floor *the real gamble* — so the document's
own stated tension has no stake in it.

**B13 — "what the roster has EARNED is derived and no field holds it."**
A design observation the footage cannot show, placed over footage that shows
its consequence: the mark over the merchant's head. Evidence:
`WeaponRack.tier_for()`; `test_upgrade.gd` A, C, G, H.

**B14 — "named as absent in eight dated revisions."**
Floor two's sinking ground is the clearest unbuilt thing in the project, and
the riff is about *how it is unbuilt* — on the record, eight times, rather
than quietly. A project that names its own gaps repeatedly is making a
different claim from one that does not.

**B15 — "the author found it in thirty seconds by playing."**
The only board with no excerpt, because the document never asked for this.
Eighty-two passing checks had nothing to say about three ledges that were
walls, since every one of them asked what a room **is** and none asked
whether a player can cross it. The riff is the film's argument against
itself: a design document and a test suite can both be complete and both miss
the same thing.

**B16 — "what is missing is the stake."**
Losing is built exactly as written — gold gone, weapons kept, nobody rescued
twice, no game-over screen — and the riff is that the economic pressure the
section describes has nothing to buy.

**B17 — "three of the five cannot be practised."**
The film's sharpest reading, and it is only fair because §7.6 marks all five
as proposals offered for correction. Knowing when to stop a combo needs a
combo; budgeting MP needs MP; spending before descending needs a shop.

**B18 — "the light tells you."**
The one art rule that does real work, and the one claim in the film a test
**cannot** close: whether a player can tell four floors apart is the author's.
The beat says so.

**B19 — "what you are hearing now is that silence."**
The only beat whose evidence is the *audio*. Four of six ideas in §9 were
never built; the one that shipped is the one that carries the theme, and the
film lets it play rather than describing it.

**B20 — "there is no autoload section in this project at all."**
Not an oversight but a decision with a reason: the save path has to be
injectable and an autoload is a global nothing can inject into. The riff is
that the document's §10 ages fastest, and that this one shows it twice — one
row corrected in place with a visible note, one block not corrected at all.

**B21 — "a proposal is Claude's and the author may overrule it."**
The convention the whole project runs on, stated once, with the one sentence
it was actually used on. The costs are listed beside it rather than implied.

**B24 — "that is his verdict and this film does not write it for him."**
The verdict beat records the author's play-through in one line and stops.
Everything after it is what is **still** unmeasured: no floor has been timed,
no screen reader has been tried, there is no gamepad.

**B26 — "that is the kind of claim a document can make and a suite cannot
close."**
The Your Turn is bounded on purpose. It does not ask for a better game; it
asks for one hypothesis in §7.6 to be revised and for the measurement that
would settle it — which is the thing the whole film has been demonstrating
the absence of.

## The three beats the riff did not want, and took anyway

**B22, B23 and B25 were added after the film was finished**, because the
assignment asks Film 2 for four things and the riff had been built around
one of them: walking the document. The other three — the pitch ledger, the
save rules and the export state, and the five Supervisory Capacities — are
the assignment's questions rather than the document's, and the riff had no
appetite for them.

**That is a judgement worth stating rather than hiding, because it cost
something real.** The film went from twelve minutes to fourteen. Twenty-one
beats of reading a design document against a repository is a shape; three
beats of answering a marking scheme is a different shape, and they are now
in the same film. The seam is at B22, and a viewer who is not marking this
will feel it.

**They are placed where they do the least damage.** B22 and B23 sit after
§10, so the document is walked end to end before the film turns to the
assignment's own questions, and B25 sits inside the Verdict where the
capacities belong — after the coverage numbers, as the last thing said
before Your Turn. Nothing in the first twenty-two beats moved.

**What the riff would have preferred**, and did not get, is for the pitch
ledger to have been a GDD section, so that walking the document and walking
the ledger were one act instead of two. They are not the same document and
pretending otherwise would have been the dishonest fix.

## What the riff deliberately does not do

It does not rank the design, call the game good or bad, or compare it to a
commercial title. **The one global verdict in the film is the author's and is
quoted as his.** Every other judgement is about the relationship between two
documents and a repository, which is the only thing a film built out of
hashes and line ranges is entitled to judge.
