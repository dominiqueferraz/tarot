import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show FilledButton;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives_indicator.dart';
import 'package:tarot_squared/main.dart' as app;

import '../test/app_test.dart'
    show dragStroke, english, portuguese, previewTarget, targetSemantics;
import '../test/fool_deal_test.dart'
    show
        brokenRoadReplay,
        cells,
        dockReplay,
        dockSize,
        drawbridgeLeap,
        fairSplitReplay,
        fromBehindReplay,
        guidedRoutes,
        highWaterSize,
        lampReplay,
        lampSize,
        landingLightLeap,
        landingLightLeapReplay,
        landingLightOpening,
        marketDayLinkedReplay,
        marketDayLoss,
        marketDayReplay,
        marketDaySize,
        marketSize,
        millReplay,
        nightFishingReplay,
        parReplay,
        partnerReplay,
        westFareReplay,
        weirLeap,
        weirLeapReplay;

Finder previewTitle(String title) => find.descendant(
  of: find.byKey(const Key('phase-preview')),
  matching: find.text(title),
);

Future<void> openUnlockedPreview(WidgetTester tester, String phase) async {
  final stop = find.byKey(Key('phase-$phase'));
  await tester.ensureVisible(stop);
  await tester.tap(stop);
  await tester.pumpAndSettle();
}

