import 'dart:convert';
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

import 'saved_puzzles.dart';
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
  late String catalogSource;
  setUpAll(() async {
    art = await Artwork.load();
    catalogSource = await rootBundle.loadString(PuzzleCatalog.assetPath);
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
          if (language == 'en' && id != '021') {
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
        'E4 E5 D5 A2 B2 C2 D2 D3 D4 C5 B5 A5 A4 A3 C3 E2 A1'.split(' '),
      ),
    );
    for (final cell in ['E4', 'E5', 'D5', 'C3', 'A1']) {
      expect(find.byKey(ValueKey('gilded-$cell')), findsOneWidget);
    }
  });

  testWidgets('the guide can start alongside gold and trace away', (
    tester,
  ) async {
    await open(tester, '021', 'en', 55);
    final deal = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .active!
        .elements;
    expect(deal.gilded, {deal.size.parseCell('A7')});
    expect(deal.suggestedStroke!.path.map(deal.size.cellLabel), ['A6', 'B6']);
    await dragStroke(tester, 'A6 B6', size: deal.size);
    expect(
      deal.gilded.map(deal.size.cellLabel),
      unorderedEquals(['A7', 'A6', 'B6']),
    );
    expect(find.text(english.gildingHint), findsNothing);
  });

  testWidgets(
    'an isolated start explains gold without suggesting a false connection',
    (tester) async {
      final source = jsonDecode(catalogSource);
      final original = catalog;
      addTearDown(() => catalog = original);
      final rows = source['puzzles'][20]['board'] as List;
      rows[4] = 'SSOSSW_';
      rows[5] = 'CCOC>__';
      rows[6] = 'WCOOCC_';
      catalog = PuzzleCatalog.parse(jsonEncode(source));
      await open(tester, '021', 'en', 5);
      final deal = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .active!
          .elements;
      expect(deal.suggestedStroke, isNull);
      expect(find.text(english.gildingHint), findsOneWidget);
      await dragStroke(tester, 'A1 A2', size: deal.size);
      expect(find.text(english.gildingHint), findsNothing);
      expect(deal.moves, 1);
    },
  );
  testWidgets(
    'historical gilded puppy and house keep their gold after escape',
    (tester) async {
      final source = jsonDecode(catalogSource);
      final original = catalog;
      addTearDown(() => catalog = original);
      final board = source['puzzles'][21] as Map;
      for (
        var version = PuzzleCatalog.boardVersion - 1;
        version >= 101;
        version--
      ) {
        if (savedDealOverrides['$version']?['022'] case final Map patch) {
          board.addAll(patch);
        }
      }
      board.removeWhere((key, value) => value == null);
      catalog = PuzzleCatalog.parse(jsonEncode(source));
      await open(tester, '022', 'en', 53);
      final deal = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .active!
          .elements;
      for (final step in [
        'E3 E2 D2',
        'D2 D1',
        'D1 C1',
        'C1 B1 A1',
        'B1 F1 F2 B2 B1',
        'B3 G3 G5 B5 B3',
      ]) {
        await dragStroke(tester, step, size: deal.size);
      }
      expect(deal.escapeTile, isNotNull);
      for (final cell in ['A1', 'E3']) {
        expect(find.byKey(ValueKey('gilded-$cell')), findsOneWidget);
      }
      expect(
        find.byKey(const ValueKey('puppy-E3')),
        isNot(paints..rect(color: const Color(0xffffffff))),
      );
    },
  );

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
      expect(d.gilded, {d.size.parseCell('F3')});
      expect(find.text(english.gildingHint), findsNothing);
      expect(find.byKey(const ValueKey('gilded-E2')), findsNothing);
    },
  );
  for (final reduced in [false, true]) {
    testWidgets(
      'Flowers travel to both new cells with reduced motion $reduced',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: reduced);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await open(tester, '212');
        final d = tester
            .widget<ElementPage>(find.byType(ElementPage))
            .active!
            .elements;
        final move = d
            .options(
              traceDepth: 3,
              includeShapes: false,
              followOptionalGuide: false,
            )
            .firstWhere((m) => m.path.length == 2 && m.resolutions.isEmpty);
        final before = {...d.flowers};
        await dragStroke(
          tester,
          move.path.map(d.size.cellLabel).join(' '),
          size: d.size,
          settle: false,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 65));
        final added = d.flowers.difference(before);
        expect(added, hasLength(2));
        final board = tester.getRect(find.byKey(const Key('element-board')));
        final pitch = board.width / d.size.columns;
        for (final i in added) {
          final pollen = find.byKey(ValueKey(('pollen', d.moves, i)));
          if (reduced) {
            expect(pollen, findsNothing);
            continue;
          }
          final grain = find.descendant(
            of: pollen,
            matching: find.byType(DecoratedBox),
          );
          final destination =
              board.topLeft +
              Offset(d.size.columnOf(i) + .5, d.size.rowOf(i) + .5) * pitch;
          expect(
            (tester.getCenter(grain) - destination).distance,
            greaterThan(pitch * .4),
          );
        }
        await tester.pumpAndSettle();
        for (final i in added) {
          final pollen = find.byKey(ValueKey(('pollen', d.moves, i)));
          expect(
            find.descendant(of: pollen, matching: find.byType(DecoratedBox)),
            findsNothing,
          );
          expect(d.flowers, contains(i));
        }
      },
    );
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
        d.board[d.size.parseCell('C2')] = ElementTile.sword3;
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
    expect(d.gilded.length, greaterThan(1));
    for (final i in d.gilded) {
      expect(gold(i), findsOneWidget);
      expect(tester.getSize(gold(i)).width, closeTo(pitch, .1));
    }
  });
}
