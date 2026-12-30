import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/mechanic_pages.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase, selectHelpLesson;

Future<void> checkOrchardGestures(
  WidgetTester tester,
  Artwork art,
  PuzzleCatalog catalog,
  CardEdition edition,
) async {
  final s = lookupAppLocalizations(const Locale('en'));
  Future<ElementDeal> open(String id) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        key: ValueKey((id, edition)),
        catalog: catalog,
        artwork: art,
        initialCardEdition: edition,
        initialLanguage: 'en',
        unlockedPuzzle: id,
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, id);
    return ElementDeal(catalog.puzzles.firstWhere((p) => p.id == id));
  }

  Offset center(ElementDeal deal, String label) {
    final rect = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = rect.width / deal.size.columns;
    final cell = deal.size.parseCell(label);
    return rect.topLeft +
        Offset(
          (deal.size.columnOf(cell) + .5) * pitch,
          (deal.size.rowOf(cell) + .5) * pitch,
        );
  }

  Finder label(String cell, String name) => find.byWidgetPredicate(
    (w) =>
        w is Semantics && w.properties.label == s.labelWithDetail(cell, name),
  );
  Future<void> stroke(ElementDeal deal, String route) async {
    final path = route.split(' ');
    final gesture = await tester.startGesture(center(deal, path.first));
    for (final cell in path.skip(1)) {
      await gesture.moveTo(center(deal, cell));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(deal.play(path.map(deal.size.parseCell).toList()), isTrue);
  }

  final copper = await open('077');
  expect(label('C5', s.orchardIngot), findsOneWidget);
  await stroke(copper, 'E1 F1');
  expect(
    label('C5', elementName(s, copper.board[copper.size.parseCell('C5')])),
    findsOneWidget,
  );

  final nursery = await open('092');
  final cup = elementName(s, nursery.board[nursery.size.parseCell('B4')]);
  final vine = label('B4', s.labelWithDetail(cup, s.orchardVineHeld));
  expect(vine, findsOneWidget);
  final blocked = await tester.startGesture(center(nursery, 'B4'));
  await blocked.moveTo(center(nursery, 'B5'));
  await blocked.up();
  await tester.pumpAndSettle();
  expect(vine, findsOneWidget);
  await stroke(nursery, 'B6 B5 B4');
  expect(vine, findsNothing);
  expect(label('B4', cup), findsOneWidget);
  await stroke(nursery, 'B4 E4 E6 B6 B4');

  final six = await open('067');
  await stroke(six, 'A4 A3 B3 C3 C4 B4 B5');
  final sixAt = six.size.parseCell('B5');
  expect(six.board[sixAt].rank, 6);
  final tap = await tester.startGesture(center(six, 'B5'));
  await tester.pump();
  final farCorner = find.byWidgetPredicate(
    (w) =>
        w is Semantics &&
        w.properties.selected == true &&
        w.properties.label ==
            s.labelWithDetail(
              'D3',
              elementName(s, six.board[six.size.parseCell('D3')]),
            ),
  );
  expect(farCorner, findsOneWidget);
  await tap.up();
  expect(six.play([sixAt]), isTrue);
  await tester.pumpAndSettle();
  expect(
    find.bySemanticsLabel(s.movesRemaining(six.remaining)),
    findsOneWidget,
  );

  final grow = await open('095');
  final origin = grow.size.parseCell('D4');
  final targets = grow.inspect([origin])!.cells;
  Future<TestGesture> hold() async {
    final gesture = await tester.startGesture(center(grow, 'D4'));
    await tester.pump();
    for (final i in targets) {
      final coord = grow.size.cellLabel(i);
      final next = grow.board[i].grown!;
      final glyph = tester.widget<ElementGlyph>(
        find.byKey(ValueKey('grow-preview-$coord')),
      );
      expect(glyph.tile, next, reason: coord);
      expect(
        label(coord, s.labelWithDetail(s.orchardGrow, elementName(s, next))),
        findsOneWidget,
      );
    }
    expect(
      find.bySemanticsLabel(s.movesRemaining(grow.remaining)),
      findsOneWidget,
    );
    return gesture;
  }

  final first = await hold();
  await first.cancel();
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('grow-preview-E4')), findsNothing);
  expect(label('D4', s.empressCard), findsOneWidget);
  final second = await hold();
  await second.up();
  expect(grow.play([origin]), isTrue);
  await tester.pumpAndSettle();
  expect(
    find.bySemanticsLabel(s.movesRemaining(grow.remaining)),
    findsOneWidget,
  );
  expect(
    label('E4', elementName(s, grow.board[grow.size.parseCell('E4')])),
    findsOneWidget,
  );

  final press = await open('082');
  expect(
    label('D4', s.labelWithDetail(s.orchardPress, s.elementDestination)),
    findsOneWidget,
  );
  await stroke(press, 'A3 B3 C3 D3 D4');
  final card = press.board[press.size.parseCell('D4')];
  expect(card.rank, 4);
  expect(
    label('D4', s.labelWithDetail(s.orchardClamped, elementName(s, card))),
    findsOneWidget,
  );
  await stroke(press, 'D4');
  expect(press.presses.contains(press.size.parseCell('D4')), isFalse);
  expect(tester.takeException(), isNull);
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
  testWidgets(
    'the board gauge stays beside the move counter as reserve stock changes',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      addTearDown(tester.view.reset);
      Map<String, Rect>? previous;
      for (final count in [1, 10, 100]) {
        await tester.pumpWidget(
          TarotSquaredApp(
            key: ValueKey(count),
            catalog: catalog,
            artwork: art,
            unlockedPuzzle: '093',
            initialLanguage: 'en',
            initialCardEdition: CardEdition.engraved,
            reserve: ArcanaReserve(
              saved: ['0', for (var i = 0; i < 4; i++) '$count'],
            ),
          ),
        );
        await tester.pumpAndSettle();
        await openPhase(tester, '093');
        final geometry = {
          for (final key in [
            'element-board',
            'board-moves-background',
            'puzzle-board-tray',
            'reserve-gauge',
          ])
            key: tester.getRect(find.byKey(ValueKey(key))),
        };
        final gauge = geometry['reserve-gauge']!;
        expect(geometry['puzzle-board-tray']!.contains(gauge.center), isTrue);
        expect(gauge.bottom, lessThanOrEqualTo(geometry['element-board']!.top));
        expect(
          gauge.right,
          lessThanOrEqualTo(geometry['board-moves-background']!.left),
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('reserve-gauge')),
            matching: find.byType(ArcanaSymbol),
          ),
          findsNothing,
        );
        if (previous != null) {
          expect(geometry, previous, reason: 'count $count');
        }
        previous = geometry;
        tester.view.physicalSize = const Size(320, 640);
        await tester.pumpAndSettle();
        final compactGauge = tester.getRect(
          find.byKey(const Key('reserve-gauge')),
        );
        final compactMoves = tester.getRect(
          find.byKey(const Key('board-moves-background')),
        );
        expect(compactGauge.right, lessThanOrEqualTo(compactMoves.left));
        expect(compactGauge.center.dy, closeTo(compactMoves.center.dy, .01));
        tester.view.physicalSize = const Size(393, 852);
        expect(tester.takeException(), isNull);
      }
    },
  );
  testWidgets('copper, vines, Six, Grow and press gestures', (tester) async {
    await checkOrchardGestures(tester, art, catalog, CardEdition.engraved);
  });
  for (final (language, edition) in [
    ('pt', CardEdition.engraved),
    ('es', CardEdition.engraved),
  ]) {
    testWidgets('orchard album and lessons in $language', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final s = lookupAppLocalizations(Locale(language));
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: language,
          initialCardEdition: edition,
          unlockedPuzzle: '100',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(s.play));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('view-fool-journey')));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) => w is DisplayCardFace && w.card == DisplayCard.empress,
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip(s.close));
      await tester.pumpAndSettle();
      final phase = find.byKey(const Key('phase-100'));
      await tester.ensureVisible(phase);
      await tester.tap(phase);
      await tester.pumpAndSettle();
      final play = find.text(s.play);
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reserve-gauge')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('arcana-choice-empress')), findsOneWidget);
      final origin = find.byKey(const Key('arcana-wheel-origin'));
      await tester.tapAt(tester.getCenter(origin));
      await tester.pumpAndSettle();
      expect(origin, findsNothing);
      await tester.tap(find.byTooltip(s.howToPlay));
      await tester.pumpAndSettle();
      final titles = tester
          .widget<MechanicPages>(find.byType(MechanicPages))
          .lessons
          .map((page) => page.$1);
      expect(titles, isNot(contains(s.orchardVine)));
      for (final (title, rule) in [
        (s.orchardCopper, s.orchardCopperRule),

        (s.orchardSix, s.orchardSixRule),
        (s.empressCard, s.orchardGrowRule),
        (s.orchardPress, s.orchardPressRule),
      ]) {
        await selectHelpLesson(tester, s, title);
        expect(find.text(rule), findsOneWidget);
        expect(find.byType(ElementGlyph), findsWidgets);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
