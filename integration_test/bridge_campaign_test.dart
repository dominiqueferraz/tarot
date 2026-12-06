import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  const capture = bool.fromEnvironment('CAPTURE_TAROT_UI');
  testWidgets('plays the bridge chapter from the grille to the crossing', (
    tester,
  ) async {
    await replayElementChapter(
      tester,
      startAt: '101',
      endAt: '120',
      captureOpening: capture
          ? (name) => captureChapterScene(tester, 'bridge', name)
          : null,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
