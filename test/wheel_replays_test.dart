import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'wheel_replays.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
    companions: false,
  );
  for (final entry in wheelReplays.entries) {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == entry.key);
    test(
      '${entry.key} offers independent wins and all opening power choices',
      () {
        final runs = entry.value;
        expect({
          runs['clear'],
          runs['alternate'],
          runs['recovery'],
        }, hasLength(3));
        final turns = <int>{};
        final ranks = <int>{};
        final guides = puzzle.elements.guide;
        var guided = 0;
        for (final route in runs.entries) {
          if (route.key == 'loss') continue;
          final d = ElementDeal(puzzle);
          var follows = true;
          for (final step in route.value.split(';')) {
            final path = step.split(' ').map(d.size.parseCell).toList();
            if (d.moves < guides.length) {
              follows &= listEquals(guides[d.moves], path);
            }
            final stroke = d.inspect(path)!;
            if (stroke.kind == ElementMove.make) ranks.add(path.length - 1);
            expect(d.play(path), isTrue, reason: step);
          }
          expect(d.won, isTrue);
          if (follows) guided++;
          turns.add(d.quarterTurns);
        }
        if (puzzle.elements.opening.contains(ElementTile.wheel)) {
          expect(turns, containsAll([0, 1, 3]));
        }
        for (final t in puzzle.elements.goals.keys.where((t) => t.numbered)) {
          expect(ranks, contains(t.rank));
        }
        if (guides.isNotEmpty) expect(guided, greaterThanOrEqualTo(2));
      },
    );
  }
}
