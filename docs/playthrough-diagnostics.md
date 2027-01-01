# Playthrough diagnostics

The app automatically records attempts on this installation for calibration. Use **Export playthroughs** in **Settings → Game** and choose a destination to save the recorded history. Exporting keeps the history. Confirming **Reset levels** erases all recorded attempts on this device, including unfinished attempts and those from earlier builds. Previously exported files stay intact. Export each device separately if you test on more than one.

## Read the export

The versioned JSON contains one entry per attempt. Each has the level ID, catalog SHA-256, build, difficulty, goals, move limit, star thresholds and any element refill seed. Check the catalog and build before combining results from different versions. New element attempts include `level.refillPace`, the starting pace used for that deal. For reproducible refills, keep the JSON fields `level.practicedShapes` and `level.legacyPace` alongside the pace. They record the shape practice at launch and whether a resumed deal uses older pace rules. Earlier builds omit these fields. Goals, limit and star thresholds reflect the actual attempt. Use the exported values when comparing results across paces or builds. The CSV shows this as `refill_pace` and leaves it empty for older exports. The initial board and per-action boards use row-major order. Stroke paths, target cells and reserve placement cells use the board's letter-and-number coordinates.

- **Entry** describes how the record began. A `start` is a level selected on the Path before clearing it. It can include a return after an earlier loss. A `replay` is a Path selection after clearing the level. A `retry` starts from the loss dialog. A `resume` entry starts mid-deal when the earlier recording cannot be continued, for example when a deal began in an older build. When the saved deal matches an earlier recording, it gets a `resume` event under the same attempt ID.
- **Actions** include accepted strokes, rejected stroke submissions and reserve placements. Accepted strokes capture the move kind, required-lesson flag, settled board and cumulative goal counts. Rejected submissions capture the cell path evaluated by the game. Event timestamps are UTC wall-clock times and can span an app closure. Accepted moves are logged after resolution. Use the touch samples for gesture timing.
- **Outcome** is `won`, `lost`, `left` or `unfinished`. A record stays unfinished if the app closes before an outcome is saved. Exclude unfinished records when calculating loss rates. The end of an accepted move carries the current star rating and goal progress.

## Inspect board touches

Run `bin/playthrough-csv --touches export.json` for one row per recorded sample. Match rows by attempt ID and zero-based event index. The ordinary attempt summary stays unchanged. Older events, keyboard actions and accessible activations can have no touch data.

- `x` and `y` are measured in cells from the board’s upper left, increasing right and down. A1 is centred at (0.5, 0.5). A drag can travel outside the board. Only the controlling touch is exported. `multi` indicates another eligible board touch overlapped. No device pointer IDs, screen coordinates outside the gesture or pressure readings are stored.
- `ms` measures elapsed time from touch down, capped at 65,535 ms. For released gestures the last sample is lift. `before_up` gives the evaluated path immediately before lift when release changed it. The path need not have been painted yet.
- `cancelled` records an interrupted gesture (`pointer`, `metrics`, `lifecycle` or `leave`) or a release discarded before submission (`unsubmitted`). Interruptions end at the last observed position. They spend no move and do not count as rejections. Blocked board contacts add to reason counts without saving positions.
- In schema 1 the optional `touch.samples` field is Base64. Each six-byte big-endian record contains unsigned elapsed milliseconds and signed x and y in 1/256-cell units. For more than 48 samples, the recorder keeps the first eight and last 40. `touch.dropped` counts omitted samples. The CSV sample index skips that gap. Avoid estimating the speed of individual movements across it. Optional `touch.multi` and `touch.beforeUp` supply the overlap flag and earlier path.

## Measurements collected during play

All additional fields are optional. Missing observations in older exports mean unknown. The app buffers touches and counts in memory. It uses the normal attempt saves, plus checkpoints on backgrounding, exit, retry and export. Results that arrive after a move save, such as a haptic response or the end of an animation, appear at the next checkpoint. Force-quitting can lose those last observations.

