import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show openPhase, english;
import '../test/element_replays.dart';
import '../test/element_touch_replay.dart';
import '../test/orchard_board_ui_test.dart' show checkOrchardGestures;
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  const capture = bool.fromEnvironment('CAPTURE_TAROT_UI');

  testWidgets('plays the orchard debut gestures', (tester) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    await checkOrchardGestures(
      tester,
      await Artwork.load(),
      catalog,
      CardEdition.engraved,
    );
  });
  for (final route in ['clear', 'alternate']) {
    testWidgets('lights the mother tree lamp via $route', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final catalog = PuzzleCatalog.parse(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      );
      final level = catalog.puzzles.singleWhere((p) => p.id == '100');
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('campaign-replay-surface'),
          child: TarotSquaredApp(
            catalog: catalog,
            artwork: await Artwork.load(),
            unlockedPuzzle: level.id,
            initialCardEdition: CardEdition.engraved,
            initialLanguage: 'en',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openPhase(tester, level.id);
      final board = tester.getRect(find.byKey(const Key('element-board')));
      final pitch = board.width / level.size.columns;
      Offset center(String label) {
        final cell = level.size.parseCell(label);
        return board.topLeft +
            Offset(
              (level.size.columnOf(cell) + .5) * pitch,
              (level.size.rowOf(cell) + .5) * pitch,
            );
      }

      final lamp = find.bySemanticsLabel(english.orchardLampLit);
      expect(lamp, findsNothing);
      for (final stroke in elementReplays[level.id]![route]!.split(';')) {
        final cells = stroke.split(' ');
        final finger = await tester.startGesture(center(cells.first));
        for (final cell in cells.skip(1)) {
          await finger.moveTo(center(cell));
        }
        await finger.up();
        await tester.pumpAndSettle();
      }
      expect(lamp, findsOneWidget);
      if (capture) {
        await captureCampaignBoard(tester, 'orchard-$route-lamp');
      }
      await tester.tap(find.text(english.returnToPath));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('campaign-path')), findsOneWidget);
    });
  }
  testWidgets('previews Grow on the orchard board', (tester) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '091');
    final deal = ElementDeal(puzzle);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('campaign-replay-surface'),
        child: TarotSquaredApp(
          catalog: catalog,
          artwork: await Artwork.load(),
          unlockedPuzzle: '091',
          initialCardEdition: CardEdition.engraved,
          initialLanguage: 'en',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, '091');
    if (capture) {
      await captureCampaignBoard(tester, 'orchard-scenic-keeper');
    }
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    final origin = deal.board.indexOf(ElementTile.empress);
    final action = deal.inspect([origin])!;
    final touch = await tester.startGesture(
      board.topLeft +
          Offset(
            (deal.size.columnOf(origin) + .5) * pitch,
            (deal.size.rowOf(origin) + .5) * pitch,
          ),
    );
    await tester.pump();
    for (final i in action.cells) {
      expect(
        find.byKey(Key('grow-preview-${deal.size.cellLabel(i)}')),
        findsOneWidget,
      );
    }
    if (capture) {
      await captureCampaignBoard(tester, 'orchard-scenic-grow');
    }
    await touch.up();
    await tester.pumpAndSettle();
    expect(
      find.byKey(
        Key('grow-preview-${deal.size.cellLabel(action.cells.first)}'),
      ),
      findsNothing,
    );
  });
  testWidgets('preview and first gesture on 076', (tester) async {
    await replayElementChapter(
      tester,
      opening: '076',
      startAt: '076',
      endAt: '100',
      captureOpening: capture
          ? (name) => captureChapterScene(tester, 'orchard', name)
          : null,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
