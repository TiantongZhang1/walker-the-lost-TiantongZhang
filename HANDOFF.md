# HANDOFF.md

Written at the end of every agent run. The next run **reads this first and
reruns every test listed here** before changing anything.

---

## Run 25 — three beats the brief asked for, an audit, and a placeholder on screen · 2026-12-21

*你可以把所有除了提交外的东西一次性做完吗* … *这是frictional工具，你可以安装然后跑一下.*

**No game code was touched this run either.** `godot/` is byte-identical to
run 24. Everything here is the GDD film, the course audit tool, and the
documents.

### 1. The GDD film went from 25 beats to 28

Run 24 shipped a complete 25-beat master. **It was then read against the
assignment brief with the finished film in front of it**, which is a
different act from reading the brief before planning, and three of the
brief's four Film 2 requirements turned out to be missing. Written up in
`FRICTIONAL.md`'s 2026-12-20 entry.

| New beat | What it is |
|---|---|
| **B22** | Assignment 8's pitch ledger: sixteen promises, the 2026-11-28 prediction, what happened, and the four dropped reasons that did not survive being read |
| **B23** | The technique, the save rules and the export state, each with its evidence |
| **B25** | The five Supervisory Capacities, each with its commit, quoted from `FRICTIONAL.md` |

**The three were APPENDED, not inserted.** B00–B21 keep their ids, their
audio and their rendered media; only the three bookends moved (B22→B24,
B23→B26, B24→B27). Inserting mid-list would have invalidated every
already-rendered `B##.mp4` and `beat-B##.mp3` in the reel.

**Master: 839.70 s (13:59.7), 28 of 28 beats filled.**

### 2. A template placeholder was on screen in three beats

B15, B22 and B23 printed **"Supply an exact document excerpt."** — the
toolkit's own instruction — in the quotation panel, for their whole
duration. Remotion merges a composition's `defaultProps` into anything a
prop file omits.

**Both checkers were green on it.** `./art godot-gdd --check` asks whether a
*displayed* excerpt has a source record and cannot see one it was never
handed; Gate V measures fill, contrast and safe area and does not read text.
**It was found by looking at the contact sheet.** Full write-up in
`TEST-REPORT.md` A10-16 and `FRICTIONAL.md`'s 2026-12-21 entry.

Fixed in `scripts/build_gdd_beat_sheet.py`: a board with no `GDD.md` line
range now gets `excerpt: ""`. An empty string is the only legal value —
`verify_gdd.py` refuses any excerpt prop that is not a ledger line range.

### 3. The course Frictional audit was run

<https://github.com/nikbearbrown/frictional> at `ad1df6f`. Report kept at
`evidence/a10/frictional/`.

**It has to run on Linux.** `frictional_reporting.py` writes through
`os.O_DIRECTORY` / `O_NOFOLLOW` / `dir_fd=`, none of which exists on
Windows, and `process_evidence.py::directory()` raises *"POSIX safe-open
flags unavailable"* outright — which blocks **every** process dimension.
Giving it a GitHub URL does not help; it clones to a temp folder and walks
it the same way. It was run in a `python:3.12-slim` container with this
repository mounted read-only, and **only that run is quoted anywhere.**

Five next steps, all P2, no P0 or P1. One was a real gap and is fixed:
`README.md` now has an **Install** section. `PREDICTIONS.md` was considered
and **deliberately not created** — no numeric confidence was ever recorded
against this project's predictions, so a calibration figure cannot be
computed and inventing confidences now would be fabrication.

### Rerun these before changing anything

```bash
python tools/check_reel_tracked.py                       # OK
python tools/check_claude_refs.py                        # 64 assertions, 0 problems
PYTHONUTF8=1 ../brutalist.art-main/art godot-waikthrough --check \
    youtube/claude-liam-walker-the-lost-walkthrough      # PASS, 25 implemented
PYTHONUTF8=1 ../brutalist.art-main/art godot-gdd --check \
    youtube/claude-liam-walker-the-lost-gdd --gdd GDD.md # PASS, 11 sections, 9 excerpts
python -X utf8 scripts/build_gdd_beat_sheet.py           # 28 beats, measured 839.7 s
git diff --stat godot/shaders/ scripts/run-test.sh       # must print nothing
wc -l CLAUDE.md                                          # 119, cap is 120
```

### Two traps for the next run

1. **Gate V globs the reel ROOT.** The master is in `exports/landscape/`, so
   `final_frame_check.py <reel>` fails with *"No mp4 to inspect; cannot
   report clean"*. Pass `--mp4 <reel>/exports/landscape/<slug>.mp4`. It also
   **overwrites `_qc/REPORT.md`** — human readings go in
   `_qc/HUMAN-REPORT.md`.
2. **`remotion_scenes.py` skips a beat whose media file exists**, whatever
   the beat sheet now says. To re-render a changed beat, delete its
   `media/B##.mp4` first (or pass `--force --only B##`, one id per run).

---

## Run 24 — the two films · 2026-12-20

*看完了没问题，做第二部 GDD 片子* … *我都完整试玩过了，没有问题.*

Both Assignment 10 films are built. The walkthrough shipped in `888c4af`;
this entry covers it and the GDD film together, because they are one
session and the second is cut from the first's footage.

### What exists now

| | walkthrough | gdd |
|---|---|---|
| Reel | `youtube/claude-liam-walker-the-lost-walkthrough/` | `youtube/claude-liam-walker-the-lost-gdd/` |
| Master | 451.07 s, 3840×2160 @ 30, 166,433,071 bytes | 839.70 s, same format |
| Beats | 30, 25 played | 28, 10 played |
| Ledger | `coverage.json`, 25 implemented + 3 planned | `gdd-evidence.json`, 11 sections, 9 excerpts, 16 evidence files |
| Checker | `./art godot-waikthrough --check` → PASS | `./art godot-gdd --check --gdd GDD.md` → PASS |

**The GDD film rendered no footage.** Its takes are hardlinks to the other
reel's. Re-run `BUILD-PROMPT.md` section 0 after a fresh clone or the
ledger's hashes have nothing to hash.

### Rerun these before changing anything

```bash
python tools/check_reel_tracked.py                       # OK
python tools/check_claude_refs.py                        # 64 assertions, 0 problems
PYTHONUTF8=1 ../brutalist.art-main/art godot-waikthrough --check \
    youtube/claude-liam-walker-the-lost-walkthrough      # PASS, 25 implemented
PYTHONUTF8=1 ../brutalist.art-main/art godot-gdd --check \
    youtube/claude-liam-walker-the-lost-gdd --gdd GDD.md # PASS, 11 sections
python -X utf8 scripts/build_gdd_beat_sheet.py --count   # 108 rows, BUILT 85, two derivations agree
git diff --stat godot/shaders/ scripts/run-test.sh       # must print nothing
```

**No game code was touched this run.** `godot/` is unchanged except that
nothing in it was opened; the whole run is films, documents and two
scripts.

### Four faults this run found in its own work

**1. The built count, twice, in opposite directions.** The first draft of
the GDD film said *85 built*, which is right. A mid-build "correction"
raised it to **87** by counting `CORRECTED` (the renderer row — a fix to the
document) and `OVERRULED` (the scope cut the author rejected) as delivered
features. It was caught by reading the walkthrough reel's own
`FACTCHECK.md`, which had already derived 85 and said how. The tally is now
`scripts/build_gdd_beat_sheet.py --count`: it prints **two independent
derivations** — rows minus PROPOSED/CORRECTED/OVERRULED, and the union of
the four built labels less the one row carrying two of them — and **exits
nonzero if they disagree**. The walkthrough reel's first cut said *80 of
122*. That is three wrong counts of one table across two films; the command
is there so there is not a fourth.

**2. `.gitignore` let 131 MB of 4K master through, by a new door.** Line
247 re-excludes the walkthrough reel's takes **at that reel's path**. The
GDD reel is a different path, so Assignments 6, 7 and 9's per-filename
globs (`!youtube/*/capture/take-c.mp4` and friends) un-excluded takes c, d
and k under it. `git add -An` listed them; nothing else would have. A
per-reel line is still the right shape — a blanket
`youtube/*/capture/*.mp4` would silently un-track A5's `take-w.mp4` and
A7's `take-s`/`take-m`, which are small and **are** hashed evidence.
**Any reel added after this one needs its own line.**

**3. More frozen frame than moving picture.** The first cut of the GDD
film's ten windows gave **169.4 s of held final frame against 118.5 s of
action**, because each window was authored to its subject and not to the
length of the sentence over it. Widened against each take's own length:
**166.9 s action, 121.0 s hold**. `take-b` (10.67 s) and `take-n` (9.70 s)
could not be widened, so B04 and B11 still hold for 18 and 21 s — and the
card says so on screen.

**4. An excerpt that would have rendered as boxes.** B14 quoted `GDD.md`
line 503 — the hazard column's own table row, which carries the floor's
Chinese name. The board's typeface has no CJK glyphs, and one row of a
table without its header does not read as a quotation anyway. Moved to
lines 512–515, the challenge curve, which makes the same claim in the
document's own prose.

### Two scripts, one renamed

`scripts/frame_walkthrough_footage.py` → **`scripts/frame_gameplay_footage.py`**,
with `--reel`. A name that describes one caller is a name that gets copied
the second time somebody needs it — §9.0.21, when `EmpWave` became
`EnemyBolt` for this exact reason. **The rebuild still reproduces the
walkthrough's cards byte for byte**: its new `show`-list branch only fires
when a beat has no coverage feature, and every walkthrough footage beat has
one (checked, not assumed).

`scripts/build_gdd_beat_sheet.py` is new and writes **both**
`beat_sheet.json` and `gdd-evidence.json`. `verify_gdd.py` compares three
copies of every quotation byte for byte; two scripts would be three copies
kept in step by hand, which is §9.0.16's recurring fault. Only the **line
range** is authored — the text is read out of `GDD.md` at build time.

### The HUMAN CHECK is closed and the file says whose words closed it

The author played the finished game launch to ending on 2026-12-20 and
reported it himself. `TEST-REPORT.md` quotes that sentence **verbatim and
adds nothing to it**; `CLAUDE.md` is explicit that a verdict is the human's
own words. `README.md`'s *Known limitations* lost the entry that said
nobody had played it, and gained the two that are still true: **no floor
has ever been timed** against `GDD.md` §3's fifteen to twenty-five minutes,
and **no screen reader has been tried and there is no gamepad**.

`CHANGE-BRIEF.md` §9.0.27's two open items are closed by the same message,
with no code change.

### What is left

- **A hosting URL for the two masters.** 159 MB and 12 minutes of 4K;
  `SUBMISSION.md` carries each film's filename, length and SHA-256 and says
  the URL is the author's choice.
- **The `a10` tag, the Canvas ZIP, and the push.** Local is ahead of
  `origin/main`.

---
## Run 23 — a second model redrew the art · 2026-12-19

*如果我让gpt帮我在咱们得作业上优化一下建模和画面，会影响你写报告吗* … *改完了，你看看行不行.*

§9.0.27. **OpenAI Codex (GPT-6)** redrew the art in two passes; this run
reviewed and accepted it, repaired what it broke, and wrote the disclosure.
No agent authored art here.

### What came back

29 files over two passes. Pass one: four bosses, four minions, three Shrine
residents, the four floors' scenery (`room_backdrop.gd`), a new
`godot/game/sanctum_art.gd`, and player + boss health displays in the HUD.
Pass two: `player_sheet.png`, `leg_front.png`, `leg_back.png`,
`animations/legs.tres`.

### The rule that made it cheap to accept

**The PNG is not the source.** Every sprite is a `tools/make_*_sprites.py`
output, so the brief to Codex was *edit the generator, rerun it*. Verified
rather than believed: the six generators were rerun and every PNG in
`godot/assets/sprites/` came back byte for byte identical.

### What was checked

**4605 assertions, 33 suites, 0 failures** — the same number as before the
art changed. `check_claude_refs.py` 64/0, `CLAUDE.md` 119 lines,
`check_reel_tracked.py` OK. `godot/shaders/`, `scripts/run-test.sh`,
`godot/assets/poses/`, `godot/assets/models/`, `teach/` and `godot/tests/`
all empty under `git diff`. The three `.glb` and `.godot/` untouched, so no
`uid://` moved and `menu.tscn`'s relic still loads.

### What it broke

`check_sword_reach.py` 0 → **2 mismatches**. The redrawn torso moved two
pixels forward; `test_swing_clip.gd` kept passing 79/79 against constants
that no longer described the art. `TORSO_BACK` 3.0 → 5.0 and `TORSO_FRONT`
13.0 → 14.0, the **tenth dated exception**, the constants and not the rule.
Back to 0 mismatches.

### Two mistakes of this run's own, both kept

1. `rm -rf out` before a capture deleted **23 tracked evidence frames**.
   Restored with `git checkout a10 -- out/`, then all 33 regenerated against
   the new art.
2. A `--quit-after 900` cut `capture_boss_room.gd` off at six frames and the
   truncation was written up as *"the script stops at floor three"*. It
   writes **eight**. At 1200 floor four's arena lands and was looked at.

### Documents written

`SOURCES.md` *The A10 art pass* — and the row that said **"No model
generated anything in A10"**, which had become false. `ATTRIBUTION.md` §1.6:
the shipped player sprite is **no longer derived from a generated image**,
because `make_sprites.py` now paints the playable poses instead of cutting
them, while `assert_lossless_cut()` still runs on the untouched GPT-6 poses.
`SUBMISSION.md` labor separation. `TEST-REPORT.md` A10-14.

### Left for the author

The floors were **not** made more complex, though it was asked for —
deferred past the films on this run's recommendation, because the guardrails
catch an impossible floor and cannot catch a worse one (§9.0.15). The arm
keys did not move with the body, so the strike's hilt lands 1 px inside the
torso's front edge. The player's contrast is worst on floor three.
`TUNING.md` still stops at 2026-11-23.

### Next

The two A10 films. The toolkit at `../brutalist.art-main` **is installed** —
`skills/make/godot-waikthrough/` and `skills/make/godot-gdd/` — and an
earlier claim in this repository that it was not was wrong. Scope is the open
question: 80 built features against the a9 film's 18 in eleven minutes.

## Run 22 — the paperwork, and Assignment 3 reaches the build · 2026-12-19

*按照要求可以补齐作业要求的东西了.*

§9.0.26. §4 and §7 of the brief had said *"at zero"* at the end of every
revision since §9.0.14. They are not at zero.

### New files

`godot/export_presets.cfg` · `GDD.md` · `LICENSE` · `PERFORMANCE.md` ·
`godot/game/title_relic.gd` · `godot/tests/cost_floors.gd` ·
`design/images/` · `evidence/a10/`

### The one decision

**The export pack turned the A3 layer from an argument into a number.**
`export_filter` is `all_resources`, so the three `.glb` ship whether or not
a scene instances them, and the only scene that used them
(`scenes/asset_showcase.tscn`) is excluded. Half a megabyte of 3D in the
player's build that nothing in it could load.

So the torch turns on the title screen, in its own `SubViewport`, from the
first frame of every session. `focus_mode = FOCUS_NONE` and
`mouse_filter = IGNORE`, so §9.0.13's keyboard-only three-button ring is
unchanged. **Section F asks for provenance, not for a shape**: a check that
said "there is a `Node3D` in the viewport" would pass on a cube, so it
asserts `scene_file_path` ends in `torch.glb`. **45 → 55 checks.**

### Two things that found their own bugs

| | |
|---|---|
| `cost_floors.gd` | polled `find_children` inside the timed loop and read **35 % high** — an instrument measuring itself. Moved to the warm-up, the projectile column read `0` on every floor, because 60 frames is one second and floor four's bishop has not fired yet. It runs after the clock stops, over 240 untimed frames |
| the clean clone | a clone imports clean and `git status --short` is empty — and then **all six teaching checks died with `Could not find type "Guard"`**. `teach/solution` and `teach/starter` are separate projects with their own `.godot/` caches. **A clean clone needs three imports and the README documented one.** Nothing in the repository was wrong; the instructions were |

### Reruns before changing anything

| | |
|---|---|
| touched and green | `test_menu.gd` **55 checks**, 0 failures (was 45) |
| full sweep | **4,605 assertions, 33 suites, 0 failures** — 2,027 at 60, 2,578 more at 30 and 144 |
| **the same, in a clean clone** | **4,605**, 0 failures, after `--import` of `godot/`; import prints zero errors and `git status --short` is **empty** |
| teaching package, in the clone | solution **5 / 4 / 4**, 0 failures; starter **4 / 1 / 1** assertion failures. Every one disagrees |
| main scene in the clone | `--quit-after 120`, exit 0, no error line |
| guards | `git diff --stat godot/shaders/ scripts/run-test.sh godot/tests/test_guard_bt.gd godot/tests/test_health_pips.gd` prints nothing. `check_claude_refs.py` 64/0, `CLAUDE.md` 119 lines |
| export | `--export-pack` 326 entries, 0 under any excluded directory. `--export-release` exit **1**, error kept |
| cost | tree **0.0062 – 0.0072 ms**/agent/tick vs 0.1000; effects **0.024 ms** GPU whole frame vs 0.60; worst finished room **0.246 – 0.258 ms** CPU |
| no dated exception | `test_menu.gd` gained a section and lost no expectation. The count stands at **nine** |

### What is left

**The two A10 films — 26 of the 150 implementation points — are not made.**
The two course Brutalist workflows were not available in this session, and
both turn on the author's own verdict about how the game plays.

**No single launch-to-ending session is recorded**; `TUNING.md` stops at
2026-11-23. 5 points under *Verification*.

Floor two's sinking ground and §9's per-floor music: still not built.

---

## Run 21 — the merchant hands it over · 2026-12-19

*试玩完了,做一些更改：1.把两次剑的升级功能给商人，并且在能升级的时候在
商人头顶冒出提示 2.把进入下一层的门放在大厅右边 3.在玩家界面上面用图标显示玩家
目前使用的武器.*

§9.0.25. Three changes, one of which moved the save format.

### The one decision

**Earning and collecting are two questions.** `WeaponRack.tier_for(rescued)`
still DERIVES what the roster has earned — §9.0.24's *"no save field holds the
tier"* is untouched. What no field could hold is *has the player been to see
him*, which is derivable from nothing, so `weapon_tier` is the third additive
field at version **1**, written only above zero.

