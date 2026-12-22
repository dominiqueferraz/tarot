# Playthrough diagnostics

The app automatically records attempts on this installation for calibration. Use **Export playthroughs** in **Home → Settings → Game** and choose a destination to save the recorded history. Exporting keeps the history. Confirming **Reset levels** erases all recorded attempts on this device, including unfinished attempts and those from earlier builds. Previously exported files stay intact. Export each device separately if you test on more than one.

## Read the export

The versioned JSON contains one entry per attempt. Each has the level ID, catalog SHA-256, build, difficulty, goals, move limit, star thresholds and any element refill seed. Check the catalog and build before combining results from different versions. New element attempts include `level.refillPace`, the starting pace used for that deal. The CSV shows this as `refill_pace` and leaves it empty for older exports. The initial board and per-action boards use row-major order. Stroke paths, target cells and reserve placement cells use the board's letter-and-number coordinates.

- **Entry** describes how the record began. A `start` is a level selected on the Path before clearing it. It can include a return after an earlier loss. A `replay` is a Path selection after clearing the level. A `retry` starts from the loss dialog. A `resume` entry starts mid-deal when the earlier recording cannot be continued, for example when a deal began in an older build. When the saved deal matches an earlier recording, it gets a `resume` event under the same attempt ID.
- **Actions** include accepted strokes, rejected stroke submissions and reserve placements. Accepted strokes capture the move kind, required-lesson flag, settled board and cumulative goal counts. Rejected submissions capture the cell path evaluated by the game. Raw touch coordinates and cancelled gestures are outside the log. Timestamps are UTC wall-clock times and can span an app closure.
- **Outcome** is `won`, `lost`, `left` or `unfinished`. A record stays unfinished if the app closes before an outcome is saved. Exclude unfinished records when calculating loss rates. The end of an accepted move carries the current star rating and goal progress.

## Review several devices or testing rounds

```sh
bin/playthrough-csv ~/Downloads/tarot-playthroughs-*.json > playthroughs.csv
```

The command keeps the most complete copy of each attempt ID across overlapping exports. The CSV shows move counts, star ratings, unfinished goals, rejected strokes and the longest recorded run of paid moves with no goal advance outside compulsory guidance. Filter by build, level, entry and outcome before comparing results. Use the JSON to inspect the board and route at each decision. For a first-attempt study, establish the testers' prior exposure before recording and use completed, verified first attempts for the first-attempt rate. The [calibration requirements](product-requirements.md#level-validation) describe how to combine observed play with the existing automated checks.
