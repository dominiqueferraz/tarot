import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show openPhase;
import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('a growing fence holds a Wand until the lower rail breaks', (
    tester,
  ) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final level = catalog.puzzles[126];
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
      final i = level.size.parseCell(label);
      return board.topLeft +
          Offset(level.size.columnOf(i) + .5, level.size.rowOf(i) + .5) * pitch;
    }

    Future<void> trace(String a, String b) async {
      final finger = await tester.startGesture(center(a));
      await finger.moveTo(center(b));
      await finger.up();
      await tester.pumpAndSettle();
    }

    int remaining() => int.parse(
      tester.widget<Text>(find.byKey(const Key('board-moves'))).data!,
    );
    final s = lookupAppLocalizations(const Locale('en'));
    final held = find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          (w.properties.label?.contains(s.orchardFenceHeld) ?? false),
    );
    for (final (a, b) in [
      ('F6', 'G6'),
      ('B7', 'A7'),
      ('C3', 'B3'),
      ('G6', 'G7'),
      ('C8', 'D8'),
      ('D8', 'D7'),
      ('F8', 'G8'),
      ('A6', 'A5'),
      ('C8', 'C7'),
    ]) {
      await trace(a, b);
    }
    expect(remaining(), level.limit - 9);
    expect(held, findsOneWidget);
    await trace('C4', 'D4');
    expect(held, findsOneWidget);
    expect(find.byKey(const Key('board-fence')), findsOneWidget);
    if (const bool.fromEnvironment('CAPTURE_FENCE')) {
      await captureCampaignBoard(tester, 'fence');
    }
    await trace('C2', 'D2');
    expect(remaining(), level.limit - 10);
    await trace('D3', 'D4');
    expect(remaining(), level.limit - 11);
    expect(held, findsNothing);
  });
  testWidgets('open and clear each fenced deal', (tester) async {
    await replayElementChapter(
      tester,
      startAt: '081',
      fencesOnly: true,
      inspectCascadeFrames: false,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
