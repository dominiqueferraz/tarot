import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('preview and first gesture on 242', (tester) async {
    const capture = String.fromEnvironment('STRENGTH_SCENES');
    await replayElementChapter(
      tester,
      opening: '242',
      startAt: '241',
      endAt: '260',
      inspectCascadeFrames: false,
      captureOpening: capture.isEmpty
          ? null
          : (name) async {
              if (capture.split(',').contains(name)) {
                await captureCampaignBoard(tester, 'strength-$name');
              }
            },
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
