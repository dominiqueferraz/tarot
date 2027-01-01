import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

ElementDeal fixture(ElementTile tile) {
  final goal = tile.symbol;
  final p = PuzzleDefinition.fromSavedBoard({
    'id': '240',
    'scene': 'wheel240',
    'textKey': 'wheel240',
    'moves': 24,
    'maxRank': 10,
    'seed': 41,
    'saltEvery': 0,
    'foolArrival': 0,
    'lesson': <String>[],
    'goals': {'W': 40, goal: tile.rings ? 3 : 1},
    'board': [
      'WOCSWOCS',
      'WC${tile == ElementTile.flower
          ? "✿"
          : tile.hasStuds
          ? "#1"
          : goal}SWOCS',
      'WOCSWOCS',
      'WOCCWOCS',
      'WOWWSOCS',
      'WOCSWOCS',
      'WOCSWOCS',
      'WOCSWOCS',
    ],
    if (tile.directional) 'facing': {'C2': 2},
  }, allowsDiamonds: true);
  return ElementDeal(p, refillSeed: 5);
}

int visibleUnits(ElementDeal deal, ElementTile goal) => switch (goal) {
  ElementTile.shutter => deal.shutters.length,
  ElementTile.scroll => deal.scrolls.length,
  ElementTile.flower => deal.flowers.length,
  ElementTile.bell => deal.bellMarks.values.fold<int>(
    0,
    (sum, hits) => sum + hits,
  ),
  _ =>
    deal.board.where((t) => t.goalKey == goal).length ~/ (goal.paired ? 2 : 1),
};

