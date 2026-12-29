import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

Future<void> checkNames(
  WidgetTester tester, {
  Future<void> Function(String)? capture,
}) async {
  final (art, catalog) = (await tester.runAsync(
    () async => (
      await Artwork.load(),
      PuzzleCatalog.parse(await rootBundle.loadString(PuzzleCatalog.assetPath)),
    ),
  ))!;
  for (final language in ['en', 'pt', 'es']) {
    final s = lookupAppLocalizations(Locale(language));
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('campaign-replay-surface'),
        child: TarotSquaredApp(
          key: ValueKey(language),
          initialLanguage: language,
          initialCardEdition: CardEdition.engraved,
          artwork: art,
          catalog: catalog,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(s.play), findsOneWidget);
    expect(
      find.text(
        {
          "en": "Choose your deck",
          "pt": "Escolha seu baralho",
          "es": "Elige tu baraja",
        }[language]!,
      ),
      findsNothing,
    );
    await tester.tap(find.byTooltip(s.settings));
    await tester.pumpAndSettle();
    expect(find.text(s.slowModeDescription).hitTestable(), findsOneWidget);
    if (language == 'en') await capture?.call('game-settings');
    await tester.tap(find.text(s.settingsDisplay));
    await tester.pumpAndSettle();
    expect(find.text(s.language), findsOneWidget);
    final firstOption = find.widgetWithText(ListTile, 'English');
    expect(
      tester.getTopLeft(firstOption).dx,
      closeTo(tester.getTopLeft(find.text(s.language)).dx, .01),
    );
    expect(
      find.text(
        {
          "en": "Card theme",
          "pt": "Tema das cartas",
          "es": "Tema de las cartas",
        }[language]!,
      ),
      findsNothing,
    );
    expect(
      find.text(
        {
          "en": "Deck type",
          "pt": "Tipo de baralho",
          "es": "Tipo de baraja",
        }[language]!,
      ),
      findsNothing,
    );
    expect(
      find.text(
        {
          "en": "Tarot de Marseille",
          "pt": "Tarô de Marselha",
          "es": "Tarot de Marsella",
        }[language]!,
      ),
      findsNothing,
    );
    expect(
      find.text(
        {
          "en": "Rider–Waite–Smith",
          "pt": "Rider–Waite–Smith",
          "es": "Rider–Waite–Smith",
        }[language]!,
      ),
      findsNothing,
    );
    if (language == 'en') await capture?.call('display-language');
    final context = tester.element(find.text(s.language));
    expect(DisplayCard.popess.localizedTitle(context), s.popessCard);
    expect(DisplayCard.pope.localizedTitle(context), s.popeCard);
    expect(
      elementName(s, ElementTile.popessColumn, DeckTradition.of(context)),
      contains(s.popessName),
    );
    expect(DisplayCard.thirteen.localizedTitle(context), isNull);
    final deck = DeckTradition.of(context);
    expect(deck.numeral(DisplayCard.fool), isEmpty);
    expect(deck.numeral(DisplayCard.strength), 'XI');
    expect(deck.numeral(DisplayCard.justice), 'VIII');
  }
}

void main() {
  for (final (deck, reference) in [
    (DeckTradition.marseille, 'assets/decks/engraved/manifest.json'),
    (DeckTradition.riderWaiteSmith, 'test/fixtures/rider-waite-smith.json'),
  ]) {
    test('Major Arcana match the $deck reference', () {
      final s = lookupAppLocalizations(const Locale('en'));
      final manifest = jsonDecode(File(reference).readAsStringSync());
      final cards = manifest['cards'] as List;
      expect(DisplayCard.values.map(deck.position).toSet(), hasLength(22));
      for (final card in DisplayCard.values) {
        final entry = cards[deck.position(card)];
        expect(deck.numeral(card), entry['number'], reason: card.name);
        expect(card.title(s, deck) ?? '', entry['title'], reason: card.name);
      }
    });
  }

  testWidgets(
    'uses Marseille without a deck choice across languages',
    checkNames,
  );
}
