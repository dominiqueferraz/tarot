import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/deal_score.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/stroke.dart';

import 'element_replays.dart';

void main() {
  test('stars scale the entire score before rounding once', () {
    final score = DealScore()..record(enclosed: 1, traced: 4, waves: 2);
    int total(int stars) => score.total(stars: stars, movesLeft: 2);
    expect(total(3), 2100);
    expect(total(2), 1260);
    expect(total(1), 630);
    expect(total(0), 0);
    score.record(enclosed: 2);
    expect(total(1), 638);
  });

  test('only the best of each bonus counts, capped at 300 each', () {
    final score = DealScore();
    int total() => score.total(stars: 3, movesLeft: 10);
    score.record(traced: 3, waves: 1);
    expect(total(), 2750);
    score.record(enclosed: 4, waves: 4);
    score.record(traced: 6);
    score.record(traced: 6, waves: 2);
    expect(total(), 3225);
    score.record(enclosed: 16, waves: 12);
    score.record(traced: 12);
    expect(total(), 3650);
    expect(score.total(stars: 0, movesLeft: 0), 0);
  });

  test('interior excludes outline cells and supports expanded paths', () {
    const size = BoardSize(6, 6);
    int count(String route) => DealScore.enclosedCells(
      size,
      route.split(' ').map(size.parseCell).toList(),
    );
    expect(count('A1 A2 B2 B1 A1'), 0);
    expect(count('A1 A2 A3 A4 D4 D1 A1'), 4);
    expect(count('C1 E3 C5 A3 C1'), 5);
  });

  test('a five-wave finale leaves the best three-wave bonus intact', () {
    final catalog = PuzzleCatalog.parse(
      File('assets/puzzles/elements.json').readAsStringSync(),
    );
    final deal = ElementDeal(catalog.puzzles[4]);
    var waves = 0;
    for (final route in elementReplays['005']!['clear']!.split(';')) {
      final path = route.split(' ').map(deal.size.parseCell).toList();
      final count = deal.inspect(path)!.resolutions.length;
      if (count > waves) waves = count;
      expect(deal.play(path), isTrue);
    }
    expect(waves, 3);
    expect(deal.points, 3250 + 200 + 150);
    expect(deal.finishCascade()!.resolutions, hasLength(5));
    expect(deal.points, 3600);
  });

  test(
    'Lamplighter recovers bonuses from saved moves and clears them on retry',
    () async {
      final catalog = PuzzleCatalog.parse(
        File('assets/puzzles/elements.json').readAsStringSync(),
      );
      final puzzle = catalog.puzzles[1];
      String? saved;
      final active = ActiveDeal(puzzle, (value) async {
        saved = value;
      });
      final moves = elementReplays['002']!['clear']!
          .split(';')
          .map((r) => r.split(' ').map(puzzle.size.parseCell).toList())
          .toList();
      for (final path in moves.take(8)) {
        expect(active.elements.play(path), isTrue);
        active.move(path);
      }
      await active.pending;
      final resumed = ActiveDeal.restore(saved!, catalog, 1, null)!;
      for (final path in moves.skip(8)) {
        expect(resumed.elements.play(path), isTrue);
      }
      expect(resumed.elements.points, 3100);
      resumed.restart();
      for (final route in elementReplays['002']!['alternate']!.split(';')) {
        expect(
          resumed.elements.play(
            route.split(' ').map(puzzle.size.parseCell).toList(),
          ),
          isTrue,
        );
      }
      expect(resumed.elements.points, 2950 + 25 + 50);
    },
  );
}
