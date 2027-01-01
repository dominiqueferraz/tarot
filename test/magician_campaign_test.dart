import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'element_replays.dart';
import 'reserve_stock.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File('assets/puzzles/elements.json').readAsStringSync(),
  );

  test('each stamped blank has a distinct catalog symbol', () {
    for (final tile in ElementTile.values.where((tile) => tile.stamped)) {
      expect(ElementTile.read(tile.symbol), tile);
    }
  });

  test('Type Foundry offers a matching Three and rejects other suits', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '039');
    final deal = ElementDeal(puzzle);
    final path = deal.level.suggestions.single;
    final stamp = deal.size.parseCell('B2');
    expect(path.last, stamp);
    expect(deal.board[stamp], ElementTile.stampedWand);
    expect(deal.inspect(path)!.kind, ElementMove.make);
    expect(deal.lesson, isNull);
    expect(deal.play(path), isTrue);
    expect(deal.board[stamp], ElementTile.wand3);

    final wild = ElementDeal(puzzle);
    wild.board[path[1]] = ElementTile.wild;
    expect(wild.inspect(path)!.kind, ElementMove.make);
    wild.board[stamp] = ElementTile.stampedCup;
    expect(wild.inspect(path), isNull);
    expect(
      wild.cardDestinations(path.take(3).toList()),
      isNot(contains(stamp)),
    );
    for (final option in wild.options().where((s) => s.path.last == stamp)) {
      expect(option.kind, ElementMove.make);
      expect(
        option.path.take(option.path.length - 1).map((i) => wild.board[i]),
        everyElement(isIn([ElementTile.cup, ElementTile.wild])),
      );
    }
  });

  test('shapes leave stamps blank and only matching blasts fill them', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '039');
    final at = puzzle.size.parseCell;
    final stamp = at('B2');
    final rectangle = 'A1 B1 B3 A3 A1'.split(' ').map(at).toList();
    for (final suit in ElementTile.values.where((t) => t.pip)) {
      final deal = ElementDeal(puzzle);
      for (final cell in rectangle) {
        deal.board[cell] = suit;
      }
      final expected = suit == ElementTile.wand ? ElementTile.wand2 : null;
      expect(
        deal.inspect(rectangle)!.resolutions.first.absorbed[stamp],
        isNull,
      );
      deal.board[at('A3')] = suit.filledCard(3);
      expect(
        deal.inspect([at('A3')])!.resolutions.first.absorbed[stamp],
        expected,
      );
    }
  });

  test('City Gate burns only the original Sulfur during the lesson', () {
    final deal = ElementDeal(catalog.puzzles.singleWhere((p) => p.id == '026'));
    final at = deal.size.parseCell;
    final original = {'F5'}.map(at).toSet();
    for (final path in deal.level.guide) {
      final stroke = deal.inspect(path)!;
      if (deal.moves == 1) {
        expect(stroke.kind, ElementMove.spark);
        expect(stroke.cells, {'C4', 'D4', 'C5', 'E4'}.map(at).toSet());
      }
      expect(stroke.burnouts, deal.moves == 3 ? original : isEmpty);
      expect(deal.play(path, showSpread: true), isTrue);
      expect(deal.progress[ElementTile.sulfur], deal.moves == 1 ? 2 : 4);
    }
    expect(deal.shutters, isEmpty);
    expect(deal.board[at('E4')], ElementTile.coin);
    expect(deal.board[at('F1')], ElementTile.sulfur);
  });

  test('City Gate refills supply fresh elements throughout every route', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '026');
    for (final route in elementReplays['026']!.values.toSet()) {
      final deal = ElementDeal(puzzle);
      void check(List<ElementTile> board, Map<int, int> falls) {
        for (final fall in falls.entries) {
          final cell = fall.key;
          if (fall.value <= deal.size.rowOf(cell)) continue;
          final tile = board[cell];
          if (tile.element) {
            expect(
              tile,
              tile.base,
              reason: 'Move ${deal.moves} at ${deal.size.cellLabel(cell)}',
            );
          }
        }
      }

      for (final step in route.split(';')) {
        final path = step.split(' ').map(deal.size.parseCell).toList();
        for (final wave in deal.inspect(path)!.resolutions) {
          if (wave.refillBefore case final refill?) {
            check(refill.board, refill.falls);
          }
        }
        expect(deal.play(path), isTrue);
        check(deal.board, deal.fallRows);
      }
    }
  });

  test(
    'winning workshop reprises use the earlier cards, shapes and traces',
    () {
      final moves = <ElementMove>{};
      final ranks = <int>{};
      for (final puzzle in catalog.puzzles.skip(24).take(26)) {
        for (var seed = 0; seed < 8; seed++) {
          final paths = sampleMoves(puzzle, seed);
          final deal = ElementDeal(puzzle, refillSeed: seed);
          final played = <ElementMove>{};
          final fired = <int>{};
          for (final path in paths) {
            final stroke = deal.inspect(path)!;
            played.add(stroke.kind);
            if (stroke.kind == ElementMove.tap) {
              fired.add(deal.board[path.first].rank);
            }
            if (stroke.kind == ElementMove.spark) {
              expect(stroke.cells, containsAll(stroke.path));
            }
            if (stroke.isShape) {
              final inside = deal.outlines
                  .firstWhere((o) => o.path.toSet().containsAll(stroke.path))
                  .inside;
              final mark = deal.inheritedTile(path, path.first);
              for (final i in stroke.cells) {
                final tile = deal.board[i];
                expect(
                  inside.contains(i) ||
                      mark.tracesWith(tile) ||
                      tile.cardSuit == mark ||
                      stroke.resolutions.first.spellPaths.any((ray) => ray.$2.contains(i)) ||
                      tile.isWildcard && path.contains(i) ||
                      stroke.kind == ElementMove.diamond && tile.traceableElement,
                  isTrue,
                  reason: '${puzzle.id} ${stroke.kind} $mark at ${deal.size.cellLabel(i)} $tile',
                );
              }
            }
            expect(deal.play(path), isTrue);
          }
          if (deal.won) {
            moves.addAll(played);
            ranks.addAll(fired);
          }
        }
      }
      expect(moves, containsAll([
        ElementMove.make, ElementMove.tap, ElementMove.trace,
        ElementMove.spark, ElementMove.diamond, ElementMove.rectangle,
      ]));
      expect(ranks, containsAll([4, 5]));
    },
  );

  test('workshop refills do not deal powers', () {
    for (final p in catalog.puzzles.skip(24).take(26)) {
      final deal = ElementDeal(p, refillSeed: 0);
      for (final path in sampleMoves(p, 0)) {
        final before = deal.board.where((t) => t.trump).toList();
        expect(deal.play(path), isTrue, reason: p.id);
        for (final t in deal.board.where((t) => t.trump)) {
          expect(before.remove(t), isTrue, reason: p.id);
        }
      }
    }
  });

  test('029 introduces all three wall strengths', () {
    final deal = ElementDeal(catalog.puzzles.singleWhere((p) => p.id == '029'));
    final at = deal.size.parseCell;
    expect(deal.level.goals[ElementTile.stone], 6);
    expect(deal.level.tuning.reserve[ElementTile.stone], hasLength(3));
    expect([
      for (final i in deal.board.asMap().keys)
        if (deal.board[i] == ElementTile.stone) deal.wallStrengthAt(i),
    ], unorderedEquals([1, 2, 3]));
    expect(deal.play([at('A3'), at('A2'), at('B2')]), isTrue);
    expect(deal.wallStrengthAt(at('B2')), 1);
    expect(deal.progress[ElementTile.stone] ?? 0, 0);
    expect(deal.play([at('F5'), at('F6'), at('E6')]), isTrue);
    expect(deal.progress[ElementTile.stone], 1);
  });

  test('a remaining wall keeps each Stone workshop deal open', () {
    for (final puzzle in catalog.puzzles.skip(24).take(26)) {
      final goal = puzzle.elements.goals[ElementTile.stone];
      if (goal == null) continue;
      final deal = ElementDeal(puzzle);
      deal.progress.addAll(deal.level.goals);
      deal.progress[ElementTile.stone] = goal - 1;
      expect(deal.won, isFalse, reason: puzzle.id);
      expect(
        deal.outstanding,
        deal.level.hasCompanion ? 2 : 1,
        reason: puzzle.id,
      );
    }
  });

  test('a reserve Magician leads to a clear using a wildcard', () {
    final puzzle = catalog.puzzles[45];
    for (var seed = 0; seed < 40; seed++) {
      final deal = ElementDeal(puzzle);
      final reserve = stockedReserve(ElementTile.magician, seed);
      final cell = reserve.placeRandomly(deal, ElementTile.magician)!;
      expect(deal.play([cell]), isTrue);
      expect(deal.board, isNot(contains(ElementTile.magician)));
      var usedBall = false;
      playBlind(
        puzzle,
        BlindPlayer(Persona.expert, seed),
        startingDeal: deal,
        onTurn: (view, stroke, _, _) {
          usedBall |= stroke.path.any((c) => view.board[c] == Tile.wild);
        },
      );
      if (deal.won && usedBall) return;
    }
    fail('No winning wildcard trace after reserve placement on 046');
  });
}
