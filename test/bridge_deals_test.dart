import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'element_replays.dart';
import 'reserve_stock.dart';

void main() {
  final levels = PuzzleCatalog.parse(
    File('assets/puzzles/elements.json').readAsStringSync(),
  ).puzzles;

  test('the gatehouse opens a free-play rectangle across the grille', () {
    final deal = ElementDeal(levels[101]), at = deal.size.parseCell;
    final rectangle = 'A4 E4 E6 A6 A4'.split(' ').map(at).toList();
    expect(deal.inspect(rectangle), isNull);
    expect(deal.play(deal.lesson!), isTrue);
    expect(deal.board[at('D4')].hits, 1);
    expect(deal.board[at('D4')].isIron, isTrue);
    expect(deal.inspect(rectangle), isNull);
    expect(deal.play(deal.lesson!), isTrue);
    expect(deal.lesson, isNull);
    expect(deal.progress[ElementTile.iron], 1);
    expect(deal.board[at('D3')].isIron, isTrue);
    expect(deal.board[at('D5')].isIron, isTrue);
    for(final step in ['B5 B6','C5 B5 A5','A1 B1 B2','E3 E2','B3 B4','F3 F4 E4']){
      expect(deal.play(step.split(' ').map(at).toList()),isTrue);
    }
    expect(deal.inspect(rectangle)?.kind, ElementMove.rectangle);
    expect(deal.play(rectangle), isTrue);
  });

  test('each bridge stop has a distinct shore and introduces its pieces on time', () {
    final masks = <String>{};
    for (final puzzle in levels) {
      final number = int.parse(puzzle.id);
      final level = puzzle.elements;
      if (number < 102) {
        expect(level.ironCells, isEmpty, reason: puzzle.id);
      }
      if (number < 115) {
        expect(
          level.opening,
          isNot(contains(ElementTile.emperor)),
          reason: puzzle.id,
        );
        expect(level.emperorArrival, 0, reason: puzzle.id);
      }
      if (number < 101 || number > 120) continue;
      if (level.goals.containsKey(ElementTile.iron)) {
        expect(level.ironCells, isNotEmpty);
      }
      for (final cell in level.ironCells) {
        expect(
          puzzle.size.neighbours(cell).any(level.ironCells.contains),
          isTrue,
          reason: puzzle.id,
        );
      }
      final mask =
          '${puzzle.size.rows}x${puzzle.size.columns}:${puzzle.masked.toList()..sort()}';
      expect(masks.add(mask), isTrue, reason: puzzle.id);
      expect(puzzle.awardsEmperor, number == 115);
    }
    expect(masks.length, 20);
  });

  test('Order can fire immediately, after a fill, later or never', () {
    List<int> firings(String id, String key) {
      final puzzle = levels[int.parse(id) - 1];
      final deal = ElementDeal(puzzle), turns = <int>[];
      for (final step in elementReplays[id]![key]!.split(';')) {
        final path = step.split(' ').map(puzzle.size.parseCell).toList();
        if (deal.inspect(path)!.kind == ElementMove.order) {
          turns.add(deal.moves + 1);
        }
        expect(deal.play(path), isTrue);
      }
      expect(deal.won, isTrue);
      return turns;
    }

    expect(firings('115', 'immediateOrder').first, 1);
    expect(firings('116', 'clear'), isEmpty);
    final turns = <int>{};
    for (var seed = 0; seed < 80; seed++) {
      final deal = ElementDeal(levels[115]);
      final reserve = stockedReserve(ElementTile.emperor, seed);
      expect(reserve.placeRandomly(deal, ElementTile.emperor), isNotNull);
      int? fired;
      if (seed.isEven) {
        final fill = deal.options().where((s) => s.kind == ElementMove.make).firstOrNull;
        if (fill == null) continue;
        expect(deal.play(fill.path), isTrue);
        final order = deal.options().where((s) => s.kind == ElementMove.order).firstOrNull;
        if (order == null) continue;
        expect(deal.play(order.path), isTrue);
        fired = deal.moves;
      }
      playBlind(
        deal.puzzle,
        BlindPlayer(Persona.expert, seed),
        startingDeal: deal,
        allowOptionalPowers: true,
        onTurn: (_, stroke, _, _) {
          if (stroke.kind == ElementMove.order) fired = deal.moves;
        },
      );
      if (deal.won && fired != null) turns.add(fired!);
      if (turns.contains(2) && turns.any((t) => t > 2)) break;
    }
    expect(turns, contains(2));
    expect(turns.any((t) => t > 2), isTrue);
  });
}
