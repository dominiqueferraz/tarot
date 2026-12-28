import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

ElementDeal _deal(
  List<String> board, {
  Map<String, int> cards = const {},
  bool mixed = false,
  int? seed,
  Map<String, int> goals = const {'W': 60, 'u': 10, 'a': 15, '#': 1},
}) {
  final catalog = jsonDecode(
    File('assets/puzzles/elements.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final level = Map<String, dynamic>.from(
    (catalog['puzzles'] as List).first as Map,
  );
  level.removeWhere(
    (key, _) => const {'scrolls', 'shutters', 'gilding'}.contains(key),
  );
  level.addAll({
    'board': board,
    'seed': ?seed,
    'goals': goals,
    'lesson': <String>[],
    'maxRank': 4,
    'saltEvery': 20,
    'sulfurLines': mixed,
    'openingValues': cards,
    'foolArrival': 0,
  });
  catalog['puzzles'] = [level];
  catalog['diamondFrom'] = level['id'];
  return ElementDeal(PuzzleCatalog.parse(jsonEncode(catalog)).puzzles.single);
}

void main() {
  test('a distant burnout is separate from every open trace', () {
    for (final pair in ['uu', 'aa', 'WW']) {
      final deal = _deal(['${pair}CO', 'SSWC', 'OWSu']);
      deal.board[11] = ElementTile.burning;
      final stroke = deal.inspect([0, 1])!;
      expect(stroke.firstImpact, {0, 1});
      expect(stroke.burnouts, {11});
      expect(deal.play(stroke.path), isTrue);
      expect(deal.progress[ElementTile.sulfur] ?? 0, pair == 'uu' ? 2 : 0);
    }
  });

  test('a falling burnout preserves the earlier hit', () {
    final deal = _deal(['CCCu', 'WWWW', 'WWWW', 'WWWW'], cards: {'B2': 2});
    final at = deal.size.parseCell;
    deal.board[at('D1')] = ElementTile.burning;
    final path = ['A2', 'D2', 'D4', 'A4', 'A2'].map(at).toList();
    final stroke = deal.inspect(path)!;
    expect(stroke.firstImpact, contains(at('D4')));
    expect(stroke.burnouts, {at('D4')});
    expect(stroke.waveImpact(1), isNot(contains(at('D4'))));
  });

  test('forming a rank earns credit only when the formed card fires', () {
    for (final rank in [2, 3, 4]) {
      final d = _deal(['WWWW_', 'SCOOC', 'OWOWS'], goals: {'$rank': 2});
      final at = d.size.parseCell;
      final make = [for (var x = 4 - rank; x <= 4; x++) x];
      expect(d.gains(d.inspect(make)!), 0);
      expect(d.play(make), true);
      final card = d.board[d.formedAt!];
      expect(card.rank, rank);
      expect(card.cardSuit, ElementTile.wand);
      expect(d.progress, isEmpty);
      final tap = [d.formedAt!];
      expect(d.gains(d.inspect(tap)!), 1);
      expect(d.play(tap), true);
      expect(d.progress, {card.goalKey: 1});
      d.board[at('A3')] = ElementTile.read('$rank');
      final plainTap = [at('A3')];
      expect(d.gains(d.inspect(plainTap)!), 1);
      expect(d.play(plainTap), true);
      expect(d.won, true);
    }
  });

  test(
    'matching cards advance their rank once per firing after every fall',
    () {
      final d = _deal(
        ['WWW', 'OWO', 'WWW'],
        goals: {'2': 2, '3': 1},
        cards: {'B1': 2, 'B2': 3, 'B3': 2},
      );
      final path = [
        'A1',
        'C1',
        'C3',
        'A3',
        'A1',
      ].map(d.size.parseCell).toList();
      final action = d.inspect(path)!;
      expect(d.gains(action), 3);
      expect(d.progress, isEmpty);
      final fired = <ElementTile, int>{};
      for (final wave in action.resolutions.skip(1)) {
        final before = wave.refillBefore!;
        expect(before.progress, fired);
        final rank = before.board[wave.origin!].goalKey;
        fired.update(rank, (v) => v + 1, ifAbsent: () => 1);
      }
      expect(fired, {ElementTile.two: 2, ElementTile.three: 1});
      expect(d.play(path), true);
      expect(d.progress, fired);
      expect(d.won, true);
    },
  );

  test('mixed fire leaves adjacent numbered cards unarmed', () {
    final d = _deal(
      ['CCOS', 'auW.', 'OCSW', 'SSWu'],
      cards: {'C2': 2, 'C3': 3},
      mixed: true,
      goals: {'2': 1, '3': 1},
    );
    final path = ['A2', 'B2'].map(d.size.parseCell).toList();
    expect(d.gains(d.inspect(path)!), 0);
    expect(d.play(path), true);
    expect(d.progress[ElementTile.two] ?? 0, 0);
    expect(d.progress[ElementTile.three] ?? 0, 0);
  });

  test('entering a wildcard and dealing a trump grant no rank progress', () {
    final d = _deal(['W**C', 'WWMS', '3SCC'], goals: {'3': 1});
    final at = d.size.parseCell;
    expect(d.gains(d.inspect([at('C2')])!), 0);
    expect(d.play([at('C2')]), true);
    expect(d.progress, isEmpty);
    final stroke = d.options().firstWhere(
      (a) =>
          a.kind == ElementMove.trace &&
          a.path.any((i) => d.board[i] == ElementTile.wild),
    );
    expect(d.gains(stroke), 0);
    expect(d.play(stroke.path), true);
    expect(d.progress, isEmpty);
  });

  test(
    'a surviving Sulfur burns away on the fourth paid move without collection',
    () {
      final d = _deal(['WWOC', 'CCSW', 'OOWC', 'SSSu']);
      final at = d.size.parseCell;
      final sulfur = at('D4');
      for (final next in [
        ElementTile.kindling,
        ElementTile.kindled,
        ElementTile.burning,
      ]) {
        final path = d
            .options(traceDepth: 2)
            .firstWhere(
              (a) =>
                  a.kind == ElementMove.trace &&
                  a.path.every((cell) => d.size.columnOf(cell) != 3),
            )
            .path;
        expect(d.play(path), true);
        expect(d.board[sulfur], next);
      }
      final pair = d
          .options(traceDepth: 2)
          .firstWhere(
            (a) =>
                a.kind == ElementMove.trace &&
                a.path.every((cell) => d.size.columnOf(cell) != 3),
          );
      expect(pair.burnouts, contains(sulfur));
      expect(d.play(pair.path), true);
      expect(d.progress[ElementTile.sulfur], isNull);
      expect(d.board[sulfur], isNot(ElementTile.burning));
    },
  );

  test(
    'the Fool spends a move and shuffles surviving pieces around fixed terrain',
    () {
      final d = _deal(['FWW.', 'C#3SO', 'CCaa', 'SuuW'], cards: {'A2': 3});
      final at = d.size.parseCell;
      d.board[at('C3')] = ElementTile.semi;
      d.board[at('B4')] = ElementTile.burning;
      final before = List.of(d.board);
      final action = d.inspect([at('A1')])!;
      expect(action.burnouts, {at('B4')});
      expect(d.board, before);
      expect(d.play(action.path), true);
      expect(d.board[at('D1')], ElementTile.water);
      expect(d.wallStrengthAt(at('B2')), 3);
      expect(d.board[at('B2')], ElementTile.stone);
      expect(
        d.board,
        containsAll([
          ElementTile.forming,
          ElementTile.settling,
          ElementTile.kindling,
          before[at('A2')],
        ]),
      );
      expect(d.board, isNot(contains(ElementTile.burning)));
      expect(d.board, isNot(contains(ElementTile.fool)));
      expect(d.arrivals, 2);
      expect(d.moves, 1);
      expect(d.progress, isEmpty);
    },
  );

  test(
    'both trumps favour more playable shapes and longer traces across deals',
    () {
      for (final power in ['F', 'M']) {
        final helped = [0, 0, 0], randomised = [0, 0, 0];
        final layouts = <String>{};
        for (var seed = 0; seed < 48; seed++) {
          final d = _deal([
            '${power}SCWO',
            'WOCCS',
            'SOCWO',
            'CCSWW',
            'WCSOO',
          ], seed: seed);
          final before = List.of(d.board);
          expect(d.play([0]), true);
          layouts.add(d.board.join());
          final actual = List.of(d.board);
          final random = Random(seed);
          if (power == 'F') {
            d.board.shuffle(random);
          } else {
            final shuffled = [for (var i = 1; i < before.length; i++) i]
              ..shuffle(random);
            d.board.setAll(1, before.skip(1));
            for (final i in shuffled.take(4)) {
              d.board[i] = ElementTile.wild;
            }
          }
          for (final totals in [randomised, helped]) {
            if (identical(totals, helped)) d.board.setAll(0, actual);
            for (final move in d.options(traceDepth: 3)) {
              if (move.kind == ElementMove.diamond) totals[0]++;
              if (move.kind == ElementMove.rectangle) {
                final path = move.path;
                if ((d.size.columnOf(path[0]) - d.size.columnOf(path[2]))
                        .abs() ==
                    (d.size.rowOf(path[0]) - d.size.rowOf(path[2])).abs()) {
                  totals[1]++;
                }
              }
              if (move.kind == ElementMove.trace && move.path.length == 3) {
                totals[2]++;
              }
            }
          }
        }
        expect(layouts.length, greaterThan(1));
        for (var i = 0; i < helped.length; i++) {
          expect(
            helped[i],
            greaterThan(randomised[i]),
            reason: '$power, opportunity $i',
          );
        }
      }
    },
  );

  test('stone blocks outlines until the last stud cracks', () {
    final d = _deal(['WWWW', 'W#2WW', 'WWWW', 'WSOO'], cards: {'C2': 2});
    final at = d.size.parseCell, rock = at('B2');
    final corners = ['A2', 'D2', 'D3', 'A3', 'A2'].map(at).toList();
    expect(d.inspect(corners), isNull);
    expect(d.play([at('C2')]), true);
    expect(d.wallStrengthAt(rock), 1);
    expect(d.board[rock], ElementTile.stone);
    expect(d.progress[ElementTile.stone], isNull);
    d.board[at('C3')] = ElementTile.wand3;
    expect(d.gains(d.inspect([at('C3')])!), greaterThan(0));
    expect(d.play([at('C3')]), true);
    expect(d.wallStrengthAt(rock), 0);
    expect(d.board[rock], isNot(ElementTile.stone));
    expect(d.progress[ElementTile.stone], 1);
    for (final cell in corners) {
      d.board[cell] = ElementTile.wand;
    }
    expect(d.inspect(corners)?.kind, ElementMove.rectangle);
  });

  test('mixed fire leaves the wall beyond the trace intact', () {
    const board = ['au..', 'WaWW', 'W#3OW', 'WOWW'];
    final d = _deal(board, mixed: true), locked = _deal(board);
    final at = d.size.parseCell;
    final path = ['A1', 'B1', 'B2'].map(at).toList();
    expect(locked.inspect(path), isNull);
    final a = d.inspect(path)!;
    expect(a.kind, ElementMove.spark);
    expect(a.cells, path.toSet());
    expect(d.play(path), true);
    expect(d.wallStrengthAt(at('B3')), 3);
    expect(d.progress[ElementTile.sulfur], 1);
    expect(d.progress[ElementTile.salt], 2);
  });

  test('mixed fire removes one Salt layer and collects burning Sulfur', () {
    final d = _deal(['auCC', 'aaau', 'Cuau', 'uCCC'], mixed: true);
    d.board[0] = ElementTile.crystal;
    d.board[1] = ElementTile.burning;
    d.board[4] = ElementTile.semi;
    d.board[5] = ElementTile.forming;
    d.board[6] = ElementTile.settling;
    d.board[7] = ElementTile.kindling;
    d.board[9] = ElementTile.kindled;
    const path = [0, 1];
    final fire = d.inspect(path)!;
    expect(fire.resolutions.single.disappearing, {1, 6, 7, 9, 10, 11});
    expect(fire.burnouts, isEmpty);
    expect(d.gains(fire), 6);
    expect(d.play(path), isTrue);
    expect(d.progress, {ElementTile.salt: 2, ElementTile.sulfur: 4});
    expect(d.board[12], ElementTile.kindling);
  });

  test('mixed fire stops at cards and surviving elements age once', () {
    final d = _deal(
      ['CCOS', 'auW.', 'OCSW', 'SSWu'],
      cards: {'C2': 2, 'C3': 3},
      mixed: true,
    );
    final at = d.size.parseCell;
    final path = [at('A2'), at('B2')], action = d.inspect(path)!;
    expect(action.cells, path.toSet());
    expect(action.resolutions.single.origin, isNull);
    expect(d.play(path), true);
    expect(d.progress[ElementTile.sulfur], 1);
    expect(d.board[at('D4')], ElementTile.kindling);
  });

  test(
    'four spread-out landings replay exactly and preserve the water and stone',
    () {
      const board = ['MWCO', 'WWWW', '..#2O', 'uCCS'];
      final a = _deal(board), b = _deal(board);
      final targets = a.inspect([0])!.cells;
      expect(targets.length, 4);
      for (final i in targets) {
        for (final j in targets.where((j) => j != i)) {
          expect(
            max(
              (a.size.columnOf(i) - a.size.columnOf(j)).abs(),
              (a.size.rowOf(i) - a.size.rowOf(j)).abs(),
            ),
            greaterThan(1),
          );
        }
      }
      expect(a.inspect([0])!.cells, targets);
      expect(b.inspect([0])!.cells, targets);
      expect(targets.every((i) => a.board[i].pip), true);
      expect(a.play([0]), true);
      expect(b.play([0]), true);
      expect(a.board, b.board);
      expect(a.board.where((t) => t == ElementTile.wild).length, 4);
      expect(targets.every((i) => a.board[i] == ElementTile.wild), true);
      expect(a.progress, isEmpty);
    },
  );

  test('crowded pips share the drop with other separated playable cells', () {
    final d = _deal(['WW..a', 'WW...', '..M..', '.....', 'a...a']);
    final start = d.board.indexOf(ElementTile.magician);
    final cells = d.inspect([start])!.cells;
    expect(cells.length, 4);
    expect(cells.any((i) => !d.board[i].pip), true);
    for (final cell in cells) {
      expect(
        cells.where(
          (other) =>
              (d.size.columnOf(cell) - d.size.columnOf(other)).abs() <= 1 &&
              (d.size.rowOf(cell) - d.size.rowOf(other)).abs() <= 1,
        ),
        [cell],
      );
    }
  });

  test('dragging across suit pips along an outline matches its four chosen corners', () {
    final d = _deal(['WC*W', 'OSOO', 'WOWW', 'OSSC']);
    final at = d.size.parseCell;
    final corners = ['A1', 'C1', 'C3', 'A3', 'A1'].map(at).toList();
    final drag = [
      'A1',
      'B1',
      'C1',
      'C2',
      'C3',
      'B3',
      'A3',
      'A2',
      'A1',
    ].map(at).toList();
    final other = ElementDeal(d.puzzle);
    expect(d.inheritedTile(drag, at('C1')), ElementTile.wand);
    expect(d.inspect(drag)?.kind, ElementMove.rectangle);
    expect(d.gains(d.inspect(drag)!), other.gains(other.inspect(corners)!));
    expect(d.play(drag), true);
    expect(other.play(corners), true);
    expect(d.board, other.board);
    expect(d.progress, other.progress);
  });

  test('consecutive wildcards inherit from the previous entered shape', () {
    final d = _deal(['W**C', 'WOSC', 'uSSC', 'COWO']);
    final at = d.size.parseCell;
    final forward = ['A1', 'B1', 'C1'].map(at).toList();
    final reverse = ['D1', 'C1', 'B1'].map(at).toList();
    expect(d.inheritedTile(forward, at('C1')), ElementTile.wand);
    expect(d.inheritedTile(reverse, at('B1')), ElementTile.cup);
    expect(d.inheritedTile([at('A1')], at('B1')), ElementTile.wild);
    expect(d.inspect([at('B1'), at('A1')]), isNull);
    expect(d.gains(d.inspect(forward)!), 3);
    expect(d.play(forward), true);
    expect(d.progress[ElementTile.wand], 3);
  });
}
