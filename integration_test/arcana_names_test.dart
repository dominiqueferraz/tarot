import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/arcana_names_test.dart' show checkNames;

import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets(
    'changes deck type in Display settings',
    (tester) => checkNames(
      tester,
      capture: const bool.fromEnvironment('CAPTURE_TAROT_UI')
          ? (name) => captureCampaignBoard(tester, name)
          : null,
    ),
  );
}
