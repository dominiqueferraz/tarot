# Tarot Squared

A tarot puzzle game for iOS and Android. The Flutter app lives at the repository root alongside the [mechanics reference](docs/mechanics.md), [product requirements](docs/product-requirements.md), [campaign plan](docs/campaign-001-220.md) and [deck artwork](deck/).

The Dart package name is `tarot_squared`. The iOS bundle ID and Android application ID are both `group.kleinfour.games.tarot`. `pubspec.yaml` holds the app version and saved build number.

Play opens an ascending campaign path. Tap a phase to see its illustration, scoring suits, objective, move limit and difficulty, then play it from the preview. The campaign opens with **The Fool’s Step**. The guide teaches matching traces, rectangles and wildcard corners in six strokes. Rectangles clear pieces of every suit inside and along their sides. Their outlines must stay clear of blocked cells. Each eligible target they cover gains one progress per cleared piece of the matching suit, with a bonus of 4 for targets inside or between corners. Light the trail marker by aiming Wand traces at it or enclosing it in a Wand square or rectangle. Settings offers English, Brazilian Portuguese and Spanish. Edit the locale resources in `lib/l10n/` and run `bin/flutter gen-l10n` to refresh the generated Dart code.

Clearing The Fool’s Step unlocks **Lamplighter**, where Cups fuel the quay lamp to 44 light. Clearing Lamplighter unlocks **High Water**, a 6 × 7 board where Cups fill the mill inlet with 32 units of water. High Water unlocks **The Mooring**, a wide 7 × 6 board where a Sword square links the two cords so an aimed cut reaches both. The Mooring unlocks **The Ferryman’s Fare**, an 8 × 8 board where the west pan needs 40 Coins and the east pan needs 48. After paying the fare, the Fool reaches **Market Day** and helps open a bread stall using Wands, Cups and Coins. Market Day unlocks **The Fair Split**, where Cups must bring both sluice floats to their marks on the same move. The Fair Split unlocks **From Behind**, where eastbound Wand traces feed a west-facing lamp. From Behind unlocks **Keep Me a Partner**, where the Fool fills the landing basin before the night fishing crew sets out. Keep Me a Partner unlocks **Night Fishing**, where the crew sets out once their lamp is lit and the boat is free. Night Fishing unlocks **The Broken Road**, where a water gap cuts through the road and Coins ring the far-bank bell. The Broken Road unlocks **One Impossible Step**, where the first pour sets up a single Leap to fill the drawbridge inlet. The Landing Light and Across the Weir introduce moving objectives. Across the Weir opens **Far Bank**, where Wands signal the skiff and Coins pay its fare. Far Bank unlocks **One Berth Between Them**, where Swords cut the quay cord and Leap reaches the inner boat’s fare.

The win dialog shows a fragment of the Fool’s journey the first time you clear each of the opening ten phases. Tap **The Fool** on the path to see the collected scene assemble. On the first clear of phase 012, the collected fragments slide into slots in the card frame. The abstract Fool card appears and the clear records ownership of Leap.

Five hearts show your lives on the campaign path and phase previews. Broken hearts mark spent lives. Running out of moves costs one life. When you leave an unfinished deal, you can keep playing or confirm that you want to spend a life and return to the path. Each spent life returns 20 minutes later, even while the app is closed. The timer below the hearts shows when the next life returns. At zero lives, you can browse the campaign while you wait to play or retry.

The home card uses the Moon (XVIII) from the Rider–Waite–Smith deck. The paper texture, suit shapes and ridge use the opening playtest artwork from the Arcana prototype archive.

## Author a puzzle

Edit [the puzzle catalog](assets/puzzles/fool.json). Entries appear in campaign order. A clear opens the next puzzle. Each entry has a stable `id`, a `scene` and a `textKey` for the title and objective.

