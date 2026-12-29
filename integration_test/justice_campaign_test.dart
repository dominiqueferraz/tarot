import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/element_touch_replay.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('preview and first gesture on 182', (tester) async {
    await replayElementChapter(
      tester,
      opening: '182',
      inspectCascadeFrames: false,
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
