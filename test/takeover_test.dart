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

  for (final (level, remaining) in [(200, 1), (112, 5)]) {
    ActiveDeal beforeChoice() {
      final active = ActiveDeal(
        catalog.puzzles[level - 1],
        null,
        refillRandom: _Seed(0),
      );
      final d = active.elements;
      final at = d.size.parseCell;
      final growth = level == 112 ? d.vines : d.stains;
      for (final (i, tile) in d.board.indexed) {
        if (growth.contains(i) ||
            tile.canHoldSpread &&
                !d.covered(i) &&
                !d.masked.contains(i) &&
                !tile.fixedObstacle) {
          d.board[i] = ElementTile.water;
        }
      }
      growth.clear();
      for (final name in ['C4', 'C5', 'D5', 'F4', 'G4', 'H4', 'H5']) {
        final cell = at(name);
        growth.add(cell);
        d.board[cell] = ElementTile.coin;
      }
      d.board[at('D4')] = ElementTile.cup2;
      d.board[at('C3')] = ElementTile.copperOre;
      d.board[at('C1')] = ElementTile.cup;
      d.board[at('D1')] = ElementTile.cup;
      d.board[at('G1')] = ElementTile.cup2;
      d.moves = d.puzzle.limit - remaining - 2;
      expect(d.play([at('G1')], showSpread: true), isTrue);
      expect(d.takenOver, isFalse);
      expect(d.inspect([at('D4')]), isNotNull);
      return active;
    }

    test('a numbered response can hit the growth on $level', () {
      final d = beforeChoice().elements;
      final cell = d.size.parseCell('D4');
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
      final d = beforeChoice().elements;
      expect(
        d.play(['C1', 'D1'].map(d.size.parseCell).toList(), showSpread: true),
        isTrue,
      );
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
          final active = beforeChoice();
          final deal = active.elements;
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
          final path = ['C1', 'D1'].map(deal.size.parseCell).toList();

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
