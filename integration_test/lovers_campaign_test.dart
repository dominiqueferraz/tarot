import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  const capture = bool.fromEnvironment('CAPTURE_TAROT_UI');
  testWidgets('plays both banks from the looking pool to the river dance', (
    tester,
  ) async {
    await replayElementChapter(
      tester,
      startAt: '141',
      fastMode: defaultTargetPlatform != TargetPlatform.android,
      endAt: '160',
      captureOpening: capture
          ? (name) => name.endsWith('-path') || name.endsWith('-complete')
                ? captureCampaignBoard(tester, 'lovers-$name')
                : captureChapterScene(tester, 'lovers', name)
          : null,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
