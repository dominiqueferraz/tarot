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
  final saved = <DeckTradition>[];
  for (final language in ['en', 'pt', 'es']) {
    final s = lookupAppLocalizations(Locale(language));
    final initial = saved.lastOrNull ?? DeckTradition.marseille;
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('campaign-replay-surface'),
        child: TarotSquaredApp(
          key: ValueKey(language),
          initialLanguage: language,
          initialCardEdition: CardEdition.scenic,
          initialDeckTradition: initial,
          saveDeckTradition: (value) async => saved.add(value),
          artwork: art,
          catalog: catalog,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(s.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.settingsDisplay));
    await tester.pumpAndSettle();
    final alternative = find.byKey(
      const ValueKey(DeckTradition.riderWaiteSmith),
    );
    expect(find.text(s.language), findsOneWidget);
    await tester.drag(find.text(s.language), const Offset(0, -230));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ListTile>(find.byKey(ValueKey(initial))).selected,
      isTrue,
    );
    expect(find.text(s.deckType), findsOneWidget);
    expect(find.text(s.marseilleDeck), findsOneWidget);
    expect(find.text(s.riderWaiteSmithDeck), findsOneWidget);
    if (language == 'en') await capture?.call('deck-marseille');
    await tester.tap(alternative);
    await tester.pumpAndSettle();
    if (language == 'en') await capture?.call('deck-rider-waite-smith');
    expect(saved, [DeckTradition.riderWaiteSmith]);
    final context = tester.element(alternative);
    expect(DisplayCard.popess.localizedTitle(context), s.highPriestessCard);
    expect(DisplayCard.pope.localizedTitle(context), s.hierophantCard);
    expect(
      elementName(s, ElementTile.popessColumn, DeckTradition.of(context)),
      contains(s.highPriestessName),
    );
    expect(DisplayCard.lovers.localizedTitle(context), s.riderLoversCard);
    expect(DisplayCard.thirteen.localizedTitle(context), s.deathCard);
    expect(DisplayCard.tower.localizedTitle(context), s.riderTowerCard);
    final deck = DeckTradition.of(context);
    expect(deck.numeral(DisplayCard.fool), '0');
    expect(deck.numeral(DisplayCard.strength), 'VIII');
    expect(deck.numeral(DisplayCard.justice), 'XI');
    if (language == 'es') {
      await tester.tap(find.byKey(const ValueKey(DeckTradition.marseille)));
      await tester.pumpAndSettle();
      expect(saved.last, DeckTradition.marseille);
    }
  }
}

void main() {
  for (final (deck, folder) in [
    (DeckTradition.marseille, 'scenic-marseille'),
    (DeckTradition.riderWaiteSmith, 'rider-waite-smith'),
  ]) {
    test('Major Arcana match the $folder reference', () {
      final s = lookupAppLocalizations(const Locale('en'));
      final manifest = jsonDecode(
        File('assets/decks/$folder/manifest.json').readAsStringSync(),
      );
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
    'selects and restores the deck type across languages',
    checkNames,
  );
}
