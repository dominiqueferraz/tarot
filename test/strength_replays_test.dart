import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final puzzles = PuzzleCatalog.parse(source).puzzles;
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
      ('B6 C6', 'C3 D3 E3 F3 G3'),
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
