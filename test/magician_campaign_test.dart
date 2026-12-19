import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'magician_replays.dart';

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
    for (final stroke in magicianReplays[id]![route]!.split(';')) {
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
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '041');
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
    expect(wild.options().any((s) => s.path.last == stamp), isFalse);
  });

  test('shapes leave stamps blank and only matching blasts fill them', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '041');
    final at = puzzle.size.parseCell;
    final stamp = at('B2');
    final rectangle = 'A2 C2 C3 A3 A2'.split(' ').map(at).toList();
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
    final deal = ElementDeal(catalog.puzzles.singleWhere((p) => p.id == '025'));
    final at = deal.size.parseCell;
    final original = {'D4', 'E4', 'F5'}.map(at).toSet();
    for (final path in deal.level.guide) {
      final stroke = deal.inspect(path)!;
      expect(stroke.burnouts, deal.moves == 3 ? original : isEmpty);
      expect(deal.play(path, showSpread: true), isTrue);
      expect(deal.progress[ElementTile.sulfur], 2);
      if (deal.moves == 3) expect(deal.board[at('F1')], ElementTile.sulfur);
    }
    expect(deal.board[at('F2')], ElementTile.kindling);
  });

  test('City Gate refills supply fresh elements throughout every route', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '025');
    for (final route in magicianReplays['025']!.values.toSet()) {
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
        '026': [ElementMove.diamond],
        '027': [ElementMove.make, ElementMove.tap],
        '028': [ElementMove.rectangle],
        '030': [ElementMove.rectangle],
        '032': [ElementMove.diamond],
        '033': [ElementMove.rectangle],
        '037': [ElementMove.spark],
        '041': [ElementMove.make, ElementMove.tap],
        '043': [ElementMove.make, ElementMove.tap],
      };
      for (final entry in openings.entries) {
        replay(entry.key, 'reprise', (deal, stroke) {
          if (deal.moves >= entry.value.length) return;
          expect(deal.lesson, isNull);
          expect(stroke.kind, entry.value[deal.moves], reason: entry.key);
          if (stroke.kind == ElementMove.tap) {
            expect(
              deal.board[stroke.path.first].rank,
              entry.key == '041' ? 3 : 4,
            );
          }
          if (stroke.isShape) {
            expect(stroke.cascades, isFalse);
            if (stroke.kind == ElementMove.diamond) {
              expect(
                stroke.cells.every(
                  (i) =>
                      deal.board[i].grain || deal.board[i] == ElementTile.stone,
                ),
                isTrue,
              );
            } else {
              final mark = deal.board[stroke.path.first];
              expect(
                stroke.cells.every((i) => mark.tracesWith(deal.board[i])),
                isTrue,
              );
            }
          }
          if (entry.key == '037') expect(stroke.sparkLines.length, 3);
        });
      }
    },
  );

  test('each winter Fool supply clears with a shuffle or while saving it', () {
    for (final id in ['029', '040', '044']) {
      for (final route in ['withFool', 'withoutFool']) {
        var seen = false, shuffles = 0;
        replay(id, route, (deal, action) {
          seen |= deal.board.contains(ElementTile.fool);
          if (action.kind == ElementMove.renew) shuffles++;
        });
        expect(seen, isTrue, reason: '$id $route');
        expect(shuffles, route == 'withFool' ? 1 : 0, reason: '$id $route');
      }
    }
  });

  test('the remaining wall at E5 keeps Compositors’ Gallery open', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '049');
    final deal = ElementDeal(puzzle);
    expect(deal.level.goals[ElementTile.stone], 3);
    for (final stroke in magicianReplays['049']!['loss']!.split(';')) {
      final path = stroke.split(' ').map(deal.size.parseCell).toList();
      expect(deal.play(path), isTrue, reason: stroke);
    }
    expect(deal.wallStrengthAt(deal.size.parseCell('C3')), 0);
    expect(deal.wallStrengthAt(deal.size.parseCell('E5')), 2);
    expect(deal.progress[ElementTile.stone], 2);
    for (final goal in deal.level.goals.entries) {
      if (goal.key == ElementTile.stone) continue;
      expect(deal.progress[goal.key], greaterThanOrEqualTo(goal.value));
    }
    expect(deal.remaining, 0);
    expect(deal.won, isFalse);
  });

  test('the first Transmute and the returning Magician have winning uses', () {
    final awardFirings = <(int, int)>{};
    for (final id in ['046', '047', '048', '049', '050']) {
      for (final route in [
        'withMagician',
        'withoutMagician',
        if (id == '046') 'otherFiring',
      ]) {
        var offered = false, fired = false, usedBall = false;
        replay(id, route, (deal, action) {
          if (deal.lesson != null) return;
          offered |= deal.board.contains(ElementTile.magician);
          if (fired) {
            usedBall |= action.path.any(
              (c) => deal.board[c] == ElementTile.wild,
            );
          }
          if (action.kind != ElementMove.transmute) return;
          fired = true;
          if (id == '046') awardFirings.add((deal.moves, action.path.first));
        });
        expect(offered, isTrue, reason: '$id $route');
        expect(fired, route != 'withoutMagician', reason: '$id $route');
        if (fired) expect(usedBall, isTrue, reason: '$id $route');
      }
    }
    expect(awardFirings, hasLength(2));
  });
}
