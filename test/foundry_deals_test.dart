import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'foundry_replays.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source, companions: false);
  final puzzles = catalog.puzzles;
  ElementDeal board(Map<String, String> layout, {int maxRank = 7}) {
    final data = jsonDecode(source);
    final rows = List.generate(7, (_) => List.filled(7, 'C'));
    final size = puzzles[125].size;
    for (final entry in layout.entries) {
      final i = size.parseCell(entry.key);
      rows[size.rowOf(i)][size.columnOf(i)] = entry.value;
    }
    data.remove('savedDealOverrides');
    data['diamondFrom'] = '131';
    data['puzzles'] = [
      {
        'id': '131',
        'scene': 'foundry131',
        'textKey': 'foundry131',
        'board': [for (final row in rows) row.join()],
        'goals': {'2': 10, '3': 10, 't': 12, 'r': 10},
        'maxRank': maxRank,
        'saltEvery': rows.any((r) => r.contains('e')) ? 98 : 0,
        'foolArrival': 0,
        'moves': 24,
        'par': 18,
        'seed': 543,
        'lesson': [],
      },
    ];
    return ElementDeal(PuzzleCatalog.parse(jsonEncode(data)).puzzles.single);
  }

  test('127 holds a Wand until the lower fence breaks', () {
    final deal = ElementDeal(puzzles[126]);
    final at = deal.size.parseCell;
    bool play(String step) => deal.play(step.split(' ').map(at).toList());
    for (final step in [
      'F6 G6',
      'B7 A7',
      'C3 B3',
      'G6 G7',
      'C8 D8',
      'D8 D7',
      'F8 G8',
      'A6 A5',
    ]) {
      expect(play(step), isTrue);
    }
    expect(deal.enclosedByFence(at('D2')), isFalse);
    expect(play('C8 C7'), isTrue);
    expect(deal.enclosedByFence(at('D2')), isTrue);
    expect(deal.board[at('D2')], ElementTile.wand);
    expect(play('C4 D4'), isTrue);
    expect(deal.enclosedByFence(at('D2')), isTrue);
    expect(deal.board[at('D2')], ElementTile.wand);
    expect(deal.fallRows[at('D3')], 2);
    expect(play('D3 D4'), isTrue);
    expect(deal.enclosedByFence(at('D2')), isFalse);
    expect(deal.fallRows[at('D4')], 2);
    expect(deal.board[at('D4')], ElementTile.wand);
  });

  test('the foundry keeps its debuts separate and each shoreline distinct', () {
    final shores = <String>{};
    expect(puzzles.length, greaterThanOrEqualTo(140));
    for (final p in puzzles) {
      final i = int.parse(p.id), l = p.elements;
      if (i < 122) expect(l.hasTin, isFalse);
      if (i < 126) expect(l.maxRank, lessThan(7));
      if (i < 131) {
        expect(l.popeArrival, 0);
        expect(l.opening, isNot(contains(ElementTile.pope)));
      }
      if (i < 121 || i > 140) continue;
      expect(
        shores.add('${p.size.rows}x${p.size.columns}:${p.masked}'),
        isTrue,
        reason: p.id,
      );
      final deal = ElementDeal(p);
      for (final gap in p.masked) {
        for (final cell in p.size.neighbours(gap)) {
          expect(deal.inspect([cell, gap]), isNull, reason: p.id);
        }
        expect(
          deal.outlines.any(
            (shape) =>
                !shape.diamond && p.size.onRectanglePerimeter(shape.path, gap),
          ),
          isFalse,
          reason: p.id,
        );
      }
      expect(p.chapterArcana, ElementTile.pope);
      expect(p.awardsPope, i == 131);
      expect(l.guide.isNotEmpty, i == 122 || i == 131 || i == 136);
      expect(
        l.maxRank,
        l.opening.any((t) => t.numbered) ? (i < 126 ? 6 : 7) : 0,
      );
    }
    expect(puzzles[125].elements.goals.containsKey(ElementTile.seven), isFalse);
    expect(puzzles[125].elements.opening.any((t) => t.rank == 7), isTrue);
    expect(catalog.unlockedIndex('cleared:120'), 120);
  });

  test('a Salt diamond and two Tin crosses remove only one layer', () {
    final d = board({
      'C1': 'e',
      'E3': 'e',
      'C5': 'e',
      'A3': 'e',
      'C3': 'e',
      'C6': 't',
      'G3': 't',
    });
    for (final cell in ['C1', 'E3', 'C5', 'A3', 'C3']) {
      d.board[d.size.parseCell(cell)] = ElementTile.crystal;
    }
    final route = 'C1 E3 C5 A3 C1'.split(' ').map(d.size.parseCell).toList();
    expect(d.inspect(route)!.resolutions, hasLength(1));
    expect(d.play(route), isTrue);
    expect(d.board.where((t) => t == ElementTile.semi), hasLength(5));
    expect(d.progress[ElementTile.salt] ?? 0, 0);
  });

  test('Tin turns corners through more Tin and arms cards once', () {
    final d = board({
      'D4': '2',
      'D3': 't',
      'B3': 't',
      'B6': 't',
      'G3': 'i',
      'D7': 'l',
      'D1': 'r',
      'F3': '3',
    });
    final at = d.size.parseCell;
    final path = [at('D4')];
    final shot = d.inspect(path)!;
    expect(shot.cells, containsAll(['D3', 'B3', 'G3', 'D7', 'D1'].map(at)));
    expect(shot.cells, contains(at('B6')));
    expect(shot.cells, contains(at('F3')));
    expect(d.play(path), isTrue);
    expect(d.progress[ElementTile.tin], 3);
    expect(d.progress[ElementTile.copperOre], 3);
  });

  for (final (shape, stroke, edge) in [
    ('square', 'A1 E1 E5 A5 A1', 'C1'),
    ('rectangle', 'A1 E1 E4 A4 A1', 'C1'),
    ('diamond', 'C1 E3 C5 A3 C1', 'D2'),
  ]) {
    test('$shape reaches Tin only through Purification', () {
      final d = board({edge: 't', 'C3': 't', 'C7': 'i', 'G3': 'r', 'G6': 't'});
      final at = d.size.parseCell;
      final route = stroke.split(' ').map(at).toList();
      final wave = d.inspect(route)!.resolutions.single;
      expect(
        wave.targets.intersection(
          {edge, 'C3', 'C7', 'G3', 'G6'}.map(at).toSet(),
        ),
        shape == 'diamond' ? hasLength(5) : isEmpty,
      );
      expect(d.play(route), isTrue);
      expect(d.progress[ElementTile.tin], shape == 'diamond' ? 3 : null);
      expect(d.progress[ElementTile.copperOre], shape == 'diamond' ? 2 : null);
    });
  }

  test(
    'Seven combines Three and Four and leaves the second diagonal alone',
    () {
      final d = board({'D4': '7'});
      final at = d.size.parseCell;
      expect(
        d.inspect([at('D4')])!.resolutions.first.footprint,
        'D2 C3 D3 E3 B4 C4 E4 F4 C5 D5 E5 D6'.split(' ').map(at).toSet(),
      );
      for (final symbol in ['_', '=', '!']) {
        final fill = board({'A2': symbol});
        expect(
          fill.play('G1 F1 E1 D1 C1 B1 A1 A2'.split(' ').map(at).toList()),
          isTrue,
        );
        if (symbol == '!') {
          expect(fill.board.any((t) => t.rank == 7), isFalse);
        } else {
          expect(fill.board, contains(ElementTile.cup7));
        }
      }
      for (final cap in [6, 7]) {
        final grow = board({'C4': 'E', 'D4': '6'}, maxRank: cap);
        expect(grow.inspect([at('C4')])!.cells.contains(at('D4')), cap == 7);
      }
    },
  );

  test(
    'Rite echoes before queued cards, preserving the new centre and credit',
    () {
      final d = board({
        'C4': 'V',
        'D4': '2',
        'E4': '3',
        'D5': 'I',
        'D2': 't',
        'G3': 'r',
      });
      final at = d.size.parseCell;
      expect(d.play([at('C4')]), isFalse);
      final path = [at('D4')], waves = d.inspect([at('D4')])!.resolutions;
      expect(waves.first.origin, at('D4'));
      expect(waves[1].origin, isNull);
      expect(waves[1].echoOrigin, at('D4'));
      expect(waves[1].refillBefore!.board[at('D5')], ElementTile.warpedIron);
      expect(waves[1].disappearing, contains(at('D5')));
      expect(waves[1].disappearing, isNot(contains(at('D4'))));
      expect(waves[2].origin, isNotNull);
      expect(d.play(path), isTrue);
      expect(d.moves, 1);
      expect(d.progress[ElementTile.two], 1);
      expect(d.progress[ElementTile.three], 1);
      expect(d.board, isNot(contains(ElementTile.pope)));
    },
  );

  test('two crosses give one repeat and leave a newly fallen cross intact', () {
    final d = board({'C4': 'V', 'E4': 'V', 'C3': '_', 'E3': 'V'});
    final at = d.size.parseCell;
    d.board[at('D4')] = ElementTile.wand2;
    final path = [at('D4')];
    final waves = d.inspect(path)!.resolutions;
    expect(waves, hasLength(2));
    expect(waves.first.disappearing, containsAll([at('C4'), at('E4')]));
    expect(waves.last.absorbed, {at('C4'): ElementTile.wand});
    expect(waves.last.targets, isNot(contains(at('E4'))));
    expect(d.play(path), isTrue);
    expect(d.board[at('C4')], ElementTile.wand);
    expect(d.board[at('E4')], ElementTile.pope);
    expect(d.progress[ElementTile.two], 1);
  });

  test('a repeat gathers the metals that line up after the fall', () {
    final d = board({'D4': '2', 'C4': 'V', 'C3': 't', 'A4': 'l', 'A3': 'r'});
    final at = d.size.parseCell;
    final waves = d.inspect([at('D4')])!.resolutions;
    expect(waves.first.targets, isNot(contains(at('A4'))));
    expect(waves.last.targets, containsAll([at('C4'), at('A4')]));
    expect(waves.last.targets, isNot(contains(at('A3'))));
    expect(d.play([at('D4')]), isTrue);
    expect(d.progress[ElementTile.tin], 1);
    expect(d.progress[ElementTile.copperOre], 1);
    expect(d.board[at('A4')], ElementTile.moltenCopper);
  });

  test('a book sweep and an outline leave the triple cross available', () {
    final d = board({'D4': 'V', 'A4': 'P'});
    final at = d.size.parseCell;
    for (final path in ['A4', 'B2 F2 F6 B6 B2']) {
      final action = d.inspect(path.split(' ').map(at).toList())!;
      expect(action.cells, isNot(contains(at('D4'))));
      expect(action.resolutions.any((w) => w.echoOrigin != null), isFalse);
    }
  });

  test(
    'dealt trumps can fire or stay unused, with two different first rites',
    () {
      for (final entry in foundryReplays.entries) {
        final p = puzzles[int.parse(entry.key) - 1];
        final first = <int>{};
        for (final run in entry.value.entries) {
          final d = ElementDeal(p);
          final echoes = <int>[];
          var other = false;
          for (final step in run.value.split(';')) {
            final path = step.split(' ').map(p.size.parseCell).toList();
            final action = d.inspect(path)!;
            other |= const {
              ElementMove.grow,
              ElementMove.sweep,
              ElementMove.order,
            }.contains(action.kind);
            echoes.addAll(
              action.resolutions.map((w) => w.echoOrigin).whereType<int>(),
            );
            expect(d.play(path), isTrue);
            for (final gap in p.masked) {
              expect(d.board[gap], ElementTile.water, reason: p.id);
            }
          }
          expect(d.won, run.key != 'loss');
          if (run.key == 'withPower' || run.key == 'both') {
            expect(other, isTrue);
          }
          if (run.key == 'withoutPower') expect(other, isFalse);
          if (run.key == 'withRite' || run.key == 'both') {
            expect(echoes, isNotEmpty);
          }
          if (run.key == 'withoutRite') expect(echoes, isEmpty);
          if (run.key == 'twice') {
            expect(echoes.length, greaterThanOrEqualTo(2));
          }
          if (run.key.startsWith('echo')) first.add(echoes.first);
        }
        if (p.awardsPope) expect(first.length, 2);
      }
    },
  );
}
