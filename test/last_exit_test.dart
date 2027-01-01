import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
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
  test('the recovery ceiling follows every rank debut', () {
    final debuts = File('docs/levels/ranks.csv')
        .readAsLinesSync()
        .skip(1)
        .map((line) => line.split(',').map(int.parse).toList());
    for (final puzzle in catalog.puzzles) {
      final unlocked = debuts.where(
        (entry) => entry.last <= int.parse(puzzle.id),
      );
      expect(
        ElementDeal(puzzle).dropRank,
        unlocked.lastOrNull?.first ?? 0,
        reason: puzzle.id,
      );
    }
  });

  test('emergency and growth cards can reach every unlocked rank', () {
    final puzzle = catalog.puzzles[208];
    final unlocked = [for (var r = 2; r <= puzzle.dropRank; r++) r];
    final supply = RankSupply(unlocked);
    final samples = <int, int>{};
    for (var seed = 0; seed < 512 && samples.length < unlocked.length; seed++) {
      final order = supply.recoveryOrder(seed, 1).toList();
      expect(order, unorderedEquals(unlocked));
      samples.putIfAbsent(order.first, () => seed);
    }
    expect(samples.keys, unorderedEquals(unlocked));
    for (final entry in samples.entries) {
      for (final growth in [false, true]) {
        final deal = ElementDeal(puzzle, refillSeed: entry.value);
        final at = deal.size.parseCell;
        deal.stains.clear();
        deal.board.fillRange(0, deal.board.length, ElementTile.water);
        final diagonal = [3, 6, 9].contains(entry.key);
        deal.board[at('C1')] = diagonal ? ElementTile.cup2 : ElementTile.cup3;
        if (growth) {
          for (final name
              in diagonal
                  ? ['A1', 'A2', 'B2', 'D2']
                  : ['A1', 'A2', 'B1', 'C2', 'D1']) {
            final cell = at(name);
            deal.stains.add(cell);
            deal.board[cell] = ElementTile.wand;
          }
        }
        final path = [at('C1')];
        final ready = deal.prepareMove(path)!;
        expect(deal.inspect(path), isNotNull);
        expect(deal.playPrepared(ready), isTrue);
        final card = (growth ? deal.growthResponse : deal.emergencyCard)!;
        final tap = deal.inspect([card])!;
        expect(deal.usesOptionalPower(tap), isFalse);
        if (growth) {
          expect(
            tap.resolutions.any((wave) => wave.inkHits.isNotEmpty),
            isTrue,
          );
        }
        expect(deal.board[card].rank, entry.key);
      }
    }
  });
  for (final (number, seed) in [(206, null), (209, 1)]) {
    test('$number redirects Ink around both ends of the last trace', () {
      final deal = ElementDeal(catalog.puzzles[number - 1], refillSeed: seed);
      final at = deal.size.parseCell;
      final pair = [at('C3'), at('D3')];
      final pool = [at('C4'), at('D4')];
      final other = at('B4');
      deal.stains
        ..clear()
        ..addAll(pool);
      deal.board.fillRange(0, deal.board.length, ElementTile.water);
      for (final cell in pool) {
        deal.board[cell] = ElementTile.coin;
      }
      deal.board[other] = ElementTile.cup;
      deal.board[pair.first] = ElementTile.phosphorus;
      deal.board[pair.last] = ElementTile.phosphorusRed;
      if (seed != null) {
        deal.board[at('G1')] = ElementTile.cup2;
        expect(deal.play([at('G1')]), isTrue);
        expect(deal.suppliedCells, hasLength(1));
        expect(deal.stains, unorderedEquals([...pool, other]));
        expect(deal.emergencyCard, isNull);
      }
      final before = deal.arrivals;
      expect(deal.play(pair), isTrue);
      expect(deal.arrivals, before);
      expect(deal.suppliedCells, isEmpty);
      expect(deal.stains, unorderedEquals([...pool, other]));
      expect(deal.board[other], ElementTile.cup);
      expect(deal.board[pair.first], ElementTile.phosphorusRed);
      expect(deal.board[pair.last], ElementTile.phosphorusViolet);
      expect(deal.finished, isFalse);
      expect(deal.inspect(pair.reversed.toList()), isNotNull);
      expect(deal.play(pair), isTrue);
    });
  }
  for (final (number, seed, turn, arrivals) in [
    (147, 1, 21, 1),
    (239, 1286, 29, 2),
  ]) {
    test('$number leaves a tappable response after growth and batches', () {
      final deal = ElementDeal(catalog.puzzles[number - 1], refillSeed: seed);
      List<int> nextMove() =>
          deal.tutorialStep ??
          deal.suggestedStroke?.path ??
          deal.options(traceDepth: 3).first.path;
      if (number == 147) {
        final at = deal.size.parseCell;
        deal.moves = turn - 1;
        deal.board.fillRange(0, deal.board.length, ElementTile.water);
        deal.vines.clear();
        deal.shutters.clear();
        for (final name in ['C1', 'E1', 'F1', 'F2', 'C2', 'E2']) {
          final i = at(name);
          deal.vines.add(i);
          deal.board[i] = ElementTile.salt;
        }
        deal.board[at('C1')] = ElementTile.copperOre;
        deal.board[at('C2')] = ElementTile.cup;
        deal.board[at('E2')] = ElementTile.sword;
        deal.board[at('D1')] = ElementTile.cup2;
      }
      void checkPhosphorus(List<int> path) {
        final before = deal.arrivals;
        final ink = deal.stains.length;
        expect(path.map((i) => deal.board[i].goalKey), [
          ElementTile.phosphorus,
          ElementTile.phosphorus,
        ]);
        expect(deal.play(path), isTrue);
        expect(deal.arrivals, before);
        expect(deal.stains.length, ink + 1);
        expect(deal.suppliedCells, isEmpty);
      }

      while (deal.moves < turn - 1) {
        if (number == 239 && deal.moves == 20) {
          checkPhosphorus(nextMove());
          expect(deal.finished, isFalse);
        } else {
          expect(deal.play(nextMove()), isTrue);
        }
      }
      final before = deal.arrivals;
      final queued = deal.pendingUnits(ElementTile.shutter);
      final ink = deal.stains.length;
      final path = nextMove();
      final action = deal.inspect(path)!;
      expect(action.kind, number == 147 ? ElementMove.tap : ElementMove.trace);
      expect(action.resolutions.single.disappearing, hasLength(arrivals));
      expect(deal.play(path), isTrue);
      expect(deal.arrivals - before, arrivals);
      expect(deal.suppliedCells, hasLength(arrivals));
      if (number == 147) {
        expect(queued, greaterThan(0));
        expect(deal.pendingUnits(ElementTile.shutter), queued);
        expect(action.resolutions.single.vineHits, hasLength(2));
      } else {
        expect(deal.stains.length - ink, 5);
        expect(deal.suppliedCells.where(deal.covered), hasLength(1));
      }
      final card = deal.growthResponse!;
      expect(deal.suppliedCells, contains(card));
      expect(deal.covered(card), isFalse);
      expect(deal.board[card].numbered, isTrue);
      final tap = deal.inspect([card])!;
      expect(deal.usesOptionalPower(tap), isFalse);
      expect(
        tap.resolutions.any(
          (w) => w.vineHits.isNotEmpty || w.inkHits.isNotEmpty,
        ),
        isTrue,
      );
      var noArrival = false;
      while (!deal.finished) {
        const followUp = ['G4 H4 H5', 'C1', 'C3 C2', 'H5', 'E1', 'E1', 'E6 F6'];
        final next = number == 239 && deal.moves - turn < followUp.length
            ? followUp[deal.moves - turn]
                  .split(' ')
                  .map(deal.size.parseCell)
                  .toList()
            : nextMove();
        if (number == 147 && deal.moves == turn + 1) {
          expect(next.map((i) => deal.board[i].goalKey), [
            ElementTile.copperOre,
            ElementTile.copperOre,
          ]);
        }
        if (number == 239 && deal.moves == turn + followUp.length - 1) {
          checkPhosphorus(next);
          noArrival = true;
        } else {
          expect(deal.play(next), isTrue);
        }
        if (number == 147 && deal.moves == turn + 1) {
          expect(deal.pendingUnits(ElementTile.shutter), queued);
          expect(deal.suppliedCells.map((i) => deal.board[i]), [
            ElementTile.copperOre,
          ]);
        }
        if (!deal.finished) {
          expect(
            deal.options(traceDepth: 2).any((a) => !deal.usesOptionalPower(a)),
            isTrue,
          );
        }
      }
      expect(deal.pendingUnits(ElementTile.shutter), 0);
      if (number == 239) expect(noArrival, isTrue);
    });
  }
  test(
    '173 restores the debt for emergency cards and returns both units',
    () async {
      final puzzle = catalog.puzzles[172];
      const goals = [ElementTile.silver, ElementTile.tin];
      final isolated = ElementDeal(puzzle, refillSeed: 0);
      isolated.board.fillRange(0, isolated.board.length, ElementTile.water);
      isolated.board[isolated.size.parseCell('C1')] = ElementTile.cup2;
      while (!isolated.finished &&
          goals.any((g) => isolated.pendingUnits(g) == 0)) {
        expect(isolated.play(isolated.options().first.path), isTrue);
        expect(isolated.emergencyCard, isNotNull);
        expect(isolated.inspect([isolated.emergencyCard!]), isNotNull);
      }
      for (final goal in goals) {
        expect(isolated.pendingUnits(goal), 1);
      }
      for (final (seed, deferred) in [
        (455, ElementTile.silver),
        (5361, ElementTile.tin),
      ]) {
        String? saved;
        Future<void> save(String? value) async => saved = value;
        final active = ActiveDeal(puzzle, save, refillRandom: _Seed(seed));
        final deal = active.elements;
        List<int> nextMove() =>
            deal.tutorialStep ??
            deal.suggestedStroke?.path ??
            deal.options(traceDepth: 3).first.path;
        final checked = <ElementTile>{};
        ElementDeal? restored;
        while (!deal.finished) {
          final path = nextMove();
          final waiting = {for (final g in goals) g: deal.pendingUnits(g)};
          expect(deal.play(path), isTrue);
          active.move(path);
          if (restored != null) {
            expect(restored.play(path), isTrue);
            expect(restored.board, deal.board);
            expect(restored.progress, deal.progress);
          }
          for (final goal in goals) {
            if (deal.pendingUnits(goal) > waiting[goal]!) {
              expect(deal.emergencyCard, isNotNull);
              expect(deal.inspect([deal.emergencyCard!]), isNotNull);
              await active.pending;
              restored = ActiveDeal.restore(
                saved!,
                catalog,
                172,
                null,
              )!.elements;
              expect(restored.board, deal.board);
              expect(restored.pendingUnits(goal), waiting[goal]! + 1);
              checked.add(goal);
            }
            if (restored != null) {
              expect(restored.pendingUnits(goal), deal.pendingUnits(goal));
            }
            if (deal.pendingUnits(goal) < waiting[goal]!) {
              expect(
                deal.suppliedCells.map((i) => deal.board[i]),
                contains(goal),
              );
            }
          }
          if (deal.moves == 22) {
            final traces = deal
                .options(traceDepth: 2, followOptionalGuide: false)
                .where(
                  (a) =>
                      a.kind == ElementMove.trace && !deal.usesOptionalPower(a),
                );
            expect(
              traces
                  .map((a) => (a.cells.toList()..sort()).join(','))
                  .toSet()
                  .length,
              greaterThanOrEqualTo(2),
            );
          }
        }
        await active.pending;
        expect(checked, contains(deferred));
        for (final goal in goals) {
          expect(deal.pendingUnits(goal), 0);
        }
      }
    },
  );
}
