# BUILD-PROMPT.md — how this reel is rebuilt from the repository

Everything runs from the repository root, `walker-the-lost-TiantongZhang`.

```bash
export GODOT="../Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64.exe"
export ART="../brutalist.art-main"
export REPO="$PWD"
export REEL="$PWD/youtube/claude-liam-walker-the-lost-walkthrough"
export FRAMES="D:/Graduate/2026Fall/7270/lost-walkthrough-frames"
```

`$GODOT` is not on PATH on the machine this was built on; `scripts/run-test.sh:69`
resolves it relative to the repository and `GODOT=` overrides it. `$FRAMES` is
**outside the repository on purpose**: a 4K frame sequence for fourteen takes is
about 10 GB, and adding files under `godot/` also breaks every earlier film's
evidence check, which hashes a source snapshot of that directory.

---

## 0. Start from a clean engine cache

```bash
rm -rf godot/.godot
"$GODOT" --headless --path godot --import
git status --short          # must be empty: every .uid is committed
```

## 1. Prove the driver before spending an hour on 4K

Each take asserts its own outcome and exits nonzero if the take did not
happen. Run them small and headless first — the whole sweep is about four
minutes:

```bash
for t in a b c d e f g h i j k l m n; do
  WALKER_TAKE=$t "$GODOT" --headless --path godot \
    --script res://tests/capture_walkthrough.gd --fixed-fps 60 --quit-after 18000 \
    | grep -E '^CAPTURE'
done
rm -rf out/logs          # the headless runs' logs; the 4K render writes its own
```

Fourteen `CAPTURE OK` lines, or stop here. A take that fails prints
`CAPTURE FAILED` and its own note.

## 2. Render at native 4K

```bash
python -I scripts/render_takes.py a b c d e f g h i j k l m n \
    --out "$FRAMES" --driver res://tests/capture_walkthrough.gd
```

`render_takes.py` writes a temporary `godot/override.cfg` and removes it
again — Movie Maker fixes its output size from the window size at engine
startup, before `--resolution` and before any script runs, so without the
override the same command silently records 1280 × 720.

**If a render is interrupted, check for `godot/override.cfg` by hand.** The
`finally` that removes it does not run when the process is killed, and a
leftover override changes the game's own window for normal play.

Each take's `--quit-after` bound is in `QUIT_AFTER_LOST` in that script. A
bound set too low does **not** fail loudly: the engine quits mid-take and the
frames already written look perfectly normal.

## 3. Encode the evidence MP4s

```bash
python -I scripts/encode_captures.py --frames "$FRAMES" --reel "$REEL"
```

Fourteen `3840x2160 … ok` lines. The engine's own `frame.wav` is carried into
each MP4 so the capture stays faithful to what the run produced.

## 4. The source snapshot, which is the build id

```bash
python -I scripts/build_source_snapshot.py "$REEL"
```

Prints a SHA-256 over `project.godot`, every `.gd` and `.tscn` under `godot/`,
and `godot/assets/*`. **The capture driver is inside that hash on purpose**:
it decides which inputs the footage contains, so changing it invalidates the
captures it produced. Run this after the driver is final and before
`coverage.json`, or the two disagree.

## 5. The beat sheet, the coverage and the shot list

```bash
python -X utf8 scripts/build_walkthrough_beat_sheet.py
python -X utf8 scripts/build_walkthrough_coverage.py "$REEL"
python -X utf8 scripts/build_walkthrough_shotlist.py "$REEL"
```

The beat sheet probes every MP4 and **refuses a window that runs past the end
of its take**. It prints the film's length, the footage total, and every
labelled final-frame hold with the take's own length beside it; a hold longer
than the footage under it is flagged `TRIM THE WORDS`.

`build_walkthrough_coverage.py` resolves twenty-three of the twenty-five `action_s`
from the takes' own input logs by key and occurrence, and files each interval
under whichever beat's window contains it. Re-cut the body and the evidence
re-files itself rather than pointing at a beat that has moved.

Run `scripts/build_walkthrough_beat_sheet.py --windows` to print every key the
driver pressed, with its time, if a window needs re-authoring.

## 6. Check before the audio, not after

```bash
cd "$ART" && ./art godot-waikthrough --check "$REEL"
```

This validates the coverage contract, the clip hashes, the dimensions, the
time ranges, the input logs and the beat references. It cannot judge whether
the inventory is complete or whether a claim is true — `FACTCHECK.md` is where
that is answered, one row per sentence.

## 7. Narration, bookends, film

```bash
cd "$ART"
python3 runtime/scripts/generate_audio_kokoro.py "$REEL"
python3 runtime/scripts/remotion_scenes.py --help      # read it; the flags move
cd "$REPO" && python -X utf8 scripts/build_media_clips.py "$REEL" --fps 30
python -X utf8 scripts/frame_gameplay_footage.py --reel "$REEL"
cd "$ART"
./art final "$REEL" --height 2160 --fps 30 --out "$REEL/exports/landscape"
./art godot-waikthrough --check "$REEL"
```

`generate_audio_kokoro.py` writes measured durations back into the beat sheet,
so **re-run the beat-sheet builder's second pass only** — never the window
authoring — after it.

**`build_media_clips.py` is the step a gameplay beat cannot ship without, and
leaving it out does not fail — it compiles.** The compositor fills a footage
beat from `media/<beat_id>.mp4`, which is the window cut out of the 4K master
and nothing else; a beat whose file is absent compiles as an EMPTY SLATE, and
`./art final` only refuses at the very end, after every beat has been built,
with `clean master would carry 25 slate(s)`. The first run of this film did
exactly that: thirty beats compiled, five of them real, and the twenty-five
that carry the game were blank. **Its `--fps` must be the one `./art final`
is given**, because the script reproduces `compile.py`'s own rounding —
`ceil(narration x fps) / fps` — and a clip cut to a 60 fps grid does not land
on a 30 fps one. It also writes `hold_s` and `clip_s` back, so it runs AFTER
the beat-sheet builder and never before it.

**`frame_gameplay_footage.py` is the step after that one, and it is not
decoration.** Gate V counts a pixel as content only when it differs from the
background by more than 28 in some channel; this game's darkest floor is
#16242B against a #17141B sky, a largest channel difference of **16**, so the
floor is not content as far as the checker is concerned and a full-frame
capture of this game measures underfilled and low-contrast however it is
framed. The second compile of this film proved it: **54 BLOCKERs and 50 MAJORs
across 60 sampled frames**, one pair per gameplay beat, on footage that is
exactly what the engine drew. A5 and A6 hit the same wall and took the same
way out, and the alternative — brightening the capture — would misreport what
the engine drew, which is the one thing an evidence film may not do. The low
contrast is a REQUIREMENT: `CHANGE-BRIEF.md` §6 puts the armed trap at 1.12:1
against the floor so that a trap is not visible from across the room. Unlike
A5 and A6 nothing here is cropped — their subject was a 24 px burst, this
film's subject is the room. Re-running it does not put a card inside a card.

**Do not run `scripts/finalise_beat_timing.py` or `scripts/fit_beat_panels.py`.**
Both `chdir` into `walker-ninja-TiantongZhang` and rewrite that repository.
They are carried over from an earlier assignment and are left in place because
deleting a file in another assignment's history is not this film's business.

## 8. What must still be true afterwards

```bash
git diff --stat godot/shaders/ scripts/run-test.sh    # both must print nothing
python -I tools/check_claude_refs.py                  # 64 assertions, 0 problems
```

`godot/shaders/` is hand-written by the human and is never edited by an agent.
