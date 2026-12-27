import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'companion_replays.dart';
import 'element_replays.dart';
import 'mechanic_usage.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  final deals = catalog.puzzles.where((p) => p.elements.vines.isNotEmpty);
  test('every former fence deal now uses vines, including the goals', () {
    final former = jsonDecode(source)['savedDealOverrides']['70'] as Map;
    expect(
      deals.map((p) => p.id),
      unorderedEquals([...former.keys, '243', '249', '253', '259']),
    );
    for (final puzzle in catalog.puzzles) {
      expect(puzzle.elements.fences, isEmpty);
      expect(puzzle.elements.goals, isNot(contains(ElementTile.fence)));
    }
    for (final p in deals.where((p) => former.containsKey(p.id))) {
      final old = catalog.savedDealPuzzle(p, 70);
      expect(old.elements.fences, isNotEmpty);
      expect(old.elements.vines, isEmpty);
      expect(
        p.elements.goals[ElementTile.vine],
        old.elements.goals[ElementTile.fence],
      );
    }
  });

  test('a vine needs its own playable card', () {
    final data = jsonDecode(source);
    final board = data['puzzles'][84];
    final vines = board['vines'] as List;
    for (final invalid in [vines.last, 'A1', 'B3']) {
      vines[0] = invalid;
      expect(
        () => PuzzleCatalog.parse(jsonEncode(data)),
        throwsFormatException,
        reason: invalid,
      );
    }
  });

  for (final p in deals) {
    test('${p.id} cuts vines on the winning route and can keep playing', () {
      final d = ElementDeal(p);
      final usage = MechanicUsage();
      final route =
          companionReplays[p.id]?.first ?? elementReplays[p.id]!['clear']!;
      for (final move in route.split(';')) {
        final path = move.split(' ').map(p.size.parseCell).toList();
        final before = Set.of(d.vines);
        final action = d.inspect(path)!;
        usage.before(d, action);
        final ink = Set.of(d.stains);
        final lead = d.progress[ElementTile.lead] ?? 0;
        expect(d.play(path), isTrue, reason: move);
        usage.after(d, ink, lead);
        final growth = d.vines.difference(before);
        if (before.difference(d.vines).isNotEmpty) {
          expect(growth, isEmpty);
        } else if (growth.isNotEmpty) {
          expect(d.size.neighbours(growth.single).any(before.contains), isTrue);
        }
        expect(d.vines.intersection(d.stains), isEmpty);
        if (!d.finished) {
          final options = d.options(traceDepth: 2);
          expect(options, isNotEmpty);
          expect(
            options.every((option) => !option.path.any(d.vines.contains)),
            isTrue,
          );
        }
      }
      expect(usage.used, contains('vine'));
      expect(d.stars, 3);
    });
  }
}
