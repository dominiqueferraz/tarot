import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

class _Seed extends Fake implements Random {
  _Seed(this.value);
  final int value;

  @override
  int nextInt(int max) => value;
}

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );

  List<int> nextMove(ElementDeal deal) =>
      deal.tutorialStep ??
      deal.suggestedStroke?.path ??
      deal.options(traceDepth: 3).first.path;

  test('every unfinished refill offers a move without optional powers', () {
    for (final puzzle in catalog.puzzles) {
      final deal = ElementDeal(puzzle, refillSeed: 101);
      while (!deal.finished) {
        expect(deal.play(nextMove(deal)), isTrue, reason: puzzle.id);
        if (deal.finished) break;
        expect(
          deal
              .options(traceDepth: 2, followOptionalGuide: false)
              .any((action) => !deal.usesOptionalPower(action)),
          isTrue,
          reason: '${puzzle.id} after move ${deal.moves}',
        );
      }
    }
  });

  test('growth leaves a chance to respond after the last hit', () {
    bool hits(ElementStroke action) => action.resolutions.any(
      (wave) => wave.vineHits.isNotEmpty || wave.inkHits.isNotEmpty,
    );
    for (final puzzle in catalog.puzzles) {
      if (puzzle.elements.vines.isEmpty && puzzle.elements.stains.isEmpty) {
        continue;
      }
      for (final seed in [4, 16, 18, 20, 41]) {
        final deal = ElementDeal(puzzle, refillSeed: seed);
        var declined = false;
        while (!deal.finished) {
          final path = nextMove(deal);
          if (hits(deal.inspect(path)!)) {
            declined = false;
          } else if (!declined) {
            declined = deal
                .options(traceDepth: 2, followOptionalGuide: false)
                .any(
                  (move) =>
                      move.path.length == 1 &&
                      deal.board[move.path.first].numbered &&
                      !deal.usesOptionalPower(move) &&
                      hits(move),
                );
          }
          expect(deal.play(path), isTrue);
        }
        if (deal.takenOver) {
          expect(declined, isTrue, reason: '${puzzle.id} seed $seed');
        }
      }
    }
  });

  for (final (number, label, path) in [
    (
      219,
      'F1',
      'C1 D1;E1 E2;E1 E2;E1 E2;D1 E1;D1 E1;E1 F1;G2 G3;D7 E7;D1 D2;D1 E1;C1 D1;C1 D1;C1 D1;C1 D1;A8 B8;B1 B2;B1 C1;B1 B2;A8 B8;A8 B8;G3;F2 G2',
    ),
    (239, 'E4', 'E1 F1;G2 G3;H3 H4;H3 H4;H3 H4;B4 B4;D7 E7;D7 E7;E5 F5'),
    (
      103,
      'H4',
      'B1 C1;E1 E2;E1 E2;E1 E2;F1 F2;F1 G1;H1 H2;H1 H2;F2 G2;F2 G2;F3 G3;H3 H4;A4 A5;G5 H5;F6 G6;G5 H5;F3 G3;G4 H4;F4 G4;H6 H7',
    ),
  ]) {
    test('$number offers a usable numbered response without a trump', () {
      final deal = ElementDeal(catalog.puzzles[number - 1], refillSeed: 0);
      for (final step in path.split(';')) {
        expect(
          deal.play(step.split(' ').map(deal.size.parseCell).toList()),
          isTrue,
        );
      }
      final cell = deal.size.parseCell(label);
      expect(deal.board[cell].numbered, isTrue);
      final action = deal.inspect([cell])!;
      expect(deal.usesOptionalPower(action), isFalse);
      expect(
        action.resolutions.any(
          (w) => w.vineHits.isNotEmpty || w.inkHits.isNotEmpty,
        ),
        isTrue,
      );
      expect(deal.play([cell]), isTrue);
      expect(deal.takenOver, isFalse);
    });
  }

  for (final (number, seed, turn) in [
    (179, 101, 31),
    (188, 101, 23),
    (203, 2, 32),
    (156, 4, 35),
  ]) {
    test('$number can resume and lose after last-resort recovery', () async {
      String? saved;
      Future<void> save(String? value) async {
        saved = value;
      }

      final puzzle = catalog.puzzles[number - 1];
      final active = ActiveDeal(puzzle, save, refillRandom: _Seed(seed));
      final deal = active.elements;
      for (var i = 0; i < turn; i++) {
        final path = nextMove(deal);
        expect(deal.play(path), isTrue);
        active.move(path);
      }
      await active.pending;
      expect(deal.remaining, puzzle.limit - turn);
      expect(deal.finished, isFalse);
      final pair = switch (number) {
        179 => ['E1', 'F1'],
        188 => ['D1', 'E1'],
        _ => null,
      };
      if (pair != null) {
        final path = pair.map(deal.size.parseCell).toList();
        expect(deal.usesOptionalPower(deal.inspect(path)!), isFalse);
      }
      final restored = ActiveDeal.restore(saved!, catalog, number - 1, save)!;
      expect(restored.elements.board, deal.board);
      expect(restored.elements.progress, deal.progress);
      restored.checkpoint();
      await restored.pending;
      final resumed = ActiveDeal.restore(saved!, catalog, number - 1, null)!;
      final replay = resumed.elements;
      while (!replay.finished) {
        final move = replay
            .options(traceDepth: 2, followOptionalGuide: false)
            .firstWhere((action) => !replay.usesOptionalPower(action));
        expect(replay.play(move.path), isTrue);
        expect(deal.play(move.path), isTrue);
        expect(replay.board, deal.board);
        expect(replay.progress, deal.progress);
      }
      expect(replay.remaining, 0);
      expect(replay.won, isFalse);
      expect(replay.takenOver, isFalse);
      resumed.restart();
      expect(resumed.elements.moves, 0);
      expect(resumed.elements.remaining, puzzle.limit);
    });
  }
}
