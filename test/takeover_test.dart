import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';

class _Seed extends Fake implements Random {
  _Seed(this.value);
  final int value;
  @override
  int nextInt(int max) => value;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    art = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });

  for (final (level, seed, remaining, route) in [
    (
      200,
      1,
      1,
      'C1 D1;C1 D1;E1 F1;B2 B3;F2 F3;C1 D1;C1 D1;D1 D2;E1 F1;F1 F2;E1 F1;E1 F1;E1 F1;B5 B6;B4 B5;B4 B5;B4 B5;B4 B5;E7 F7;E6 E7;E6 E7;E7 F7;D6 E6;D6 E6;E6 E7;D6 E6;D6 E6;D6 E6;E6 E7;E6 E7;F7 F8;F7 F8;F7 F8;F7 F8;F7 F8',
    ),
    (
      112,
      33,
      5,
      'G1 H1;G1 H1;C2 D2;D2 E2;H2 H3;H1 H2;C4 C5;C2 C3;C1 C2;C1 C2;G1 H1;C2 C3;D4 D5;D1 D2;D1 D2;C1 C2;C2 C3;C1 C2;C7 D7;D2 E2;A8 B8;B8 C8;B2 C2;C4;B2 C2;C1 D1;B4 C4;C3 D3;B3;B3 B4;B3 C3',
    ),
  ]) {
    test('a numbered response can hit the growth on $level', () {
      final d = ActiveDeal(
        catalog.puzzles[level - 1],
        null,
        refillRandom: _Seed(seed),
      ).elements;
      for (final step in route.split(';').take(18)) {
        expect(d.play(step.split(' ').map(d.size.parseCell).toList()), isTrue);
      }
      final cell = d.size.parseCell(level == 112 ? 'C2' : 'B5');
      final action = d.inspect([cell])!;
      expect(d.board[cell].numbered, isTrue);
      expect(d.usesOptionalPower(action), isFalse);
      expect(
        action.resolutions.any(
          (wave) =>
              level == 112 ? wave.vineHits.isNotEmpty : wave.inkHits.isNotEmpty,
        ),
        isTrue,
      );
      expect(d.play([cell]), isTrue);
      expect(d.takenOver, isFalse);
    });

    test('growth takes over $level on the last playable action', () {
      final d = ActiveDeal(
        catalog.puzzles[level - 1],
        null,
        refillRandom: _Seed(seed),
      ).elements;
      for (final step in route.split(';')) {
        expect(d.takenOver, isFalse);
        expect(
          d.play(
            step.split(' ').map(d.size.parseCell).toList(),
            showSpread: true,
          ),
          isTrue,
          reason: step,
        );
      }
      expect(d.takenOver, isTrue);
      expect(d.finished, isTrue);
      expect(d.won, isFalse);
      expect(d.remaining, remaining);
      expect(d.stars, 0);
      expect(d.options(), isEmpty);
      if (level == 112) {
        expect(d.scrolls, isNotEmpty);
        expect(d.vines.intersection(d.scrolls), isEmpty);
      }
      final spread = level == 200 ? d.stains : d.vines;
      for (final (i, tile) in d.board.indexed) {
        final blocked =
            tile.fixedObstacle ||
            tile == ElementTile.water ||
            d.occupied(i) ||
            tile.trump ||
            d.scrolls.contains(i) ||
            d.shutters.contains(i) ||
            d.flowers.contains(i);
        if (blocked) {
          expect(spread, isNot(contains(i)), reason: tile.name);
        } else {
          expect(spread, contains(i), reason: tile.name);
        }
      }
    });

    for (final locale in AppLocalizations.supportedLocales) {
      for (final reduced in [false, true]) {
        testWidgets('takeover $level in $locale with reduced motion $reduced', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(393, 852);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final puzzle = catalog.puzzles[level - 1];
          final active = ActiveDeal(puzzle, null, refillRandom: _Seed(seed));
          final deal = active.elements;
          final steps = route.split(';');
          final number = steps.length;
          List<int> cells(String step) =>
              step.split(' ').map(deal.size.parseCell).toList();
          for (final step in steps.take(number - 1)) {
            expect(deal.play(cells(step)), isTrue);
          }
          final lives = LifePool();
          addTearDown(lives.dispose);
          await tester.pumpWidget(
            RepaintBoundary(
              key: const Key('campaign-replay-surface'),
              child: MaterialApp(
                locale: locale,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: GameMotion(
                  fast: false,
                  onFastModeChanged: (_) {},
                  child: MediaQuery(
                    data: MediaQueryData.fromView(tester.view)
                        .copyWith(disableAnimations: reduced),
                    child: ElementPage(
                      active: active,
                      puzzle: puzzle,
                      artwork: art,
                      lives: lives,
                      onClear: (_) {},
                      helpProgress: HelpProgress(
                        catalog: catalog,
                        clearedCount: level - 1,
                      ),
                      catalog: catalog,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final grid = find.byKey(const Key('element-board'));
          final board = tester.getRect(grid);
          final pitch = board.width / deal.size.columns;
          Offset center(int i) =>
              board.topLeft +
              Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) *
                  pitch;
          final path = cells(steps[number - 1]);

          final livesBefore = lives.remaining;
          final drag = await tester.startGesture(center(path.first));
          for (final i in path.skip(1)) {
            await drag.moveTo(center(i));
            await tester.pump();
          }
          await drag.up();
          await tester.pump();

          await tester.pumpAndSettle();
          expect(deal.takenOver, isTrue);
          expect(lives.remaining, livesBefore - 1);
          final words = AppLocalizations.of(tester.element(grid))!;
          expect(
            find.text(level == 200 ? words.inkTakeover : words.vineTakeover),
            findsOneWidget,
          );
          expect(find.text(words.retry), findsOneWidget);
        });
      }
    }
  }
}