- A submitted event’s `timing.decisionMs` measures foreground time on the active board up to the controlling finger’s contact, or submission for non-touch actions. The clock starts after the first frame and restarts after each submission. It pauses for covered routes, resolution and the speed prompt. It includes abandoned gestures, reserve use and idle time. A long interval alone does not establish hesitation.
- `inputUs` runs from the start of lift handling through sampling and move validation, or from non-touch submission through validation. `resolutionMs` includes that time and runs through the move sequence, including animations, until the controller finishes or releases the board for another gesture. It can include an interruption. Neither measures hardware input latency. Compare similar moves and animation settings.
- `timing.haptic` reports the move or shape-release request. `core` means the native iOS engine accepted it. `fallback` and `system` mean the system call returned on iOS and other platforms respectively. `disabled`, `scheduled`, `pending`, `unavailable` and `error` distinguish other states. A rejected stroke has no move impact. Other cues, including shape closure and later waves, have aggregate counts under `observations.haptics`. End-of-deal notifications count requests only. No result establishes that a vibration was felt.
- `observations.cellDp` is the last board pitch in logical pixels. `ignored` counts board touches blocked by refilling or forming cards, an active wave, companion motion, spreading, prompts, the wheel, blocked cells or another finger. Only touches delivered to the board can count. `help` counts How to Play pages displayed from the deal, including the initial page. A display does not establish reading.
- `observations.frames` counts reported game frames in batches. `slow` counts frames where build or raster work exceeded 16,667 µs, and `stalls` counts the subset over 50,000 µs. Maxima use microseconds. These fixed thresholds help compare builds. They do not describe every missed display deadline.
- `sessions` associates the current app launch or foreground return with its first event index in that attempt. `pausedAt` records an observed background transition. The same start can span multiple deals. Abrupt termination may have no closing marker.

## Analyse decisions offline

Run `bin/playthrough-analysis export.json > decisions.jsonl` from a checkout with Flutter dependencies installed. Pass overlapping exports from **one installation** together. The command retains the longest event list per attempt ID and emits one JSON object per attempt. Supply the newest file last for ties. Keep different testers separate. The analyzer does not change exports, saved deals, calibration or the app.

- Check `replay.status` first. The analyzer uses this checkout’s engine, catalog digest, recorded pace and refill seed. It checks the opening, submitted paths and resulting boards, progress, companion, roots, presses and walls. Mismatched catalogs, partial starts, missing rules or divergent replays omit engine estimates. Never reconstruct a historical deal. When the catalog or board version differs, analyse recorded behaviour alone. Compare options only where the log records them. Recorded outcomes, timing, objectives and retries still work without a replay.
- Match `replay.decisions[].event` to the zero-based export event. `before` counts the engine’s candidate moves, using its default search depth of four for traces, with shape, fill, escort and power options. Opposite trace orders may count separately. Longer traces can exist. A compulsory lesson restricts the choices. `scoring` and `bestGain` use the engine’s estimated quota gain. Escort progress can matter even with zero quota gain.
- `passedOver` counts free choices where a square, non-square rectangle, diamond or numbered-card chain was available and a different kind was played. `powersPassedOver` counts available powers by kind. A skipped option need not be better. `guide` describes the catalog tutorial step, and `followedGuide` tests exact path order. Equivalent paths can differ.
- Compare scoring choices before and after settling. `afterScoringWithIncoming` counts scoring candidates whose path touches at least one card whose recorded fall in the simulated deal originated above the board. These counts describe the resulting position, including the player’s action and any refill assistance. They cannot isolate luck. Terminal moves have no next choice.
- `objectives` gives each quota, shortfall, capped progress and share of paid moves advancing it. `laterWaves` measures capped gains after the first resolution wave, including subsequent linked effects. Subtract from gain for the balance. The unscored victory cascade earns no quota progress. Check `companionAway` as well when reviewing close losses. Reserve changes use recorded snapshots and can miss rewards after the final snapshot.
- Compare `previous` within a build and level for repeated openings, checking the refill seed, initial board, prior clears and targets. `nextAttempt` identifies the next recorded deal and, where known, a session change. A final record alone cannot distinguish quitting from the export ending. `timings` gives sample count, median and maximum across submissions. Inspect the individual event for outliers.
- Rejection categories describe evaluated paths. For example, `extraOffSuitEnd` requires that removing the last mismatched pip would produce an allowed move. This is evidence about the path, not proof of intent. Compare with the touch samples and the next accepted route.

