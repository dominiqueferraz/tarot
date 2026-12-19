import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/stroke.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final puzzles = PuzzleCatalog.parse(source).puzzles;

  test('forced hints are followed and snapshots survive engine turns', () {
    final deal = ElementDeal(puzzles.first);
    final snapshot = visible(deal);
    final opening = List.of(deal.board);
    for (final p in Persona.values) {
      expect(BlindPlayer(p, 12).choose(snapshot), deal.lesson);
    }
    expect(deal.play(snapshot.hint!), isTrue);
    expect(snapshot.board, opening);
    expect(snapshot.moves, deal.remaining + 1);
    expect(() => snapshot.board.clear(), throwsUnsupportedError);
    expect(() => snapshot.goals.clear(), throwsUnsupportedError);
    expect(() => snapshot.hint!.clear(), throwsUnsupportedError);
  });

  test('a different hidden refill seed cannot change the first choice', () {
    final index = puzzles.indexWhere((p) => p.elements!.guide.isEmpty);
    final data = jsonDecode(source);
    data['puzzles'][index]['seed'] += 123;
    final altered = PuzzleCatalog.parse(jsonEncode(data)).puzzles[index];
    final a = visible(ElementDeal(puzzles[index]));
    final b = visible(ElementDeal(altered));
    expect(a.hint, isNull);
    for (final profile in Persona.values) {
      for (var seed = 0; seed < 16; seed++) {
        final gesture = BlindPlayer(profile, seed).choose(a);
        expect(gesture, isNotNull);
        expect(BlindPlayer(profile, seed).choose(b), gesture);
      }
    }
  });

  test('the player finds unlockable gestures using tiles alone', () {
    List<List<int>> scan(
      List<Tile> board, {
      int rank = 0,
      bool diamonds = false,
    }) {
      final view = (
        size: const BoardSize(3, 3),
        board: board,
        goals: {Tile.cup: 3},
        moves: 5,
        hint: null,
        optional: false,
        rank: rank,
        diamonds: diamonds,
        sparks: false,
        anchored: <int>{},
      );
      final paths = <List<int>>[];
      final player = BlindPlayer(Persona.expert, 2);
      while (paths.length < 40) {
        final next = player.choose(view, rejected: paths);
        if (next == null) return paths;
        paths.add(next);
      }
      fail('Repeated a rejected gesture');
    }

    const c = Tile.cup, x = Tile.water;
    const diamond = [x, c, x, c, x, c, x, c, x];
    expect(scan(diamond), isEmpty);
    expect(
      scan([c, c, Tile.stampedCup, x, x, x, x, x, x], rank: 2),
      contains(equals([0, 1, 2])),
    );
    expect(
      scan([c, c, Tile.stampedWand, x, x, x, x, x, x], rank: 2),
      isNot(contains(equals([0, 1, 2]))),
    );
    expect(
      scan([Tile.lovers, x, x, x, x, x, x, x, Tile.cup8], rank: 8),
      contains(equals([0, 8])),
    );
    expect(scan(diamond, diamonds: true), [
      [1, 5, 7, 3, 1],
    ]);
    const blank = [c, c, Tile.blank, x, x, x, x, x, x];
    expect(scan(blank), isNot(contains(equals([0, 1, 2]))));
    expect(scan(blank, rank: 2), contains(equals([0, 1, 2])));
    expect(
      scan([c, c, x, c, c, x, x, x, x]),
      contains(equals([0, 1, 4, 3, 0])),
    );
    expect(scan([c, x, c, x, x, x, c, x, c]), isEmpty);
  });

  test('interest keeps long builds in contention without forcing them', () {
    final view = (
      size: const BoardSize(6, 3),
      board: [
        Tile.cup,
        Tile.cup,
        Tile.cup,
        Tile.cup,
        Tile.blank,
        Tile.water,
        ...List.filled(12, Tile.coin2),
      ],
      goals: {Tile.four: 1},
      moves: 6,
      hint: null,
      optional: false,
      rank: 4,
      diamonds: false,
      sparks: false,
      anchored: <int>{},
    );
    int fills(bool engaged) {
      var built = 0;
      for (var seed = 0; seed < 256; seed++) {
        final player = BlindPlayer(
          Persona.average,
          seed,
          interest: engaged ? 100 : 0,
        );
        final move = player.choose(view)!;
        if (move.last == 4) {
          expect(move, [0, 1, 2, 3, 4]);
          built++;
        }
      }
      return built;
    }

    final interested = fills(true);
    expect(interested, greaterThan(fills(false)));
    expect(interested, lessThan(256));
  });

  test(
    'interest preserves guides and resolves the late campaign at every skill',
    () {
      for (final p in Persona.values) {
        final player = BlindPlayer(p, 33, interest: 100);
        final opening = visible(ElementDeal(puzzles.first));
        expect(player.choose(opening), opening.hint);
        for (final puzzle in puzzles.skip(99)) {
          player.beginDeal(33);
          final run = playBlind(puzzle, player);
          expect(run.left.isEmpty, run.stars > 0);
          if (run.stars == 0) expect(run.moves, puzzle.limit);
        }
      }
    },
  );

  test('partial interest replays with a separate seeded attention draw', () {
    final puzzle = puzzles.last;
    final player = BlindPlayer(Persona.average, 7, interest: 50);
    final a = playBlind(puzzle, player);
    final b = playBlind(puzzle, BlindPlayer(Persona.average, 7, interest: 50));
    expect(
      [a.moves, a.stars, a.left, a.rejected],
      [b.moves, b.stars, b.left, b.rejected],
    );
  });

  test('every persona can finish every deal and replay deterministically', () {
    for (final p in Persona.values) {
      final persistent = BlindPlayer(p, 4);
      for (final puzzle in puzzles) {
        persistent.beginDeal(4);
        final run = playBlind(puzzle, persistent);
        expect(run.moves, lessThanOrEqualTo(puzzle.limit));
        expect(run.left.isEmpty, run.stars > 0);
        if (run.stars == 0) expect(run.moves, puzzle.limit);
      }
      final a = playBlind(puzzles.last, BlindPlayer(p, 300));
      final b = playBlind(puzzles.last, BlindPlayer(p, 300));
      expect(
        [a.moves, a.stars, a.left, a.rejected],
        [b.moves, b.stars, b.left, b.rejected],
      );
    }
  });
}
