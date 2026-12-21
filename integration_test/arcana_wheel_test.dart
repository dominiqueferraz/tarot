import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/display_card.dart';

import '../test/arcana_wheel_test.dart' show checkEarnedWheel;
import 'campaign_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('opens the gauge and places the Empress on a random pip', (tester) async {
    await checkEarnedWheel(
      tester,
      CardEdition.engraved,
      art: await Artwork.load(),
      catalog: PuzzleCatalog.parse(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      ),
      capture: const bool.fromEnvironment('CAPTURE_TAROT_UI')
          ? (position) =>
                captureCampaignBoard(tester, 'arcana-board-scenic-$position')
          : null,
    );
  });
}
