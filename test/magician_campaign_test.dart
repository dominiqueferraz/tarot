import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'element_replays.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File('assets/puzzles/elements.json').readAsStringSync(),
  );

  void replay(
    String id,
    String route,
    void Function(ElementDeal, ElementStroke) beforeMove,
  ) {
    final deal = ElementDeal(catalog.puzzles.singleWhere((p) => p.id == id));
    for (final stroke in elementReplays[id]![route]!.split(';')) {
      final path = stroke.split(' ').map(deal.size.parseCell).toList();
      final action = deal.inspect(path)!;
      beforeMove(deal, action);
      expect(deal.play(path), isTrue, reason: '$id $route $stroke');
    }
    expect(deal.won, isTrue, reason: '$id $route');
  }

  test('each stamped blank has a distinct catalog symbol', () {
    for (final tile in ElementTile.values.where((tile) => tile.stamped)) {
      expect(ElementTile.read(tile.symbol), tile);
    }
  });

  test('Type Foundry offers a matching Three and rejects other suits', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '039');
    final deal = ElementDeal(puzzle);
    final path = deal.level.suggestions.single;
    final stamp = deal.size.parseCell('B2');
    expect(path.last, stamp);
    expect(deal.board[stamp], ElementTile.stampedWand);
    expect(deal.inspect(path)!.kind, ElementMove.make);
    expect(deal.lesson, isNull);
    expect(deal.play(path), isTrue);
    expect(deal.board[stamp], ElementTile.wand3);

    final wild = ElementDeal(puzzle);
    wild.board[path[1]] = ElementTile.wild;
    expect(wild.inspect(path)!.kind, ElementMove.make);
    wild.board[stamp] = ElementTile.stampedCup;
    expect(wild.inspect(path), isNull);
    expect(
      wild.cardDestinations(path.take(3).toList()),
      isNot(contains(stamp)),
    );
    for (final option in wild.options().where((s) => s.path.last == stamp)) {
      expect(option.kind, ElementMove.make);
      expect(
        option.path.take(option.path.length - 1).map((i) => wild.board[i]),
        everyElement(isIn([ElementTile.cup, ElementTile.wild])),
      );
    }
  });

  test('shapes leave stamps blank and only matching blasts fill them', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '039');
    final at = puzzle.size.parseCell;
    final stamp = at('B2');
    final rectangle = 'A1 B1 B3 A3 A1'.split(' ').map(at).toList();
    for (final suit in ElementTile.values.where((t) => t.pip)) {
      final deal = ElementDeal(puzzle);
      for (final cell in rectangle) {
        deal.board[cell] = suit;
      }
      final expected = suit == ElementTile.wand ? ElementTile.wand2 : null;
      expect(
        deal.inspect(rectangle)!.resolutions.first.absorbed[stamp],
        isNull,
      );
      deal.board[at('A3')] = suit.filledCard(3);
      expect(
        deal.inspect([at('A3')])!.resolutions.first.absorbed[stamp],
        expected,
      );
    }
  });

  test('City Gate burns only the original Sulfur during the lesson', () {
    final deal = ElementDeal(catalog.puzzles.singleWhere((p) => p.id == '026'));
    final at = deal.size.parseCell;
    final original = {'F5'}.map(at).toSet();
    for (final path in deal.level.guide) {
      final stroke = deal.inspect(path)!;
      if (deal.moves == 1) {
        expect(stroke.kind, ElementMove.spark);
        expect(stroke.cells, {'C4', 'D4', 'C5', 'E4'}.map(at).toSet());
      }
      expect(stroke.burnouts, deal.moves == 3 ? original : isEmpty);
      expect(deal.play(path, showSpread: true), isTrue);
      expect(deal.progress[ElementTile.sulfur], deal.moves == 1 ? 2 : 4);
    }
    expect(deal.shutters, isEmpty);
    expect(deal.board[at('E4')], ElementTile.coin);
    expect(deal.board[at('F1')], ElementTile.sulfur);
  });

  test('City Gate refills supply fresh elements throughout every route', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '026');
    for (final route in elementReplays['026']!.values.toSet()) {
      final deal = ElementDeal(puzzle);
      void check(List<ElementTile> board, Map<int, int> falls) {
        for (final fall in falls.entries) {
          final cell = fall.key;
          if (fall.value <= deal.size.rowOf(cell)) continue;
          final tile = board[cell];
          if (tile.element) {
            expect(
              tile,
              tile.base,
              reason: 'Move ${deal.moves} at ${deal.size.cellLabel(cell)}',
            );
          }
        }
      }

      for (final step in route.split(';')) {
        final path = step.split(' ').map(deal.size.parseCell).toList();
        for (final wave in deal.inspect(path)!.resolutions) {
          if (wave.refillBefore case final refill?) {
            check(refill.board, refill.falls);
          }
        }
        expect(deal.play(path), isTrue);
        check(deal.board, deal.fallRows);
      }
    }
  });

  test(
    'winning workshop reprises use the earlier cards, shapes and traces',
    () {
      const openings = {
        '025': [ElementMove.diamond],
        '027': [ElementMove.trace, ElementMove.trace],
        '028': [ElementMove.rectangle],
        '030': [ElementMove.rectangle],
        '032': [ElementMove.diamond],
        '033': [ElementMove.rectangle],
        '037': [ElementMove.spark],
        '041': [ElementMove.tap],
        '043': [ElementMove.make, ElementMove.tap],
      };
      for (final entry in openings.entries) {
        replay(entry.key, 'reprise', (deal, stroke) {
          if (deal.moves >= entry.value.length) return;
          if (entry.key == '043') {
            expect(stroke.path, deal.lesson);
          } else {
            expect(deal.lesson, isNull);
          }
          expect(stroke.kind, entry.value[deal.moves], reason: entry.key);
          if (stroke.kind == ElementMove.tap) {
            expect(
              deal.board[stroke.path.first].rank,
              entry.key == '041' ? 4 : 5,
            );
          }
          if (stroke.isShape) {
            final inside = deal.outlines
                .firstWhere((o) => o.path.toSet().containsAll(stroke.path))
                .inside;
            if (stroke.kind == ElementMove.diamond) {
              expect(
                stroke.cells.every(
                  (i) =>
                      inside.contains(i) ||
                      deal.board[stroke.path.first].tracesWith(deal.board[i]) ||
                      deal.board[i].traceableElement,
                ),
                isTrue,
              );
            } else {
              final mark = deal.board[stroke.path.first];
              expect(
                stroke.cells.every(
                  (i) => inside.contains(i) || mark.tracesWith(deal.board[i]),
                ),
                isTrue,
              );
            }
          }
          if (entry.key == '037') {
            expect(stroke.cells, containsAll(stroke.path));
          }
        });
      }
    },
  );

  test('workshop refills do not deal powers', () {
    const trumps = [ElementTile.fool, ElementTile.magician];
    for (final id in elementReplays.keys.where(
      (id) => int.parse(id) >= 25 && int.parse(id) <= 50,
    )) {
      final p = catalog.puzzles[int.parse(id) - 1];
      final deal = ElementDeal(p);
      for (final step in elementReplays[id]!['clear']!.split(';')) {
        final before = deal.board.where(trumps.contains).toList();
        expect(
          deal.play(step.split(' ').map(p.size.parseCell).toList()),
          isTrue,
        );
        for (final t in deal.board.where(trumps.contains)) {
          expect(before.remove(t), isTrue, reason: id);
        }
      }
    }
  });

  test('a remaining wall keeps a three-Stone workshop deal open', () {
    final puzzle = catalog.puzzles.firstWhere(
      (p) => p.elements.stones.length == 3 && p.id.compareTo('050') <= 0,
    );
    final deal = ElementDeal(puzzle);
    final goal = deal.level.goals[ElementTile.stone];
    expect(goal, 3);
    for (final entry in deal.level.goals.entries) {
      if (entry.key != ElementTile.stone) {
        deal.progress[entry.key] = entry.value;
      }
    }
    deal.progress[ElementTile.stone] = 2;
    expect(deal.won, isFalse);
    expect(deal.outstanding, 1);
  });

  test('the opening Transmute leads to a clear using a wildcard', () {
    var fired = false, usedBall = false;
    replay('046', 'withMagician', (deal, action) {
      if (fired) {
        expect(deal.board, isNot(contains(ElementTile.magician)));
        usedBall |= action.path.any((c) => deal.board[c] == ElementTile.wild);
      }
      if (action.kind == ElementMove.transmute) {
        expect(deal.moves, 0);
        fired = true;
      }
    });
    expect(fired, isTrue);
    expect(usedBall, isTrue);
  });
}
