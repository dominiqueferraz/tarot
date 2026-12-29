import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  for (final puzzle in catalog.puzzles.where(
    (p) => p.scene.isWheel && p.elements.opening.contains(ElementTile.wheel),
  )) {
    test('${puzzle.id} offers both rotations and an ordinary stroke', () {
      final opening = ElementDeal(puzzle);
      final choices = opening.options(followOptionalGuide: false);
      final turns = <int>{};
      for (final move in choices.where(
        (m) => m.kind == ElementMove.revolution,
      )) {
        final d = ElementDeal(puzzle);
        expect(d.play(move.path), isTrue);
        turns.add(d.quarterTurns);
      }
      expect(turns, {1, 3});
      expect(
        opening.play(
          choices.firstWhere((m) => m.kind != ElementMove.revolution).path,
        ),
        isTrue,
      );
      expect(opening.quarterTurns, 0);
    });
  }
}