| | |
|---|---|
| the mark | `!` over the merchant, `_offer.visible = upgrade_waiting()` — the disagreement between the two numbers, drawn. **No digit** (§2), and it goes out with the ascent |
| the hand-over | `talk_to` appends `DialogueLines.reforge_lines(tier)` for the MERCHANT only; `_reforge()` jumps straight to the earned tier (a state, not a stack), equips, re-reads the mark, then writes |
| the smith | deep 0/1/2 **restored verbatim from `b348c81`**. The merchant's own script is unchanged, so a second visit has nothing dangling |
| a new game | `erase_rescued` → `replace` → `keep_tier = 0`. **The blade goes back**; the best clear and the weapon id stay (§9.0.13, §9.0.17) |
| the stair | x 584 of 640, and the check is *past everybody in the room*, not a coordinate |
| the icon | `Weapon.icon`, a **second** 16 × 16 picture — the blade sprite is 3 px wide. `Player.weapon_changed`, plus an initial read in `hud.gd::_ready` |

### Mutations: 20 run, 18 caught, 2 more after

**M16** (`top_tier()` one past the end) printed *143 checks, 0 failures*: an
out-of-range index **aborted the section** instead of failing a check, so the
wrapper caught it and no assertion did. **The bound goes first** — section C
asserts the ceiling before it indexes, with `SWORD_LINE.size() - 1`.

**M10** (any talker reforges) passed everything, because nothing had asked
whether anybody else could. **A service nobody asserts belongs to one person
belongs to everybody.** 151 → **153 checks**, all twenty caught.

### Reruns before changing anything

| | |
|---|---|
| rewritten | `test_upgrade.gd` **153 checks**, 0 failures at 30, 60 and 144 |
| unedited and green | `test_weapon.gd` **93**, `test_menu.gd` **45**, `test_save_rules.gd` **24**, `test_run_loop.gd` **16**, `test_swing_edges.gd` **67**, `test_player_clips.gd` **82**, `test_player_states.gd` **26**, `test_roll.gd` **64**, `test_swing_clip.gd` **79**, `test_guard_bt.gd` **53**, `test_health_pips.gd` **14** |
| touched and green | `test_shrine.gd` **84** (it grew by one on its own — section E emits a check per `Label`), `test_dialogue.gd` **93**, `test_ending.gd` **85** |
| full sweep | **4595 assertions, 33 suites, 0 failures** — 2017 at 60, 2578 more at 30 and 144 for the sixteen suites that move something |
| guards | `git diff --stat godot/shaders/ scripts/run-test.sh godot/tests/test_guard_bt.gd godot/tests/test_health_pips.gd` prints nothing. `check_claude_refs.py` 64/0, `CLAUDE.md` 119 lines. `check_sword_reach.py` 0 mismatches |
| sprites | `tools/make_weapon_icons.py` writes four icons (19 / 25 / 31 / 24 inked px), asserts they are four different pictures, and hashes the 47 that already existed — none moved |
| frames | `capture_upgrade.gd`, four windowed frames, **looked at**: the mark beside the `E TALK` prompt, the box open with the mark gone, `E DESCEND` at the right-hand end, the icon under the health pips |
| the ninth dated exception | `test_upgrade.gd` C and F, written yesterday, rewritten today because the service moved. The expectations, not the rule |

### What is left

**Nothing the author has asked for.** Floor two's sinking ground (§7.4) and
§9's per-floor music are still not built, named for the seventh and sixth
time. **The merchant hands something over and still sells nothing**, so gold
is still half a loop.

**The paperwork §4 and §7 describe is at zero and due 2026-12-20: one day.**

---

## Run 20 — the blacksmith's two upgrades · 2026-12-18

*现在处理一下铁匠，第一次升级是在打完第一层，升级后剑变长，第二次升级是打完
第三次，升级之后挥刀会发出剑气.*

§9.0.24. The smith's service was half built in §9.0.17 — he swaps. **He
reforges now**, twice, and neither gift is a new weapon.

### The one decision

**A tier is not an id.** Three `.tres` files all say `id = "sword"`. They are
listed in `WeaponRack.SWORD_LINE`, which is **not** `PATHS`, so the swap is
still a two-way toggle, `save_file.gd` still validates against
`WeaponRack.ids()`, and **the save format did not move** — the file holds
which LINE you chose and `weapon_rack.gd` works out which blade that is.

| | |
|---|---|
| the trigger | `WeaponRack.tier_for(rescued)` — `TIER_AFTER` is `[-1, 0, 2]`, the author's two sentences as floor indices. **No save field holds the tier**, the same argument §9.0.14 made for the stair |
| one depth function | it calls `DialogueLines.newest_home()` rather than counting its own roster. A second way of asking how deep the rescues have got is how the blade and the smith's script come to disagree |
| the first gift | `sword_long.tres`, **26 px → 34**. `Weapon.blade_px` is one number with two consumers: `Blade.offset.y = -LEN/2` and the `Hitbox` |
| the box | `box_far_for()` is a **ratio** — 35/26 — so tier zero reproduces `player.tscn` exactly (32 × 20 at +19, offset −13) and tier one/two reach **45.77** with the near edge still **+3.00** |
| the second gift | `sword_keen.tres`, **the same 34 px**. A player who got longer twice reads the second gift as more of the first. What changes is the cut leaving the steel |
| the question that split | the bolt gate is `weapon.has_bolt()`, not `not weapon.uses_hitbox()`. The keen blade is a **BLADE that also throws**; the staff still zeroes `Hitbox.collision_mask` and §9.0.17's shape is unchanged |
| the bound | the cut ends **130 px** out (260 px/s × 0.40 s from +26); the staff's bolt **230 px** (180 × 1.2 from +14). That gap is what keeps §7.3's "options" half true after the author half-overruled it |
| two traps re-met | the `Hitbox` `SubResource` is **duplicated before it is resized** (§9.0.16), and `_fit_hitbox_to_blade()` owns `_hitbox_offset` and calls `_face()` (§9.0.16's ISOLDE, on the player's side) |

### Mutations: 15 run, 14 caught, 1 more after

**M9** (`_fit_hitbox_to_blade()` does not call `_face()`) survived: the
player's own `_physics_process` calls `_face()` on the next frame and **every
check advanced a frame before it looked.** The new check equips tier zero,
advances, equips tier two and reads `Hitbox` **with no frame advance**. With
M9 it prints `40.38 against 45.77`. 95 → **96 checks**, all fifteen caught.

### What the frames found and no check could

`capture_blades.gd`'s fourth frame waited 0.30 s after `Hitbox.monitoring`
opened and **saved a picture with no cut in it.** The cut only lives 25
physics frames, and a windowed run renders slower than it simulates, so a
stopwatch started by a `process_frame` poll runs past the end of it. It waits
on `MagicBolt.travelled` now, and every line it prints ends with where the cut
actually is. Four frames, looked at.

### Reruns before changing anything

| | |
|---|---|
| new | `test_upgrade.gd` **96 checks**, 0 failures at 30, 60 and 144 |
| unedited and green | `test_weapon.gd` **93**, `test_swing_edges.gd` **67**, `test_swing_clip.gd` **79**, `test_player_clips.gd` **82**, `test_player_states.gd` **26**, `test_roll.gd` **64**, `test_save_rules.gd` **24**, `test_guard_bt.gd` **53**, `test_health_pips.gd` **14** |
| touched and green | `test_shrine.gd` **83**, `test_dialogue.gd` **93**, `test_ending.gd` **85** |
| full sweep | **4421 assertions, 33 suites, 0 failures** — 1959 at 60, 2462 more at 30 and 144 for the sixteen suites that move something |
| guards | `git diff --stat godot/shaders/ scripts/run-test.sh godot/tests/test_guard_bt.gd godot/tests/test_health_pips.gd` prints nothing. `check_claude_refs.py` 64/0, `CLAUDE.md` 119 lines. `check_sword_reach.py` 0 mismatches |
| sprites | `tools/make_blade_sprites.py` redraws the shipped sword from `make_sprites.py`'s geometry and asserts the copy is pixel-identical before writing; 47 existing PNGs hashed, none moved |
| no dated exception | nothing's expectations moved; `player.tscn` is unedited. The count stands at eight |

### What is left

**Nothing the author has asked for.** Floor two's sinking ground (§7.4) and
§9's per-floor music are still not built, named for the sixth and fifth time.
The merchant still sells nothing.

**The paperwork §4 and §7 describe is at zero and due 2026-12-20: two days.**
The export preset and its three commands, `GDD.md` into the repository with
`:369`'s renderer row corrected, `LICENSE`, `PERFORMANCE.md`, A3's three
unreferenced `.glb` files, and the two A10 films.

**And the author has not swung the long blade.**

---

## Run 19 — the ending · 2026-12-18

*ok最后把结局做了，打完第四层的boss之后女神将所有人送回地面，然后游戏结束.*

§9.0.23. The first thing in this project that is not a floor, a fight or a
system. **The game has an end now.**

### The one decision

**The ending happens in the HALL.** §3's flow chart has one arrow out of a
purification and it goes home; §2 is [decided] that the invisible progress bar
is "how many people are standing in the room you come home to". So the last
room is the hall with four people in it, and a card over floor four's body
would have been the game congratulating itself where none of the four are
standing.

| | |
|---|---|
| the trigger | **reading the goddess's full-hall script to its last line.** Nothing else. Her four-home script in `dialogue_lines.gd` IS the ending speech, so §2's digit scan covers it; a farewell written in `shrine.gd` would be a line nothing scans |
| who goes up | the blacksmith, the merchant, the four who were brought back, and the player — **seven**. Picked by `speaker_id`, not by node name |
| who stays | **the goddess.** Not an invention: her run-13 introduction says *"I cannot follow you. All I can do is catch you when you die, and put you back on your feet in this room."* §7.5, [decided] |
| the beat | `ascension.gd`, three phases, 5.0 s: they rise and thin (2.4 s), the room whites out under them, a card arrives on the white (2.6 s). Then `to_menu()` |
| the seal | four home → `can_descend()` false, the stair's prompt becomes `NO WAY DOWN`. **It closes a real bug**: `floor_build.gd` picks `mini(rescued.size(), SPECS.size() - 1)`, so a full hall would have sent the player back to fight ISOLDE again |
| `_leave_to` | one function for every way out of the hall. Records the attempt, refuses a path that is not a scene. It is the production answer to the worry `test_shrine.gd` section G has carried in a comment since run 12 |
| the four curves | `rise_offset`, `figure_alpha`, `veil_alpha`, `card_alpha` — **static functions taking seconds**, the seventh geometry decision lifted out of a `_draw` in this project. A `Tween` is the same trap wearing a different hat |

### Mutations: 17 run, 14 caught, 2 more after, 1 equivalent

- **M13** (the white ramps from frame one) survived because `veil_alpha(0)` and
  `veil_alpha(RISE)` agree either way — **both ends were asked and the middle
  was not.** Now `VEIL_FROM >= FADE_FROM` is asserted: the room is untouched at
  the moment the people begin to thin.
- **M10** (`begin` not idempotent) survived because the check called it twice on
  the **first** frame, where guarded and unguarded both answer `elapsed == 0`.
  Now it is called again **half way up**.
- **M16** (the hall stops swallowing input mid-ascent) is **equivalent**:
  `PROCESS_MODE_DISABLED` removes a `CollisionObject2D` from the physics space,
  so a riser is not standing anywhere and no `Talker` has anybody in reach. The
  guard stays as defence; a check on the **mechanism** went in instead.

### What the frames found and no check could

`capture_ending.gd`, five windowed frames, looked at. The first version left
**`ESC  TITLE` burning in the corner for the whole ascent** — a hint offering a
key the ending swallows, and the one label the white fades *through*. Hidden
now, with a check.

### Reruns before changing anything

| | |
|---|---|
| new | `test_ending.gd` **85 checks**, 0 failures at 30, 60 and 144 |
| unedited and green | `test_shrine.gd` **83** (81 → 83 by itself: section E emits one check per `Label` and the end card is two), `test_dialogue.gd` **93**, `test_guard_bt.gd` **53**, `test_health_pips.gd` **14** |
| full sweep | **4133 assertions, 32 suites, 0 failures** — 1863 at 60, 2270 more at 30 and 144 for the fifteen suites that move something |
| guards | `git diff --stat godot/shaders/ scripts/run-test.sh godot/tests/test_guard_bt.gd godot/tests/test_health_pips.gd` prints nothing. `check_claude_refs.py` 64/0, `CLAUDE.md` 119 lines. `check_sword_reach.py` 0 mismatches |
| no new save field | the ending reads the roster `Progress.record_rescue` has written since §9.0.10 |
| no dated exception | nothing's expectations moved. `CLAUDE.md`'s count was corrected from seven to eight — §9.0.22's was never added |

### What is left

**Nothing on the design document's own list.** Floor two's sinking ground
(§7.4) and §9's per-floor music are still not built, named for the fifth and
fourth time. The merchant still sells nothing and says so himself.

**The paperwork §4 and §7 describe is at zero and due 2026-12-20: two days.**
The export preset and its three commands, `GDD.md` into the repository with
`:369`'s renderer row corrected, `LICENSE`, `PERFORMANCE.md`, A3's three
unreferenced `.glb` files, and the two A10 films.

**And the author has not played the ending.**

---

## Run 18 — floor four, and one idea with two verbs · 2026-12-16

*ok，现在做最后一层，小怪是一群朝圣者信徒，会用经书发动祷告攻击，boss是堕落
主教，近身会用权杖二连挥击，远程会发射三连弹幕.*

§9.0.22. The last of the four floors. §9.0.21 ended with *"floor four is still
one room"*; it is not.

### The one decision

**A chain and a burst are the same idea with two verbs:** N beats spaced S
apart, **continued by the clock in `_physics_process` and never by the tree**,
with the cooldown starting on the **LAST** beat. `_advance_chain()` and
`_advance_burst()` are two eight-line functions, not two new branches — the
tree is unchanged and `test_guard_bt.gd` is 53 checks, unedited, for the fourth
run running.

| | |
|---|---|
| the double swing | `guard_strike_chain` 2, `guard_strike_gap` 0.20. Answered by the **roll as a DISTANCE**: `ROLL_SPEED` 168 x 0.20 = **33.6 px** against `strike_px` **28**. The i-frames alone cannot (0.200 s against a 0.300 s chain) |
| the three-shot barrage | `boss_volley_burst` 3, `boss_volley_spacing` 0.10. Answered by the **jump as AIRTIME**: feet above the bolt's top edge for **0.395 s** against **0.350 s** of barrage, **0.045 s** of slack, derived in the test from `JUMP_VELOCITY`/`GRAVITY` and typed nowhere |
| committed in FACING too | `facing` is written only on the frames the boss is CLOSING, so a player who crosses sides between blows is swung at through empty air. **Nobody decided this**; it is A7's own rule about the player's swing arriving from the other side. `test_chain.gd` D asserts it |
| a stagger breaks a chain | and does **not** break a burst — the shots have left the crozier. Deliberate, recorded |
| the pilgrims | the **first armed MINIONS in this game**: `minion_volley_*`, seven fields, `prayer_bolt.tscn` |
| `arena_style` | gained **`Candles`** — a gilded inscription band, a prayer banner, a guttered candle stub. Geometry unchanged, asserted: tuft offsets `[27, 27, 27, 27]` |
| sprites | `tools/make_clergy_sprites.py` — `bishop.png` 46x48, `pilgrim.png` 16x28, `prayer_bolt.png`, `hymn_bolt.png`. It **hashes the twelve earlier sprites** before and after |

### Three bugs, all found by a check going red

1. **`test_floors.gd` section K's fixture had been measuring the wrong
   thing for two runs.** It snapshotted the guard's position once and stood
   there; the guard is still FALLING when that snapshot is taken, so from the
   frame it landed the fixture was 24 px above it and out of reach, and the
   volley branch took the decisions. It read a clean 1.000 s because of where
   the guard happened to land in that room — and that depends on every floor
   applied before it, which is why **floor four's ledges broke floor two's
   measurement.** The fixture tracks the guard in both axes now (which also
   stops the fall: two 10 x 28 boxes). §9.0.21's P3 from the other side.
2. **A broken chain had no cooldown.** The wait starts on the last blow, so a
   chain cut short by a stagger set none: the boss swung again 0.100 s later.
   **Hitting it between blows was worse than not hitting it.**
3. **A loop counted its own turns, at 30, for the third time in this
   project.** `test_volley.gd`'s 1.2 s window ran 2.4 s and floor four's
   barrage was gone before the check looked. `SAMPLE_SLACK` is the same fact
   as a tolerance.

### The eighth dated exception

`test_boss_room.gd` A: *there is still a floor that is one room* has run out of
game. Replaced by **every floor is an approach and then an arena**, which is
stronger; the prefix rule is untouched and the no-arena branch is now driven by
a synthetic spec.

### Mutations — sixteen, thirteen caught, two equivalent, one invisible

P10 (the builder never writes the boss's `volley_burst`) and P11 (never takes a
chain back off a minion) survived the first pass and each got a check. P3 and
P8 (the cooldown on the FIRST beat) are **equivalent** under the asserted bound
*the whole commitment is shorter than its own cooldown*. P14 (the candle
dressing turned off) is invisible to a dummy renderer by construction, as it is
for all four styles; the frames are its check.

### Rerun these

```
./scripts/run-test.sh test_chain.gd 60        # 45,  also 30 and 144
./scripts/run-test.sh test_volley.gd 60       # 111, also 30 and 144
./scripts/run-test.sh test_pillar.gd 60       # 43,  also 30 and 144
./scripts/run-test.sh test_floors.gd 60       # 145, also 30 and 144
./scripts/run-test.sh test_boss_room.gd 60    # 189, also 30 and 144
./scripts/run-test.sh test_guard_bt.gd 60     # 53, unedited
python tools/check_claude_refs.py             # 64 assertions, 0 problems
python tools/check_sword_reach.py             # 0 mismatches
```

**Full sweep 3872 assertions across 31 suites, 0 failures** — 1776 at 60 and
2096 more at 30 and 144 for the fourteen suites that move something.
`test_keyboard.gd` still prints no count: it preloads `res://game/session.gd`,
a `walker-ninja` file that has never existed here.

### What is left

