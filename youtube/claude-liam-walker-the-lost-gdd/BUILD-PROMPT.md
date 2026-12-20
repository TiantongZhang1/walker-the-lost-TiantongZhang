# BUILD-PROMPT.md — how this reel is rebuilt from the repository

Everything runs from the repository root, `walker-the-lost-TiantongZhang`.

```bash
export ART="../brutalist.art-main"
export REPO="$PWD"
export REEL="$PWD/youtube/claude-liam-walker-the-lost-gdd"
```

**There is no render step in this reel, and that is the point.** The GDD film
reuses the fourteen 4K takes the walkthrough reel already rendered — about
four minutes of engine capture that cost an hour of Movie Maker time — rather
than driving Godot again. Re-recording them would also have produced *different*
footage for the same claims, which is a worse thing to put beside a document
than the same footage twice.

---

## 0. The takes, hardlinked rather than copied

```bash
mkdir -p "$REEL"/{capture,media,mp3,_qc,exports/landscape}
cd "$REPO/youtube"
for f in claude-liam-walker-the-lost-walkthrough/capture/take-*; do
  ln "$f" "claude-liam-walker-the-lost-gdd/capture/$(basename "$f")" 2>/dev/null || true
done
```

Twenty-eight files — fourteen `.mp4` and fourteen `-inputs.jsonl`, 293 MB —
and **a hardlink costs no disk**. They are inside this reel because
`verify_gdd.py` requires every evidence path to be relative to the reel and
to hash to what the ledger says; a path pointing at the other reel would pass
nothing.

`git check-ignore` confirms `.gitignore`'s `youtube/*/media/*`,
`youtube/*/mp3/*.mp3` and `*.[mM][pP]4` already cover this reel's binaries, so
no 4K capture is pushed to GitHub.

## 1. The beat sheet and the ledger, from one script

```bash
cd "$REPO"
python -X utf8 scripts/build_gdd_beat_sheet.py
```

It writes **both** `beat_sheet.json` and `gdd-evidence.json`.

**One script on purpose.** `verify_gdd.py` compares three things byte for
byte: the excerpt in the ledger, the excerpt in the beat's
`shot.remotion.props.excerpt`, and the lines it names in `GDD.md`. Two
scripts, or a quotation typed anywhere, is three copies of one string kept in
step by hand — `CHANGE-BRIEF.md` §9.0.16's recurring fault. Here only the
**line range** is authored; the text is read out of the document at build
time and written to both places.

Two side doors:

```bash
python -X utf8 scripts/build_gdd_beat_sheet.py --windows   # each footage beat's take and window
python -X utf8 scripts/build_gdd_beat_sheet.py --count     # GDD.md §0.5's labels, tallied
```

`--count` exists because **two films have now miscounted that table.** It
derives BUILT as *rows minus PROPOSED* and never as a sum of the other
categories, which is exactly how this film's first draft said 85 instead of
87.

## 2. Check before the audio, not after

```bash
cd "$REPO" && PYTHONUTF8=1 "$ART"/art godot-gdd --check "$REEL" --gdd GDD.md
```

`PYTHONUTF8=1` is not optional: `verify_gdd.py` calls `read_text()` with no
encoding, and Python on this machine defaults to GBK.

The check asserts, and all of it is structural:

- `sha256(GDD.md)` matches the ledger;
- every `## ` heading in the document appears **exactly once** in the ledger,
  each with either beats or a non-empty exclusion — never both, never neither;
- every excerpt equals `'\n'.join(lines[start-1:end])` **and** equals the
  beat's own `excerpt` prop;
- every `BODY` beat carries a `design_status`;
- every evidence path is inside the reel, exists, and hashes to the ledger.

It cannot judge whether an explanation is true. `FACTCHECK.md` is where that
is answered, one row per sentence.

## 3. Narration

```bash
cd "$ART"
PYTHONUTF8=1 python runtime/scripts/generate_audio_kokoro.py "$REEL"
```

