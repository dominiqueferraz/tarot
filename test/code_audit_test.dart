import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  ElementDeal open(int number, {int? seed}) =>
      ElementDeal(catalog.puzzles[number - 1], refillSeed: seed);
  test(
    'only the sweeping book is spent, even with other books and the Pope',
    () {
      for (final tile in ElementTile.values.where(
        (t) => t.trump || t.blankCard,
      )) {
        final d = open(23);
        final at = d.size.parseCell;
        d.board[at('A1')] = ElementTile.popessRow;
        d.board[at('B1')] = tile;
        final action = d.inspect([at('A1')])!;
        expect(action.cells, containsAll([at('A1'), at('C1')]));
        expect(action.cells, isNot(contains(at('B1'))), reason: tile.name);
        expect(action.resolutions, hasLength(1));
      }
    },
  );
  test('Advance skips Iron and covered elements, including when there are no targets', () {
    final d = open(23);
    d.board.fillRange(0, d.board.length, ElementTile.wand);
    d.board[0] = ElementTile.chariot;
    d.board[1] = ElementTile.iron;
    d.board[2] = ElementTile.salt;
    d.shutters.add(2);
    expect(d.inspect([0])!.cells, {0});
    expect(d.moves, 0);
    d.board[3] = ElementTile.sulfur;
    final hit = d.inspect([0])!;
    expect(hit.cells, {0, 3});
    expect(hit.resolutions.single.vineHits, isEmpty);
  });
  test(
    'Strength and Tin strike covers independently of the underlying piece',
    () {
      for (final target in [ElementTile.blank, ElementTile.chariot]) {
        for (final tin in [false, true]) {
          final d = open(212);
          d.flowers.clear();
          d.board.fillRange(0, d.board.length, ElementTile.wand);
          d.board[0] = ElementTile.strength;
          d.board[1] = tin ? ElementTile.tin : ElementTile.cup;
          final end = tin ? 4 : 2;
          d.board[end] = target;
          d.shutters.add(end);
          final action = d.inspect([0])!;
          expect(action.resolutions.first.vineHits, contains(end));
          expect(action.cells, isNot(contains(end)));
        }
      }
    },
  );
  for (final goal in [
    ElementTile.salt,
    ElementTile.sulfur,
    ElementTile.copperOre,
    ElementTile.tin,
    ElementTile.silver,
    ElementTile.phosphorus,
    ElementTile.antimony,
    ElementTile.zinc,
  ]) {
    test('next-move assistance connects unfinished ${goal.name}', () {
      final puzzle = catalog.puzzles.firstWhere(
        (p) => p.elements.goals.containsKey(goal) && p.elements.refills(goal),
      );
      final d = ElementDeal(puzzle);
      d.progress.addAll(d.level.goals);
      d.progress[goal] = 0;
      for (final (i, tile) in d.board.indexed) {
        if (tile.goalKey == goal) d.board[i] = ElementTile.wand;
      }
      bool free(int i) => d.board[i].pip && !d.covered(i) && !d.occupied(i);
      final (anchor, slot) = [
        for (final i in d.board.asMap().keys.where(free))
          for (final j in d.size.neighbours(i).where(free)) (i, j),
      ].first;
      d.board[anchor] = goal;
      final before = List.of(d.board);
      d.supportNextMove({slot});
      expect(d.board[slot].goalKey, goal);
      expect(d.board, before..[slot] = d.board[slot]);
      d.board[slot] = ElementTile.wand;
      d.progress[goal] = d.level.goals[goal]!;
      d.supportNextMove({slot});
      expect(d.board[slot], ElementTile.wand);
    });
  }
  test('the assisted Phosphorus pair on 202 is traceable', () {
    final d = open(202);
    d.progress.addAll(d.level.goals);
    d.progress[ElementTile.phosphorus] = 0;
    for (final (i, tile) in d.board.indexed) {
      if (tile.goalKey == ElementTile.phosphorus) d.board[i] = ElementTile.wand;
    }
    final at = d.size.parseCell;
    d.board[at('B1')] = ElementTile.phosphorus;
    final before = List.of(d.board);
    d.supportNextMove({at('C1')});
    expect(d.board, before..[at('C1')] = ElementTile.phosphorus);
    expect(d.inspect([at('B1'), at('C1')]), isNotNull);
  });
  test('suit goals do not receive extra element assistance', () {
    final d = open(1);
    d.board.fillRange(0, d.board.length, ElementTile.wand);
    d.board[0] = ElementTile.cup;
    expect(d.level.goals, contains(ElementTile.cup));
    final before = List.of(d.board);
    d.supportNextMove({1, 2});
    expect(d.board, before);
  });
  test('an idle kitten follows the highest free rank, then the nearest', () {
    for (final covered in [true, false]) {
      final d = open(25);
      final at = d.size.parseCell;
      d.scrolls.clear();
      for (final (i, tile) in d.board.indexed) {
        if (tile != ElementTile.water) d.board[i] = ElementTile.wand;
      }
      d.board[at('A3')] = ElementTile.cup2;
      d.board[at('D4')] = ElementTile.cup3;
      d.board[at('F4')] = ElementTile.cup2;
      if (covered) d.shutters.add(at('D4'));
      expect(d.play([at('F6'), at('F7')]), isTrue);
      expect(d.animalCell, at(covered ? 'A4' : 'B4'));
    }
  });

  test('recovery needs a real change that reaches gold', () {
    final d = open(21);
    final path = [0, 1, 2];
    d.board.fillRange(0, d.board.length, ElementTile.wand);
    d.gilded
      ..clear()
      ..add(0);
    final previous = d.inspect([0, 1])!;
    d.board.fillRange(3, d.board.length, ElementTile.water);
    d.board[0] = ElementTile.cup;
    d.gilded
      ..clear()
      ..add(3);
    final before = List.of(d.board);
    expect(d.rescueRefill({0}, previous), isFalse);
    expect(d.board, before);
    d.gilded
      ..clear()
      ..add(0);
    expect(d.rescueRefill({0}, previous), isTrue);
    expect(d.gildingWave(d.inspect(path)!, 0), containsAll(path));
    d.board.last = ElementTile.cup2;
    final after = List.of(d.board);
    expect(d.rescueRefill({0}, previous), isFalse);
    expect(d.board, after);
  });
  test('Ink and Flowers reproduce an attempt and vary across attempts', () {
    for (final id in [152, 212]) {
      String growth(int seed) {
        final d = open(id, seed: seed);
        d.board.fillRange(0, d.board.length, ElementTile.wand);
        d.stains.clear();
        d.flowers.clear();
        final cells = id == 152 ? d.stains : d.flowers;
        cells.add(d.size.parseCell('D4'));
        if (id == 212) {
          final source = cells.single;
          d.board[source] = ElementTile.flower;
          final action = d.inspect([source - 2, source - 1, source])!;
          return action.resolutions.first.seedFlights[source]!.join(',');
        }
        final stroke = d
            .options(includeShapes: false, followOptionalGuide: false)
            .firstWhere(
              (o) =>
                  o.kind == ElementMove.trace &&
                  o.path.length == 2 &&
                  o.path.every((i) => d.size.rowOf(i) > 4),
            );
        expect(d.play(stroke.path), isTrue);
        expect(cells.length, greaterThan(1));
        return cells.join(',');
      }

      expect(growth(17), growth(17));
      expect(
        {for (int seed = 0; seed < 12; seed++) growth(seed)}.length,
        greaterThan(1),
      );
    }
  });
}
