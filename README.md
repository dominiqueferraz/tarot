# Tarot Squared

A portrait-only tarot puzzle game for iOS and Android. The Flutter app lives at the repository root alongside the [mechanics reference](docs/mechanics.md), [product requirements](docs/product-requirements.md), [campaign plan](docs/campaign.md), [all design documents](docs/README.md) and [deck artwork](assets/decks/).

The Dart package name is `tarot_squared`. The iOS bundle ID and Android application ID are both `group.kleinfour.games.tarot`. `pubspec.yaml` holds the app version and saved build number.

Play opens an ascending campaign path. Tap a phase to see its illustration, scoring suits, objective, move limit and difficulty, then play it from the preview. The campaign opens with **The Fool’s Step**. The guide teaches matching traces, rectangles and wildcard corners in six strokes. Rectangles clear pieces of every suit inside and along their sides. Their outlines must stay clear of blocked cells. Each eligible target they cover gains one progress per cleared piece of the matching suit, with a bonus of 4 for targets inside or between corners. Light the trail marker by aiming Wand traces at it or enclosing it in a Wand square or rectangle. Settings offers English, Brazilian Portuguese and Spanish. Edit the locale resources in `lib/l10n/` and run `bin/flutter gen-l10n` to refresh the generated Dart code.

The prologue has 25 fixed boards. Normal deals allow 24–36 moves. Lamplighter teaches water at 002. A Fair Fare teaches pips and ranked requests at 006. On those boards, non-scoring traces gather same-suit pips into a single card at the end of the line, such as the Two of Coins. A pan, cord, lamp, or other existing fixture can request a card. Its artwork and position identify the marker, its pips show the requested rank, and its counter shows progress and the quota. One pip requests the Ace of its suit. On boards with grouping, an aimed trace delivers its last card when it matches. An area clear can deliver several matching cards at once. A rectangle with unequal sides can use one fixed marker when its other three corners match. Squares can use up to three fixed markers, and from 006 they accept different suits at their ordinary corners. The Mooring teaches diamonds at 011. Four same-suit pieces at the tips clear that suit across the board. Only matching pieces cleared inside or along the diamond score.

The first ten clears award fragments of the Fool’s journey. The Drawbridge lends Link at 016 and awards the Fool card on its first clear. Arm Link from the Power Deck and close a square through two or three fixed markers. An aimed hit can then serve linked markers according to what they accept. The Landing Light introduces moving targets at 021. The Traveller closes the prologue at 025 with fixed landing goals and a moving ferry.

Five hearts show your lives on the campaign path and phase previews. Broken hearts mark spent lives. Running out of moves costs one life. When you leave an unfinished deal, you can keep playing or confirm that you want to spend a life and return to the path. Each spent life returns 20 minutes later, even while the app is closed. The timer below the hearts shows when the next life returns. At zero lives, you can browse the campaign while you wait to play or retry.

The home card uses the Moon (XVIII) from the Rider–Waite–Smith deck. The paper texture, suit shapes and ridge use the opening playtest artwork from the Arcana prototype archive.

## Author a puzzle

