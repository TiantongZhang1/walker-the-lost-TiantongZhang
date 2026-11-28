# PROMPTS.md — what was prompted for this film

**Nothing.** No image, model, texture, sound or piece of music was generated
for Assignment 9 or for this reel.

| Asset on screen | Where it came from |
|---|---|
| The guard sprite | `tools/make_guard_sprite.py` — rectangles in the room's own palette, drawn by code in this repository |
| The room, the traps, the player | Assignments 1, 5, 6 and 7, unchanged; `ATTRIBUTION.md` is the full record |
| The four evidence cards | `scripts/compose_teach_evidence.py`, from committed capture frames and recorded run outputs |
| The narration | Kokoro `am_onyx`, local, from `beat_sheet.json`'s `narration_text` |
| The outro jingle | the existing slug-seeded stock jingle, per `OUTRO-LOCK.md` |

**The two `ClaudeComposerAsk` cards carry prompt TEXT, and neither is a
transcript.**

B00's is a reconstruction. It is labelled `RECONSTRUCTION - this prompt was
never sent` on screen for the whole beat, and the narration says so in its
first fifteen words, before the viewer has had time to read it. It is
written to describe the game that actually exists rather than the one a GDD
promises.

B19's is not a reconstruction of anything — it is an instruction to the
viewer, and it is the one concrete experiment the Your Turn beat asks for:

> Open `teach/starter`, finish `BTSequence` and `BTSelector` so the
> composites stop, then open `guard.gd` and move the `fight` Sequence ABOVE
> `survive` in `_build_tree`. Run:
> `GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_e3_priority.gd 60`
> — and read what it says about an agent whose every node is correct.

**No named living artist, no copyrighted character, no brand and no existing
music appears in any prompt or on any card**, which has been this
repository's rule since Assignment 2 and is unchanged here.
