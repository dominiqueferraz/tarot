import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'strength_replays.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final puzzles = PuzzleCatalog.parse(source, companions: false).puzzles;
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
      ('B6 C6', 'C3 D3 E3 F3 G3'),
      ('G4 H4', 'G2 G3 G4'),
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

  test('the shorter band on 246 leaves the Seven for later', () {
    final d = ElementDeal(puzzles[245]);
    final short = 'B2 C2 D2 E2 F2'.split(' ').map(d.size.parseCell).toList();
    expect(d.play(short), isTrue);
    expect(d.board[d.size.parseCell('D4')].rank, 7);
    final practice = puzzles[246].elements;
    expect(practice.guide, isEmpty);
    expect(practice.suggestions, isEmpty);
    final span = strengthReplays['247']!['clear']!.split(';').first;
    expect(span.split(' ').length.isEven, isTrue);
  });

  test('the second sword can fall to a different centre', () {
    final d = ElementDeal(puzzles[251]);
    final start = d.size.parseCell('D3');
    final moved = d.size.parseCell('D4');
    expect(d.board[start], ElementTile.strength);
    expect(d.play([moved, d.size.parseCell('E4')]), isTrue);
    expect(d.board[moved], ElementTile.strength);
  });
}
