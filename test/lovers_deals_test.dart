import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'lovers_replays.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
    companions: false,
  );
  final chapter = catalog.puzzles.where((p) => p.scene.isLovers);

  test(
    'the river has distinct shores and three lessons across twenty deals',
    () {
      expect(chapter.map((p) => p.id), [for (var i = 141; i <= 160; i++) '$i']);
      expect(loversReplays.keys, chapter.map((p) => p.id));
      final shores = <String>{};
      for (final p in catalog.puzzles) {
        final level = p.elements;
        final id = int.parse(p.id);
        if (id < 151) {
          expect(level.loversArrival, 0);
          expect(level.opening, isNot(contains(ElementTile.lovers)));
        }
        if (id < 142) {
          expect(level.hasSilver, isFalse);
          continue;
        }
        if (!p.scene.isLovers) continue;
        expect(p.chapterArcana, ElementTile.lovers);
        expect(p.awardsLovers, id == 151);
        expect(
          level.maxRank,
          level.opening.any((t) => t.numbered) ? (id < 147 ? 7 : 8) : 0,
        );
        expect(level.guide.isNotEmpty, id == 142 || id == 146 || id == 151);
        expect(level.optionalGuide, id == 146 || id == 151);
        expect(
          level.goals.containsKey(ElementTile.silver),
          level.silverEvery > 0,
        );
        expect(
          shores.add('${p.size.rows}x${p.size.columns}:${p.masked}'),
          isTrue,
          reason: p.id,
        );
        final d = ElementDeal(p);
        for (final gap in p.masked) {
          for (final cell in p.size.neighbours(gap)) {
            expect(d.inspect([cell, gap]), isNull, reason: p.id);
          }
          expect(
            d.outlines.any(
              (shape) =>
                  !shape.diamond &&
                  p.size.onRectanglePerimeter(shape.path, gap),
            ),
            isFalse,
            reason: p.id,
          );
        }
      }
      final first = ElementDeal(chapter.elementAt(1));
      final at = first.size.parseCell;
      expect(
        first.inspect(first.lesson!)!.resolutions.first.reflections[at('B3')],
        at('G3'),
      );
      expect(first.board[at('G3')], ElementTile.sulfur);
      final eight = chapter.firstWhere((p) => p.id == '147').elements;
      expect(eight.goals.containsKey(ElementTile.eight), isFalse);
      expect(eight.opening.any((tile) => tile.rank == 8), isTrue);
    },
  );

  test('Attraction fires the chosen rank in either direction', () {
    final deal = ElementDeal(chapter.firstWhere((p) => p.awardsLovers));
    final move = deal.inspect(deal.lesson!)!;
    expect(move.kind, ElementMove.attract);
    expect(move.path.map(deal.size.cellLabel), ['B2', 'E4']);
    final reverse = ElementDeal(deal.puzzle);
    final back = move.path.reversed.toList();
    expect(reverse.inspect(back)!.firstImpact, move.firstImpact);
    expect(deal.board[move.attractedCard].rank, 5);
    expect(deal.play(move.path), isTrue);
    expect(deal.progress[ElementTile.five], greaterThanOrEqualTo(1));
    expect(reverse.play(back), isTrue);
    expect(deal.moves, 1);
    expect(reverse.moves, deal.moves);
    expect(reverse.progress, deal.progress);
    expect(reverse.board, deal.board);
    expect(reverse.fallRows, deal.fallRows);
  });

  for (final puzzle in chapter) {
    test('${puzzle.id} makes its rank and can save each dealt trump', () {
      final routes = loversReplays[puzzle.id]!;
      final aims = <int>{};
      final powers = {
        ElementTile.lovers: 'L',
        ElementTile.magician: 'M',
        ElementTile.pope: 'V',
        ElementTile.empress: 'E',
        ElementTile.emperor: 'R',
        ElementTile.popessRow: 'P',
      };
      final records = <String, Set<ElementTile>>{};
      final crafted = <ElementTile>{};
      for (final entry in routes.entries) {
        if (entry.key == 'loss') continue;
        final d = ElementDeal(puzzle);
        final used = records[entry.key] = <ElementTile>{};
        for (final step in entry.value.split(';')) {
          final path = step.split(' ').map(puzzle.size.parseCell).toList();
          final m = d.inspect(path)!;
          if (entry.key == 'built' &&
              (m.kind == ElementMove.make || m.kind == ElementMove.crackFire)) {
            crafted.add(
              d.board[path.first].filledCard(path.length - 1).goalKey,
            );
          }
          if (m.kind == ElementMove.attract) {
            if (puzzle.awardsLovers && d.moves == 0) aims.add(m.attractedCard);
            used.add(ElementTile.lovers);
          }
          if (m.kind == ElementMove.transmute) used.add(ElementTile.magician);
          if (m.kind == ElementMove.order) used.add(ElementTile.emperor);
          if (m.kind == ElementMove.grow) used.add(ElementTile.empress);
          if (m.kind == ElementMove.sweep) used.add(ElementTile.popessRow);
          if (m.resolutions.any((w) => w.echoOrigin != null)) {
            used.add(ElementTile.pope);
          }
          expect(d.play(path), isTrue);
          for (final gap in puzzle.masked) {
            expect(d.board[gap], ElementTile.water);
          }
        }
        expect(d.won, isTrue);
      }
      expect(
        crafted,
        containsAll(puzzle.elements.goals.keys.where((tile) => tile.numbered)),
      );
      for (final entry in powers.entries) {
        if (!puzzle.elements.opening.contains(entry.key)) continue;
        expect(records['with${entry.value}'], contains(entry.key));
        expect(records['without${entry.value}']!, isNot(contains(entry.key)));
      }
      if (puzzle.awardsLovers) expect(aims.length, greaterThanOrEqualTo(2));
    });
  }
}
