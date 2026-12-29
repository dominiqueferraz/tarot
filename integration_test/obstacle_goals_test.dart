import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('obstacle counters after the opening gesture', (tester) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final art = await Artwork.load();
    for (final id in ['125', '152']) {
      final puzzle = catalog.puzzles.singleWhere((p) => p.id == id);
      expect(puzzle.elements.hasObstacleCounter, isTrue);
      await replayElementChapter(
        tester,
        opening: puzzle.id,
        startAt: puzzle.id,
        endAt: puzzle.id,
        loadedArt: art,
        loadedCatalog: catalog,
        inspectCascadeFrames: false,
        captureOpening: !const bool.fromEnvironment('CAPTURE_OBSTACLE_GOAL')
            ? null
            : (name) async {
                if (const {
                  'scenic-125',
                  'scenic-125-first-move',
                  'scenic-152',
                  'scenic-152-first-move',
                }.contains(name)) {
                  await captureCampaignBoard(tester, name);
                }
              },
      );
    }
  }, timeout: const Timeout(Duration(minutes: 10)));
}