## Review several devices or testing rounds

```sh
bin/playthrough-csv ~/Downloads/tarot-playthroughs-*.json > playthroughs.csv
```

The command keeps the most complete copy of each attempt ID across overlapping exports. The CSV shows move counts, star ratings, unfinished goals, rejected strokes and the longest recorded run of paid moves with no goal advance outside compulsory guidance. Filter by build, level, entry and outcome before comparing results. Use the JSON to inspect the board and route at each decision. For a first-attempt study, establish the testers' prior exposure before recording and use completed, verified first attempts for the first-attempt rate. The [calibration requirements](product-requirements.md#level-validation) describe how to combine observed play with the existing automated checks.

Compare `opening_salt` with `salt_goal` to spot deals that show the whole quota immediately. A mid-deal start leaves the opening count blank. Compare `final_moves` with the recorded `par` on wins. Keep compulsory guides in mind when interpreting short clears.

The CSV identifies a companion when its position appears in any recorded state. A return home or a serpent reunion ends a scoreless run, even if no numbered goal advanced. Check `companion_away` alongside `remaining_goals` for losses. The companion columns stay blank if the recording never shows the animal, which can happen on a mid-deal resume.

## Fit a personal move profile

On January 1 the owner requested a closer personal tester. The build 6333 adjustment uses recorded action frequencies, including losses. Treat unrecorded alternatives as unknown. Increase the two outline weights by 1 and the three-piece weight by 0.6 on supported positions. In the personal fallback, give noticed numbered taps 0.55 more and eligible triples 0.30 more (0.55 with Scrolls pending). Reduce the outline preference by 0.85 while Gilding remains. Keep lapses and other testers unchanged.

Run `dart -Dlevels=49 test/profile_trial.dart 32 40` for aggregate first visits through 049 with 32 players per cohort at offset 40. Compare free action shares per level, moves, unfinished goals and connectivity after nonterminal moves. Incoming pip observations start at 011. An empty denominator means unavailable. Use the same build and catalog when measuring fit. Transfer to new rules needs new play logs.

Use one installation's exports. Run the [choice study](../test/fit_choices.dart) from the project root. Pass comma-separated build numbers followed by one or more exports. It keeps the longest event list per attempt. The last build in a holdout run is reserved for evaluation.

```sh
dart test/fit_choices.dart holdout 4444,4640,5184 export.json
dart test/fit_choices.dart cross 4444,4640,5184 export.json
dart test/fit_choices.dart fit 4444,4640,5184 export.json
dart test/campaign_sample.dart 2 personal
```

The first two commands emit one JSON record per decision and policy. Cross-validation withholds all attempts at the same level across builds together. Fit writes coefficients to stdout without changing the stored profile. Use `evaluate` to score the stored coefficients on new data. The campaign sampler uses the personal profile on supported visible positions and otherwise continues with the intention policy. See the [campaign calibration rules](product-requirements.md#level-validation) for the current default and comparison options.

All profiles share the stored fit. The average player on a first attempt with ordinary practice uses the original probabilities. Relative planning ability affects the weight of immediate gain, setup and completion. A return after time away can reduce attention to these moves. The interest and delayed learning experiments adjust choices only when enabled. A targeted retry favours visible unfinished pieces. These adjustments have no separate human fit. Compare them with the standard player on the same levels and draws and keep first attempts separate from retries.

The study reads before-move snapshots directly. Its assumptions about rank unlocks, coordinates and visible pieces apply to the first twelve levels of these three builds. Verify those assumptions before using other data. Active companions, walls, presses and roots lack sufficient context for this comparison. Exclude guided moves from scoring. Optional suggestions may still influence human choices. Use the actual preceding moves to update memory, never the outcome of the action being predicted. The estimate describes single decisions, not independently played sequences or success rates.

The fitted conditional logit gives equivalent gestures one option. Rectangles match by bounds, traces by cell set, fills by pip set and destination, taps by cell. The two reference policies use 64 seeded draws per turn. The personal distribution is calculated directly. Average `topAction` and `topFamily` for most likely predictions with equal credit split among ties. Average `match` and `family` for expected agreement from one random draw. Lower multiclass Brier scores indicate better probability forecasts. Sum each entry of `mix` for expected move counts.
