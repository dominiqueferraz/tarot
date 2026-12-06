import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'bridge_replays.dart';
import 'element_campaign_probe.dart';

void main() {
  final levels = PuzzleCatalog.parse(
    File('assets/puzzles/elements.json').readAsStringSync(),
  ).puzzles;

  test('the gatehouse opens a free-play rectangle across the grille', () {
    final deal = ElementDeal(levels[100]), at = deal.size.parseCell;
    final rectangle = 'B4 F4 F6 B6 B4'.split(' ').map(at).toList();
    expect(deal.inspect(rectangle), isNull);
    expect(deal.play(deal.lesson!), isTrue);
    expect(deal.board[at('D4')].hits, 1);
    expect(deal.board[at('D4')].isIron, isTrue);
    expect(deal.inspect(rectangle), isNull);
    expect(deal.play(deal.lesson!), isTrue);
    expect(deal.lesson, isNull);
    expect(deal.progress[ElementTile.iron], 1);
    expect(deal.board[at('D3')].isIron, isTrue);
    expect(deal.board[at('D5')].isIron, isTrue);
    expect(deal.inspect(rectangle)?.kind, ElementMove.rectangle);
    expect(deal.play(rectangle), isTrue);
  });

  test('each bridge stop has a distinct shore and introduces its pieces on time', () {
    final masks = <String>{};
    for (final puzzle in levels) {
      final number = int.parse(puzzle.id);
      final level = puzzle.elements!;
      if (number < 101) {
        expect(level.ironCells, isEmpty, reason: puzzle.id);
      }
      if (number < 111) {
        expect(
          level.opening,
          isNot(contains(ElementTile.emperor)),
          reason: puzzle.id,
        );
        expect(level.emperorArrival, 0, reason: puzzle.id);
      }
      if (number < 101 || number > 120) continue;
      expect(level.ironCells, isNotEmpty);
      for (final cell in level.ironCells) {
        expect(
          puzzle.size.neighbours(cell).any(level.ironCells.contains),
          isTrue,
          reason: puzzle.id,
        );
      }
      final mask =
          '${puzzle.size.rows}x${puzzle.size.columns}:${puzzle.masked.toList()..sort()}';
      expect(masks.add(mask), isTrue, reason: puzzle.id);
      expect(puzzle.awardsEmperor, number == 111);
    }
    expect(masks.length, 20);
  });

  test('111 can call Order immediately, delay it, or clear without it', () {
    final puzzle = levels[110];
    List<int> firings(String key) {
      final deal = ElementDeal(puzzle), turns = <int>[];
      for (final step in bridgeReplays['111']![key]!.split(';')) {
        final path = step.split(' ').map(puzzle.size.parseCell).toList();
        if (deal.inspect(path)!.kind == ElementMove.order) {
          turns.add(deal.moves + 1);
        }
        expect(deal.play(path), isTrue);
      }
      expect(deal.won, isTrue);
      return turns;
    }

    expect(firings('withEmperor').first, 1);
    expect(firings('otherFiring').first, greaterThan(1));
    expect(firings('withoutEmperor'), isEmpty);
  });

  for (final puzzle
      in levels
          .skip(100)
          .take(20)
          .where((p) => p.difficulty == PuzzleDifficulty.superHard)) {
    test('${puzzle.id} resists firing the highest-scoring move each time', () {
      expect(clearsByImmediateScore(puzzle), isFalse);
      final wins = List.generate(
        128,
        (seed) => clearsByImmediateScore(puzzle, tieBreaker: Random(seed)),
      ).where((won) => won).length;
      expect(wins / 128, lessThanOrEqualTo(.30));
    });
  }
}
