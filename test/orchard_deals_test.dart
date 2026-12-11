import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'element_play_calibration.dart';
import 'orchard_replays.dart';

void main() {
  final levels = PuzzleCatalog.parse(
    File('assets/puzzles/elements.json').readAsStringSync(),
  ).puzzles;
  ElementDeal deal(int number) => ElementDeal(levels[number - 1]);
  List<int> stroke(ElementDeal d, String route) =>
      route.split(' ').map(d.size.parseCell).toList();
  ElementTile tile(ElementDeal d, String cell) =>
      d.board[d.size.parseCell(cell)];

  test('each orchard has its own shoreline and reproduces its loss on retry', () {
    final masks = <String>{};
    for (final puzzle in levels.skip(75).take(25)) {
      final first = ElementDeal(puzzle), retry = ElementDeal(puzzle);
      final signature =
          '${first.size.rows}x${first.size.columns}:${puzzle.masked.toList()..sort()}';
      expect(masks.add(signature), isTrue, reason: puzzle.id);
      for (final route in orchardReplays[puzzle.id]!['loss']!.split(';')) {
        final path = stroke(first, route);
        expect(first.play(path), isTrue, reason: '${puzzle.id} $route');
        expect(retry.play(path), isTrue);
        expect(retry.board, first.board);
        expect(retry.progress, first.progress);
        expect(retry.fallRows, first.fallRows);
        expect(retry.rooted, first.rooted);
        expect(retry.presses, first.presses);
      }
      expect(retry.won, isFalse);
      expect(retry.remaining, 0);
    }
  });

  test(
    '076 can collect both metals now or wait for the missing Coin corner',
    () {
      final harvest = deal(76), wait = deal(76);
      expect(harvest.play(stroke(harvest, 'C5 D5')), isTrue);
      expect(harvest.progress[ElementTile.copperOre], 2);
      const rectangle = 'A3 C3 C5 A5 A3';
      expect(wait.inspect(stroke(wait, rectangle)), isNull);
      expect(wait.play(stroke(wait, 'E1 F1')), isTrue);
      expect(tile(wait, 'C5'), ElementTile.coin);
      expect(wait.progress[ElementTile.copperOre], isNull);
      expect(
        wait.inspect(stroke(wait, rectangle))?.kind,
        ElementMove.rectangle,
      );
    },
  );

  test('081 restores a rectangle across the nursery beneath a fixed Cup', () {
    final d = deal(81);
    const rectangle = 'B4 E4 E6 B6 B4';
    expect(d.inspect(stroke(d, rectangle)), isNull);
    expect(d.play(stroke(d, 'B5 B6')), isTrue);
    expect(d.rooted, contains(d.size.parseCell('B4')));
    expect(tile(d, 'B6'), ElementTile.cup);
    expect(d.inspect(stroke(d, rectangle))?.kind, ElementMove.rectangle);
  });

  test('086 makes a Six that reaches the far copper and a second card', () {
    final d = deal(86), at = d.size.parseCell;
    expect(d.play(stroke(d, 'A4 A3 B3 C3 C4 B4 B5')), isTrue);
    expect(tile(d, 'B5'), ElementTile.wand6);
    final blast = d.inspect([at('B5')])!;
    expect(blast.firstImpact, containsAll([at('D3'), at('D7')]));
    expect(blast.resolutions.map((wave) => wave.origin), [at('B5'), at('D7')]);
    expect(d.play([at('B5')]), isTrue);
    expect(d.progress[ElementTile.copperOre], 1);
    expect(d.progress[ElementTile.six], 1);
  });

  test('097 keeps average-player clears in Extra Hard range', () {
    final puzzle = levels[96];
    final attempts = [
      for (var seed = 10000; seed < 10256; seed++)
        simulateElementPlayer(
          puzzle,
          seed,
          ElementPlayer.average,
          authoredLimit: puzzle.limit,
        ),
    ];
    final interval = ElementCohort(attempts, puzzle).interval(puzzle.limit);
    expect(interval.$1, lessThanOrEqualTo(.30));
    expect(interval.$2, greaterThanOrEqualTo(.20));
  });

  for (final number in [91, 100]) {
    test('$number offers a near copper harvest or a distant Three chain', () {
      final harvest = deal(number),
          grow = deal(number),
          at = grow.size.parseCell;
      final five = harvest.inspect([at('E4')])!;
      expect(five.firstImpact, contains(at('F4')));
      expect(five.firstImpact, isNot(contains(at('G2'))));
      expect(harvest.play([at('E4')]), isTrue);
      expect(harvest.progress[ElementTile.copperOre], greaterThan(0));
      expect(grow.play([at('D4')]), isTrue);
      expect(tile(grow, 'E4').rank, 6);
      final six = grow.inspect([at('E4')])!;
      expect(six.firstImpact, contains(at('G2')));
      expect(six.firstImpact, isNot(contains(at('F4'))));
      expect(six.resolutions.map((wave) => wave.origin), contains(at('G2')));
      for (final name
          in number == 91
              ? ['keepFive', 'growSix', 'otherFiring']
              : ['harvest', 'grow']) {
        final run = deal(number);
        for (final move in orchardReplays[run.puzzle.id]![name]!.split(';')) {
          expect(run.play(stroke(run, move)), isTrue, reason: '$name $move');
        }
        expect(run.won, isTrue, reason: name);
      }
    });
  }

  test(
    '096 offers the same four Wands to a loose blank or to a fixed press',
    () {
      final d = deal(96), at = d.size.parseCell;
      expect(d.inspect(stroke(d, 'A3 B3 C3 D3 E3'))?.kind, ElementMove.make);
      expect(d.play(stroke(d, 'A3 B3 C3 D3 D4')), isTrue);
      expect(tile(d, 'D4'), ElementTile.wand4);
      expect(d.play(stroke(d, 'D5 D6')), isTrue);
      expect(tile(d, 'D4'), ElementTile.wand4);
      expect(d.presses, contains(at('D4')));
      expect(d.inspect([at('D4')])!.firstImpact, contains(at('F4')));
      expect(d.play([at('D4')]), isTrue);
      expect(d.progress[ElementTile.stone], 1);
      expect(d.progress[ElementTile.four], 1);
      expect(d.presses, isNot(contains(at('D4'))));
    },
  );
}
