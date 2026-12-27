import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'archivist_replays.dart';

void main() {
  final data = jsonDecode(
    File('assets/puzzles/elements.json').readAsStringSync(),
  ) as Map;
  ElementDeal fixture(Map<String, ElementTile> pieces) {
    final level = {
      ...(data['puzzles'] as List).singleWhere((p) => p['id'] == '075') as Map,
      'board': List.filled(6, 'CCCCCC'),
      'facing': {},
      'lesson': [],
      'openingValues': {},
      'goals': {'a': 99, 'u': 99, 'm': 99, 'r': 99, '3': 99, '5': 99},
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
    final d = ElementDeal(puzzle);
    for (final entry in pieces.entries) {
      d.board[d.size.parseCell(entry.key)] = entry.value;
    }
    return d;
  }

  List<int> path(ElementDeal d, String s) =>
      s.split(' ').map(d.size.parseCell).toList();

  test('each pair of traceable elements sparks in either direction', () {
    const elements = [
      ElementTile.salt,
      ElementTile.burning,
      ElementTile.mercury,
      ElementTile.moltenCopper,
    ];
    for (final a in elements) {
      for (final b in elements) {
        if (a == b) continue;
        final d = fixture({'C2': a, 'D2': b});
        final stroke = path(d, 'C2 D2');
        expect(d.canContinueElementStroke(stroke), isTrue);
        final action = d.inspect(stroke)!;
        expect(action.kind, ElementMove.spark);
        expect(action.cells, stroke.toSet());
        expect(d.inspect(stroke.reversed.toList())!.cells, action.cells);
        expect(d.play(stroke), isTrue);
        expect(d.progress[a.base], 1);
        expect(d.progress[b.base], 1);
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
    expect(d.inspect(path(d, 'B3 C3 C2')), isNull);
    expect(d.inspect(path(d, 'C2 C3 B3')), isNull);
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
    final predicted = d.previewSpread(d.inspect(route)!)!;
    expect(d.board, before);
    expect(d.moves, 0);
    expect(d.lastSpread, isNull);
    expect(d.play(route, showSpread: true), isTrue);
    expect(d.lastSpread!.converted, predicted.converted);
    expect(d.lastSpread!.flames, predicted.flames);
    expect(d.lastSpread!.explosions, predicted.explosions);
    for (final loc in ['A4', 'A3', 'A2']) {
      expect(d.board[d.size.parseCell(loc)].grain, isTrue, reason: loc);
    }
    expect(predicted.converted, {d.size.parseCell('C6')});
    expect(predicted.explosions, isEmpty);
    expect(d.board[d.size.parseCell('A6')], ElementTile.crystal);
    for (final loc in ['C6', 'B6', 'D6']) {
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
    for (final (stroke, target) in [
      ('F1 F2', 'B2'),
      ('E1 E2', 'A1'),
      ('D1 D2', 'B1'),
    ]) {
      final route = path(d, stroke);
      final expected = {d.size.parseCell(target)};
      expect(d.previewSpread(d.inspect(route)!)!.converted, expected);
      expect(d.play(route, showSpread: true), isTrue);
      expect(d.lastSpread!.converted, expected);
    }
  });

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
    expect(d.play(tap), isTrue);
    expect(d.progress[ElementTile.five], 1);
    expect(d.board.where((t) => t == ElementTile.mercury).length, 2);
    expect(d.board[d.size.parseCell('D6')], ElementTile.popessColumn);
    expect(d.moves, 1);
  });

  test(
    'matching terminal trace, numbered hit and sweep each leave the thawed pip',
    () {
      for (final route in ['B6 C6', 'C5', 'A6']) {
        final d = fixture({
          'C6': ElementTile.frozenCup,
          'A6': ElementTile.popessRow,
          'C5': ElementTile.wand2,
          'D6': ElementTile.wand,
        });
        expect(d.inspect(path(d, 'D6 C6')), isNull);
        expect(d.inspect(path(d, 'B6 C6 D6')), isNull);
        expect(d.play(path(d, route)), isTrue);
        expect(d.board[d.size.parseCell('C6')], ElementTile.cup);
      }
    },
  );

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
    expect(d.progress[ElementTile.three], 1);
    expect(d.board.any((t) => t.rank == 3), isFalse);
    expect(d.moves, 1);
  });

  test(
    'a missed opportunity permits a pip conversion and a winning recovery',
    () {
      final puzzles = PuzzleCatalog.parse(
        jsonEncode(data),
        companions: false,
      ).puzzles.where((p) => p.scene.isArchive);
      for (final p in puzzles) {
        final route = archivistReplays[p.id]!['spillRecovery'];
        if (route == null) continue;
        var recovered = false;
        final d = ElementDeal(p);
        for (final move in route.split(';')) {
          final cells = path(d, move);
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
              (d.progress[ElementTile.salt] ?? 0) <
                  d.level.goals[ElementTile.salt]!;
        }
        expect((recovered, d.won), (true, true), reason: p.id);
      }
    },
  );

  test('every archive deal retries from its opening and reproduces its winning supply', () {
    final puzzles = PuzzleCatalog.parse(
      jsonEncode(data),
      companions: false,
    ).puzzles.where((p) => p.scene.isArchive);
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
      final loss = ElementDeal(p);
      for (final step in archivistReplays[p.id]!['loss']!.split(';')) {
        expect(loss.play(path(loss, step)), isTrue);
      }
      expect(loss.remaining, 0);
      expect(loss.won, isFalse);
      final fresh = ElementDeal(p), retry = ElementDeal(p);
      for (final step in archivistReplays[p.id]!['clear']!.split(';')) {
        final stroke = path(retry, step);
        expect(retry.play(stroke, showSpread: true), isTrue);
        expect(fresh.play(stroke), isTrue);
        expect(retry.board, fresh.board, reason: p.id);
        expect(retry.progress, fresh.progress);
        expect(retry.arrivals, fresh.arrivals);
      }
      expect(retry.won, isTrue);
    }
  });

  test('each dealt trump can be used or saved in free play', () {
    final puzzles = PuzzleCatalog.parse(
      jsonEncode(data),
      companions: false,
    ).puzzles.where((p) => p.scene.isArchive);
    for (final p in puzzles) {
      for (final (name, offered, kind) in [
        (
          'Fool',
          p.elements.opening.contains(ElementTile.fool),
          ElementMove.renew,
        ),
        (
          'Magician',
          p.elements.opening.contains(ElementTile.magician),
          ElementMove.transmute,
        ),
        (
          'Popess',
          p.elements.opening.any((tile) => tile.popess),
          ElementMove.sweep,
        ),
      ]) {
        if (!offered) continue;
        for (final fire in [true, false]) {
          final d = ElementDeal(p);
          var seen = false, used = false;
          final key = fire ? 'with$name' : 'without$name';
          final route = archivistReplays[p.id]?[key];
          expect(route, isNotNull, reason: 'Missing replay for ${p.id} $key');
          for (final step in route!.split(';')) {
            final s = path(d, step);
            if (d.lesson == null || d.level.optionalGuide) {
              seen |= d.board.any(
                (t) => switch (kind) {
                  ElementMove.sweep => t.popess,
                  ElementMove.renew => t == ElementTile.fool,
                  _ => t == ElementTile.magician,
                },
              );
              used |= d.inspect(s)!.kind == kind;
            }
            expect(d.play(s), isTrue);
          }
          expect(
            (seen, used, d.won),
            (true, fire, true),
            reason: '${p.id} $key',
          );
        }
      }
    }
  });

  test('the teaching windows offer a choice of orientation and of fill', () {
    final catalog = PuzzleCatalog.parse(jsonEncode(data));
    ElementDeal open(String id) =>
        ElementDeal(catalog.puzzles.singleWhere((p) => p.id == id));
    final now = open('066'), later = open('066');
    expect(
      now.inspect(path(now, 'C4'))!.firstImpact,
      contains(now.size.parseCell('E4')),
    );
    expect(now.play(path(now, 'C4')), isTrue);
    expect(now.progress[ElementTile.sulfur], greaterThan(0));
    expect(later.play(path(later, 'A2 A3')), isTrue);
    expect(later.board[later.size.parseCell('C4')], ElementTile.popessColumn);
    expect(
      later.inspect(path(later, 'C4'))!.firstImpact,
      contains(later.size.parseCell('C6')),
    );
    for (final (s, hit) in [('A4 B4 C4 D4', 'E5'), ('E1 D1 D2 D3 D4', 'F4')]) {
      final d = open('071');
      expect(
        d.inspect(path(d, s))!.firstImpact,
        contains(d.size.parseCell(hit)),
      );
      expect(d.play(path(d, s)), isTrue);
    }
  });
}
