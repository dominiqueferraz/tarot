import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  const capture = bool.fromEnvironment('CAPTURE_TAROT_UI');
  testWidgets('plays the foundry chapter from the merchant to the first peal', (
    tester,
  ) async {
    await replayElementChapter(
      tester,
      startAt: '121',
      endAt: '140',
      captureOpening: capture
          ? (name) => name.endsWith('-path') || name.endsWith('-complete')
                ? captureCampaignBoard(tester, 'foundry-$name')
                : captureChapterScene(tester, 'foundry', name)
          : null,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
