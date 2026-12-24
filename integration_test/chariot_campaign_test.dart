import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('deliver the cargo from the quay to the harbour', (tester) async {
    await replayElementChapter(
      tester,
      startAt: '161',
      endAt: '180',
      inspectCascadeFrames: defaultTargetPlatform != TargetPlatform.android,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
