import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/puzzle_presentation.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase, selectHelpLesson;
import 'board_ui_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  late PuzzleCatalog catalog;
  late String catalogSource;
  final strings = lookupAppLocalizations(const Locale('en'));
  setUpAll(() async {
    art = await Artwork.load();
    catalogSource = await rootBundle.loadString(PuzzleCatalog.assetPath);
    catalog = PuzzleCatalog.parse(catalogSource);
  });

  Future<ElementDeal> open(WidgetTester tester, String id) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialCardEdition: CardEdition.engraved,
        initialLanguage: 'en',
        unlockedPuzzle: id,
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, id);
    final puzzle = catalog.puzzles.firstWhere((p) => p.id == id);
    expect(
      find.text(puzzleWords(strings, puzzle.textKey).objective),
      findsOneWidget,
    );
    return ElementDeal(puzzle);
  }

  Offset center(WidgetTester tester, ElementDeal deal, int cell) {
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    return board.topLeft +
        Offset(
          (deal.size.columnOf(cell) + .5) * pitch,
          (deal.size.rowOf(cell) + .5) * pitch,
        );
  }

  Future<TestGesture> trace(
    WidgetTester tester,
    ElementDeal deal,
    List<int> path,
  ) async {
    final pointer = await tester.startGesture(center(tester, deal, path.first));
    for (final cell in path.skip(1)) {
      await pointer.moveTo(center(tester, deal, cell));
    }
    await tester.pump();
    return pointer;
  }

  Finder label(String text) => find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.label == text,
  );

  testWidgets('the stamped blank shows its suit and accepts the guided fill', (
    tester,
  ) async {
    final deal = await open(tester, '039');
    final path = deal.level.suggestions.single;
    expect(find.text(strings.elementStampedHint), findsOneWidget);
    expect(
      label(
        strings.labelWithDetail(
          'B2',
          strings.labelWithDetail(
            elementName(strings, ElementTile.stampedWand),
            strings.elementDestination,
          ),
        ),
      ),
      findsOneWidget,
    );
    final pointer = await trace(tester, deal, path);
    expect(find.text(strings.elementStampedHint), findsNothing);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(
      label(
        strings.labelWithDetail('B2', elementName(strings, ElementTile.wand3)),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip(strings.howToPlay));
    await tester.pumpAndSettle();
    await selectHelpLesson(tester, strings, strings.elementStamped);
    expect(find.text(strings.elementStampedRule), findsOneWidget);
  });

  testWidgets('a chained Two counts toward its rank in the orchard', (
    tester,
  ) async {
    final source = jsonDecode(catalogSource);
    final orchard = source['puzzles'][79];
    orchard['goals']['2'] = 3;
    final original = catalog;
    addTearDown(() => catalog = original);
    catalog = PuzzleCatalog.parse(jsonEncode(source));
    final deal = await open(tester, '080');
    final route = [deal.size.parseCell('E2')];
    final action = deal.inspect(route)!;
    final chain = [
      for (final wave in action.resolutions)
        if (wave.origin case final at?)
          (wave.refillBefore?.board ?? deal.board)[at].rank,
    ];
    expect(chain, [4, 2]);
    final target = deal.level.goals[ElementTile.two]!;
    expect(
      label(strings.elementRankGoalRemaining(strings.helpTwoTitle, target)),
      findsOneWidget,
    );
    final drag = await trace(tester, deal, route);
    await drag.up();
    await tester.pumpAndSettle();
    expect(
      label(strings.elementRankGoalRemaining(strings.helpTwoTitle, target - 1)),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip(strings.howToPlay));
    await tester.pumpAndSettle();
    await selectHelpLesson(tester, strings, strings.elementRankGoals);
    expect(find.text(strings.elementRankGoalRule), findsOneWidget);
  });

  testWidgets('City Gate teaches Sulfur collection, kindling and burnout', (
    tester,
  ) async {
    final deal = await open(tester, '026');
    expect(deal.level.guide, hasLength(4));
    var expirations = 0;
    for (final path in deal.level.guide) {
      BoardUiHarness.verifySulfurGuide(tester, deal);
      final move = deal.inspect(path)!;
      final pointer = await trace(tester, deal, path);
      expect(find.byKey(const Key('fool-help-bubble')), findsNothing);
      for (final cell in move.burnouts) {
        final pos = deal.size.cellLabel(cell);
        expect(find.byKey(ValueKey('sulfur-flame-$pos')), findsNothing);
        final piece = tester.widget<Semantics>(
          label(strings.labelWithDetail(pos, strings.elementSulfurKindled)),
        );
        expect(piece.properties.selected, isNot(true));
        expect(piece.properties.value, isEmpty);
      }
      await pointer.up();
      await tester.pump();
      for (final cell in move.burnouts) {
        final pos = deal.size.cellLabel(cell);
        expect(find.byKey(ValueKey('sulfur-flame-$pos')), findsOneWidget);
        expect(
          label(strings.labelWithDetail(pos, strings.elementSulfurFlame)),
          findsOneWidget,
        );
        expirations++;
      }
      expect(deal.play(path), isTrue);
      expect(deal.progress[ElementTile.sulfur], deal.moves == 1 ? 2 : 4);
      await tester.pumpAndSettle();
      BoardUiHarness.verifyCountdown(tester, deal, find.byType(ElementGoals));
    }
    expect(expirations, greaterThan(0));
    expect(deal.lesson, isNull);
    BoardUiHarness.verifySulfurGuide(tester, deal);
    await tester.tap(find.byTooltip(strings.howToPlay));
    await tester.pumpAndSettle();
    await selectHelpLesson(tester, strings, strings.elementSulfur);
    expect(find.byType(SulfurStages), findsOneWidget);
  });

  testWidgets('Copper, Sulfur and Salt spark together in the orchard', (
    tester,
  ) async {
    final source = jsonDecode(catalogSource);
    source['puzzles'][76]['scrolls'][0] = 'A3';
    source['puzzles'][76]['board'][3] = 'CruWSu';
    final original = catalog;
    addTearDown(() => catalog = original);
    catalog = PuzzleCatalog.parse(jsonEncode(source));
    final deal = await open(tester, '077');
    final path = 'B3 B4 C4'.split(' ').map(deal.size.parseCell).toList();
    expect(
      deal.inspect(path)!.cells,
      'B3 B4 C4 C5 D5'.split(' ').map(deal.size.parseCell).toSet(),
    );
    final pointer = await trace(tester, deal, path);
    await pointer.up();
    await tester.pump();
    expect(find.byKey(const Key('sulfur-sparks')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(deal.play(path), isTrue);
    for (final tile in [
      ElementTile.copperOre,
      ElementTile.salt,
      ElementTile.sulfur,
    ]) {
      expect(deal.progress[tile], greaterThan(0));
    }
  });

  testWidgets('mixed fire leaves the cracked stone intact', (tester) async {
    final source = jsonDecode(catalogSource);
    source['puzzles'][43]['saltEvery'] = 5;
    source['puzzles'][43]['goals']['a'] = 3;
    source['puzzles'][43]['board'][2] = 'OauOSS';
    final original = catalog;
    addTearDown(() => catalog = original);
    catalog = PuzzleCatalog.parse(jsonEncode(source));
    final deal = await open(tester, '044');
    expect(deal.lesson, isNull);
    final path = ['B3', 'C3'].map(deal.size.parseCell).toList();
    final move = deal.inspect(path)!;
    expect(move.kind, ElementMove.spark);
    final stone = deal.size.parseCell('B4');
    expect(move.cells, isNot(contains(stone)));
    final before = strings.labelWithDetail(
      deal.size.cellLabel(stone),
      strings.elementStoneRemaining(deal.wallStrengthAt(stone)),
    );
    expect(label(before), findsOneWidget);
    final pointer = await trace(tester, deal, path);
    expect(find.text(strings.elementSparkHint), findsNothing);
    await pointer.up();
    await tester.pump();
    expect(find.byKey(const Key('sulfur-sparks')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(label(before), findsOneWidget);
  });

  testWidgets('a free Magician drop leaves four wildcards on plain cells', (
    tester,
  ) async {
    final deal = await open(tester, '125');
    await tester.tapAt(center(tester, deal, deal.size.parseCell('E3')));
    await tester.pumpAndSettle();
    final balls = find.descendant(
      of: find.byKey(const Key('element-board')),
      matching: find.byWidgetPredicate(
        (w) => w is ElementGlyph && w.tile == ElementTile.wild,
      ),
    );
    expect(balls, findsNWidgets(4));
    expect(
      find.ancestor(
        of: balls,
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color == paleGold,
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('backtracking past a wildcard restores its original shape', (
    tester,
  ) async {
    final deal = await open(tester, '045');
    final tap = deal.lesson!;
    expect(deal.inspect(tap)!.kind, ElementMove.transmute);
    final grid = find.byKey(const Key('element-board'));
    final magician = find.descendant(
      of: grid,
      matching: find.byWidgetPredicate(
        (w) => w is ArcanaSymbol && w.card == DisplayCard.magician,
      ),
    );
    expect(magician, findsOneWidget);
    await tester.tapAt(tester.getCenter(magician));
    await tester.pumpAndSettle();
    expect(deal.play(tap), isTrue);
    expect(magician, findsNothing);
    Finder balls() => find.descendant(
      of: grid,
      matching: find.byWidgetPredicate(
        (w) => w is ElementGlyph && w.tile == ElementTile.wild,
      ),
    );
    expect(balls(), findsNWidgets(4));
    final pairs = [
      for (var i = 0; i < deal.board.length; i++)
        if (deal.board[i] == ElementTile.wild)
          for (final prev in deal.size.neighbours(i))
            if (deal.board[prev].pip) [prev, i],
    ];
    final route = pairs.first;
    final pointer = await trace(tester, deal, route);
    final pos = deal.size.cellLabel(route.last);
    expect(
      label(
        strings.labelWithDetail(
          pos,
          strings.elementWildShape(
            elementName(strings, deal.board[route.first]),
          ),
        ),
      ),
      findsOneWidget,
    );
    expect(balls(), findsNWidgets(3));
    await pointer.moveTo(center(tester, deal, route.first));
    await tester.pump();
    expect(
      label(strings.labelWithDetail(pos, strings.elementWild)),
      findsOneWidget,
    );
    expect(balls(), findsNWidgets(4));
    await pointer.moveTo(center(tester, deal, route.last));
    await tester.pump();
    expect(balls(), findsNWidgets(3));
    await pointer.cancel();
    await tester.pump();
    expect(balls(), findsNWidgets(4));
    await tester.tap(find.byTooltip(strings.howToPlay));
    await tester.pumpAndSettle();
    await selectHelpLesson(tester, strings, strings.elementTransmute);
    expect(find.text(strings.elementMagicianHint), findsOneWidget);
    await selectHelpLesson(tester, strings, strings.elementSulfur);
    expect(find.byType(SulfurStages), findsOneWidget);
  });
}
