import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('restart the harbour clock', (tester) async {
    await replayElementChapter(
      tester,
      startAt: '221',
      endAt: '240',
      inspectCascadeFrames: false,
      captureOpening: const bool.fromEnvironment('CAPTURE_WHEEL')
          ? (name) async {
              if (name == 'scenic-221') {
                await captureCampaignBoard(tester, 'wheel-harbour');
              }
            }
          : null,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
