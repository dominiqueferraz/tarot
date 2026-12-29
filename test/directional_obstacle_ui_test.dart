import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show dragStroke, openPhase, selectHelpLesson;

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

  testWidgets('the blue edge of the oval mirror follows all four facings', (
    tester,
  ) async {
    const directions = [
      Offset(-1, -1),
      Offset(1, -1),
      Offset(1, 1),
      Offset(-1, 1),
    ];
    for (final (facing, direction) in directions.indexed) {
      await tester.pumpWidget(
        Center(
          child: SizedBox.square(
            dimension: 40,
            child: ElementGlyph(ElementTile.mirror, art, facing: facing),
          ),
        ),
      );
      final mirror = find.descendant(
        of: find.byType(ElementGlyph),
        matching: find.byType(CustomPaint),
      );
      final box = tester.renderObject<RenderBox>(mirror);
      final glass = box.localToGlobal(box.size.topCenter(Offset.zero));
      final back = box.localToGlobal(box.size.bottomCenter(Offset.zero));
      expect((glass.dx - back.dx).sign, direction.dx);
      expect((glass.dy - back.dy).sign, direction.dy);
    }
  });

  for (final language in ['en', 'pt', 'es']) {
    testWidgets('directional obstacle lessons in $language', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final s = lookupAppLocalizations(Locale(language));
      Iterable<ElementGlyph> demo(String title) =>
          tester.widgetList<ElementGlyph>(
            find.descendant(
              of: find.byKey(PageStorageKey(title)),
              matching: find.byType(ElementGlyph),
            ),
          );
      for (final (id, cell, title, rule, hints, openings) in [
        ('169', 'D4', s.shield, s.shieldRule, <String>[], [s.openingUp]),
        ('192', 'D3', s.mirror, s.mirrorRule, <String>[], [s.mirrorUpperLeft]),
        (
          '229',
          'D4',
          s.cogwheel,
          s.cogwheelRule,
          [s.cogwheelHint, s.cogwheelStrikeHint],
          [s.openingUp, s.openingRight],
        ),
      ]) {
        await tester.pumpWidget(
          TarotSquaredApp(
            key: ValueKey(id),
            catalog: catalog,
            artwork: art,
            initialCardEdition: CardEdition.engraved,
            initialLanguage: language,
            unlockedPuzzle: id,
          ),
        );
        await openPhase(tester, id, strings: s);
        final deal = tester
            .widget<ElementPage>(find.byType(ElementPage))
            .active!
            .elements;
        expect(deal.lesson, isNull);
        final obstacle = deal.size.parseCell(cell);
        final board = tester.getRect(find.byKey(const Key('element-board')));
        final pitch = board.width / deal.size.columns;
        Offset center(int i) =>
            board.topLeft +
            Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) * pitch;
        await tester.tap(find.byTooltip(s.howToPlay));
        await tester.pumpAndSettle();
        await selectHelpLesson(tester, s, title);
        expect(find.text(rule), findsOneWidget);
        final obstacleTile = deal.board[obstacle];
        expect(demo(title).any((g) => g.tile == obstacleTile), isTrue);
        if (id == '192') {
          await selectHelpLesson(tester, s, s.foundrySeven);
          expect(demo(s.foundrySeven).any((g) => g.tile.rank == 7), isTrue);
          expect(demo(s.foundrySeven).any((g) => g.tile.popess), isFalse);
        }
        await tester.tap(find.byTooltip(s.close));
        await tester.pumpAndSettle();
        if (id != '229') {
          expect(
            find.bySemanticsLabel(
              s.labelWithDetail(cell, s.labelWithDetail(title, openings.first)),
            ),
            findsOneWidget,
          );
          final strokes = id == '169'
              ? ['A3 C3 C6 A6 A3', 'C4', 'H6 H5 G5', 'C4 C3 D3 D4']
              : ['E2 D2 D1 C1 C2', 'D7 D6 E6 F6', 'D1 D2 D3'];
          for (final (index, stroke) in strokes.indexed) {
            await dragStroke(tester, stroke, size: deal.size);
            expect(deal.moves, index + 1);
            if (id == '192' && index == 0) {
              expect(deal.facing[obstacle], 1);
              expect(
                find.bySemanticsLabel(
                  s.labelWithDetail(
                    cell,
                    s.labelWithDetail(title, s.mirrorUpperRight),
                  ),
                ),
                findsOneWidget,
              );
            }
          }
        }
        for (final (step, hint) in hints.indexed) {
          final label = s.labelWithDetail(
            cell,
            s.labelWithDetail(title, openings[step]),
          );
          expect(find.bySemanticsLabel(label), findsOneWidget);
          expect(find.text(hint), findsOneWidget);
          expect(
            tester.getRect(find.text(hint)).contains(center(obstacle)),
            isFalse,
          );
          final route = deal.lesson ?? deal.level.suggestions[step];
          if (step == hints.length - 1) {
            const firingCell = 'E4';
            expect(route, [deal.size.parseCell(firingCell)]);
            final tile = deal.board[route.single];
            expect(tile.rank, 2);
            final firingLabel = s.labelWithDetail(
              firingCell,
              elementName(s, tile),
            );
            expect(
              find.byWidgetPredicate(
                (w) =>
                    w is Semantics &&
                    w.properties.label == firingLabel &&
                    w.properties.hint == hint,
              ),
              findsOneWidget,
            );
          } else {
            expect(route, [
              deal.size.parseCell('B2'),
              deal.size.parseCell('C2'),
            ]);
          }
          final gesture = await tester.startGesture(center(route.first));
          await tester.pump();
          expect(find.text(hint), findsNothing);
          for (final i in route.skip(1)) {
            await gesture.moveTo(center(i));
            await tester.pump();
          }
          await gesture.up();
          await tester.pumpAndSettle();
          expect(deal.moves, step + 1);
        }
        expect(deal.facing.containsKey(obstacle), isFalse);
        if (id == '229') {
          expect(deal.progress[ElementTile.cogwheel], 1);
          expect(deal.facing, hasLength(2));
        }
        expect(find.byKey(const Key('fool-help-bubble')), findsNothing);
      }
    });
  }

  testWidgets('a different opening move dismisses the cogwheel suggestions', (
    tester,
  ) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialCardEdition: CardEdition.engraved,
        initialLanguage: 'en',
        unlockedPuzzle: '229',
      ),
    );
    await openPhase(tester, '229');
    final deal = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .active!
        .elements;
    await dragStroke(tester, 'B2 C2 C3 B3 B2', size: deal.size);
    expect(deal.moves, 1);
    expect(find.byKey(const Key('fool-help-bubble')), findsNothing);
  });
}
