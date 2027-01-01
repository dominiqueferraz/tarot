import 'dart:math' show Random;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show english, openPhase, dragStroke;

class _DealSeed extends Fake implements Random {
  _DealSeed(this.seed);
  final int seed;
  @override
  int nextInt(int max) => seed;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    art = await Artwork.load();
    final catalogSource = await rootBundle.loadString(PuzzleCatalog.assetPath);
    catalog = PuzzleCatalog.parse(catalogSource);
  });
  Future<void> open(
    WidgetTester tester,
    String id, [
    String language = 'en',
    int? seed,
  ]) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TarotSquaredApp(
        key: ValueKey(id),
        catalog: catalog,
        artwork: art,
        initialLanguage: language,
        refillRandom: seed == null ? null : _DealSeed(seed),
        unlockedPuzzle: id,
      ),
    );
    await openPhase(
      tester,
      id,
      strings: lookupAppLocalizations(Locale(language)),
    );
  }

  testWidgets('030 paints the arriving wall’s own studs at C2', (tester) async {
    await open(tester, '030', 'en', 0);
    for (final trace in ['B2 B1 C1 C2', 'E6 D6 D5', 'C6 C5 D5']) {
      await dragStroke(tester, trace);
    }
    final deal = tester.widget<ElementPage>(find.byType(ElementPage)).active!.elements;
    final cell = deal.size.parseCell('C2');
    final wall = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('stone-wall-C2')),
    );
    final dynamic painter = wall.painter;
    expect(deal.wallStrengthAt(cell), 3);
    expect(painter.strength, 3);
    expect(painter.remaining, 3);
  });

  for (final language in ['en', 'pt', 'es']) {
    final words = lookupAppLocalizations(Locale(language));
    for (final (id, text) in [
      ('013', words.scrollOpenHint),
      ('021', words.gildingHint),
      ('029', words.stoneHitHint),
      ('057', words.shutterHint),
      ('086', words.sevenHint),
      ('109', words.loversEightRule),
      ('149', words.chariotNineRule),
      ('169', words.shieldHint),
      ('189', words.justiceTenRule),
      ('192', words.mirrorHint),
      ('212', words.flowerHint),
    ]) {
      testWidgets(
        'introduction $id in $language explains the new piece on the board',
        (tester) async {
          await open(tester, id, language);
          expect(find.text(text), findsOneWidget);
          final bubble = tester.getRect(
            find.byKey(const Key('fool-help-bubble')),
          );
          expect(
            bubble.overlaps(
              tester.getRect(find.byKey(const Key('element-board'))),
            ),
            isTrue,
          );
          if (language == 'en') {
            final deal = tester
                .widget<ElementPage>(find.byType(ElementPage))
                .active!
                .elements;
            final trace = deal
                .options(
                  traceDepth: 3,
                  includeShapes: false,
                  followOptionalGuide: false,
                )
                .firstWhere((move) => move.path.length >= 2);
            await dragStroke(
              tester,
              trace.path.map(deal.size.cellLabel).join(' '),
              size: deal.size,
            );
            expect(deal.moves, 1);
            expect(find.text(text), findsNothing);
          }
        },
      );
    }
  }
  for (final (id, cell, rank) in [
    ('109', 'D4', 8),
    ('149', 'C4', 9),
    ('189', 'F5', 10),
  ]) {
    testWidgets('the suggested tap fires the $rank on $id', (tester) async {
      await open(tester, id);
      final deal = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .active!
          .elements;
      final index = deal.size.parseCell(cell);
      expect(deal.board[index].rank, rank);
      expect(deal.lesson, [index]);
      await dragStroke(tester, cell, size: deal.size);
      expect(deal.moves, 1);
      expect(deal.lesson, isNull);
    });
  }
  testWidgets('a remote square sweep spreads Gilding beside the seed', (
    tester,
  ) async {
    await open(tester, '021', 'en', 6);
    final deal = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .active!
        .elements;
    expect(deal.gilded, {deal.size.parseCell('E4')});
    await dragStroke(tester, 'A2 D2 D5 A5 A2', size: deal.size);
    expect(
      deal.gilded.map(deal.size.cellLabel),
      unorderedEquals(
        'E4 E5 D5 A2 B2 C2 D2 D3 D4 C5 B5 A5 A4 A3 B3 C3 B4 C4 E2 A1 F4 F5 G5 F6 F7 E7 G7 D7 C7 D6 B7 A7 A6'
            .split(' '),
      ),
    );
    for (final cell in ['E4', 'E5', 'D5', 'C3', 'A1', 'F4', 'G7']) {
      expect(find.byKey(ValueKey('gilded-$cell')), findsOneWidget);
    }
  });

  testWidgets('a Sword Two gilds its whole cross from side hits on 021', (
    tester,
  ) async {
    await open(tester, '021', 'en', 42);
    final d = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .active!
        .elements;
    await dragStroke(tester, 'D3 D2 D1', size: d.size);
    expect(d.gilded, {d.size.parseCell('E4')});
    expect(d.board[d.size.parseCell('D3')], ElementTile.sword2);
    await dragStroke(tester, 'D3', size: d.size);
    expect(
      d.gilded.map(d.size.cellLabel),
      unorderedEquals(['E4', 'D2', 'C3', 'D3', 'E3', 'D4']),
    );
    for (final i in d.gilded) {
      expect(
        find.byKey(ValueKey('gilded-${d.size.cellLabel(i)}')),
        findsOneWidget,
      );
    }
  });

  testWidgets('tracing away from Gilding connects in reverse', (tester) async {
    await open(tester, '021');
    final d = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .active!
        .elements;
    await dragStroke(tester, 'D4 D3 D2', size: d.size);
    expect(
      d.gilded.map(d.size.cellLabel),
      unorderedEquals(['E4', 'D2', 'D3', 'D4']),
    );
    expect(find.text(english.gildingHint), findsNothing);
  });

  testWidgets(
    'a disconnected trace dismisses the hint without spreading gold',
    (tester) async {
      await open(tester, '021');
      final d = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .active!
          .elements;
      await dragStroke(tester, 'A1 A2', size: d.size);
      expect(d.moves, 1);
      expect(d.gilded, {d.size.parseCell('E4')});
      expect(find.text(english.gildingHint), findsNothing);
      expect(find.byKey(const ValueKey('gilded-E2')), findsNothing);
    },
  );
  for (final reduced in [false, true]) {
    testWidgets('a later wave releases seeds with reduced motion $reduced', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: reduced);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await open(tester, '212', 'en', 77);
      final d = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .active!
          .elements;
      final at = d.size.parseCell;
      final flower = d.flowers.single;
      d.flowers
        ..remove(flower)
        ..add(at('F1'));
      d.board[flower] = d.board[at('F1')];
      d.board[at('F1')] = ElementTile.flower;
      d.board[at('F2')] = ElementTile.wand2;
      d.board[at('E2')] = ElementTile.cup2;
      final action = d.inspect([at('E2')])!;
      expect(action.resolutions.first.seedFlights, isEmpty);
      final targets = action.resolutions[1].seedFlights[at('F1')]!;
      await dragStroke(tester, 'E2', size: d.size, settle: false);
      await tester.pump();
      final effect = find.byKey(
        reduced
            ? Key('still-hit-${d.size.cellLabel(targets.first)}')
            : const Key('flower-seeds'),
      );
      expect(effect, findsNothing);
      for (var i = 0; i < 50 && effect.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 25));
      }
      expect(effect, findsOneWidget);
      if (reduced) {
        expect(find.byKey(const Key('flower-seeds')), findsNothing);
        for (final target in targets) {
          expect(
            find.byKey(Key('still-hit-${d.size.cellLabel(target)}')),
            findsOneWidget,
          );
        }
      }
      await tester.pumpAndSettle();
      expect(d.flowers, isNot(contains(at('F1'))));
      expect(effect, findsNothing);
    });
    testWidgets(
      'Gilding waits for the later blast on 023 with reduced motion $reduced',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: reduced);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await open(tester, '023');
        final d = tester
            .widget<ElementPage>(find.byType(ElementPage))
            .active!
            .elements;
        d.gilded
          ..clear()
          ..add(d.size.parseCell('A1'));
        for (final c in ['A1', 'B1', 'B2', 'A2']) {
          d.board[d.size.parseCell(c)] = ElementTile.cup;
        }
        d.board[d.size.parseCell('C2')] = ElementTile.cup3;
        const stroke = 'A1 B1 B2 A2 A1';
        final action = d.inspect(
          stroke.split(' ').map(d.size.parseCell).toList(),
        )!;
        final edge = d.gildingWave(action, 0);
        final later = d.gildingWave(action, 1).difference(edge);
        expect(later, isNotEmpty);
        Finder gold(int i) =>
            find.byKey(ValueKey('gilded-${d.size.cellLabel(i)}'));
        await dragStroke(tester, stroke, size: d.size, settle: false);
        await tester.pump();
        if (!reduced) {
          await tester.pump(const Duration(milliseconds: 215));
          expect(gold(edge.first), findsOneWidget);
          for (final cell in later) {
            expect(gold(cell), findsNothing);
          }
          var counted = false;
          for (var frame = 0; frame < 30; frame++) {
            await tester.pump(const Duration(milliseconds: 30));
            final goals = tester.widget<ElementGoals>(
              find.byType(ElementGoals),
            );
            if (goals.progress![ElementTile.gilding] == d.gilded.length) {
              continue;
            }
            expect(
              goals.progress![ElementTile.gilding],
              {...d.gilded, ...edge}.length,
            );
            for (final cell in edge) {
              expect(gold(cell), findsOneWidget);
            }
            counted = true;
            break;
          }
          expect(counted, isTrue);
        }
        await tester.pumpAndSettle();
        expect(d.gilded, containsAll({...edge, ...later}));
        for (var i = 0; i < d.board.length; i++) {
          expect(
            gold(i),
            d.gilded.contains(i) ? findsOneWidget : findsNothing,
            reason: d.size.cellLabel(i),
          );
        }
      },
    );
  }
  testWidgets('gilding keeps the seed and follows the suggested stroke', (
    tester,
  ) async {
    await open(tester, '021');
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final d = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .active!
        .elements;
    final size = d.size;
    final pitch = board.width / size.columns;
    final action = d.suggestedStroke!;
    final start = action.path.first;
    final seed = d.gilded.single;
    expect(size.cellLabel(seed), 'E4');
    expect(action.path.map(size.cellLabel), ['D2', 'D3', 'D4']);
    Finder gold(int i) => find.byKey(ValueKey('gilded-${size.cellLabel(i)}'));
    expect(gold(seed), findsOneWidget);
    final gesture = await tester.startGesture(
      board.topLeft +
          Offset(size.columnOf(start) + .5, size.rowOf(start) + .5) * pitch,
    );
    await tester.pump();
    expect(find.text(english.gildingHint), findsNothing);
    expect(gold(seed), findsOneWidget);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(find.text(english.gildingHint), findsNothing);
    await dragStroke(
      tester,
      action.path.map(size.cellLabel).join(' '),
      size: size,
    );
    expect(d.gilded, {seed, ...action.path});
    for (final i in d.gilded) {
      expect(gold(i), findsOneWidget);
      expect(tester.getSize(gold(i)).width, closeTo(pitch, .1));
    }
  });
}