**The paperwork §4 and §7 describe is at zero and due 2026-12-20: four days.**
Floor two's sinking ground, §9's per-floor music and the merchant's service are
still not built. `boss_02/03/04.png` are now referenced by nothing. **The
author has not played floor four.**

---

## Run 17 — floor three, and the ledge the author said to delete · 2026-12-15

*删掉吧，然后第三层的小怪是骷髅兵，boss是亡灵法师，一个发射冰弹魔法和从地板
中喷出火柱魔法的，披着巫师袍的骷髅.*

Two instructions. §9.0.21.

### Half one · the arena ledge

| | |
|---|---|
| gone | `main.tscn`'s `LedgeC` node **and** its `RectangleShape2D` sub-resource; `floor_01.tres` is two ledges |
| the rule | `ledges_in_the_arena()` went from a `_note` that prints to an **assertion that fails**. §9.0.20 wrote the case and left the call to the author; they made it |
| the **seventh dated exception** | `test_floors.gd`'s `SHIPPED_LEDGES` holds two entries. **The constants moved, the sentence did not** — section B still asserts that floor one's spec reproduces the hand-built scene exactly, and two checks that had typed `3` now derive it from `SHIPPED_LEDGES.size()` |

### Half two · the necromancer

| | |
|---|---|
| the third verb | a `pillar` branch below `volley`. **Three verbs, three disjoint bands** -- blade `<= strike_px`, bolt `(strike_px, volley_px]`, pillar `(volley_px, pillar_px]`. `_player_in_pillar_range` takes its near edge from `volley_px if has_volley() else strike_px`, so order is readability and the bounds are the guarantee |
| **why it exists** | it is the first attack in this game that **starts where the PLAYER is**. Backing away answers a blade and a bolt; it does not answer this |
| the three answers | jumping is false (`HEIGHT` 48 > the measured 39 px apex); rolling once it lights is false (`ROLL_SPEED` 168 x `IFRAME_FROM` 0.050 = 8.4 px, against 15 px of column); **walking is true** (`WARN_SECONDS` 0.50 x 96 = 48 px) |
| `monitoring` is ON for the pillar's whole life | the STATE gates the damage. An `Area2D` that starts monitoring at burn-time knows about nobody, and `body_entered` only fires on a crossing -- the one player this is aimed at never crossed anything |
| it is a HAZARD | layer 4 masking the player, `spike_trap.tscn`'s own pair. A rolling player is invisible to it without this file knowing the roll exists |
| `EmpWave` -> `EnemyBolt` | `git mv`, `.uid` and all. One projectile, two textures: `emp_wave.tscn` and the new `ice_bolt.tscn` |
| `arena_style` | gained **`Bones`**. §9.0.19's rule holds: the style changes the material and never the geometry, asserted across all three arenas |
| CALDER | sight **128 -> 280**, which §9.0.19 said was owed him and did not pay. It is a bound, not a dial: `pillar_px` 260 must be <= `sight_px` |
| sprites | `tools/make_undead_sprites.py` — `necromancer.png` 40x44, `skeleton.png` 16x28, `ice_bolt.png`, `fire_pillar.png` 20x48, `fire_pillar_warn.png`. It **hashes the seven earlier sprites before and after** |

### Two lists of floor numbers that had gone stale in a week

