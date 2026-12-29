import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/hatch_slide.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'element_replays.dart';

void main() {
  final source = File('assets/puzzles/elements.json').readAsStringSync();
  final campaign = PuzzleCatalog.parse(source);
  final doubleSlope = campaign.puzzles.singleWhere((p) => p.id == '023');
  test('square boards retain vertical refill and draw order', () {
    for (final board in campaign.puzzles) {
      if (board.elements.triangles.isNotEmpty) continue;
      final size = board.size;
      final columns = [
        for (var x = 0; x < size.columns; x++)
          [
            for (var y = size.rows - 1; y >= 0; y--)
              if (!board.masked.contains(y * size.columns + x))
                y * size.columns + x,
          ],
      ];
      expect(
        board.elements.refillLanes,
        columns.where((column) => column.isNotEmpty).toList(),
        reason: board.id,
      );
    }
  });
  test('slopes have visible feeders and distinct playable landings', () {
    for (final p in campaign.puzzles) {
      final level = p.elements;
      for (final cell in level.triangles.keys) {
        expect(p.size.rowOf(cell), greaterThan(0));
        expect(p.masked, isNot(contains(cell - p.size.columns)));
        final landing = cell + level.triangles[cell]!;
        expect(p.masked, isNot(contains(landing)));
        expect(level.upstream(landing), cell - p.size.columns);
      }
      expect(
        level.refillLanes.expand((lane) => lane),
        unorderedEquals([
          for (var i = 0; i < p.size.cellCount; i++)
            if (!p.masked.contains(i)) i,
        ]),
      );
    }
    for (final (row, cells) in [
      (1, '.SOW_OO'),
      (2, '<Su..W<'),
      (2, '>Su..W>'),
      (2, '>.u..W<'),
      (2, '>S<..W<'),
    ]) {
      final data = jsonDecode(source);
      final level = (data['puzzles'] as List).singleWhere(
        (p) => p['id'] == '023',
      );
      level['board'][row] = cells;
      expect(
        () => PuzzleCatalog.parse(jsonEncode(data)),
        throwsFormatException,
        reason: cells,
      );
    }
  });
  test('Quay Cord slides a Wand into the missing rectangle corner', () {
    final puzzle = campaign.puzzles.firstWhere(
      (p) => p.elements.triangles.isNotEmpty,
    );
    expect(puzzle.id, '004');
    final d = ElementDeal(puzzle);
    final at = d.size.parseCell;
    final rectangle = 'C3 F3 F4 C4 C3'.split(' ').map(at).toList();
    expect(d.inspect(rectangle), isNull);
    expect(d.play(d.level.suggestions.single), isTrue);
    expect(d.level.fallSource(at('C3'), d.fallRows[at('C3')]!), at('B2'));
    expect(d.board[at('C3')], ElementTile.wand);
    expect(d.play(rectangle), isTrue);
    expect(d.progress[ElementTile.sword], 2);
    expect(d.progress[ElementTile.wand], greaterThanOrEqualTo(4));
  });

  test('later winning routes use every triangular outlet', () {
    for (final puzzle in campaign.puzzles) {
      final pending = puzzle.elements.outlets.keys.toSet();
      if (pending.isEmpty) continue;
      for (final route in elementReplays[puzzle.id]!.entries) {
        if (route.key == 'loss') continue;
        final d = ElementDeal(puzzle);
        for (final stroke in route.value.split(';')) {
          expect(
            d.play(stroke.split(' ').map(d.size.parseCell).toList()),
            isTrue,
          );
          pending.removeWhere((cell) => (d.fallRows[cell] ?? 0) > 0);
        }
        expect(d.won, isTrue);
        if (pending.isEmpty) break;
      }
      expect(pending, isEmpty, reason: puzzle.id);
    }
  });

  test(
    '023 slides the Sword right and leaves the full leftward lane intact',
    () {
      final d = ElementDeal(doubleSlope);
      final at = d.size.parseCell;
      final before = List.of(d.board);
      expect(d.play([at('B3'), at('B2')]), isTrue);
      expect(d.level.crossesHatch(d.fallRows), isTrue);
      expect(d.level.fallSource(at('B3'), d.fallRows[at('B3')]!), at('A2'));
      expect(d.board[at('B3')], before[at('A2')]);
      expect(d.board[at('G2')], before[at('G2')]);
      expect(d.board[at('F3')], before[at('F3')]);
    },
  );
  test('048 sends the Sword left into G3', () {
    final d = ElementDeal(campaign.puzzles.singleWhere((p) => p.id == '048'));
    final at = d.size.parseCell;
    d.scrolls.remove(at('G2'));
    d.board[at('G2')] = ElementTile.wand;
    final sword = d.board[at('H2')];
    expect(d.play('F2 G2 G3'.split(' ').map(at).toList()), isTrue);
    expect(d.level.fallSource(at('G3'), d.fallRows[at('G3')]!), at('H2'));
    expect(d.board[at('G3')], sword);
  });
}
