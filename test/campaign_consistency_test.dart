import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);

  ElementDeal replay(int number, int seed, String route) {
    final d = ElementDeal(catalog.puzzles[number - 1], refillSeed: seed);
    for (final step in route.split(';')) {
      expect(
        d.play(step.split(' ').map(d.size.parseCell).toList()),
        isTrue,
        reason: step,
      );
    }
    return d;
  }

  test('a surviving crystal cannot wash the Ink on 239', () {
    final d = replay(239, 1234, 'D3');
    expect(d.stains, contains(d.size.parseCell('B3')));
    expect(d.board[d.size.parseCell('B3')].pip, isTrue);
  });

  test('Echo cannot arm the trapped Seven on 138', () {
    final d = replay(138, 598442303, 'G3 H3;A3 A2;B4 A4;G4 G3');
    final cell = d.size.parseCell('D4');
    expect(d.vines, contains(cell));
    expect(d.board[cell].rank, 7);
    final shot = d.inspect(
      'G3 F3 E3'.split(' ').map(d.size.parseCell).toList(),
    )!;
    expect(shot.resolutions.first.pulse, isNot(contains(cell)));
  });

  test('Echo skips trapped pips but can use a neighbouring cut on 200', () {
    final d = replay(
      200,
      3767158369,
      'E3 D3;F5 F4;E2 E3;G5 F5 F4;B3 B2;C3 B3;B4 C4',
    );
    final at = d.size.parseCell;
    expect(d.vines, containsAll([at('G3'), at('H4')]));
    final path = 'B2 C3 B4 A3 B2'.split(' ').map(at).toList();
    final wave = d.inspect(path)!.resolutions.single;
    expect(wave.disappearing, contains(at('H5')));
    expect(wave.pulse, contains(at('H4')));
    expect(wave.pulse, isNot(contains(at('G3'))));
    expect(d.play(path), isTrue);
    expect(d.vines, contains(at('G3')));
    expect(d.board[at('G3')], ElementTile.coin);
  });

  test('a second effect reaches a crystal in the cutting wave', () {
    final d = replay(208, 856099210, 'E5 E6;G3 G2;C3 C2;D2 D1;B4 B5 C5 D5');
    final cell = d.size.parseCell('E6');
    expect(d.vines, contains(cell));
    expect(d.board[cell], ElementTile.phosphorusViolet);
    final path = 'C2 D3 C4 B3 C2'.split(' ').map(d.size.parseCell).toList();
    final wave = d.inspect(path)!.resolutions.single;
    expect(wave.vineHits, contains(cell));
    expect(wave.targets, contains(cell));
    expect(d.play(path), isTrue);
    expect(d.vines, isNot(contains(cell)));
    expect(d.board[cell], ElementTile.phosphorusBlack);
  });

  test('free openings count combinations and draw from the attempt seed', () {
    const route = 'B2 E2 E5 B5 B2';
    final a = replay(95, 3863995058, route);
    final b = replay(95, 1692623431, route);
    expect(a.board, isNot(b.board));
    expect(a.freeMoves, 1);
    expect(a.combinations, 1);
    expect(replay(95, 3863995058, route).board, a.board);
  });

  test('version 72 keeps the old opening until restart', () {
    final puzzle = catalog.puzzles[94];
    final path = 'B2 E2 E5 B5 B2'
        .split(' ')
        .map(puzzle.size.parseCell)
        .toList();
    final active = ActiveDeal.restore(
      jsonEncode([
        15,
        '095',
        [
          [path, false, false],
        ],
        3863995058,
        72,
        0,
        0,
        0,
        0,
        0,
        'standard',
        0,
        0,
        0,
        false,
      ]),
      catalog,
      94,
      null,
    )!;
    expect(active.elements.combinations, 0);
    active.restart();
    expect(active.elements.play(path), isTrue);
    expect(active.elements.combinations, 1);
  });

  test('only current move limits define star thresholds', () {
    for (final p in jsonDecode(source)['puzzles'] as List) {
      expect(p, isNot(contains('par')));
      expect(p, isNot(contains('twoStarMoves')));
    }
  });

  test('mixed fire availability starts at its registered action debut', () {
    final action = File('docs/levels/actions.csv')
        .readAsLinesSync()
        .singleWhere((r) => r.startsWith('spark,'));
    expect(
      catalog.puzzles.firstWhere((p) => p.elements.sulfurLines).id,
      action.split(',')[1],
    );
  });
}
