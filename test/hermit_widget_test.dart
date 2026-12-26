import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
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
    testWidgets('the lighthouse lessons accept live gestures in $language', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);
      final s = lookupAppLocalizations(Locale(language));
      for (final (id, hint) in [
        ('202', s.phosphorusHint),
        ('201', s.mothHint),
        ('211', s.hermitSolitudeRule),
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
                      move.path.length >= 3 &&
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
        expect(deal.moves, 1, reason: id);
        if (id == '202') expect(deal.progress[ElementTile.phosphorus], 1);
        if (id == '201') expect(deal.animalCell, route.last);
        if (id == '211') {
          expect(deal.board, isNot(contains(ElementTile.hermit)));
        }
      }
    });
  }
  testWidgets('play the Hermit from the quay to the beacon', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    await replayElementChapter(
      tester,
      startAt: '201',
      endAt: '220',
      loadedArt: art,
      loadedCatalog: catalog,
    );
  });
}
