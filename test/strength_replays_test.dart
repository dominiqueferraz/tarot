import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'strength_replays.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final puzzles = PuzzleCatalog.parse(source).puzzles;
  for (final entry in strengthReplays.entries) {
    final puzzle = puzzles.singleWhere((p) => p.id == entry.key);
    test('${entry.key} has independent clears and practises its mechanics', () {
      final runs = entry.value;
      expect({
        runs['clear'],
        runs['alternate'],
        runs['recovery'],
      }, hasLength(3));
      final powers = <bool>{};
      final builds = <int>{};
      final level = puzzle.elements;
      var guided = 0, arc = false, band = false;
      for (final route in runs.entries) {
        if (route.key == 'loss') continue;
        final d = ElementDeal(puzzle);
        var follows = true, whirlwind = false;
        for (final step in route.value.split(';')) {
          final path = step.split(' ').map(d.size.parseCell).toList();
          if (d.moves < level.guide.length) {
            follows &= listEquals(level.guide[d.moves], path);
          }
          final action = d.inspect(path)!;
          if (action.kind == ElementMove.make ||
              action.kind == ElementMove.crackFire) {
            builds.add(path.length - 1);
          }
          arc |= action.resolutions.any((w) => w.zincArcs.isNotEmpty);
          band |= action.kind == ElementMove.elastic;
          whirlwind |= action.kind == ElementMove.whirlwind;
          expect(d.play(path), isTrue, reason: step);
        }
        expect(d.won, isTrue, reason: route.key);
        if (follows) guided++;
        powers.add(whirlwind);
      }
      if (level.guide.isNotEmpty) expect(guided, greaterThanOrEqualTo(2));
      if (level.hasZinc) expect(arc, isTrue);
      if (level.hasElastic) expect(band, isTrue);
      if (level.opening.contains(ElementTile.strength)) {
        expect(powers, containsAll([true, false]));
      }
      for (final goal in level.goals.keys.where((t) => t.numbered)) {
        expect(builds, contains(goal.rank));
      }
    });
  }

  test('the second Zinc board offers two ways to align different spans', () {
    final p = puzzles[242];
    for (final (trace, span) in [
      ('C3', 'C3 D3 E3 F3 G3'),
      ('H2 H3 H4 G4', 'C2 D2 E2 F2 G2'),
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
