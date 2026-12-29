import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'companion_replays.dart';
import 'element_replays.dart';

void main() {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;

  test('every current route finishes with its recorded outcome', () {
    expect(elementReplays.keys, unorderedEquals(puzzles.map((p) => p.id)));
    expect(
      companionReplays.keys,
      unorderedEquals(
        puzzles.where((p) => p.elements.hasCompanion).map((p) => p.id),
      ),
    );
    for (final puzzle in puzzles) {
      final routes = elementReplays[puzzle.id]!;
      expect(routes, contains('clear'), reason: puzzle.id);
      final escorts = companionReplays[puzzle.id] ?? const <String>[];
      if (puzzle.elements.hasCompanion) {
        expect(escorts, isNotEmpty, reason: puzzle.id);
      }
      for (final (name, route) in [
        for (final entry in routes.entries) (entry.key, entry.value),
        for (final (i, steps) in escorts.indexed) ('escort $i', steps),
      ]) {
        final deal = ElementDeal(puzzle);
        final label = '${puzzle.id} $name';
        for (final step in route.split(';')) {
          final path = step.split(' ').map(deal.size.parseCell).toList();
          expect(deal.finished, isFalse, reason: '$label before $step');
          expect(deal.play(path), isTrue, reason: '$label at $step');
        }
        expect(deal.finished, isTrue, reason: label);
        expect(deal.won, name != 'loss', reason: label);
      }
    }
  });
}