void main() {
  test(
    'opening-only stock cannot enter a batch and Iron is complete at launch',
    () {
      final source = File(PuzzleCatalog.assetPath).readAsStringSync();
      final catalog = PuzzleCatalog.parse(source);
      expect(
        ObjectType.values.where((t) => t.supply == SupplyKind.openingOnly),
        unorderedEquals([
          ObjectType.water,
          ObjectType.slide,
          ObjectType.iron,
          ObjectType.canal,
          ObjectType.gilding,
          ObjectType.ink,
          ObjectType.vine,
        ]),
      );
      final seen = <ElementTile>{};
      for (final puzzle in catalog.puzzles) {
        final d = ElementDeal(puzzle);
        final iron = d.level.ironCells;
        expect(
          d.board.indexed.where((e) => e.$2.isIron).map((e) => e.$1),
          unorderedEquals(iron),
          reason: puzzle.id,
        );
        expect(d.pendingUnits(ElementTile.iron), 0);
        for (final g in [
          ElementTile.mercury,
          ElementTile.lead,
          ElementTile.gold,
        ]) {
          final count = d.level.opening.where((t) => t == g).length;
          if (count == 0) continue;
          seen.add(g);
          expect(g.type.supply, SupplyKind.parcel);
          expect(
            d.pendingUnits(g),
            inExclusiveRange(0, count),
            reason: puzzle.id,
          );
          expect(
            d.board.where((t) => t == g).length + d.pendingUnits(g),
            count,
            reason: puzzle.id,
          );
        }
      }
      expect(seen, hasLength(3));
    },
  );
  test('every Stone deal balances all three stud counts across batches', () {
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    for (final puzzle in catalog.puzzles) {
      final goal = puzzle.elements.goals[ElementTile.stone];
      if (goal == null) continue;
      final deal = ElementDeal(puzzle);
      final strengths = [
        for (final i in deal.wallCells) deal.wallStrengthAt(i),
        for (final name in deal.level.tuning.reserve[ElementTile.stone]!.keys)
          deal.level.stones[deal.size.parseCell(name)]!,
      ];
      expect(strengths, hasLength(goal), reason: puzzle.id);
      expect(strengths, containsAll([1, 2, 3]), reason: puzzle.id);
      for (final strength in [1, 2, 3]) {
        expect(
          strengths.where((n) => n == strength).length,
          inInclusiveRange(goal ~/ 3, (goal + 2) ~/ 3),
          reason: puzzle.id,
        );
      }
    }
  });

  test('030 allows distant arrivals on the move that breaks D5', () {
    final puzzle = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ).puzzles.singleWhere((p) => p.id == '030');
    for (final pace in RefillPace.values) {
      final deal = ElementDeal(
        pace.targets(puzzle),
        pace: pace,
        refillSeed: pace.index,
      );
      void play(String trace) {
        final path = trace.split(' ').map(deal.size.parseCell).toList();
        expect(deal.play(path), isTrue);
      }

      play('B2 B1 C1 C2');
      play('E6 D6 D5');
      expect(deal.wallStrengthAt(deal.size.parseCell('D5')), 1);
      expect(deal.progress[ElementTile.stone], 1);
      play('C6 C5 D5');
      expect(deal.progress[ElementTile.stone], 2);
      expect(deal.wallCells, isNotEmpty);
      expect(
        deal.wallCells.map(deal.size.cellLabel),
        everyElement(isIn(['C1', 'C2'])),
      );
      expect(deal.wallCells.length + deal.pendingUnits(ElementTile.stone), 2);
    }
  });

  test('competing batches and directed obstacles arrive before timeout', () {
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    for (final n in [89, 207, 234]) {
      for (final pace in RefillPace.values) {
        final puzzle = catalog.puzzles[n - 1];
        final d = ElementDeal(
          pace.targets(puzzle),
          pace: pace,
          refillSeed: pace.index,
        );
        while (!d.finished) {
          final before = d.pendingUnits(ElementTile.stone);
          final walls = d.wallCells.toSet();
          expect(
            d.play(
              d.lesson ?? d.options(traceDepth: 3).first.path,
              showSpread: true,
            ),
            isTrue,
          );
          if (!d.finished) {
            expect(
              d
                  .options(traceDepth: 2, followOptionalGuide: false)
                  .any((move) => !d.usesOptionalPower(move)),
              isTrue,
              reason: '$n $pace turn ${d.moves}',
            );
          }
          if (d.lastSpread case final spread?) {
            expect(spread.converted.length, lessThanOrEqualTo(1));
            for (final cell in spread.converted) {
              final landing = d.board.asMap().keys.singleWhere(
                (i) =>
                    !d.masked.contains(i) &&
                    d.size.columnOf(i) == d.size.columnOf(cell) &&
                    d.size.rowOf(i) - (d.fallRows[i] ?? 0) ==
                        d.size.rowOf(cell),
              );
              expect(d.board[landing], ElementTile.mercury);
              expect(d.suppliedCells, isNot(contains(landing)));
            }
          }
          if (before > 0 && d.pendingUnits(ElementTile.stone) == 0) {
            expect(d.wallCells.toSet().difference(walls).length, before);
          }
          for (final goal in d.level.tuning.reserve.keys.where(
            (g) => g.type.supply == SupplyKind.batch,
          )) {
            expect(
              visibleUnits(d, goal) +
                  d.pendingUnits(goal) +
                  (d.progress[goal] ?? 0),
              d.level.goals[goal],
              reason: '$n $pace $goal',
            );
            if (d.remaining == 1) {
              expect(d.pendingUnits(goal), 0, reason: '$n $pace $goal');
            }
          }
        }
      }
    }
  });
  test('each batch counts once before preview, after settlement and on later waves', () {
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    final delivered = <ElementTile>{};
    final scheduled = <ElementTile>{};
    for (final puzzle in catalog.puzzles) {
      final deal = ElementDeal(puzzle, refillSeed: 42);
      final goals = puzzle.elements.goals.entries
          .where((e) => e.key.type.supply == SupplyKind.batch)
          .toList();
      if (goals.isEmpty) continue;
      scheduled.addAll(
        puzzle.elements.tuning.reserve.keys.where(
          (t) => t.type.supply == SupplyKind.batch,
        ),
      );
      void check() {
        for (final e in goals) {
          final pending = deal.pendingUnits(e.key);
          final visible = visibleUnits(deal, e.key);
          final earned = deal.progress[e.key] ?? 0;
          expect(
            visible + pending + earned,
            e.value,
            reason: '${puzzle.id} ${deal.moves} ${e.key}',
          );
        }
        for (final (i, t) in deal.board.indexed) {
          if (t.rings) expect(deal.bellMarks[i], inInclusiveRange(1, 3));
          if (t.directional) expect(deal.facing[i], inInclusiveRange(0, 3));
          if (t == ElementTile.flower) expect(deal.flowers, contains(i));
        }
        expect(deal.inscriptions.keys.toSet(), deal.scrolls);
      }

      check();
      while (!deal.finished) {
        final walls = deal.wallCells.toSet();
        final broken = deal.progress[ElementTile.stone] ?? 0;
        final waiting = {
          for (final e in goals) e.key: deal.pendingUnits(e.key),
        };
        final path = deal.lesson ?? deal.options(traceDepth: 3).first.path;
        final stroke = deal.inspect(path);
        expect(stroke, isNotNull);
        final turn = stroke!.clockwise == null
            ? null
            : BoardTurn(deal.size, clockwise: stroke.clockwise!);
        final before = turn == null ? walls : walls.map(turn.cell).toSet();
        for (final e in waiting.entries) {
          expect(deal.pendingUnits(e.key), e.value);
        }
        check();
        expect(deal.play(path), isTrue, reason: puzzle.id);
        final after = deal.wallCells.toSet();
        final removed = before.difference(after);
        expect(
          removed.length,
          (deal.progress[ElementTile.stone] ?? 0) - broken,
          reason: puzzle.id,
        );
        for (final old in removed) {
          for (final fresh in after.difference(before)) {
            final dx = (deal.size.columnOf(old) - deal.size.columnOf(fresh)).abs();
            final dy = (deal.size.rowOf(old) - deal.size.rowOf(fresh)).abs();
            expect(dx > 0 && dy > 0 && dx + dy > 2, isTrue, reason: puzzle.id);
          }
        }
        for (final e in waiting.entries) {
          if (deal.pendingUnits(e.key) < e.value) delivered.add(e.key);
        }
        check();
      }
    }
    expect(delivered, containsAll(scheduled));
  });
  for (final tile in [
    ElementTile.bell,
    ElementTile.shield,
    ElementTile.cogwheel,
    ElementTile.mirror,
    ElementTile.flower,
    ElementTile.stone,
    ElementTile.iron,
  ]) {
    test(
      '$tile follows its mobility rule and retains state on successive falls',
      () {
        final d = fixture(tile);
        final at = d.size.parseCell;
        final fixed = tile == ElementTile.stone || tile == ElementTile.iron;
        expect(tile.type.mobility, fixed ? Mobility.fixed : Mobility.fall);
        if (tile.rings) d.bellMarks[at('C2')] = 2;
        for (final (i, path) in ['C4 D4', 'C5 D5'].indexed) {
          expect(d.play(path.split(' ').map(at).toList()), isTrue);
          final landing = at(fixed ? 'C2' : 'C${3 + i}');
          expect(d.board[landing], tile);
          expect(d.board.where((x) => x == tile), hasLength(1));
          if (tile.rings) expect(d.bellMarks, {landing: 2});
          if (tile.directional) {
            expect(d.facing, {landing: tile.rotates ? (3 + i) % 4 : 2});
          }
          if (tile == ElementTile.flower) expect(d.flowers, {landing});
        }
      },
    );
  }
}
