import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('preview and first gesture on 192', (tester) async {
    const capture = bool.fromEnvironment('CAPTURE_OBSTACLES');
    for (final id in capture ? ['056', '176'] : <String?>[null]) {
      await replayElementChapter(
        tester,
        opening: '192',
        startAt: id ?? '056',
        endAt: id,
        directionalOnly: true,
        inspectCascadeFrames: false,
        captureOpening: capture
            ? (name) async {
                if (name == 'scenic-056' || name == 'scenic-176') {
                  await captureCampaignBoard(tester, name);
                }
              }
            : null,
      );
    }
  }, timeout: const Timeout(Duration(minutes: 30)));
}
