import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('preview and first gesture on 129', (tester) async {
    await replayElementChapter(
      tester,
      opening: '129',
      startAt: '129',
      endAt: '129',
      bellsOnly: true,
      inspectCascadeFrames: false,
      captureOpening: const bool.fromEnvironment('CAPTURE_BELL')
          ? (name) async {
              if (name == 'scenic-129-echo') {
                await captureCampaignBoard(tester, 'bell');
              }
            }
          : null,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
