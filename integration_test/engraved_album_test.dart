import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('opens the earned engravings from the Path', (tester) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString('assets/puzzles/elements.json'),
    );
    await tester.pumpWidget(
      TarotSquaredApp(
        initialLanguage: 'en',
        catalog: catalog,
        artwork: await Artwork.load(),
        unlockedPuzzle: '050',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('view-fool-journey')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<CardArtwork>(find.byType(CardArtwork))
          .map((art) => art.asset),
      DisplayCard.values.take(2).map(CardEdition.engraved.majorArt),
    );
    final pictures = find.descendant(
      of: find.byType(CardArtwork),
      matching: find.byType(RawImage),
    );
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (tester
          .widgetList<RawImage>(pictures)
          .every((image) => image.image != null)) {
        break;
      }
    }
    expect(pictures, findsNWidgets(2));
    for (final picture in tester.widgetList<RawImage>(pictures)) {
      expect(picture.image, isNotNull);
    }
  });
}
