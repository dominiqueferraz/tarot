import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'reserve_stock.dart';
import 'blind_player.dart';
import 'mechanic_usage.dart';

class _Coverage extends MechanicUsage {
  final moves = <ElementMove>{};
  final escorts = <Companion>{};

  @override
  void before(ElementDeal deal, ElementStroke stroke) {
    super.before(deal, stroke);
    moves.add(stroke.kind);
    if (deal.animal != null && deal.leadsCompanion(stroke)) {
      escorts.add(deal.animal!);
    }
  }
}

void main() {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  final registry = <String, int>{
    for (final file in ['mechanics', 'actions', 'ranks'])
      for (final row in File(
        'docs/levels/$file.csv',
      ).readAsLinesSync().skip(1).map((line) => line.split(',')))
        '${file == 'ranks' ? 'rank' : ''}${row.first}': int.parse(row[1]),
  };

  test('gilding suggestions and estimates follow the visible gold', () {
    final d = ElementDeal(puzzles[20]);
    final view = visible(d);
    expect(view.size.gilded, {d.size.parseCell('E4')});
    final move = d.suggestedStroke!;
    expect(view.hint, move.path);
    expect(view.optional, isTrue);
    expect(move.path.map(d.size.cellLabel), ['D2', 'D3', 'D4']);
    expect(d.play(move.path), isTrue);
    expect(d.gilded, {...move.path, d.size.parseCell('E4')});
    expect(visible(d).size.gilded, d.gilded);
  });

  test('all settled openings are independent of the refill draw', () {
    List<Object?> opening(ElementDeal deal) {
      final view = visible(deal);
      final x = view.size;
      return [
        deal.board,
        view.board,
        view.hint,
        view.goals,
        view.anchored,
        x.gilded,
        x.stains,
        x.vines,
        x.facing,
        x.scrolls,
        x.scrollDirections,
        x.halfOpenScrolls,
        x.shutters,
        x.openShutters,
        x.flowers,
        x.bellMarks,
        x.wallStrength,
        x.canalGates,
        x.occupied,
        x.fences,
        x.lanes,
        deal.animalCell,
        deal.homeCell,
        deal.progress,
        deal.inscriptions,
        deal.filledCanalCells,
        deal.presses,
        deal.secondFoal,
        deal.harnessed,
      ];
    }

    for (final puzzle in puzzles) {
      final a = ElementDeal(puzzle);
      final b = ElementDeal(
        puzzle,
        refillSeed: puzzle.elements.seed ^ 0x519cab,
      );
      expect(opening(b), opening(a), reason: puzzle.id);
      if (a.level.gilding) {
        expect(a.size.cellLabel(a.gilded.single), a.level.tuning.gildedCell);
        expect(a.masked, isNot(contains(a.gilded.single)));
      }
    }
  });

  test('gilding estimates include the whole outline', () {
    final d = ElementDeal(puzzles[20]);
    final view = visible(d);
    expect(gildingEstimate(view, [0, 7], {0, 7}), isEmpty);
    final edge = [15, 16, 17, 18, 19, 20, 27, 26, 25, 24, 23, 22];
    expect(
      gildingEstimate(view, [15, 20, 27, 22, 15], const {}, perimeter: edge),
      edge.toSet().difference(d.gilded),
    );
  });

  test('visible side contacts and incoming hits predict new gold', () {
    final d = ElementDeal(puzzles[20]);
    d.board[0] = d.board[1] = d.board[2] = ElementTile.cup;
    d.board[4] = ElementTile.cup4;
    for (final (gold, path, connected) in [
      (2, [1, 0], true),
      (2, [0, 1], true),
      (8, [0, 1, 2], true),
      (9, [0, 1], false),
    ]) {
      d.gilded
        ..clear()
        ..add(gold);
      final trace = d.inspect(path)!;
      final estimate = gildingEstimate(visible(d), path, trace.firstImpact);
      expect(estimate, connected ? path.toSet() : <int>{});
      expect(estimate, d.gildingWave(trace, 0).difference(d.gilded));
    }
    d.gilded
      ..clear()
      ..add(9);
    final view = visible(d);
    final shot = d.inspect([4])!;
    expect(shot.firstImpact, isNot(contains(9)));
    expect(d.gildingWave(shot, 0), shot.firstImpact);
    expect(
      gildingEstimate(view, [4], shot.firstImpact),
      d.gildingWave(shot, 0).difference(d.gilded),
    );
  });

  test('only exposed Stone shows its remaining studs', () {
    final strengths = <int>{};
    for (final puzzle in puzzles.where((p) => p.elements.stones.isNotEmpty)) {
      final deal = ElementDeal(puzzle, refillSeed: 0);
      final view = visible(deal);
      final hidden = visible(deal, null, deal.wallCells.toSet());
      expect(hidden.size.wallStrength, isEmpty);
      for (final i in deal.wallCells) {
        if (deal.covered(i)) {
          expect(view.size.wallStrength, isNot(contains(i)));
          continue;
        }
        strengths.add(deal.wallStrengthAt(i));
        expect(view.size.durability(i, view.board[i]), deal.wallStrengthAt(i));
        expect(hidden.board[i], Tile.water);
      }
    }
    expect(strengths, containsAll([1, 2, 3]));
  });

  test('gilding reaches the visible Ink surface without exposing its host', () {
    final deal = ElementDeal(puzzles[164]);
    deal.gilded
      ..clear()
      ..add(deal.size.parseCell('F3'));
    final view = visible(deal);
    final path = ['D1', 'E1', 'E2', 'E3'].map(deal.size.parseCell).toList();
    expect(view.board[path.last], Tile.water);
    expect(view.size.stains, contains(path.last));
    final estimate = gildingEstimate(view, path, path.toSet());
    expect(estimate, contains(path.last));
    expect(deal.play(path), isTrue);
    expect(deal.gilded.difference(view.size.gilded), estimate);
    expect(visible(deal).board[path.last], Tile.tin);
    expect(deal.progress[ElementTile.tin] ?? 0, 0);
  });

  test('Tin and Silver include recursive hits without double credit', () {
    final deal = ElementDeal(puzzles[198], refillSeed: 0);
    final view = visible(deal);
    for (final cells in [
      ['B5', 'B6', 'C6'],
      ['F7', 'F6', 'G6'],
    ]) {
      final path = cells.map(deal.size.parseCell).toList();
      final estimate = reactionEstimate(view, path);
      expect(estimate, containsAll(['B6', 'G6'].map(deal.size.parseCell)));
      expect(estimate, deal.inspect(path)!.resolutions.single.targets);
    }
  });

  test('falling pieces skip fixed Shutters and carry their Scrolls', () {
    final deal = ElementDeal(puzzles[56], refillSeed: 0);
    final view = visible(deal);
    final cell = deal.size.parseCell;
    final path = [cell('E4'), cell('F4')];
    final destinations = fallEstimate(view, path.toSet());
    expect(view.size.shutters, contains(cell('F2')));
    expect(destinations[cell('F2')], cell('F2'));
    expect(destinations[cell('F1')], cell('F3'));
    expect(destinations[cell('F3')], cell('F4'));
    expect(deal.play(path), isTrue);
    final settled = visible(deal);
    expect(settled.size.shutters, contains(cell('F2')));
    for (final source in [cell('F1'), cell('F3')]) {
      final target = destinations[source]!;
      expect(settled.board[target], view.board[source]);
      expect(deal.fallRows[target], (target - source) ~/ view.size.columns);
    }

    final scroll = ElementDeal(puzzles[12], refillSeed: 0);
    final before = visible(scroll);
    final outline = ['C2', 'E2', 'E3', 'C3', 'C2']
        .map(scroll.size.parseCell)
        .toList();
    final holes = outline.toSet();
    final host = scroll.size.parseCell('C1');
    final landing = fallEstimate(before, holes)[host];
    expect(landing, scroll.size.parseCell('C3'));
    expect(before.size.scrolls, contains(host));
    expect(scroll.play(outline), isTrue);
    final after = visible(scroll);
    expect(after.size.scrolls, contains(landing));
    expect(after.size.scrolls, isNot(contains(host)));
  });

  test('three visible Vines receive all three Flower seeds', () {
    final deal = ElementDeal(puzzles[212], refillSeed: 0);
    deal.vines.removeAll(['D3', 'E4'].map(deal.size.parseCell));
    deal.progress[ElementTile.vine] = 2;
    for (final cell in deal.bellMarks.keys) {
      deal.board[cell] = ElementTile.cup;
    }
    deal.bellMarks.clear();
    final view = visible(deal);
    final path = ['G5', 'H5', 'H4'].map(deal.size.parseCell).toList();
    final estimate = cascadeEstimate(view, path, path);
    final wave = deal.inspect(path)!.resolutions.single;
    expect(wave.seedFlights[path.last]!.toSet(), view.size.vines);
    expect(estimate.gains[Tile.vine], 3);
    expect(estimate.gains[Tile.flower], 1);
    expect(estimate.echoes, isEmpty);
    expect(deal.play(path), isTrue);
    expect(deal.progress[ElementTile.vine], 5);
    expect(deal.progress[ElementTile.flower], estimate.gains[Tile.flower]);
  });

  ElementDeal flowerAndBell(int marks, int owed) {
    final deal = ElementDeal(puzzles[212], refillSeed: 0);
    final bell = deal.bellMarks.keys.single;
    deal.bellMarks[bell] = marks;
    final total = deal.level.goals[ElementTile.bell]!;
    deal.progress[ElementTile.bell] = total - owed;
    deal.vines
      ..clear()
      ..add(deal.size.parseCell('D4'));
    for (final (i, t) in deal.board.indexed) {
      if (t != ElementTile.water && t != ElementTile.flower && i != bell) {
        deal.board[i] = ElementTile.cup;
      }
    }
    return deal;
  }

  test('compounded Echoes respect both seed hits and the remaining quota', () {
    for (final (marks, owed, competing) in [
      (3, 6, false),
      (2, 5, false),
      (2, 2, true),
      (2, 5, true),
    ]) {
      final deal = flowerAndBell(marks, owed);
      final cell = deal.size.parseCell;
      final path = ['G5', 'H5', 'H4'].map(cell).toList();
      final bell = deal.bellMarks.keys.single;
      final spent = deal.progress[ElementTile.bell]!;
      final card = bell - deal.size.columns;
      final silvers = ['A6', 'D7', 'C8'].map(cell).toList();
      if (competing) {
        deal.board[card] = ElementTile.cup2;
        for (final i in silvers) {
          deal.board[i] = ElementTile.silver;
        }
      }
      final view = visible(deal);
      final estimate = cascadeEstimate(view, path, path);
      final wave = deal.inspect(path)!.resolutions.first;
      expect(wave.bellHits(bell), 2);
      expect(estimate.gains[Tile.bell], 2);
      expect(estimate.gains[Tile.flower], 1);
      final targets = wave.echoes[bell]!;
      expect(targets, hasLength(marks == 3 ? 5 : 3));
      expect(estimate.echoes[bell], targets.length);
      final seeds = wave.seedFlights[path.last]!;
      expect(targets.intersection({...seeds, ...path}), isEmpty);
      if (competing) {
        final best = owed == 2 ? silvers.toSet() : {card, ...silvers.take(2)};
        expect(targets, best);
        expect(estimate.gains[Tile.silver], owed == 2 ? 3 : 2);
      }
      expect(deal.play(path), isTrue);
      final credit = deal.progress[ElementTile.bell]! - spent;
      expect(credit, estimate.gains[Tile.bell]);
      if (competing) {
        expect(deal.progress[ElementTile.silver], estimate.gains[Tile.silver]);
      }
    }
  });

  test('Echoes select only the two Tins and predict Iron damage', () {
    final deal = ElementDeal(puzzles[190], refillSeed: 0);
    final path = ['C3', 'C4', 'B4'].map(deal.size.parseCell).toList();
    final view = visible(deal);
    final estimate = cascadeEstimate(view, path, path);
    final waves = deal.inspect(path)!.resolutions;
    expect(view.size.bellMarks[path.last], 3);
    expect(waves.first.echoes[path.last], hasLength(2));
    expect(estimate.echoes[path.last], 2);
    expect(estimate.waves, greaterThan(1));
    expect(deal.play(path), isTrue);
    expect(estimate.gains[Tile.tin], 2);
    expect(deal.progress[ElementTile.tin], estimate.gains[Tile.tin]);
    final warped = deal.board.where((t) => t == ElementTile.warpedIron);
    expect(warped, hasLength(4));
    expect(estimate.partial[Tile.iron], warped.length / Tile.iron.hits);
  });

  test('the visible vocabulary agrees with the engine for every piece', () {
    final deal = ElementDeal(puzzles.last);
    final elements = File('docs/levels/mechanics.csv')
        .readAsLinesSync()
        .skip(1)
        .map((row) => row.split(','))
        .where((r) => r[2] == 'element')
        .map((r) => r.first)
        .toSet();
    final represented = <String>{};
    final cells = [
      for (final i in deal.board.asMap().keys)
        if (!deal.covered(i)) i,
    ].take(3).toList();
    deal.board[cells.first] = ElementTile.cup;
    deal.board[cells[1]] = ElementTile.cup;
    for (final piece in ElementTile.values) {
      deal.board[cells.last] = piece;
      final t = piece.visibleTile;
      expect(t.pipTarget, deal.endsOnElement(cells), reason: piece.name);
      final family = piece.isCopper
          ? 'copper'
          : piece == ElementTile.nugget
          ? 'gold'
          : piece.base.name;
      expect(t.purifiable, elements.contains(family), reason: piece.name);
      if (t.purifiable) represented.add(family);
      expect(t.rank, piece.rank, reason: piece.name);
      expect(t.hits, piece.hits, reason: piece.name);
      expect(t.goalKey, piece.goalKey.visibleTile, reason: piece.name);
      expect(t.trump, piece.trump, reason: piece.name);
      expect(t.traceableElement, piece.traceableElement, reason: piece.name);
      for (final suit in ElementTile.values.where((p) => p.pip)) {
        expect(
          t.acceptsTrace(suit.visibleTile),
          piece.acceptsTrace(suit),
          reason: piece.name,
        );
        expect(
          t.absorbs(suit.visibleTile),
          piece.absorbs(suit),
          reason: piece.name,
        );
      }
    }
    expect(
      represented,
      containsAll(elements.where((name) => registry[name]! <= puzzles.length)),
    );
  });

  test('blind shots agree with the first wave for every rank and facing', () {
    final board = puzzles.firstWhere(
      (p) =>
          p.size.columns == 8 &&
          p.size.rows == 8 &&
          p.elements.maxRank == 10 &&
          !p.elements.hasCompanion &&
          p.elements.guide.isEmpty,
    );
    final deal = ElementDeal(board);
    deal.vines.clear();
    deal.stains.clear();
    deal.flowers.clear();
    deal.scrolls.clear();
    deal.shutters.clear();
    deal.facing.clear();
    deal.board.fillRange(0, deal.board.length, ElementTile.cup);
    final origin = deal.size.parseCell('D4');
    for (final obstacle in ElementTile.values.where((t) => t.directional)) {
      for (final target in ['D3', 'E4', 'D5', 'C4'].map(deal.size.parseCell)) {
        deal.board[target] = obstacle;
        for (int side = 0; side < 4; side++) {
          deal.facing[target] = side;
          for (final piece in [
            for (final row in registry.keys.where(
              (key) =>
                  key.startsWith('rank') && registry[key]! <= puzzles.length,
            ))
              ElementTile.cup.filledCard(int.parse(row.substring(4))),
            ElementTile.popessColumn,
            ElementTile.popessRow,
            ElementTile.antimony,
          ]) {
            deal.board[origin] = piece;
            final view = visible(deal);
            expect(view.size.facing[target], side);
            final actual = deal.inspect([origin])!;
            expect(
              blastEstimate(view, origin, origin, estimate: true),
              {origin, ...actual.firstImpact},
              reason: '${piece.name} at ${obstacle.name} $target facing $side',
            );
          }
        }
        final snapshot = visible(deal);
        deal.stains.add(target);
        expect(visible(deal).size.facing, isNot(contains(target)));
        deal.stains.remove(target);
        expect(() => snapshot.size.facing.clear(), throwsUnsupportedError);
        deal.board[target] = ElementTile.cup;
        deal.facing.remove(target);
        expect(snapshot.size.facing[target], 3);
      }
    }
  });

  test('blind wins exercise every released mechanic, action, rank and companion in free play', () {
    final missing = {
      for (final e in registry.entries)
        if (e.value <= puzzles.length) e.key,
    };
    final moves = ElementMove.values.toSet();
    final escorts = Companion.values.toSet();
    for (final seed in [
      4,
      17,
      33,
      73,
      0,
      1,
      2,
      3,
      5,
      7,
      9,
      11,
      12,
      14,
      15,
      16,
      18,
      19,
      20,
      21,
    ]) {
      final player = BlindPlayer(Persona.expert, seed);
      for (final puzzle in puzzles) {
        final usage = _Coverage();
        final deal = ElementDeal(puzzle);
        final level = int.parse(puzzle.id);
        for (final card in ArcanaReserve.cards) {
          final name = card.popess ? 'popess' : card.name;
          if (level <= registry[name]! || !missing.contains(name)) continue;
          if (stockedReserve(card, seed).placeRandomly(deal, card) != null) break;
        }
        player.beginDeal(seed);
        final result = playBlind(
          puzzle,
          player,
          usage: usage,
          startingDeal: deal,
          countSuggestedMoves: false,
          allowOptionalPowers: true,
          recordChoices: false,
        );
        if (result.stars == 0) continue;
        missing.removeWhere(
          (name) => level >= registry[name]! && usage.used.contains(name),
        );
        moves.removeAll(usage.moves);
        escorts.removeAll(usage.escorts);
      }
      if (missing.isEmpty && moves.isEmpty && escorts.isEmpty) break;
    }
    expect(
      [...missing, ...moves, ...escorts],
      isEmpty,
      reason: 'Missing winning blind-player coverage',
    );
  });
}
