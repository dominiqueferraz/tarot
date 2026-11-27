import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tarot_squared/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;

  testWidgets('keeps a Far Bank clear from the previous build', (tester) async {
    final preferences = SharedPreferencesAsync();
    const progressKey = 'unlockedPuzzle';
    const oldFarBankClearKey = 'clearedOptionalPuzzles';
    final savedProgress = await preferences.getString(progressKey);
    final savedOldClears = await preferences.getStringList(oldFarBankClearKey);
    addTearDown(() async {
      if (savedProgress == null) {
        await preferences.remove(progressKey);
      } else {
        await preferences.setString(progressKey, savedProgress);
      }
      if (savedOldClears == null) {
        await preferences.remove(oldFarBankClearKey);
      } else {
        await preferences.setStringList(oldFarBankClearKey, savedOldClears);
      }
    });
    await preferences.setString(progressKey, 'cleared:014');
    await preferences.setStringList(oldFarBankClearKey, ['015']);

    await app.main();
    await tester.pumpAndSettle();

    expect(await preferences.getString(progressKey), '016');
    expect(await preferences.getStringList(oldFarBankClearKey), isNull);
  });
}
