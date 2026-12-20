# Tarot Squared

A tarot puzzle game for iOS and Android. Phones play in portrait. Tablets and the unfolded Duo also support landscape. The Flutter app lives at the repository root alongside the [mechanics reference](docs/mechanics.md), [product requirements](docs/product-requirements.md), [campaign plan](docs/campaign.md), [all design documents](docs/README.md) and [deck artwork](assets/decks/).

The Dart package name is `tarot_squared`. The iOS bundle ID and Android application ID are both `group.kleinfour.games.tarot`. `pubspec.yaml` holds the app version and saved build number.

Play resumes an unfinished deal or opens the path through 160 playable levels. The first 24 levels follow the Fool. Its ordinary pieces are the single pips of Wands, Cups, Swords and Coins. The first board asks for two suits. Trace two Wands to let a Cup fall into the fourth corner of a square, then draw the square and a large Swords rectangle. Later boards introduce fixed hatched obstacles, blank cards that hold traced pips, numbered card powers, crystallising Salt and diamonds. The first ten clears award journey fragments. At 021 the Fool joins the board. Tap him to reshuffle the board. The first clear unlocks the [Arcana reserve](docs/mechanics.md#arcana-reserve). [Rules and turn order](docs/mechanics.md#playable-fool-prologue) · [Chapter levels](docs/levels/00-the-fool.md#fool-redesign)

The Magician leads levels 025–050 through a winter city. Earlier rules return alongside Sulfur, stone walls, mixed-element traces, suit-stamped blanks and her Transmute power. [Magician levels and playtest evidence](docs/levels/01-the-magician.md#element-campaign)

Inside the City Archive, the Popess helps the traveller reconstruct the road to the Empress’s orchard. Their chapter spans 051–075. [Archive levels and replays](docs/levels/02-the-popess.md)

The Empress rules the royal orchard in levels 076–100. Copper matures into Coin, roots anchor pips, Six reaches along the diagonals, Grow promotes neighbouring cards, and the press holds a filled card in position. [Empress levels](docs/levels/03-the-empress.md)

The Emperor, a Black bridge builder, leads the crew in levels 101–120. Iron links into barriers at the gatehouse. The Emperor earns his place in the album at 111, where Order sets off every numbered card already on the board. The first orchard cart crosses the repaired bridge at 120. [Bridge levels](docs/levels/04-the-emperor.md)

The Pope guides the traveller from the foundry to the bell tower in levels 121–140. Strike Tin to gather aligned metals. Seven combines the footprints of Three and Four. At 131 the Pope’s Rite repeats a numbered blast after the fall. [Foundry levels](docs/levels/05-the-pope.md)

In levels 141–160, the Lovers restore the crossing together. Strike Silver to hit the mirror position across the row. Drag a numbered card to the heart, or the heart to the card, to fire it from the heart. [The Two Banks](docs/levels/06-the-lovers.md)

Five hearts show your lives on the campaign path and phase previews. Broken hearts mark spent lives. Running out of moves costs one life. When you leave an unfinished deal, you can keep playing or confirm that you want to spend a life and return to the path. Each spent life returns 20 minutes later, even while the app is closed. The timer below the hearts shows when the next life returns. At zero lives, you can browse the campaign while you wait to play or retry.

The paper texture, suit shapes and ridge use the opening playtest artwork from the Arcana prototype archive.

## Author a puzzle

Edit the [element catalog](assets/puzzles/elements.json). Set the opening, scene, text key, goals, difficulty, move limit and deterministic supply seed. The [loader](lib/fool/puzzle_definition.dart) derives both star thresholds from `moves`. It ignores the legacy `par` and `twoStarMoves` fields on 141–160.

| Board symbols | Meaning |
|---|---|
| `W C S O` | Wands, Cups, Swords and Coins, in that order. Set a suited card’s rank by coordinate in `openingValues`. |
| `.` and `_` | Water and an ordinary blank |
| `a u m` | Fresh Salt, fresh Sulfur and Mercury |
| `#` followed by a strength | One stone cell |
| `H K Y N` | Suit-stamped blanks in the suit order above |
| `w j s o` and `A B D G` | Frozen and rooted pips in the same order |
| `!` and `=` | Cracked blank and press |
| `r l i` | Copper ore, molten Copper and ingot |
| `I J t z` | Fresh Iron, warped Iron, Tin and Silver |
| `F M P Q E R V L` | Fool, Magician, Popess (row or column), Empress, Emperor, Pope and Lovers |

Use `maxRank` for the rank limit. Goal keys `2` through `8` count firings across suits and `I` counts destroyed Iron segments. Supply fields include column intervals such as `silverEvery` and trump draw positions such as `loversArrival`. See the [tile and level definitions](lib/fool/element_level.dart).

Use the same coordinates as the saved touch replays. Put required strokes in `lesson`. Set `optionalGuide` to true for a skippable lesson. For examples offered during free play, see `suggestions` on 022 and 041. Record Attraction with the heart first and the numbered card second. [Level authoring](docs/levels/README.md) · [Schedule](docs/campaign.md#schedule)

### Earlier catalogs

The following format belongs to the archived [marker campaign](assets/puzzles/fool.json) and [ranked playtest](assets/puzzles/marks.json). Both remain playable with the catalog build setting.

- Write one or more nonempty `board` rows of equal length. The rows determine the board’s width and height. Use `W`, `C`, `S` and `O` for the suits, `.` for water, `#` for stone where taught, and `L` for a fixture. Give a different starting layout its own level ID. Use `target` for one fixture or `targets` for several. Give each fixture a `cell`, scoring `suit`, progress `quota`, localized `label` key and optional `fade` amount per missed move. Set its `kind` to `marker`, `lantern`, `inlet`, `cord`, `pan`, `bell`, `barrel` or `skiff` to select its artwork and progress wording. To give a fixture a ranked request, keep its cell, label, and kind. Supply `requirements` in place of `suit`, using one suit key and a rank from Ace (1) to Five (5). Set `quota` to the number of matching cards the fixture needs. It defaults to one for a ranked request. A target authored with `suit` accepts the Ace, including on boards that also request higher ranks. Boards with ranked markers group pips at the end of non-scoring traces. Use `openingValues` when a lesson needs numbered starting pieces. The `scene` selects the illustration above the board. Bells receive progress from their scoring suit, like other fixtures. Set moves, par and difficulty separately.
- Set `fillTogether: true` on a two-target deal that requires both targets to reach their quotas on the same stroke. A target that reaches its quota by itself settles one unit below the mark.
- Give a target `aimDirection` (`north`, `east`, `south` or `west`) to require that direction for a direct hit. Its arrow shows the approach. A square or rectangle can use the fixed target as a wildcard corner. The target can receive progress through Link.
- Use `ribbons` refill with one repeating string per column in arrival order or `guided` refill with a seed and positive suit weights. Put area scoring and guided refill tuning in the catalog’s shared `rules`. For the marker archive, `stockRefill` selects seeded blocks of the specified supply before each block restarts. Set `diamondFrom` and `mixedSquaresFrom` to the first levels that enable those moves. The `refillLowerRow` threshold scales from the six-row reference board.
- Set `link` to `loaned` on The Drawbridge or `dealt` on a later level that supplies the Fool. Verify a reachable qualifying square and an aimed hit that helps the linked goals.
- List a moving target’s repeating `cells` with `markerCircuit`. Its first cell is the starting berth. With no `gate`, it can move and score from the opening. A gate names a fixed prerequisite. Author every berth of a skiff circuit as water (`.`), including its starting cell. Leave a scoring approach from the bank at each berth. Use `markerCircuits` for several authored routes and preserve their order.
- Add an optional `guide` with a cue of `match`, `square`, `rectangle`, `diamond`, `enclose`, `aim`, `merge`, `exactAim`, `exactSquare`, `wildcard`, `waterRoute`, `waterEnclose`, `linkSquare` or `linkedAim`. Each step uses coordinates separated by spaces, a hint position `[x, y, tail]` in board units, and one arrival string per column. Columns are labeled A through Z, then AA, AB and onward. List exactly the pieces the move needs to replace in each column, from the lowest vacancy up. Replay authored guides and solutions with `bin/test`.
- Add titles, objectives and target names to the ARB files in [lib/l10n](lib/l10n/). Define new keys in [puzzle_definition.dart](lib/fool/puzzle_definition.dart), map them to the generated getters in [puzzle_presentation.dart](lib/fool/puzzle_presentation.dart), and run `bin/flutter gen-l10n`.

### Artwork

- The [game artwork](assets/art/) includes lossless watercolor board sprites and painted scenery in WebP. Adjust spacing, timing, palette and scene placement in [design_tokens.dart](lib/design_tokens.dart).
- The launch preview contains the full [chapter painting](assets/art/chapters/). The board uses [gameplay panoramas](assets/art/panoramas/) with the same setting. Each filename starts with the first level number of its group. [ChapterPainting](lib/fool/chapter_painting.dart) selects the setting and chapter palette. [ChapterPanorama](lib/fool/chapter_panorama.dart) stores the paper colour and focal bounds in the bundled textures. Export the full 2732 × 1366 preview and 4096 × 887 gameplay crops from the 4608 × 887 masters. Start at x = 256 for portrait and x = 512 for landscape (the `-wide` file), subtracting that offset from the horizontal focal coordinates. The [archived campaigns](assets/art/scenes/) retain their scene plates and separate figures.
- The app bundles the [engraved Marseille deck](docs/deck-reference.md#engraved-deck). Other [deck collections](assets/decks/) remain available as artwork references.

## Run and check

Use Flutter 3.50 and Python 3. Run `bin/flutter doctor` to check the Xcode and Android SDK toolchains. Use `bin/flutter` for commands in this repository so the generated iOS plugin registrar goes into the Tarot Squared target. The launcher uses the Flutter SDK on PATH or the directory specified by `FLUTTER_ROOT`. From the repository root, run the following commands.

```sh
bin/flutter pub get
bin/flutter gen-l10n
bin/flutter analyze
bin/test
bin/flutter devices
```

- On iOS, run `bin/flutter run --flavor 'Tarot Squared' -d <device-id>` to select the app's Xcode scheme.
- Add `--dart-define=TAROT_DEBUG_OPTIONS=true` to a playtest build to show **Play locked levels** in the **Game** tab of Settings. It starts on at each launch. Playing ahead leaves campaign and help progress intact and uses the normal lives rules. `bin/archive` disables debug options.
- For human calibration, see [recording and exporting playthroughs](docs/playthrough-diagnostics.md).
- The element campaign is the default. Select an earlier catalog with `--dart-define=PUZZLE_CATALOG=assets/puzzles/fool.json` or `--dart-define=PUZZLE_CATALOG=assets/puzzles/marks.json`. The element campaign saves its own progression and stars.
- On Android, run `bin/flutter run -d <device-id>`. To build a debug APK, run `bin/storage apk`. Android release signing is pending.

The earlier difficulty checkers cover the archived catalogs in `bin/test`. For a ranked level, run `bin/test test/ranked_difficulty_test.dart --plain-name 'ranked difficulty 006' --reporter expanded`. Use `test/campaign_difficulty_test.dart` with `--plain-name 'difficulty 006'` for the marker archive. Full runs write `build/ranked-difficulty.txt` and `build/campaign-difficulty.txt`. Review [saved ranked routes](test/marks_replays.dart), [shipped routes](test/campaign_replays.dart), and [calibration rules](docs/product-requirements.md#level-validation) alongside the profiles.

The board UI harness runs in `bin/test`. Run `bin/test test/board_ui_test.dart` for the catalog matrix across languages, compact phones, tablets, the unfolded Duo, rotation, and large text. It checks square cells, rail and counter spacing, readout typography, suit and rank artwork, accessible target labels, and alignment after a marker moves. The harness checks that the paintings fill the gameplay viewport and that the chapter character stays clear of the plaque and the tray in both arrangements. The redesigned and archived levels use the same scene checks during device replays. Only if visual evidence is required, use `--dart-define=CAPTURE_TAROT_UI=true` to capture the archived reference levels and redesigned openings.

For the playable element campaign, run `bin/test test/element_play_calibration_test.dart` to generate the 160-level blind campaign reports at `build/element-targets.csv` and `build/element-choices.csv`. On a separate iPhone simulator, run `bin/test integration_test/element_campaign_test.dart --flavor 'Tarot Squared' -d <device-id>` for levels 001–050. With the same flags, run `integration_test/archivist_campaign_test.dart` for 051–075, `integration_test/orchard_campaign_test.dart` for 076–100, `integration_test/bridge_campaign_test.dart` for 101–120, `integration_test/foundry_campaign_test.dart` for 121–140 and `integration_test/lovers_campaign_test.dart` for 141–160. Each suite replays the shared gameplay once. The archive suite also checks Mercury’s marked pip and the map reveal. The orchard suite checks all five debut gestures, the Grow preview and the mother tree’s lamp. The Android device command omits the flavor.

The element UI tests replay the Four made during Sulfur burnout on level 030 and check the refill before and after the card lands. Keep device replay captures disabled unless required for that check.

For the archived campaign on iOS, run `bin/test integration_test/first_deal_test.dart --dart-define=PUZZLE_CATALOG=assets/puzzles/fool.json --flavor 'Tarot Squared' -d <device-id>` to replay all 25 levels and check retry, language and card acquisition. On Android, run `bin/test integration_test/first_deal_test.dart --dart-define=PUZZLE_CATALOG=assets/puzzles/fool.json -d <device-id>`.

## Local storage

Include one screenshot of each completed app feature or visible fix in the final response. Show the running app and keep the image accessible after worktree cleanup. Leave bulk capture flags off. Save other visualisations only when explicitly requested or strictly necessary.

If a check needs temporary files, run `bin/storage capture -- COMMAND`. It runs in a fresh working directory with `CAPTURE_DIR` and `TMPDIR` pointing there. Use absolute paths for tools outside that directory. Inspect the results within the command. The directory is removed on success or failure. Files on devices and writes to other locations are outside its scope.

For a feature screenshot, choose a new subdirectory under the task’s writable output directory outside the checkout. Use `bin/storage capture --keep NAME DESTINATION -- COMMAND`. The command must create the named file in the temporary directory. Only explicitly named PNG, JPG and WebP files are copied to a new destination outside the checkout. Keep originals and baselines separate.

Use `bin/storage apk` for ARM64 or add `--target android-x64` for x86-64. It keeps the installable `build/app/outputs/flutter-apk/app-debug.apk`. After a verified build in Git, it removes idle generated debug native libraries and an identical Gradle APK when safe. Use `--keep-intermediates` for incremental debugging. Use normal Flutter commands for releases and multi-architecture checks.

The Gradle wrapper uses the binary distribution. Matching Flutter launcher and SDK versions share one compiled tool across worktrees under `~/Library/Caches/GameArtifacts/flutter-tool`. If the shared cache is read-only, the launcher reuses a matching snapshot or builds in `.dart_tool/flutter-tool`. Xcode archive intermediates are temporary. The verified archive and build history survive cleanup.

Preview checkout-specific caches and Xcode intermediates with `bin/storage clean`. Inspect the list and run `bin/storage clean --apply` only while idle. Cleanup uses Git and `lsof`. Storage commands warn below 75 GiB free.

## Archive for iOS

For each new level, check its intended music in `test/campaign_audio_test.dart` against the cue in `lib/campaign/cascade_audio.dart` and the bundled FLAC file. The archive checks use macOS AVFoundation to decode audio and reject empty or silent files.

Before building, `bin/archive` runs `bin/check-archive` to check campaign cues, chapter artwork, cards, guides, campaign replays and the README level count. Run it separately to diagnose failures without creating an archive or counting a test build. Extend `bin/check-archive` when adding release checks. Use `bin/archive --skip-checks` to bypass these checks for one build. Archive verification still runs.

The Xcode scheme uses the project’s Flutter launcher to rewrite sibling header imports in the generated `Flutter.framework` to `<Flutter/Header.h>` before signing. The launcher can drop this patch once Flutter ships [framework-style imports](https://github.com/flutter/flutter/issues/60025).

The launcher also applies the [iOS audio plugin patches](ios/Flutter/patches) to project-local copies of the matching Swift packages. SoLoud links directly to Flutter and uses a text-based stub to link the three lifecycle functions exported by its bundled engine. On the supported iOS versions, `audio_session` reports the obsolete suspension field as null. Check whether the patches are still needed when updating either plugin.

Run `bin/flutter build ios --release --config-only --flavor 'Tarot Squared'` to prepare the workspace, then open `ios/Tarot Squared.xcworkspace` in Xcode and select the **Tarot Squared** scheme. Device builds and archives use automatic Apple Development signing with the team in `ios/Flutter/Signing.xcconfig`. Sign in to that team’s Apple developer account in Xcode. To select a different team locally, set `DEVELOPMENT_TEAM` in the ignored `ios/Flutter/Signing.local.xcconfig` file.

```xcconfig
DEVELOPMENT_TEAM = YOUR_TEAM_ID
```

Run `bin/archive` with Python 3 and Xcode installed. Xcode can update the development provisioning profile during the archive. The command checks the embedded profile and verifies the code signature before reporting success. Add `--open` to open the result in Organizer for distribution. Archives are written to `~/Developer/GameArtifacts/group.kleinfour.games.tarot/archives/`.

The next build number starts from the highest build number saved in the current checkout, saved in the primary checkout, or recorded for a verified signed archive. It adds one for each `bin/test` run that observed compilation and hasn’t been counted in a previous archive, plus one for the archive itself. Worktrees share the counter through `build/ios/archive-history.jsonl` in the primary checkout. A verified signed archive saves the new build number to the current checkout’s `pubspec.yaml`.

Use `bin/archive --patch`, `bin/archive --minor`, or `bin/archive --major` to bump the release version. Minor and major bumps ask for confirmation. Add `--no-codesign` to preview the next build number in a local unsigned archive without advancing the counter.
