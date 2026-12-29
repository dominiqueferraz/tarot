import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/move_resolution_test.dart' show checkMoveResolution;
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  checkMoveResolution(
    capture: const bool.fromEnvironment('CAPTURE_MOVE_RESOLUTION')
        ? captureCampaignBoard
        : null,
  );
}
