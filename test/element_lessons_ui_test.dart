import 'dart:math' show Random;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase;
import 'element_board_fixture.dart';
import 'element_touch_replay.dart';

void main() {
  setUpElementBoard();
  for (final (id, language, follow) in [
    ('016', 'es', true),
    ('016', 'pt', false),
    ('011', 'en', true),
    ('011', 'pt', false),
    ('019', 'en', true),
    ('019', 'pt', false),
    ('019', 'es', false),
  ]) {
    testWidgets('live refill on $id in $language with follow=$follow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      if (!follow) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      final words = lookupAppLocalizations(Locale(language));
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: language,
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: id,
          refillRandom: Random(73),
        ),
      );
      await openPhase(tester, id, strings: words);
      if (id == '019') await continueFromFool(tester);
      final page = tester.widget<ElementPage>(find.byType(ElementPage));
      final deal = page.active!.elements;
      expect(deal.refillSeed, isNotNull);
      final rect = tester.getRect(find.byKey(const Key('element-board')));
      final pitch = rect.width / deal.size.columns;
      Offset center(int i) =>
          rect.topLeft +
          Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) * pitch;
      Future<void> play(List<int> path) async {
        final before = deal.moves;
        final gesture = await tester.startGesture(center(path.first));
        if (id == '019' && before == 1) {
          await tester.pump();
          expect(find.text(words.foolDiamondHint), findsNothing);
        }
        for (final cell in path.skip(1)) {
          await gesture.moveTo(center(cell));
          await tester.pump();
        }
        await gesture.up();
        await tester.pumpAndSettle();
        expect(deal.moves, before + 1);
      }

      for (final path in deal.level.guide) {
        await play(path);
      }
      expect(deal.lesson, isNull);
      expect(deal.combinations, 0);
      if (id == '016') {
        expect(deal.suggestedStroke, isNull);
        final practice = 'B4 C5 B6 A5 B4'
            .split(' ')
            .map(deal.size.parseCell)
            .toList();
        expect(deal.inspect(practice)!.kind, ElementMove.diamond);
        await play(
          follow
              ? practice
              : deal
                    .options()
                    .firstWhere((move) => move.kind == ElementMove.trace)
                    .path,
        );
        expect(deal.lesson, isNull);
        return;
      }
      if (id == '019') {
        final diamond = deal.suggestedStroke!;
        expect(diamond.kind, ElementMove.diamond);
        expect(find.text(words.foolDiamondHint), findsOneWidget);
        expect(find.text(words.practiceFoolHint), findsNothing);
        final selected = find.descendant(
          of: find.byKey(const Key('element-board')),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.selected == true,
          ),
        );
        expect(selected, findsNWidgets(diamond.firstImpact.length));
        expect(diamond.firstImpact.intersection(deal.scrolls), isEmpty);
        if (language == 'es') {
          final touch = await tester.startGesture(center(diamond.path.first));
          await tester.pump();
          expect(find.text(words.foolDiamondHint), findsNothing);
          await touch.cancel();
          await tester.pumpAndSettle();
          expect(find.text(words.foolDiamondHint), findsNothing);
          expect(deal.moves, 1);
        }
        await play(
          follow
              ? diamond.path
              : deal
                    .options()
                    .firstWhere(
                      (move) =>
                          move.kind == ElementMove.trace &&
                          move.path.length == 2,
                    )
                    .path,
        );
        expect(find.text(words.foolDiamondHint), findsNothing);
        expect(
          find.text(words.practiceFoolHint),
          follow ? findsOneWidget : findsNothing,
        );
        if (follow) {
          expect(deal.halfOpenScrolls, isEmpty);
          expect(deal.progress[ElementTile.salt], 6);
        }
        expect(deal.finished, isFalse);
        return;
      }
      final hint = deal.suggestedStroke!;
      expect(find.text(words.elementStopHint), findsOneWidget);
      expect(hint.path, deal.level.suggestions[deal.moves]);
      if (follow) {
        await play(hint.path);
        expect(find.text(words.elementSaltEncloseHint), findsOneWidget);
        await play(deal.suggestedStroke!.path);
      } else {
        final other = deal.options().firstWhere(
          (move) =>
              move.kind == ElementMove.trace &&
              !listEquals(move.path, hint.path),
        );
        await play(other.path);
        expect(find.text(words.elementSaltEncloseHint), findsNothing);
      }
      expect(deal.finished, isFalse);
    });
  }
  for (final language in ['en', 'pt', 'es']) {
    testWidgets(
      '013 teaches both scroll hits in $language',
      (tester) => checkScrollLesson(
        tester,
        loadedArt: art,
        loadedCatalog: catalog,
        language: language,
        reduced: language == 'pt',
        haptics: language != 'es',
      ),
    );
    if (language != 'es') {
      testWidgets(
        '013 explains a missed second hit in $language',
        (tester) => checkScrollLesson(
          tester,
          loadedArt: art,
          loadedCatalog: catalog,
          language: language,
          reduced: language == 'pt',
          longTrace: true,
        ),
      );
    }
  }
  for (final reduced in [false, true]) {
    testWidgets(
      '013 guide example charges a Three with reduced motion $reduced',
      (tester) => checkScrollLesson(
        tester,
        loadedArt: art,
        loadedCatalog: catalog,
        showCharge: true,
        reduced: reduced,
      ),
    );
  }
  testWidgets(
    '013 permits a different opening',
    (tester) => checkScrollLesson(
      tester,
      loadedArt: art,
      loadedCatalog: catalog,
      detour: true,
    ),
  );
  testWidgets(
    '011 teaches Salt traces and stopping a suit trace on the first grain',
    (tester) async {
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: '011',
        ),
      );
      await openPhase(tester, '011');
      final words = lookupAppLocalizations(const Locale('en'));
      expect(find.text(words.elementSaltHint), findsOneWidget);
      final board = tester.getRect(find.byKey(const Key('element-board')));
      final puzzle = catalog.puzzles[10];
      final pitch = board.width / puzzle.size.columns;
      Offset center(int cell) =>
          board.topLeft +
          Offset(
                puzzle.size.columnOf(cell) + .5,
                puzzle.size.rowOf(cell) + .5,
              ) *
              pitch;
      for (final path in puzzle.elements.guide) {
        final gesture = await tester.startGesture(center(path.first));
        for (final cell in path.skip(1)) {
          await gesture.moveTo(center(cell));
          await tester.pump();
        }
        await gesture.up();
        await tester.pumpAndSettle();
      }
      expect(find.text(words.elementStopHint), findsOneWidget);
      final bubble = tester.getRect(find.byKey(const Key('fool-help-bubble')));
      for (final label in ['G4', 'F4']) {
        final grain = Rect.fromCenter(
          center: center(puzzle.size.parseCell(label)),
          width: pitch * .65,
          height: pitch * .65,
        );
        expect(bubble.overlaps(grain), isFalse);
      }
      final start = center(puzzle.size.parseCell('G2'));
      final turn = start + Offset(0, pitch);
      final end = turn + Offset(0, pitch);
      final salt = find.byKey(const ValueKey('salt-ripple-G4'));
      final drag = await tester.startGesture(start);
      await drag.moveTo(turn);
      await tester.pump();
      expect(salt, findsNothing);
      await drag.moveTo(end);
      await tester.pump(const Duration(milliseconds: 250));
      expect(salt, findsOneWidget);
      await drag.moveTo(turn);
      await tester.pump();
      expect(salt, findsNothing);
      await drag.moveTo(end);
      await tester.pump(const Duration(milliseconds: 250));
      await drag.moveTo(end - Offset(pitch, 0));
      await tester.pump();
      expect(find.text(words.elementStopHint), findsNothing);
      final cancel = find.byKey(const Key('trace-cancel'));
      expect(
        tester.getCenter(cancel),
        offsetMoreOrLessEquals(end - Offset(pitch, 0)),
      );
      expect(salt, findsNothing);
      await drag.moveTo(end);
      await tester.pump();
      expect(cancel, findsNothing);
      expect(salt, findsOneWidget);
      expect(find.byKey(const ValueKey('salt-ripple-F4')), findsNothing);
      await drag.up();
      await tester.pumpAndSettle();
      expect(salt, findsNothing);
      expect(find.text(words.elementSaltEncloseHint), findsOneWidget);
    },
  );
  for (final reduced in [false, true]) {
    testWidgets(
      'Salt ripples only on traced grains while held, reduced=$reduced',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: reduced);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: catalog,
            artwork: art,
            initialLanguage: 'en',
            initialCardEdition: CardEdition.engraved,
            unlockedPuzzle: '021',
          ),
        );
        await openPhase(tester, '021');
        final board = tester.getRect(find.byKey(const Key('element-board')));
        final pitch = board.width / 7;
        final start = board.topLeft + const Offset(1.5, 2.5) * pitch;
        final end = start + Offset(0, pitch);
        Finder ripple(String cell) => find.byKey(ValueKey('salt-ripple-$cell'));
        double diameter(String cell) => tester
            .widget<FractionallySizedBox>(
              find.descendant(
                of: ripple(cell),
                matching: find.byType(FractionallySizedBox),
              ),
            )
            .widthFactor!;
        final drag = await tester.startGesture(start);
        await tester.pump();
        expect(ripple('B3'), findsNothing);
        await drag.moveTo(end);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        for (final cell in ['B3', 'B4']) {
          expect(ripple(cell), findsOneWidget);
        }
        expect(ripple('C4'), findsNothing);
        expect(ripple('C2'), findsNothing);
        expect(
          diameter('B3'),
          reduced ? equals(diameter('B4')) : greaterThan(diameter('B4')),
        );
        await tester.pumpAndSettle();
        expect(diameter('B3'), diameter('B4'));
        await drag.moveTo(start);
        await tester.pump();
        expect(ripple('B4'), findsNothing);
        await drag.moveTo(end);
        await tester.pump();
        expect(ripple('B4'), findsOneWidget);
        await drag.cancel();
        await tester.pump();
        expect(ripple('B4'), findsNothing);
        final retry = await tester.startGesture(start);
        await retry.moveTo(end);
        await tester.pump();
        expect(ripple('B4'), findsOneWidget);
        await retry.up();
        await tester.pump();
        expect(ripple('B4'), findsNothing);
        await tester.pumpAndSettle();
      },
    );
  }
  test('move suggestions appear only when teaching a new rule', () {
    final taught = <HelpMechanic>{};
    var taughtReinforcedStone = false;
    for (final puzzle in catalog.puzzles) {
      final topics = HelpMechanic.completedElements(puzzle);
      final deal = ElementDeal(puzzle);
      if (deal.tutorialStep != null || deal.level.suggestions.isNotEmpty) {
        if (deal.level.stones.values.any((strength) => strength > 1) &&
            !taughtReinforcedStone) {
          expect(
            deal.level.guide.any(
              (path) =>
                  deal
                      .inspect(path)
                      ?.cells
                      .any((cell) => deal.wallStrengthAt(cell) > 1) ??
                  false,
            ),
            isTrue,
            reason: puzzle.id,
          );
          taughtReinforcedStone = true;
        } else {
          expect(topics.difference(taught), isNotEmpty, reason: puzzle.id);
        }
      }
      taught.addAll(topics);
    }
  });
  test('blank absorption appears as the lesson demonstrates it', () {
    final deal = ElementDeal(catalog.puzzles.singleWhere((p) => p.id == '005'));
    Set<HelpMechanic> currentTopics() =>
        HelpMechanic.elementLesson(deal, deal.inspect(deal.lesson!));

    expect(currentTopics(), contains(HelpMechanic.elementBlank));
    expect(currentTopics(), isNot(contains(HelpMechanic.elementBlastBlank)));
    final taught = <HelpMechanic>{};
    for (var route = deal.lesson; route != null; route = deal.lesson) {
      taught.addAll(currentTopics());
      expect(deal.play(route), isTrue);
    }
    expect(taught, contains(HelpMechanic.elementBlastBlank));
  });
}
