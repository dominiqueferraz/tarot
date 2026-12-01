import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show openPhase;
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
          name.endsWith('-evaporating') || name.endsWith('-falling');
      if (!inMotion) await gestureFrame.pumpAndSettle();
      var boundary = gestureFrame.renderObject(
        name.endsWith('-complete')
            ? find.byKey(const Key('campaign-replay-surface'))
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
    'quick traces survive sparse events and refill',
    checkQuickTraces,
  );
  testWidgets(
    'Fast Mode saves the setting and speeds up a Salt trace',
    checkFastMode,
  );
  if (capture) {
    testWidgets('captures the original illustrated levels for comparison', (
      tester,
    ) async {
      final catalog = PuzzleCatalog.parse(
        await rootBundle.loadString('assets/puzzles/fool.json'),
      );
      final artwork = await Artwork.load();
      for (final id in ['001', '010', '016', '021']) {
        final puzzle = catalog.puzzles.firstWhere((p) => p.id == id);
        await tester.pumpWidget(
          TarotSquaredApp(
            key: ValueKey(id),
            catalog: catalog,
            artwork: artwork,
            initialCardEdition: CardEdition.scenic,
            initialLanguage: 'en',
            unlockedPuzzle: id,
          ),
        );
        await tester.pumpAndSettle();
        await openPhase(tester, id);
        BoardUiHarness(tester, PuzzleDeal(puzzle), 'archived $id').verify();
        await captureOpening('original-$id');
      }
    });
  }
  for (final edition in CardEdition.values) {
    testWidgets(
      'plays all 24 element levels in ${edition.name}',
      (tester) => replayElementChapter(
        tester,
        edition,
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
}
