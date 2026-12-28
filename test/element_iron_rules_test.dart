import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void main() {
  final rules = jsonDecode(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  )['rules'];
  ElementDeal fixture(List<String> rows, {Map<String, int> ranks = const {}}) {
    return ElementDeal(
      PuzzleCatalog.parse(
        jsonEncode({
          'version': 3,
          'rules': rules,
          'diamondFrom': '101',
          'puzzles': [
            {
              'id': '101',
              'scene': 'farBank',
              'textKey': 'gatedCrossing',
              'board': rows,
              'openingValues': ranks,
              'lesson': [],
              'goals': {'I': 2, if (rows.first.contains('p')) 'p': 1},
              'moves': 20,
              'par': 10,
              'seed': 4567,
              'maxRank': 6,
              'saltEvery': 5,
              'foolArrival': 0,
              'sulfurLines': true,
            },
          ],
        }),
      ).puzzles.single,
    );
  }

  test('a suit pair can end on any element for one hit', () {
    for (final symbol in 'aeumrn~IJtzpq@+'.split('')) {
      final deal = fixture([
        'SS${symbol}SS',
        'WCOSC',
        'ICOWI',
        'WSOCC',
        'OSWCC',
      ]);
      if (symbol == 'e') deal.board[2] = ElementTile.crystal;
      final trace = [0, 1, 2];
      expect(deal.inspect([1, 2]), isNull, reason: symbol);
      expect(deal.inspect([...trace, 3]), isNull, reason: symbol);
      expect(deal.inspect([0, 1, 7]), isNull, reason: symbol);
      expect(deal.inspect(trace)?.kind, ElementMove.trace, reason: symbol);
      expect(
        deal.options(traceDepth: 2).map((move) => move.path),
        contains(equals(trace)),
        reason: symbol,
      );
      expect(
        deal.inspect(trace)!.firstImpact,
        containsAll(trace),
        reason: symbol,
      );
      if (symbol == 't') expect(deal.inspect(trace)!.firstImpact, contains(4));
      expect(deal.play(trace), isTrue, reason: symbol);
      expect(deal.moves, 1);
      if (symbol == 'I') expect(deal.board[2], ElementTile.warpedIron);
      if (symbol == 'e') expect(deal.board[2].hits, 2);
    }
  });

  test(
    'a suit trace hits only its endpoint without igniting its neighbours',
    () {
      final deal = fixture(['SSauS', 'WCOSC', 'ICOWI', 'WSOCC', 'OSWCC']);
      expect(deal.inspect([0, 1])!.firstImpact, {0, 1});
      expect(deal.inspect([0, 1, 2])!.firstImpact, {0, 1, 2});
      expect(deal.inspect([0, 1, 2, 3]), isNull);
      expect(deal.inspect([2, 1, 0]), isNull);
      expect(deal.inspect([2, 3])!.kind, ElementMove.spark);
    },
  );

  test(
    'Purification hits exposed elements and keeps the ordinary suit clear',
    () {
      final deal = fixture(['I#2j.B', 'SSCWS', 'SCICS', 'SSCWS', 'JaCSW']);
      final at = deal.size.parseCell;
      final path = 'C2 D3 C4 B3 C2'.split(' ').map(at).toList();
      final move = deal.inspect(path)!;
      expect(
        move.firstImpact,
        'E1 C2 B3 D3 C4 B5 C5'.split(' ').map(at).toSet(),
      );
      expect(deal.gains(move), 0);
      expect(deal.play(path), isTrue);
      expect(deal.wallStrengthAt(at('B1')), 2);
      expect(deal.board[at('A1')], ElementTile.iron);
      expect(deal.board[at('C3')], ElementTile.iron);
      expect(deal.board[at('A5')], ElementTile.warpedIron);
      expect(deal.board.where((tile) => tile.frozen), isNotEmpty);
      expect(deal.rooted, isEmpty);
      expect(deal.board[at('D1')], ElementTile.water);
      expect(deal.board[at('B5')].grain, isFalse);
      expect(move.resolutions.first.disappearing, contains(at('C5')));
    },
  );

  test('Purification skips covers and the elements underneath', () {
    final d = fixture(['CaWWC', 'WWCWW', 'WCICW', 'WWCWW', 'WaWaW']);
    final at = d.size.parseCell;
    d.vines.add(at('B5'));
    d.stains.add(at('D5'));
    final move = d.inspect('C2 D3 C4 B3 C2'.split(' ').map(at).toList())!;
    final wave = move.resolutions.first;
    expect(move.firstImpact, containsAll([at('A1'), at('B1')]));
    expect(wave.inkHits, isEmpty);
    expect(wave.vineHits, isEmpty);
    expect(
      move.firstImpact.intersection({at('B5'), at('D5'), at('C3')}),
      isEmpty,
    );
  });

  test('neither outline directly hits enclosed Iron', () {
    for (final outline in ['A1 E1 E5 A5 A1', 'C1 E3 C5 A3 C1']) {
      final deal = fixture(['CCCCC', 'CCCCC', 'CCIJC', 'CCCCC', 'CCCCC']);
      final at = deal.size.parseCell;
      final path = outline.split(' ').map(at).toList();
      final move = deal.inspect(path)!;
      expect(move.firstImpact.intersection({at('C3'), at('D3')}), isEmpty);
      expect(deal.gains(move), 0);
      expect(deal.play(path), isTrue);
      expect(deal.board[at('C3')], ElementTile.iron);
      expect(deal.board[at('D3')], ElementTile.warpedIron);
    }
  });

  test('Iron stays fixed and blocks shape edges before and after one hit', () {
    final deal = fixture(['CCCCC', 'CCCCC', 'CCICC', 'CCICC', 'CCPCC']);
    final at = deal.size.parseCell;
    final route = ['A3', 'E3', 'E5', 'A5', 'A3'].map(at).toList();
    expect(deal.inspect(route), isNull);
    expect(deal.canPlaceArcana(at('C3')), isFalse);
    expect(deal.inspect([at('C3'), at('C4')]), isNull);
    expect(deal.play([at('C1'), at('C2')]), isTrue);
    expect(deal.board[at('C3')], ElementTile.iron);
    expect(deal.board[at('C4')], ElementTile.iron);
    expect(deal.board[at('C5')], ElementTile.popessColumn);
    final sweep = deal.inspect([at('C5')])!;
    expect(deal.gains(sweep), 0);
    expect(deal.play([at('C5')]), isTrue);
    expect(deal.board[at('C3')], ElementTile.warpedIron);
    expect(deal.board[at('C4')], ElementTile.warpedIron);
    expect(deal.inspect(route), isNull);
    expect(deal.progress, isEmpty);
  });

  test('a Five and a chained Two each crack one stud in their own wave', () {
    final deal = fixture(
      ['CCCCC', 'CCCCC', 'CCCCC', 'COCCC', 'CW#3CC'],
      ranks: {'B4': 5, 'B5': 2},
    );
    final at = deal.size.parseCell;
    final wall = at('C5');
    final move = deal.inspect([at('B4')])!;
    expect(move.resolutions, hasLength(2));
    for (final wave in move.resolutions) {
      expect(wave.targets, contains(wall));
      expect(wave.disappearing, isNot(contains(wall)));
    }
    expect(move.resolutions.last.refillBefore!.wallStrength[wall], 2);
    expect(deal.wallStrengthAt(wall), 3);
    expect(deal.play(move.path), isTrue);
    expect(deal.wallStrengthAt(wall), 1);
    expect(deal.progress[ElementTile.stone], isNull);
  });

  test(
    'each ranked blast strikes once and a chain can break one linked segment',
    () {
      final deal = fixture(
        ['CCCCC', 'CCCCC', 'CCCCC', 'COCCC', 'CWIIC'],
        ranks: {'B4': 5, 'B5': 2},
      );
      final at = deal.size.parseCell;
      final target = at('C5');
      final move = deal.inspect([at('B4')])!;
      expect(move.resolutions, hasLength(2));
      expect(move.resolutions.first.disappearing, isNot(contains(target)));
      expect(
        move.resolutions.last.refillBefore!.board[target],
        ElementTile.warpedIron,
      );
      expect(move.resolutions.last.disappearing, contains(target));
      expect(deal.gains(move), 1);
      expect(deal.play([at('B4')]), isTrue);
      expect(deal.moves, 1);
      expect(deal.board[target].isIron, isFalse);
      expect(deal.board[at('D5')], ElementTile.iron);
      expect(deal.progress[ElementTile.iron], 1);
    },
  );

  test('mixed fire leaves adjacent Iron intact', () {
    final deal = fixture(['CCCCC', 'CCCCC', 'auIIC', 'CCCCC', 'CCCCC']);
    final at = deal.size.parseCell;
    final path = [at('A3'), at('B3')];
    final spark = deal.inspect(path)!;
    expect(spark.cells, path.toSet());
    expect(deal.play(path), isTrue);
    expect(deal.board[at('C3')], ElementTile.iron);
    expect(deal.board[at('D3')], ElementTile.iron);
  });

  test('Mercury and burning Sulfur leave nearby Iron intact', () {
    final deal = fixture(['CCCCC', 'CCmCC', 'CahCC', 'CmhIC', 'CCmCC']);
    final at = deal.size.parseCell;
    final route = [at('A1'), at('A2')];
    expect(deal.gains(deal.inspect(route)!), 0);
    expect(deal.play(route, showSpread: true), isTrue);
    expect(deal.lastSpread?.ironHits ?? const <int>{}, isEmpty);
    expect(deal.lastSpread?.explosions ?? const <int>{}, isEmpty);
    expect(deal.progress[ElementTile.iron], isNull);
    expect(deal.board[at('D4')], ElementTile.iron);
  });
}
