import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('follow the ledger from the river to the tribunal', (
    tester,
  ) async {
    await replayElementChapter(
      tester,
      startAt: '146',
      endAt: '200',
      inspectCascadeFrames: false,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
