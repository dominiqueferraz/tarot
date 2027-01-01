import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/mechanic_pages.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/shape_feedback.dart';
import 'package:tarot_squared/main.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';

import '../test/app_test.dart' show openPhase, showPhasePreview;
import '../test/board_ui_harness.dart';
import '../test/element_touch_replay.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  const capture = bool.fromEnvironment('CAPTURE_TAROT_UI');
  Future<void> captureOpening(String name, {WidgetTester? gestureFrame}) async {
    final output = File(
      '${Directory.systemTemp.path}/tarot-elements-$name.png',
    );
    if (gestureFrame == null) {
      await output.writeAsBytes(await binding.takeScreenshot(name));
    } else {
      final inMotion =
          name.endsWith('-evaporating') ||
          name.endsWith('-burnout') ||
          name.endsWith('-falling');
      if (!inMotion) await gestureFrame.pumpAndSettle();
      var boundary = gestureFrame.renderObject(
        name.endsWith('-complete')
            ? find.byKey(const Key('campaign-replay-surface'))
            : name.endsWith('-launch')
            ? find.byKey(const Key('phase-preview'))
            : name.contains('-reserve-help-')
            ? find.byType(MechanicPages)
            : find.byType(ElementPage),
      );
      while (boundary is! RenderRepaintBoundary) {
        boundary = boundary.parent!;
      }
      final image = boundary.toImageSync(pixelRatio: 2);
      Future<void> saveFrame() async {
        try {
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.png,
          ))!;
          await output.writeAsBytes(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
          debugPrint('Board screenshot ${output.path}');
        } finally {
          image.dispose();
        }
      }

      if (inMotion) {
        addTearDown(saveFrame);
      } else {
        await saveFrame();
      }
      return;
    }
    debugPrint('Board screenshot ${output.path}');
  }

  testWidgets(
    'the closing cascade fires before the win dialog',
    (tester) => checkClosingCascade(
      tester,
      win: true,
      captureFrame: const bool.fromEnvironment('CAPTURE_CLOSING_CASCADE')
          ? (name) => captureOpening(name, gestureFrame: tester)
          : null,
    ),
  );
  testWidgets(
    '013 opens the scroll in two hits',
    (tester) => checkScrollLesson(
      tester,
      captureScroll: const bool.fromEnvironment('CAPTURE_SCROLL')
          ? () => captureOpening('scroll', gestureFrame: tester)
          : null,
    ),
  );
  testWidgets(
    '013 keeps the hint after a longer trace',
    (tester) => checkScrollLesson(tester, longTrace: true, reduced: true),
  );
  testWidgets(
    '013 permits a different opening',
    (tester) => checkScrollLesson(tester, detour: true),
  );
  testWidgets(
    '020 points the first missed roll hint at the gauge',
    (tester) => checkArcanaReserve(tester, miss: true),
  );
  testWidgets(
    'earn and place a reserve card',
    (tester) => checkArcanaReserve(
      tester,
      captureState: capture
          ? (state) =>
                captureOpening('scenic-reserve-$state', gestureFrame: tester)
          : null,
    ),
  );
  testWidgets(
    'card taps tolerate drift and drags cannot fire on return',
    checkCardTaps,
  );
  testWidgets(
    'angled swipes preview the release and can continue into diamonds',
    (tester) => checkAngledSwipes(
      tester,
      capture: const bool.fromEnvironment('CAPTURE_ANGLED_SWIPE')
          ? () => captureOpening('angled-swipe', gestureFrame: tester)
          : null,
    ),
  );
  testWidgets(
    'quick traces survive sparse events and refill',
    checkQuickTraces,
  );
  for (final entry in longElementTraces.entries) {
    testWidgets(
      'long ${entry.key} traces survive a stray cell at a turn',
      (tester) => checkLongElementTrace(tester, entry.value),
    );
  }
  testWidgets(
    'Slow Mode saves the setting and slows down a Salt trace',
    checkSlowMode,
  );
  testWidgets(
    'the first cascade asks about slow mode after the cards fire',
    (tester) => checkFirstCascadeSpeed(
      tester,
      captureFrame: capture
          ? (name) => captureOpening(name, gestureFrame: tester)
          : null,
    ),
  );
  if (Platform.isIOS) {
    testWidgets('iOS haptics reports playback support', (tester) async {
      const channel = MethodChannel('tarot/haptics');
      for (final cue in BoardImpact.values) {
        final played = await channel.invokeMethod<bool>('impact', cue.name);
        expect(played, isA<bool>());
      }
    });
  }
  testWidgets(
    'haptics switch persists and controls ordinary moves',
    checkHapticsSetting,
  );
  testWidgets(
    'square and diamond haptics follow closure and quick or held release',
    checkShapeHaptics,
  );
  testWidgets(
    'forming a Four during Sulfur burnout uses a normal refill',
    (tester) => checkFourRefill(
      tester,
      captureFrame: capture
          ? (name) => captureOpening(name, gestureFrame: tester)
          : null,
    ),
  );
  testWidgets('a diamond sweeps, fills a Two and charges the gauge', (
    tester,
  ) async {
    final data = jsonDecode(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    ) as Map<String, dynamic>;
    final rows = (data['puzzles'] as List).take(22).toList();
    final fixture = rows.last as Map<String, dynamic>;
    fixture
      ..remove('companion')
      ..remove('suggestions')
      ..remove('openingValues')
      ..remove('saltStock')
      ..addAll({
        'board': [
          'CSWCOCS',
          'OCWSWSC',
          'CW_WWOO',
          'SSWWSCC',
          'CSSOWSO',
          'OSOCCWC',
        ],
        'goals': {'W': 18, 'O': 12},
        'saltEvery': 0,
        'maxRank': 3,
      });
    final catalog = PuzzleCatalog.parse(jsonEncode({...data, 'puzzles': rows}));
    final puzzle = catalog.puzzles.last;
    final reserve = ArcanaReserve(saved: ['99', '0', '0', 'wheel=2']);
    final deal = ElementDeal(puzzle);
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: await Artwork.load(),
        initialLanguage: 'en',
        unlockedPuzzle: puzzle.id,
        reserve: reserve,
      ),
    );
    await openPhase(tester, puzzle.id);
    final route = [
      'C2',
      'D3',
      'C4',
      'B3',
      'C2',
    ].map(deal.size.parseCell).toList();
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    Offset center(int cell) =>
        board.topLeft +
        Offset(
          (deal.size.columnOf(cell) + .5) * pitch,
          (deal.size.rowOf(cell) + .5) * pitch,
        );
    final moves = find.byKey(const Key('board-moves'));
    expect(tester.widget<Text>(moves).data, '${puzzle.limit}');
    final drag = await tester.startGesture(center(route.first));
    for (final cell in route.skip(1)) {
      await drag.moveTo(center(cell));
    }
    await drag.up();
    await tester.pump();
    expect(tester.widget<Text>(moves).data, '${puzzle.limit - 1}');
    await tester.pumpAndSettle();
    expect(deal.play(route), isTrue);
    expect(deal.arrivals, 10);
    expect(deal.board, contains(ElementTile.wand2));
    expect(reserve.count(ElementTile.fool), 1);
    expect(reserve.chance, 0);
    final strings = lookupAppLocalizations(const Locale('en'));
    final notice = find.text(strings.reserveEarned(strings.foolChapter));
    expect(notice, findsOneWidget);
    expect(
      tester.getRect(notice).bottom,
      lessThan(tester.getRect(find.byKey(const Key('reserve-gauge'))).top),
    );
    expect(find.byType(ElementPage), findsOneWidget);
    BoardUiHarness.verifyCountdown(tester, deal, find.byType(ElementGoals));
    const screenshot = String.fromEnvironment('DIAMOND_SCREENSHOT');
    if (screenshot.isNotEmpty) {
      final bytes = await binding.takeScreenshot('diamond-trace');
      final output = File(screenshot);
      await output.writeAsBytes(bytes);
      debugPrint('Board screenshot ${output.path}');
    }
  });
  testWidgets('plays the Drawbridge and Magician guides by touch', (
    tester,
  ) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final artwork = await Artwork.load();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    for (final id in ['016', '019', '021', '026', '031', '036', '046']) {
      final puzzle = catalog.puzzles.firstWhere((p) => p.id == id);
      final deal = ElementDeal(puzzle);
      await tester.pumpWidget(
        TarotSquaredApp(
          key: ValueKey(id),
          catalog: catalog,
          artwork: artwork,
          initialCardEdition: CardEdition.engraved,
          initialLanguage: 'en',
          unlockedPuzzle: id,
        ),
      );
      await tester.pumpAndSettle();
      await showPhasePreview(tester, id);
      BoardUiHarness.verifyLaunch(
        tester,
        puzzle,
        catalog.puzzles.indexOf(puzzle) + 1,
        label: 'Guided level $id',
      );
      if (capture && (id == '016' || id == '026')) {
        await captureOpening('scenic-$id-launch', gestureFrame: tester);
      }
      final play = find.text(
        AppLocalizations.of(
          tester.element(find.byKey(const Key('phase-preview'))),
        )!.play,
      );
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pumpAndSettle();
      if (puzzle.awardsFool) await continueFromFool(tester);
      BoardUiHarness.verifyElements(tester, deal, label: 'Guided level $id');
      final board = tester.getRect(find.byKey(const Key('element-board')));
      final pitch = board.width / deal.size.columns;
      Offset center(int cell) =>
          board.topLeft +
          Offset(
            (deal.size.columnOf(cell) + .5) * pitch,
            (deal.size.rowOf(cell) + .5) * pitch,
          );
      final strings = AppLocalizations.of(
        tester.element(find.byType(ElementPage)),
      )!;
      var usedWildcard = false;
      Future<void> trace(List<int> path) async {
        final drag = await tester.startGesture(center(path.first));
        for (final i in path.skip(1)) {
          await drag.moveTo(center(i));
          await tester.pump();
          if (deal.board[i] == ElementTile.wild) {
            final form = elementName(strings, deal.inheritedTile(path, i));
            expect(
              find.bySemanticsLabel(
                RegExp(RegExp.escape(strings.elementWildShape(form))),
              ),
              findsWidgets,
            );
            usedWildcard = true;
          }
        }
        await drag.up();
        expect(deal.play(path), isTrue);
        await tester.pumpAndSettle();
        BoardUiHarness.verifyCountdown(tester, deal, find.byType(ElementGoals));
        expect(
          find.bySemanticsLabel(strings.movesRemaining(deal.remaining)),
          findsOneWidget,
          reason: 'level $id input',
        );
      }

      if (id == '016') {
        expect(find.text(strings.elementSmallDiamondHint), findsOneWidget);
      }
      while (deal.lesson != null) {
        if (capture && id == '016' && deal.moves >= 6) {
          await captureOpening(
            'scenic-016-salt-guide-${deal.moves + 1}',
            gestureFrame: tester,
          );
        }
        if (id == '026') {
          BoardUiHarness.verifySulfurGuide(tester, deal);
          if (capture) {
            await captureOpening(
              'scenic-026-sulfur-guide-${deal.moves + 1}',
              gestureFrame: tester,
            );
          }
        }
        await trace(deal.lesson!);
      }
      if (puzzle.awardsFool) {
        expect(deal.level.suggestions, deal.level.guide);
        expect(find.text(strings.practiceFoolHint), findsNothing);
        await trace(deal.practiceDiamond!.path);
        expect(find.text(strings.practiceFoolHint), findsOneWidget);
      }
      if (id == '026') BoardUiHarness.verifySulfurGuide(tester, deal);
      if (id == '046') {
        final wildcardTrace = deal
            .options(traceDepth: 2)
            .firstWhere(
              (move) =>
                  move.kind == ElementMove.trace &&
                  deal.board[move.path.last] == ElementTile.wild,
            );
        await trace(wildcardTrace.path);
        expect(usedWildcard, true);
      }
    }
  });
  testWidgets(
    'preview and first gesture on 016',
    (tester) => replayElementChapter(
      tester,
      opening: '016',
      endAt: '050',
      captureOpening: capture
          ? (name) => captureOpening(
              name,
              gestureFrame:
                  name.endsWith('-complete') ||
                      name.endsWith('-diamond-guide') ||
                      name.endsWith('-card') ||
                      name.endsWith('-evaporating') ||
                      name.endsWith('-falling') ||
                      name.endsWith('-after-trace') ||
                      name.endsWith('-rectangle')
                  ? tester
                  : null,
            )
          : null,
    ),
  );
}
