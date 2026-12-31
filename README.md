# Tarot Squared

A tarot puzzle game for iOS and Android. Phones play in portrait. Tablets and the unfolded Duo also support landscape. The Flutter app lives at the repository root alongside the [mechanics reference](docs/mechanics.md), [product requirements](docs/product-requirements.md), [campaign plan](docs/campaign.md), [all design documents](docs/README.md) and [deck artwork](assets/decks/).

The Dart package name is `tarot_squared`. The iOS bundle ID and Android application ID are both `group.kleinfour.games.tarot`. `pubspec.yaml` holds the app version and saved build number.

Play resumes an unfinished deal or opens the path through 260 playable levels. The first 24 levels follow the Fool. Its ordinary pieces are the single pips of Wands, Cups, Swords and Coins. The opening goal counts Cups. Trace two Wands to let a Cup fall into the fourth corner of a square, then draw the square and a large Swords rectangle. Later boards introduce fixed hatched obstacles, blank cards that hold traced pips, numbered card powers, crystallising Salt and diamonds. The first ten clears award journey fragments. Tap the Fool to reshuffle the board. See the [campaign schedule](docs/campaign.md#playable-fool-schedule) for the first appearance of each rule. Earning the Fool unlocks the [Arcana reserve](docs/mechanics.md#arcana-reserve). [Rules and turn order](docs/mechanics.md#playable-fool-prologue) · [Chapter levels](docs/levels/00-the-fool.md)

How to Play opens from the path or the board. The [index](docs/product-requirements.md#how-to-play) shows learned rules relevant to the current stop or the deal being played. A replay uses that deal’s teaching sequence. Overflowing lessons and the index each have their own visible scrollbar. Swipe through the demonstrations or choose a lesson from the index. Reduced motion shows a still example. Forty-eight levels include [companion goals](docs/campaign.md#companion-goals).

The Magician leads levels 025–050 through a winter city. Earlier rules return alongside Sulfur, stone walls, mixed-element traces, suit-stamped blanks and her Transmute power. [Magician levels and playtest evidence](docs/levels/01-the-magician.md#element-campaign)

Inside the City Archive, the Popess helps the traveller reconstruct the road to the Empress’s orchard. Their chapter spans 051–075. [Archive levels and replays](docs/levels/02-the-popess.md)

The Empress rules the royal orchard in levels 076–100. Copper matures into Coin. [Vines](docs/mechanics.md#playable-orchard) trap cards and spread when left uncut. Grow promotes neighbouring cards, and the press holds a filled card in position. [Empress levels](docs/levels/03-the-empress.md)

The Emperor, a Black bridge builder, leads the crew in levels 101–120. Iron links into barriers at the gatehouse. Order sets off every numbered card already on the board. The first orchard cart crosses the repaired bridge at 120. [Bridge levels](docs/levels/04-the-emperor.md)

The Pope guides the traveller from the foundry to the bell tower in levels 121–140. Strike Tin to gather aligned metals. Each of the Bell’s three hits sends an Echo. The Pope’s Rite repeats a numbered blast after the fall. [Foundry levels](docs/levels/05-the-pope.md)

In levels 141–160, the Lovers restore the crossing together. Strike Silver to hit the mirror position across the row. Drag a numbered card to the heart, or the heart to the card, to fire it from the heart. [The Two Banks](docs/levels/06-the-lovers.md)

In [The Chariot](docs/levels/07-the-chariot.md), clear paths beneath Lead and bring two foals to the harness. End a matching trace on Ink or hit it directly to contain each spill.

In [Justice](docs/levels/08-justice.md), break Gold into nuggets, guide the magpie along Coins, fire a Ten along both axes and tap Justice to raise every numbered card by one.

In [The Hermit](docs/levels/09-the-hermit.md), turn Phosphorus black, change suits at every step with the moth and use Solitude to clear isolated pips.

In [Wheel of Fortune](docs/levels/10-wheel-of-fortune.md), follow a palm squirrel into the clock tower. Fire Antimony up through the mechanism and turn the board to restart the harbour clock.

In [Strength](docs/levels/11-strength.md), line up the lion’s jumps to reach its den. Align Zinc, trace elastic bands and spin the sword to reopen the valley road.

Five hearts show your lives on the campaign path and phase previews. Broken hearts mark spent lives. Running out of moves costs one life. When you leave an unfinished deal, you can keep playing or confirm that you want to spend a life and return to the path. Each spent life returns 20 minutes later, even while the app is closed. The timer below the hearts shows when the next life returns. At zero lives, you can browse the campaign while you wait to play or retry.

The paper texture, suit shapes and ridge use the opening playtest artwork from the Arcana prototype archive.

## Author a puzzle

Follow the [level plan](docs/levels/README.md#making-a-level) before editing the [element catalog](assets/puzzles/elements.json). Set the opening, scene, text key, [goals](docs/mechanics.md#campaign-goals), difficulty, move limit and reference seed. Follow the [live refill rules](docs/mechanics.md#refill-variety). The catalog’s top-level `version` identifies the JSON format. Use `PuzzleCatalog.boardVersion` for [save compatibility](docs/mechanics.md#moves-lives-and-progress) and replay evidence. The [loader](lib/fool/puzzle_definition.dart) derives both star thresholds from `moves`.

| Board symbols | Meaning |
|---|---|
| `W C S O` | Wands, Cups, Swords and Coins, in that order. Set a suited card’s rank by coordinate in `openingValues`. |
| `.` and `_` | Square hatch and an ordinary blank |
| `<` and `>` | [Triangular hatches](docs/mechanics.md#playable-fool-prologue) sliding left and right. Place them separately near the sides, below a playable cell, with an open landing beside each slope. |
| `a u m` | Fresh Salt, fresh Sulfur and Mercury |
| `#` followed by a strength | One stone cell |
| `H K Y N` | Suit-stamped blanks in the suit order above |
| `!` and `=` | Cracked blank and press |
| `r l i` | Copper ore, molten Copper and ingot |
| `I J t z p` | Fresh Iron, warped Iron, Tin, Silver and Lead |
| `q n` | Gold ingot and nugget. Use `n` for the collection goal. |
| `~ % x y` | White, red, violet and black Phosphorus. Use `~` for the collection goal and `phosphorusEvery` for the refill interval. |
| `\|` | [Bell](docs/mechanics.md#the-bell). Set the shared hit goal to three times the number of Bells. |
| `@` | Antimony. Set `antimonyEvery` for refills. |
| `+` | Zinc. Set `zincEvery` for refills. |
| `:` | Place two ends per [elastic pair](docs/mechanics.md#elastic-bands). The goal is half the opening end count. |
| `✿` | [Flower](docs/mechanics.md#flowers). Use `flower` for the goal. The current catalog rejects the old `flowers` overlay. |
| `[ ] ?` | Shield, Cogwheel and Mirror. Give each [directional obstacle](docs/mechanics.md#directional-obstacles) a cell entry in `facing` using [north, east, south, west](lib/fool/stroke.dart) in order from 0 to 3. |
| `*` | [Wildcard ball](docs/mechanics.md#wildcard-balls). |
| `F M P Q E R V L T U Z & $` | Fool, Magician, Popess (row or column), Empress, Emperor, Pope, Lovers, Chariot, Justice, Hermit, Wheel and Strength |

Use `maxRank` for authored numbers and blank construction. [Random drops](docs/mechanics.md#refill-variety) follow the campaign unlocks even when this value is zero. Use `I` for destroyed Iron segments. Rank goals belong to older saves. Supply fields include column intervals such as `silverEvery` and trump draw positions such as `loversArrival`. See the [tile and level definitions](lib/fool/element_level.dart).

List each card held by a [vine](docs/mechanics.md#playable-orchard) once in `"vines": ["B4", "E1", "D1"]`. List stained squares in `"ink": ["B2", "C2", "F5", "F6"]`. For a [growing obstacle goal](docs/mechanics.md#playable-fool-prologue), add `"vine"` or `"ink"` to `"goals"` with the exact opening count. For example, the four stained squares above use `"ink": 4`.

List Scroll and Shutter coordinates in `scrolls` and `shutters`. Use the singular goal keys `scroll` and `shutter` and count each placement once. For `canals`, give each ordered route as a space-separated string of coordinates. For `canal`, add up the lengths of the routes after skipping the first two cells of each. With `gilding` enabled, count every non-water cell for `gilding`. Check the [loader constraints](lib/fool/element_level.dart) and [campaign goal rules](docs/mechanics.md#campaign-goals) together.

Use the same coordinates as the saved touch replays. Put required strokes in `lesson`. Set `optionalGuide` to true for a skippable lesson. For examples offered during free play, check the current deal’s `suggestions` and [live teaching requirements](docs/product-requirements.md#teaching). Record Revolution by repeating the Wheel cell twice for clockwise or three times for counterclockwise. Record Attraction with the heart first and the numbered card second. [Level authoring](docs/levels/README.md) · [Schedule](docs/campaign.md#schedule)

### Follow a move through the code

| Question | Start here |
|---|---|
| Which paths can the player draw or select? | [Pointer input](lib/fool/element_page_input.dart), [accessible actions](lib/fool/element_page_drawing.dart) and `ElementDeal.inspect` in the [engine](lib/fool/element_deal.dart) |
| What happens after release? | `ElementDeal.play`, [effect waves](lib/fool/element_cascade.dart), [gravity](lib/fool/element_gravity.dart) and [playback](lib/fool/element_page_playback.dart) |
| Where does behavior come from? | [Object policies and specialized handlers](docs/mechanics.md#object-classification). Regenerate [object types](lib/fool/object_types.dart) from the registry after an approved change. |
| Why does a move appear in one run and disappear in another? | Compare the opening, pace, refill seed and saved state in [ActiveDeal](lib/fool/active_deal.dart). Keep [historical replay policies](test/replay_deal.dart) separate from live play. |
| Which examples are still valid? | [Current routes](test/campaign_routes_test.dart) check outcomes and selected moves. [Guide tests](test/element_help_ui_test.dart) check what the player can see. |

### Artwork

- The [game artwork](assets/art/) includes lossless watercolor board sprites and painted scenery in WebP. Adjust spacing, timing, palette and scene placement in [design_tokens.dart](lib/design_tokens.dart).
- Follow the [artwork workflow](docs/artwork.md) for chapter paintings, gameplay panoramas, Path artwork and collectible cards. It includes reference sets, export sizes and checks for the launch crop.
- The app bundles the [engraved Marseille deck](docs/deck-reference.md#engraved-deck).

## Run and check

Use Flutter 3.50 and Python 3. Run `bin/flutter doctor` to check the Xcode and Android SDK toolchains. Use `bin/flutter` for commands in this repository so the generated iOS plugin registrar goes into the Tarot Squared target. The launcher uses the Flutter SDK on PATH or the directory specified by `FLUTTER_ROOT`. From the repository root, run the following commands.

```sh
bin/flutter pub get
bin/flutter gen-l10n
bin/flutter analyze
bin/flutter devices
```

- On iOS, run `bin/flutter run --flavor 'Tarot Squared' -d <device-id>` to select the app's Xcode scheme.
- Add `--dart-define=TAROT_DEBUG_OPTIONS=true` to a playtest build to show **Play locked levels** in the **Game** tab of Settings. It starts on at each launch. Playing ahead leaves campaign and help progress intact and uses the normal lives rules. `bin/archive` disables debug options.
- For human calibration, see [recording and exporting playthroughs](docs/playthrough-diagnostics.md).
- On Android, run `bin/flutter run -d <device-id>`. To build a debug APK, run `bin/storage apk`. Android release signing is pending.

Generate localizations before analysis in a fresh worktree. Select test files for the change using [level validation](docs/product-requirements.md#level-validation). Bare `bin/test` includes calibration. Run calibration only for changes that can affect it.

Run `bin/test test/element_{board,fool,haptics,help,lessons,reserve}_ui_test.dart` for the six independent element interface suites. Select individual files for narrower changes. The board UI harness runs in `bin/test`. Run `bin/test test/board_ui_test.dart` for the [layout stress cases](docs/product-requirements.md#level-validation), rotation and folding. It checks square cells, rail and counter spacing, readout typography, suit and rank artwork, accessible target labels, and alignment after a marker moves. The harness checks that the paintings fill the gameplay viewport and that the chapter character stays clear of the plaque and the tray in both arrangements. The redesigned and archived levels use the same scene checks during device replays. Only if visual evidence is required, use `--dart-define=CAPTURE_TAROT_UI=true` to capture the archived reference levels and redesigned openings.

For the playable element campaign, run `bin/test test/element_play_calibration_test.dart` to generate the 260-level blind campaign reports at `build/element-targets.csv` and `build/element-choices.csv`. Use `bin/test test/campaign_routes_test.dart` for all recorded outcomes. Run `bin/test test/move_resolution_test.dart` for input timing and wave feedback. On a separate iPhone simulator, run the relevant device suite with a command such as `bin/test integration_test/element_campaign_test.dart --flavor 'Tarot Squared' -d <device-id>`. Chapter suites check selected openings and interactions. Keep scene captures off for routine checks. The Android device command omits the flavor.

The element UI tests replay the Four made during Sulfur burnout on level 030 and check the refill before and after the card lands. Keep device replay captures disabled unless required for that check.

## Local storage

Include one screenshot of each completed app feature or visible fix in the final response. Show the running app and keep the image accessible after worktree cleanup. Leave bulk capture flags off. Save other visualisations only when explicitly requested or strictly necessary.

If a check needs temporary files, run `bin/storage capture -- COMMAND`. It runs in a fresh working directory with `CAPTURE_DIR` and `TMPDIR` pointing there. Use absolute paths for tools outside that directory. Inspect the results within the command. The directory is removed on success or failure. Files on devices and writes to other locations are outside its scope.

For a feature screenshot, choose a new subdirectory under the task’s writable output directory outside the checkout. Use `bin/storage capture --keep NAME DESTINATION -- COMMAND`. The command must create the named file in the temporary directory. Only explicitly named PNG, JPG and WebP files are copied to a new destination outside the checkout. Keep originals and baselines separate.

Use `bin/storage apk` for ARM64 or add `--target android-x64` for x86-64. It keeps the installable `build/app/outputs/flutter-apk/app-debug.apk`. After a verified build in Git, it removes idle generated debug native libraries and an identical Gradle APK when safe. Use `--keep-intermediates` for incremental debugging. Use normal Flutter commands for releases and multi-architecture checks.

The Gradle wrapper uses the binary distribution. Matching Flutter launcher and SDK versions share one compiled tool across worktrees under `~/Library/Caches/GameArtifacts/flutter-tool`. If the shared cache is read-only, the launcher reuses a matching snapshot or builds in `.dart_tool/flutter-tool`. Xcode archive intermediates are temporary. The verified archive and build history survive cleanup.

On macOS, `bin/test` shares Flutter’s host build hooks across Tarot worktrees in `~/Library/Caches/GameArtifacts/tarot-host`. The first run compiles the SoLoud C++ audio library. The launcher passes the two known host hooks a stable system tool path and a package configuration for their dependencies. The cache accounts for native sources, hook code, settings, compiler and SDK. Flutter checks dependencies and outputs under its own locks. New hook packages and unsupported layouts fall back to the checkout. Device and archive builds use the normal target-specific hooks. Run `python3 -m unittest discover -s test -p test_host_hooks.py` to check cache selection.

Preview checkout-specific caches and Xcode intermediates with `bin/storage clean`. Inspect the list and run `bin/storage clean --apply` only while idle. Cleanup uses Git and `lsof`. Storage commands warn below 75 GiB free.

## Archive for iOS

For each new level, check its intended music in `test/campaign_audio_test.dart` against the cue in `lib/campaign/cascade_audio.dart` and the bundled FLAC file. The archive checks use macOS AVFoundation to decode audio and reject empty or silent files.

`bin/archive` builds and verifies the archive without running tests. Run `swift bin/check-audio.swift assets/audio/*.flac` to check audio files separately.

The Xcode scheme uses the project’s Flutter launcher to rewrite sibling header imports in the generated `Flutter.framework` to `<Flutter/Header.h>` before signing. The launcher can drop this patch once Flutter ships [framework-style imports](https://github.com/flutter/flutter/issues/60025).

The launcher also applies the [iOS audio plugin patches](ios/Flutter/patches) to project-local copies of the matching Swift packages. SoLoud links directly to Flutter and uses a text-based stub to link the three lifecycle functions exported by its bundled engine. On the supported iOS versions, `audio_session` reports the obsolete suspension field as null. Check whether the patches are still needed when updating either plugin.

Run `bin/flutter build ios --release --config-only --flavor 'Tarot Squared'` to prepare the workspace, then open `ios/Tarot Squared.xcworkspace` in Xcode and select the **Tarot Squared** scheme. Device builds and archives use automatic Apple Development signing with the team in `ios/Flutter/Signing.xcconfig`. Sign in to that team’s Apple developer account in Xcode. To select a different team locally, set `DEVELOPMENT_TEAM` in the ignored `ios/Flutter/Signing.local.xcconfig` file.

```xcconfig
DEVELOPMENT_TEAM = YOUR_TEAM_ID
```

Run `bin/archive` with Python 3 and Xcode installed. Xcode can update the development provisioning profile during the archive. The command checks the embedded profile and verifies the code signature before reporting success. Add `--open` to open the result in Organizer for distribution. Archives are written to `~/Developer/GameArtifacts/group.kleinfour.games.tarot/archives/`.

The next build number starts from the highest build number saved in the current checkout, saved in the primary checkout, or recorded for a verified signed archive. It adds one for each `bin/test` run that observed compilation and hasn’t been counted in a previous archive, plus one for the archive itself. Worktrees share the counter through `build/ios/archive-history.jsonl` in the primary checkout. A verified signed archive saves the new build number to the current checkout’s `pubspec.yaml`.

Use `bin/archive --patch`, `bin/archive --minor`, or `bin/archive --major` to bump the release version. Minor and major bumps ask for confirmation. Add `--no-codesign` to preview the next build number in a local unsigned archive without advancing the counter.
