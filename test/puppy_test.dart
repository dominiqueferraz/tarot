import 'dart:io';

import 'package:tarot_squared/fool/element_level.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/active_deal.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  final puzzle = catalog.puzzles[2];
  final board = puzzle.size;
  List<int> path(String s) => s.split(' ').map(board.parseCell).toList();
  test('the puppy stays within the Fool chapter', () {
    expect(
      catalog.puzzles
          .where((p) => p.elements.companion == Companion.puppy)
          .map((p) => p.id),
      ['003', '009', '017', '022'],
    );
    expect(puzzle.elements.guide, isEmpty);
  });
  test('only a trace starting on the puppy leads it', () {
    final d = ElementDeal(puzzle);
    for (final step in ['B1', 'B1 A2 A3', 'B1 B2 C2', 'B1 B2 B1']) {
      expect(d.play(path(step)), isFalse);
    }
    expect(d.moves, 0);
    expect(d.play(path('B2 A2 A3')), isTrue);
    expect(d.animalCell, board.parseCell('B1'));
    expect(d.progress[ElementTile.cup], 3);
  });
  test('resume and restart', () async {
    String? saved;
    final active = ActiveDeal(puzzle, (s) async {
      saved = s;
    });
    final route = path('B1 B2 A2 A3');
    expect(active.elements.play(route), isTrue);
    active.move(route);
    await active.pending;
    final resumed = ActiveDeal.restore(saved!, catalog, 2, null)!;
    expect(resumed.elements.animalCell, board.parseCell('A3'));
    resumed.restart();
    expect(resumed.elements.animalCell, board.parseCell('B1'));
  });

  test(
    'a rejected stroke, a distant trace and a square leave the puppy in place',
    () {
      final d = ElementDeal(puzzle);
      expect(d.play(path('B2 C2')), isFalse);
      expect(d.moves, 0);
      expect(d.play(path('C7 D7 E7')), isTrue);
      expect(d.animalCell, board.parseCell('B1'));
      final square = ElementDeal(puzzle);
      expect(square.play(path('B1 E1 E4 B4 B1')), isFalse);
      expect(
        square.play(
          square
              .options()
              .firstWhere((m) => m.kind == ElementMove.rectangle)
              .path,
        ),
        isTrue,
      );
      expect(square.animalCell, board.parseCell('B1'));
    },
  );
  test('a deal spent away from the puppy loses on the last move', () {
    final d = ElementDeal(puzzle);
    while (!d.finished) {
      final next = d
          .options(traceDepth: 2, includeShapes: false)
          .firstWhere((s) => !d.leadsCompanion(s));
      expect(d.play(next.path), isTrue);
    }
    expect(d.moves, puzzle.limit);
    expect(d.animalCell, board.parseCell('B1'));
    expect(d.stars, 0);
  });

  const left = 'B1 B2 A2 A3;A3 A4 B4 B5 B6;B6 C6 C7 D7 E7 F7';
  const right = 'B1 C1 D1;D1 D2 D3 E3;E3 E4 D4 C4 B4 B5 B6;B6 C6 C7 D7 E7 F7';
  void checkCells(ElementDeal d) {
    if (d.homeCell == null) {
      expect(d.board[d.level.homeCell!].pip, isTrue);
      expect(d.board.where((t) => t == ElementTile.water), hasLength(1));
      return;
    }
    if (!d.companionHome) expect(d.board[d.animalCell!], ElementTile.water);
    expect(d.board[d.level.homeCell!], ElementTile.water);
    expect(
      d.board.where((t) => t == ElementTile.water),
      hasLength(d.companionHome ? 2 : 3),
    );
    expect(d.fallRows.containsKey(d.animalCell), isFalse);
    expect(d.fallRows.containsKey(d.level.homeCell), isFalse);
  }

  test('board clears, refills and Fool shuffles protect both squares', () {
    final opening = ElementDeal(puzzle);
    final dog = opening.animalCell!, home = opening.homeCell!;
    expect(opening.canPlaceArcana(dog), isFalse);
    expect(opening.canPlaceArcana(home), isFalse);
    checkCells(opening);
    for (var seed = 0; seed < 16; seed++) {
      final d = ElementDeal(puzzle, refillSeed: seed);
      expect(d.play(path('B4 D4 D5 B5 B4')), isTrue);
      expect(d.animalCell, dog);
      checkCells(d);
      final card = d.board.indexWhere((tile) => tile.pip);
      d.board[card] = ElementTile.fool;
      final shuffle = d.inspect([card])!;
      expect(
        shuffle.resolutions.first.targets.intersection({dog, home}),
        isEmpty,
      );
      expect(d.play([card]), isTrue);
      expect(d.animalCell, dog);
      expect(d.homeCell, home);
      checkCells(d);
    }
  });

  for (final route in [left, right, 'D1 C1;$left']) {
    test('reaches home across refill seeds via $route', () {
      for (var seed = 0; seed < 128; seed++) {
        final d = ElementDeal(puzzle, refillSeed: seed);
        for (final step in route.split(';')) {
          expect(d.finished, isFalse);
          expect(d.play(path(step)), isTrue, reason: '$step seed $seed');
          checkCells(d);
        }
        expect(d.companionHome, isTrue);
        expect(d.homeCell, board.parseCell('F7'));
        expect(d.finished, isFalse);
        expect(d.progress[ElementTile.cup], route == right ? 4 : 7);
      }
    });
  }
  test('a trace has to reach the door and cannot cross it', () {
    final d = ElementDeal(puzzle);
    expect(d.play(path('C6 C7 D7 E7 F7')), isFalse);
    expect(d.play(path('B1 B2 A2 A3')), isTrue);
    expect(d.play(path('A3 A4 B4 B5 B6')), isTrue);
    expect(d.inspect(path('B6 C6 C7 D7 E7 F7 F6')), isNull);
    expect(d.inspect(path('B6 C6 C7 D7 F7')), isNull);
    expect(d.inspect(path('C6 C7 D7 E7 F7')), isNull);
    final arrival = path('B6 C6 C7 D7 E7 F7');
    expect(d.options().map((move) => move.path), contains(equals(arrival)));
    expect(d.inspect(arrival)!.cells, path('C6 C7 D7 E7').toSet());
    expect(d.play(path('B6 C6 C7 D7 E7')), isTrue);
    expect(d.animalCell, board.parseCell('E7'));
    expect(d.companionHome, isFalse);
    expect(d.progress[ElementTile.cup], 7);
    checkCells(d);
    final door = path('E7 F7');
    expect(d.canEnterHome([door.first]), isTrue);
    expect(d.options().map((move) => move.path), contains(equals(door)));
    expect(d.play(door), isTrue);
    expect(d.moves, 4);
    expect(d.companionHome, isTrue);
    expect(d.progress[ElementTile.cup], 7);
  });
  test(
    'only crossing halfway can trigger an escape, even on a large trace',
    () {
      for (final remaining in [21, 15]) {
        final d = ElementDeal(puzzle);
        for (final step in left.split(';')) {
          expect(d.play(path(step)), isTrue);
        }
        d.progress[ElementTile.cup] = 38 - remaining;
        for (var i = 0; i < d.board.length; i++) {
          if (i != d.homeCell) d.board[i] = ElementTile.cup;
        }
        for (final cell in path('F6 E7')) {
          d.board[cell] = ElementTile.wand;
        }
        final trace = path(
          'A1 B1 C1 D1 E1 F1 F2 E2 D2 C2 B2 A2 A3 B3 C3 D3 E3 F3',
        );
        expect(d.play(trace.take(remaining - 3).toList()), isTrue);
        expect(38 - d.progress[ElementTile.cup]!, 3);
        expect(d.companionHome, remaining == 15);
        if (d.animalCell case final dog?) {
          expect(board.neighbours(d.homeCell!), isNot(contains(dog)));
        }
      }
    },
  );
  test('an escape never offers a one-stroke return, even around corners', () {
    var escapes = 0;
    for (var seed = 0; seed < 128; seed++) {
      final d = ElementDeal(puzzle, refillSeed: seed);
      for (final step in left.split(';')) {
        expect(d.play(path(step)), isTrue);
      }
      d.progress[ElementTile.cup] = 18;
      d.board[board.parseCell('A2')] = ElementTile.cup;
      d.board[board.parseCell('B2')] = ElementTile.cup;
      d.board[board.parseCell('D6')] = ElementTile.wild;
      expect(d.play(path('A2 B2')), isTrue);
      if (d.companionHome) continue;
      escapes++;
      final from = d.animalCell!;
      expect(d.distance(from, d.homeCell!), inInclusiveRange(4, 6));
      expect(d.wander!.first, d.homeCell);
      expect(d.wander!.last, from);
      expect(d.wander!.any(puzzle.masked.contains), isFalse);
      bool connects(List<int> cells) {
        for (final next in board.neighbours(cells.last)) {
          final extended = [...cells, next];
          if (!d.canExtendEscort(extended)) continue;
          if (next == d.homeCell || connects(extended)) return true;
        }
        return false;
      }

      expect(connects([from]), isFalse, reason: 'seed $seed');
      expect(
        d.options(traceDepth: 2, includeShapes: false).any(d.leadsCompanion),
        isTrue,
      );
    }
    expect(escapes, greaterThan(0));
  });
  test('a board connected all the way to the door keeps the puppy home', () {
    final d = ElementDeal(puzzle);
    for (final step in left.split(';')) {
      expect(d.play(path(step)), isTrue);
    }
    for (var i = 0; i < d.board.length; i++) {
      if (d.board[i].pip) d.board[i] = ElementTile.cup;
    }
    d.progress[ElementTile.cup] = 18;
    expect(d.play(path('A2 B2')), isTrue);
    expect(d.companionHome, isTrue);
    expect(d.wander, isNull);
  });
  test('no escape in the final five moves or on a winning clearance', () {
    for (final late in [false, true]) {
      final d = ElementDeal(puzzle);
      for (final step in left.split(';')) {
        expect(d.play(path(step)), isTrue);
      }
      for (final cell in path('C1 D1')) {
        d.board[cell] = ElementTile.cup;
      }
      d.progress[ElementTile.cup] = 18;
      final cups = d.options().firstWhere(
        (m) =>
            m.kind == ElementMove.trace &&
            d.board[m.path.first] == ElementTile.cup,
      );
      if (late) {
        d.moves = puzzle.limit - 6;
      } else {
        d.progress[ElementTile.cup] = 37;
      }
      expect(d.play(cups.path), isTrue);
      expect(d.companionHome, isTrue);
      expect(d.won, !late);
    }
  });
  test('a late first arrival never triggers an immediate escape', () {
    final d = ElementDeal(puzzle);
    for (final step in left.split(';').take(2)) {
      expect(d.play(path(step)), isTrue);
    }
    d.progress[ElementTile.cup] = 18;
    expect(d.play(path(left.split(';').last)), isTrue);
    expect(d.companionHome, isTrue);
    expect(d.play(d.options().first.path), isTrue);
    expect(d.companionHome, isTrue);
  });
}
