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

  test(
    '025 offers a blank first and waits two more misses across resume',
    () async {
      const seed = 0;
      final puzzle = catalog.puzzles[24];
      String? saved;
      Future<void> save(String? value) async => saved = value;
      final active = ActiveDeal(puzzle, save, refillRandom: _Seed(seed));
      final deal = active.elements;
      List<int> path(String step) =>
          step.split(' ').map(deal.size.parseCell).toList();
      for (final step in ['E6 D6', 'C4 B4', 'B5 B4']) {
        final stroke = path(step);
        expect(deal.play(stroke), isTrue);
        active.move(stroke);
        expect(deal.stalledRescue, isNull);
        expect(deal.board.any((t) => t.numbered), isFalse);
        if (deal.moves == 2) {
          expect(
            deal.suppliedCells.any((i) => deal.board[i].blankCard),
            isTrue,
          );
        }
      }
      await active.pending;
      final restored = ActiveDeal.restore(saved!, catalog, 24, null)!.elements;
      expect(restored.strandedTurns, deal.strandedTurns);
      expect(restored.shapeRoll.chances, deal.shapeRoll.chances);
      for (final d in [deal, restored]) {
        final stroke = path('B4 C4');
        final preview = d.inspect(stroke)!;
        d.gains(preview);
        expect(d.stalledRescue, isNull);
        expect(d.play(stroke), isTrue);
        expect(d.shapeRoll.square || d.shapeRoll.diamond, isFalse);
        final i = d.stalledRescue!;
        expect(d.suppliedCells, contains(i));
        expect(d.board[i].numbered, isTrue);
        expect(d.inspect([i]), isNotNull);
        expect(d.forcedCards, isEmpty);
        expect(d.shapeSupport, isEmpty);
      }
      expect(restored.board, deal.board);
      final next = [deal.stalledRescue!];
      for (final d in [deal, restored]) {
        expect(d.play(next), isTrue);
        expect(d.stalledRescue, isNull);
      }
      expect(restored.board, deal.board);
      expect(restored.progress, deal.progress);
    },
  );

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

  List<int> independentMove(ElementDeal deal, int? offset) {
    final actions = deal
        .options(traceDepth: 2, followOptionalGuide: false)
        .where((move) => !deal.usesOptionalPower(move));
    if (offset == null) return actions.first.path;
    final choices = actions.toList();
    return choices[(offset + deal.moves) % choices.length].path;
  }

  for (final (number, seed, offset) in [
    (103, 352, 352),
    (219, 3, 3),
    (239, 20, 20),
  ]) {
    test('$number offers a usable numbered response without a trump', () {
      final deal = ElementDeal(catalog.puzzles[number - 1], refillSeed: seed);
      while (!deal.finished && deal.growthResponse == null) {
        expect(deal.play(independentMove(deal, offset)), isTrue);
      }
      expect(deal.finished, isFalse);
      expect(deal.growthResponse, isNotNull);
      final cell = deal.growthResponse!;
      expect(deal.suppliedCells, contains(cell));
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

  for (final (number, seed, setup) in [
    (
      156,
      0,
      [
        'B6 C6 C5',
        'F8 G8',
        'H1 H2',
        'A4 A5',
        'G4 G5 F5',
        'C8 D8',
        'D8 D7 D6',
        'A3',
        'A3',
        'A3',
        'D1',
        'B2',
        'A4',
        'D1',
        'A4',
        'B4 A4 A3',
        'E1',
        'E1',
        'E1',
      ],
    ),
    (
      179,
      14,
      [
        'D6 E6',
        'B1 C1 D1',
        'A7 B7',
        'G7 H7',
        'D1 D2',
        'F2 F3',
        'A5 A6',
        'G6 G7',
        'A6 A7',
      ],
    ),
    (
      188,
      24,
      ['F7 F8', 'F3 F4', 'A6 A7', 'G2 H2', 'H7 H8', 'C7 C8', 'A1 A2', 'A3'],
    ),
    (
      203,
      27,
      [
        'B3 B4 C4',
        'G6 H6',
        'H4 G4 F4',
        'E7 E6 E5',
        'A4 A3 A2',
        'F1 F2',
        'G1',
        'H1 H2',
        'E2 F2',
        'A1 B1',
        'E2',
        'B2 C2',
      ],
    ),
  ]) {
    test('$number can resume and lose after last-resort recovery', () async {
      String? saved;
      Future<void> save(String? value) async {
        saved = value;
      }

      final puzzle = catalog.puzzles[number - 1];
      final active = ActiveDeal(puzzle, save, refillRandom: _Seed(seed));
      final deal = active.elements;
      for (final step in setup) {
        expect(deal.repairedMove, isFalse);
        final path = step.split(' ').map(deal.size.parseCell).toList();
        expect(deal.usesOptionalPower(deal.inspect(path)!), isFalse);
        expect(deal.play(path), isTrue);
        active.move(path);
      }
      await active.pending;
      expect(deal.moves, setup.length);
      expect(deal.repairedMove, isTrue);
      expect(deal.remaining, greaterThan(0));
      expect(deal.finished, isFalse);
      final recovered = independentMove(deal, null);
      expect(recovered.any(deal.suppliedCells.contains), isTrue);
      expect(deal.usesOptionalPower(deal.inspect(recovered)!), isFalse);
      final restored = ActiveDeal.restore(saved!, catalog, number - 1, save)!;
      expect(restored.elements.repairedMove, isTrue);
      expect(restored.elements.strandedTurns, deal.strandedTurns);
      expect(restored.elements.board, deal.board);
      expect(restored.elements.progress, deal.progress);
      restored.checkpoint();
      await restored.pending;
      final resumed = ActiveDeal.restore(saved!, catalog, number - 1, null)!;
      final replay = resumed.elements;
      expect(replay.repairedMove, isTrue);
      expect(replay.suppliedCells, deal.suppliedCells);
      expect(replay.usesOptionalPower(replay.inspect(recovered)!), isFalse);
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