Future<void> returnToPathAndOpen(
  WidgetTester tester,
  AppLocalizations strings,
  String phase,
) async {
  await tester.tap(find.text(strings.returnToPath));
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('campaign-path')), findsOneWidget);
  expect(find.byKey(const Key('phase-preview')), findsNothing);
  expect(find.byKey(const Key('fool-grid')), findsNothing);
  await openUnlockedPreview(tester, phase);
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  const capture = bool.fromEnvironment('CAPTURE_TAROT_UI');

  Future<void> screenshot(WidgetTester tester, String name) async {
    if (!capture) return;
    await tester.pump();
    await tester.pump();
    await binding.takeScreenshot(name);
  }

  testWidgets(
    'plays the first five puzzles, persists Market Day, and restores a life',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      final original = await preferences.getString('language');
      final previousEdition = await preferences.getString('cardEdition');
      final previousUnlock = await preferences.getString('unlockedPuzzle');
      const helpKey = 'revealedHelpMechanics';
      final previousHelp = await preferences.getStringList(helpKey);
      final previousLives = await preferences.getStringList('lives');
      addTearDown(
        () => original == null
            ? preferences.remove('language')
            : preferences.setString('language', original),
      );
      addTearDown(
        () => previousUnlock == null
            ? preferences.remove('unlockedPuzzle')
            : preferences.setString('unlockedPuzzle', previousUnlock),
      );
      addTearDown(
        () => previousHelp == null
            ? preferences.remove(helpKey)
            : preferences.setStringList(helpKey, previousHelp),
      );
      addTearDown(
        () => previousLives == null
            ? preferences.remove('lives')
            : preferences.setStringList('lives', previousLives),
      );
      addTearDown(
        () => previousEdition == null
            ? preferences.remove('cardEdition')
            : preferences.setString('cardEdition', previousEdition),
      );
      final nextLife = DateTime.now().add(const Duration(minutes: 15));
      final deadline = '${nextLife.millisecondsSinceEpoch}';
      final initialLives = ['v2', deadline, deadline, deadline];
      await preferences.remove('unlockedPuzzle');
      await preferences.remove(helpKey);
      await preferences.remove('cardEdition');
      await preferences.setString('language', 'en');
      await preferences.setStringList('lives', initialLives);
      await app.main(chooseOpening: (_) => 0);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('card-edition-page')), findsOneWidget);
      expect(find.text(english.play), findsNothing);
      await tester.tap(find.byKey(const Key('card-edition-minimal')));
      await tester.pumpAndSettle();
      await screenshot(tester, 'tarot-card-edition');
      await tester.tap(find.text(english.continueFromTheme));
      await tester.pumpAndSettle();
      expect(await preferences.getString('cardEdition'), 'minimal');
      expect(find.text(english.appTitle), findsOneWidget);
      expect(find.byType(DisplayCardFace), findsNothing);
      await screenshot(tester, 'tarot-squared-home');

      await tester.tap(find.byTooltip(english.settings));
      await tester.pumpAndSettle();
      await screenshot(tester, 'tarot-squared-language');
      await tester.tap(find.text('Português'));
      await tester.pumpAndSettle();
      expect(find.text(portuguese.play), findsOneWidget);
      expect(await preferences.getString('language'), 'pt');
      await tester.pumpWidget(const SizedBox.shrink());
      await app.main(chooseOpening: (_) => 0);
      await tester.pumpAndSettle();
      expect(find.text(portuguese.play), findsOneWidget);

      await tester.tap(find.byTooltip(portuguese.settings));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(english.play));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('campaign-path')), findsOneWidget);
      expect(find.byType(DisplayCardFace), findsNothing);
      await tester.tap(find.byTooltip(english.home));
      await tester.pumpAndSettle();
      expect(find.text(english.appTitle), findsOneWidget);
      expect(find.byType(DisplayCardFace), findsNothing);
      await screenshot(tester, 'tarot-squared-home-return');
      final playAgain = find.widgetWithText(FilledButton, english.play);
      await tester.ensureVisible(playAgain);
      await tester.tap(playAgain.hitTestable());
      await tester.pumpAndSettle();
      expect(find.byType(DisplayCardFace), findsNothing);
      await screenshot(tester, 'tarot-squared-campaign-path');
      final preview = find.byKey(const Key('phase-preview'));
      await tester.tapAt(tester.getCenter(find.byKey(const Key('phase-002'))));
      await tester.pumpAndSettle();
      expect(preview, findsNothing);
      await tester.tap(find.byKey(const Key('phase-001')));
      await tester.pumpAndSettle();
      expect(preview, findsOneWidget);
      expect(find.byKey(const Key('campaign-path')), findsOneWidget);
      expect(
        previewTarget(english, english.trailMarker, english.wands, 30),
        findsOneWidget,
      );
      await screenshot(tester, 'tarot-squared-phase-fools-step');
      await tester.tap(find.text(english.play));
      await tester.pumpAndSettle();
      expect(find.text(english.foolsStepObjective), findsOneWidget);
      expect(find.text(english.puzzleIndex(1)), findsOneWidget);
      expect(find.bySemanticsLabel(english.wands), findsOneWidget);
      final markerValue = find.byKey(const Key('target-value-E4'));
      expect(
        tester.widget<Text>(markerValue).data,
        english.targetProgress(0, 30),
      );
      await screenshot(tester, 'tarot-squared-tutorial');
      await tester.tap(find.byTooltip(english.howToPlay));
      await tester.pumpAndSettle();
      expect(find.text(english.helpTraceTab), findsOneWidget);
      expect(find.text(english.helpShapesTab), findsNothing);
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      await dragStroke(tester, guidedRoutes.first);
      expect(await preferences.getStringList(helpKey), contains('square'));
      expect(await preferences.getString('unlockedPuzzle'), isNull);
      for (final route in guidedRoutes.skip(1)) {
        await dragStroke(tester, route);
      }
      expect(find.bySemanticsLabel(english.wands), findsOneWidget);
      expect(
        tester.widget<Text>(markerValue).data,
        english.targetProgress(13, 30),
      );
      expect(find.text(english.moveLimit(19)), findsOneWidget);
      await screenshot(tester, 'tarot-squared-handoff');
      for (final (route, _) in parReplay) {
        await dragStroke(tester, route);
      }
      expect(find.text(english.returnToPath), findsOneWidget);
      expect(
        tester.widget<Text>(markerValue).data,
        english.targetProgress(30, 30),
      );
      await screenshot(tester, 'tarot-squared-complete');

      await returnToPathAndOpen(tester, english, '002');
      expect(preview, findsOneWidget);
      expect(find.byKey(const Key('campaign-path')), findsOneWidget);
      expect(find.byKey(const Key('fool-grid')), findsNothing);
      expect(find.byKey(const Key('phase-illustration')), findsOneWidget);
      expect(find.text(english.lamplighterObjective), findsOneWidget);
      expect(find.text(english.moveLimit(22)), findsOneWidget);
      expect(find.text(english.normalDifficulty), findsOneWidget);
      expect(
        previewTarget(english, english.quayLamp, english.cups, 44),
        findsOneWidget,
      );
      await screenshot(tester, 'tarot-squared-phase-lamplighter');
      await tester.tap(find.text(english.play));
      await tester.pumpAndSettle();
      final lampValue = find.byKey(const Key('target-value-C3'));
      final hint = find.text(
        english.targetFadingHint(english.quayLamp, english.lightGoal(1)),
      );
      expect(find.text(english.lamplighterTitle), findsOneWidget);
      expect(find.text(english.puzzleIndex(2)), findsOneWidget);
      expect(find.bySemanticsLabel(english.cups), findsOneWidget);
      expect(find.text(english.lamplighterObjective), findsOneWidget);
      expect(
        tester.widget<Text>(lampValue).data,
        english.targetProgress(0, 44),
      );
      expect(hint, findsNothing);
      await screenshot(tester, 'tarot-squared-lamplighter');
      for (final (index, (route, light)) in lampReplay.indexed) {
        final captureDim = capture && index == 1;
        await dragStroke(tester, route, size: lampSize, settle: !captureDim);
        if (captureDim) {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 70));
          await screenshot(tester, 'tarot-squared-lamplighter-dimming');
          await tester.pumpAndSettle();
        }
        expect(
          tester.widget<Text>(lampValue).data,
          english.targetProgress(light, 44),
          reason: route,
        );
        if (index == 0) {
          await screenshot(tester, 'tarot-squared-lamplighter-first-light');
        }
        if (index == 1) {
          expect(find.text('−1'), findsNothing);
          expect(hint, findsOneWidget);
          await screenshot(tester, 'tarot-squared-lamplighter-fading');
          final grid = tester.getRect(find.byKey(const Key('fool-grid')));
          final cell = cells(lampReplay[index + 1].$1, size: lampSize).first;
          final gesture = await tester.startGesture(
            grid.topLeft +
                Offset(
                  (lampSize.columnOf(cell) + .5) *
                      grid.width /
                      lampSize.columns,
                  (lampSize.rowOf(cell) + .5) * grid.height / lampSize.rows,
                ),
          );
          await tester.pump();
          expect(hint, findsNothing);
          await gesture.cancel();
          await tester.pumpAndSettle();
        }
      }
      expect(find.text(english.returnToPath), findsOneWidget);
      await screenshot(tester, 'tarot-squared-lamplighter-complete');
      expect(await preferences.getString('unlockedPuzzle'), '003');
      await returnToPathAndOpen(tester, english, '003');
      expect(previewTitle(english.highWaterTitle), findsOneWidget);
      expect(
        previewTarget(english, english.millInlet, english.cups, 32),
        findsOneWidget,
      );
      await tester.tap(find.text(english.play));
      await tester.pumpAndSettle();
      final grid = tester.getRect(find.byKey(const Key('fool-grid')));
      final screen = tester.getRect(find.byType(app.TarotSquaredApp));
      expect(grid.width / grid.height, closeTo(6 / 7, .0001));
      expect(screen.contains(grid.bottomRight), isTrue);
      expect(find.text(english.puzzleIndex(3)), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          targetSemantics(english, 'B5', english.millInlet, 0, 32),
        ),
        findsOneWidget,
      );
      await screenshot(tester, 'tarot-squared-high-water');
      final inlet = find.byKey(const Key('target-value-B5'));
      for (final (trace, water) in millReplay) {
        await dragStroke(tester, trace, size: highWaterSize);
        expect(
          tester.widget<Text>(inlet).data,
          english.targetProgress(water, 32),
          reason: trace,
        );
        if (water == 11) {
          await screenshot(tester, 'tarot-squared-mill-first-water');
        }
      }
      expect(find.text(english.returnToPath), findsOneWidget);
      await screenshot(tester, 'tarot-squared-high-water-complete');
      expect(await preferences.getString('unlockedPuzzle'), '004');
      await returnToPathAndOpen(tester, english, '004');
      expect(previewTitle(english.mooringTitle), findsOneWidget);
      for (final (cord, quota) in [
        (english.bowCord, 32),
        (english.sternCord, 47),
      ]) {
        expect(
          previewTarget(english, cord, english.swords, quota),
          findsOneWidget,
        );
      }
      await screenshot(tester, 'tarot-squared-phase-the-mooring');
      expect(find.text(english.moveLimit(26)), findsOneWidget);
      await tester.tap(find.text(english.play));
      await tester.pumpAndSettle();
      final dock = tester.getRect(find.byKey(const Key('fool-grid')));
      expect(dock.width / dock.height, closeTo(7 / 6, .0001));
      expect(find.text(english.puzzleIndex(4)), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          targetSemantics(english, 'C3', english.bowCord, 0, 32),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          targetSemantics(english, 'E5', english.sternCord, 0, 47),
        ),
        findsOneWidget,
      );
      for (final cell in ['A1', 'G1', 'A6', 'G6']) {
        expect(
          find.bySemanticsLabel(english.labelWithDetail(cell, english.wall)),
          findsOneWidget,
        );
      }
      await screenshot(tester, 'tarot-squared-the-mooring');
      final bow = find.byKey(const Key('target-value-C3'));
      final stern = find.byKey(const Key('target-value-E5'));
      for (final (step, (trace, bowCut, sternCut)) in dockReplay.indexed) {
        expect(find.text(english.returnToPath), findsNothing);
        await dragStroke(tester, trace, size: dockSize);
        expect(
          tester.widget<Text>(bow).data,
          english.targetProgress(bowCut, 32),
          reason: trace,
        );
        expect(
          tester.widget<Text>(stern).data,
          english.targetProgress(sternCut, 47),
          reason: trace,
        );
        if (step == 0) {
          expect(find.text(english.linkMovesRemaining(2)), findsOneWidget);
          expect(
            find.text(english.guideLinkedAim(english.swords, 2)),
            findsOneWidget,
          );
          await screenshot(tester, 'tarot-squared-mooring-link');
        } else if (step == 1) {
          expect(find.text(english.linkMovesRemaining(1)), findsOneWidget);
          expect(find.byKey(const Key('fool-help-bubble')), findsNothing);
          await screenshot(tester, 'tarot-squared-mooring-shared-cut');
        } else if (step == 2) {
          expect(find.text(english.linkMovesRemaining(1)), findsNothing);
        }
      }
      expect(find.text(english.returnToPath), findsOneWidget);
      await screenshot(tester, 'tarot-squared-the-mooring-complete');
      expect(await preferences.getString('unlockedPuzzle'), '005');
      await returnToPathAndOpen(tester, english, '005');
      expect(previewTitle(english.ferrymansFareTitle), findsOneWidget);
      for (final (pan, quota) in [
        (english.westPan, 40),
        (english.eastPan, 48),
      ]) {
        expect(
          previewTarget(english, pan, english.coins, quota),
          findsOneWidget,
        );
      }
      expect(find.text(english.moveLimit(25)), findsOneWidget);
      await tester.tap(find.text(english.play));
      await tester.pumpAndSettle();
      final market = tester.getRect(find.byKey(const Key('fool-grid')));
      expect(market.width / market.height, closeTo(1, .0001));
      expect(screen.contains(market.bottomRight), isTrue);
      expect(
        find.bySemanticsLabel(
          targetSemantics(english, 'C4', english.westPan, 0, 40),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          targetSemantics(english, 'F4', english.eastPan, 0, 48),
        ),
        findsOneWidget,
      );
      for (final cell in ['B1', 'G1']) {
        expect(
          find.bySemanticsLabel(english.labelWithDetail(cell, english.wall)),
          findsOneWidget,
        );
      }
      await screenshot(tester, 'tarot-squared-ferrymans-fare');
      final west = find.byKey(const Key('target-value-C4'));
      final east = find.byKey(const Key('target-value-F4'));
      for (final (step, (trace, westCoins, eastCoins))
          in westFareReplay.indexed) {
        expect(find.text(english.returnToPath), findsNothing);
        await dragStroke(tester, trace, size: marketSize);
        expect(
          tester.widget<Text>(west).data,
          english.targetProgress(westCoins, 40),
          reason: trace,
        );
        expect(
          tester.widget<Text>(east).data,
          english.targetProgress(eastCoins, 48),
          reason: trace,
        );
        if (step == 1) {
          await screenshot(tester, 'tarot-squared-ferrymans-fare-tipped');
        }
      }
      expect(find.text(english.returnToPath), findsOneWidget);
      await screenshot(tester, 'tarot-squared-ferrymans-fare-complete');
      expect(await preferences.getString('unlockedPuzzle'), '006');
      await returnToPathAndOpen(tester, english, '006');
      expect(find.text(english.marketDayStory), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await app.main(chooseOpening: (_) => 0);
      await tester.pumpAndSettle();
      await tester.tap(find.text(english.play));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('phase-002')), findsOneWidget);
      expect(find.byKey(const Key('phase-001')), findsOneWidget);
      final marketPhase = find.byKey(const Key('phase-006'));
      await tester.ensureVisible(marketPhase);
      await tester.tap(marketPhase);
      await tester.pumpAndSettle();
      expect(previewTitle(english.marketDayTitle), findsOneWidget);
      expect(find.text(english.play), findsOneWidget);
      expect(
        find.descendant(
          of: preview,
          matching: find.bySemanticsLabel(
            RegExp(RegExp.escape(english.livesRemaining(2, 5))),
          ),
        ),
        findsOneWidget,
      );
      expect(await preferences.getStringList('lives'), initialLives);

      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      final lampPhase = find.byKey(const Key('phase-002'));
      final play = find.text(english.play);

      Future<void> enterLamplighter() async {
        await tester.ensureVisible(lampPhase);
        await tester.tap(lampPhase);
        await tester.pumpAndSettle();
        await tester.ensureVisible(play);
        await tester.tap(play);
        await tester.pumpAndSettle();
      }

      await screenshot(tester, 'tarot-hearts-campaign');
      await tester.tap(find.byType(LivesIndicator));
      await tester.pumpAndSettle();
      await screenshot(tester, 'tarot-hearts-lives-dialog');
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      await enterLamplighter();
      await tester.tap(find.byTooltip(english.returnToPath));
      await tester.pumpAndSettle();
      expect(find.text(english.leavePuzzleWarning), findsOneWidget);
      expect(find.byType(LifeStatus), findsOneWidget);
      await screenshot(tester, 'tarot-hearts-confirm-exit');
      await tester.tap(find.text(english.keepPlaying));
      await tester.pumpAndSettle();
      expect(await preferences.getStringList('lives'), initialLives);
      await tester.tap(find.byTooltip(english.returnToPath));
      await tester.pumpAndSettle();
      await tester.tap(find.text(english.returnToPath));
      await tester.pumpAndSettle();
      final afterExit = (await preferences.getStringList('lives'))!;
      expect(afterExit, hasLength(5));
      expect(afterExit.take(4), initialLives);
      await enterLamplighter();
      expect(find.byType(LifeStatus), findsNothing);
      await screenshot(tester, 'tarot-hearts-playing');

      final source = await rootBundle.loadString(PuzzleCatalog.assetPath);
      final lamp = PuzzleCatalog.parse(source).puzzles[1];
      final replay = PuzzleDeal(lamp);
      final size = lamp.size;
      while (!replay.finished) {
        final stroke = [
          for (var cell = 0; cell < size.cellCount; cell++)
            for (final next in size.neighbours(cell))
              if (replay.inspect([cell, next])?.totalGain == 0) [cell, next],
        ].first;
        replay.play(stroke);
        await dragStroke(
          tester,
          stroke.map(size.cellLabel).join(' '),
          size: size,
        );
      }
      expect(find.textContaining(english.noLivesLeft), findsOneWidget);
      expect(find.byType(LifeStatus), findsOneWidget);
      expect(find.text(english.retry), findsNothing);
      final afterLoss = (await preferences.getStringList('lives'))!;
      expect(afterLoss, hasLength(6));
      expect(afterLoss.take(5), afterExit);
      await screenshot(tester, 'tarot-hearts-failed-deal');

      await tester.pumpWidget(const SizedBox.shrink());
      await app.main(chooseOpening: (_) => 0);
      await tester.pumpAndSettle();
      await tester.tap(play);
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(
          RegExp(RegExp.escape(english.livesRemaining(0, 5))),
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(lampPhase);
      await tester.tap(lampPhase);
      await tester.pumpAndSettle();
      expect(find.text(english.noLivesLeft), findsOneWidget);
      await screenshot(tester, 'tarot-hearts-out-of-lives');

      await tester.pumpWidget(const SizedBox.shrink());
      final elapsed = DateTime.now().subtract(const Duration(minutes: 1));
      await preferences.setStringList('lives', [
        'v2',
        '${elapsed.millisecondsSinceEpoch}',
        ...afterLoss.skip(2),
      ]);
      await app.main(chooseOpening: (_) => 0);
      await tester.pumpAndSettle();
      await tester.tap(play);
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(
          RegExp(RegExp.escape(english.livesRemaining(1, 5))),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip(english.home));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(english.settings));
      await tester.pumpAndSettle();
      await tester.tap(find.text(english.cardTheme));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('card-edition-abstract')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(english.useDeck));
      await tester.pumpAndSettle();
      expect(await preferences.getString('cardEdition'), 'abstract');
      expect(await preferences.getString('unlockedPuzzle'), '006');
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-cover-card')), findsOneWidget);
      await screenshot(tester, 'tarot-minimalist-home');
      await tester.tap(play);
      await tester.pumpAndSettle();
      final first = find.byKey(const Key('phase-001'));
      await tester.ensureVisible(first);
      await tester.tap(first);
      await tester.pumpAndSettle();
      await tester.tap(play);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('fool-header-rule')), findsOneWidget);
      await dragStroke(tester, 'C1 C2');
      expect(find.bySemanticsLabel(english.movesRemaining(24)), findsOneWidget);
      await screenshot(tester, 'tarot-minimalist-board');
    },
  );

  testWidgets('clears levels 006 through 012', (tester) async {
    final source = await rootBundle.loadString(PuzzleCatalog.assetPath);
    final catalog = PuzzleCatalog.parse(source);
    final split = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '007');
    await tester.pumpWidget(
      app.TarotSquaredApp(
        chooseOpening: (_) => 0,
        catalog: catalog,
        artwork: await Artwork.load(),
        initialLanguage: 'pt',
        initialCardEdition: CardEdition.minimal,
        unlockedPuzzle: '006',
      ),
    );
    await tester.pumpAndSettle();
    final play = find.text(portuguese.play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    final market = find.byKey(const Key('phase-006'));
    await tester.ensureVisible(market);
    final phaseLabel = RegExp.escape(
      portuguese.phaseLabel(6, portuguese.marketDayTitle),
    );
    expect(
      find.bySemanticsLabel(
        RegExp(
          '$phaseLabel.*${portuguese.wands}.*${portuguese.cups}.*${portuguese.coins}',
        ),
      ),
      findsOneWidget,
    );
    await screenshot(tester, 'tarot-squared-market-day-path');
    await tester.tap(market);
    await tester.pumpAndSettle();
    expect(find.text(portuguese.marketDayStory), findsOneWidget);
    await screenshot(tester, 'tarot-squared-market-day-preview');
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    final panel = find.byKey(const Key('fool-suit-panel'));
    for (final (suit, name) in [
      ('wand', portuguese.wands),
      ('cup', portuguese.cups),
      ('coin', portuguese.coins),
    ]) {
      expect(
        find.descendant(
          of: panel,
          matching: find.byKey(Key('puzzle-suit-$suit')),
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(name), findsOneWidget);
    }
    await screenshot(tester, 'tarot-squared-market-day-board');
    for (final (step, (trace, light, water, coins))
        in marketDayReplay.indexed) {
      await dragStroke(tester, trace, size: marketDaySize);
      for (final (cell, progress, quota) in [
        ('C3', light, 16),
        ('F3', water, 23),
        ('C5', coins, 28),
      ]) {
        final counter = find.byKey(Key('target-value-$cell'));
        expect(
          tester.widget<Text>(counter).data,
          portuguese.targetProgress(progress, quota),
          reason: trace,
        );
      }
      if (step == 1) await screenshot(tester, 'tarot-squared-market-day-work');
    }
    expect(find.text(portuguese.returnToPath), findsOneWidget);
    await screenshot(tester, 'tarot-squared-market-day-complete');

    await returnToPathAndOpen(tester, portuguese, '007');
    expect(previewTitle(portuguese.fairSplitTitle), findsOneWidget);
    expect(
      previewTarget(portuguese, portuguese.westFloat, portuguese.cups, 50),
      findsOneWidget,
    );
    expect(
      previewTarget(portuguese, portuguese.eastFloat, portuguese.cups, 58),
      findsOneWidget,
    );
    await screenshot(tester, 'tarot-squared-fair-split-preview');
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    final retry = find.text(portuguese.retry);
    final west = find.byKey(const Key('target-value-B3'));
    final east = find.byKey(const Key('target-value-E6'));
    expect(retry, findsNothing);
    await screenshot(tester, 'tarot-squared-fair-split-board');
    for (final (step, (trace, westAmount, eastAmount))
        in fairSplitReplay.indexed) {
      await dragStroke(tester, trace, size: split.size);
      expect(
        tester.widget<Text>(west).data,
        portuguese.targetProgress(westAmount, 50),
      );
      expect(
        tester.widget<Text>(east).data,
        portuguese.targetProgress(eastAmount, 58),
      );
      if (step == 9) {
        expect(find.text(portuguese.fillTogetherHint), findsOneWidget);
        expect(retry, findsNothing);
        await screenshot(tester, 'tarot-squared-fair-split-spill');
      }
    }
    expect(find.text(portuguese.fillTogetherHint), findsNothing);
    expect(find.bySemanticsLabel(portuguese.starRating(3)), findsOneWidget);
    await screenshot(tester, 'tarot-squared-fair-split-complete');

    await returnToPathAndOpen(tester, portuguese, '008');
    expect(previewTitle(portuguese.fromBehindTitle), findsOneWidget);
    expect(find.text(portuguese.moveLimit(18)), findsOneWidget);
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    final lamp = find.byKey(const Key('target-value-D4'));
    expect(find.byKey(const Key('arrival-ribbons')), findsNothing);
    expect(find.text(portuguese.fromBehindObjective), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        portuguese.labelWithDetail(
          'D4',
          portuguese.labelWithDetail(
            portuguese.namedTargetProgress(
              portuguese.westFacingLamp,
              portuguese.targetProgress(0, 32),
            ),
            portuguese.aimRight,
          ),
        ),
      ),
      findsOneWidget,
    );
    await screenshot(tester, 'tarot-squared-from-behind-board');
    for (final (trace, light) in fromBehindReplay) {
      await dragStroke(tester, trace);
      expect(
        tester.widget<Text>(lamp).data,
        portuguese.targetProgress(light, 32),
      );
    }
    expect(find.bySemanticsLabel(portuguese.starRating(3)), findsOneWidget);
    await screenshot(tester, 'tarot-squared-from-behind-complete');

    await returnToPathAndOpen(tester, portuguese, '009');
    expect(previewTitle(portuguese.keepMeAPartnerTitle), findsOneWidget);
    expect(find.text(portuguese.keepMeAPartnerStory), findsOneWidget);
    expect(
      previewTarget(portuguese, portuguese.landingBasin, portuguese.cups, 30),
      findsOneWidget,
    );
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    final partner = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '009');
    final basin = find.byKey(const Key('target-value-D7'));
    expect(find.text(portuguese.keepMeAPartnerObjective), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        targetSemantics(portuguese, 'D7', portuguese.landingBasin, 0, 30),
      ),
      findsOneWidget,
    );
    await screenshot(tester, 'tarot-squared-landing-basin-opening');
    for (final (trace, water) in partnerReplay) {
      await dragStroke(tester, trace, size: partner.size);
      expect(
        tester.widget<Text>(basin).data,
        portuguese.targetProgress(water, 30),
        reason: trace,
      );
    }
    expect(find.text(portuguese.returnToPath), findsOneWidget);
    expect(find.bySemanticsLabel(portuguese.starRating(3)), findsOneWidget);
    await screenshot(tester, 'tarot-squared-landing-basin-complete');

    await returnToPathAndOpen(tester, portuguese, '010');
    expect(previewTitle(portuguese.nightFishingTitle), findsOneWidget);
    expect(find.text(portuguese.nightFishingStory), findsOneWidget);
    expect(
      previewTarget(portuguese, portuguese.harbourLamp, portuguese.wands, 20),
      findsOneWidget,
    );
    expect(
      previewTarget(portuguese, portuguese.mooringCord, portuguese.swords, 29),
      findsOneWidget,
    );
    await screenshot(tester, 'tarot-squared-night-fishing-preview');
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    final night = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '010');
    final harbour = find.byKey(const Key('target-value-C5'));
    final mooring = find.byKey(const Key('target-value-F5'));
    expect(find.text(portuguese.nightFishingObjective), findsOneWidget);
    await screenshot(tester, 'tarot-squared-night-fishing-opening');
    for (final (index, (trace, light, cut)) in nightFishingReplay.indexed) {
      await dragStroke(tester, trace, size: night.size);
      expect(
        tester.widget<Text>(harbour).data,
        portuguese.targetProgress(light, 20),
        reason: trace,
      );
      expect(
        tester.widget<Text>(mooring).data,
        portuguese.targetProgress(cut, 29),
        reason: trace,
      );
      if (index == 2) {
        expect(find.text(portuguese.linkMovesRemaining(2)), findsOneWidget);
        await screenshot(tester, 'tarot-squared-night-fishing-setup');
      }
    }
    expect(find.text(portuguese.returnToPath), findsOneWidget);
    expect(
      find.bySemanticsLabel(portuguese.journeyFragmentFound),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(portuguese.starRating(3)), findsOneWidget);
    await screenshot(tester, 'tarot-squared-night-fishing-complete');
    await tester.tap(find.text(portuguese.returnToPath));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('phase-preview')), findsNothing);
    await tester.tap(find.byKey(const Key('view-fool-journey')));
    await tester.pumpAndSettle();
    expect(find.text(portuguese.foolFragments(10, 10)), findsOneWidget);
    await screenshot(tester, 'tarot-squared-fool-journey');
    await tester.tap(find.byTooltip(portuguese.close));
    await tester.pumpAndSettle();
    await openUnlockedPreview(tester, '011');
    expect(previewTitle(portuguese.brokenRoadTitle), findsOneWidget);
    expect(find.text(portuguese.brokenRoadStory), findsOneWidget);
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    final bell = find.byKey(const Key('target-value-E4'));
    expect(find.text(portuguese.brokenRoadObjective), findsOneWidget);
    expect(find.byKey(const Key('broken-road-scene')), findsOneWidget);
    expect(find.byKey(const Key('arrival-ribbons')), findsNothing);
    expect(
      find.bySemanticsLabel(
        portuguese.labelWithDetail('C2', portuguese.roadGap),
      ),
      findsOneWidget,
    );
    await screenshot(tester, 'tarot-squared-broken-road-opening');
    await dragStroke(tester, 'B1 E1 E4 B4 B1');
    expect(
      find.bySemanticsLabel(portuguese.movesRemaining(18)),
      findsOneWidget,
    );
    expect(tester.widget<Text>(bell).data, portuguese.targetProgress(0, 11));
    for (final (trace, total) in brokenRoadReplay) {
      await dragStroke(tester, trace);
      expect(
        tester.widget<Text>(bell).data,
        portuguese.targetProgress(total, 11),
      );
    }
    expect(find.bySemanticsLabel(portuguese.starRating(3)), findsOneWidget);
    expect(find.text(portuguese.returnToPath), findsOneWidget);
    await screenshot(tester, 'tarot-squared-broken-road-complete');
    await returnToPathAndOpen(tester, portuguese, '012');
    expect(previewTitle(portuguese.drawbridgeTitle), findsOneWidget);
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    final drawbridge = catalog.puzzles.singleWhere(
      (puzzle) => puzzle.id == '012',
    );
    final marker = find.byKey(const Key('target-value-E1'));
    final leap = find.byKey(const Key('arm-leap'));
    final deck = find.byKey(const Key('open-power-deck'));
    expect(deck, findsNothing);
    await tester.tap(find.byTooltip(portuguese.howToPlay));
    await tester.pumpAndSettle();
    final leapTab = find.text(portuguese.leapPower);
    expect(leapTab, findsNothing);
    await tester.tap(find.byTooltip(portuguese.close));
    await tester.pumpAndSettle();
    await dragStroke(tester, 'A1 A2', size: drawbridge.size);
    await dragStroke(tester, 'C1 D1', size: drawbridge.size);
    expect(tester.widget<Text>(marker).data, portuguese.targetProgress(2, 6));
    expect(find.text(portuguese.leapHint(portuguese.cups)), findsOneWidget);
    await tester.tap(find.byTooltip(portuguese.howToPlay));
    await tester.pumpAndSettle();
    await tester.ensureVisible(leapTab);
    await tester.tap(leapTab);
    await tester.pumpAndSettle();
    expect(find.text(portuguese.helpLeapBody), findsOneWidget);
    await tester.tap(find.byTooltip(portuguese.close));
    await tester.pumpAndSettle();
    await screenshot(tester, 'tarot-squared-drawbridge-teaching');
    await dragStroke(tester, 'C1 C2', size: drawbridge.size);
    await tester.tap(deck);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('deck-fool-card')), findsOneWidget);
    expect(find.text(portuguese.leapPower), findsOneWidget);
    await tester.tap(leap);
    await tester.pumpAndSettle();
    await dragStroke(tester, drawbridgeLeap, size: drawbridge.size);
    expect(find.byKey(const Key('leap-acquisition')), findsOneWidget);
    expect(find.byKey(const Key('leap-title-box')), findsOneWidget);
    expect(find.text(portuguese.leapUsesPerAttempt), findsOneWidget);
    expect(find.byKey(const Key('fool-card-fragment-slots')), findsOneWidget);
    await screenshot(tester, 'tarot-squared-leap-acquired');
  });
  for (final edition in CardEdition.values) {
    testWidgets(
      'Market Day 006: ${edition.name} failure, retry and linked clear',
      (tester) async {
        final catalog = PuzzleCatalog.parse(
          await rootBundle.loadString(PuzzleCatalog.assetPath),
        );
        await tester.pumpWidget(
          app.TarotSquaredApp(
            chooseOpening: (_) => 0,
            initialCardEdition: edition,
            initialLanguage: 'en',
            catalog: catalog,
            artwork: await Artwork.load(),
            unlockedPuzzle: '006',
          ),
        );
        await tester.pumpAndSettle();
        final play = find.text(english.play);
        await tester.tap(play);
        await tester.pumpAndSettle();
        await openUnlockedPreview(tester, '006');
        expect(previewTitle(english.marketDayTitle), findsOneWidget);
        expect(
          previewTarget(english, english.paymentPan, english.coins, 28),
          findsOneWidget,
        );
        await tester.ensureVisible(play);
        await tester.tap(play);
        await tester.pumpAndSettle();

        for (final trace in marketDayLoss) {
          await dragStroke(tester, trace, size: marketDaySize);
        }
        final dialog = find.byType(DialogPanel);
        String targetReadout(String target, int current, int quota) =>
            english.namedTargetProgress(
              target,
              english.targetProgress(current, quota),
            );
        expect(
          find.descendant(
            of: dialog,
            matching: find.text(targetReadout(english.paymentPan, 11, 28)),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: dialog,
            matching: find.textContaining(english.marketLamp),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: dialog,
            matching: find.textContaining(english.marketInlet),
          ),
          findsNothing,
        );
        await screenshot(tester, 'tarot-squared-006-${edition.name}-failed');
        await tester.tap(find.text(english.retry));
        await tester.pumpAndSettle();
        expect(dialog, findsNothing);
        expect(
          find.bySemanticsLabel(english.movesRemaining(18)),
          findsOneWidget,
        );
        void expectTarget(String cell, int current, int quota) {
          final counter = find.byKey(Key('target-value-$cell'));
          expect(
            tester.widget<Text>(counter).data,
            english.targetProgress(current, quota),
          );
        }

        expectTarget('C3', 0, 16);
        expectTarget('F3', 0, 23);
        expectTarget('C5', 0, 28);

        for (final (step, trace) in marketDayLinkedReplay.indexed) {
          await dragStroke(tester, trace, size: marketDaySize);
          if (step == 1) {
            expect(find.text(english.linkMovesRemaining(2)), findsOneWidget);
            await screenshot(
              tester,
              'tarot-squared-006-${edition.name}-linked',
            );
          }
          if (step == 3) {
            expect(find.text(english.linkMovesRemaining(1)), findsNothing);
            expectTarget('C3', 4, 16);
            expectTarget('F3', 0, 23);
            expectTarget('C5', 27, 28);
          }
        }
        expect(find.bySemanticsLabel(english.starRating(3)), findsOneWidget);
        await returnToPathAndOpen(tester, english, '007');
        expect(previewTitle(english.fairSplitTitle), findsOneWidget);
      },
    );
    testWidgets(
      'moving markers 013: ${edition.name} lights the lantern at its current cell',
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
            unlockedPuzzle: 'cleared:012',
            saveUnlock: (id) async => saves.add(id),
          ),
        );
        await tester.pumpAndSettle();
        final play = find.text(english.play);
        await tester.tap(play);
        await tester.pumpAndSettle();
        final phase = find.byKey(const Key('phase-013'));
        await tester.ensureVisible(phase);
        await tester.tap(phase);
        await tester.pumpAndSettle();
        expect(previewTitle(english.landingLightTitle), findsOneWidget);
        await tester.ensureVisible(play);
        await tester.tap(play);
        await tester.pumpAndSettle();

        await screenshot(tester, 'tarot-squared-013-${edition.name}');
        final deck = find.byKey(const Key('open-power-deck'));
        final marker = find.byKey(const Key('target-value-E1'));
        expect(
          find.bySemanticsLabel(english.movesRemaining(12)),
          findsOneWidget,
        );
        expect(deck, findsOneWidget);
        await dragStroke(tester, landingLightOpening);
        expect(tester.widget<Text>(marker).data, english.targetProgress(4, 17));
        expect(
          find.bySemanticsLabel(
            targetSemantics(english, 'E2', english.floatingLantern, 4, 17),
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(english.labelWithDetail('E1', english.sword)),
          findsOneWidget,
        );
        await tester.tap(deck);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('arm-leap')));
        await tester.pumpAndSettle();
        await dragStroke(tester, landingLightLeap);
        expect(tester.widget<Text>(marker).data, english.targetProgress(9, 17));
        expect(deck, findsNothing);
        expect(saves, isEmpty);

        for (final trace in landingLightLeapReplay) {
          await dragStroke(tester, trace);
        }
        expect(
          tester.widget<Text>(marker).data,
          english.targetProgress(17, 17),
        );
        expect(find.bySemanticsLabel(english.starRating(3)), findsOneWidget);
        expect(saves, ['014']);
        await screenshot(tester, 'tarot-squared-013-${edition.name}-complete');
        await returnToPathAndOpen(tester, english, '014');
        expect(previewTitle(english.acrossTheWeirTitle), findsOneWidget);
      },
    );
    testWidgets(
      'moving markers 014: ${edition.name} cuts the cord and fills the barrel',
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
            unlockedPuzzle: 'cleared:013',
            saveUnlock: (id) async => saves.add(id),
          ),
        );
        await tester.pumpAndSettle();
        final play = find.text(english.play);
        await tester.tap(play);
        await tester.pumpAndSettle();
        final phase = find.byKey(const Key('phase-014'));
        await tester.ensureVisible(phase);
        await tester.tap(phase);
        await tester.pumpAndSettle();
        expect(previewTitle(english.acrossTheWeirTitle), findsOneWidget);
        await tester.ensureVisible(play);
        await tester.tap(play);
        await tester.pumpAndSettle();

        await screenshot(tester, 'tarot-squared-014-${edition.name}');
        final size = catalog.puzzles
            .singleWhere((puzzle) => puzzle.id == '014')
            .size;
        final barrel = find.byKey(const Key('target-value-B5'));
        expect(
          find.bySemanticsLabel(english.movesRemaining(13)),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(english.swords), findsOneWidget);
        expect(find.bySemanticsLabel(english.cups), findsOneWidget);
        final suits = tester.getRect(find.byKey(const Key('fool-suit-panel')));
        final grid = tester.getRect(find.byKey(const Key('fool-grid')));
        final deck = find.byKey(const Key('open-power-deck'));
        final button = tester.getRect(deck);
        final face = tester.getRect(find.byKey(const Key('power-deck-face')));
        final sword = tester.getRect(
          find.byKey(const Key('puzzle-suit-sword')),
        );
        final cup = tester.getRect(find.byKey(const Key('puzzle-suit-cup')));
        expect(face.left - cup.right, closeTo(cup.left - sword.right, .01));
        expect(button.center.dy, closeTo(suits.center.dy, .01));
        expect(button.bottom, lessThanOrEqualTo(grid.top));
        await tester.tap(deck);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('arm-leap')));
        await tester.pumpAndSettle();
        await dragStroke(tester, weirLeap, size: size);
        expect(
          find.bySemanticsLabel(
            targetSemantics(
              english,
              'C5',
              english.floatingBarrel,
              0,
              23,
              suit: english.cups,
            ),
          ),
          findsOneWidget,
        );
        for (final (trace, water) in weirLeapReplay) {
          await dragStroke(tester, trace, size: size);
          expect(
            tester.widget<Text>(barrel).data,
            english.targetProgress(water, 23),
          );
          if (water < 23) expect(saves, isEmpty);
        }
        expect(find.bySemanticsLabel(english.starRating(3)), findsOneWidget);
        expect(saves, ['015']);
        await screenshot(tester, 'tarot-squared-014-${edition.name}-complete');
        await returnToPathAndOpen(tester, english, '015');
        expect(previewTitle(english.farBankTitle), findsOneWidget);
      },
    );
  }
}
