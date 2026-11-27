import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tarot_squared/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;

  testWidgets('keeps a Far Bank clear from the previous build', (tester) async {
    final preferences = SharedPreferencesAsync();
    const progressKey = 'unlockedPuzzle25';
    const legacyProgressKey = 'unlockedPuzzle';
    const oldFarBankClearKey = 'clearedOptionalPuzzles';
    final savedProgress = {
      progressKey: await preferences.getString(progressKey),
      legacyProgressKey: await preferences.getString(legacyProgressKey),
    };
    final savedOldClears = await preferences.getStringList(oldFarBankClearKey);
    addTearDown(() async {
      for (final entry in savedProgress.entries) {
        if (entry.value case final progress?) {
          await preferences.setString(entry.key, progress);
        } else {
          await preferences.remove(entry.key);
        }
      }
      if (savedOldClears == null) {
        await preferences.remove(oldFarBankClearKey);
      } else {
        await preferences.setStringList(oldFarBankClearKey, savedOldClears);
      }
    });
    await preferences.remove(progressKey);
    await preferences.setString(legacyProgressKey, 'cleared:014');
    await preferences.setStringList(oldFarBankClearKey, ['015']);

    await app.main();
    await tester.pumpAndSettle();

    expect(await preferences.getString(progressKey), '025');
    expect(await preferences.getString(legacyProgressKey), 'cleared:014');
    expect(await preferences.getStringList(oldFarBankClearKey), isNull);
  });
}
