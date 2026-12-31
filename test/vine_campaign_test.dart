import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'mechanic_usage.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  final deals = catalog.puzzles.where((p) => p.elements.vines.isNotEmpty);
  test('Vines have matching goals and fences are retired', () {
    for (final puzzle in catalog.puzzles) {
      expect(puzzle.elements.fences, isEmpty);
      expect(puzzle.elements.goals, isNot(contains(ElementTile.fence)));
    }
    for (final p in deals) {
      expect(p.elements.goals[ElementTile.vine], p.elements.vines.length);
    }
  });

  test('a vine needs its own playable card', () {
    final data = jsonDecode(source);
    final board = data['puzzles'][91];
    final vines = board['vines'] as List;
    board['board'][1] = 'SC=CSSCW';
    vines[0] = 'C2';
    final level = PuzzleCatalog.parse(jsonEncode(data)).puzzles[91].elements;
    expect(level.presses.intersection(level.vines), hasLength(1));
    for (final invalid in [vines.last, 'A1']) {
      vines[0] = invalid;
      expect(
        () => PuzzleCatalog.parse(jsonEncode(data)),
        throwsFormatException,
        reason: invalid,
      );
    }
  });

  for (final p in deals) {
    test('${p.id} tracks cuts and growth through sampled play', () {
      final usage = MechanicUsage();
      for (var seed = 0; seed < 12 && !usage.used.contains('vine'); seed++) {
        final d = ElementDeal(p, refillSeed: seed);
        for (final path in sampleMoves(p, seed)) {
          final before = Set.of(d.vines);
          final action = d.inspect(path)!;
          usage.before(d, action);
          final ink = Set.of(d.stains);
          final lead = d.progress[ElementTile.lead] ?? 0;
          expect(d.play(path), isTrue, reason: path.toString());
          usage.after(d, ink, lead);
          final growth = d.vines.difference(before);
          if (before.difference(d.vines).isNotEmpty) {
            expect(growth, isEmpty);
          } else if (growth.isNotEmpty) {
            expect(
              d.size.neighbours(growth.single).any(before.contains),
              isTrue,
            );
          }
          for (final cell in d.vines.intersection(d.stains)) {
            expect(d.inspect([cell]), isNull);
          }
          if (!d.finished) {
            final options = d.options(traceDepth: 2);
            expect(options, isNotEmpty);
            expect(
              options.every(
                (option) =>
                    !option.path.any(d.vines.contains) ||
                    d.endsOnElement(option.path) &&
                        d.inspect(option.path) != null,
              ),
              isTrue,
            );
          }
        }
        expect(d.finished, isTrue);
      }
      expect(usage.used, contains('vine'));
    });
  }
}
