# PROMPTS.md — what was prompted for this film

**Nothing new.** No image, model, texture, sound or piece of music was
generated for this reel. Everything on screen is either the game running or
a bookend card the compositor draws from text in `beat_sheet.json`.

| Asset on screen | Where it came from |
|---|---|
| The game, all fourteen takes | `godot/`, rendered by `scripts/render_takes.py` through `godot/tests/capture_walkthrough.gd` |
| Every sprite in it | `tools/make_*_sprites.py` — rectangles in the room's own palettes, drawn by code in this repository |
| The turning relic behind the title | `godot/assets/models/torch.glb`, Assignment 3, in a `SubViewport` — the one place in the shipped build a 3D asset is loaded |
| The music under the game | `godot/assets/audio/music-loop.ogg`, Assignment 5. **Suno retains ownership**; personal and non-commercial use only, which is what `ATTRIBUTION.md` records |
| The narration | Kokoro `am_onyx`, local, from `beat_sheet.json`'s `narration_text` |
| The outro jingle | the existing slug-seeded stock jingle, per `OUTRO-LOCK.md` |

**No named living artist's style, copyrighted character, brand or existing
piece of music was used in any prompt**, for this film or for anything it
shows. `ATTRIBUTION.md` in the repository root is the full record for the
game's own assets and it was not changed by this film.

## The one card that carries prompt text

B00 is a `ClaudeComposerAsk` card and the prompt on it is a
**reconstruction**. It was never sent. It is labelled
`RECONSTRUCTION — this prompt was never sent` on screen for the whole beat,
and the narration says so in its first fifteen words. It is written to
describe the game that exists rather than the one the design document
promises, which is the difference between a reconstruction and a wish.
