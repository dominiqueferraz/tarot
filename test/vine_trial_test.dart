import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/vine_trial_catalog.dart';

import 'vine_replays.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = vineTrialCatalog(source);
  test('only the two trial deals switch from fences to vines', () {
    final original = PuzzleCatalog.parse(source);
    for (final (i, p) in catalog.puzzles.indexed) {
      final changed = vineReplays.containsKey(p.id);
      expect(p.elements.vines.isNotEmpty, changed);
      expect(
        p.elements.fences,
        changed ? isEmpty : original.puzzles[i].elements.fences,
      );
      expect(original.puzzles[i].elements.vines, isEmpty);
    }
  });
  for (final p in catalog.puzzles.where((p) => p.elements.vines.isNotEmpty)) {
    for (final entry in vineReplays[p.id]!.entries) {
      test('vine trial ${p.id} ${entry.key}', () {
        final deal = ElementDeal(p);
        for (final move in entry.value.split(';')) {
          final path = move.split(' ').map(p.size.parseCell).toList();
          final before = Set.of(deal.vines);
          expect(deal.play(path), isTrue, reason: move);
          final newBranches = deal.vines.difference(before);
          if (before.difference(deal.vines).isNotEmpty) {
            expect(newBranches, isEmpty);
          } else if (newBranches.isNotEmpty) {
            expect(
              deal.size.neighbours(newBranches.single).any(before.contains),
              isTrue,
            );
          }
          if (!deal.finished) expect(deal.options(), isNotEmpty);
        }
        expect(deal.finished, isTrue);
        expect(deal.won, entry.key != 'loss');
        if (entry.key == 'clear') expect(deal.stars, 3);
        if (entry.key == 'last') expect(deal.remaining, 0);
      });
    }
  }
}