It writes measured durations back into the beat sheet, so **re-run the
builder afterwards** — it reads the measured value for any beat whose
narration text is unchanged and recomputes `render_duration_s` as
`ceil(measured × fps) / fps`.

`--only B01` re-records a single beat. It takes **one** id per invocation:
passing `--only B01 --only B02` records only the last. That cost a confused
minute and is written here so it costs nobody else one.

## 4. The clips, then the cards

```bash
cd "$REPO"
python -X utf8 scripts/build_gdd_beat_sheet.py                       # pick up the measured durations
PYTHONUTF8=1 python -X utf8 scripts/build_media_clips.py "$REEL" --fps 30
python -X utf8 scripts/frame_gameplay_footage.py --reel "$REEL"
```

**`build_media_clips.py` is the step a gameplay beat cannot ship without.**
Without `media/<beat>.mp4` the compositor fills the slot with a slate and
`./art final` refuses the whole film at the very end, after everything else
has been built. Its `--fps` must be the one `./art final` is given, because
it reproduces the compositor's own `ceil(narration × fps) / fps`.

It also **refuses a window longer than its beat's narration**, printing how
many seconds of recorded footage would be dropped. The right answer is to
write another sentence, not to shorten the window: the footage is the
evidence.

**`frame_gameplay_footage.py` is what makes this film pass Gate V**, and the
reason is measured rather than aesthetic. Gate V counts a pixel as content
when it differs from the background by more than 28 in some channel; this
game's darkest floor is `#16242B` against a `#17141B` sky — a largest channel
difference of **16** — so a full-frame capture of this game measures
underfilled and low-contrast however it is framed. The walkthrough reel's
first compile proved it: 54 BLOCKERs and 50 MAJORs on footage that is exactly
what the engine drew. Nothing is cropped, brightened, retimed or re-ordered;
the clip is inset on the brand ground at its own pixel values with the beat's
own input log printed beside it.

It is safe to re-run: each beat keeps `media/<beat>-unframed.mp4` and the
framed output replaces `media/<beat>.mp4`, so a card never ends up inside a
card.

## 5. The bookends and the film

```bash
cd "$ART"
python3 runtime/scripts/remotion_scenes.py --help    # read it; the flags move
./art final "$REEL" --height 2160 --fps 30 --out "$REEL/exports/landscape"
cd "$REPO" && PYTHONUTF8=1 "$ART"/art godot-gdd --check "$REEL" --gdd GDD.md
python scripts/build_walkthrough_shotlist.py "$REEL"
```

The shot-list builder takes a reel path and tolerates a reel with no
`coverage.json`, which this one has — its ledger is sections and excerpts, not
features. Every row in `SHOTLIST.md` is read back out of the beat sheet the
renderer actually used, so the two cannot disagree.

## 6. Gate V, and the file it will overwrite

```bash
cd "$ART" && python runtime/qc/final_frame_check.py "$REEL"
```

It samples the finished master and writes `_qc/REPORT.md` and
`_qc/contact_sheet.png`. **It overwrites anything already at that path.** The
walkthrough reel lost a hand-written report to exactly this and recovered it
only because it had been committed; a human-written report belongs at
`_qc/HUMAN-REPORT.md`, which is the teach reel's own name for such a file.

Look at the contact sheet. A BLOCKER count of zero means no sampled frame
bled past the safe area and every one of them was filled and contrasty
enough. It does not mean a card reads well, that a board's cards appear in
the right order, or that the right footage is under the right sentence.

## 7. What this reel does not have, and why

| | |
|---|---|
| `coverage.json` | the walkthrough reel's feature ledger. This film's ledger is sections and excerpts; `gdd-evidence.json` is it |
| `SOURCE-SNAPSHOT.json` | the walkthrough reel hashes `godot/` to date its footage. This reel's footage **is** that reel's, hashed in `gdd-evidence.json` and dated by it |
| its own takes | fourteen hardlinks. Re-rendering would have produced different footage for the same claims |
| word-level audio timing | `mp3/timings.json` holds one duration per beat. Card reveals are a **proportional estimate** from the phrase's word index, and `FACTCHECK.md` says so rather than implying a measurement |
