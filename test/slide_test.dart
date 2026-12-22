import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/hatch_slide.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'element_replays.dart';

void main() {
  final source = File('assets/puzzles/elements.json').readAsStringSync();
  final campaign = PuzzleCatalog.parse(source, companions: false);
  final gasworks = campaign.puzzles.singleWhere((p) => p.id == '036');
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
    for (final row in ['<au..W<', '>au..W>', '>.u..W<', '>a<..W<']) {
      expect(
        () => PuzzleCatalog.parse(source.replaceFirst('>au..W<', row)),
        throwsFormatException,
      );
    }
  });
  test('later winning routes use every triangular outlet', () {
    for (final puzzle in campaign.puzzles.skip(55)) {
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
    'Gasworks slides the Sword right and leaves the full leftward lane intact',
    () {
      final d = ElementDeal(gasworks);
      final at = d.size.parseCell;
      final before = List.of(d.board);
      expect(d.play(d.level.suggestions.single), isTrue);
      expect(d.level.crossesHatch(d.fallRows), isTrue);
      expect(d.level.fallSource(at('B3'), d.fallRows[at('B3')]!), at('A2'));
      expect(d.board[at('B3')], before[at('A2')]);
      expect(d.board[at('G2')], before[at('G2')]);
      expect(d.board[at('F3')], before[at('F3')]);
    },
  );
  test('the courtyard sends the Sword left into G3', () {
    final d = ElementDeal(campaign.puzzles.singleWhere((p) => p.id == '043'));
    final at = d.size.parseCell;
    final sword = d.board[at('H2')];
    expect(d.play('D6 E6 F6 G6 H6'.split(' ').map(at).toList()), isTrue);
    expect(d.level.fallSource(at('G3'), d.fallRows[at('G3')]!), at('H2'));
    expect(d.board[at('G3')], sword);
  });
}
