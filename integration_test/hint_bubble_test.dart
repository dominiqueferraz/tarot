import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show openPhase;
import '../test/hint_checks.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;

  testWidgets('Ink guidance and goal use the same bubble', (tester) async {
    final art = await Artwork.load();
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    for (final language in ['en', 'pt', 'es']) {
      final strings = lookupAppLocalizations(Locale(language));
      await tester.pumpWidget(
        TarotSquaredApp(
          key: ValueKey(language),
          catalog: catalog,
          artwork: art,
          initialLanguage: language,
          unlockedPuzzle: '152',
        ),
      );
      await openPhase(tester, '152', strings: strings);
      expectSharedHint(tester, strings.justiceInkHint);
      await tester.tap(find.byKey(const Key('goal-icon-ink')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));
      expectSharedHint(
        tester,
        strings.goalInkHint,
        target: find.byKey(const Key('goal-icon-ink')),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });
}
