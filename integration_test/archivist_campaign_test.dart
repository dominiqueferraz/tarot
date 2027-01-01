import 'package:flutter/foundation.dart' show ValueKey;
import 'package:flutter/widgets.dart' show Key, Offset, Semantics;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show RepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/display_card.dart';

import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show english, openPhase;
import '../test/element_replays.dart';
import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

Offset Function(String) _cellCenters(WidgetTester tester, ElementDeal deal) {
  final rect = tester.getRect(find.byKey(const Key('element-board')));
  final pitch = rect.width / deal.size.columns;
  return (label) {
    final cell = deal.size.parseCell(label);
    return rect.topLeft +
        Offset(
          (deal.size.columnOf(cell) + .5) * pitch,
          (deal.size.rowOf(cell) + .5) * pitch,
        );
  };
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('Mercury has no chevron and previews one conversion', (
    tester,
  ) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('campaign-replay-surface'),
        child: TarotSquaredApp(
          catalog: catalog,
          artwork: await Artwork.load(),
          initialCardEdition: CardEdition.engraved,
          initialLanguage: 'en',
          unlockedPuzzle: '052',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, '052');
    final d = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .active!
        .elements;
    expect(find.text(english.archiveMercuryHint), findsOneWidget);
    final center = _cellCenters(tester, d);

    final bead = d.size.parseCell('C6');
    final mark = find.byKey(ValueKey('mercury-threat-$bead'));
    expect(mark, findsNothing);
    final drag = await tester.startGesture(center('A1'));
    await drag.moveTo(center('A2'));
    await tester.pump();
    expect(find.byKey(const Key('fool-help-bubble')), findsNothing);
    final destination = center('B6');
    final predicted = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.selected == true,
    );
    expect(
      predicted.evaluate().any(
        (e) =>
            (tester.getCenter(find.byWidget(e.widget)) - destination).distance <
            .1,
      ),
      isFalse,
    );
    if (const bool.fromEnvironment('CAPTURE_TAROT_UI')) {
      await captureCampaignBoard(tester, 'held-archive-reaction');
    }
    await drag.up();
    final reaction = find.byKey(const Key('mercury-spread'));
    for (var frame = 0; frame < 40 && reaction.evaluate().isEmpty; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(reaction, findsOneWidget);
    final spread = d.lastSpread!;
    expect(spread.converted, {d.size.parseCell('B6')});
    expect(spread.explosions, isEmpty);
    expect(find.byKey(const Key('mercury-evaporation')), findsNothing);
    await tester.pumpAndSettle();
    expect(reaction, findsNothing);
    expect(spread.evaporated, isNull);
    expect(find.text(english.archiveMercuryTrace), findsOneWidget);
    final trace = await tester.startGesture(center('B6'));
    await trace.moveTo(center('C6'));
    await trace.up();
    await tester.pumpAndSettle();
    expect(find.text(english.archiveMercuryTrace), findsNothing);
    expect(d.progress[ElementTile.mercury], 2);
    expect(d.lastSpread!.evaporated, isNull);
  });

  for (final route in ['clear', 'alternate']) {
    testWidgets('uncovers the orchard road via $route', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final catalog = PuzzleCatalog.parse(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      );
      final d = ElementDeal(catalog.puzzles.singleWhere((p) => p.id == '075'));
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('campaign-replay-surface'),
          child: TarotSquaredApp(
            catalog: catalog,
            artwork: await Artwork.load(),
            initialCardEdition: CardEdition.engraved,
            initialLanguage: 'en',
            unlockedPuzzle: '075',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openPhase(tester, '075');
      final map = find.bySemanticsLabel(english.archiveRoadFound);
      expect(map, findsNothing);
      final center = _cellCenters(tester, d);
      for (final move in elementReplays['075']![route]!.split(';')) {
        final cells = move.split(' ');
        final trace = await tester.startGesture(center(cells.first));
        for (final cell in cells.skip(1)) {
          await trace.moveTo(center(cell));
        }
        await trace.up();
        await tester.pumpAndSettle();
      }
      expect(map, findsOneWidget);
      if (const bool.fromEnvironment('CAPTURE_TAROT_UI')) {
        await captureCampaignBoard(tester, 'encounter-$route');
      }
      await tester.tap(find.text(english.returnToPath));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('campaign-path')), findsOneWidget);
    });
  }

  testWidgets('preview and first gesture on 053', (tester) async {
    await replayElementChapter(
      tester,
      opening: '053',
      startAt: '051',
      endAt: '075',
      captureOpening: const bool.fromEnvironment('CAPTURE_TAROT_UI')
          ? (name) => captureChapterScene(tester, 'archive', name)
          : null,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
