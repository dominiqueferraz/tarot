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

  test('a direct hit washes Ink independently of the covered piece on 239', () {
    final d = ElementDeal(catalog.puzzles[238], refillSeed: 1234);
    final cell = d.size.parseCell('C3');
    expect(d.stains, contains(cell));
    d.board[d.size.parseCell('C1')] = d.board[d.size.parseCell('C2')] =
        ElementTile.wand;
    d.board[cell] = ElementTile.crystal;
    expect(d.play(['C1', 'C2', 'C3'].map(d.size.parseCell).toList()), isTrue);
    expect(d.stains, isNot(contains(cell)));
    expect(d.board[cell], ElementTile.crystal);
  });

  test('Echo skips trapped cards even beside the ringing trace', () {
    final d = ElementDeal(catalog.puzzles[199]);
    final at = d.size.parseCell;
    final trapped = at('C4');
    d.board[trapped] = ElementTile.wand7;
    d.vines.add(trapped);
    final path = [at('B5'), at('C5'), at('D5')];
    d.board[path.first] = d.board[path[1]] = ElementTile.wand;
    final wave = d.inspect(path)!.resolutions.first;
    expect(wave.pulse, isNotEmpty);
    expect(wave.pulse, isNot(contains(trapped)));
    expect(wave.vineHits, isNot(contains(trapped)));
    expect(d.play(path), isTrue);
    expect(d.vines, contains(trapped));
    expect(d.board[trapped], ElementTile.wand7);
  });

  test('a direct cut leaves the covered crystal intact', () {
    final d = ElementDeal(catalog.puzzles[207]);
    final at = d.size.parseCell;
    final cell = at('E6');
    d.vines.add(cell);
    d.board[cell] = ElementTile.phosphorusViolet;
    d.board[at('C6')] = d.board[at('D6')] = ElementTile.coin;
    final path = [at('C6'), at('D6'), cell];
    expect(d.inspect(path)!.resolutions.first.vineHits, contains(cell));
    expect(d.play(path), isTrue);
    expect(d.vines, isNot(contains(cell)));
    expect(d.board, contains(ElementTile.phosphorusViolet));
  });

  test('free openings count combinations and draw from the attempt seed', () {
    const route = 'B3 D3 D6 B6 B3';
    final a = replay(8, 3863995058, route);
    final b = replay(8, 1692623431, route);
    expect(a.board, isNot(b.board));
    expect(a.freeMoves, 1);
    expect(a.combinations, 1);
    expect(replay(8, 3863995058, route).board, a.board);
  });

  test('version 72 keeps the old opening until restart', () {
    final puzzle = catalog.puzzles[94];
    final path = 'B2 E2 E5 B5 B2'
        .split(' ')
        .map(catalog.savedDealPuzzle(puzzle, 72).size.parseCell)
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
    expect(active.elements.level, same(puzzle.elements));
    expect(active.elements.play(active.elements.lesson!), isTrue);
    expect(active.elements.moves, 1);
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
