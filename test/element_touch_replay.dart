import 'dart:convert';
import 'dart:math' show Random;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SwitchListTile;
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/fool_fragments.dart';
import 'package:tarot_squared/fool/hatch_slide.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/trace_halo.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'hint_checks.dart';
import 'app_test.dart' show openPhase, selectHelpLesson;
import 'companion_replays.dart';
import 'live_routes.dart';
import 'board_ui_harness.dart';

Finder cardAwardDialog(FragmentSeries series) {
  final name = series.card.name;
  final power = series == FragmentSeries.fool || series == FragmentSeries.magician;
  return find.byKey(Key(power ? '$name-power-acquisition' : '$name-acquisition'));
}

void expectNoReserveNotice(AppLocalizations strings) {
  for (final series in FragmentSeries.values) {
    final message = strings.reserveEarned(series.card.title(strings)!);
    expect(find.text(message), findsNothing);
  }
  expect(find.text(strings.reserveAward), findsNothing);
}

const longElementTraces = {
  'Salt': 'aaaaaaaaaaaa',
  'Sulfur': 'uvkuvkuvkuvk',
  'Salt and Sulfur': 'auavkauavkau',
  'Mercury': 'mmmmmmmmmmmm',
  'Copper': 'rlirlirlirli',
};

Future<void> checkScrollLesson(
  WidgetTester tester, {
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
  String language = 'en',
  bool detour = false,
  bool showCharge = false,
  bool longTrace = false,
  bool reduced = false,
  bool haptics = true,
  Future<void> Function()? captureScroll,
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: reduced);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final words = lookupAppLocalizations(Locale(language));
  await tester.pumpWidget(
    TarotSquaredApp(
      key: UniqueKey(),
      catalog: catalog,
      artwork: loadedArt ?? await Artwork.load(),
      initialLanguage: language,
      initialHaptics: haptics,
      unlockedPuzzle: '013',
    ),
  );
  await tester.pumpAndSettle();
  await openPhase(tester, '013', strings: words);
  final deal = tester
      .widget<ElementPage>(find.byType(ElementPage))
      .active!
      .elements;
  final board = tester.getRect(find.byKey(const Key('element-board')));
  final pitch = board.width / deal.size.columns;
  Offset at(int i) =>
      board.topLeft +
      Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) * pitch;
  final scroll = deal.size.parseCell('E4');
  final blank = deal.size.parseCell('C4');
  if (showCharge) deal.board[blank] = ElementTile.blank;
  final impacts = _recordImpacts(tester);
  final hint = find.byKey(const Key('fool-help-bubble'));
  Future<TestGesture> trace(List<int> path) async {
    final drag = await tester.startGesture(at(path.first));
    await tester.pump();
    expect(hint, findsNothing);
    for (final cell in path.skip(1)) {
      await drag.moveTo(at(cell));
      await tester.pump();
    }
    return drag;
  }

  expect(find.text(words.scrollOpenHint), findsOneWidget);
  expect(deal.board[scroll], ElementTile.salt);
  expect(
    find.bySemanticsLabel(words.labelWithDetail('E4', words.boardScroll)),
    findsOneWidget,
  );
  final paths = deal.level.suggestions;
  final hold = await trace(paths.first);
  await hold.cancel();
  await tester.pumpAndSettle();
  expect(deal.moves, 0);
  expect(deal.halfOpenScrolls, isEmpty);
  expect(find.text(words.scrollOpenHint), findsOneWidget);
  if (longTrace) {
    await (await trace(
      ['C2', 'C3', 'D3', 'E3', 'E4'].map(deal.size.parseCell).toList(),
    )).up();
    await tester.pumpAndSettle();
    expect(deal.moves, 1);
    expect(deal.halfOpenScrolls, {scroll});
    expect(find.text(words.scrollReleaseHint), findsOneWidget);
    expect(deal.progress[ElementTile.scroll], 0);
    await (await trace(['A5', 'B5'].map(deal.size.parseCell).toList())).up();
    await tester.pumpAndSettle();
    expect(deal.moves, 2);
    expect(deal.halfOpenScrolls, isEmpty);
    expect(deal.progress[ElementTile.scroll], 0);
    expect(
      find.bySemanticsLabel(words.labelWithDetail('E4', words.boardScroll)),
      findsOneWidget,
    );
    expect(deal.reclosedScroll, scroll);
    expect(find.text(words.scrollReturnHint), findsOneWidget);
    expect(tester.getRect(hint).contains(at(scroll)), isFalse);
    final next = deal.options().first;
    await (await trace(next.path)).up();
    await tester.pumpAndSettle();
    expect(deal.moves, 3);
    expect(find.text(words.scrollReturnHint), findsNothing);
    return;
  }
  if (detour) {
    await (await trace(
      ['C2', 'E2', 'E3', 'C3', 'C2'].map(deal.size.parseCell).toList(),
    )).up();
    await _pumpToAnimationFrame(tester, () {
      return find.byKey(const ValueKey('scroll-fall-C3')).evaluate().isNotEmpty;
    }, 'the covered Salt falling to C3');
    await tester.pumpAndSettle();
    expect(deal.moves, 1);
    expect(deal.scrolls, contains(deal.size.parseCell('C3')));
    expect(deal.board[deal.size.parseCell('C3')], ElementTile.salt);
    expect(deal.halfOpenScrolls, isEmpty);
    expect(hint, findsNothing);
    return;
  }
  late ElementTile revealed;
  for (final (i, path) in paths.indexed) {
    expect(
      find.text(i == 0 ? words.scrollOpenHint : words.scrollReleaseHint),
      findsOneWidget,
    );
    final bubble = tester.getRect(hint);
    for (final cell in path) {
      expect(bubble.contains(at(cell)), isFalse);
    }
    impacts.clear();
    final release = find.byKey(const ValueKey('scroll-release-E4'));
    expect(release, findsNothing);
    await (await trace(path)).up();
    await tester.pump();
    if (i == 1 && !reduced) {
      await _pumpToAnimationFrame(
        tester,
        () => release.evaluate().isNotEmpty,
        'scroll opening fully at E4',
      );
      await _pumpToAnimationFrame(
        tester,
        () => find
            .descendant(
              of: release,
              matching: find.byKey(const Key('scroll-unfurled')),
            )
            .evaluate()
            .isNotEmpty,
        'fully unrolled spell at E4',
      );
      expect(release, findsOneWidget);
      expect(find.byKey(const Key('scroll-spell-burst')), findsOneWidget);
    } else {
      expect(release, findsNothing);
    }
    await tester.pumpAndSettle();
    expect(release, findsNothing);
    expect(impacts, haptics ? isNotEmpty : isEmpty);
    expect(deal.moves, i + 1);
    if (i == 0) {
      revealed = deal.board[scroll];
      final piece = find.descendant(
        of: find.byWidgetPredicate((w) => w is Opacity && w.opacity == .40),
        matching: find.byWidgetPredicate(
          (w) => w is ElementGlyph && w.tile == revealed,
        ),
      );
      expect(piece, findsOneWidget);
      expect((tester.getCenter(piece) - at(scroll)).distance, lessThan(1));
      await captureScroll?.call();
    }
    expect(revealed.traceable, isTrue);
    expect(deal.board[scroll], revealed);
    expect(deal.halfOpenScrolls, i == 0 ? {scroll} : isEmpty);
    expect(deal.progress[ElementTile.scroll], i);
    final piece = elementName(words, revealed);
    expect(
      find.bySemanticsLabel(
        words.labelWithDetail(
          'E4',
          i == 0 ? words.labelWithDetail(piece, words.scrollWater) : piece,
        ),
      ),
      findsOneWidget,
    );
  }
  expect(hint, findsNothing);
  expect(deal.covered(scroll), isFalse);
  if (showCharge) {
    expect(deal.board[blank].rank, 3);
    expect(deal.remaining, greaterThan(0));
    expect(deal.finished, isFalse);
  }
}

Future<void> checkLongElementTrace(
  WidgetTester tester,
  String chain, {
  Artwork? loadedArt,
  String? loadedCatalogSource,
}) async {
  const id = '100';
  const route = [
    'B2',
    'C2',
    'D2',
    'D3',
    'D4',
    'C4',
    'B4',
    'B5',
    'B6',
    'C6',
    'D6',
    'E6',
  ];
  final catalog = PuzzleCatalog.parse(
    jsonEncode({
      'version': 3,
      'diamondFrom': id,
      'puzzles': [
        {
          'id': id,
          'scene': 'farBank',
          'textKey': 'gatedCrossing',
          'moves': 20,
          'par': 12,
          'board': [
            'CCCCCC',
            '.${chain.substring(0, 3)}W.',
            'CCC${chain[3]}OC',
            'C${chain[6]}${chain[5]}${chain[4]}CC',
            'C${chain[7]}CCCC',
            'C${chain.substring(8)}C',
          ],
          'seed': 4567,
          'lesson': [],
          'goals': {'a': 30, 'u': 30, 'm': 30, 'r': 30},
          'maxRank': 6,
          'saltEvery': 5,
          'foolArrival': 0,
          'sulfurLines': true,
        },
      ],
    }),
  );
  final puzzle = catalog.puzzles.single;
  final deal = ElementDeal(puzzle);
  final trace = route.map(deal.size.parseCell).toList();
  expect(deal.play(trace), isTrue);

  await tester.pumpWidget(
    TarotSquaredApp(
      catalog: catalog,
      artwork: loadedArt ?? await Artwork.load(),
      initialLanguage: 'en',
      initialCardEdition: CardEdition.engraved,
    ),
  );
  await tester.pumpAndSettle();
  await openPhase(tester, id);
  final rect = tester.getRect(find.byKey(const Key('element-board')));
  final pitch = rect.width / puzzle.size.columns;
  Offset center(String label) {
    final cell = puzzle.size.parseCell(label);
    return rect.topLeft +
        Offset(
          (puzzle.size.columnOf(cell) + .5) * pitch,
          (puzzle.size.rowOf(cell) + .5) * pitch,
        );
  }

  final gesture = await tester.startGesture(center(route.first));
  await gesture.moveTo(center('D2'));
  await gesture.moveTo(center('D2') + Offset(.66, .28) * pitch);
  await gesture.moveTo(center('D3') + Offset(.66, -.15) * pitch);
  await gesture.moveTo(center('D3'));
  await gesture.moveTo(center('D4'));
  await gesture.moveTo(center('C4') - Offset(.2 * pitch, 0));
  await gesture.moveTo(center('B5') - Offset(0, .2 * pitch));
  await gesture.moveTo(center('B5') + Offset(0, .1 * pitch));
  await gesture.moveTo(center('C6') - Offset(.1 * pitch, 0));
  await gesture.moveTo(center(route.last));
  await gesture.up();
  await tester.pumpAndSettle();
  BoardUiHarness.verifyCountdown(tester, deal, find.byType(ElementGoals));
}

