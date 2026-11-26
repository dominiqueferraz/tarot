import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/main.dart' as app;

import '../test/app_test.dart' show dragStroke, english;
import '../test/fool_deal_test.dart' show cells, openingReplay;
import 'first_deal_test.dart' show openUnlockedPreview, returnToPathAndOpen;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;

  for (final edition in CardEdition.values) {
    testWidgets('opening variants clear every level in ${edition.name}', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final catalog = PuzzleCatalog.parse(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      );
      final openingIndex = edition.index + 1;
      await tester.pumpWidget(
        app.TarotSquaredApp(
          chooseOpening: (_) => openingIndex,
          initialCardEdition: edition,
          initialLanguage: 'en',
          catalog: catalog,
          artwork: await Artwork.load(),
          unlockedPuzzle: 'cleared:014',
        ),
      );
      await tester.pumpAndSettle();
      final play = find.text(english.play);
      await tester.tap(play);
      await tester.pumpAndSettle();
      await openUnlockedPreview(tester, catalog.puzzles.first.id);
      for (final (index, puzzle) in catalog.puzzles.indexed) {
        expect(find.byKey(const Key('phase-preview')), findsOneWidget);
        await tester.ensureVisible(play);
        await tester.tap(play);
        await tester.pumpAndSettle();
        final deal = PuzzleDeal(puzzle, openingIndex: openingIndex);
        for (final (trace, leap) in openingReplay(puzzle)) {
          if (leap) {
            await tester.tap(find.byKey(const Key('open-power-deck')));
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('arm-leap')));
            await tester.pumpAndSettle();
          }
          final path = cells(trace, size: puzzle.size);
          expect(deal.play(path, leap: leap), isNotNull);
          await dragStroke(tester, trace, size: puzzle.size);
          for (final entry in puzzle.targets.entries) {
            final label = puzzle.size.cellLabel(entry.key);
            final counter = find.byKey(Key('target-value-$label'));
            expect(
              tester.widget<Text>(counter).data,
              english.targetProgress(
                deal.progressAt(entry.key),
                entry.value.quota,
              ),
              reason: '${puzzle.id} $trace',
            );
          }
        }
        expect(deal.won, isTrue);
        if (index + 1 < catalog.puzzles.length) {
          await returnToPathAndOpen(
            tester,
            english,
            catalog.puzzles[index + 1].id,
          );
        } else {
          await tester.tap(find.text(english.returnToPath));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('campaign-path')), findsOneWidget);
        }
      }
    });
  }
}
