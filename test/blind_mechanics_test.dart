import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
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

  test('023 varies the gilded square across its playable area', () {
    final seen = <int>{};
    for (var seed = 0; seed < 1000 && seen.length < 43; seed++) {
      seen.add(ElementDeal(puzzles[22], refillSeed: seed).gilded.single);
    }
    expect(seen, hasLength(43));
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
    d.gilded
      ..clear()
      ..add(2);
    d.board[0] = d.board[1] = ElementTile.cup;
    d.board[4] = ElementTile.cup4;
    final view = visible(d);
    expect(gildingEstimate(view, [1, 0], {1, 0}), {1, 0});
    expect(gildingEstimate(view, [0, 1], {0, 1}), {0, 1});
    final shot = d.inspect([4])!;
    expect(
      gildingEstimate(view, [4], shot.firstImpact),
      d.gildingWave(shot, 0).difference(d.gilded),
    );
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
        player.beginDeal(seed);
        final result = playBlind(
          puzzle,
          player,
          usage: usage,
          countSuggestedMoves: false,
          allowOptionalPowers: true,
          recordChoices: false,
        );
        if (result.stars == 0) continue;
        final level = int.parse(puzzle.id);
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