Future<void> checkAngledSwipes(
  WidgetTester tester, {
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
  Future<void> Function()? capture,
}) async {
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final artwork = loadedArt ?? await Artwork.load();
  for (final id in ['017', '021']) {
    await tester.pumpWidget(
      TarotSquaredApp(
        key: ValueKey(id),
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
        initialCardEdition: CardEdition.engraved,
        unlockedPuzzle: id,
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, id);
    final deal = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .active!
        .elements;
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    final at = deal.size.parseCell;
    final diamond = id == '021';
    final first = at(diamond ? 'D4' : 'E1');
    final side = first + 1;
    final origin =
        board.topLeft +
        Offset(
              deal.size.columnOf(first).toDouble(),
              deal.size.rowOf(first).toDouble(),
            ) *
            pitch;
    List<int> preview() =>
        tester.widget<TraceHalo>(find.byType(TraceHalo)).path;
    for (final inset in [.14, .11, .08]) {
      final drag = await tester.startGesture(
        origin + Offset(.8, diamond ? .64 - inset : .36 + inset) * pitch,
      );
      await drag.moveTo(
        origin + Offset(1.2, diamond ? 1 - inset : inset) * pitch,
      );
      await tester.pump();
      expect(preview(), [first, side]);
      if (inset != .08) {
        await drag.cancel();
        await tester.pumpAndSettle();
        expect(deal.moves, 0);
        continue;
      }
      final route = diamond
          ? [first, at('E5'), at('D6'), at('C5'), first]
          : [first, side];
      if (diamond) {
        for (final cell in route.skip(1)) {
          await drag.moveTo(
            board.topLeft +
                Offset(
                      deal.size.columnOf(cell) + .5,
                      deal.size.rowOf(cell) + .5,
                    ) *
                    pitch,
          );
          await tester.pump();
        }
      } else {
        await tester.pump(const Duration(milliseconds: 250));
        await capture?.call();
      }
      expect(preview(), route);
      final expected = ElementDeal(deal.puzzle, refillSeed: deal.refillSeed);
      expect(expected.play(route), isTrue);
      await drag.up();
      await tester.pumpAndSettle();
      expect(deal.moves, 1);
      expect(deal.board, expected.board);
      expect(deal.gilded, expected.gilded);
    }
  }
}

Future<void> checkQuickTraces(
  WidgetTester tester, {
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
}) async {
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final puzzle = catalog.puzzles.firstWhere((p) => p.id == '003');
  final deal = ElementDeal(puzzle);
  await tester.pumpWidget(
    TarotSquaredApp(
      catalog: catalog,
      artwork: loadedArt ?? await Artwork.load(),
      initialLanguage: 'en',
      initialCardEdition: CardEdition.engraved,
      unlockedPuzzle: puzzle.id,
    ),
  );
  await tester.pumpAndSettle();
  await openPhase(tester, puzzle.id);
  final rect = tester.getRect(find.byKey(const Key('element-board')));
  final pitch = rect.width / puzzle.size.columns;
  Offset center(String label) {
    final i = puzzle.size.parseCell(label);
    return rect.topLeft +
        Offset(
          (puzzle.size.columnOf(i) + .5) * pitch,
          (puzzle.size.rowOf(i) + .5) * pitch,
        );
  }

  final wrongStart = await tester.startGesture(center('A3'));
  await wrongStart.moveTo(center('A4'));
  await wrongStart.moveTo(center('C4'));
  await wrongStart.up();
  await tester.pumpAndSettle();
  final s = lookupAppLocalizations(const Locale('en'));
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );

  final resting = await tester.startGesture(center('A7'), pointer: 40);
  final nearTopEdge = Offset(0, -.46 * pitch);
  final trace = await tester.startGesture(
    center('A4') - Offset(0, .56 * pitch),
    pointer: 41,
  );
  await trace.moveTo(center('A4') - Offset(0, .41 * pitch));
  await trace.moveTo(center('B4') + nearTopEdge);
  await resting.up();
  final otherFinger = await tester.startGesture(center('A7'), pointer: 42);
  await otherFinger.moveTo(center('C7'));
  await otherFinger.up();
  await trace.updateWithCustomEvent(
    PointerUpEvent(pointer: 41, position: center('F4') + nearTopEdge),
  );
  expect(
    deal.play(
      'A4 B4 C4 D4 E4 F4'.split(' ').map(puzzle.size.parseCell).toList(),
    ),
    isTrue,
  );
  await tester.pump();
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );

  final next = await tester.startGesture(center('C7'));
  await next.moveTo(center('F7') + Offset(pitch, 0));
  await next.moveTo(center('C7') + Offset(.47 * pitch, 0));
  await next.up();
  await tester.pumpAndSettle();
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );

  final mismatch = await tester.startGesture(center('C7'));
  await mismatch.moveTo(center('E7'));
  await mismatch.moveTo(center('E6'));
  await mismatch.up();
  await tester.pumpAndSettle();
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );

  final corrected = await tester.startGesture(
    center('C7') - Offset(0, .495 * pitch),
    pointer: 44,
  );
  await corrected.moveTo(center('E7') - Offset(0, .55 * pitch));
  await corrected.moveTo(center('F7'));
  await corrected.moveTo(center('E7') + Offset(0, -.46 * pitch));
  await tester.pump();
  await corrected.updateWithCustomEvent(
    PointerUpEvent(
      pointer: 44,
      position: center('E7') + Offset(0, -.6 * pitch),
    ),
  );
  expect(
    deal.play('C7 D7 E7'.split(' ').map(puzzle.size.parseCell).toList()),
    isTrue,
  );
  await tester.pumpAndSettle();
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );
  final drift = await tester.startGesture(
    center('B5') + Offset(0, .45 * pitch),
  );
  await drift.moveTo(center('B6') - Offset(0, .4 * pitch));
  await drift.up();
  await tester.pumpAndSettle();
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );

  final short = await tester.startGesture(
    center('B5') + Offset(.35 * pitch, .4 * pitch),
    pointer: 43,
  );
  await short.updateWithCustomEvent(
    PointerUpEvent(
      pointer: 43,
      position: center('B6') + Offset(.495 * pitch, -.44 * pitch),
    ),
  );
  expect(deal.play(['B5', 'B6'].map(puzzle.size.parseCell).toList()), isTrue);
  await tester.pumpAndSettle();
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );
  BoardUiHarness.verifyCountdown(tester, deal, find.byType(ElementGoals));
}

Future<void> checkCardTaps(
  WidgetTester tester, {
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
}) async {
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final puzzle = catalog.puzzles.firstWhere((p) => p.id == '041');
  final deal = ElementDeal(puzzle);
  await tester.pumpWidget(
    TarotSquaredApp(
      catalog: catalog,
      artwork: loadedArt ?? await Artwork.load(),
      initialLanguage: 'en',
      initialCardEdition: CardEdition.engraved,
      unlockedPuzzle: puzzle.id,
    ),
  );
  await tester.pumpAndSettle();
  await openPhase(tester, puzzle.id);
  final rect = tester.getRect(find.byKey(const Key('element-board')));
  final pitch = rect.width / puzzle.size.columns;
  final card = puzzle.size.parseCell('E1');
  final center = rect.topLeft + Offset(4.5 * pitch, .5 * pitch);
  final s = lookupAppLocalizations(const Locale('en'));
  final drag = await tester.startGesture(center);
  await drag.moveTo(center + Offset(pitch, 0));
  await drag.moveTo(center);
  await drag.up();
  await tester.pumpAndSettle();
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );

  final tap = await tester.startGesture(center + Offset(.49 * pitch, 0));
  await tap.moveTo(center + Offset(.64 * pitch, 0));
  await tap.up();
  expect(deal.play([card]), isTrue);
  await tester.pumpAndSettle();
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );
  BoardUiHarness.verifyCountdown(tester, deal, find.byType(ElementGoals));
}

Future<void> checkSlowMode(
  WidgetTester tester, {
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
}) async {
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final art = loadedArt ?? await Artwork.load();
  final s = lookupAppLocalizations(const Locale('en'));
  var savedFast = true;
  for (final slow in [true, false]) {
    await tester.pumpWidget(
      TarotSquaredApp(
        key: ValueKey(slow),
        catalog: catalog,
        artwork: art,
        initialCardEdition: CardEdition.engraved,
        initialLanguage: 'en',
        unlockedPuzzle: '011',
        initialFastMode: savedFast,
        saveFastMode: (value) async => savedFast = value,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(s.settings));
    await tester.pumpAndSettle();
    final toggle = find.widgetWithText(SwitchListTile, s.slowMode);
    expect(tester.widget<SwitchListTile>(toggle).value, !slow);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, slow);
    expect(savedFast, !slow);
    await tester.tap(find.byTooltip(s.close));
    await tester.pumpAndSettle();
    await openPhase(tester, '011');
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / 8;
    final c1 = board.topLeft + Offset(2.5 * pitch, .5 * pitch);
    final trace = await tester.startGesture(c1);
    await trace.moveTo(c1 + Offset(0, pitch));
    await trace.up();
    await tester.pump();
    final vapour = find.byKey(const Key('salt-vapour-C1'));
    expect(vapour, findsOneWidget);
    if (tester.binding is AutomatedTestWidgetsFlutterBinding) {
      await tester.pump(const Duration(milliseconds: 200));
      expect(vapour, slow ? findsOneWidget : findsNothing);
      if (slow) await tester.pump(const Duration(milliseconds: 121));
      await tester.pump();
      expect(find.text(s.elementSaltAgeHint), findsNothing);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 202));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Transform &&
              (widget.transform.storage[13] + .055 * pitch).abs() < .1,
        ),
        findsWidgets,
      );
      await tester.pump(const Duration(milliseconds: 57));
      expect(find.text(s.elementSaltAgeHint), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.text(s.elementSaltAgeHint), findsOneWidget);
    final a2 = board.topLeft + Offset(.5 * pitch, 1.5 * pitch);
    final swipe = await tester.startGesture(a2);
    await swipe.moveTo(a2 + Offset(pitch, 0));
    await swipe.up();
    await tester.pumpAndSettle();
    expect(find.text(s.elementSaltHalfHint), findsOneWidget);
    final hint = tester.getRect(find.byKey(const Key('fool-help-bubble')));
    for (final cell in [
      const Offset(1.5, 2.5),
      const Offset(1.5, 3.5),
      const Offset(2.5, 3.5),
    ]) {
      expect(hint.contains(board.topLeft + cell * pitch), isFalse);
    }
  }
}

