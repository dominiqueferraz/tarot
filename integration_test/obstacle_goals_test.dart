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
  testWidgets('live obstacle counts follow each deal from preview to victory', (
    tester,
  ) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final art = await Artwork.load();
    for (final puzzle in catalog.puzzles.where(
      (p) => p.elements.hasObstacleCounter,
    )) {
      await replayElementChapter(
        tester,
        startAt: puzzle.id,
        endAt: puzzle.id,
        loadedArt: art,
        loadedCatalog: catalog,
        inspectCascadeFrames: false,
        captureOpening: (name) async {
          if (const bool.fromEnvironment('CAPTURE_OBSTACLE_GOAL') &&
              const {
                'scenic-125',
                'scenic-125-first-move',
                'scenic-085',
                'scenic-085-first-move',
              }.contains(name)) {
            await captureCampaignBoard(tester, name);
          }
        },
      );
    }
  }, timeout: const Timeout(Duration(minutes: 10)));
}
