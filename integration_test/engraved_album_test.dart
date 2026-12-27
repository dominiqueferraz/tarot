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
  testWidgets(
    'Deck shows both earned engravings and the Path shows only the Magician',
    (tester) async {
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
      expect(find.byTooltip('Deck'), findsNothing);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Deck'));
      await tester.pumpAndSettle();
      expect(find.text('Revealed Deck'), findsOneWidget);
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
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('view-fool-journey')));
      await tester.pumpAndSettle();
      expect(find.text('Revealed Deck'), findsNothing);
      expect(find.byType(CardArtwork), findsOneWidget);
      expect(
        tester.widget<DisplayCardFace>(find.byType(DisplayCardFace)).card,
        DisplayCard.magician,
      );
    },
  );

  testWidgets('Strength reveals Whirlwind on the Path and in the album', (
    tester,
  ) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final art = await Artwork.load();
    for (final level in ['246', '252']) {
      await tester.pumpWidget(
        TarotSquaredApp(
          key: ValueKey(level),
          initialLanguage: 'en',
          catalog: catalog,
          artwork: art,
          unlockedPuzzle: level,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('view-fool-journey')));
      await tester.pumpAndSettle();
      final engraving = find.byWidgetPredicate(
        (widget) =>
            widget is CardArtwork &&
            widget.asset == CardEdition.engraved.majorArt(DisplayCard.strength),
      );
      expect(engraving, findsOneWidget);
      if (level == '246') {
        expect(find.text('5 of 10 fragments'), findsOneWidget);
        expect(find.text('Whirlwind'), findsNothing);
      } else {
        expect(find.text('Whirlwind'), findsOneWidget);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Deck'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Whirlwind'));
        await tester.pumpAndSettle();
        expect(find.text('Whirlwind').hitTestable(), findsOneWidget);
        expect(engraving, findsOneWidget);
      }
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('saved Magician fragments appear on her engraving', (
    tester,
  ) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    await tester.pumpWidget(
      TarotSquaredApp(
        initialLanguage: 'en',
        catalog: catalog,
        artwork: await Artwork.load(),
        unlockedPuzzle: '040',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('view-fool-journey')));
    await tester.pumpAndSettle();
    expect(find.text('7 of 10 fragments'), findsOneWidget);
    expect(
      tester.widget<DisplayCardArt>(find.byType(DisplayCardArt)).card,
      DisplayCard.magician,
    );
    final image = find.descendant(
      of: find.byType(CardArtwork),
      matching: find.byType(RawImage),
    );
    for (
      var i = 0;
      i < 100 && tester.widget<RawImage>(image).image == null;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.widget<RawImage>(image).image, isNotNull);
  });
}
