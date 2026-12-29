import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('preview and first gesture on 201', (tester) async {
    await replayElementChapter(
      tester,
      opening: '201',
      startAt: '201',
      endAt: '220',
      inspectCascadeFrames: false,
      captureOpening: const bool.fromEnvironment('CAPTURE_HERMIT')
          ? (name) async {
              if (name == 'scenic-211') {
                await captureCampaignBoard(tester, 'hermit-solitude');
              }
            }
          : null,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
