import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show english, openPhase, dragStroke;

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
  Future<void> open(
    WidgetTester tester,
    String id, [
    String language = 'en',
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
  testWidgets(
    'a different first trace dismisses the suggested move and gilds only its own cells',
    (tester) async {
      await open(tester, '021');
      final d = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .active!
          .elements;
      await dragStroke(tester, 'A1 A2', size: d.size);
      expect(d.moves, 1);
      expect(d.gilded, {0, 7});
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
        await tester.pump(const Duration(milliseconds: 180));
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
      'Gilding waits for the later blast on 022 with reduced motion $reduced',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: reduced);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await open(tester, '022');
        final d = tester
            .widget<ElementPage>(find.byType(ElementPage))
            .active!
            .elements;
        const stroke = 'A2 D2 D3 A3 A2';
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
  testWidgets('gilding replaces the opening hint with just the traced marks', (
    tester,
  ) async {
    await open(tester, '021');
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final size = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .puzzle
        .size;
    final pitch = board.width / size.columns;
    Finder gold(String cell) => find.byKey(ValueKey('gilded-$cell'));
    final gesture = await tester.startGesture(
      board.topLeft + Offset(4.5, 1.5) * pitch,
    );
    await tester.pump();
    expect(find.text(english.gildingHint), findsNothing);
    expect(gold('E2'), findsNothing);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(find.text(english.gildingHint), findsNothing);
    await dragStroke(tester, 'E2 D2 D3', size: size);
    for (final cell in ['E2', 'D2', 'D3']) {
      expect(gold(cell), findsOneWidget);
      expect(tester.getSize(gold(cell)).width, closeTo(pitch, .1));
    }
    for (final cell in ['C2', 'F2', 'D1', 'D4']) {
      expect(gold(cell), findsNothing);
    }
  });
}
