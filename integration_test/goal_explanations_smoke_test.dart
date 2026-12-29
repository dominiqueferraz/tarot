import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/goal_tooltips_test.dart' show goalTooltipTests;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  goalTooltipTests(deviceSample: {'003', '077', '153', '161', '242'});
}