List<Object?> _recordImpacts(WidgetTester tester) {
  final impacts = <Object?>[];
  recordIPhoneImpacts(tester, impacts);
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') impacts.add(call.arguments);
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return impacts;
}

void recordIPhoneImpacts(WidgetTester tester, List<Object?> impacts) {
  const channel = MethodChannel('tarot/haptics');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    if (call.method != 'impact') return false;
    impacts.add(call.arguments);
    return true;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

Future<void> checkHapticsSetting(
  WidgetTester tester, {
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
}) async {
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final art = loadedArt ?? await Artwork.load();
  final s = lookupAppLocalizations(const Locale('en'));
  final saves = <bool>[];
  final impacts = _recordImpacts(tester);
  for (final enabled in [false, true]) {
    await tester.pumpWidget(
      TarotSquaredApp(
        key: UniqueKey(),
        catalog: catalog,
        artwork: art,
        initialLanguage: 'en',
        initialHaptics: saves.lastOrNull ?? true,
        saveHaptics: (value) async => saves.add(value),
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, '001');
    await tester.tap(find.byTooltip(s.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.settingsSound));
    await tester.pumpAndSettle();
    final toggle = find.widgetWithText(SwitchListTile, s.haptics);
    expect(tester.widget<SwitchListTile>(toggle).value, !enabled);
    impacts.clear();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    expect(impacts, [if (ios) enabled ? 'heavy' : 'medium']);
    expect(tester.widget<SwitchListTile>(toggle).value, enabled);
    await tester.tap(find.byTooltip(s.close));
    await tester.pumpAndSettle();
    final deal = ElementDeal(catalog.puzzles.firstWhere((p) => p.id == '001'));
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    Offset center(int cell) =>
        board.topLeft +
        Offset(
          (deal.size.columnOf(cell) + .5) * pitch,
          (deal.size.rowOf(cell) + .5) * pitch,
        );
    impacts.clear();
    final path = deal.lesson!;
    final drag = await tester.startGesture(
      center(path.first) - Offset(0, .55 * pitch),
    );
    await drag.moveTo(center(path.first) - Offset(0, .4 * pitch));
    await drag.moveTo(center(path.last));
    await tester.pump();
    final ticks = enabled && ios ? ['soft', 'soft'] : <String>[];
    expect(impacts, ticks);
    await drag.moveTo(center(path.last) + Offset(.61 * pitch, 0));
    await drag.up();
    await tester.pumpAndSettle();
    expect(impacts, [
      ...ticks,
      if (enabled) ios ? 'move' : 'HapticFeedbackType.lightImpact',
    ]);
  }
  expect(saves, [false, true]);
}

Future<void> checkShapeHaptics(
  WidgetTester tester, {
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
}) async {
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final artwork = loadedArt ?? await Artwork.load();
  final s = lookupAppLocalizations(const Locale('en'));
  final shapePulse = defaultTargetPlatform == TargetPlatform.iOS
      ? 'shape'
      : 'HapticFeedbackType.mediumImpact';
  const closedAt = Duration(milliseconds: 100);
  const backedOutAt = Duration(milliseconds: 450);
  const reclosedAt = Duration(milliseconds: 500);
  final impacts = <Object?>[];
  recordIPhoneImpacts(tester, impacts);
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') {
      impacts.add(call.arguments ?? 'system');
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  for (final (id, holdMilliseconds) in [
    ('001', 0),
    ('001', 150),
    ('016', 0),
    ('016', 150),
  ]) {
    final deal = ElementDeal(catalog.puzzles.firstWhere((p) => p.id == id));
    await tester.pumpWidget(
      TarotSquaredApp(
        key: ValueKey((id, holdMilliseconds)),
        catalog: catalog,
        artwork: artwork,
        initialCardEdition: CardEdition.engraved,
        initialLanguage: 'en',
        unlockedPuzzle: id,
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, id);
    final rect = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = rect.width / deal.size.columns;
    Offset center(int cell) =>
        rect.topLeft +
        Offset(
          (deal.size.columnOf(cell) + .5) * pitch,
          (deal.size.rowOf(cell) + .5) * pitch,
        );
    if (id == '001') {
      final setup = deal.lesson!;
      final drag = await tester.startGesture(center(setup.first));
      await drag.moveTo(center(setup.last));
      await drag.up();
      await tester.pumpAndSettle();
      expect(deal.play(setup), isTrue);
    }
    const count = 1;
    for (var lesson = 0; lesson < count; lesson++) {
      final path = deal.lesson!;
      final targets = deal.inspect(path)!.firstImpact;
      if (holdMilliseconds == 0) {
        final drag = await tester.startGesture(center(path.first));
        for (final cell in path.skip(1)) {
          await drag.moveTo(center(cell));
        }
        await tester.pump();
        expect(impacts.last, shapePulse);
        impacts.clear();
        final end = center(path.last);
        await drag.moveTo(end + (end - center(path[path.length - 2])));
        await tester.pump();
        expect(find.byKey(const Key('trace-cancel')), findsOneWidget);
        await drag.up();
        await tester.pumpAndSettle();
        expect(impacts, isEmpty);
        expect(
          find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
          findsOneWidget,
        );
      }
      for (final cancel in [true, false]) {
        impacts.clear();
        final offset = id == '016' ? Offset(.46 * pitch, 0) : Offset.zero;
        Offset point(int cell) => center(cell) + offset;
        final drag = await tester.startGesture(point(path.first));
        if (id == '016') {
          await drag.moveTo(point(path.first) + Offset(0, pitch));
          await drag.moveTo(point(path.first));
        }
        for (var i = 1; i < path.length - 1; i++) {
          final from = point(path[i - 1]), to = point(path[i]);
          if (cancel) {
            for (var sample = 1; sample < 12; sample++) {
              await drag.moveTo(Offset.lerp(from, to, sample / 12)!);
            }
          }
          await drag.moveTo(to);
        }
        await tester.pump();
        final ios = defaultTargetPlatform == TargetPlatform.iOS;
        final ticks = id == '001' ? 7 : 5;
        expect(impacts, List.filled(ios ? ticks : 0, 'soft'));
        impacts.clear();
        await drag.moveTo(point(path.last), timeStamp: closedAt);
        await tester.pump();
        expect(impacts, [if (ios && id == '001') 'soft', shapePulse]);
        if (ios && id == '001') impacts.removeAt(0);
        final lit = find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              w.properties.selected == true &&
              w.properties.value?.contains(s.previewFirstHit) == true,
        );
        expect(
          lit.evaluate().map((e) {
            final box = e.renderObject! as RenderBox;
            final pos =
                box.localToGlobal(box.size.center(Offset.zero)) - rect.topLeft;
            return deal.size.cellAt(
              (pos.dx / pitch).floor(),
              (pos.dy / pitch).floor(),
            )!;
          }).toSet(),
          targets,
        );
        await tester.pump(backedOutAt - closedAt);
        expect(impacts, [shapePulse]);
        if (cancel) {
          await drag.cancel(timeStamp: backedOutAt);
        } else {
          final previous = path[path.length - 2];
          final last = path.last;
          final dx =
              (deal.size.columnOf(previous) - deal.size.columnOf(last)).sign;
          final dy = (deal.size.rowOf(previous) - deal.size.rowOf(last)).sign;
          final behindEnd = point(last) + Offset(dx * pitch, dy * pitch);
          await drag.moveTo(behindEnd, timeStamp: backedOutAt);
          await tester.pump();
          expect(lit, findsNothing);
          expect(impacts, [shapePulse]);
          await drag.moveTo(point(path.last), timeStamp: reclosedAt);
          await tester.pump();
          expect(lit, findsWidgets);
          expect(impacts, [shapePulse, shapePulse]);
          final hold = Duration(milliseconds: holdMilliseconds);
          await tester.pump(hold);
          expect(impacts, [shapePulse, shapePulse]);
          await drag.up(timeStamp: reclosedAt + hold);
          if (holdMilliseconds == 0) {
            expect(impacts, [shapePulse, shapePulse]);
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(impacts, [shapePulse, shapePulse, shapePulse]);
        }
        await tester.pumpAndSettle();
        expect(impacts, [
          shapePulse,
          if (!cancel) shapePulse,
          if (!cancel) shapePulse,
        ]);
      }
      expect(deal.play(path), isTrue);
      expect(
        find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
        findsOneWidget,
      );
    }
  }
}

Future<void> checkFirstCascadeSpeed(
  WidgetTester tester, {
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
  Future<void> Function(String)? captureFrame,
}) async {
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final puzzle = catalog.puzzles.firstWhere((p) => p.id == '005');
  final deal = ElementDeal(puzzle);
  final s = lookupAppLocalizations(const Locale('en'));
  bool? savedFast;
  await tester.pumpWidget(
    TarotSquaredApp(
      catalog: catalog,
      artwork: loadedArt ?? await Artwork.load(),
      initialCardEdition: CardEdition.engraved,
      initialLanguage: 'en',
      unlockedPuzzle: puzzle.id,
      saveFastMode: (value) async => savedFast = value,
    ),
  );
  await tester.pumpAndSettle();
  await openPhase(tester, puzzle.id);
  final board = tester.getRect(find.byKey(const Key('element-board')));
  final pitch = board.width / puzzle.size.columns;
  Offset center(int i) =>
      board.topLeft +
      Offset(
        (puzzle.size.columnOf(i) + .5) * pitch,
        (puzzle.size.rowOf(i) + .5) * pitch,
      );
  final offer = find.text(s.slowModeQuestion);
  while (deal.lesson != null) {
    final path = deal.lesson!;
    final cascade = deal.inspect(path)!.cascades;
    expect(offer, findsNothing);
    if (deal.moves == 1) {
      expect(find.text(s.elementAbsorbHint), findsOneWidget);
      final blank = puzzle.size.parseCell('C4');
      final bubble = tester.getRect(find.byKey(const Key('fool-help-bubble')));
      expect(bubble.contains(center(blank)), isFalse);
      await captureFrame?.call('blank-before-first-blast');
    }
    if (cascade) expect(find.text(s.elementCascadeHint), findsOneWidget);
    final gesture = await tester.startGesture(center(path.first));
    for (final cell in path.skip(1)) {
      await gesture.moveTo(center(cell));
    }
    if (cascade) {
      await tester.pumpAndSettle();
      final wave = deal.inspect(path)!.resolutions[1];
      final origin = center(wave.origin!);
      final marker = find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.value?.contains(s.previewFires('2')) == true,
      );
      expect(marker, findsOneWidget);
      expect((tester.getCenter(marker) - origin).distance, lessThan(.1));
      await captureFrame?.call('first-cascade-held-preview');
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(deal.play(path), isTrue);
    if (deal.moves == 2) {
      expect(
        find.bySemanticsLabel(
          s.labelWithDetail('C4', elementName(s, ElementTile.sword)),
        ),
        findsOneWidget,
      );
      await captureFrame?.call('blank-after-first-blast');
    }
    if (cascade) {
      expect(offer, findsOneWidget);
      expect(board.contains(tester.getCenter(offer)), isTrue);
      expect(find.text(s.elementFillForSquare), findsNothing);
      await captureFrame?.call('first-cascade-speed-question');
      await tester.ensureVisible(find.text(s.slowSpeed));
      await tester.tap(find.text(s.slowSpeed));
      await tester.pumpAndSettle();
      expect(savedFast, isFalse);
      expect(offer, findsNothing);
      expect(find.text(s.elementFillForSquare), findsOneWidget);
      expect(
        find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
        findsOneWidget,
      );
      break;
    }
  }
  expect(savedFast, isFalse);
}

Future<void> _pumpToAnimationFrame(
  WidgetTester tester,
  bool Function() visible,
  String description,
) async {
  for (var frame = 0; frame < 160; frame++) {
    if (visible()) return;
    await tester.pump(const Duration(milliseconds: 12));
  }
  fail('Missing animation frame: $description');
}

Future<void> checkClosingCascade(
  WidgetTester tester, {
  bool win = false,
  bool reducedMotion = false,
  Artwork? loadedArt,
  String? loadedCatalogSource,
  Future<void> Function(String)? captureFrame,
}) async {
  if (reducedMotion) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  final source = jsonDecode(
    loadedCatalogSource ?? await rootBundle.loadString(PuzzleCatalog.assetPath),
  );
  final item = (source['puzzles'] as List).singleWhere(
    (p) => p['id'] == '022',
  ) as Map<String, dynamic>;
  item
    ..remove('companion')
    ..remove('suggestions')
    ..remove('saltStock')
    ..remove('tuning')
    ..remove('scrolls')
    ..addAll({
      'moves': 1,
      'par': 1,
      'board': [
        'WWWSOCW',
        'CWCWOSS',
        'SOWCOOW',
        'CSCWOOW',
        'WOCSCWS',
        'WSWCCOC',
      ],
      'openingValues': {'C2': 3, 'F2': 3, 'C4': 2, 'F4': 2, 'B6': 2, 'G6': 2},
      'goals': {'W': win ? 3 : 50},
      'saltEvery': 0,
      'foolArrival': 0,
    });
  final catalog = PuzzleCatalog.parse(jsonEncode(source));
  final reserve = ArcanaReserve(random: Random(2));
  await tester.pumpWidget(
    TarotSquaredApp(
      catalog: catalog,
      artwork: loadedArt ?? await Artwork.load(),
      initialLanguage: 'en',
      initialCardEdition: CardEdition.engraved,
      unlockedPuzzle: '022',
      reserve: reserve,
    ),
  );
  await tester.pumpAndSettle();
  await openPhase(tester, '022');

  final board = tester.getRect(find.byKey(const Key('element-board')));
  final pitch = board.width / 7;
  final trace = await tester.startGesture(
    board.topLeft + Offset(.5, .5) * pitch,
  );
  await trace.moveTo(board.topLeft + Offset(1.5, .5) * pitch);
  await trace.moveTo(board.topLeft + Offset(2.5, .5) * pitch);
  await trace.up();
  final burst = find.byKey(const Key('numbered-card-burst'));
  if (!win) {
    await _pumpToAnimationFrame(tester, () {
      expect(burst, findsNothing);
      return find.byType(PaperDialog).evaluate().isNotEmpty;
    }, 'the loss dialog without a closing blast');
  } else if (!reducedMotion) {
    await _pumpToAnimationFrame(
      tester,
      () => burst.evaluate().isNotEmpty,
      'the closing blast before the result',
    );
    expect(burst, findsOneWidget);
    final moves = find.byKey(const Key('board-moves'));
    expect(tester.widget<Text>(moves).data, '0');
    expect(find.byType(PaperDialog), findsNothing);
    await captureFrame?.call('closing-cascade-falling');
  } else {
    await _pumpToAnimationFrame(tester, () {
      expect(burst, findsNothing);
      return find
          .byKey(const ValueKey(('still-wave', 0)))
          .evaluate()
          .isNotEmpty;
    }, 'the still closing wave before the result');
    expect(find.byType(PaperDialog), findsNothing);
  }
  await tester.pumpAndSettle();
  final s = lookupAppLocalizations(const Locale('en'));
  expect(find.widgetWithText(DialogAction, s.returnToPath), findsOneWidget);
  expect(
    find.widgetWithText(DialogAction, s.retry),
    win ? findsNothing : findsOneWidget,
  );
  expect(burst, findsNothing);
  expect(reserve.chance, win ? 5.625 : 0);
}

Future<void> checkFourRefill(
  WidgetTester tester, {
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
  Future<void> Function(String)? captureFrame,
}) async {
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final puzzle = catalog.puzzles.firstWhere((p) => p.id == '045');
  final deal = ElementDeal(puzzle);
  await tester.pumpWidget(
    TarotSquaredApp(
      catalog: catalog,
      artwork: loadedArt ?? await Artwork.load(),
      initialLanguage: 'en',
      initialCardEdition: CardEdition.engraved,
      unlockedPuzzle: puzzle.id,
    ),
  );
  await tester.pumpAndSettle();
  await openPhase(tester, puzzle.id);

  final s = lookupAppLocalizations(const Locale('en'));
  final bounds = tester.getRect(find.byKey(const Key('element-board')));
  final size = deal.size;
  final pitch = bounds.width / size.columns;
  Offset center(int cell) =>
      bounds.topLeft +
      Offset(
        (size.columnOf(cell) + .5) * pitch,
        (size.rowOf(cell) + .5) * pitch,
      );
  List<int> cells(String route) =>
      route.split(' ').map(size.parseCell).toList();
  Future<TestGesture> trace(List<int> path) async {
    final drag = await tester.startGesture(center(path.first));
    for (final cell in path.skip(1)) {
      await drag.moveTo(center(cell));
    }
    return drag;
  }

  final tap = deal.lesson!;
  await (await trace(tap)).up();
  expect(deal.play(tap), isTrue);
  await tester.pumpAndSettle();
  final live = tester
      .widget<ElementPage>(find.byType(ElementPage))
      .active!
      .elements;
  for (final board in [deal, live]) {
    for (final i in cells('D1 D2 D3 E3')) {
      board.board[i] = ElementTile.cup;
    }
    board.board[size.parseCell('E2')] = ElementTile.blank;
    board.board[size.parseCell('B4')] = ElementTile.burning;
  }
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );

  final path = cells('D1 D2 D3 E3 E2');
  final stroke = deal.inspect(path)!;
  expect(stroke.kind, ElementMove.make);
  expect(stroke.burnouts, {size.parseCell('B4')});
  final drag = await trace(path);
  await tester.pump();
  final arrow = find.byKey(const Key('card-arrow-E2'));
  expect(arrow, findsOneWidget);

  await drag.up();
  await tester.pump();
  final flame = find.byKey(const Key('sulfur-flame-B4'));
  final burst = find.byKey(const Key('numbered-card-burst'));
  for (final elapsed in [0, 120, 120]) {
    if (tester.binding is LiveTestWidgetsFlutterBinding && elapsed > 0) break;
    await tester.pump(
      GameMotion.durationOf(
        tester.element(find.byType(ElementPage)),
        Duration(milliseconds: elapsed),
      ),
    );
    expect(flame, findsOneWidget);
    expect(burst, findsNothing, reason: 'A card fill has no closed outline');
    expect(arrow, findsNothing);
    for (final cell in path) {
      expect(
        find.byKey(ValueKey('evaporate-${size.cellLabel(cell)}')),
        findsNothing,
        reason: 'Only the Sulfur burns before refill',
      );
    }
  }
  await captureFrame?.call('045-four-burnout');

  expect(deal.play(path), isTrue);
  final landing = size.parseCell('E3');
  expect(deal.formedAt, landing);
  expect(deal.fallRows[landing], 1);
  final tile = deal.board[landing];
  expect(tile.rank, 4);
  final destination = find.byWidgetPredicate(
    (w) =>
        w is Semantics &&
        w.properties.label ==
            s.labelWithDetail(
              'E3',
              deal.gilded.contains(landing)
                  ? s.labelWithDetail(elementName(s, tile), s.gildedCell)
                  : elementName(s, tile),
            ),
  );
  final card = find.descendant(
    of: destination,
    matching: find.byType(ElementGlyph),
  );
  final start = center(path.last), end = center(landing);
  await _pumpToAnimationFrame(tester, () {
    if (card.evaluate().length != 1) return false;
    final y = tester.getCenter(card).dy;
    return y > start.dy + .1 && y < end.dy - .1;
  }, 'formed Four falling from E2 to E3');
  expect(tester.getCenter(card).dx, closeTo(end.dx, .1));
  expect(flame, findsNothing);
  expect(burst, findsNothing);
  await captureFrame?.call('045-four-falling');

  await tester.pumpAndSettle();
  expect(tester.getCenter(card).dy, closeTo(end.dy, .1));
  expect(tester.widget<ElementGlyph>(card).tile, tile);
  expect(burst, findsNothing);
  expect(
    find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
    findsOneWidget,
  );
  BoardUiHarness.verifyCountdown(tester, deal, find.byType(ElementGoals));
  await captureFrame?.call('045-four-settled');
}

Future<void> continueFromFool(WidgetTester tester) async {
  final award = find.byKey(const Key('fool-power-acquisition'));
  expect(award, findsOneWidget);
  final s = AppLocalizations.of(tester.element(award))!;
  expect(find.byKey(const Key('acquired-fool-card')), findsOneWidget);
  expect(find.text(s.elementRenew), findsOneWidget);
  expect(find.byType(ElementPage, skipOffstage: false), findsNothing);
  await tester.tap(find.widgetWithText(DialogAction, s.continueFromTheme));
  await tester.pumpAndSettle();
  expect(award, findsNothing);
  expect(find.byKey(const Key('element-board')), findsOneWidget);
}

Future<void> replayElementChapter(
  WidgetTester tester, {
  required String opening,
  String? startAt,
  bool directionalOnly = false,
  bool bellsOnly = false,
  bool vinesOnly = false,
  Map<String, String> referenceRoutes = const {},
  bool fastMode = GameMotion.defaultFast,
  bool inspectCascadeFrames = true,
  String? endAt,
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
  Future<void> Function(String)? captureOpening,
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final artwork = loadedArt ?? await Artwork.load();
  final s = lookupAppLocalizations(const Locale('en'));
  Future<void> launch(String? id) async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('campaign-replay-surface'),
        child: TarotSquaredApp(
          key: ValueKey(id),
          catalog: catalog,
          artwork: artwork,
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: id,
          initialFastMode: fastMode,
          reserve: ArcanaReserve(random: Random(93)),
          initialLanguage: 'en',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.play));
    await tester.pumpAndSettle();
  }

  final focused = captureOpening == null;
  if (focused) {
    await launch(opening);
  } else if (!directionalOnly && !bellsOnly && !vinesOnly) {
    await launch(startAt);
  }
  final freePlayShapeCascades = <ElementMove>{};
  final firstLevel = focused ? opening : startAt;
  var sawCascade = firstLevel != null && int.parse(firstLevel) > 5;
  var playedWideSwords = false;
  var checkedStraightStroke = false;
  for (final (index, puzzle) in catalog.puzzles.indexed) {
    if (focused) {
      if (puzzle.id != opening) continue;
      if (vinesOnly) expect(puzzle.elements.vines, isNotEmpty);
      if (bellsOnly) expect(puzzle.elements.bellCells, isNotEmpty);
      if (directionalOnly) expect(puzzle.elements.facing, isNotEmpty);
    } else {
      if (startAt != null && puzzle.id.compareTo(startAt) < 0) continue;
      if (endAt != null && puzzle.id.compareTo(endAt) > 0) break;
      if (directionalOnly &&
          puzzle.elements.facing.isEmpty &&
          !const {'178', '182', '183', '201', '234'}.contains(puzzle.id)) {
        continue;
      }
      if (bellsOnly && puzzle.elements.bellCells.isEmpty) continue;
      if (vinesOnly && puzzle.elements.vines.isEmpty) continue;
      if (directionalOnly || bellsOnly || vinesOnly) await launch(puzzle.id);
    }
    final stop = find.byKey(Key('phase-${puzzle.id}'));
    if (puzzle.id == '121' || puzzle.id == '241') {
      await captureOpening?.call('scenic-${puzzle.id}-path');
    }
    await tester.ensureVisible(stop);
    await tester.tap(stop);
    await tester.pumpAndSettle();
    BoardUiHarness.verifyLaunch(
      tester,
      puzzle,
      index + 1,
      label: 'scenic ${puzzle.id}',
    );
    if (puzzle.scene.hasLandscapePainting && captureOpening != null) {
      await captureOpening('scenic-${puzzle.id}-preview');
    }
    final play = find.widgetWithText(DialogAction, s.play);
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    if (puzzle.awardsFool) await continueFromFool(tester);
    if (puzzle.id == '016') {
      await tester.tap(find.byTooltip(s.howToPlay));
      await tester.pumpAndSettle();
      await selectHelpLesson(tester, s, s.elementBlank);
      await selectHelpLesson(tester, s, s.helpDiamondsTitle);
      await tester.tap(find.byTooltip(s.close));
      await tester.pumpAndSettle();
    }
    if (puzzle.id == '017') {
      await tester.tap(find.byTooltip(s.howToPlay));
      await tester.pumpAndSettle();
      await selectHelpLesson(tester, s, s.boardScroll);
      expect(find.text(s.scrollRule), findsOneWidget);
      await selectHelpLesson(tester, s, s.elementSalt);
      expect(find.text(s.elementSaltRule), findsOneWidget);
      expect(find.byType(SaltStages), findsOneWidget);
      await tester.tap(find.byTooltip(s.close));
      await tester.pumpAndSettle();
    }
    BoardUiHarness.verifyElements(
      tester,
      ElementDeal(puzzle),
      label: 'scenic ${puzzle.id}',
    );
    if (puzzle.id == '001') {
      expect(find.text(s.elementTraceIntoSquare), findsOneWidget);
    }
    if (puzzle.id == '006' || puzzle.id == '094') {
      expect(find.byKey(const Key('fool-help-bubble')), findsNothing);
    }
    final grid = find.byKey(const Key('element-board'));
    var gridSize = puzzle.size;
    late Rect rect;
    late double pitch;
    void measureGrid() {
      rect = tester.getRect(grid);
      pitch = rect.width / gridSize.columns;
    }

    if (captureOpening != null) {
      await captureOpening('scenic-${puzzle.id}');
    }

    Offset center(int i) =>
        rect.topLeft +
        Offset(
          (gridSize.columnOf(i) + .5) * pitch,
          (gridSize.rowOf(i) + .5) * pitch,
        );
    Set<int> highlightedCells() {
      final highlights = find.descendant(
        of: grid,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color ==
                  const Color(0x70F6CC61),
        ),
      );
      return highlights.evaluate().map((element) {
        final box = element.renderObject! as RenderBox;
        final offset =
            box.localToGlobal(box.size.center(Offset.zero)) - rect.topLeft;
        return gridSize.cellAt(
          (offset.dx / pitch).floor(),
          (offset.dy / pitch).floor(),
        )!;
      }).toSet();
    }

    Set<int> paintedBlastCells(ElementResolution wave, Set<int> reflectedHits) {
      final reflected = {for (final ray in wave.reflectedPaths) ...ray.skip(1)};
      final burst = find.byKey(const Key('numbered-card-burst'));
      final canvas = TestRecordingCanvas();
      tester
          .widget<CustomPaint>(burst)
          .painter!
          .paint(canvas, tester.getSize(burst));
      final cells = <int>{};
      for (final call in canvas.invocations.map(
        (record) => record.invocation,
      )) {
        if (call.memberName == #drawPath && reflected.isNotEmpty) {
          final path = call.positionalArguments.first as Path;
          for (final contour in path.computeMetrics()) {
            for (var d = 0.0; d <= contour.length; d += pitch / 8) {
              final point = contour.getTangentForOffset(d)!.position;
              final cell = gridSize.cellAt(
                (point.dx / pitch).floor(),
                (point.dy / pitch).floor(),
              );
              if (cell != null &&
                  reflected.contains(cell) &&
                  (point + rect.topLeft - center(cell)).distance < pitch / 6) {
                reflectedHits.add(cell);
              }
            }
          }
        }
        if (call.memberName != #drawLine) continue;
        final tip = call.positionalArguments[1] as Offset;
        cells.add(
          gridSize.cellAt((tip.dx / pitch).floor(), (tip.dy / pitch).floor())!,
        );
      }
      return cells.union(reflectedHits);
    }

    Future<ElementDeal> replay(String route) async {
      final deal = ElementDeal(puzzle);
      final steps =
          referenceRoutes[puzzle.id] ??
          companionReplays[puzzle.id]?.first ??
          routesFor(puzzle)[route]!;
      final routeSteps = steps.split(';');
      for (final move in focused ? routeSteps.take(1) : routeSteps) {
        gridSize = deal.size;
        measureGrid();
        final cells = move.split(' ').map(deal.size.parseCell).toList();
        final stroke = deal.inspect(cells);
        if (stroke == null) {
          fail(
            'Invalid replay at ${puzzle.id}, move ${deal.moves + 1} ($move)',
          );
        }
        final corners = deal.size.rectangleCorners(cells);
        final wideSwords =
            !playedWideSwords &&
            corners != null &&
            deal.board[corners.first] == ElementTile.sword &&
            (deal.size.columnOf(corners.first) - deal.size.columnOf(corners[2]))
                    .abs() >=
                3 &&
            (deal.size.columnOf(corners.first) - deal.size.columnOf(corners[2]))
                    .abs() >
                (deal.size.rowOf(corners.first) - deal.size.rowOf(corners[2]))
                    .abs();
        final tutorialFill =
            puzzle.id == '005' &&
            deal.lesson != null &&
            stroke.kind == ElementMove.make;
        final tutorialTap =
            puzzle.id == '005' &&
            deal.lesson != null &&
            stroke.kind == ElementMove.tap;
        final shapeCascade =
            stroke.cascades && stroke.kind == ElementMove.rectangle;
        if (shapeCascade && deal.lesson == null) {
          freePlayShapeCascades.add(stroke.kind);
        }
        final animateTap =
            stroke.kind == ElementMove.tap && (tutorialTap || stroke.cascades);
        if (puzzle.id == '016' && deal.lesson != null) {
          expect(stroke.kind, ElementMove.diamond);
          expect(stroke.resolutions.single.origin, isNull);
          expect(find.text(s.elementSmallDiamondHint), findsOneWidget);
          expect(stroke.resolutions.single.absorbed, isEmpty);
          if (captureOpening != null) {
            await captureOpening('scenic-016-move-${deal.moves}-diamond-guide');
          }
        }
        if (deal.lesson != null && shapeCascade && puzzle.id == '005') {
          expect(find.text(s.elementFireYourTwo), findsOneWidget);
          final bubble = tester.getRect(
            find.byKey(const Key('fool-help-bubble')),
          );
          for (final card in stroke.cells.where(
            (i) => deal.board[i].numbered,
          )) {
            expect(
              bubble.contains(center(card)),
              isFalse,
              reason: 'Guide covers the formed card',
            );
          }
          if (captureOpening != null) {
            await captureOpening(
              'scenic-${puzzle.id}-move-${deal.moves}-shape-card',
            );
          }
        }
        if (tutorialTap) {
          if (stroke.cascades) {
            expect(find.text(s.elementCascadeHint), findsOneWidget);
          }
          final bubble = tester.getRect(
            find.byKey(const Key('fool-help-bubble')),
          );
          for (final i in {...stroke.cells, cells.first}) {
            expect(
              bubble.contains(center(i)),
              isFalse,
              reason: 'Card footprint behind the hint',
            );
          }
          if (animateTap) {
            if (captureOpening != null) {
              await captureOpening(
                'scenic-rank-${deal.board[cells.first].rank}-card',
              );
            }
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures();
            await tester.pump();
          }
        }
        final arrow = find.byKey(
          Key('card-arrow-${deal.size.cellLabel(cells.last)}'),
        );
        if (tutorialFill) expect(arrow, findsOneWidget);
        if (puzzle.id == '011' && deal.lesson != null) {
          final hints = [
            s.elementSaltHint,
            s.elementSaltAgeHint,
            s.elementSaltHalfHint,
          ];
          expect(find.text(hints[deal.moves]), findsOneWidget);
        }
        final sulfurGuide = puzzle.id == '026' && deal.lesson != null;
        if (sulfurGuide) BoardUiHarness.verifySulfurGuide(tester, deal);
        if (puzzle.awardsFool) {
          expect(
            find.text(s.practiceFoolHint),
            deal.practiceFoolArrived ? findsOneWidget : findsNothing,
          );
        }
        final drag = await tester.startGesture(center(cells.first));
        if (deal.practiceFoolArrived) {
          await tester.pump();
          expect(find.text(s.practiceFoolHint), findsNothing);
        }
        if (puzzle.id == '182' && deal.moves == 0) {
          await tester.pump();
          for (final cell in ['E2', 'E4', 'F4']) {
            expect(find.byKey(Key('nugget-preview-$cell')), findsOneWidget);
          }
        }
        if (sulfurGuide) {
          await tester.pump();
          expect(find.byKey(const Key('fool-help-bubble')), findsNothing);
        }
        for (final i in cells.skip(1)) {
          if (puzzle.id == '016' && deal.moves == 0 && i == cells[2]) {
            final dx =
                (deal.size.columnOf(i) - deal.size.columnOf(cells[1])).sign;
            await drag.moveTo(center(cells[1]) + Offset(dx * pitch, 0));
            final dy = (deal.size.rowOf(i) - deal.size.rowOf(cells[1])).sign;
            await drag.moveTo(
              center(cells[1]) + Offset(dx * pitch, dy * pitch),
            );
          }
          await drag.moveTo(center(i));
          if (tutorialFill && i == cells[cells.length - 2]) {
            await tester.pump();
            expect(arrow, findsOneWidget);
          }
        }
        if (deal.followsLesson(stroke)) {
          await tester.pump();
          final expected = {
            ...stroke.firstImpact,
            for (final (index, wave) in stroke.resolutions.indexed.skip(1)) ...{
              ...stroke.waveImpact(index),
              ?wave.origin,
              ?wave.echoOrigin,
            },
            if (stroke.kind == ElementMove.order)
              for (final (i, tile) in deal.board.indexed)
                if (tile.numbered) i,
          };
          if (stroke.kind == ElementMove.renew) {
            expected.removeWhere((i) => deal.board[i] == ElementTile.burning);
          }
          final selected = find.descendant(
            of: grid,
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.selected == true,
            ),
          );
          expect(
            selected.evaluate().map((e) {
              final box = e.renderObject! as RenderBox;
              final at =
                  box.localToGlobal(box.size.center(Offset.zero)) -
                  rect.topLeft;
              return deal.size.cellAt(
                (at.dx / pitch).floor(),
                (at.dy / pitch).floor(),
              )!;
            }).toSet(),
            expected,
            reason: 'scenic ${puzzle.id} ${stroke.kind} held preview',
          );
        }
        if (tutorialFill) {
          await tester.pump();
          expect(arrow, findsOneWidget);
          if (captureOpening != null && deal.moves == 0) {
            await captureOpening('scenic-filling-card');
          }
        }
        if (wideSwords) {
          playedWideSwords = true;
          if (captureOpening != null) {
            await captureOpening('scenic-swords-rectangle');
          }
        }
        if (puzzle.id == '001' && deal.moves == 0) {
          await drag.moveTo(center(cells.last) + Offset(pitch, pitch));
        }
        if (!checkedStraightStroke &&
            puzzle.allowsDiamonds &&
            !deal.isAnimal(cells.first) &&
            stroke.lionLanding == null &&
            stroke.kind == ElementMove.trace) {
          final end = cells.last;
          final dx = deal.size.columnOf(end) == 0 ? 1 : -1;
          final dy = deal.size.rowOf(end) == 0 ? 1 : -1;
          await drag.moveTo(center(end) + Offset(dx * pitch, dy * pitch));
          checkedStraightStroke = true;
        }
        final animateDrop = tutorialFill && deal.moves == 0;
        final animateSalt =
            puzzle.id == '011' &&
            deal.lesson != null &&
            stroke.cells.any((cell) => deal.board[cell].grain);
        final renew = stroke.kind == ElementMove.renew;
        final animateCascade =
            inspectCascadeFrames && (animateTap || shapeCascade);
        final animateBell = bellsOnly && puzzle.id == '129' && deal.moves == 0;
        final effect = switch ((puzzle.id, deal.moves)) {
          ('242', 0) => 'zinc-arcs',
          ('249', 0) => 'elastic-route',
          ('255', 0) => 'whirlwind',
          _ => null,
        };
        if (captureOpening != null &&
            puzzle.id == '241' &&
            stroke.lionLanding != null &&
            cells.last == deal.size.parseCell('F4')) {
          await captureOpening('scenic-241-jump');
        }
        if (effect != null ||
            animateBell ||
            animateDrop ||
            animateCascade ||
            animateSalt ||
            renew) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures();
          await tester.pump();
        }
        final motionContext = tester.element(grid);
        await drag.up();
        if (stroke.kind == ElementMove.revolution) {
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(Key(cells.length == 2 ? 'turn-right' : 'turn-left')),
          );
          await tester.pumpAndSettle();
        }
        if (effect != null) {
          final painter = find.byKey(Key(effect));
          await _pumpToAnimationFrame(
            tester,
            () => painter.evaluate().isNotEmpty,
            effect,
          );
          expect(painter, findsOneWidget);
          if (captureOpening != null) {
            await tester.pump(
              GameMotion.durationOf(
                motionContext,
                const Duration(milliseconds: 125),
              ),
            );
            expect(painter, findsOneWidget);
            await captureOpening('scenic-${puzzle.id}-action');
          }
          await tester.pumpAndSettle();
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
        } else if (animateBell) {
          final echo = find.byKey(const Key('bell-echo'));
          await _pumpToAnimationFrame(
            tester,
            () => echo.evaluate().isNotEmpty,
            'Echo at ${puzzle.id}',
          );
          expect(echo, findsOneWidget);
          if (captureOpening != null) {
            await tester.pump(
              GameMotion.durationOf(
                motionContext,
                const Duration(milliseconds: 380),
              ),
            );
            expect(echo, findsOneWidget);
            await captureOpening('scenic-129-echo');
          }
          await tester.pumpAndSettle();
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
        } else if (renew) {
          await tester.pump();
          await tester.pump(
            GameMotion.durationOf(
              motionContext,
              const Duration(milliseconds: 180),
            ),
          );
          expect(find.byKey(const Key('fool-shuffle-burst')), findsOneWidget);
          final source = tester.widget<FadeTransition>(
            find.byKey(Key('evaporate-${deal.size.cellLabel(cells.first)}')),
          );
          expect(source.opacity.value, inExclusiveRange(0, 1));
          await tester.pumpAndSettle();
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
        } else if (animateSalt) {
          await tester.pump();
          final grains = stroke.cells.where((cell) => deal.board[cell].grain);
          await _pumpToAnimationFrame(
            tester,
            () => grains.every((cell) {
              final label = deal.size.cellLabel(cell);
              final layer = find.byKey(Key('evaporate-$label'));
              if (layer.evaluate().length != 1) return false;
              final opacity = tester
                  .widget<FadeTransition>(layer)
                  .opacity
                  .value;
              return opacity > 0 && opacity < 1;
            }),
            'Salt dissolving on ${puzzle.id}, move ${deal.moves + 1}',
          );
          for (final cell in grains) {
            final label = deal.size.cellLabel(cell);
            expect(find.byKey(Key('salt-vapour-$label')), findsOneWidget);
            final fades = find.descendant(
              of: find.byKey(Key('salt-vapour-$label')),
              matching: find.byType(FadeTransition),
            );
            expect(
              fades,
              findsNWidgets(
                stroke.resolutions.first.disappearing.contains(cell) ? 1 : 2,
              ),
            );
            final oldForm = tester.widget<FadeTransition>(
              find.byKey(Key('evaporate-$label')),
            );
            expect(oldForm.opacity.value, inExclusiveRange(0, 1));
          }
          await tester.pumpAndSettle();
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
        } else if (animateCascade) {
          await tester.pump();
          for (final (index, resolution) in stroke.resolutions.indexed) {
            if (resolution.zincArcs.isNotEmpty) {
              expect(resolution.origin, isNull);
              final arcs = find.byKey(const Key('zinc-arcs'));
              await _pumpToAnimationFrame(
                tester,
                () => arcs.evaluate().isNotEmpty,
                'discharge at ${puzzle.id} wave $index',
              );
              expect(arcs, findsOneWidget);
              await _pumpToAnimationFrame(
                tester,
                () => arcs.evaluate().isEmpty,
                'fall after discharge at ${puzzle.id} wave $index',
              );
              continue;
            }
            if (resolution.echoOrigin case final cell?) {
              expect(resolution.origin, isNull);
              expect(stroke.resolutions[index - 1].origin, cell);
              expect(resolution.refillBefore, isNotNull);
              await _pumpToAnimationFrame(
                tester,
                () => find
                    .byKey(const Key('numbered-card-burst'))
                    .evaluate()
                    .isEmpty,
                'fall before the repeat at ${puzzle.id} wave $index',
              );
              expect(highlightedCells(), isEmpty);
            } else if (index > 0) {
              final refill = resolution.refillBefore!;
              final landed = refill.armed.first;
              final falling = find.byKey(
                Key('armed-fall-${deal.size.cellLabel(landed)}'),
              );
              final distance = refill.falls[landed]!;
              final endY = center(landed).dy;
              final startY = endY - distance * pitch;
              final lowerY = distance < 0 ? endY : startY;
              final upperY = distance < 0 ? startY : endY;
              final glyph = find.descendant(
                of: falling,
                matching: find.byType(ElementGlyph),
              );
              await _pumpToAnimationFrame(tester, () {
                if (glyph.evaluate().length != 1) return false;
                if (distance == 0) return true;
                final dy = tester.getCenter(glyph).dy;
                return dy > lowerY && dy < upperY;
              }, 'falling card at ${puzzle.id} wave $index');
              expect(
                find.byKey(const Key('numbered-card-burst')),
                findsNothing,
              );
              expect(falling, findsOneWidget);
              for (final cell in refill.armed) {
                final label = deal.size.cellLabel(cell);
                expect(
                  find.descendant(
                    of: find.byKey(Key('armed-fall-$label')),
                    matching: find.byKey(Key('charged-card-$label')),
                  ),
                  findsOneWidget,
                );
              }
              expect(highlightedCells(), isEmpty);
              final dy = tester.getCenter(glyph).dy;
              expect(landed, resolution.origin);
              if (distance == 0) {
                expect(dy, closeTo(center(landed).dy, .1));
              } else {
                expect(dy, inExclusiveRange(lowerY, upperY));
              }
              await tester.tapAt(center(landed));
              if (captureOpening != null) {
                await captureOpening(
                  'scenic-${puzzle.id}-move-${deal.moves}-${stroke.kind.name}-before-$index-falling',
                );
              }
            }
            final burnouts = index == stroke.resolutions.length - 1
                ? stroke.burnouts
                : const <int>{};
            final board = resolution.refillBefore?.board ?? deal.board;
            final crumbling = resolution.disappearing
                .where((cell) => board[cell] == ElementTile.stone)
                .toSet();
            final fading = resolution.disappearing
                .difference(burnouts)
                .difference(crumbling);
            final reflectedHits = <int>{};
            final fadeKeys = {
              for (final cell in fading)
                Key('evaporate-${deal.size.cellLabel(cell)}'),
            };
            await _pumpToAnimationFrame(tester, () {
              if (find
                  .byKey(const Key('numbered-card-burst'))
                  .evaluate()
                  .isEmpty) {
                return false;
              }
              final visible = tester
                  .widgetList<FadeTransition>(find.byType(FadeTransition))
                  .where(
                    (fade) =>
                        fadeKeys.contains(fade.key) &&
                        fade.opacity.value > 0 &&
                        fade.opacity.value < 1,
                  );
              if (resolution.origin == null && resolution.echoOrigin == null) {
                return visible.length == fadeKeys.length;
              }
              final painted = paintedBlastCells(resolution, reflectedHits);
              return visible.length == fadeKeys.length &&
                  painted.length == resolution.footprint.length &&
                  painted.containsAll(resolution.footprint);
            }, 'evaporation and blast footprint at ${puzzle.id} wave $index');
            expect(
              find.byKey(const Key('numbered-card-burst')),
              findsOneWidget,
            );
            if (index + 1 < stroke.resolutions.length) {
              final refill = stroke.resolutions[index + 1].refillBefore!;
              for (final cell in refill.armed) {
                final before = deal.level.fallSource(
                  cell,
                  refill.falls[cell] ?? 0,
                );
                expect(
                  find.byKey(
                    Key('charged-card-${deal.size.cellLabel(before)}'),
                  ),
                  findsOneWidget,
                );
              }
            }
            if (resolution.origin != null || resolution.echoOrigin != null) {
              expect(highlightedCells(), resolution.footprint);
              expect(
                paintedBlastCells(resolution, reflectedHits),
                resolution.footprint,
              );
              if (shapeCascade &&
                  puzzle.id == '005' &&
                  deal.moves == 6 &&
                  index == 2) {
                expect(resolution.origin, deal.size.parseCell('E6'));
                expect(
                  highlightedCells(),
                  {'E5', 'D6', 'F6', 'E7'}.map(deal.size.parseCell).toSet(),
                );
              }
              if (tutorialTap && stroke.cascades && index == 1) {
                expect(resolution.origin, deal.size.parseCell('E4'));
                expect(
                  highlightedCells(),
                  {'D4', 'E3', 'E5', 'F4'}.map(deal.size.parseCell).toSet(),
                );
              }
            }
            for (final i in burnouts) {
              expect(
                find.byKey(Key('sulfur-flame-${deal.size.cellLabel(i)}')),
                findsOneWidget,
              );
            }
            for (final i in crumbling) {
              expect(
                find.byKey(Key('stone-wall-${deal.size.cellLabel(i)}')),
                findsOneWidget,
              );
            }
            for (final i in fading) {
              final fade = tester.widget<FadeTransition>(
                find.byKey(Key('evaporate-${deal.size.cellLabel(i)}')),
              );
              expect(fade.opacity.value, inExclusiveRange(0, 1));
            }
            if (captureOpening != null) {
              await captureOpening(
                shapeCascade
                    ? 'scenic-${puzzle.id}-move-${deal.moves}-${stroke.kind.name}-wave-$index-evaporating'
                    : index == 0
                    ? 'scenic-rank-${deal.board[cells.first].rank}-evaporating'
                    : 'scenic-cascade-evaporating',
              );
            }
          }
          await tester.pumpAndSettle();
          expect(
            find.byKey(Key('evaporate-${deal.size.cellLabel(cells.first)}')),
            findsNothing,
          );
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
        }
        expect(deal.play(cells), isTrue, reason: '${puzzle.id} $move');
        await tester.pump();
        if (stroke.cascades ||
            tester.platformDispatcher.accessibilityFeatures.disableAnimations) {
          await tester.pumpAndSettle();
        }
        if (stroke.cascades) {
          expect(
            find.text(s.slowModeQuestion),
            sawCascade ? findsNothing : findsOneWidget,
          );
          if (!sawCascade) {
            await tester.tap(find.text(s.fastSpeed));
            await tester.pumpAndSettle();
            expect(GameMotion.isFast(tester.element(grid)), isTrue);
            sawCascade = true;
          }
        }
        if (tutorialFill) {
          expect(arrow, findsNothing);
          if (animateDrop) {
            await tester.pump(
              GameMotion.durationOf(
                motionContext,
                const Duration(milliseconds: 240),
              ),
            );
            final card = find.byWidgetPredicate(
              (w) => w is ElementGlyph && w.tile == ElementTile.sword2,
            );
            expect(
              tester.getCenter(card).dy,
              inExclusiveRange(
                center(cells.last).dy,
                center(deal.formedAt!).dy,
              ),
            );
            if (captureOpening != null) {
              await captureOpening('scenic-005-falling');
            }
            await tester.pumpAndSettle();
            expect(
              tester.getCenter(card).dy,
              closeTo(center(deal.formedAt!).dy, .1),
            );
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(disableAnimations: true);
          }
          expect(
            find.byWidgetPredicate(
              (w) => w is ElementGlyph && w.tile == deal.board[deal.formedAt!],
            ),
            findsWidgets,
          );
          if (captureOpening != null && deal.moves == 1) {
            await captureOpening('scenic-filled-card');
          }
        }
        if (puzzle.id == '005' && deal.moves == 7) {
          expect(find.byKey(const Key('fool-help-bubble')), findsNothing);
          await captureOpening?.call('scenic-005-free-play');
        }
        if (puzzle.id == '001' && deal.moves == 1) {
          expect(find.text(s.elementSquare), findsOneWidget);
          if (captureOpening != null) {
            await captureOpening('scenic-001-after-trace');
          }
        }
        if (puzzle.id == '001' && deal.moves == 2) {
          expect(find.text(s.elementLargeRectangle), findsOneWidget);
          if (captureOpening != null) {
            await captureOpening('scenic-001-guided-rectangle');
          }
        }
        if (!deal.finished) {
          if (deal.level.gilding) {
            final painted = find
                .descendant(
                  of: find.byKey(const ValueKey('board-gold')),
                  matching: find.byWidgetPredicate(
                    (widget) => widget is Positioned && widget.key != null,
                  ),
                )
                .evaluate()
                .map((element) => element.widget.key)
                .toSet();
            expect(painted, {
              for (final i in deal.gilded)
                ValueKey('gilded-${deal.size.cellLabel(i)}'),
            }, reason: 'Gilding after ${puzzle.id} $move');
          }
          if (deal.level.hasObstacleCounter && deal.moves == 1) {
            await captureOpening?.call('scenic-${puzzle.id}-first-move');
          }
          BoardUiHarness.verifyCountdown(
            tester,
            deal,
            find.byType(ElementGoals),
          );
          expect(
            find.bySemanticsLabel(s.movesRemaining(deal.remaining)),
            findsOneWidget,
            reason: 'scenic ${puzzle.id} $move',
          );
        }
      }
      return deal;
    }

    if (!focused && puzzle.id == '002') {
      final loss = await replay('loss');
      expect(loss.won, isFalse);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(PaperDialog),
          matching: find.byType(ElementGoals),
        ),
        findsNothing,
      );
      expect(
        tester.widget<DialogDeck>(find.byType(DialogDeck)).sideways,
        isTrue,
      );
      final retry = find.widgetWithText(DialogAction, s.retry);
      expect(
        tester.getSize(retry),
        tester.getSize(find.widgetWithText(DialogAction, s.returnToPath)),
      );
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(s.movesRemaining(puzzle.limit)),
        findsOneWidget,
      );
    }
    final deal = await replay(switch (puzzle.id) {
      _
          when directionalOnly &&
              routesFor(puzzle).containsKey('directional') =>
        'directional',
      '012' || '018' || '024' || '143' => 'alternate',
      '249' => 'guidedA',
      '109' => 'goalOrder',
      '044' => 'lastMove',
      '079' => 'recovery',
      _ => 'clear',
    });
    if (focused) {
      expect(deal.moves, 1, reason: puzzle.id);
      return;
    }
    expect(deal.won, isTrue);
    if (directionalOnly) expect(deal.facing, isEmpty, reason: puzzle.id);
    await tester.pumpAndSettle();
    final series = FragmentSeries.byReveal[int.parse(puzzle.id)];
    if (series != null && series != FragmentSeries.fool) {
      final award = cardAwardDialog(series);
      expect(award, findsOneWidget);
      if (series == FragmentSeries.strength) {
        await captureOpening('scenic-255-award');
      }
      if (series == FragmentSeries.magician) {
        expect(find.text(s.elementTransmute), findsOneWidget);
        expect(find.text(s.reserveMagicianAward), findsOneWidget);
      }
      await tester.tap(
        find.descendant(of: award, matching: find.byTooltip(s.close)),
      );
      await tester.pumpAndSettle();
    }
    expect(cardAwardDialog(FragmentSeries.fool), findsNothing);
    expectNoReserveNotice(s);
    expect(
      find.descendant(
        of: find.byType(PaperDialog),
        matching: find.byType(ElementGoals),
      ),
      findsNothing,
    );
    if (puzzle.id == '010' || puzzle.id == '140') {
      await captureOpening('scenic-${puzzle.id}-complete');
    }
    expect(
      tester.widget<DialogDeck>(find.byType(DialogDeck)).sideways,
      isFalse,
    );
    expect(find.text(s.resultScore), findsNothing);
    expect(find.bySemanticsLabel(s.resultScore), findsOneWidget);
    final expectedStars = deal.stars;
    expect(
      find.bySemanticsLabel(s.starRating(expectedStars)),
      findsOneWidget,
      reason: puzzle.id,
    );
    expect(find.byType(DialogCloseButton), findsNothing);
    final back = find.widgetWithText(DialogAction, s.returnToPath);
    await tester.ensureVisible(back);
    await tester.tap(back);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('campaign-path')),
      findsOneWidget,
      reason: 'scenic after ${puzzle.id}',
    );
  }
  if (focused) fail('Missing opening $opening');
  if (startAt != null && startAt == endAt) return;
  expect(freePlayShapeCascades, {ElementMove.rectangle});
  if (startAt == null) expect(playedWideSwords, isTrue);
  expect(checkedStraightStroke, isTrue);
}

