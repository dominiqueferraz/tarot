import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  for (final puzzle in catalog.puzzles) {
    final trumps = puzzle.elements.opening
        .map((t) => t.popess ? ElementTile.popessRow : t)
        .where(ArcanaReserve.cards.contains)
        .toSet();
    if (trumps.isEmpty || puzzle.compulsoryMoves > 0) continue;
    test('${puzzle.id} allows using and deferring each free opening trump', () {
      final pending = {...trumps};
      for (var seed = 0; seed < 8 && pending.isNotEmpty; seed++) {
        final d = ElementDeal(puzzle, refillSeed: seed);
        final paths = sampleMoves(puzzle, seed);
        final prefix = <List<int>>[];
        for (final step in paths) {
          final choices = d.options(followOptionalGuide: false).toList();
          for (final card in pending.toList()) {
            bool fires(ElementStroke m) {
              if (card == ElementTile.pope) {
                return m.resolutions.any((w) => w.echoOrigin != null);
              }
              if (card == ElementTile.lovers) {
                return m.kind == ElementMove.attract;
              }
              if (card == ElementTile.wheel) {
                return m.kind == ElementMove.revolution;
              }
              final tile = d.board[m.path.first];
              return m.path.length == 1 &&
                  (tile == card ||
                      tile.popess && card == ElementTile.popessRow);
            }

            bool exercise(List<List<int>> setup, List<ElementStroke> options) {
              final use = options.where(fires).firstOrNull;
              final wait = options.where((m) => !fires(m)).firstOrNull;
              if (use == null || wait == null) return false;
              for (final move in [use, wait]) {
                final copy = ElementDeal(puzzle, refillSeed: seed);
                for (final path in [...prefix, ...setup, move.path]) {
                  expect(copy.play(path), isTrue);
                }
                expect(copy.moves, d.moves + setup.length + 1);
              }
              return true;
            }

            if (!exercise([], choices)) {
              if (card != ElementTile.pope) continue;
              var found = false;
              for (final build in choices.where(
                (m) => m.kind == ElementMove.make,
              )) {
                final next = ElementDeal(puzzle, refillSeed: seed);
                for (final path in [...prefix, build.path]) {
                  expect(next.play(path), isTrue);
                }
                if (exercise([
                  build.path,
                ], next.options(followOptionalGuide: false).toList())) {
                  found = true;
                  break;
                }
              }
              if (!found) continue;
            }
            pending.remove(card);
          }
          if (pending.isEmpty) break;
          expect(d.play(step), isTrue);
          prefix.add(step);
        }
      }
      expect(pending, isEmpty);
    });
  }
}
