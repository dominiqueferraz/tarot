import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'lovers_replays.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final chapter = catalog.puzzles.where((p) => p.scene.isLovers);

  test(
    'the river has distinct shores and four lessons across twenty deals',
    () {
      expect(chapter.map((p) => p.id), [for (var i = 141; i <= 160; i++) '$i']);
      expect(loversReplays.keys, chapter.map((p) => p.id));
      final shores = <String>{};
      for (final p in catalog.puzzles) {
        final level = p.elements;
        final id = int.parse(p.id);
        if (id < 155) {
          expect(level.loversArrival, 0);
          expect(level.opening, isNot(contains(ElementTile.lovers)));
        }
        if (id < 142) {
          expect(level.hasSilver, isFalse);
          continue;
        }
        if (!p.scene.isLovers) continue;
        expect(p.chapterArcana, ElementTile.lovers);
        expect(p.awardsLovers, id == 155);
        expect(level.maxRank, anyOf(0, id < 149 ? 8 : 9));
        expect(
          level.guide.isNotEmpty,
          id == 142 || [149, 152, 155].contains(id),
        );
        expect(level.optionalGuide, [149, 152, 155].contains(id));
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
      final nine = chapter.firstWhere((p) => p.id == '149').elements;
      expect(nine.goals.containsKey(ElementTile.nine), isFalse);
      expect(nine.opening.any((tile) => tile.rank == 9), isTrue);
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
    expect(deal.progress[ElementTile.five], isNull);
    expect(reverse.play(back), isTrue);
    expect(deal.moves, 1);
    expect(reverse.moves, deal.moves);
    expect(reverse.progress, deal.progress);
    expect(reverse.board, deal.board);
    expect(reverse.fallRows, deal.fallRows);
  });

  test(
    'Attraction accepts a second card alongside its demonstration target',
    () {
      final opening = ElementDeal(chapter.singleWhere((p) => p.awardsLovers));
      opening.board[opening.size.parseCell('F3')] = ElementTile.cup8;
      final targets = opening
          .options(followOptionalGuide: false)
          .where((a) => a.kind == ElementMove.attract)
          .map((a) => a.attractedCard);
      expect(targets.toSet().length, greaterThanOrEqualTo(2));
    },
  );
}
