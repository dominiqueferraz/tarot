import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('ring every Bell from its path preview to the win', (
    tester,
  ) async {
    await replayElementChapter(
      tester,
      startAt: '136',
      bellsOnly: true,
      inspectCascadeFrames: false,
      captureOpening: const bool.fromEnvironment('CAPTURE_BELL')
          ? (name) async {
              if (name == 'scenic-136-echo') {
                await captureCampaignBoard(tester, 'bell');
              }
            }
          : null,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
