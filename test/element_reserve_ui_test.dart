import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase;
import 'element_board_fixture.dart';
import 'element_touch_replay.dart';

void main() {
  setUpElementBoard();
  testWidgets('020 accepts another opening under the gauge hint', (
    tester,
  ) async {
    final puzzle = catalog.puzzles.firstWhere(
      (p) => p.id == ArcanaReserve.debut,
    );
    final s = lookupAppLocalizations(const Locale('en'));
    final reserve = ArcanaReserve();
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialLanguage: 'en',
        unlockedPuzzle: puzzle.id,
        reserve: reserve,
      ),
    );
    await openPhase(tester, puzzle.id);
    expect(find.text(s.reserveSetup), findsOneWidget);
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / puzzle.size.columns;
    final start = board.topLeft + Offset(6.5 * pitch, .5 * pitch);
    final held = await tester.startGesture(start);
    await tester.pump();
    expect(find.text(s.reserveSetup), findsNothing);
    await held.cancel();
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(s.movesRemaining(puzzle.limit)),
      findsOneWidget,
    );
    final trace = await tester.startGesture(start);
    await trace.moveTo(start + Offset(0, pitch));
    await trace.up();
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(s.movesRemaining(puzzle.limit - 1)),
      findsOneWidget,
    );
    expect(find.text(s.reserveSetup), findsNothing);
    expect(find.text(s.reserveCascade), findsNothing);
    expect(reserve.chance, 0);
  });

  testWidgets('020 still teaches the cascade after tracing backwards', (
    tester,
  ) async {
    await checkArcanaReserve(
      tester,
      miss: true,
      reducedMotion: true,
      reverseSetup: true,
      loadedArt: art,
      loadedCatalog: catalog,
    );
  });

  testWidgets('020 points the first missed roll hint at the gauge', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.reset);
    await checkArcanaReserve(
      tester,
      miss: true,
      loadedArt: art,
      loadedCatalog: catalog,
    );
  });
  for (final (priorAwards, reducedMotion) in [
    (0, false),
    (1, true),
    (2, true),
  ]) {
    testWidgets(
      'earn and place a reserve card on Android after $priorAwards prior awards',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 740);
        addTearDown(tester.view.reset);
        await checkArcanaReserve(
          tester,
          reducedMotion: reducedMotion,
          priorAwards: priorAwards,
          checkHelp: priorAwards == 0,
          loadedArt: art,
          loadedCatalog: catalog,
        );
      },
    );
  }
  for (final reduced in [false, true]) {
    for (final win in [false, true]) {
      testWidgets(
        'only a win fires the closing cascade and charges the gauge win=$win reduced=$reduced',
        (tester) => checkClosingCascade(
          tester,
          win: win,
          reducedMotion: reduced,
          loadedArt: art,
          loadedCatalogSource: catalogSource,
        ),
      );
    }
  }
  for (final moves in [2, 3]) {
    testWidgets('loss on move $moves restores the opening reserve for retry', (
      tester,
    ) async {
      final data = jsonDecode(catalogSource) as Map;
      final mooring = (data['puzzles'] as List).singleWhere(
        (p) => p['id'] == ArcanaReserve.debut,
      ) as Map;
      mooring['moves'] = moves;
      await checkArcanaReserve(
        tester,
        reducedMotion: true,
        loadedArt: art,
        loseAfterAward: moves == 3,
        loadedCatalog: PuzzleCatalog.parse(jsonEncode(data)),
      );
    });
  }
  testWidgets('034 shows the Four cross and teaches the first reserve award', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    final reserve = ArcanaReserve();
    final deal = ElementDeal(catalog.puzzles[33]);
    final s = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialCardEdition: CardEdition.engraved,
        unlockedPuzzle: '034',
        initialLanguage: 'en',
        reserve: reserve,
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, '034');
    expect(find.text(s.elementMakeFour), findsOneWidget);
    expect(find.byKey(const Key('card-arrow-E5')), findsNothing);
    String gaugeValue() => tester
        .getSemantics(find.byKey(const Key('reserve-gauge')))
        .getSemanticsData()
        .value;
    expect(gaugeValue(), isEmpty);
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    Offset center(int i) =>
        board.topLeft +
        Offset(
          (deal.size.columnOf(i) + .5) * pitch,
          (deal.size.rowOf(i) + .5) * pitch,
        );
    Future<void> play(List<int> cells) async {
      final drag = await tester.startGesture(center(cells.first));
      for (final i in cells.skip(1)) {
        await drag.moveTo(center(i));
      }
      await drag.up();
      expect(deal.play(cells), isTrue);
      await tester.pumpAndSettle();
    }

    await play(deal.lesson!);
    expect(find.text(s.elementFour), findsOneWidget);
    await play(deal.lesson!);
    expect(reserve.count(ElementTile.fool), 1);
    expect(find.text(s.reserveEarned(s.foolChapter)), findsOneWidget);
    expect(gaugeValue(), s.reserveReady);
    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.byKey(const Key('reserve-flash')), findsOneWidget);
    await play(
      deal
          .options()
          .firstWhere(
            (m) => m.kind == ElementMove.trace && m.resolutions.length < 2,
          )
          .path,
    );
    expect(find.byKey(const Key('reserve-flash')), findsNothing);
    expect(find.text(s.reserveEarned(s.foolChapter)), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text(s.reserveEarned(s.foolChapter)), findsNothing);
    expect(gaugeValue(), s.reserveReady);
  });
}
