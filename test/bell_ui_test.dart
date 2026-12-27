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

import 'app_test.dart' show openPhase, selectHelpLesson;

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
    testWidgets(
      'the Bell teaches Echo and announces remaining hits in $language',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 740);
        addTearDown(tester.view.reset);
        final reduced = language != 'en';
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: reduced);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final s = lookupAppLocalizations(Locale(language));
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: catalog,
            artwork: art,
            initialCardEdition: CardEdition.engraved,
            initialLanguage: language,
            unlockedPuzzle: '136',
          ),
        );
        await openPhase(tester, '136', strings: s);
        final d = tester
            .widget<ElementPage>(find.byType(ElementPage))
            .active!
            .elements;
        final board = tester.getRect(find.byKey(const Key('element-board')));
        final pitch = board.width / d.size.columns;
        Offset center(int i) =>
            board.topLeft +
            Offset(d.size.columnOf(i) + .5, d.size.rowOf(i) + .5) * pitch;
        await tester.tap(find.byTooltip(s.howToPlay));
        await tester.pumpAndSettle();
        await selectHelpLesson(tester, s, s.foundryBell);
        expect(find.text(s.foundryBellRule), findsOneWidget);
        await tester.tap(find.byTooltip(s.close));
        await tester.pumpAndSettle();
        expect(
          find.bySemanticsLabel(s.labelWithDetail('E4', s.bellRemaining(3))),
          findsOneWidget,
        );
        final hint = find.text(s.foundryBellHint);
        expect(hint, findsOneWidget);
        final route = d.lesson!;
        for (final cell in route) {
          expect(tester.getRect(hint).contains(center(cell)), isFalse);
        }
        final first = d.inspect(route)!.resolutions.first;
        expect(first.pulse, hasLength(3));
        final drag = await tester.startGesture(center(route.first));
        await tester.pump();
        expect(hint, findsNothing);
        for (final i in route.skip(1)) {
          await drag.moveTo(center(i));
          await tester.pump();
        }
        await drag.up();
        await tester.pump();
        expect(
          find.byKey(const Key('bell-echo')),
          reduced ? findsNothing : findsOneWidget,
        );
        if (!reduced) {
          expect(
            tester.widget<Text>(find.byKey(const Key('goal-remaining-|'))).data,
            '2',
          );
        }
        await tester.pumpAndSettle();
        expect(d.moves, 1);
        final remaining = 3 - d.progress[ElementTile.bell]!;
        expect(remaining, inInclusiveRange(1, 2));
        expect(
          find.bySemanticsLabel(
            s.labelWithDetail('E4', s.bellRemaining(remaining)),
          ),
          findsOneWidget,
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('goal-remaining-|'))).data,
          '$remaining',
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
