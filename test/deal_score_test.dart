import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/deal_score.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/stroke.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';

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

  test('a four-wave finale leaves the best two-wave bonus intact', () {
    final catalog = PuzzleCatalog.parse(
      File('assets/puzzles/elements.json').readAsStringSync(),
    );
    final deal = ElementDeal(catalog.puzzles[5]);
    final at = deal.size.parseCell;
    deal.board[at('A1')] = ElementTile.wand2;
    deal.board[at('B1')] = ElementTile.cup2;
    expect(deal.inspect([at('A1')])!.resolutions, hasLength(2));
    expect(deal.play([at('A1')]), isTrue);
    deal.progress.addAll(deal.level.goals);
    deal.moves = deal.puzzle.limit;
    for (final label in ['A1', 'C1', 'F2', 'G5']) {
      deal.board[at(label)] = ElementTile.cup2;
    }
    expect(deal.points, 548);
    expect(deal.finishCascade()!.resolutions, hasLength(4));
    expect(deal.points, 548);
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
      final wins = <({List<List<int>> moves, int points})>[];
      for (var seed = 0; seed < 32 && wins.length < 2; seed++) {
        final deal = ElementDeal(puzzle);
        final moves = <List<int>>[];
        playBlind(
          puzzle,
          BlindPlayer(Persona.average, seed),
          startingDeal: deal,
          recordChoices: false,
          onTurn: (_, stroke, _, _) => moves.add(stroke.path),
        );
        if (deal.won &&
            moves.length > 8 &&
            wins.every((win) => win.points != deal.points)) {
          wins.add((moves: moves, points: deal.points));
        }
      }
      expect(wins, hasLength(2));
      for (final path in wins.first.moves.take(8)) {
        expect(active.elements.play(path), isTrue);
        active.move(path);
      }
      await active.pending;
      final resumed = ActiveDeal.restore(saved!, catalog, 1, null)!;
      for (final path in wins.first.moves.skip(8)) {
        expect(resumed.elements.play(path), isTrue);
      }
      expect(resumed.elements.points, wins.first.points);
      resumed.restart();
      for (final path in wins.last.moves) {
        expect(resumed.elements.play(path), isTrue);
      }
      expect(resumed.elements.points, wins.last.points);
    },
  );
}
