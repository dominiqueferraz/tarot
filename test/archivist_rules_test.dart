import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'current_clear.dart';

void main() {
  final data = jsonDecode(
    File('assets/puzzles/elements.json').readAsStringSync(),
  ) as Map;
  ElementDeal fixture(Map<String, ElementTile> pieces, {int? seed}) {
    final level = {
      ...(data['puzzles'] as List).singleWhere((p) => p['id'] == '075') as Map,
      'board': List.filled(6, 'CCCCCC'),
      'tuning': {},
      'maxRank': 5,
      'facing': {},
      'scrolls': [],
      'shutters': [],
      'gilding': false,
      'lesson': [],
      'openingValues': {},
      'goals': {'a': 99, 'u': 99, 'm': 99, 'r': 99},
      'saltEvery': 99,
      'sulfurEvery': 99,
      'popessArrival': 0,
      'foolArrival': 0,
      'magicianArrival': 0,
    };
    final puzzle = PuzzleCatalog.parse(
      jsonEncode({
        ...data,
        'diamondFrom': level['id'],
        'puzzles': [level],
      }),
    ).puzzles.single;
    final d = ElementDeal(puzzle, refillSeed: seed);
    for (final entry in pieces.entries) {
      d.board[d.size.parseCell(entry.key)] = entry.value;
    }
    return d;
  }

  List<int> path(ElementDeal d, String s) =>
      s.split(' ').map(d.size.parseCell).toList();

  test('two matching pips can hit every element and stage', () {
    for (final tile in ElementTile.values.where(
      (t) => t.coverElement || t.isIron,
    )) {
      final d = fixture({'C3': tile});
      final step = path(d, 'A3 B3 C3');
      expect(d.inspect(step.skip(1).toList()), isNull, reason: tile.name);
      expect(d.endsOnElement(step), isTrue, reason: tile.name);
      expect(
        d.inspect(step)?.firstImpact,
        contains(step.last),
        reason: tile.name,
      );
      expect(d.play(step), isTrue, reason: tile.name);
      if (tile == ElementTile.mercury) {
        expect(d.progress[tile], 1, reason: tile.name);
      }
    }
  });

  test('each pair of traceable elements sparks in either direction', () {
    final elements = ElementTile.values.where((tile) => tile.traceableElement);
    for (final a in elements) {
      for (final b in elements) {
        if (a.base == b.base) continue;
        final d = fixture({'C2': a, 'D2': b});
        final stroke = path(d, 'C2 D2');
        expect(d.canContinueElementStroke(stroke), isTrue);
        final action = d.inspect(stroke)!;
        expect(action.kind, ElementMove.spark);
        expect(action.cells, stroke.toSet());
        expect(d.inspect(stroke.reversed.toList())!.cells, action.cells);
        expect(d.play(stroke), isTrue);
        for (final (i, tile) in [a, b].indexed) {
          expect(
            action.resolutions.first.disappearing.contains(stroke[i]),
            tile.hits == 1,
            reason: '${a.name} and ${b.name}, ${tile.name}',
          );
          expect(
            d.progress[tile.goalKey] ?? 0,
            tile.hits == 1 && d.level.goals.containsKey(tile.goalKey) ? 1 : 0,
            reason: '${a.name} and ${b.name}, ${tile.name}',
          );
        }
      }
    }
  });

  test('mixed fire follows branches around corners and stops at gaps and diagonals', () {
    final d = fixture({
      'B2': ElementTile.copperIngot,
      'C2': ElementTile.mercury,
      'D2': ElementTile.salt,
      'D3': ElementTile.sulfur,
      'E2': ElementTile.mercury,
      'F2': ElementTile.water,
      'E1': ElementTile.copperOre,
      'F1': ElementTile.sulfur,
      'A3': ElementTile.sulfur,
      'D5': ElementTile.salt,
    });
    final stroke = path(d, 'B2 C2 D2 D3');
    final action = d.inspect(stroke)!;
    expect(action.cells, path(d, 'B2 C2 D2 D3 E2 E1 F1').toSet());
    expect(d.inspect(path(d, 'C2 D2'))!.cells, action.cells);
    expect(d.inspect(path(d, 'D2 D3'))!.firstImpact, action.cells);
    expect(d.play(stroke), isTrue);
    expect(d.progress[ElementTile.mercury], 2);
  });

  test('stages and wildcards never create another element', () {
    final d = fixture({
      'B2': ElementTile.copperOre,
      'C2': ElementTile.moltenCopper,
      'D2': ElementTile.copperIngot,
      'B3': ElementTile.salt,
      'C3': ElementTile.wild,
      'D3': ElementTile.crystal,
    });
    expect(d.inspect(path(d, 'B2 C2 D2'))!.kind, ElementMove.trace);
    expect(d.inspect(path(d, 'B3 C3 D3'))!.kind, ElementMove.trace);
    expect(d.inspect(path(d, 'B3 C3 C2'))!.kind, ElementMove.spark);
    expect(d.inspect(path(d, 'C2 C3 B3'))!.kind, ElementMove.spark);
    expect(d.inspect(path(d, 'B2 C2 C3 B3 B2')), isNull);
  });

  test('Mercury converts a pip and leaves Salt and burning Sulfur alone', () {
    final d = fixture({
      'B6': ElementTile.mercury,
      'A6': ElementTile.crystal,
      'D6': ElementTile.mercury,
      'E6': ElementTile.burning,
      'A4': ElementTile.salt,
      'A3': ElementTile.salt,
      'A2': ElementTile.semi,
      'D5': ElementTile.cup3,
    });
    expect(d.inspect(path(d, 'A6 B6'))!.kind, ElementMove.spark);
    expect(d.inspect(path(d, 'D6 E6'))!.kind, ElementMove.spark);
    final route = path(d, 'F1 F2');
    final before = List.of(d.board);
    expect(d.inspect(route), isNotNull);
    expect(d.board, before);
    expect(d.moves, 0);
    expect(d.lastSpread, isNull);
    expect(d.play(route, showSpread: true), isTrue);
    final predicted = d.lastSpread!;
    for (final loc in ['A4', 'A3', 'A2']) {
      expect(d.board[d.size.parseCell(loc)].grain, isTrue, reason: loc);
    }
    expect(predicted.converted, {d.size.parseCell('C6')});
    expect(predicted.explosions, isEmpty);
    expect(d.board[d.size.parseCell('A6')], ElementTile.crystal);
    for (final loc in ['C6', if (predicted.evaporated == null) 'B6', 'D6']) {
      expect(d.board[d.size.parseCell(loc)], ElementTile.mercury, reason: loc);
    }
    expect(d.board[d.size.parseCell('D5')], ElementTile.cup3);
    expect(d.board[d.size.parseCell('B5')], ElementTile.cup);
    expect(d.board.contains(ElementTile.burning), isFalse);
    expect(d.progress, isEmpty);
  });

  test('the whole board shares one conversion per move', () {
    final d = fixture({
      'A2': ElementTile.mercury,
      'B6': ElementTile.mercury,
      'A6': ElementTile.semi,
      'C6': ElementTile.salt,
    });
    for (final stroke in ['F1 F2', 'E1 E2', 'D1 D2']) {
      expect(d.play(path(d, stroke), showSpread: true), isTrue);
      final spread = d.lastSpread!;
      final source = spread.board.indexOf(ElementTile.mercury);
      final target = d.size
          .neighbours(source)
          .firstWhere((i) => spread.board[i].pip);
      expect(spread.converted, {target});
      if (spread.evaporated != null) expect(spread.evaporated, source);
    }
  });

  test('only the successful source may evaporate, without credit or another spread', () {
    var evaporations = 0;
    for (var seed = 0; seed < 512; seed++) {
      final d = fixture({
        'A6': ElementTile.mercury,
        'E6': ElementTile.mercury,
        'A5': ElementTile.cup3,
      }, seed: seed);
      final step = path(d, 'F1 F2');
      expect(d.play(step, showSpread: true), isTrue);
      final spread = d.lastSpread!;
      expect(spread.converted, {d.size.parseCell('B6')});
      expect(spread.flames, isEmpty);
      expect(d.progress[ElementTile.mercury], isNull);
      expect(d.board[d.size.parseCell('B6')], ElementTile.mercury);
      expect(d.board[d.size.parseCell('E6')], ElementTile.mercury);
      final source = d.size.parseCell('A6');
      if (spread.evaporated == null) {
        expect(d.board[source], ElementTile.mercury);
      } else {
        evaporations++;
        expect(spread.evaporated, source);
        expect(d.board[source], ElementTile.cup3);
      }
    }
    expect(evaporations / 512, closeTo(.75, .06));
  });

  test('a blocked bead cannot evaporate', () {
    final d = fixture({
      'A6': ElementTile.mercury,
      'A5': ElementTile.cup3,
      'B6': ElementTile.salt,
    });
    expect(d.play(path(d, 'F1 F2'), showSpread: true), isTrue);
    expect(d.lastSpread, isNull);
    expect(d.board[d.size.parseCell('A6')], ElementTile.mercury);
  });

  test(
    '052 teaches the pair before evaporation starts on independent play',
    () {
      final p = PuzzleCatalog.parse(jsonEncode(data)).puzzles
          .singleWhere((p) => p.id == '052');
      final outcomes = <bool>{};
      final arrivals = <String>{};
      for (var seed = 0; seed < 64; seed++) {
        final d = ElementDeal(p, refillSeed: seed);
        final quiet = ElementDeal(p, refillSeed: seed);
        for (final step in p.elements.guide) {
          expect(d.play(step, showSpread: true), isTrue);
          expect(quiet.play(step), isTrue);
          expect(d.lastSpread?.evaporated, isNull);
          if (d.moves == 1) {
            expect(d.lastSpread!.converted, {d.size.parseCell('B6')});
            arrivals.add(d.board.take(9).join());
          }
        }
        expect(d.progress[ElementTile.mercury], 2);
        for (final state in [d, quiet]) {
          state.board[state.size.parseCell('C6')] = ElementTile.mercury;
          state.board[state.size.parseCell('B6')] = ElementTile.coin;
        }
        final move = d.options().firstWhere(
          (m) =>
              m.kind == ElementMove.trace &&
              m.path.every((i) => d.board[i].pip && d.size.columnOf(i) > 2),
        );
        expect(d.play(move.path, showSpread: true), isTrue);
        expect(quiet.play(move.path), isTrue);
        expect(quiet.board, d.board);
        outcomes.add(d.lastSpread!.evaporated != null);
      }
      expect(arrivals.length, greaterThan(1));
      expect(outcomes, {true, false});
    },
  );

  test('a falling bead converts a pip beside Salt', () {
    final d = fixture({
      'B6': ElementTile.cup2,
      'C5': ElementTile.mercury,
      'D6': ElementTile.semi,
      'F6': ElementTile.salt,
    });
    expect(d.play(path(d, 'B6'), showSpread: true), isTrue);
    final spread = d.lastSpread!;
    expect(spread.board[d.size.parseCell('C6')], ElementTile.mercury);
    expect(spread.converted, {d.size.parseCell('B6')});
    expect(spread.converted, isNot(contains(d.size.parseCell('F6'))));
    expect(spread.explosions, isEmpty);
    expect(d.progress[ElementTile.salt], isNull);
  });

  test('one spread and one quarter turn even when a Five fires a chain', () {
    final d = fixture({
      'A6': ElementTile.mercury,
      'D6': ElementTile.popessRow,
      'E2': ElementTile.cup5,
      'F3': ElementTile.sword2,
    });
    final tap = path(d, 'E2');
    final shot = d.inspect(tap)!;
    expect(
      shot.resolutions.first.footprint,
      path(d, 'D1 E1 F1 D2 F2 D3 E3 F3').toSet(),
    );
    expect(shot.resolutions.length, 2);
    expect(d.play(tap, showSpread: true), isTrue);
    expect(d.lastSpread!.converted, hasLength(1));
    expect(
      d.board.where((t) => t == ElementTile.mercury).length,
      d.lastSpread!.evaporated == null ? 2 : 1,
    );
    expect(d.board[d.size.parseCell('D6')], ElementTile.popessColumn);
    expect(d.moves, 1);
  });

  test('the cracked blank fires once at its original height before the pip below falls', () {
    final d = fixture({
      'C3': ElementTile.cracked,
      'B2': ElementTile.mercury,
      'C4': ElementTile.cup,
      'B4': ElementTile.cup,
      'A4': ElementTile.cup,
    });
    final stroke = path(d, 'A4 B4 C4 C3');
    final shot = d.inspect(stroke)!;
    expect(shot.kind, ElementMove.crackFire);
    expect(shot.resolutions.single.origin, d.size.parseCell('C3'));
    expect(shot.firstImpact, containsAll(path(d, 'B2 A4 B4 C4')));
    expect(shot.resolutions.single.footprint, path(d, 'B2 D2 B4 D4').toSet());
    expect(d.play(stroke), isTrue);
    expect(d.progress[ElementTile.mercury], 1);
    expect(d.board.any((t) => t.rank == 3), isFalse);
    expect(d.moves, 1);
  });

  test(
    'a missed opportunity permits a pip conversion and a winning recovery',
    () {
      final puzzles = PuzzleCatalog.parse(jsonEncode(data)).puzzles
          .where((p) => p.scene.isArchive);
      for (final p in puzzles) {
        if (!p.elements.goals.containsKey(ElementTile.mercury)) continue;
        findCurrentClear(
          p,
          accepts: (clear) {
            var recovered = false;
            final d = ElementDeal(p, refillSeed: clear.seed);
            for (final cells in clear.steps) {
              final action = d.inspect(cells)!;
              final missed =
                  d.lesson == null &&
                  d.options().any((other) => d.gains(other) > d.gains(action));
              expect(d.play(cells, showSpread: true), isTrue);
              final spread = d.lastSpread;
              recovered |=
                  missed &&
                  spread != null &&
                  spread.converted.any((i) => spread.board[i].pip) &&
                  d.outstanding > 0 &&
                  (!d.level.goals.containsKey(ElementTile.salt) ||
                      (d.progress[ElementTile.salt] ?? 0) <
                          d.level.goals[ElementTile.salt]!);
            }
            return recovered && d.won;
          },
        );
      }
    },
  );

  test('every archive deal retries from its opening and reproduces a sampled supply', () {
    final puzzles = PuzzleCatalog.parse(jsonEncode(data)).puzzles
        .where((p) => p.scene.isArchive);
    final silhouettes = <String>{};
    for (final p in puzzles) {
      final l = p.elements;
      final shape = l.opening
          .map(
            (t) => t == ElementTile.water
                ? '.'
                : t == ElementTile.stone
                ? '#'
                : 'x',
          )
          .join();
      expect(silhouettes.add('${p.size.columns}:$shape'), isTrue, reason: p.id);
      final seed = int.parse(p.id);
      final fresh = ElementDeal(p, refillSeed: seed),
          retry = ElementDeal(p, refillSeed: seed);
      for (final stroke in sampleMoves(p, seed)) {
        expect(retry.play(stroke, showSpread: true), isTrue);
        expect(fresh.play(stroke), isTrue);
        expect(retry.board, fresh.board, reason: p.id);
        expect(retry.progress, fresh.progress);
        expect(retry.arrivals, fresh.arrivals);
      }
      expect(retry.finished, isTrue);
      expect(retry.won, fresh.won);
    }
  });

  test('the teaching windows offer a choice of orientation and of fill', () {
    ElementDeal open(String id) {
      final row = Map<String, dynamic>.from(data['puzzles'][int.parse(id) - 1]);
      row['goals'] = {...row['goals'] as Map, 'S': 15};
      final d = ElementDeal(
        PuzzleCatalog.parse(
          jsonEncode({
            ...data,
            'diamondFrom': id,
            'puzzles': [row],
          }),
        ).puzzles.single,
      );
      final at = d.size.parseCell;
      if (id == '071') {
        d.board[at('C4')] = ElementTile.sword;
      } else {
        for (final cell in path(d, 'H4 H3 G3 F3')) {
          d.board[cell] = ElementTile.wand;
        }
        d.board[at('F4')] = ElementTile.blank;
      }
      return d;
    }

    final now = open('071'), later = open('071');
    expect(
      now.inspect(path(now, 'D4'))!.firstImpact,
      contains(now.size.parseCell('E4')),
    );
    expect(now.play(path(now, 'D4')), isTrue);
    expect(now.progress[ElementTile.sword], greaterThan(0));
    expect(later.play(path(later, 'B1 C1')), isTrue);
    expect(later.board[later.size.parseCell('D4')], ElementTile.popessColumn);
    expect(
      later.inspect(path(later, 'D4'))!.firstImpact,
      contains(later.size.parseCell('D7')),
    );
    for (final (s, rank) in [('H3 G3 F3 F4', 3), ('H4 H3 G3 F3 F4', 4)]) {
      final d = open('074');
      expect(d.inspect(path(d, s))!.kind, ElementMove.make);
      expect(d.play(path(d, s)), isTrue);
      expect(d.board[d.formedAt!].rank, rank);
    }
  });
}
