import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('break shields and cogwheels across the campaign', (tester) async {
    await replayElementChapter(
      tester,
      startAt: '176',
      directionalOnly: true,
      inspectCascadeFrames: false,
      captureOpening: const bool.fromEnvironment('CAPTURE_SHIELD')
          ? (name) async {
              if (name == 'scenic-176') {
                await captureCampaignBoard(tester, 'shield');
              }
            }
          : null,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
