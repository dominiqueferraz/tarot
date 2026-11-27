import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/main.dart' as app;

import '../test/app_test.dart' show dragStroke, english, targetSemantics;
import '../test/fool_deal_test.dart' show sharedBerthLeap, sharedBerthReplay;
import 'first_deal_test.dart' show openUnlockedPreview, previewTitle;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;

  for (final edition in CardEdition.values) {
    testWidgets('Shared berth: ${edition.name} pays both boats', (
      tester,
    ) async {
      final catalog = PuzzleCatalog.parse(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      );
      final saves = <String>[];
      await tester.pumpWidget(
        app.TarotSquaredApp(
          chooseOpening: (_) => 0,
          initialCardEdition: edition,
          initialLanguage: 'en',
          catalog: catalog,
          artwork: await Artwork.load(),
          unlockedPuzzle: 'cleared:015',
          saveUnlock: (id) async => saves.add(id),
        ),
      );
      await tester.pumpAndSettle();
      final play = find.text(english.play);
      await tester.tap(play);
      await tester.pumpAndSettle();
      await openUnlockedPreview(tester, '016');
      expect(previewTitle(english.sharedBerthTitle), findsOneWidget);
      expect(find.text(english.sharedBerthStory), findsOneWidget);
      expect(find.text(english.superHardDifficulty), findsOneWidget);
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pumpAndSettle();

      expect(find.text(english.sharedBerthObjective), findsOneWidget);
      expect(find.bySemanticsLabel(english.movesRemaining(11)), findsOneWidget);
      expect(find.bySemanticsLabel(english.swords), findsOneWidget);
      expect(find.bySemanticsLabel(english.coins), findsOneWidget);

      if (edition == CardEdition.scenic &&
          const bool.fromEnvironment('CAPTURE_TAROT_UI')) {
        await tester.pump();
        await tester.pump();
        await binding.takeScreenshot('016-${edition.name}');
      }

      for (final (trace, cut, outerFare, innerFare, outerBerth, innerBerth)
          in sharedBerthReplay) {
        if (trace == sharedBerthLeap) {
          await tester.tap(find.byKey(const Key('open-power-deck')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('arm-leap')));
          await tester.pumpAndSettle();
        }
        await dragStroke(tester, trace);
        if (cut == 7 && outerFare == 12 && innerFare == 6) continue;
        for (final (cell, name, amount, target, suit) in [
          ('C5', english.passageCord, cut, 7, english.swords),
          (outerBerth, english.outerTender, outerFare, 12, english.coins),
          (innerBerth, english.innerTender, innerFare, 6, english.coins),
        ]) {
          expect(
            find.bySemanticsLabel(
              targetSemantics(english, cell, name, amount, target, suit: suit),
            ),
            findsOneWidget,
            reason: trace,
          );
        }
      }
      for (final (cell, target) in [('C5', 7), ('E1', 12), ('F2', 6)]) {
        final counter = find.byKey(ValueKey('target-value-$cell'));
        expect(
          tester.widget<Text>(counter).data,
          english.targetProgress(target, target),
        );
      }
      expect(find.bySemanticsLabel(english.starRating(3)), findsOneWidget);
      expect(saves, ['cleared:016']);
      await tester.tap(find.text(english.returnToPath));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('campaign-path')), findsOneWidget);
      expect(find.byKey(const Key('fool-grid')), findsNothing);
    });
  }
}
