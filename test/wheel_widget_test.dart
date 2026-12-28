import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/chapter_painting.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase;
import 'element_touch_replay.dart';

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
  for (final language in ['en', 'pt', 'es']) {
    testWidgets('the clock tower lessons accept live gestures in $language', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);
      final s = lookupAppLocalizations(Locale(language));
      for (final (id, hint) in [
        ('222', s.antimonyHint),
        ('221', s.squirrelHint),
        ('235', s.revolutionRule),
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
        expect(find.text(hint), findsOneWidget);
        final deal = tester
            .widget<ElementPage>(find.byType(ElementPage))
            .active!
            .elements;
        final board = tester.getRect(find.byKey(const Key('element-board')));
        final pitch = board.width / deal.size.columns;
        Offset center(int i) =>
            board.topLeft +
            Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) * pitch;
        final route =
            deal.lesson ??
            deal
                .options(traceDepth: 3)
                .firstWhere(
                  (move) =>
                      move.path.first == deal.animalCell &&
                      move.path.length >= 2 &&
                      move.path.last != deal.homeCell,
                )
                .path;
        final drag = await tester.startGesture(center(route.first));
        await tester.pump();
        expect(find.text(hint), findsNothing);
        for (final i in route.skip(1)) {
          await drag.moveTo(center(i));
          await tester.pump();
        }
        await drag.up();
        await tester.pumpAndSettle();
        if (id == '235') {
          expect(find.byTooltip(s.turnLeft), findsOneWidget);
          for (final key in ['turn-left', 'turn-right']) {
            final turn = tester.widget<IconButton>(find.byKey(Key(key)));
            expect(turn.color, ChapterPainting.wheel.ink);
          }
          await tester.tapAt(const Offset(8, 8));
          await tester.pumpAndSettle();
          expect(deal.moves, 0);
          await tester.tapAt(center(route.first));
          await tester.pumpAndSettle();
          final clockwise = language != 'es';
          await tester.tap(
            find.byTooltip(clockwise ? s.turnRight : s.turnLeft),
          );
          await tester.pumpAndSettle();
          expect(deal.quarterTurns, clockwise ? 1 : 3);
          expect(
            find.text(s.antimonyHint),
            clockwise ? findsOneWidget : findsNothing,
          );
        }
        expect(deal.moves, 1, reason: id);
        if (id == '222') {
          expect(deal.board[route.first], isNot(ElementTile.antimony));
        }
        if (id == '221') expect(deal.animalCell, route.last);
        if (id == '235') {
          expect(deal.board, isNot(contains(ElementTile.wheel)));
        }
      }
    });
  }
  testWidgets('restart the harbour clock', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    await replayElementChapter(
      tester,
      startAt: '221',
      endAt: '240',
      loadedArt: art,
      loadedCatalog: catalog,
    );
  });
}
