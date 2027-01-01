import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );

  test('an isolated crystal escalates independently of paid suit clears', () {
    final puzzle = catalog.puzzles[11];
    final deal = ElementDeal(puzzle, refillSeed: 1);
    final at = deal.size.parseCell;
    deal.board.fillRange(0, deal.board.length, ElementTile.water);
    final target = at('A5');
    deal.board[target] = ElementTile.crystal;
    for (final column in ['C', 'D', 'E', 'F']) {
      for (final row in [1, 2]) {
        deal.board[at('$column$row')] = ElementTile.cup;
      }
    }
    for (final (index, column) in ['C', 'D', 'E', 'F'].indexed) {
      expect(deal.play([at('${column}1'), at('${column}2')]), isTrue);
      expect(deal.progress[ElementTile.cup], 2 * (index + 1));
      expect(deal.strandedTurns[target], index + 1);
      expect(deal.shapeRoll.chances, [3, 8, 8, 12][index]);
      expect(deal.localRescue, isNull);
    }
  });

  test('a local card reaches the blocked target despite a distant tap', () {
    final deal = ElementDeal(catalog.puzzles[11], refillSeed: 0);
    final at = deal.size.parseCell;
    deal.board.fillRange(0, deal.board.length, ElementTile.water);
    final target = at('C2');
    deal.board[target] = ElementTile.crystal;
    for (final c in ['F1', 'F2', 'E1', 'E2', 'A1', 'B1']) {
      deal.board[at(c)] = ElementTile.cup;
    }
    deal.board[at('F5')] = ElementTile.wand2;
    expect(deal.play([at('F1'), at('F2')]), isTrue);
    expect(deal.strandedTurns[target], 1);
    expect(deal.localRescue, isNull);
    expect(deal.play([at('A1'), at('B1')]), isTrue);
    expect(deal.shapeRoll.chances, 8);
    final card = deal.localRescue!;
    expect(deal.suppliedCells, contains(card));
    expect(deal.board[at('F5')], ElementTile.wand2);
    expect(deal.inspect([card])!.firstImpact, contains(target));
    expect(deal.strandedTurns, isNot(contains(target)));
    expect(deal.play([card]), isTrue);
    expect(deal.board[target], ElementTile.semi);
    expect(deal.shapeRoll.chances, 3);
  });

  for (final goal in [
    ElementTile.scroll,
    ElementTile.shutter,
    ElementTile.bell,
    ElementTile.stone,
    ElementTile.iron,
    ElementTile.salt,
    ElementTile.phosphorus,
  ]) {
    test(
      'a distant number leaves room for a useful build against ${goal.name}',
      () {
        final stone = goal == ElementTile.stone;
        final puzzle = catalog.puzzles[stone ? 79 : 56];
        final deal = ElementDeal(
          puzzle.withTargets(puzzle.limit, {...puzzle.elements.goals, goal: 3}),
          refillSeed: 0,
        );
        final at = deal.size.parseCell;
        deal.scrolls.clear();
        deal.shutters.clear();
        deal.board.fillRange(0, deal.board.length, ElementTile.water);
        final target = at(stone ? 'G7' : 'B6');
        final slot = at(stone ? 'E7' : 'D6');
        final path = [
          for (var n = 4; n > 0; n--) slot - n * deal.size.columns,
          slot,
        ];
        for (final i in path) {
          deal.board[i] = ElementTile.wand;
        }
        deal.board[slot] = ElementTile.coin;
        deal.board[at('H8')] = ElementTile.cup2;
        deal.board[target] = switch (goal) {
          ElementTile.scroll || ElementTile.shutter => ElementTile.cup,
          ElementTile.salt => ElementTile.crystal,
          _ => goal,
        };
        if (goal == ElementTile.scroll) deal.scrolls.add(target);
        if (goal == ElementTile.shutter) deal.shutters.add(target);
        if (goal == ElementTile.bell) deal.bellMarks[target] = 3;
        final previous = deal.inspect(path.take(2).toList())!;
        final before = List.of(deal.board);
        expect(deal.rescueRefill({slot}, previous), isTrue);
        expect(deal.board[slot], ElementTile.blank);
        expect(deal.board, before..[slot] = ElementTile.blank);
        expect(deal.play(path), isTrue);
        final origin = deal.formedAt!;
        expect(deal.board[origin].rank, 4);
        final shot = deal.inspect([origin])!;
        expect(shot.firstImpact, contains(target));
        expect(deal.play([origin]), isTrue);
      },
    );
  }

  test('a chain reaches the Scroll only when its second card is exposed', () {
    for (final covered in [false, true]) {
      final deal = ElementDeal(catalog.puzzles[56], refillSeed: 0);
      final at = deal.size.parseCell;
      deal.scrolls
        ..clear()
        ..add(at('B6'));
      deal.shutters.clear();
      deal.board.fillRange(0, deal.board.length, ElementTile.water);
      deal.board[at('B6')] = ElementTile.cup;
      deal.board[at('C6')] = ElementTile.coin2;
      deal.board[at('C5')] = ElementTile.cup2;
      if (covered) deal.shutters.add(at('C6'));
      for (final cell in ['D2', 'D3', 'D4', 'D5']) {
        deal.board[at(cell)] = ElementTile.wand;
      }
      final slot = at('D6');
      deal.board[slot] = ElementTile.coin;
      final tap = deal.inspect([at('C5')])!;
      expect(tap.firstImpact, isNot(contains(at('B6'))));
      expect(
        tap.resolutions.any((wave) => wave.vineHits.contains(at('B6'))),
        !covered,
      );
      expect(deal.rescueRefill({slot}, tap), covered);
      expect(deal.board[slot], covered ? ElementTile.blank : ElementTile.coin);
    }
  });

  test('a dropped pip belongs to the player when a pair needs repair', () {
    final deal = ElementDeal(catalog.puzzles[56], refillSeed: 0);
    final at = deal.size.parseCell;
    deal.scrolls.clear();
    deal.shutters.clear();
    deal.board.fillRange(0, deal.board.length, ElementTile.water);
    deal.board[at('D1')] = ElementTile.coin;
    deal.board[at('D2')] = ElementTile.wand;
    deal.board[at('D3')] = ElementTile.wand;
    deal.board[at('C3')] = ElementTile.sword;
    expect(deal.play([at('D2'), at('D3')]), isTrue);
    expect(deal.board[at('D3')], ElementTile.coin);
    expect(deal.board[at('C3')], ElementTile.sword);
    expect(deal.suppliedCells, isNot(contains(at('D3'))));
    expect(
      deal.options().any((action) => !deal.usesOptionalPower(action)),
      isTrue,
    );
  });

  test('only an active Scroll needs a pair when another move exists', () {
    for (final scroll in [true, false]) {
      final deal = ElementDeal(catalog.puzzles[56], refillSeed: 0);
      final at = deal.size.parseCell;
      deal.scrolls.clear();
      deal.shutters.clear();
      deal.board.fillRange(0, deal.board.length, ElementTile.water);
      deal.progress[ElementTile.sulfur] = deal.level.goals[ElementTile.sulfur]!;
      deal.shutters.add(at('B5'));
      deal.scrolls.add(at('A5'));
      final target = at('D4');
      (scroll ? deal.scrolls : deal.shutters).add(target);
      deal.board[target] = ElementTile.coin;
      deal.board[at('D1')] = ElementTile.cup;
      deal.board[at('D2')] = ElementTile.sword;
      deal.board[at('D3')] = ElementTile.sword;
      deal.board[at('H8')] = ElementTile.wand2;
      final path = [at('D2'), at('D3'), target];
      expect(deal.play(path), isTrue);
      expect(deal.board[at('D3')], ElementTile.cup);
      expect(
        (scroll ? deal.halfOpenScrolls : deal.openShutters),
        contains(target),
      );
      if (scroll) {
        expect(deal.inspect(path), isNotNull);
        expect(deal.play(path), isTrue);
        expect(deal.scrolls, isNot(contains(target)));
      } else {
        expect(deal.inspect(path), isNull);
      }
    }
  });

  test('a distant number leaves stalled recovery eligible after the delay', () {
    final puzzle = catalog.puzzles[11];
    final deal = ElementDeal(puzzle, refillSeed: 0);
    final at = deal.size.parseCell;
    deal.moves = puzzle.limit - 6;
    deal.board.fillRange(0, deal.board.length, ElementTile.water);
    deal.board[at('B5')] = ElementTile.crystal;
    deal.board[at('F5')] = ElementTile.wand2;
    final pairs = [
      ['B2', 'B3'],
      ['D2', 'D3'],
      ['F2', 'F3'],
    ];
    for (final pair in pairs) {
      for (final cell in pair) {
        deal.board[at(cell)] = ElementTile.coin;
      }
    }
    for (var turn = 1; turn <= 3; turn++) {
      expect(deal.play(pairs[turn - 1].map(at).toList()), isTrue);
      expect(deal.emergencyCard, isNull);
      if (turn < 3) {
        expect(deal.stalledRescue, isNull);
      } else {
        final roll = deal.shapeRoll;
        expect(roll.square || roll.diamond, isFalse);
        expect(deal.stalledRescue, isNotNull);
        final card = deal.stalledRescue!;
        expect(deal.suppliedCells, contains(card));
        expect(deal.board[card].numbered, isTrue);
        expect(deal.inspect([card]), isNotNull);
      }
    }
  });

  test(
    'an isolated arrival supplies a real tap while a power stays optional',
    () {
      final deal = ElementDeal(catalog.puzzles[56], refillSeed: 0);
      final at = deal.size.parseCell;
      deal.scrolls.clear();
      deal.shutters.clear();
      deal.board.fillRange(0, deal.board.length, ElementTile.water);
      deal.shutters.add(at('B5'));
      deal.scrolls.add(at('A5'));
      deal.board[at('B5')] = ElementTile.coin;
      deal.board[at('A5')] = ElementTile.sword;
      deal.board[at('H8')] = ElementTile.fool;
      deal.board[at('C1')] = ElementTile.cup2;
      expect(deal.play([at('C1')]), isTrue);
      expect(deal.emergencyCard, isNotNull);
      final card = deal.emergencyCard!;
      expect(deal.suppliedCells, contains(card));
      expect(deal.board[card].numbered, isTrue);
      expect(deal.usesOptionalPower(deal.inspect([card])!), isFalse);
      expect(deal.board[at('H8')], ElementTile.fool);
      expect(deal.play([card]), isTrue);
    },
  );
}
