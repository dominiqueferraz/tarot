import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/stroke.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  const size = BoardSize(7, 7);
  ElementDeal board(Map<String, String> layout) {
    final data = jsonDecode(source);
    final rows = List.generate(7, (_) => List.filled(7, 'C'));
    for (final entry in layout.entries) {
      final i = size.parseCell(entry.key);
      rows[size.rowOf(i)][size.columnOf(i)] = entry.value[0];
    }
    data.remove('savedDealOverrides');
    data['diamondFrom'] = '151';
    data['puzzles'] = [
      {
        'id': '151',
        'scene': 'lovers151',
        'textKey': 'lovers151',
        'openingValues': {
          for (final e in layout.entries)
            if (e.value.length == 2 && int.tryParse(e.value[1]) != null)
              e.key: int.parse(e.value[1]),
        },
        'board': [for (final row in rows) row.join()],
        'goals': {'t': 12, 'z': 10, 'r': 10},
        'maxRank': 8,
        'saltEvery': 0,
        'foolArrival': 0,
        'moves': 24,
        'par': 18,
        'seed': 543,
        'lesson': [],
      },
    ];
    return ElementDeal(PuzzleCatalog.parse(jsonEncode(data)).puzzles.single);
  }

  final at = size.parseCell;
  test('opposing Silver reflects in both directions exactly once', () {
    final d = board({'C4': 'W2', 'B4': 'z', 'D4': 'z', 'E4': '.', 'F4': 'z'});
    final path = [at('C4')];
    final wave = d.inspect(path)!.resolutions.single;
    expect(wave.reflections, {at('B4'): at('F4'), at('F4'): at('B4')});
    expect(d.play(path), isTrue);
    expect(d.progress[ElementTile.silver], 3);
  });

  test('Silver skips gaps, blanks and trumps', () {
    for (final tile in ['.', '_', 'V', 'L']) {
      final d = board({'C4': 'W2', 'B4': 'z', 'F4': tile});
      final wave = d.inspect([at('C4')])!.resolutions.single;
      expect(wave.reflections, isEmpty);
      expect(wave.targets, isNot(contains(at('F4'))));
    }
  });

  test('Silver arms a remote card and resonates through Tin', () {
    final d = board({'C4': 'W2', 'B4': 'z', 'F4': 'W3'});
    final path = [at('C4')];
    expect(d.inspect(path)!.resolutions.length, 2);
    expect(d.play(path), isTrue);
    final tin = board({'C4': 'W2', 'B4': 'z', 'F4': 't', 'F7': 'r'});
    expect(tin.play(path), isTrue);
    expect(tin.progress[ElementTile.tin], 1);
    expect(tin.progress[ElementTile.copperOre], 1);
  });

  test('Tin reaches Silver and a second Tin without doubling Salt hits', () {
    final d = board({'C4': 'W2', 'B4': 't', 'B6': 'z', 'F6': 't'});
    d.board[at('F4')] = ElementTile.crystal;
    final path = [at('C4')];
    final wave = d.inspect(path)!.resolutions.single;
    expect(wave.reflections, {at('B6'): at('F6')});
    expect(d.play(path), isTrue);
    expect(d.progress[ElementTile.tin], 2);
    expect(d.progress[ElementTile.silver], 1);
    expect(d.board.where((tile) => tile == ElementTile.semi), hasLength(1));
  });

  test('Attraction previews across water, preserving suit and rank', () {
    final d = board({'C4': 'L', 'D3': '_', 'E4': '.', 'G4': 'W3', 'B3': 'z'});
    d.board[at('G4')] = ElementTile.wand3;
    final path = [at('C4'), at('G4')];
    for (final invalid in [
      'C4',
      'C4 C4',
      'C4 D3',
      'C4 E4',
      'C4 B3',
      'C4 E4 G4',
    ]) {
      expect(d.play(invalid.split(' ').map(at).toList()), isFalse);
    }
    final move = d.inspect(path)!;
    expect(move.kind, ElementMove.attract);
    final wave = move.resolutions.single;
    expect(wave.origin, at('C4'));
    expect(wave.disappearing, containsAll(path));
    expect(wave.absorbed[at('D3')], ElementTile.wand2);
    expect(d.moves, 0);
    expect(d.board[at('C4')], ElementTile.lovers);
    expect(d.board[at('G4')], ElementTile.wand3);
    expect(d.play(path), isTrue);
    expect(d.moves, 1);
    expect(d.board, isNot(contains(ElementTile.lovers)));
  });

  test('Rite repeats at the heart in one move', () {
    final d = board({'C4': 'L', 'B4': 'V', 'G1': 'W2'});
    final path = [at('C4'), at('G1')];
    expect(d.inspect(path)!.resolutions[1].echoOrigin, at('C4'));
    expect(d.play(path), isTrue);
    expect(d.moves, 1);
  });
}