- Write one or more nonempty `board` rows of equal length. The rows determine the board’s width and height. Use `W`, `C`, `S` and `O` for the suits, `.` or `#` for blocked cells and `L` for each fixture. Use `target` for one fixture or `targets` for several. Give each fixture a `cell`, scoring `suit`, progress `quota`, localized `label` key and optional `fade` amount per missed move. Set its `kind` to `marker`, `lantern`, `inlet`, `cord`, `pan`, `bell`, `barrel` or `skiff` to select its artwork and progress wording. The `scene` selects the illustration above the board. A square links two or more fixed targets at its corners, including targets with different scoring suits. Give the linked targets different quotas and verify a useful shared hit. Bells receive progress from their scoring suit, like other fixtures. On scenes with water gaps, `.` marks water and `#` marks stone. Other scenes show stone walls. Set moves, par and difficulty separately. [Linking rules](docs/mechanics.md#targets-and-links)
- Set `fillTogether: true` on a two-target deal that requires both targets to reach their quotas on the same stroke. A target that reaches its quota by itself settles one unit below the mark.
- Give a target `aimDirection` (`north`, `east`, `south` or `west`) to require that direction for a direct hit. Its arrow shows the approach. The target can serve as a wildcard corner and receive progress through a link.
- Use `ribbons` refill with one repeating string per column in arrival order or `guided` refill with a seed and positive suit weights. Put square and rectangle scoring and guided refill tuning in the catalog's shared `rules`. The `refillLowerRow` threshold scales from the six-row reference board.
- Add `leapFinish` to a single-marker deal to reserve its final pour for a loaned Leap. Give it a `target` cell, the progress at which the finish starts (`startAt`), and an example `path` with one jump. Supply a different `skipSuit` if the jumped cell holds pieces. The shared refill applies the finish constraints to new arrivals while the board and move checker handle ordinary strokes. Choose an opening and base refill that bring any still-occupied path cells into alignment by the time the finish starts. [Level 012 authoring example](docs/opening-deals.md#fool-012--one-impossible-step)
- Use `markerCircuit` for a moving target that starts when a fixed target reaches its quota. List its repeating `cells` from its starting berth and set the fixed prerequisite as the `gate`. The `leapPath` aims at the gate by default. Set `leapBerth` to aim the example at the moving target when it reaches a sheltered cell. [Far Bank authoring example](docs/opening-deals.md#fool-015--far-bank)
- Use `markerCircuits` for multiple routes in movement order. A route can shuttle between two berths. Omit `gate` when a marker can move and score from the opening. Omit `leapPath` for a route without a Leap hint. [Shared berth authoring example](docs/opening-deals.md#fool-016--one-berth-between-them)
- Add an optional `guide` with a cue of `match`, `square`, `rectangle`, `enclose`, `aim`, `wildcard`, `linkSquare` or `linkedAim`. Each step uses coordinates separated by spaces, a hint position `[x, y, tail]` in board units, and one arrival string per column. Columns are labeled A through Z, then AA, AB and onward. List exactly the pieces the move needs to replace in each column, from the lowest vacancy up. Replay authored guides and solutions with `bin/test`.
- Add titles, objectives and target names to the ARB files in [lib/l10n](lib/l10n/). Define new keys in [puzzle_definition.dart](lib/fool/puzzle_definition.dart), map them to the generated getters in [puzzle_presentation.dart](lib/fool/puzzle_presentation.dart), and run `bin/flutter gen-l10n`.
- Edit the SVGs in [assets/art](assets/art/) for symbols, scenery and story figures. Adjust spacing, timing, palette and scene placement in [design_tokens.dart](lib/design_tokens.dart).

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
- On Android, run `bin/flutter run -d <device-id>`. To build a debug APK, run `bin/flutter build apk --debug`. Android release signing is pending.

On iOS, run `bin/test integration_test/first_deal_test.dart --flavor 'Tarot Squared' -d <device-id>` to replay the main route and verify language settings, progress, life storage and offline refill. Use `integration_test/far_bank_test.dart` and `integration_test/shared_berth_test.dart` to replay their respective levels in each theme. On Android, run `bin/test integration_test/first_deal_test.dart -d <device-id>`.

## Archive for iOS

The Xcode scheme uses the project’s Flutter launcher to rewrite sibling header imports in the generated `Flutter.framework` to `<Flutter/Header.h>` before signing. The launcher can drop this patch once Flutter ships [framework-style imports](https://github.com/flutter/flutter/issues/60025).

Run `bin/flutter build ios --release --config-only --flavor 'Tarot Squared'` to prepare the workspace, then open `ios/Tarot Squared.xcworkspace` in Xcode and select the **Tarot Squared** scheme. Device builds and archives use automatic Apple Development signing with the team in `ios/Flutter/Signing.xcconfig`. Sign in to that team’s Apple developer account in Xcode. To select a different team locally, set `DEVELOPMENT_TEAM` in the ignored `ios/Flutter/Signing.local.xcconfig` file.

```xcconfig
DEVELOPMENT_TEAM = YOUR_TEAM_ID
```

Run `bin/archive` with Python 3 and Xcode installed. Xcode can update the development provisioning profile during the archive. The command checks the embedded profile and verifies the code signature before reporting success. Add `--open` to open the result in Organizer for distribution. Archives are written to `build/ios/archives/`.

The next build number starts from the highest build number saved in the current checkout, saved in the primary checkout, or recorded for a verified signed archive. It adds one for each `bin/test` run that observed compilation and hasn’t been counted in a previous archive, plus one for the archive itself. Worktrees share the counter through `build/ios/archive-history.jsonl` in the primary checkout. A verified signed archive saves the new build number to the current checkout’s `pubspec.yaml`.

Use `bin/archive --patch`, `bin/archive --minor`, or `bin/archive --major` to bump the release version. Minor and major bumps ask for confirmation. Add `--no-codesign` to preview the next build number in a local unsigned archive without advancing the counter.
