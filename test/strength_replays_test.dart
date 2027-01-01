import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final puzzles = PuzzleCatalog.parse(source).puzzles;
  for (final puzzle in puzzles.where(
    (p) => p.elements.companion == Companion.lion,
  )) {
    test('${puzzle.id} has a route to the den after each obstacle removal', () {
      final opening = ElementDeal(puzzle);
      final start = opening.animalCell!;
      final den = opening.homeCell!;
      final obstacles = [
        ...opening.shutters,
        for (final (i, t) in opening.board.indexed)
          if (t.fixedObstacle) i,
      ];
      final graph = <int, Set<int>>{};
      for (var mask = 0; mask < 1 << obstacles.length; mask++) {
        final clear = {
          for (final (j, i) in obstacles.indexed)
            if (mask & (1 << j) != 0) i,
        };
        final deal = ElementDeal(puzzle);
        deal.shutters.removeAll(clear);
        for (final (i, t) in deal.board.indexed) {
          if (i != den &&
              !deal.masked.contains(i) &&
              (!t.fixedObstacle || clear.contains(i))) {
            deal.board[i] = ElementTile.wand;
          }
        }
        graph.clear();
        final queue = [start];
        for (var n = 0; n < queue.length; n++) {
          final from = queue[n];
          if (from == den || graph.containsKey(from)) continue;
          deal.animalCell = from;
          deal.board[from] = ElementTile.water;
          final targets = deal.lionLandings;
          deal.board[from] = ElementTile.wand;
          expect(
            targets.intersection(obstacles.toSet().difference(clear)),
            isEmpty,
          );
          graph[from] = targets;
          queue.addAll(targets);
        }
        final reachable = {den};
        while (true) {
          final before = reachable.length;
          reachable.addAll(
            graph.keys.where((i) => graph[i]!.any(reachable.contains)).toList(),
          );
          if (before == reachable.length) break;
        }
        expect(
          reachable,
          containsAll(graph.keys),
          reason: '${puzzle.id} cleared $clear',
        );
      }
    });
    test('${puzzle.id} can still play when no lion jump is open', () {
      for (var seed = 0; seed < 40; seed++) {
        final deal = ElementDeal(puzzle, refillSeed: seed);
        for (final path in sampleMoves(puzzle, seed)) {
          if (!deal.companionHome) {
            for (final cell in deal.lionLandings) {
              expect(
                deal.board[cell].fixedObstacle || deal.covered(cell),
                isFalse,
              );
            }
            if (deal.lionLandings.isEmpty) {
              expect(
                deal.options(),
                isNotEmpty,
                reason: '${puzzle.id} $seed ${deal.moves}',
              );
            }
          }
          expect(deal.play(path), isTrue);
        }
        expect(deal.finished, isTrue);
      }
    });
  }
  test('other moves reopen blocked Lion jumps on 254 and 258', () {
    for (final (level, seed, opening, cell, moves) in [
      (
        254,
        0,
        'F4 G4;F6 F5;E7 F7 F6;C2 B2;E4 F4',
        'F2',
        'F1',
      ),
      (258, 0, 'D6 D5;B4 B5', 'B2', 'C2 C1;F1 F2'),
    ]) {
      final puzzle = puzzles[level - 1];
      final deal = ElementDeal(puzzle, refillSeed: seed);
      for (final path in opening.split(';')) {
        expect(
          deal.play(path.split(' ').map(deal.size.parseCell).toList()),
          isTrue,
        );
      }
      expect(deal.animalCell, deal.size.parseCell(cell));
      expect(deal.lionLandings, isEmpty);
      for (final path in moves.split(';')) {
        expect(
          deal.play(path.split(' ').map(deal.size.parseCell).toList()),
          isTrue,
        );
      }
      expect(deal.lionLandings, isNotEmpty);
      expect(deal.remaining, greaterThan(0));
    }
  });

  for (final puzzle in puzzles.where((p) => p.scene.isStrength)) {
    test('${puzzle.id} resolves Zinc arcs and Elastic pairs on live draws', () {
      final level = puzzle.elements;
      var arc = false, band = false;
      for (var seed = 0; seed < 12; seed++) {
        final d = ElementDeal(puzzle, refillSeed: seed);
        for (final path in sampleMoves(puzzle, seed)) {
          final action = d.inspect(path)!;
          final released = action.kind == ElementMove.elastic;
          arc |= action.resolutions.any((w) => w.zincArcs.isNotEmpty);
          band |= released;
          final pairs = d.progress[ElementTile.elastic] ?? 0;
          expect(d.play(path), isTrue);
          expect(
            d.progress[ElementTile.elastic] ?? 0,
            pairs + (released ? 1 : 0),
          );
        }
        expect(d.finished, isTrue);
        if ((!level.hasZinc || arc) && (!level.hasElastic || band)) break;
      }
      expect(arc, level.hasZinc);
      expect(band, level.hasElastic);
    });
  }

  test('the second Zinc board offers two ways to align different spans', () {
    final p = puzzles[242];
    for (final (trace, span) in [
      ('D1 E1 E4 D4 D1', 'E1 F1 G1 H1'),
      ('G2 H2', 'C2 D2 E2 F2 G2 H2'),
    ]) {
      final d = ElementDeal(p);
      List<int> path(String cells) =>
          cells.split(' ').map(d.size.parseCell).toList();
      final stroke = d.inspect(path(trace))!;
      expect(
        stroke.resolutions.expand((w) => w.zincArcs),
        contains(equals(path(span))),
      );
    }
  });

  test('the shorter band on 249 leaves the Seven for later', () {
    final d = ElementDeal(puzzles[248]);
    d.board[d.size.parseCell('D4')] = ElementTile.cup7;
    final short = 'B2 C2 D2 E2 F2'.split(' ').map(d.size.parseCell).toList();
    expect(d.play(short), isTrue);
    expect(d.board[d.size.parseCell('D4')].rank, 7);
    final practice = puzzles[249].elements;
    expect(practice.guide, isEmpty);
    expect(practice.suggestions, isEmpty);
    final next = ElementDeal(puzzles[249]);
    expect(
      next
          .options(traceDepth: 8)
          .any((m) => m.kind == ElementMove.elastic && m.path.length.isEven),
      isTrue,
    );
  });

  test('the second sword can fall to a different centre', () {
    final d = ElementDeal(puzzles[254]);
    final start = d.size.parseCell('D4');
    final moved = d.size.parseCell('D5');
    expect(d.board[start], ElementTile.strength);
    d.board[moved] = d.board[d.size.parseCell('E5')] = ElementTile.cup;
    expect(d.play([moved, d.size.parseCell('E5')]), isTrue);
    expect(d.board[moved], ElementTile.strength);
  });
}
