import 'package:flutter/rendering.dart';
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

  testWidgets('the blue glass of the mirror follows all four facings', (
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
            child: RepaintBoundary(
              child: ElementGlyph(ElementTile.mirror, art, facing: facing),
            ),
          ),
        ),
      );
      final glyph = find.byType(ElementGlyph);
      await tester.runAsync(
        () => precacheImage(
          AssetImage(AppAssets.board(ElementTile.mirror)),
          tester.element(glyph),
        ),
      );
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.ancestor(of: glyph, matching: find.byType(RepaintBoundary)).first,
      );
      final (glass, back) = (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final pixels = (await image.toByteData())!;
        var blue = Offset.zero, brass = Offset.zero;
        var blueCount = 0, brassCount = 0;
        for (var y = 0; y < image.height; y++) {
          for (var x = 0; x < image.width; x++) {
            final i = 4 * (y * image.width + x);
            final delta = pixels.getUint8(i + 2) - pixels.getUint8(i);
            if (delta > 35) {
              blue += Offset(x.toDouble(), y.toDouble());
              blueCount++;
            } else if (delta < -35) {
              brass += Offset(x.toDouble(), y.toDouble());
              brassCount++;
            }
          }
        }
        image.dispose();
        expect(blueCount, greaterThan(40));
        expect(brassCount, greaterThan(40));
        return (blue / blueCount.toDouble(), brass / brassCount.toDouble());
      }))!;
      expect((glass.dx - back.dx).sign, direction.dx);
      expect((glass.dy - back.dy).sign, direction.dy);
    }
  });

  testWidgets('the missing tooth alone marks each cogwheel opening', (
    tester,
  ) async {
    for (var facing = 0; facing < 4; facing++) {
      await tester.pumpWidget(
        Center(
          child: SizedBox.square(
            dimension: 32,
            child: ElementGlyph(ElementTile.cogwheel, art, facing: facing),
          ),
        ),
      );
      final glyph = find.byType(ElementGlyph);
      final cog = find.image(AssetImage(AppAssets.board(ElementTile.cogwheel)));
      expect(
        find.descendant(of: glyph, matching: find.byType(CustomPaint)),
        findsNothing,
      );
      final box = tester.renderObject<RenderBox>(cog);
      final opening = box.localToGlobal(box.size.topCenter(Offset.zero));
      final rect = tester.getRect(glyph);
      expect(
        opening,
        [
          rect.topCenter,
          rect.centerRight,
          rect.bottomCenter,
          rect.centerLeft,
        ][facing],
      );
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
              ? ['F4 F5 E5', 'E3 D3 D4']
              : ['A4 A5', 'D1 D2 D3'];
          for (final (index, stroke) in strokes.indexed) {
            await dragStroke(tester, stroke, size: deal.size);
            expect(deal.moves, index + 1, reason: '$id $stroke');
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
        expect(deal.progress[obstacleTile], 1, reason: id);
        if (id == '192') {
          expect(deal.facing.values.single, 0);
          expect(deal.pendingUnits(obstacleTile), 1);
        } else {
          expect(deal.facing.containsKey(obstacle), isFalse);
        }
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