Future<void> checkArcanaReserve(
  WidgetTester tester, {
  bool reducedMotion = false,
  int priorAwards = 0,
  bool miss = false,
  bool reverseSetup = false,
  bool checkHelp = false,
  bool loseAfterAward = false,
  Future<void> Function(String)? captureState,
  Artwork? loadedArt,
  PuzzleCatalog? loadedCatalog,
}) async {
  if (reducedMotion) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  final catalog =
      loadedCatalog ??
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath));
  final puzzle = catalog.puzzles.firstWhere((p) => p.id == ArcanaReserve.debut);
  final deal = ElementDeal(puzzle);
  final reserve = ArcanaReserve(
    saved: ['0', '0', '0', '0', '0', 'wheel=$priorAwards'],
    random: Random(miss ? 2 : 15),
  );
  await tester.pumpWidget(
    TarotSquaredApp(
      catalog: catalog,
      artwork: loadedArt ?? await Artwork.load(),
      initialLanguage: 'en',
      initialCardEdition: CardEdition.engraved,
      unlockedPuzzle: puzzle.id,
      reserve: reserve,
    ),
  );
  await tester.pumpAndSettle();
  await openPhase(tester, puzzle.id);
  final s = lookupAppLocalizations(const Locale('en'));
  expect(find.text(s.reserveSetup), findsOneWidget);
  expect(
    find.byTooltip(s.labelWithDetail(s.reserveTitle, s.reserveEmpty)),
    findsOneWidget,
  );
  if (checkHelp || captureState != null) {
    await tester.tap(find.byTooltip(s.howToPlay));
    await tester.pumpAndSettle();
    await selectHelpLesson(tester, s, s.reserveTitle);
    expect(find.text(s.howToPlay), findsOneWidget);
    expect(find.text(s.reserveTitle).hitTestable(), findsOneWidget);
    await captureState?.call('help-earn');
    await tester.ensureVisible(find.text(s.reserveDrawRule));
    expect(find.text(s.reserveDrawRule).hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip(s.close));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(s.howToPlay));
    await tester.pumpAndSettle();
    await selectHelpLesson(tester, s, s.reservePlacementTitle);
    expect(find.text(s.reservePlacementRule), findsOneWidget);
    await captureState?.call('help-place');
    await tester.tap(find.byTooltip(s.close));
    await tester.pumpAndSettle();
  }
  final board = tester.getRect(find.byKey(const Key('element-board')));
  final pitch = board.width / deal.size.columns;
  Offset center(int i) =>
      board.topLeft +
      Offset(
        (deal.size.columnOf(i) + .5) * pitch,
        (deal.size.rowOf(i) + .5) * pitch,
      );
  for (final (i, suggestion) in deal.level.suggestions.indexed) {
    final path = reverseSetup && i == 0
        ? suggestion.reversed.toList()
        : suggestion;
    final stroke = await tester.startGesture(center(path.first));
    for (final cell in path.skip(1)) {
      await stroke.moveTo(center(cell));
    }
    await stroke.up();
    await tester.pumpAndSettle();
    expect(deal.play(path), isTrue);
    if (i == 0) {
      expect(reserve.chance, 0);
      expect(find.text(s.reserveCascade), findsOneWidget);
    }
  }
  final gauge = find.byKey(const Key('reserve-gauge'));
  final hint = find.byKey(const Key('reserve-hint'));
  final pulse = find.byKey(const Key('reserve-flash'));
  if (!deal.finished) {
    final message = miss ? s.reserveMiss : s.reserveEarned(s.foolChapter);
    expect(
      find.descendant(of: hint, matching: find.text(message)),
      findsOneWidget,
    );
    expectSharedHint(tester, message);
    final tip = tester.getRect(hint).bottomCenter;
    final tray = tester.getRect(find.byKey(const Key('puzzle-board-tray')));
    final anchor = Offset(
      tester.getCenter(gauge).dx,
      tray.top - BoardStyle.spacing,
    );
    expect((tip - anchor).distance * tester.view.devicePixelRatio, lessThan(1));
    if (miss) {
      expect(reserve.count(ElementTile.fool), 0);
      expect(pulse, findsNothing);
      await tester.pump(const Duration(seconds: 3));
      expect(hint, findsNothing);
      expect(reserve.chance, 9);
      expect(
        find.byTooltip(s.labelWithDetail(s.reserveTitle, s.reserveLow)),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip(s.returnToPath));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(DialogAction, s.returnToPath));
      await tester.pumpAndSettle();
      expect(reserve.chance, 0);
      return;
    }
    expect(
      find.descendant(of: hint, matching: find.byType(ArcanaSymbol)),
      findsOneWidget,
    );
    await captureState?.call('award');
    if (reducedMotion) {
      await tester.pump(const Duration(seconds: 3));
      expect(find.text(message), findsOneWidget);
    }
    expect(pulse, reducedMotion ? findsNothing : findsOneWidget);
  }
  if (loseAfterAward) {
    expect(reserve.count(ElementTile.fool), 1);
    final path = deal.options().first.path;
    final trace = await tester.startGesture(center(path.first));
    for (final cell in path.skip(1)) {
      await trace.moveTo(center(cell));
    }
    await trace.up();
    await tester.pumpAndSettle();
    expect(deal.play(path), isTrue);
    expect(deal.finished, isTrue);
  }
  if (deal.finished) {
    expect(reserve.count(ElementTile.fool), 0);
    expect(reserve.chance, 0);
    expect(find.text(s.reserveEarned(s.foolChapter)), findsNothing);
    expect(find.text(s.reserveAward), findsNothing);
    await tester.tap(find.widgetWithText(DialogAction, s.retry));
    await tester.pumpAndSettle();
    expect(reserve.count(ElementTile.fool), 0);
    expect(reserve.chance, 0);
    return;
  }
  expect(reserve.count(ElementTile.fool), 1);
  final teaching = priorAwards < 2;
  final pip = deal.board.asMap().keys.firstWhere(deal.canPlaceArcana);
  final held = await tester.startGesture(center(pip));
  await tester.pump(const Duration(milliseconds: 650));
  expect(find.byType(ArcanaWheel), findsNothing);
  await held.cancel();
  await tester.pumpAndSettle();
  await tester.tap(gauge);
  await tester.pumpAndSettle();
  expect(pulse, findsNothing);
  expect(hint, findsNothing);
  if (!reducedMotion) {
    await tester.tapAt(tester.getCenter(gauge));
    await tester.pumpAndSettle();
    expect(find.byType(ArcanaWheel), findsNothing);
    expect(pulse, findsNothing);
    expect(reserve.count(ElementTile.fool), 1);
    await tester.tap(gauge);
    await tester.pumpAndSettle();
  }
  expect(
    find.text(s.reserveTapLesson),
    teaching ? findsOneWidget : findsNothing,
  );
  await tester.tap(find.byKey(const Key('arcana-choice-fool')));
  await tester.pumpAndSettle();
  expect(find.byType(ArcanaWheel), findsNothing);
  expect(reserve.count(ElementTile.fool), 0);
  expect(hint, findsOneWidget);
  String placedLabel(int i) => s.labelWithDetail(
    deal.size.cellLabel(i),
    deal.gilded.contains(i)
        ? s.labelWithDetail(s.foolChapter, s.gildedCell)
        : s.foolChapter,
  );
  final dest = deal.board
      .asMap()
      .keys
      .where(deal.canPlaceArcana)
      .singleWhere(
        (i) => find.bySemanticsLabel(placedLabel(i)).evaluate().isNotEmpty,
      );
  expect(
    find.text(s.reserveLanded(s.foolChapter, deal.size.cellLabel(dest))),
    findsOneWidget,
  );
  final highlights = find.descendant(
    of: find.byKey(const Key('element-board')),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).color == paleGold,
    ),
  );
  expect(highlights, findsOneWidget);
  expect((tester.getCenter(highlights) - center(dest)).distance, lessThan(1));
  await captureState?.call('placement');
  await tester.tapAt(center(dest));
  await tester.pumpAndSettle();
  expect(highlights, findsNothing);
  expect(find.byKey(const Key('fool-help-bubble')), findsNothing);
  expect(find.bySemanticsLabel(placedLabel(dest)), findsNothing);
  await tester.pump(const Duration(seconds: 2));
}
