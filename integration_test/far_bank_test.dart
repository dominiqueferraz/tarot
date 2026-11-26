import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/main.dart' as app;

import '../test/app_test.dart' show dragStroke, english, targetSemantics;
import '../test/fool_deal_test.dart' show farBankLeap, farBankShelterSetup;
import 'first_deal_test.dart' show openUnlockedPreview, previewTitle;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;

  Future<void> screenshot(WidgetTester tester, String name) async {
    if (!const bool.fromEnvironment('CAPTURE_TAROT_UI')) return;
    await tester.pump();
    await tester.pump();
    await binding.takeScreenshot(name);
  }

  testWidgets('keeps a Far Bank clear from the previous build', (tester) async {
    final preferences = SharedPreferencesAsync();
    const progressKey = 'unlockedPuzzle';
    const oldFarBankClearKey = 'clearedOptionalPuzzles';
    final savedProgress = await preferences.getString(progressKey);
    final savedOldClears = await preferences.getStringList(oldFarBankClearKey);
    addTearDown(() async {
      if (savedProgress == null) {
        await preferences.remove(progressKey);
      } else {
        await preferences.setString(progressKey, savedProgress);
      }
      if (savedOldClears == null) {
        await preferences.remove(oldFarBankClearKey);
      } else {
        await preferences.setStringList(oldFarBankClearKey, savedOldClears);
      }
    });
    await preferences.setString(progressKey, 'cleared:014');
    await preferences.setStringList(oldFarBankClearKey, ['015']);

    await app.main();
    await tester.pumpAndSettle();

    expect(await preferences.getString(progressKey), 'cleared:015');
    expect(await preferences.getStringList(oldFarBankClearKey), isNull);
  });

  for (final edition in CardEdition.values) {
    testWidgets(
      'Far Bank: ${edition.name} lights the lamp and pays with Leap',
      (tester) async {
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
            unlockedPuzzle: 'cleared:014',
            saveUnlock: (id) async => saves.add(id),
          ),
        );
        await tester.pumpAndSettle();
        final play = find.text(english.play);
        await tester.tap(play);
        await tester.pumpAndSettle();
        await openUnlockedPreview(tester, '015');
        expect(previewTitle(english.farBankTitle), findsOneWidget);
        expect(find.text(english.farBankStory), findsOneWidget);
        expect(find.text(english.hardDifficulty), findsOneWidget);
        await screenshot(tester, 'tarot-squared-015-${edition.name}-preview');
        await tester.ensureVisible(play);
        await tester.tap(play);
        await tester.pumpAndSettle();

        final lamp = find.byKey(const Key('target-value-C5'));
        final fare = find.byKey(const Key('target-value-E1'));
        expect(
          find.bySemanticsLabel(english.movesRemaining(14)),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(english.wands), findsOneWidget);
        expect(find.bySemanticsLabel(english.coins), findsOneWidget);
        await screenshot(tester, 'tarot-squared-015-${edition.name}');
        for (final (trace, light, paid, berth) in farBankShelterSetup) {
          await dragStroke(tester, trace);
          expect(
            tester.widget<Text>(lamp).data,
            english.targetProgress(light, 13),
          );
          expect(
            tester.widget<Text>(fare).data,
            english.targetProgress(paid, 8),
          );
          expect(
            find.bySemanticsLabel(
              targetSemantics(
                english,
                berth,
                english.skiffFare,
                paid,
                8,
                suit: english.coins,
              ),
            ),
            findsOneWidget,
          );
        }
        await tester.tap(find.byKey(const Key('open-power-deck')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('arm-leap')));
        await tester.pumpAndSettle();
        await screenshot(tester, 'tarot-squared-015-${edition.name}-shelter');
        await dragStroke(tester, farBankLeap);
        expect(tester.widget<Text>(fare).data, english.targetProgress(8, 8));
        expect(find.bySemanticsLabel(english.starRating(3)), findsOneWidget);
        expect(saves, ['cleared:015']);
        await tester.tap(find.text(english.returnToPath));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('campaign-path')), findsOneWidget);
        expect(find.byKey(const Key('fool-grid')), findsNothing);
      },
    );
  }
}