Assign first appearances using the [required mechanic cadence](docs/product-requirements.md#mechanic-introduction-cadence) and the [schedule](docs/campaign.md#schedule). Use [water-gap footprints](docs/product-requirements.md#board-obstacles) in the first few levels. This section describes the rules the app ships today. [The adopted rules still to build](docs/mechanics.md#build-status)

Edit [the puzzle catalog](assets/puzzles/fool.json). Entries appear in campaign order. A clear opens the next puzzle. Each entry has a stable `id`, a `scene` and a `textKey` for the title and objective.

- Write one or more nonempty `board` rows of equal length. The rows determine the board’s width and height. Use `W`, `C`, `S` and `O` for the suits, `.` for water, `#` for stone where taught, and `L` for a fixture. Give a different starting layout its own level ID. Use `target` for one fixture or `targets` for several. Give each fixture a `cell`, scoring `suit`, progress `quota`, localized `label` key and optional `fade` amount per missed move. Set its `kind` to `marker`, `lantern`, `inlet`, `cord`, `pan`, `bell`, `barrel` or `skiff` to select its artwork and progress wording. To give a fixture a ranked request, keep its cell, label, and kind. Supply `requirements` in place of `suit`, using one suit key and a rank from Ace (1) to Five (5). Set `quota` to the number of matching cards the fixture needs. It defaults to one for a ranked request. A target authored with `suit` accepts the Ace, including on boards that also request higher ranks. Boards with ranked markers group pips at the end of non-scoring traces. Use `openingValues` when a lesson needs numbered starting pieces. The `scene` selects the illustration above the board. Bells receive progress from their scoring suit, like other fixtures. Set moves, par and difficulty separately.
- Set `fillTogether: true` on a two-target deal that requires both targets to reach their quotas on the same stroke. A target that reaches its quota by itself settles one unit below the mark.
- Give a target `aimDirection` (`north`, `east`, `south` or `west`) to require that direction for a direct hit. Its arrow shows the approach. A square or rectangle can use the fixed target as a wildcard corner. The target can receive progress through Link.
- Use `ribbons` refill with one repeating string per column in arrival order or `guided` refill with a seed and positive suit weights. Put area scoring and guided refill tuning in the catalog’s shared `rules`. For the shipped catalog, `stockRefill` selects seeded blocks of the specified supply before each block restarts. Set `diamondFrom` and `mixedSquaresFrom` to the first levels that enable those moves. The `refillLowerRow` threshold scales from the six-row reference board.
- Set `link` to `loaned` on The Drawbridge or `dealt` on a later level that supplies the Fool. Verify a reachable qualifying square and an aimed hit that helps the linked goals.
- List a moving target’s repeating `cells` with `markerCircuit`. Its first cell is the starting berth. With no `gate`, it can move and score from the opening. A gate names a fixed prerequisite. Author every berth of a skiff circuit as water (`.`), including its starting cell. Leave a scoring approach from the bank at each berth. Use `markerCircuits` for several authored routes and preserve their order.
- Add an optional `guide` with a cue of `match`, `square`, `rectangle`, `diamond`, `enclose`, `aim`, `merge`, `exactAim`, `exactSquare`, `wildcard`, `waterRoute`, `waterEnclose`, `linkSquare` or `linkedAim`. Each step uses coordinates separated by spaces, a hint position `[x, y, tail]` in board units, and one arrival string per column. Columns are labeled A through Z, then AA, AB and onward. List exactly the pieces the move needs to replace in each column, from the lowest vacancy up. Replay authored guides and solutions with `bin/test`.
- Add titles, objectives and target names to the ARB files in [lib/l10n](lib/l10n/). Define new keys in [puzzle_definition.dart](lib/fool/puzzle_definition.dart), map them to the generated getters in [puzzle_presentation.dart](lib/fool/puzzle_presentation.dart), and run `bin/flutter gen-l10n`.
- Edit the SVGs in [assets/art](assets/art/) for symbols, scenery and story figures. Adjust spacing, timing, palette and scene placement in [design_tokens.dart](lib/design_tokens.dart).
- The illustrated launch previews and live boards share the paintings in [assets/art/scenes](assets/art/scenes/) and the [Fool sprite](assets/art/fool.webp). The same sprite appears on Home and the campaign map.
- [Asset decks](assets/decks/) groups each deck's manifest and artwork. The app bundles the three playable decks’ `illustrations/` directories. The source SVGs and contact sheets support authoring and exports.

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
- Add `--dart-define=TAROT_DEBUG_OPTIONS=true` to a playtest build to show **Play locked levels** in Settings. The switch starts off each time the app launches. Playing ahead leaves campaign and help progress intact and uses the normal lives rules. `bin/archive` disables debug options.
- To playtest the [adopted rules](docs/mechanics.md#build-status) on 001–024, add `--dart-define=PUZZLE_CATALOG=assets/puzzles/marks.json`. In that catalog, `rankLimit` enables the rules, `ranks` rows give opening ranks, `F` places the Fool on an opening board, ribbon cards can carry a rank such as `W2`, guided refill takes rank weights and a limit on ready `diamonds`, a target takes a `suit` and `quota` in pips or a sequence of `requests` such as `O C O` in place of those fields, a guided suit request uses the `suitAim` cue, and `powers` and `pivots` enable those rules on a level. See the [target rules](docs/mechanics.md#targets) for how suit requests advance. Campaign progress is shared with the shipped catalog on the same device. The ranked catalog reads the circuit cells as a roaming area after any guided movements. Saved ranked replays prefix two-tap rank-ups with `RANK`.
- On Android, run `bin/flutter run -d <device-id>`. To build a debug APK, run `bin/flutter build apk --debug`. Android release signing is pending.

The difficulty checker covers both catalogs in `bin/test`. For a ranked level, run `bin/test test/ranked_difficulty_test.dart --plain-name 'ranked difficulty 006' --reporter expanded`. Use `test/campaign_difficulty_test.dart` with `--plain-name 'difficulty 006'` for the shipped catalog. Full runs write `build/ranked-difficulty.txt` and `build/campaign-difficulty.txt`. Review [saved ranked routes](test/marks_replays.dart), [shipped routes](test/campaign_replays.dart), and [calibration rules](docs/product-requirements.md#level-validation) alongside the profiles.

The board UI harness runs in `bin/test`. Run `bin/test test/board_ui_test.dart` for the catalog matrix across card editions, languages, portrait phone and tablet layouts, and large text. It checks square cells, rail and counter spacing, readout typography, suit and rank artwork, accessible target labels, and alignment after a marker moves. The device replay uses the same checks on each opening board.

On iOS, run `bin/test integration_test/first_deal_test.dart --flavor 'Tarot Squared' -d <device-id>` to replay all 25 levels in each theme and check retry, language and card acquisition. On Android, run `bin/test integration_test/first_deal_test.dart -d <device-id>`.

## Archive for iOS

The Xcode scheme uses the project’s Flutter launcher to rewrite sibling header imports in the generated `Flutter.framework` to `<Flutter/Header.h>` before signing. The launcher can drop this patch once Flutter ships [framework-style imports](https://github.com/flutter/flutter/issues/60025).

Run `bin/flutter build ios --release --config-only --flavor 'Tarot Squared'` to prepare the workspace, then open `ios/Tarot Squared.xcworkspace` in Xcode and select the **Tarot Squared** scheme. Device builds and archives use automatic Apple Development signing with the team in `ios/Flutter/Signing.xcconfig`. Sign in to that team’s Apple developer account in Xcode. To select a different team locally, set `DEVELOPMENT_TEAM` in the ignored `ios/Flutter/Signing.local.xcconfig` file.

```xcconfig
DEVELOPMENT_TEAM = YOUR_TEAM_ID
```

Run `bin/archive` with Python 3 and Xcode installed. Xcode can update the development provisioning profile during the archive. The command checks the embedded profile and verifies the code signature before reporting success. Add `--open` to open the result in Organizer for distribution. Archives are written to `build/ios/archives/`.

The next build number starts from the highest build number saved in the current checkout, saved in the primary checkout, or recorded for a verified signed archive. It adds one for each `bin/test` run that observed compilation and hasn’t been counted in a previous archive, plus one for the archive itself. Worktrees share the counter through `build/ios/archive-history.jsonl` in the primary checkout. A verified signed archive saves the new build number to the current checkout’s `pubspec.yaml`.

Use `bin/archive --patch`, `bin/archive --minor`, or `bin/archive --major` to bump the release version. Minor and major bumps ask for confirmation. Add `--no-codesign` to preview the next build number in a local unsigned archive without advancing the counter.