`test_boss_room.gd` went 140/**2** the moment floor three got an arena, and
it had not been edited. `_arena_floors()` and `_armed()` replaced the
counting; **no expectation was weakened**, and the volley suite's roll
bound now reads the projectile's own box length from its scene instead of
the literal 14 that happened to be floor two's wave.

```bash
./scripts/run-test.sh test_pillar.gd 60       # 40 checks — also 30 and 144
./scripts/run-test.sh test_volley.gd 60       # 58  (was 42)
./scripts/run-test.sh test_boss_room.gd 60    # 161 (was 134)
./scripts/run-test.sh test_floors.gd 60       # 142 (was 138)
./scripts/run-test.sh test_guard_bt.gd 60     # 53, UNEDITED for a third run
```

**Fifteen mutations, all fifteen caught** — twelve on the first pass. The
three that lived named three real holes: `has_pillar()` reading only the
scene, `CastPillar` answering RUNNING on cooldown (**every check held the
GAP rather than the ground, so a boss that stood still looked identical to
one that closed**), and a builder that keeps the scene and zeroes the
range.

**Two bugs in the new suite itself**, both of which made a check
meaningless: a GDScript lambda captures a local **by value**, so a
`tree_exiting` callback wrote to its own copy; and a loop that counted its
own turns counted half the time at 30, because `_advance(1)` is one physics
frame and a `--fixed-fps 30` run advances two per `process_frame`.

**A claim in `fire_pillar.gd`'s own doc comment was false and the test
caught it.** It said the burn outlasts the roll's i-frames; a roll covers
50 px and the column is 20 wide, so that mechanism never runs. The real one
is the other end of the window and the comment says so now.

**Where the suite stands:** 3476 assertions across 30 suites, 0 failures —
1644 at 60 and 1832 more at 30 and 144. `check_claude_refs.py` 64/0,
`CLAUDE.md` 119 lines, `check_sword_reach.py` 0 mismatches.

**Not played.** Floor four is still one room; floor two's sinking ground
and §9's per-floor music are still unbuilt.

---

## Run 16a — what the author found by playing floor two · 2026-12-15

*第二层俩小问题，第一个是有一个台阶把地刺挡住了，第二个是boss房里不应该出现
台阶.*

Both true, both invisible to 131 passing checks. §9.0.20.

| | |
|---|---|
| a step on the spikes | `FloorSpec.buried_traps()` — **derived from `CLEAR_Y`**, which `blocking_ledges()` has used since §9.0.15. A ledge that does not clear the player's head has sealed the floor under it; a trap in there cannot be reached or seen |
| what it is NOT | a ban on traps near ledges. Floor two's shelf at y 148 has 40 px of air and a trap at 680; floor three's has 84. Both pass, both shipped that way |
| the fix | floor two's trap 420 → **480**, into the gap between the second and third steps. Minion 560 → 580 (it sat inside the third ledge's own rect) |
| a step in the arena | floor two's `(1300, 176, 80)` is **gone**. Its arena is flat from the arch to the door |
| `ledges_in_the_arena()` | **prints, fails nothing.** Floor one has one at x 1620 and the author has played it — removing it is their call plus a seventh dated exception. Section I prints it every run |
| `TRAP_HALF_W` 8 | `spike_trap.tscn`'s `HurtArea` is 16 wide, NOT the 66 px `DetectArea`. Section I loads the scene and asserts they agree |

```bash
./scripts/run-test.sh test_floors.gd 60         # 138 checks — also 30 and 144
```

Watched failing on the author's own floor first:
`FAIL floor 2: NO LEDGE IS STANDING ON A TRAP [buried: [1]]`.

**This is the fifth fault in this assignment found by playing rather than by
the suite** — §9.0.2, §9.0.10, §9.0.12, §9.0.15, and this. Every one of them
cost a rule the suite did not have.

**Where the suite stands:** 3215 assertions across 29 suites, 0 failures —
1557 at 60 and 1658 more at 30 and 144.

---

## Run 16 — floor two, and a boss with two verbs · 2026-12-15

*第二层也这么干，boss 是个很大的机器人，会近战挥刀也会发射电磁波，小怪是小
号的机器爬虫.*

**Floor two is now an approach and an arena too** — four crawlers, five
traps, six ledges, the chest, then an arch at x 1220 and an arena of soot
and cables where a robot patrols 1360 .. 1540. Same 1920 px room, no
collision shape or camera limit moved, floors three and four untouched.

| | |
|---|---|
| the second verb | a `volley` branch in the **one** tree, between `in range` and `MoveToPlayer`. `PlayerInVolleyRange` fails on floors 1, 3, 4, so their tree is the tree they had |
| the two bands | melee owns `away <= strike_px`, the volley owns `strike_px < away <= volley_px`. **Disjoint**, which is why the branch order is readability and not correctness |
| the three bounds | `volley_px` 160 ≤ sight 180; speed 150 > `Player.SPEED` 96; cooldown 1.60 > (160−26)/96 = **1.40**, so walking at it is always an answer |
| the roll's margin | **0.040 s.** 24 px of overlap at 150 px/s is 0.160 s against 0.200 s of i-frames |
| `arena_style` | an **enum**. It changes the material and never the geometry — the tuft offsets are identical on both floors, asserted |
| `arena_palette()` | the **sixth** decision lifted out of a `_draw`, and the first that is a colour |
| the boss's size | `robot_boss.png` is **44 × 44**, and `fit_sprite_to_texture()` is what makes a picture of any height safe |

**Files.** `tools/make_robot_sprites.py` (new: `robot_boss.png` 44 × 44,
`robot_crawler.png` 20 × 28, `emp_wave.png` 14 × 10, hashes
`guard.png` / `slime_boss.png` / `slime_minion.png` before and after);
`emp_wave.gd` + `.tscn` (new, layer 64, **mask 3 — World and Player**);
`guard.gd` (the `volley` export group, `has_volley()`,
`_player_in_volley_range`, `_fire_volley`, `_spawn_volley`,
`fit_sprite_to_texture()`, `BODY_H`); `floor_spec.gd` (`arena_style` and
seven `boss_volley_*`); `floor_build.gd` (all seven written **every
time**, the style passed to the backdrop, the sprites aimed);
`room_backdrop.gd` (`arena_palette()`, and `weed_tufts`/`vine_drops`
renamed `arena_tufts`/`arena_drops`); `floor_02.tres`; `floor_01.tres`
(**a repair** — `lip_breaks_at_traps` held run 15's traps array; Godot
coerced it to `true`, which is the value it should have had, so nothing
was ever wrong in play); `test_volley.gd` (new, 42); `test_boss_room.gd`
(86 → 134); `capture_boss_room.gd` (four frames, two floors).

### Rerun these

```bash
./scripts/run-test.sh test_volley.gd 60         # 42 checks — also 30 and 144
./scripts/run-test.sh test_boss_room.gd 60      # 134 checks — also 30 and 144
./scripts/run-test.sh test_floors.gd 60         # 131 checks — also 30 and 144
./scripts/run-test.sh test_guard_bt.gd 60       # 53, and the file must stay unedited
./scripts/run-test.sh test_health_pips.gd 60    # 14, unedited — the pip row MOVED as a node
./scripts/run-test.sh test_floor_exit.gd 60     # 48
```

`test_guard_bt.gd`'s `CLEAR_X = 560.0` warning from run 15 still stands
and floor **one**'s layout still keeps x 500 .. 640 empty.

**`test_health_pips.gd` is the new one to watch.** `pip_rect()` and
`row_rect()` are **static** and `PIP_Y` is a constant; a 44-row boss
clears them by moving the `HealthPips` NODE, not the geometry. Anything
that reaches for `PIP_Y` to make a taller boss fit is editing an
expectation.

### Look at it, do not only run it

```bash
godot --path godot --script res://tests/capture_boss_room.gd --quit-after 2400
```

Four frames now: `out/boss-room-{approach,arena}.png` and the same two
with `-02`. **The rig disarms the room it photographs** — every guard
gets `strike_enabled = false` and `sight_px = 0`, the boss's posts are
collapsed onto its spawn, and the fixture's health is put back every
frame. Without that, floor two's first arena frame was the LOST card over
a dead player: five traps, four crawlers and a boss that walked over and
stood on the camera.

### The sixth dated exception

`test_boss_room.gd` section A said *floor one has an arena and floors two
to four do not*, by name. It is a **rule** now — every floor that names
`boss_room_from` has an arch, weeds and minions; every floor that does
not has none of them; and **every floor with an arena is shallower than
every floor without**. The last clause did not exist before and could
not have: with one arena there was nothing to order. §9.0.19.

### What is NOT built, and what nobody has played

- **Floor two's sinking ground** (§7.4) — named in §9.0.14, §9.0.17 and
  again here, and still not built. Floor two is a harder arrangement of
  the hazards floor one has, plus a new verb.
- **Floors three and four** are still one room each.
- **CALDER no longer has the longest sight in the game.** §9.0.16 gave
  him 128 px as his whole character; floor two's boss now sees 180,
  because its volley reaches 160 and a boss cannot shoot further than it
  sees. All five of floor two's §9.0.16 numbers changed — the table and
  the reasoning are in §9.0.19. Re-earning CALDER's sightline belongs to
  floor three's own run.
- §9's per-floor music is still one loop.
- `boss_02.png` is now referenced by nothing; floor two's human form is
  still `boss_human_02.png`, so VASHTI comes home with her own face.
- **Nobody has played any of it.** Whether an enemy that shoots belongs
  in a game whose one defensive verb is a 0.300 s roll is the author's
  verdict in `TUNING.md`, and §9.0.17 already raised the same question
  from the player's side when the staff arrived.

**Where the suite stands:** 3194 assertions across 29 suites, 0 failures
— 1550 at 60 and 1644 more at 30 and 144. Sixteen mutations, fifteen
caught, one equivalent (swapping the melee and volley branches cannot
change anything, because the two bands are disjoint). `test_keyboard.gd`
prints no count and always has: it preloads `res://game/session.gd`, a
`walker-ninja` file that has never been in this repository.

---

## Run 15 — the approach and the arena · 2026-12-15

*每层一段普通的有若干小怪的地图之后进入boss房打boss，打完boss之后boss变回
npc，我们先拿第一层做，最后的boss是一个大号史莱姆，boss房间里要有杂草丛生
的感觉.*

**Floor one is now two places.** The approach — x 0 .. 1180, three
minions, three traps, three ledges, the chest — and the arena behind an
overgrown arch at x 1200, where a giant slime patrols between posts 1340
and 1500. **No room was widened**; the arena is carved out of the 1920 px
the room has always had, and no collision shape or camera limit moved.

| | |
|---|---|
| what a minion is | a `Guard` with `is_boss = false` — one tree, one tick, one class |
| what `is_boss` decides | **exactly two things**: `fell` vs `_purify()` at zero health, and whether `run.gd` / `key_drop.gd` watch you |
| what `bulk` scales | the **`Hurtbox` only**. The body box stays 10 × 28, which is what §9.0.15's jump audit was measured against |
| the trap it hides | `guard.tscn` points the body AND the hurtbox at **one `SubResource`** — duplicate before resizing or the body doubles too |
| the arch | **visual only**. The boss's patrol posts confine it; nothing collides |
| floors 2–4 | untouched — `minions: []`, `boss_room_from: 0` |

**Files.** `tools/make_slime_sprites.py` (new, writes `slime_boss.png`
32 × 28 and `slime_minion.png` 16 × 28, asserts `guard.png`'s SHA-256 is
unchanged); `guard.gd` (`signal fell`, `is_boss`, `bulk`,
`fit_hurtbox_to_bulk()`); `run.gd` and `key_drop.gd` (both now ask
`is_boss`); `floor_spec.gd` (`minions`, `boss_room_from`, `boss_bulk`, the
minion export group, `minion_posts()`, `has_boss_room()`,
`minions_in_the_arena()`); `floor_build.gd` (`_build_minions()`,
`_dress_a_minion()`); `floor_01.tres`; `main.tscn` (a `Minions` node with
three instances); `room_backdrop.gd` (`arch_rect()`, `weed_tufts()`,
`vine_drops()` — the **fifth** geometry extraction out of a `_draw`).

### Rerun these

```bash
./scripts/run-test.sh test_boss_room.gd 60      # 86 checks — also 30 and 144
./scripts/run-test.sh test_floors.gd 60         # 131 checks — also 30 and 144
./scripts/run-test.sh test_guard_bt.gd 60       # 53 checks, and the file must stay unedited
./scripts/run-test.sh test_floor_exit.gd 60     # 48 checks — the key still comes from the boss
./scripts/run-test.sh test_run_loop.gd 60
```

**`test_guard_bt.gd` is the one to watch.** It instantiates `main.tscn`,
`FloorBuild._ready()` applies floor one to it, and its fixture constant is
`CLEAR_X = 560.0`. The first arena draft put a trap at 560 and that suite
went 53 → four failures without being touched. **The layout moved, not the
suite** — the band x 500 .. 640 is deliberately empty and anything added
to floor one must keep it that way. `git diff --stat
godot/tests/test_guard_bt.gd` must print nothing.

### Look at it, do not only run it

```bash
godot --path godot --script res://tests/capture_boss_room.gd --quit-after 1200
```

`out/boss-room-approach.png` and `out/boss-room-arena.png`. **It holds the
camera 120 frames, not `capture_floors.gd`'s 24** -- the arena is 1324 px
from the spawn and the smoothed follow had covered 924 of them at 24, so
the first arena frame was a picture of the approach with the arch at the
edge of it. The vantage is 1520 rather than the boss's own 1400 for the
same kind of reason: the camera is aimed by standing the player somewhere,
and standing them on the boss hides the boss.

### The fifth dated exception

`test_floors.gd`'s `SHIPPED_*` constants hold floor one's new scene
values. The rule they encode — *floor one's spec reproduces the hand-built
scene exactly* — is unchanged and still asserted; only the numbers moved.
`CHANGE-BRIEF.md` §9.0.18 has the reasoning.

### Mutations

Twelve. **Eleven caught**, Q11 (the vines sharing the grass's seed)
knowingly unkilled — the check that claimed to catch it was not testing
its own sentence, and it was deleted rather than contrived. Q4 and Q5
survived the first pass because section H's fixture added the minion
before the boss, and **both finders walk a `pop_back` stack, so the LAST
child is reached first**. If you add a Guard to a hand-built test world,
the order of your `add_child` calls is load-bearing.

### Not played

Whether a giant slime reads as a boss, whether three minions is the right
number, and whether the arena feels like a different room are the author's
verdict in `TUNING.md`. **Floors two, three and four still have no arena**,
and floor two's sinking ground (§7.4) and §9's per-floor music are still
not built.

---

## Run 14c — the blacksmith has something to hand over · 2026-12-15

*1. 把跳跃键改到空格上去 2. 让玩家可以在铁匠处更换武器，可更换武器为现在的
这把剑以及一个法杖可以发射水平向前飞行的魔法弹.*

**Half one was already true.** `jump` has carried physical keycode 32
since A8, and `test_input_map.gd:122` records that the same question was
asked on 2026-11-18. W (87) and ↑ (4194320) are still on it. **Whether
they should go is unanswered** — the input bindings are on `CLAUDE.md`'s
*Out of scope* list and removing a key does not change the action count,
which is the one expectation an agent may edit. The question was put to
the author; nothing was changed.

**Half two is the whole run.** Two weapons, swapped by talking to the
blacksmith, saved, and carried onto the floor.

| | |
|---|---|
| the rule | **a weapon changes what a swing DOES, never the swing** — A7's clip, window, recovery and commitment are untouched |
| the sword | 40 px, lands the frame the window opens |
| the staff | a bolt at 180 px/s for 1.2 s — 216 px of reach that has to FLY there, and that a wall stops |
| how a staff is stopped from cutting | `Hitbox.collision_mask = 0` — **one property on one node**, which kills both damage paths at once |
| the one list | `WeaponRack` — the save validates against it, the blacksmith cycles it, the player is handed what comes out |

### What to rerun before changing anything

```
./scripts/run-test.sh test_weapon.gd 60        93 checks, 0 failures
./scripts/run-test.sh test_weapon.gd 30        93 / 0
./scripts/run-test.sh test_weapon.gd 144       93 / 0
./scripts/run-test.sh test_dialogue.gd 60      93 / 0   UNEDITED
./scripts/run-test.sh test_shrine.gd 60        81 / 0   UNEDITED
./scripts/run-test.sh test_save_rules.gd 60    24 / 0   UNEDITED
./scripts/run-test.sh test_swing_edges.gd 60   67 / 0   UNEDITED
./scripts/run-test.sh test_player_clips.gd 60  82 / 0   UNEDITED
./scripts/run-test.sh test_roll.gd 60          64 / 0   UNEDITED
./scripts/run-test.sh test_guard_bt.gd 60      53 / 0   UNEDITED
python tools/check_claude_refs.py              64 assertions, 0 problems
python tools/check_sword_reach.py              0 mismatches
git diff --stat godot/shaders/ scripts/run-test.sh    must print nothing
```

**Full sweep: 2615 assertions, 29 suites, 0 failures.** `CLAUDE.md` is at
119 lines; `tools/check_claude_refs.py` had two line references drift when
`player.gd` grew and both were corrected (`var health` 92 → 99,
`died.emit()` 426 → 536).

### Three things a reader should not have to rediscover

1. **The hand-over line goes LAST on purpose.** Putting it first made
   `test_dialogue.gd` section D red, which would have been the fifth dated
   exception. The line moved, not the assertion — and the swap itself is
   not delayed, because the player is holding the new weapon on the frame
   the box opens.
2. **A mutation survived the first pass and it is the useful one.**
   Dropping the rising-edge guard makes the staff fire on every frame the
   window is open — eight bolts per swing — and all 91 checks passed,
   because the two that could have seen it ran on the frame the first bolt
   appeared. The fix waits for the window to close. **A counter read at
   the first event looks exactly like a counter read at the last, to a
   test that does not wait.**
3. **Two exit warnings on a windowed `main.tscn` run are pre-existing.**
   4 ObjectDB leaks and 2 resources in use; measured on `HEAD` with every
   file of this revision reverted, identical counts.

### What is not done

1. **Nobody has played the staff.** It has been fired in a test. Whether a
   ranged option belongs in this game is a bigger verdict than usual: §9.0.16
   tuned four bosses against a 40 px blade, and VASHTI's 84 px/s closing
   speed is an answer to a question the staff stops asking.
2. **The merchant still sells nothing** and the swap is free, so gold still
   has nothing to spend it on.
3. **Floor two's sinking ground** (§7.4) and §9's per-floor music.
4. **The paperwork at §4 and §7 is still at zero. Due 2026-12-20: five
   days.** Export preset and its three commands, `GDD.md` into the repo
   with `:369` corrected, `LICENSE`, `PERFORMANCE.md`, A3's three
   unreferenced `.glb` files, two A10 films.

---

## Run 14b — four skins were not four enemies · 2026-12-14

*每层的怪要是不一样的.* The author was describing a gap, not asking for a
feature. Run 14 claimed four bosses and shipped one boss with four
sprites and four health bars: same speed, same sight, same reach, same
cooldown, same dwell.

### The field nobody read

`FloorSpec.guard_sight_px` was declared in run 14, filled in on all four
resources (72 / 64 / 128 / 88), and **read by nothing**. `floor_build.gd`
never looked. Three floors declared a sight range they did not have, and
82 checks passed because every one asked what the RESOURCE says.

**A test that reads the spec is testing the spec.** Section K asserts the
guard's own `move_speed`, `sight_px`, `strike_px`, `strike_cooldown` and
`dwell_seconds`, never the resource's.

### Run 14's argument against per-floor sight, reversed

It said the 12 px band was derived from the decision tick and the overlay
drew from constants. **The 12 px is derived from `Player.SPEED` and the
tick — the acquire radius appears nowhere in it** — so the band transfers
to any radius. The overlay was just reading a constant where it should
have read the instance.

`Guard.SIGHT_BAND` is named now and **no floor may name a release
radius**: one number per floor, the second derived. Section K asserts
that field's absence, which is the only way to assert a number stayed
derived.

### The four

| | OREN, guard | VASHTI, digger | CALDER, bellringer | ISOLDE, priest |
|---|---|---|---|---|
| speed | 56 | **84** | **40** | 56 |
| sight | 72 | 64 | **128** | 88 |
| reach | 16 | 14 | 16 | **28** |
| cooldown | 0.80 | **0.45** | **1.10** | 0.90 |
| dwell | 0.60 | **0.25** | **1.20** | 0.70 |

Every number is read off the predecessor's trade, and each is bounded by
something asserted: nobody outruns the player's 96 (§7.1 has one
defensive verb), nobody outranges the player's 40 px blade, and no
cooldown drops below 0.400 (`ROLL_SECONDS` 0.300 + `ROLL_COOLDOWN` 0.250
= 0.550, so below 0.400 the roll stops being an answer).

The behaviour tree, decision tick, strike window and stagger are
identical on all four. §1 is [decided] that the tree is the AI element;
four trees would be four things to prove.

### One number, two consumers

`strike_px` is both the decision threshold and the `Attack` box size.
`Guard.fit_attack_to_reach()` sizes the box from it and nothing else may.
Two things it had to be taught, both found by running it:

1. **Duplicate the shape first** — a `SubResource` in a `PackedScene` is
   shared by every instance of that scene.
2. **It owns `_attack_offset`** — `_face()` mirrors the box every physics
   frame from that cache, so moving the box without updating the cache
   lasts exactly one frame.

### A mutation survived and it was the same bug one layer in

Seven mutations, six caught (3, 4, 2, 3, 5, 1 — the sight-band one by
`test_guard_bt.gd`, which owns it). The survivor put the class constant
back in `_strike` in place of `strike_cooldown`. Green everywhere,
because every check asked what the value HOLDS and none asked how long
the guard WAITS.

Section K measures it now: own room, player pinned inside reach,
`Attack.monitoring` watched, floor two 0.45 s and floor four 0.90 s.
Caught, 2 checks.

**The measurement was wrong twice first**, and both are in the test's
comment: reusing section K's room gave 0.800 s for a boss holding 0.450
(the first window was a strike begun before the floor was applied), and
then no windows at all on floor four (the player had been beaten to death
by floor two and `_player_in_strike_range` answers false for a corpse).
Each measurement gets a fresh room.

### What was NOT touched

`test_guard_bt.gd` — **53 checks, 0 failures, unedited.** Every constant
it reads still holds floor one's value and it builds its guard directly,
not through a floor. Section K asserts floor one's boss is exactly what
`guard.tscn` ships, strike box reaching 17 included.

### For the next run

1. **97 → 130 checks in `test_floors.gd`.** Section K is the pattern:
   assert what the NODE ended up with, never what the resource says.
2. Four bosses fight differently in a test. **None has been played.**
   `TUNING.md` is where that verdict goes.
3. Still unbuilt: floor two's sinking ground (§7.4's "the ground is a
   timer") and §9's per-floor music.
4. **Paperwork at zero; due 2026-12-20.**

---

## Run 14a — floor two was unplayable, and the suite could not tell · 2026-12-14

The author launched run 14 and was stuck on floor two in thirty seconds:
the first ledge could not be jumped onto. **They were right and it was
worse than reported** — floor two had three such ledges, floor three one,
and floor four's three platforms were unreachable from anywhere.

A **wall** here is precise: *too high to jump onto and too low to walk
under*. Floor two's first was 44 px up (the jump reaches 39) with 20 px
of clearance beneath (the player is 28 px tall). No way past, either way.

### The real failure

`test_floors.gd` had **82 checks and all 82 passed.** They assert what the
room IS — palette, light, counts, positions, health, textures, names.
**None asked whether a player can cross it.** §9.0.14 had written the
exact warning one paragraph over, about the light, and nobody applied it
to the ground. Floor one was fine only because the author plays it.

### Four numbers nobody had measured

`godot/tests/audit_jump_reach.gd` — drives the real player, prints,
asserts nothing (the `audit_sight_boundary.gd` shape):

| | measured |
|---|---|
| highest ledge landed on | **39 px** (40 fails) |
| level gap cleared | **58 px** (60 fails) |
| gap while rising 28 px | **44 px** (46 fails) |
| gap while falling 40 px | **70 px** (72 fails) |

The apex arithmetic says 37.56. The body is a box whose feet catch a lip,
so the real answer is higher — and a budget built on the arithmetic would
have condemned a ledge the game can reach.

**The audit's first version was broken and is documented as such**: it
jumped 24 frames into the run-up, landed back on the ledge it left, and
reported a 10 px level gap for a 58 px jump. It jumps at the lip now.

### `MAX_STEP_UP` is 36, and the first answer was wrong

32 px was the first budget. **Section I went red on floor one** — the
middle ledge of `main.tscn` has been 36 px up since run 5 and the author
has played it every run since. A rule that condemns the one room with
evidence behind it is the wrong rule. 36 it is, with 3 px against the
measured 39; the 32–36 band is reported by `FloorSpec.tight_ledges()` and
failed by nothing.

### What was added

| | |
|---|---|
| `FloorSpec.unreachable_ledges()` | bounded fixed point over the ledges; nothing may be unstandable |
| `FloorSpec.blocking_ledges()` | not climbable from the floor AND not passable under = a wall |
| `FloorSpec.tight_ledges()` | the 32–36 band. A report, not a verdict |
| `test_floors.gd` section I | the rule, on all four floors, plus three deliberately broken specs so the rule cannot pass vacuously |
| `test_floors.gd` section J | **the player actually walks each ledge field** in `main.tscn`, traps parked, bounded at 720 frames |
| `audit_jump_reach.gd` | the four measurements |

Floors two, three and four's ledges were re-laid to the budgets.
**`floor_01.tres` was not touched** — section B still reproduces the
hand-built scene exactly.

### Watched failing first

Floor two's shipped ledges put back:

```
FAIL  FLOOR 2: EVERY LEDGE CAN BE STOOD ON   [stranded: [0, 1, 2, 3, 4]]
FAIL  floor 2: no ledge walls the room off   [walls: [0, 2, 4]]
FAIL  FLOOR 2: THE PLAYER GETS PAST ITS LEDGES   [from x 300 to x 343, wanted past 1448]
```

That third line is the author's thirty seconds. The ledge's west face is
at x 348.

**82 → 97 checks, 0 failures.**

### Section J was itself wrong at 144, on four floors that are fine

It was bounded in `process_frame`s. **`--fixed-fps 144` changes the render
rate; `physics_ticks_per_second` stays 60** — `measure_clocks.gd` has said
so since A6. At 144 the loop ran 2.4 times per physics step, saw the
player motionless on most of them, called it stuck and hammered jump. All
four floors red, none broken.

**A suite that MOVES something must tick on the clock that moves it.**
`_walk_to` awaits `physics_frame` and every bound in it is seconds
converted at the running rate. 30, 60 and 144 all green.

### For the next run

1. **Section J is the pattern to copy.** Any floor, hazard or room this
   project adds from here gets a check that a player can cross it, not
   only that it exists. This is the fourth fault in A10 found by a human
   playing rather than by the suite (§9.0.2, §9.0.10, §9.0.12, this).
2. `audit_jump_reach.gd` is slow (~3 min) and is **not** part of the
   sweep; run it when a jump constant or a ledge height changes.
3. Floors two to four have now been *traversed* by a test. They still
   have not been **played**. The feel is the author's verdict.
4. **Paperwork still at zero; due 2026-12-20.**

---

## Run 14 — four floors from one scene · 2026-12-14

The author played run 13b and said: *that is fine — now do the other
three floors.* `CHANGE-BRIEF.md` §9.0.11 had written that as three runs.
**It is one.** §9.0.14 records that the estimate was three times the
work, rather than letting the row quietly go.

### The one decision

**One scene, four resources.** `main.tscn` is a room *plus* `Run`,
`Progress`, `Overlay`, the HUD, three particle drivers, the hit stop, the
capture rig and the debug keys. Four copies of that scene is four places
to fix every one of them and three places to forget. So the floor became
an argument:

| New file | What it is |
|---|---|
| `godot/features/floor/floor_spec.gd` | `FloorSpec extends Resource` — palette, light direction, layout, boss tuning, key tint |
| `godot/features/floor/floor_01..04.tres` | the four floors |
| `godot/features/floor/floor_build.gd` | reads the save, picks one, applies it to the room |
| `godot/tests/test_floors.gd` | **82 checks** |
| `godot/tests/capture_floors.gd` | windowed; writes `out/floor-01..04.png` |
| `tools/make_boss_sprites.py` | six sprites: three monsters, three humans |

**Floor one's spec reproduces the hand-built scene exactly.** That is the
proof the change is harmless, and it is why **no test expectation moved
and no dated exception was needed** — the first run in five that cost
none.

### Which floor, and how it knows

`rescued.size()`. §3 gates every descent on the key from the floor above,
so the four are met in order and the number of people already home *is*
the floor you are on. No new save field; `shrine.gd` and `floor_build.gd`
ask the same file the same question.

`FloorBuild.save_path` empty = floor one. `main.gd` fills it — the fifth
"ships inert, one node switches it on" after `Progress.save_path`,
`Overlay.pauses_on_end`, `CombatFeedback.hit_stop_frames` and
`ShrineBoot`. It is **one node, not a builder plus a boot**: §9.0.10's
crash was exactly that pair, and children get `_ready` before parents.

### What the four floors are

| | 1 Flooded | 2 Lava | 3 Ruined church | 4 Temple |
|---|---|---|---|---|
| light | above | below | raking | front wash |
| ledges | 3 | 5 | **7, to y 104** | 3 wide |
| traps | 3 | 5 | 4 | 4 |
| boss health | 3 | 4 | 4 | **6** |
| torches | 8 | none | none | none |
| lip breaks at traps | yes | yes | yes | **no** |

Three new draw paths in `room_backdrop.gd`: `_draw_from_below` (16 bands,
basalt seams every 192 px), `_draw_raking` (4 slanted shafts, **behind**
the arches), `_draw_front_wash` (even wash, pillars every 160 px). Floor
one's constants are untouched, which is why A5/A6's eight measured
contrast predictions still hold.

### Mutation testing — nine, three survived the first pass

Six caught at once: `_choose` always floor one (4), ledges capped at three
(1), the boss never dressed (4), `run.predecessor_index` never written (1),
the palette never painted (1), and `lip_gaps` not filtering parked spares
(1).

Three survived, each naming a real hole:

1. **spare traps freed instead of parked** — section H only looks up
   `SpikeTrap1..3` and those are never the spares. Three checks added.
2. **the door never moved** — all four floors put the door at x 1860, so
   nothing could tell `door_x` being read from being ignored. A duplicated
   spec with the door at 960 was added.
3. **the lit lip ignoring `lip_breaks_at_traps`** — the flag was pinned;
   its only consumer is inside `_draw`, and a dummy renderer draws nothing.

The third produced `RoomBackdrop.lip_gaps()`, the **fourth geometry
decision lifted out of a `_draw`** in this project after `pip_rect`,
`row_rect` and `sight_radius`. **It found a bug on its first run:** parked
spare traps were being reported as breaks in the torchlight. `_draw`
clamped them away, so the frame was always right and the statement was
not. Fixed at the source — a trap outside the room breaks no light.

74 checks → **82, 0 failures, all nine caught**.

### What was run

| | |
|---|---|
| full sweep, `ls godot/tests/*.gd`, 60 fps | **1252 assertions, 28 suites, 0 failures** |
| 30 and 144 | the two trap suites + `step_dust_state`, `floor_exit`, `roll`, `chest`, `shrine`, `dialogue`, **`floors`** — **904 assertions, 0 failures** |
| `python -I tools/make_boss_sprites.py` | six PNGs; all three monsters ink 3..12, humans 4..11, every foot on row 27, four different human pictures |
| `tools/check_claude_refs.py` | see below |
| `tools/check_sword_reach.py` | 0 mismatches |
| `git diff --stat godot/shaders/ scripts/run-test.sh` | empty |
| windowed launch | clean, Forward+ |
| `capture_floors.gd`, windowed | `out/floor-01..04.png`, all four looked at |

`test_floors.gd` is **not rate-sensitive** — identical counts at 30, 60 and
144 — but it instantiates `main.tscn` and lets bodies settle under gravity,
so it joins the rate list rather than being assumed safe.

### What is NOT built, stated plainly

- **Floor two's sinking ground.** §7.4 gives floor two *"the ground is a
  timer"*. Floor two is a harder arrangement of floor one's hazards with
  its own light and palette. The mechanic does not exist.
- **Per-floor music.** §9's voice-per-rescue does not exist either.
- **Nobody has played floors two, three or four.** The four were
  photographed and each took its own light direction, which is not the
  same as a player being able to tell them apart. The verdict is the
  author's, in `TUNING.md`.

### What the next run should know

1. **Rerun every suite in the table above.** `test_floors.gd` is the new
   one; the other 27 were all passing unedited when this run ended.
2. `Shrine.FACES` holds **four** textures now. A fifth floor would need a
   fifth face, a fifth spec, and `SPECS` grown — `_choose` clamps with
   `mini(rescued.size(), SPECS.size() - 1)`, so it will not run off the
   end, it will just stop deepening.
3. `test_guard_bt.gd` prints one `Can't change this state while flushing
   queries` error. **It is pre-existing** — proved this run by running the
   suite with the `FloorBuild` line removed from `main.tscn` and with it
   present; the error count was 1 both times.
4. **The paperwork is at zero and the assignment is due 2026-12-20.**
   `CHANGE-BRIEF.md` §4 and §7: the export preset and its three commands,
   `GDD.md` into the repository with `:369`'s renderer row corrected,
   `LICENSE`, `PERFORMANCE.md`, A3's three unreferenced `.glb` files, and
   the two A10 films. **Six days.**

---

## Run 13 — the Shrine talks back · 2026-12-11

The author asked for two things in one sentence: *the people in the
Shrine have to be able to talk, and we are doing four floors, not one.*
This run is the first half. The second is runs 14 to 16 and is the larger
piece of work by a wide margin — see **What is left**, which quotes the
design document's own opinion about it.

### What the document actually asks for here

§7.3 is **[decided]** and it is the author's own option C: the hub NPCs
are worth *"a small service plus dialogue, **with the weight on the
dialogue**"*. §4 lists *"Dialogue box for hub NPCs"* as [proposal]. And
§7.2's input table has been [decided] since before run 11:

> "Interact: open chest, **talk to NPC**, use the floor door."

So this run added **no input binding**. `interact` has been on E since
`CHANGE-BRIEF.md` §9.0.9, and the middle clause of that table is the one
that had nothing behind it.

### The one rule the dialogue is written to

**A line may react to WHO is home. No line may report HOW MANY.**

§2 is [decided] twice over — *"two progress bars and only one of them is
in the UI… the invisible one is how many people are standing in the room
you come home to"* — and run 12 kept it by refusing to add a label. The
way to break it now is not a label. It is the goddess helpfully saying
*"three of them are still down there"*, which turns the room back into a
counter with extra steps.

So the goddess notices **Oren** by name, the blacksmith notices **the
sword he made**, and nobody tallies. `test_dialogue.gd` section A asserts
the mechanical half: it asks all seven speakers what they say in **all
sixteen possible roster states** — 266 lines of dialogue — and fails if
**any one of them contains a digit**. Section H runs the same scan over
every `Label` in the hall while each conversation is actually open, 132
label readings deep.

The one number a line may state is the story's own premise — four went
down — because that never changes and so reports nothing about progress.
The distinction is written into `dialogue_lines.gd`'s header.

### The blacksmith and the merchant say the thing run 12 admitted

§9.0.10 recorded honestly that the two shopkeepers *"stand in the room
and sell nothing"*. The services are still not built. They now say so
themselves, in fiction rather than in a release note: the forge went cold
the night the last of them went down, and the merchant's shelves are
bare and he will not pretend otherwise. An empty shop the game explains
is a cold forge; an empty shop the game ignores is a missing feature.

### Precedence: one key, three meanings

`shrine.gd._physics_process` decides, because the order is a property of
the room and not of any node that could claim it:

1. an open conversation swallows the key, **always**;
2. otherwise somebody in reach is talked to;
3. otherwise the stair is used.

Rule 1 is the one that matters. Without it, reading the last line of a
script while standing on the stair would close the box **and** load the
floor on the same frame. Nobody can stand in both today — they are 244 px
apart — so section E **moves the stair onto the blacksmith** and asserts
the order anyway.

And `ui_cancel` inside a conversation ends the conversation instead of
quitting to the title. A player who presses ESC to dismiss a dialogue box
and lands on the title screen has lost their run to a reflex every game
they have played taught them.

### One roster, two readouts

`Shrine._dress()` already chose each reserved place's sprite from
`rescued`. It now sets that place's `Talker.enabled` in the same loop,
from the same read. Two reads of the roster in two functions is how an
outline starts talking.

### Where the box lives, and why there is still no `CanvasLayer`

§8 nails the hall's camera down at (320, 180) in a 640 × 360 viewport, so
hall coordinates and screen coordinates are the same numbers and a box
placed in the world is a box placed on the screen. `test_shrine.gd`
section E counts `CanvasLayer`s in the hall and expects **zero**; the box
keeps that true rather than asking for the assertion to be relaxed.
`ExitHint` moved from the bottom-left to the top-left to get out from
under it.

### Seven mutations, seven caught

| Mutation | Caught by |
|---|---|
| the goddess ignores the roster | 1 check (B) |
| a ghost's reach works anyway | 2 checks (F) |
| `_dress()` switches every place on | 4 checks (F) |
| an open box does not swallow the key | 2 checks (E) |
| ESC always quits to the title | 1 check (E) |
| `close()` leaves the last line in the labels | 1 check (C) |
| `advance()` clamps instead of closing | 7 checks (C, H) |

**The seventh hung the suite before it failed it.** Section H walked a
conversation with `while dialogue().is_open()`, and a box that never
closes spins there until `scripts/run-test.sh` kills it at the timeout —
which prints no check count at all, so the run reads as infrastructure
trouble rather than as a caught bug. That is worse than run 11's M1,
which at least crashed. The loop is bounded now and the bound is a check:
*"blacksmith stops talking when the script runs out [32 advances and
still open]"*.

### Four names that are not the author's

`DialogueLines.PREDECESSOR_NAMES` is `["OREN", "VASHTI", "CALDER",
"ISOLDE"]` and **the design document names nobody** — §6 says only "a
named predecessor", and §7.4's floor table names themes, not people.
Four blanks read worse than four placeholders, so there are placeholders,
flagged **[proposal]** in the file, in one array. Changing them is
editing that constant and nothing else. The same flag is on every word
the four of them say.

### Tests

```bash
./scripts/run-test.sh test_dialogue.gd 60     # 80 checks, 0 failures
./scripts/run-test.sh test_dialogue.gd 30
./scripts/run-test.sh test_dialogue.gd 144
./scripts/run-test.sh test_shrine.gd 60       # 81 checks (was 71) 0 failures
./scripts/run-test.sh test_menu.gd 60         # 22 checks, 0 failures
```

`test_shrine.gd` went from 71 checks to 81 **without being edited**: its
section E emits one check per `Label` in the hall, and the hall now has
ten more labels. All ten pass, which is the no-digit rule holding at rest.

Windowed, because §9.0.10's lesson says every "ships inert" node is
launched in a window before it is called done:

```bash
godot --path godot --quit-after 240 res://features/shrine/shrine.tscn
godot --path godot --script res://tests/capture_dialogue.gd --quit-after 900
```

The capture driver writes `out/dialogue-{blacksmith,goddess,oren}.png`.
It must run windowed and it uses a **deliberately deleted** roster path,
never an empty one — an empty `save_path` is the one case `shrine_boot.gd`
steps in and hands over the player's real save, which is how run 12's
"after" frame photographed the wrong hall.

### 13a — the author played it and two things were wrong · 2026-12-11

**One was not a bug.** Floor one's man was already standing in the hall
on launch, and the dialogue was already the after-the-rescue version. The
save file says why:

```json
{ "best_guard_clear_s": 14.93, "rescued": [0], "written_at": "2026-12-11T03:54:32" }
```

The author cleared floor one at 03:54 that morning. `progress.gd:90`
returns unless the run's state is `CLEARED`, so nothing writes a rescue
by accident; the hall was reading a true roster. **The first-visit hall
is only reachable from a save with no roster in it**, which is why
`capture_dialogue.gd` photographs a deliberately deleted path and never
an empty one.

**The other was.** The empty-hall script was not an introduction. Three
strangers opened with their own problems and the game never said what the
miasma was, who the four were, or why hitting a boss counts as a rescue.
Rewritten:

| Roster | What the three residents say |
|---|---|
| nobody home | **they introduce themselves and the game.** The goddess: what she is, what the miasma does, the four who went down, that she cannot follow and can only catch you, and that purifying them is the rescue. The blacksmith: he armed all four, which is why the rack is empty. The merchant: gold is earned below and spent here, and his shelves are bare |
| one deep | each of them reacts to **Oren** |
| two deep | to **Vashti** |
| three deep | to **Calder** |
| four deep | to **Isolde**, and the hall is full |

**The script is keyed on the DEEPEST rescue, not on the set and not on
the size.** §3's flow chart gates every descent on the key from the floor
above, so the four arrive in floor order and the deepest index in the
roster *is* the most recent arrival. The roster on disk is a sorted set
with no arrival order in it, so depth is the only thing that can be
asked — and it happens to be the right thing. `DialogueLines.newest_home()`
is that one number, and section B asserts
`lines_for(goddess, [2]) == lines_for(goddess, [0,1,2])`, so the rule is
a rule rather than an accident of which rosters got tried.

Section B is rewritten around it: all three residents must have **five
distinct conversations**, the goddess's first must be her longest and
must contain "miasma", "four floors" and "catch you when you die", the
blacksmith's first must name all four by name, and each arrival must put
that person's name in the goddess's mouth. **93 checks, 0 failures at 30,
60 and 144.** `test_shrine.gd` 81/0 and `test_menu.gd` 22/0, unedited.

The box grew four pixels and its text area grew eight, because the
longest line is now 114 characters and the old box had room for two
rendered lines with nothing to spare.

### 13b — two doors on the title screen · 2026-12-11

**CONTINUE / NEW GAME / QUIT.** CONTINUE is the old START renamed. NEW
GAME asks once in place -- the button becomes **ERASE THE HALL?** -- then
empties the roster and opens the hall.

**The save layer had no door that removes.** `save_rescued` merges and
never removes, which is right for its one caller: §7.5 is [decided] that
"purified bosses stay purified", so `Progress.record_rescue()` must not
be able to lose somebody. That is a rule about dying, not about starting
over. `SaveFile.erase_rescued()` is the second door, kept separate rather
than made a flag on the first, because a caller who passes the wrong
boolean to `save_rescued` silently deletes a playthrough.

**The best clear survives a new game**, and the confirmation says so:
*"the hall empties. your best clear is kept."* §3 makes the best time the
one persisted value and it is a record; §2 is [decided] that the hall is
the progress. And rule 1 still holds outbound -- NEW GAME on a file from
a newer build erases nothing and says why.

**Which button starts focused is the save's answer**: CONTINUE when there
is something to continue, NEW GAME when the file is untouched. A title
screen that opens with CONTINUE focused and nothing to continue teaches
the player that the top button is the safe one.

**The menu's `save_path` is a variable now.** Until this run that scene
only ever read the save. One button on it can erase a roster, so §3 rule
5 stopped being a formality. It defaults to the real file rather than to
empty -- unlike `Progress` and `Shrine` it has nobody above it to hand it
a path.

**Fourth dated exception, `CHANGE-BRIEF.md` §9.0.13.** `test_menu.gd`
section A asserted a two-button menu. Nothing was deleted: the focus
assertion became two (the ring down, the ring up) plus a second case for
the empty save, section D's list went from two buttons to three, and
section E is new. **45 checks, 0 failures**, from 22.

**One thing the suite found about itself:** `Input.parse_input_event` did
not reach the menu's `_unhandled_input` inside a `SceneTree` script;
`viewport.push_input` with an `InputEventAction` did. Both work in a real
game. The note is in the test beside the line that needs it.

**The author's own save** was edited by hand at their instruction:
`rescued` `[0]` -> `[]`, `best_guard_clear_s` left at 14.93. A backup of
the original is not in the repository.

```bash
./scripts/run-test.sh test_menu.gd 60          # 45 checks, 0 failures
./scripts/run-test.sh test_save_rules.gd 60    # 24 checks, 0 failures
godot --path godot --script res://tests/capture_menu.gd --quit-after 900
```

`capture_menu.gd` writes `out/menu-{continue,new-game}.png`, windowed
only, from a save path of its own -- more sharply than the other capture
drivers, since the button being photographed erases a roster.

### What is left

**The four floors.** The author's instruction was "we are doing four
floors, not one", and that is their call to make. The design document's
own §7.4 paragraph is quoted here once so it is on the record and not
re-argued every run:

> "Four floors with distinct tilesets and four two-form bosses is the
> largest part of this design by a wide margin. If the schedule
> compresses, **the correct cut is floor count, not floor quality** — two
> finished floors with two rescued predecessors tell the same story as
> four and leave the hub mechanic intact. [proposal]"

The plan is three runs, each of which is shippable on its own so that
stopping early stops somewhere whole:

| Run | What |
|---|---|
| 14 | the floor becomes data — one scene plus a per-floor spec; floor one must come out byte-identical in behaviour, proved by the existing suites |
| 15 | floors two, three and four: §7.4's palettes and light directions, their hazards, their bosses and their keys |
| 16 | the descent gate (§3's flow chart: *"requires the key from the floor above; floor 1 needs no key"*), four purified-human sprites to fill `Shrine.FACES`' three nulls, and the roster able to reach four |

**`Shrine.FACES` still holds one texture and three nulls**, so the hall
still shows 1 of 4 and not 1 of 1. Three of the four reserved places have
a voice written and no body to put it in.

And the paperwork §4 and §7 of `CHANGE-BRIEF.md` describe is still
untouched: the export preset and its three commands, `GDD.md` into the
repository with `:369`'s renderer row corrected, `LICENSE`,
`PERFORMANCE.md`, A3's three unreferenced `.glb` files, and the two A10
films. **Nine days.**

---

## Run 12 — the Shrine: the room the game is about · 2026-11-29

Runs 9, 10 and 11 built the floor's ending, the roll and the chest. This
is the last item on the design document's floor-one list, and it is the
one the document is least ambiguous about:

> §2, [decided]: "the game has two progress bars and only one of them is
> in the UI. The visible one is floors cleared. **The invisible one is how
> many people are standing in the room you come home to.**"
>
> §7.1: "The Shrine starts with three people and four grey outlines...
> **The player is playing to walk back into a room that has changed.**"
>
> §8: "The hall is drawn from **one fixed camera position that never
> changes for the whole game**, so the only thing that differs between
> visits is the number of people standing in it."

### The flow changed, which it had to

`menu → floor → menu` became `menu → hall → floor → hall`. The document's
flow chart has exactly one arrow out of the title screen and it goes to
the hub; going straight to the floor skipped the room the game is about.

| | Before | After |
|---|---|---|
| `menu.gd` START | `main.tscn` | `shrine.tscn` |
| cleared card | TRY AGAIN / QUIT TO MENU | **TO THE SHRINE** / QUIT TO MENU |
| lost card | TRY AGAIN / QUIT TO MENU | TRY AGAIN / **TO THE SHRINE** |

A cleared floor offering "TRY AGAIN" was the card arguing with the game.
The flow chart gives each ending its own arrow — "player dies → soul
returns to the Shrine, all gold lost, floor resets" and "boss purified →
... → player returns to the Shrine; the hall has one more person" — so
LOST keeps the retry and offers the hall underneath it.

### The files

| File | What |
|---|---|
| `tools/make_shrine_sprites.py` | **new.** goddess, blacksmith, merchant, outline, altar — all asserted onto the same floor row |
| `godot/features/shrine/shrine.gd` / `.tscn` | **new.** The hall: fixed camera, three people, four places, a stair |
| `godot/features/shrine/shrine_boot.gd` | **new.** Hands the hall its save path in a windowed run, and only if nobody already has |
| `godot/features/save/save_file.gd` | `rescued`, additive, version unmoved; `save_rescued()` beside `save_best()` |
| `godot/features/save/progress.gd` | `record_rescue()`, same two guards as `record_clear()` |
| `godot/features/run/run.gd` | `@export predecessor_index` — which of the four this floor's boss is |
| `godot/features/ui/overlay.gd` | `to_shrine()`, and `_doors_for()` so the two endings stop offering the same two doors |
| `godot/game/menu.gd` | START opens the hall |
| `godot/tests/capture_shrine.gd` | **new.** §8's own before/after figure, taken from the running game |

### The version did NOT move, and that is the decision in this run

`rescued` is an **additive optional field at version 1**. A file written
before it existed has no key, which reads as "nobody is home" and is true.
A build written before it existed reads the key and ignores it, because it
only ever asked for `version` and `best_guard_clear_s`.

Bumping to version 2 would have turned rule 1 against this game's own
save: every older build would see a NEWER file and refuse to write, for a
field that costs nothing to miss. Section H asserts the whole thing —
including that a pre-roster save still loads, with its best intact.

The cost is that **two writers must not wipe each other**, so there is one
private `_write()` and two public doors that each preserve the other's
field. A second payload literal elsewhere in that file is how a field gets
dropped on a Tuesday.

### Two bugs that only existed in a window

Both were found by actually launching the game, and **neither was visible
to any of the 71 headless checks** — because `shrine_boot.gd` returns
early when headless, which is the line that makes the hall testable.

1. **`ShrineBoot` called `shrine.reload()`.** Children get `_ready` before
   their parent, so it ran before the hall's `@onready` references to
   `Places`, `Stair` and `Prompt` existed, and walked into a null. Green
   suite, game crashes on launch. Setting the path is enough: the hall's
   own `_ready` runs next and reads it — which is also exactly the order
   `test_shrine.gd` builds every hall in.
2. **`ShrineBoot` overwrote an injected path.** `capture_shrine.gd` runs
   windowed on purpose and hands the hall a roster of its own; boot
   replaced it with the player's real save, so the "after" frame of the
   document's before/after figure quietly photographed the author's save
   and came out identical to the "before". Inert by default means inert
   for anyone holding the switch, not just for tests.

The lesson is one line long and it belongs here: **the guard that makes a
feature testable is also the guard that hides it from the tests.**

### Mutation testing: seven breaks, six caught, one survived

| Mutation | Result |
|---|---|
| every place shows a person | 2 checks (B, C) |
| every place stays a ghost | 2 checks (C) |
| `save_best` drops the roster | 7 checks (C, H) |
| no best written as `-1.0` instead of `null` | 8 checks (C, H) |
| the stair is everywhere | 2 checks (G) |
| an out-of-range predecessor is ignored | 1 check (H) |
| **an unreadable save is trusted** | **SURVIVED** |

The survivor is honest and it is the same shape as run 10's: the guard is
**over-determined**. `shrine.gd` discards the roster unless the status is
OK, and every failing `Result` already carries an empty roster, so the
hall is empty either way. Rather than contrive an assertion, the CONTRACT
the guard leans on is pinned instead — five checks that no failing read
(newer, negative best, unparseable, versionless, missing) ever hands back
a roster. Break that and the guard starts mattering, and those five go red
first. Written into the test's own comment.

### What the hall does not have

- **No blacksmith or merchant service.** Both stand in the room, because
  §7.1 is explicit that it starts with *three people*, and the four empty
  places only read as empty next to occupied ones. Neither sells anything:
  gold exists (run 11) and the Shrine is where §7.2 says it is spent, and
  that half is not built.
- **No dialogue.** §4 lists a dialogue box for hub NPCs as [proposal].
- **No music that gains a voice per rescue** (§9).
- **The purified man does not walk there.** §6 says he "walks up to the
  Shrine to wait"; here he stands where he fell and is in the hall on your
  next visit. The walk is not animated.
- **Three of the four places can never fill**, because three of the four
  bosses are not built. `Shrine.FACES` has one texture and three nulls,
  and a null keeps the ghost — which is correct, and is why the hall shows
  1 of 4 rather than 1 of 1.

### Tests to rerun before changing anything

```bash
./scripts/run-test.sh test_shrine.gd 60     # 71 checks; also 30 and 144
./scripts/run-test.sh test_menu.gd 60       # 22 — the end card moved
./scripts/run-test.sh test_save_rules.gd 60 # 24 — unedited, and still green
./scripts/run-test.sh test_run_loop.gd 60   # 16
./scripts/run-test.sh test_chest.gd 60      # 64; also 30 and 144
python -I tools/make_shrine_sprites.py      # redraws and re-asserts the art
python -I tools/check_claude_refs.py        # 64 assertions, 0 problems
```

And, because this run proved it is not optional, **a windowed launch**:

```bash
"../Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64.exe" --path godot --quit-after 200
"../Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64.exe" --path godot --script res://tests/capture_shrine.gd --quit-after 600
```

Full sweep at the end of this run: **1682 assertions over 40 runs, 0
failures** — 1044 across 26 suites at 60, plus 638 from the seven
rate-swept suites at 30 and 144. Still red and all pre-existing, unchanged
since run 9: `test_keyboard.gd` (preloads a walker-ninja file),
`capture_particles.gd` and `capture_shader.gd` ("resources still in use at
exit"), `gpu_cost_effects.gd` and `capture_shrine.gd` (both refuse
headless on purpose), `route_driver.gd` (not a SceneTree script).

### What the design document asks for on floor one, and does not have

**Nothing.** Rows 9 to 15 of `CHANGE-BRIEF.md` §5's ledger are delivered.
What is left on the document's list belongs to floors two, three and four,
to the services the Shrine would sell, and to §9's music. The paperwork
the author deferred — the export preset, `GDD.md` into the repository,
`LICENSE`, `PERFORMANCE.md`, the two films — is still waiting, and is
now the next thing.

---

## Run 11 — the chest, and the second ledger reason that was false · 2026-11-29

Run 9 gave the floor an ending; run 10 gave the player a way out of a hit.
This run is the treasure room the design document puts between them: §7.4
lays a floor out as "a hand-built sequence of combat rooms, one treasure
room, and a boss arena behind a locked door", and this floor had the
combat and the boss and nothing in between.

### The ledger said this was dropped, and the reason was backwards

`CHANGE-BRIEF.md` §5 row 13 reads:

> | 13 | A chest that ejects | **dropped** | no inventory exists to eject into |

The design document says the opposite twice, both [decided]:

> §4: "Contents eject automatically on open -- **the player never opens a
> menu to take them.**"
>
> §7.2: "Chests open on interact and spit their contents out as **physical
> objects the player walks over. No inventory screen interrupts a run.**"

**The absence of an inventory is the feature.** A chest ejects into the
ROOM. There is no array of held items anywhere in `features/chest/`, and
what the player ends up with is `Run.gold` and `Player.health` -- two
numbers that already existed. This is the second ledger row in two runs
whose stated reason did not survive being read (row 9's was checked and
falsified in §9.0.8); both are recorded in §9.0.9 rather than quietly
corrected.

### The files

| File | What |
|---|---|
| `godot/features/pickup/pickup.gd` | **new.** The arc, the bob, the landing clamp and the overlap poll -- `floor_key.gd` from run 9, with the key taken out |
| `godot/features/exit/floor_key.gd` | now `extends Pickup`, and what is left is a doc comment. That is the correct size for it |
| `godot/features/chest/chest.gd` / `.tscn` | **new.** Three states, the interact gate, the fan, and the broker that applies what was taken |
| `godot/features/chest/loot.gd` + `coin.tscn` / `flask.tscn` | **new.** A `Pickup` that knows what it is worth and nothing about who wants it |
| `tools/make_chest_sprites.py` | **new.** `chest_closed`, `chest_open`, `coin`, `flask`, each asserted |
| `godot/features/run/run.gd` | `gold`, `add_gold()`, `gold_changed`; `restart()` zeroes it |
| `godot/features/player/player.gd` | `heal()`, clamped at `MAX_HEALTH` |
| `godot/features/ui/hud.gd` / `.tscn` | a `GOLD` line, blank until the first coin |
| `godot/project.godot` | `interact` on **E** |

### The extraction, and the thing that proves it was behaviour-preserving

`Pickup` was lifted out of `floor_key.gd` rather than copied beside it.
The proof that it changed nothing is not an argument: **`test_floor_exit.gd`
is 48 checks and all 48 still pass, with the file untouched.** That suite
reads `key.landed`, `key.rest_y`, `FloorKey.take()` and `key.taken`, and
every one of those names now lives in the base class.

### Three states, two pictures

`CLOSED`, `OPENING`, `OPEN` are the document's own names. The lid changes
at the **start** of `OPENING`; the contents come out at the **end** of it.
So `OPENING` is the beat where the chest is open and still full, which is
the only moment the player is looking at it, and a third sprite would be a
picture of a lid at an angle nobody sees for twelve frames.

`OPENING_SECONDS` is **0.200 and it is chosen, not derived** -- said out
loud in the code, because four of the five constants added in run 10 were
derived and a reader is entitled to know which kind this is. Two bounds
fix it: long enough that the lid changing is seen rather than missed, and
shorter than `ROLL_SECONDS` 0.300 so that opening a chest is never a
bigger commitment than the game's one defensive move.

### What the test found that an argument would not have

Section F stood the player 20 px from the chest -- where a player who just
opened it actually stands -- and **one coin never landed.** It was taken
at (1101, 169): in the air, over the player's head, on the way down.

That is correct. `pickup.gd` polls `get_overlapping_bodies()` every
physics frame instead of waiting for `body_entered`, and run 9's comment
says why -- a key spawning *under* the player has no transition to fire
on. Catching a coin in flight is the same property seen from the other
side. So the section was split: part one clears the drop zone and measures
the landing, **part two puts the player back and asserts the catch on
purpose**, and the whole thing is written up in the section's own header
rather than fixed silently.

### Mutation testing: five breaks, five caught

| Mutation | Caught by |
|---|---|
| the chest opens empty | 6 checks across D, F, G, H |
| no `OPENING` beat -- contents eject on the same frame | 4 checks, all in D |
| `open()` forgets it already opened | 2 checks in E |
| reach is never checked -- interact works from anywhere | 2 checks in C |
| `heal` is not clamped to `MAX_HEALTH` | 1 check in H |

The first mutation also **crashed** the suite at section I instead of
failing it, which is worse than a red check: a suite that stops has
stopped checking everything after it. Section I now guards the null and
fails cleanly. That is a finding about this test, not about the chest.

### Two decisions written down because nobody would have asked

- **A flask taken at full health is spent.** §7.2 is [decided] that there
  is no inventory, so there is nowhere to put an unused one back. The two
  available designs are "it heals nothing" and "it cannot be picked up",
  and the second leaves an object lying in the room the player can never
  clear. Asserted in section H, so it is a decision rather than an
  accident.
- **Gold has nothing to spend it on.** §7.2 makes gold one of three
  resources and says it "is only earned in the dungeon and only spent in
  the Shrine". The Shrine does not exist, so this is the earning half of a
  loop whose other half is not built. `restart()` zeroes it, which is §10's
  own rule -- "Death handler -- zeroes gold, keeps everything else."

### The roll's side effect showed up again, in a second place

`chest.gd`'s `player_in_reach()` carries the note: **a rolling player
cannot open a chest**, because the roll's i-frames are `collision_layer =
0` and a rolling player is in nobody's overlap list, this `Sense` area
included. §9.0.8 named the first instance (a trap's `DetectArea`); this is
the second. Nobody wrote either rule. They fall out of the one mechanism
§10 of the document asked for.

### Tests to rerun before changing anything

```bash
./scripts/run-test.sh test_chest.gd 60      # 64 checks; also 30 and 144
./scripts/run-test.sh test_floor_exit.gd 60 # 48 — the extraction's proof
./scripts/run-test.sh test_input_map.gd 60  # 31 checks, seven actions now
./scripts/run-test.sh test_roll.gd 60       # 64; also 30 and 144
python -I tools/check_claude_refs.py        # 64 assertions, 0 problems
python -I tools/check_sword_reach.py        # 0 mismatches
python -I tools/make_chest_sprites.py       # redraws and re-asserts the art
```

Full sweep at the end of this run: **1468 assertions over 37 runs, 0
failures** -- 972 across 25 suites at 60, plus 496 from the six rate-swept
suites at 30 and 144. Still red and all pre-existing, unchanged since run
9: `test_keyboard.gd` (preloads a walker-ninja file), `capture_particles.gd`
and `capture_shader.gd` ("resources still in use at exit"),
`gpu_cost_effects.gd` (refuses headless on purpose), `route_driver.gd` (not
a SceneTree script).

### What the design document still asks for and does not have

The **shrine with the goddess and the four outlines** (§4, ledger rows 14
and 15). The purified man still stands where he fell, because there is
still nowhere for him to walk to. That is now the last unbuilt thing on
the document's floor-one list.

---

## Run 10 — the roll, and the i-frame window that is one property · 2026-11-29

Run 9 gave the floor an ending. This run gives the player the one verb the
design document calls the whole defensive game: **"§7.6 — the i-frame
window is the whole defensive game"**, and **"§7.4 — floor 1 teaches the
roll."** Before this run the guard could hit you and you had two answers:
back off, or take it. Nothing in the game said *I got out of the way.*

### The brief said this was dropped, and the brief's reason was false

`CHANGE-BRIEF.md` §5 ledger row 9 dropped the roll, giving as the reason
*"a new player state invalidates `test_swing_edges.gd`'s 60 checks"*. §8
then said row 9 "is a design call rather than a time call" and the author
may move it. The author moved it.

**The stated reason did not survive contact.** With `ROLL` added to the
state machine, `test_swing_edges.gd` is **67 checks and all 67 pass** --
it was 60 when the row was written and it had grown by seven in §9.0.2,
which the ledger never caught up with. `test_player_states.gd` 26/0 and
`test_player_clips.gd` 82/0 as well. A prediction in a brief is still a
prediction; this one was checked and it was wrong.

### The five constants, each derived rather than dialled

| Constant | Value | Where it comes from |
|---|---|---|
| `ROLL_SECONDS` | 0.300 | 18 physics frames at 60 -- the same count as the swing clip's 18 drawn frames |
| `IFRAME_FROM` / `IFRAME_TO` | 0.050 / 0.250 | the 0.200 s between them is **exactly twice `Guard.STRIKE_ACTIVE`**, so a roll started on the wrong frame still clears one whole strike |
| `ROLL_SPEED` | 168.0 | 1.75 x `SPEED`, so one roll covers 50.4 px -- longer than the guard's 40 px reach |
| `ROLL_COOLDOWN` | 0.250 | roll plus wait is 92 px/s against `SPEED` 96: **rolling everywhere is slower than walking** |

### The i-frames are `collision_layer`, and that is the whole mechanism

The design document, §10:

> *Hitbox / hurtbox layers -- attacker and victim never share a collision
> layer, so i-frames are one property on one node and not a special case
> written into every enemy.*

So `invulnerable` is a computed property with no stored copy, and
`_apply_invulnerability()` writes `collision_layer = 0 if invulnerable
else _base_layer`, with `_base_layer` **read from the scene in `_ready`**
rather than written as a literal 2 in two places.

`take_damage` deliberately does **not** also check `invulnerable`. Two
mechanisms for one rule means a broken one hides behind the other; with
one, `test_roll.gd` section E's synthetic attacker -- a bare `Area2D` on
layer 0 mask 2 that has never heard of the roll -- is the proof the
document's general claim holds, not just the claim about this guard.

### What `test_roll.gd` measured that a green check would have hidden

64 checks, sections A--H, **0 failures at 30, 60 and 144 fps**. Four of
them only ever went red at one specific frame rate:

- **Budgets written in frames.** "lands within two seconds" was 120
  frames, which is 0.83 s at 144. The repo's own idiom from
  `test_step_dust_state.gd` -- accumulate `root.get_process_delta_time()`
  -- is the fix. Scaling by `Engine.physics_ticks_per_second` does **not**
  work: it reads 60 at every rate, because `--fixed-fps` is the main loop
  and the project sets no physics rate.
- **A tap can be swallowed.** At 144 fps one main-loop iteration can
  contain zero physics steps, so press-and-release in one iteration lands
  in the gap and the roll never starts. `_tap()` now steps
  `Engine.get_physics_frames()`.
- **At 30 fps one iteration runs TWO physics steps**, so a duration summed
  per sample was half the real one -- 0.150 s reported for a 0.300 s roll,
  green at 60 and 144 and red only at 30. Durations are read off
  `Engine.get_physics_frames()` deltas now, and the test's NOTE
  distinguishes samples from physics frames.

### One mutation survived, and it is written down rather than papered over

| Mutation | Result |
|---|---|
| the layer never changes | 5 failures (C, E, G) |
| the window is the whole roll | 5 failures (B, E) |
| `invulnerable` loses its `action != ROLL` guard | **SURVIVED -- 0 failures** |
| `is_locked()` forgets the roll | 5 failures (A) |

The survivor is honest: the property is **over-determined**. `_end_roll()`
and `take_damage()` both zero `_roll_left`, and a zeroed clock reads
0.300 s, which is already past `IFRAME_TO`. Rather than contrive an
assertion that only that mutation fails, section B now **enumerates every
other state** -- running, airborne, swinging, in cooldown, dead -- and
asks each whether it is invulnerable. The survivor and its reason are in
the test's own comment, where the next person to mutate it will read them.

### Two measured facts the constants do not say

- **An `Area2D` publishes its overlap list at the END of a physics step**,
  so the frame the layer changes on is ambiguous and the effective window
  is up to one frame shorter at each end than 0.050--0.250 claims. Section
  E measures that lag and bounds it at `<= 1` frame rather than hiding it:
  one frame is 0.0167 s, six times smaller than the 0.050 s margin the
  window was given.
- **A rolling player is also invisible to a trap's `DetectArea`**, which
  masks layer 2 like everything else. Rolling across an un-armed plate does
  not arm it. This is emergent, arguably good, and nobody decided it.

### Where the roll is drawn, and what still owns what

`player_anim.gd` writes `Rig.rotation = roll_progress() * TAU * facing`
and `Rig.modulate` (the i-frame tint). Both were checked against
`player.tres` and `legs.tres`: **no clip in either library keys `Rig`'s
`rotation` or `modulate`**, so One authority is intact and CLAUDE.md now
names all three properties `player_anim.gd` writes instead of one.
`_clip_for_state()` asks `is_swinging()` rather than `is_locked()`, which
is why `is_locked()` could be widened to cover the roll without the clip
table noticing.

### Tests to rerun before changing anything

```bash
./scripts/run-test.sh test_roll.gd 60      # 64 checks; also 30 and 144
./scripts/run-test.sh test_input_map.gd 60 # 22 checks, six actions now
./scripts/run-test.sh test_swing_edges.gd 60   # 67, the row-9 claim
./scripts/run-test.sh test_player_states.gd 60 # 26
./scripts/run-test.sh test_player_clips.gd 60  # 82
./scripts/run-test.sh test_floor_exit.gd 60    # 48; also 30 and 144
python -I tools/check_claude_refs.py       # 64 assertions, 0 problems
python -I tools/check_sword_reach.py       # 0 mismatches
```

Full sweep at the end of this run: **1267 assertions over 46 runs, 0
failures.** Still red and all pre-existing, identical to run 9:
`test_keyboard.gd` (preloads a walker-ninja file), `capture_particles.gd`
and `capture_shader.gd` ("4 resources still in use at exit"),
`gpu_cost_effects.gd` (refuses headless on purpose), `route_driver.gd`
(not a SceneTree script).

### What the design document still asks for and does not have

The **chest that ejects its contents** (§4, §7.2, both [decided]), and the
**shrine with the goddess and the four outlines**. The purified man still
stands where he fell, because there is still nowhere for him to walk to.

---

## Run 9 — the floor gets an ending: purify, the key, the door · 2026-11-29

The author read the GDD back into the project and asked for the GAME to be
finished before any more paperwork. Measured against the design document's
§5 "In" list, five things were missing: the roll with i-frames, a chest
that ejects, the boss in two forms, purification and the floor key, the
door that checks for it, and the shrine. This run does the ending; the
roll is next.

### What the floor did before this, and why that was wrong

The guard's health reaching zero set `Run.state` to CLEARED and a card
came up over the body. The design document describes something else:

    BOSS FIGHT -> boss purified -> reverts to human, walks out
               -> drops the KEY to floor n+1

Neither the reward nor the thing the reward is for existed. The guard
patrols 1340..1500 of a 1920 px room, so the east quarter of the floor was
decoration nobody had a reason to walk into.

### The three files

| File | What |
|---|---|
| `godot/features/enemy/guard.gd` | `signal purified`, `is_purified`, `_purify()`: the texture becomes the person, the hurtbox stops monitoring, he turns to face you |
| `godot/features/exit/floor_key.gd` / `.tscn` | **new.** Thrown, not placed. Integrates its own arc and clamps at `rest_y` |
| `godot/features/exit/key_drop.gd` | **new.** The broker: guard → key → `Run.take_key()`. Neither end imports the other |
| `godot/features/exit/floor_door.gd` / `.tscn` | **new.** Locked is a StaticBody2D on layer 1 World. Unlocking disables one shape |
| `tools/make_exit_sprites.py` | **new.** `guard_human`, `floor_key`, `door_locked`, `door_open`, each asserted |
| `godot/game/room_audio.gd` | the music stops on the frame the hit lands |

`guard.gd` still emits `died`. Every suite written before A10 listens for
it, and `purified` is the same moment under the name the design document
uses. The guard does not know what it is carrying -- `key_drop.gd` does --
because the document says the same body is reskinned across four floors
with a different key on each.

### The rule that changed, and how it was kept cheap

`Run` now clears on the door, not on the guard. That is a claim about
every hand-built test world in this repository, none of which has a door
-- `test_guard_bt.gd` section E kills the guard in a room containing a
guard, a player and a floor and has every right to expect that to end the
run.

So the question is asked of the SCENE rather than of a flag somebody has
to remember to set in each world:

> A floor with an exit is cleared by LEAVING it. A floor with no exit is
> cleared when the thing standing in it falls.

`main.tscn` is the only scene with a door, and it is the only scene whose
ending changed. **Section G of `test_floor_exit.gd` is that rule's test**,
built on a hand-made world, so the sentence above is checked rather than
promised.

Three suites did have to move, because all three clear the floor through
`main.tscn`: `test_run_loop.gd` C, `test_save_rules.gd` A, `test_menu.gd`
C. None of them shrank -- C of the run loop now asserts the old rule is
gone AND the new one works end to end. Recorded as revision 9.0.7.

### A bug the 144 fps run found, twice

`test_floor_exit.gd` runs at 30, 60 and 144 like the trap suites. Its
first version spent its waits in FRAMES: "it lands inside two seconds" was
a 120-frame budget, which at 144 fps is 0.83 s of game time and the key is
still in the air. Green at 30 and 60, red at 144.

The second version scaled the budget by `Engine.physics_ticks_per_second`
-- which is **60 at all three rates**. The wrapper pins `--fixed-fps`,
which is the main loop, and this project sets no physics rate at all. Same
120 iterations, same failure. `test_step_dust_state.gd` had solved this
before run 9 started: accumulate `root.get_process_delta_time()` and wait
in game seconds. Every wait in the new suite does that now.

### Rerun

```bash
./scripts/run-test.sh test_floor_exit.gd 60     # 48 checks
./scripts/run-test.sh test_floor_exit.gd 30
./scripts/run-test.sh test_floor_exit.gd 144
python -I tools/make_exit_sprites.py            # four sprites, each asserted
```

Three mutations, each caught by a different set:

| Mutation | Caught by |
|---|---|
| the guard falling clears the floor again (the pre-A10 rule) | **11** checks across B, D and E |
| `exit_floor` trusts the door instead of re-checking the key | **1** check, F's last — the one written for it |
| the door changes picture but not collider | **5** checks across D, E and F |

**Verification.** 1070 assertions over 43 runs, 0 failures, enumerated with
`ls godot/tests/*.gd`. Still red and all pre-existing: `test_keyboard.gd`
(preloads a walker-ninja file), `capture_particles.gd` and
`capture_shader.gd` (resources-at-exit warning), `gpu_cost_effects.gd`
(refuses headless on purpose), `route_driver.gd` (not a SceneTree script).
`check_claude_refs.py` 64/0, `check_sword_reach.py` 0 mismatches,
`check_film_durations.py` / `check_reel_tracked.py` /
`check_language_notes.py` all OK. `git diff --stat godot/shaders/` and
`scripts/run-test.sh` both empty. CLAUDE.md 119 lines.

### Still missing from the design document's §5 "In"

The roll with i-frames (next), a chest that ejects, the shrine with the
goddess and the four outlines. The purified man stands where he fell: the
document has him walk out and be standing in the hall on your return, and
there is no hall yet.

---

## Run 8 — the sight boundary gets a band, and the brief was half wrong · 2026-11-29

`CHANGE-BRIEF.md` §1 lists three things the option table's minimum asks
for. Two were met at `a9`. The third — **hysteresis where a boundary could
flicker** — was the one open item, and §6 commissioned an audit to measure
it first. This run does both, in that order.

### What the audit found, and where the brief was wrong

§6 predicted: *"A player held at the edge flickers `MoveToPlayer` / `Patrol`
once per decision tick, ten times a second."*

`godot/tests/audit_sight_boundary.gd` walks 60 px to 85 px in 0.5 px steps
and counts branch changes. It runs the sweep **twice**:

| sweep | what the player does | branch changes, before the fix |
|---|---|---|
| A | stands perfectly still | **0, at all 51 distances** |
| B | oscillates ±2 px at 4 Hz | **104 over 134 crossings** |

**Sweep A is the half the brief got wrong, and it is the more interesting
half.** A hard threshold fed a *constant* distance answers the same way
every tick: standing on the line forever produces no flicker at all. The
prediction was right that the boundary was a problem and wrong about what
makes it one. **Flicker needs a moving input** — and a person holding one
key and tapping the other at the edge of a guard's vision is a moving
input. In sweep B the three centres either side of 72 px changed the
tree's mind **19 times in 24 decisions**, 0.95 per crossing. It followed
every wobble.

Sweep A is kept, and prints `0` with a paragraph saying what that does and
does not prove. It is the sweep a reader would assume settles the
question.

### The fix

```
const SIGHT_PX         := 72.0      # acquire
const SIGHT_RELEASE_PX := 84.0      # release
```

A Schmitt trigger with a latch, `_has_player`. **12 px is derived, not
chosen for feel:** the guard decides every 6th physics frame (0.100 s) and
the player moves `Player.SPEED` 96 px/s, so **9.6 px pass between
decisions**. A band narrower than that can be crossed in both directions
inside a single decision, which is a band that does not exist. 12 is that
number rounded up, and it costs 0.125 s of extra retreat to break away.

After, with the same sweep: **7 branch changes over the same 134
crossings** — one per affected centre, and each one is the single
legitimate acquisition as the player first crosses in. 0.78 → 0.05 changes
per crossing.

**The latch only moves when the condition is actually evaluated.** The root
Selector stops at the first branch that does not FAIL, so on a tick where
`survive` or `reel` wins, `fight` is never reached and the guard keeps
what it last knew. That is the behaviour worth having — it did not get a
chance to look — and polling sight every tick regardless would be a second
decision clock beside the one §4.4 specifies.

### The overlay had to move too

`guard_debug.gd` drew one 72 px ring. With two thresholds there is no one
circle, so a fixed ring would be correct half the time and confidently
wrong the other half — in the overlay **the film points at while claiming
what the tree decided**. `sight_radius()` is now the third geometry
decision lifted out of `_draw`, after `cone_arc_angles()` and
`strike_rect()`, and I9/I10 assert it tracks the tree. The filled half-disc
stays at the acquire radius (the line you cross to be noticed does not
move); the solid outline is the live limit, so when the guard has you it
visibly sits 12 px further out.

### A bug in the test harness, found by one check refusing to pass

`_hold_and_see` reused the room on purpose — hysteresis is a fact about the
*previous* answer, so a fresh scene per distance would erase it. The first
version read `guard.bt_status` **every physics frame**. `bt_status` holds
the last DECISION's answers and the guard decides every 6th frame, so for
up to five frames after the fixture moved it still reported the verdict for
where the fixture used to be.

I5 and I6 passed on that version by luck of where the tick landed. **I10
did not, and that is the only reason it was found.** It now samples on the
decision: three decisions after the move, nothing before. I8's count
changed from 0 to 1 when this was fixed — 0 was the stale reading, 1 is the
real acquisition, and it matches the audit.

### Files changed

| File | What |
|---|---|
| `godot/features/enemy/guard.gd` | `SIGHT_RELEASE_PX`, the `_has_player` latch, public `sight_limit_px()` |
| `godot/features/enemy/guard_debug.gd` | `sight_radius()`; the outline follows the live limit |
| `godot/tests/audit_sight_boundary.gd` | **new.** Two sweeps, prints numbers, asserts nothing |
| `godot/tests/test_guard_bt.gd` | **section I**, 11 checks: 42 → 53; `_hold_and_see` samples on the decision |

### Rerun

```bash
./scripts/run-test.sh test_guard_bt.gd 60          # 53 checks
./scripts/run-test.sh audit_sight_boundary.gd 60   # prints, asserts nothing
```

Section I was watched failing with `SIGHT_RELEASE_PX` collapsed to
`SIGHT_PX` — the pre-A10 behaviour exactly — and reports **3 failures**:
I0, I6 and I8, with I8's detail reading `19 changes`, the audit's own
number.

### Two things the audit does not cover

1. **The cone has no hysteresis.** The only way across it is to pass
   through the guard's own x, and the guard turns to face the player the
   moment it has them, so it is not a boundary anything hovers on. The
   audit pins `facing = 1` and keeps the player east; it measures the
   DISTANCE boundary and says so in its header.
2. **`STRIKE_PX` is the other hard threshold** — 16 px, `Strike` against
   `MoveToPlayer`. Nothing has stood on that line either. It is a smaller
   problem (both branches are inside `fight`, so the guard does not switch
   between fighting and patrolling) but it is the same shape, and no
   number has been taken.

---

## Run 7 — a longer blade, moved where its length actually lives · 2026-11-29

The author played run 6, said the feel was right and asked for a longer
sword. **`SWORD_LEN` 20 -> 26.**

### Why that line and not the hitbox

The blade's length already had one source and a checker that enforces it:

```
tools/make_sprites.py SWORD_LEN  ->  godot/assets/sprites/sword.png
                                 ->  player.tscn  Blade.offset.y = -LEN/2
                                 ->  test_swing_clip.gd  BLADE_PX
                 tools/check_sword_reach.py asserts all four agree
```

Widening only the hitbox would have given the reach and left the drawn
sword the same size — the exact disagreement run 6 was about, pointed the
other way. All four moved together and `check_sword_reach.py` reports
**0 mismatches**.

**`SWORD_EDGE` is now derived, `SWORD_LEN - 5`.** It was a literal 15 while
`SWORD_LEN` was 20, and raising the length alone would have grown the
*grip* by six pixels and left the blade exactly as long as before: a longer
sword that reaches no further. One crossguard row plus four grip rows is
what the 5 is.

### The numbers

| | run 5 | run 6 | run 7 |
|---|---|---|---|
| drawn blade tip, furthest | 32.7 px | 32.7 px | **38.6 px** |
| hitbox front edge | 17 px | 29 px | **35 px** |
| connects out to, facing right | 22 px | 33 px | **39 px** |
| connects out to, facing left | **2 px** | 34 px | **40 px** |

The near edge is still **+3 px** and has not moved once across the three:
every pixel of this is reach in front of the player, none of it behind.
The box still stops **3.6 px short** of the tip, the same margin run 6
chose.

### Two consequences, both measured, neither decided here

1. **The follow-through tip dips about 1.2 px below the feet.** At the last
   visible frame the tip sits at y +15.2 and the player's feet are at +14.
   For a downward slash that reads as finishing into the ground; it is
   1 px at 640 x 360 and it is the author's call in `TUNING.md`.
2. **The player now outranges the guard almost two to one** — 40 px against
   the guard's 22 (`Attack` 14 x 18 at x +10, plus 5 px of body). Nothing
   about the guard was touched: a reach change on one side of a fight is a
   balance decision and the author did not ask for one.

### Files changed

| File | What |
|---|---|
| `tools/make_sprites.py` | `SWORD_LEN` 20 -> 26; `SWORD_EDGE` derived |
| `godot/assets/sprites/sword.png` | regenerated, 3 x 26 (the only sprite that changed) |
| `godot/features/player/player.tscn` | `Blade.offset.y` -13; `Hitbox` 32 x 20 @ +19 |
| `godot/tests/test_swing_clip.gd` | `BLADE_PX` 26 |
| `godot/tests/test_swing_edges.gd` | E6 reads the blade off the Sprite2D, not a literal |
| `godot/tests/audit_swing_reach.gd` | part 3 reads the texture height, not a literal |

**Both places that used to type `20.0` now read it.** The length has moved
three times on the author's verdict — 16, 20, 26 — and a check carrying its
own copy of a number that moves is a check that measures the past.

### Rerun

```bash
python tools/check_sword_reach.py                  # 0 mismatches
./scripts/run-test.sh test_swing_clip.gd 60        # 79 checks
./scripts/run-test.sh test_swing_edges.gd 60       # 67 checks
./scripts/run-test.sh audit_swing_reach.gd 60      # prints, asserts nothing
```

A sprite change needs `godot --headless --path godot --import` before any
of it means anything: the first run after regenerating `sword.png` read
**20 px tall** out of the import cache and would have let the box outreach
the blade without a word.

---

## Run 6 — the sword was never short, it was on the wrong side · 2026-11-29

### What started this run

The author played run 5's three-screen floor and reported three things,
in their own words: the guard's health is invisible, hitting the guard
has no impact, and **the sword feels too short**.

Two of the three were features that did not exist. The third was a bug,
and it had been in the game since Assignment 7.

### The bug

`player.tscn`'s `Hitbox` is a child of **`Player`**, not of `Rig`.
`player_anim.gd` mirrored the character by writing `Rig.scale.x = -1`,
which flips the body, both legs and the sword arm — and reaches nothing
outside `Rig`. **No code in this project had ever written
`Hitbox.position`.** A leftward swing left the damage box sitting behind
the player's back.

`audit_swing_reach.gd` was written before the fix, to turn "feels short"
into a number. It sweeps the guard from 0 to 44 px away, one px at a
time, swings once at each distance and asks the engine whether the blow
landed:

| | before | after |
|---|---|---|
| facing **right**, furthest connecting distance | 22 px | **33 px** |
| facing **left** | **2 px** | **34 px** |

2 px means the guard had to be standing *inside* the player. Half of
every fight was unarmed.

**This is `guard.gd`'s Assignment 9 bug arriving from the other side.**
There, the guard's strike box was never mirrored and 29 checks missed it
because every one of them pinned `facing = 1`. Here, `test_swing_edges.gd`
taps `KEY_D` once at the top and all 60 of its assertions measure a
right-facing swing. A suite that only ever tests one facing cannot see a
mirror, and this repository has now learnt that twice.

### The second number: the box was half the blade

Part 3 of the audit reads the swing clip instead of the scene.
`Rig/SwordArm` is keyed through the active window and `Blade` is a 3 × 20
sprite on a pivot, so the drawn tip's path is arithmetic:

```
  t        deg      arm        tip x    tip y
  0.2000  -50.0  ( +3.0, -5.0)  -12.3   -17.9     behind the player
  0.2667  +25.0  ( +8.0, -2.0)  +16.5   -20.1     overhead
  0.3333 +100.0  (+13.0, +1.0)  +32.7    +4.5     down in front
```

The hitbox claimed **17 px**. The blade the player watches reaches
**32.7 px**. It is now 26 × 20 at x +16 — front edge 29 px, **3.7 px
short of the tip**, near edge unmoved at +3 so the swing gains nothing
behind. A hitbox is allowed to be shorter than the art; it is not allowed
to be half of it.

**This changes a collision shape, which `CLAUDE.md`'s *Out of scope* list
forbids.** It was done on the author's direct report and is recorded in
`CHANGE-BRIEF.md` §9 rather than slipped in.

### The two missing features

**`features/enemy/health_pips.gd`** — three pips over the guard's head,
one per point of `Guard.MAX_HEALTH`, 0.1 s flash on change. The count is
derived from `MAX_HEALTH`, never typed. Its geometry lives in
`pip_rect()` and `row_rect()` rather than inside `_draw`, which is the
`guard_debug.gd` lesson from A9: a geometry decision inside `_draw` is a
decision nothing can assert.

**The hit stop** — `combat_feedback.gd` gained `hit_stop_frames`, four
physics frames (67 ms) of frozen tree on a landed blow. Burst, flash,
sound and shake were all already firing; what was missing was the game
stopping for a moment.

It **ships at 0** and `game/main.gd` switches it on, the third use of
that shape after `Progress.save_path` and `Overlay.pauses_on_end`: *a
node in the shipped scene must not impose a side effect on a harness.*
Every suite that drives the real loop loads `main.tscn`, and a scene that
paused itself four frames per sword blow would stall them.

It also refuses to fire on the **killing** blow. That hit ends the run
and hands the pause to the end card; a hit stop counting underneath would
lift it and leave the player standing in a game that had already
finished. Section F covers it.

### Files changed

| File | What |
|---|---|
| `godot/features/player/player.gd` | **owns `facing` now**, and `_face()` mirrors the hitbox; `MOVING_EPS` moved here |
| `godot/features/player/player_anim.gd` | reads `_body.facing`; keeps `Rig.scale.x`, loses the direction |
| `godot/features/player/player.tscn` | `Hitbox` 14 × 16 @ +10 → **26 × 20 @ +16** |
| `godot/features/enemy/health_pips.gd` | **new.** The guard's health, drawn |
| `godot/features/enemy/guard.tscn` | the `HealthPips` child |
| `godot/effects/combat_feedback.gd` | `hit_stop_frames`, off by default |
| `godot/game/main.gd` | switches the hit stop on for a windowed run |
| `godot/tests/audit_swing_reach.gd` | **new.** Prints numbers, asserts nothing |
| `godot/tests/test_swing_edges.gd` | **section E**, 7 checks: 60 → 67 |
| `godot/tests/test_combat_feedback.gd` | **sections E and F**, 9 checks: 11 → 20 |
| `godot/tests/test_health_pips.gd` | **new**, 14 checks |

### Rerun these

```bash
./scripts/run-test.sh test_swing_edges.gd 60        # 67 checks
./scripts/run-test.sh test_combat_feedback.gd 60    # 20 checks
./scripts/run-test.sh test_health_pips.gd 60        # 14 checks
./scripts/run-test.sh test_guard_bt.gd 60           # 42 checks
./scripts/run-test.sh audit_swing_reach.gd 60       # prints, asserts nothing
```

Section E was watched failing before it was believed: with `_face()`
commented out it reports **3 failures**, E2, E3 and E4, and E4's detail
line reads `right 16.0/1.0, left 16.0/-1.0` — the sprite mirrored, the
box did not.

### Two things the next run should know

**1. `scripts/run-test.sh` does not fail on a parse error.** It greps
`SCRIPT ERROR`, `SHADER ERROR` and `Failed loading resource`. A script
whose own parse fails prints

```
ERROR: Failed to load script "res://features/player/player_anim.gd" with error "Parse error".
```

which matches none of them. This run hit it live: `player_anim.gd` was
left referencing a constant that had moved, the audit ran anyway with the
player's animation node dead, and the summary looked plausible. **This is
the exact failure the wrapper exists to prevent, one layer out from the
one Assignment 7 added.** `CLAUDE.md` says that file has been changed
twice ever, each time alone in its own commit, so it is left for the
author rather than bundled into this one.

**2. The audit's first answer was wrong, and it now says so itself.**
Staged at x 640, the rightward sweep reported a hit at *every* distance
up to its ceiling. `Ledges/LedgeA` spans 676–748, so a guard pinned past
671 was shoved back every frame and the gap was never what the script had
set. The stage moved to 450 and the audit now prints `SUSPECT:` when the
measured gap disagrees with the requested one, or when the sweep never
finds a limit. A sweep that returns its own ceiling is reporting the
test's parameter, not the game.

---

## Run 5 — a bigger map, and a guard that flinches · 2026-11-29

### What this run did

The floor went from **one screen to three** and the guard stopped
absorbing sword blows without noticing.

```
x  0 ──────────── 640 ──────────── 1280 ─────────── 1920
   entrance          gauntlet          guard arena
   trap @208      trap @880 + 3 ledges   trap @1420 + the guard
```

### Why the map and not more furniture in the old room

Before this, the room was 640 wide, the guard patrolled 128–240, and
**two of the three traps were scenery** — the fight never went near them.
The jump was decorative for a different reason: the floor was one flat
640 × 160 rectangle and nothing on the player's route needed clearing.

Both are fixed by the same change. The player now walks 1,300 px to reach
the guard, the traps are on that route, and **the jump was always able to
clear a trap** — span 55.5 px against a 16 px hurt cell — it simply never
had to.

### Files changed

| File | What |
|---|---|
| `godot/game/main.tscn` | floor 640 → 1920, right wall to 1928, traps to 208 / 880 / 1420, guard to 1400, three ledges, camera limits + script |
| `godot/game/follow_camera.gd` | **new.** Horizontal follow, 40 px look-ahead, clamped to the room |
| `godot/game/room_backdrop.gd` | `ROOM_W` 640 → 1920; torches 3 → 8, every 256 px |
| `godot/features/enemy/guard.gd` | `POST_*` to the arena; **`reel`, a fourth branch**, with `STAGGER_SECONDS` and `STAGGER_PUSH` |
| `godot/tests/test_guard_bt.gd` | **section H**, 4 checks |
| `godot/tests/test_hit_burst_state.gd` | the walk is derived from the traps; guard and ledges freed |

### The ordering claim, and the trace that proves it

`reel` sits **between `survive` and `fight`**. A struck guard reels; a
struck guard standing on a trap that is about to fire steps off first.
Section H asserts both, and the first one's detail line is the evidence:

```
trace was root,survive,ArmedTrapAhead,reel,Staggered,Reel
KeepClear on 32 ticks, Reel on 0        (while a trap was live)
```

If `reel` were above `survive` the guard would flinch backwards onto the
spikes — the same shape as Assignment 9's `HoldPosition` bug, arrived at
from the other side.

**The patrol is 160 px and not wider on purpose.** Section A asserts at
least three turns in ten seconds, which at 56 px/s caps a leg at about
186 px. The arena is wider than the patrol so the guard has somewhere to
chase you to.

### Exact commands, and the real results

Every test file, enumerated: **740 checks at 60 fps, 0 failures**, plus
`check_assets_3d` and step-dust at 30 and 144.
`tools/check_claude_refs.py`: 64 assertions, 0 problems.

Two suites needed their scenarios widened with the room, and **no
assertion in either was changed**:

- `test_hit_burst_state.gd` stopped at a literal `520.0` finish line
  chosen when the last trap was at 432, so it walked past one trap and
  failed five assertions about bursts that never got a chance. The finish
  is read off the traps now. It also frees the guard and the ledges: a
  guard striking every 0.8 s through a 1,364 px walk kills the player
  before the third trap, and a 24 px ledge stops a walk that only holds D.
- `test_swing_edges.gd` already frees the guard, from run 3.

### What is unverified, and what is not done

1. **Nobody has walked the new floor.** Three screens, a follow camera
   with look-ahead, three ledges and a shake were all added without a
   human seeing any of it. Headless draws nothing. **This is the biggest
   open item in the project.**
2. **`capture_guard.gd` is now stale.** Its four takes hard-code x
   positions from the 640-wide room (166, 204–240, 250). They are
   Assignment 9's film evidence, rendered and tagged at `a9`; the driver
   will not reproduce them against this map and A10 needs its own films
   anyway.
3. **Hysteresis is still owed.** `CHANGE-BRIEF.md` §6 names `SIGHT_PX`'s
   missing hysteresis as the gap the audit will probe, and A10's option
   table asks for *"hysteresis where a boundary could flicker"*. Neither
   the fix nor `audit/sight_boundary.gd` exists yet.
4. **The ledges are untested.** Nothing asserts the player can clear
   them, or that they are reachable at all. The jump envelope says 37.6 px
   high and 55.5 px across and the ledges are 24 px — the arithmetic says
   yes and nothing has tried it.
5. A3's `.glb` files are still in no scene.

### Next run

**The audit and the hysteresis**, together: implement the boundary
hysteresis and write `audit/sight_boundary.gd` to measure flicker per
0.5 px step, printing the number rather than asserting a threshold.

---

## Run 3 — the front door · 2026-11-29

### What this run did

The game can now be started, paused and quit from a keyboard, and a run
that ends offers a way back. **And it found that tag `a9` shipped with 17
failing assertions** — see below; that is the important half.

### Files changed

| File | What |
|---|---|
| `godot/game/menu.tscn` · `menu.gd` | **new.** The front door. Title, best clear, START, QUIT. Focus on START, deferred |
| `godot/features/ui/overlay.tscn` · `overlay.gd` | **new.** Pause and the end card — the only node that stops the tree or changes scene. `process_mode = ALWAYS` |
| `godot/project.godot` | `run/main_scene` → `res://game/menu.tscn` |
| `godot/game/main.tscn` | **+1 ext_resource, +1 node** (`Overlay`) |
| `godot/game/main.gd` | switches `Overlay.pauses_on_end` on in a real run, beside the save path |
| `godot/tests/test_menu.gd` | **new.** 21 checks |
| `godot/tests/test_swing_edges.gd` | the guard is freed at the top. **No assertion changed** |
| `godot/tests/test_save_rules.gd` | the isolation check now compares BYTES, not existence |

### Exact commands, and the real results

**Every test file, enumerated rather than listed** — `ls godot/tests/*.gd`:

```
check_assets_3d          ALL CHECKS PASSED      test_player_clips      82 / 0
measure_clocks            5 / 0                 test_player_states     26 / 0
pin_player_states        15 / 0                 test_run_loop          15 / 0
test_dungeon_motes_config 39 / 0                test_save_rules        24 / 0
test_dungeon_motes_state 19 / 0                 test_step_dust_config  63 / 0
test_guard_bt            38 / 0                 test_step_dust_state   26 / 0
test_hit_burst_config    80 / 0                 test_swing_clip        79 / 0
test_hit_burst_state     22 / 0                 test_swing_edges       60 / 0
test_input_map           17 / 0                 test_trap_shader_driver 24 / 0
test_materials           48 / 0                 test_trap_warning      22 / 0
test_menu                21 / 0
```

**725 checks at 60 fps, 0 failures.** `test_step_dust_state` also 26 / 0 at
30 and at 144. `python -I tools/check_claude_refs.py`: 64 assertions, 0
problems.

`test_keyboard.gd` does not load — it preloads `res://game/session.gd`, a
`walker-ninja` file that has never existed here, and has been unloadable
since 2026-10-17. Known, documented in `README.md`, **and it is a file
that fails to parse sitting in a submission's `tests/`. Deleting it is the
author's call and has not been made.**

### Two things this run found

1. **`a9` shipped with `test_swing_edges.gd` at 17 of 60 failing**, while
   its test report says 0. The guard Assignment 9 added kills the player
   partway through Assignment 7's edge suite. Nothing caught it because
   every sweep I ran, including the clean-clone verification, iterated a
   **hand-written list** that did not contain it. `FRICTIONAL.md` has the
   full entry. Fixed by freeing the guard in that suite's setup; all 60
   assertions untouched.
2. **The save-isolation check was passing for the wrong reason.** It
   asserted the real save "was not created" by comparing existence — and
   once a real save exists, that is true no matter what a test writes into
   it. There is one on this machine now (a human cleared the floor in
   **26.80 s** on 2026-11-29 and it persisted, which is the round trip
   working end to end). The check compares bytes now.

### A design rule this run established

**A node in the shipped scene does not change the tree's mode until
something outside it says so.** `Overlay.pauses_on_end` defaults to
`false` and `main.gd` turns it on, exactly as `Progress.save_path` is
empty until `main.gd` names one. The first version defaulted to true and
froze 15 assertions across three suites whose only assumption was that
killing an actor does not stop the world's clock — true until the game
grew an end state.

### What is unverified, and what is not done

1. **No scene change has been exercised by a check.** `retry()` and
   `to_menu()` are asserted to exist and to be reachable from the focused
   button; `change_scene_to_file` inside a `SceneTree` test tears down the
   tree the test stands in. Menu → room → menu is a **HUMAN CHECK**.
2. **Nobody has looked at the menu or the end card.** Headless draws
   nothing.
3. **`test_keyboard.gd` still does not parse.**
4. **The `.glb` assets from A3 are still not in any scene** —
   `CHANGE-BRIEF.md` §7 names this and it is still true.

### Next run, in the brief's order

**The export preset.** `export_presets.cfg` for Windows Desktop excluding
`tests/`, then `--export-pack` and an inspected listing, then
`--export-release` kept failing as the evidence for *source-ready*.

---

## Run 2 — persistence · 2026-11-29

### What this run did

Gave the game something that outlives it: **the fastest clear of the
guard**. `CHANGE-BRIEF.md` §3 wrote the five rules before any of this
existed and this run implements them, starting with the check for the
failure §6 predicted in writing.

### Files changed

| File | What |
|---|---|
| `godot/features/save/save_file.gd` | **new.** `class_name SaveFile`, a RefCounted with a path. The five rules. No singleton, no hard-coded `user://` |
| `godot/features/save/progress.gd` | **new.** `class_name Progress`. Owns the best, listens to `Run.state_changed`. **`save_path` is empty by default and empty means never write** |
| `godot/game/main.gd` | the one place in the project that names a save path, inside the branch that already runs only in a real window |
| `godot/game/main.tscn` | **+1 ext_resource, +1 node** (`Progress`). No existing node touched |
| `godot/tests/test_save_rules.gd` | **new.** 23 checks, seven sections |
| `tools/check_claude_refs.py` · `CLAUDE.md` | `stride_px` moved from a LINE assertion to a NAME one — see below |

### Exact commands, and the real results

```
./scripts/run-test.sh test_save_rules.gd 60          23 checks, 0 failures
./scripts/run-test.sh test_run_loop.gd 60            15 checks, 0 failures
./scripts/run-test.sh test_guard_bt.gd 60            38 checks, 0 failures
./scripts/run-test.sh test_player_clips.gd 60        82 checks, 0 failures
./scripts/run-test.sh test_swing_clip.gd 60          79 checks, 0 failures
./scripts/run-test.sh test_player_states.gd 60       26 checks, 0 failures
./scripts/run-test.sh test_trap_warning.gd 60        22 checks, 0 failures
./scripts/run-test.sh test_hit_burst_state.gd 60     22 checks, 0 failures
./scripts/run-test.sh test_dungeon_motes_state.gd 60 19 checks, 0 failures
python -I tools/check_claude_refs.py                 64 assertions, 0 problems
godot --headless --path godot --import               0 error lines
```

**Zero `ERROR:` lines of any kind** in the save suite's log. The corrupt
section feeds five malformed files on purpose, and `JSON.parse_string`
*pushes* an engine error on each — so the parse was moved to
`JSON.new().parse()`, which returns the code instead of raising it. A
handled, expected condition should not print an error.

### The prediction, and how it came out

`CHANGE-BRIEF.md` §6 said, before any of this was written:

> *`test_guard_bt.gd` section E already kills the guard, so it will start
> writing to the real `user://` the moment a save hook exists unless
> saving is behind a session flag that is off by default.*

**Section A of `test_save_rules.gd` is that check and it passes.** It
instantiates the shipped room, kills the guard exactly the way section E
does, confirms the floor really cleared and the best really was tracked
(0.033 s in memory), and asserts the real save path was not created. It
was not — and a direct look at `%APPDATA%/Godot/app_userdata/` after the
whole suite agrees: the file does not exist.

### What the next run may rely on

- `Progress` is `./Progress` in `main.tscn`, found by type by anything
  that needs it. `progress.best_s` is `-1.0` when there is no best.
- `progress.last_message` is the save layer's last word, verbatim — the
  menu can show it, which is how a failure becomes visible instead of
  swallowed.
- `SaveFile` is independent of the scene tree. A test can build one with
  any path.
- `progress.record_clear(seconds)` is the public door; the retry path and
  the tests use the same one.

### What is unverified, and what is not done

1. **Nobody has quit and relaunched.** The round trip is asserted
   headlessly against a sandbox path. *"HUMAN CHECK: quit, relaunch,
   confirm"* is a row in A10's Use It table and it is **not done**.
2. **The `APPDATA` override is still unverified**, as `CHANGE-BRIEF.md` §3
   said it would have to be. It is not relied on: the defence is the empty
   path, and the headless refusal behind it. Nothing in this repository
   reads `APPDATA`.
3. **The best time is never shown.** `Progress.best_changed` fires and the
   HUD does not listen yet; the end card shows the run's time, not the
   best. That is the menu's job, next run.
4. **Nobody has looked at the HUD.** Still true from run 1.

### Next run, in the brief's order

**The front door.** A start/pause menu, keyboard only, focus set when the
scene starts (`$StartButton.grab_focus.call_deferred()`), showing
`progress.best_s`. It is also what closes the loop: `run.restart()` exists
and nothing calls it.

---

## Run 1 — the run loop · 2026-11-29

### What this run did

Gave the game a beginning and an end. Before it, *The Lost* had neither:
you could walk, jump, swing and be hurt, and nothing in the project was
watching. Both terminal events already existed and were connected to
nothing — `Player.died` and `Guard.died`.

### Files changed

| File | What |
|---|---|
| `godot/features/run/run.gd` | **new.** `class_name Run`. One attempt at the floor: `PLAYING / CLEARED / LOST`, a frame-counted clock, two signals |
| `godot/features/ui/hud.gd` · `hud.tscn` | **new.** The first thing this game draws that is not the world: health, timer, end card |
| `godot/game/main.tscn` | **+2 ext_resources, +2 nodes** (`Run`, `HUD`). No existing node touched |
| `godot/tests/test_run_loop.gd` | **new.** 15 checks |
| `CLAUDE.md` | `main.tscn:82` → `:84` — the scene edit moved `stride_px` |
| `tools/check_claude_refs.py` | the same line in its EXPECT table |
| `.gitignore` | two churning logs un-tracked; see below |
| three `.uid` files | see **What was unverified**, item 1 |

### Exact commands, and the real results

```
./scripts/run-test.sh test_run_loop.gd 60            15 checks, 0 failures
./scripts/run-test.sh test_guard_bt.gd 60            38 checks, 0 failures
./scripts/run-test.sh test_player_clips.gd 60        82 checks, 0 failures
./scripts/run-test.sh test_swing_clip.gd 60          79 checks, 0 failures
./scripts/run-test.sh test_player_states.gd 60       26 checks, 0 failures
./scripts/run-test.sh test_trap_warning.gd 60        22 checks, 0 failures
./scripts/run-test.sh test_hit_burst_state.gd 60     22 checks, 0 failures
./scripts/run-test.sh test_step_dust_state.gd 60     26 checks, 0 failures
./scripts/run-test.sh test_dungeon_motes_state.gd 60 19 checks, 0 failures
python -I tools/check_claude_refs.py                 61 assertions, 0 problems
python -I tools/check_reel_tracked.py                OK
godot --headless --path godot --import               0 error lines
```

**Every suite that instantiates `main.tscn` was rerun**, because this run
edited it. That is the whole regression surface of this change.

### What the next run may rely on

- `Run` is in `main.tscn` as `./Run` and is found by type, not by path, so
  a test that instantiates `main.tscn` gets one for free.
- `run.state`, `run.frames`, `run.elapsed_s` are the read-only surface.
  **The test contract in `CHANGE-BRIEF.md` §2 covers them**; nothing else
  in `run.gd` is for reading.
- `run.restart()` exists and is tested. The retry path can call it.
- `Run.State.CLEARED` is deliberately **not** called `KILLED`. Whether
  reducing the guard to zero is a death or a purification is the author's
  narrative decision and is still open.
- A finished run **cannot be re-finished**. Section D asserts that the
  guard dying after the player does not overwrite `LOST`.

### What is unverified, and what is not done

1. **Three `.uid` files were missing from the repository and are committed
   by this run** — `capture_guard.gd`, `cost_behaviour_tree.gd`,
   `test_guard_bt.gd`. They were generated by an import here, which means
   **tag `a9` is missing them too**. `a9` still imports and still passes
   everything; what it does not do is leave `git status --short` clean
   after an import, which A10's rubric asks for by name. This falsifies
   `CHANGE-BRIEF.md` §6's prediction that the status would be empty — the
   prediction was written yesterday and was wrong today, which is what
   predictions are for.
2. **Nobody has looked at the HUD.** Every check in `test_run_loop.gd` is
   headless and a headless run draws nothing. Whether `HP 5/5` and the
   timer are legible at 640 × 360, and whether the end card sits where it
   should, is a HUMAN CHECK and is **not done**.
3. **The run clock has never been seen counting.** Same reason.
4. **No save, no menu, no retry input.** `restart()` exists and nothing
   calls it. The game ends and stays ended.
5. **Two wrapper logs were un-tracked** — `godot_test_guard_bt_60fps.log`
   and `godot_cost_behaviour_tree_60fps.log`. They were tracked for `a9`
   and they churn on every run. The six `teach/` logs the assignment names
   stay tracked.

### Next run, in the brief's order

**Persistence.** `CHANGE-BRIEF.md` §3's rules are written; nothing
implements them. Note §6's named prediction before starting: *
`test_guard_bt.gd` section E already kills the guard, so it will start
writing to the real `user://` the moment a save hook exists unless saving
is behind a session flag that is off by default.* Write that check first.
