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
          if (const {'026', '028', '030', '033'}.contains(entry.key)) {
            expect(
              stroke.resolutions.any((stage) => stage.origin != null),
              isTrue,
            );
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
    expect(deal.level.goals[ElementTile.stone], 2);
    for (final stroke in magicianReplays['049']!['loss']!.split(';')) {
      final path = stroke.split(' ').map(deal.size.parseCell).toList();
      expect(deal.play(path), isTrue, reason: stroke);
    }
    expect(deal.wallStrengthAt(deal.size.parseCell('C3')), 0);
    expect(deal.wallStrengthAt(deal.size.parseCell('E5')), 2);
    expect(deal.progress[ElementTile.stone], 1);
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
