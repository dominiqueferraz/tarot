import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/fool/vine_trial_catalog.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show openPhase;
import '../test/element_touch_replay.dart';
import '../test/vine_replays.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('vines grow across cards and reject covered traces', (
    tester,
  ) async {
    final catalog = vineTrialCatalog(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final level = catalog.puzzles[81];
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
          (w.properties.label?.contains(s.orchardVineHeld) ?? false),
    );
    final fadedCards = find.descendant(
      of: held,
      matching: find.byWidgetPredicate(
        (w) => w is Opacity && w.opacity > 0 && w.opacity < 1,
      ),
    );
    expect(held, findsNWidgets(4));
    expect(fadedCards, findsNWidgets(4));
    await trace('B5', 'C5');
    expect(remaining(), level.limit);
    await trace('E2', 'E3');
    expect(held, findsNWidgets(5));
    await tester.tapAt(center('C2'));
    await tester.pumpAndSettle();
    expect(remaining(), level.limit - 2);
    expect(held, findsNWidgets(6));
    expect(fadedCards, findsNWidgets(6));
    final flame = find.image(AssetImage(AppAssets.board(ElementTile.kindled)));
    final painted = find.descendant(of: flame, matching: find.byType(RawImage));
    expect(tester.widget<RawImage>(painted).image, isNotNull);
    if (const bool.fromEnvironment('CAPTURE_VINE')) {
      await captureCampaignBoard(tester, 'vine');
    }
    await trace('C3', 'C2');
    expect(held, findsNWidgets(7));
  });

  testWidgets('clear both vine deals and return to the path', (tester) async {
    await replayElementChapter(
      tester,
      startAt: '081',
      endAt: '082',
      referenceRoutes: vineReplays.map(
        (id, routes) => MapEntry(id, routes['cascade'] ?? routes['clear']!),
      ),
      loadedCatalog: vineTrialCatalog(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      ),
      inspectCascadeFrames: false,
    );
  }, timeout: const Timeout(Duration(minutes: 10)));
}
