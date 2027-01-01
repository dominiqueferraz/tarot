import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/stroke.dart';

const _size = BoardSize(7, 7);
int _i(String cell) => _size.parseCell(cell);
List<int> _path(String cells) => cells.split(' ').map(_i).toList();

PuzzleCatalog _catalog(
  Map<String, String> pieces, {
  Map<String, int> goals = const {},
  Map<String, int> ranks = const {},
  Map<String, int> facing = const {},
  int zincEvery = 0,
  String? gilding,
  String? den,
}) {
  final cells = List.filled(49, 'W');
  pieces.forEach((k, v) => cells[_i(k)] = v);
  return PuzzleCatalog.parse(
    jsonEncode({
      'version': 3,
      'diamondFrom': '241',
      'puzzles': [
        {
          'id': '241',
          'scene': 'strength241',
          'textKey': 'strength241',
          'board': [
            for (var i = 0; i < 49; i += 7) cells.sublist(i, i + 7).join(),
          ],
          'openingValues': ranks,
          'facing': facing,
          'goals': {'W': 99, ...goals},
          'maxRank': 10,
          'saltEvery': 0,
          'foolArrival': 0,
          'zincEvery': zincEvery,
          if (gilding != null) ...{
            'gilding': true,
            'tuning': {'gildedCell': gilding},
          },
          'moves': 24,
          'seed': 197,
          'lesson': <String>[],
          if (den != null)
            'companion': {
              'animal': 'lion',
              'start': 'A4',
              'home': den,
              'moves': 24,
            },
        },
      ],
    }),
  );
}

ElementDeal _deal(
  Map<String, String> pieces, {
  Map<String, int> goals = const {},
  Map<String, int> ranks = const {},
  Map<String, int> facing = const {},
  int zincEvery = 0,
  String? gilding,
  String? den,
}) => ElementDeal(
  _catalog(
    pieces,
    goals: goals,
    ranks: ranks,
    facing: facing,
    zincEvery: zincEvery,
    gilding: gilding,
    den: den,
  ).puzzles.single,
);

void main() {
  test('a suit trace collects isolated Zinc without an arc', () {
    final deal = _deal({'C3': '+', 'B5': '+', 'D6': '+'}, goals: {'+': 3});
    final path = _path('A3 B3 C3');
    final stroke = deal.inspect(path)!;
    expect(stroke.resolutions.expand((wave) => wave.zincArcs), isEmpty);
    expect(deal.play(path), isTrue);
    expect(deal.progress[ElementTile.zinc], 1);
  });

  test('Zinc reads all crossing spans from the opening and scores once', () {
    final deal = _deal(
      {'B4': '+', 'D4': '+', 'F4': '+', 'D6': '+', 'E4': 'I'},
      goals: {'+': 4},
    );
    final wave = deal.openingWaves.single;
    expect(wave.zincArcs, [_path('B4 C4 D4 E4 F4'), _path('D4 D5 D6')]);
    expect(wave.targets, _path('B4 C4 D4 E4 F4 D5 D6').toSet());
    expect(deal.progress[ElementTile.wand], 2);
    expect(deal.board[_i('E4')], ElementTile.warpedIron);
    expect(deal.progress[ElementTile.zinc], 4);
    expect(deal.moves, 0);
  });

  test('opening Zinc spreads gold from beside the middle of its span', () {
    final d = _deal(
      {'B4': '+', 'F4': '+'},
      goals: {'gilding': 49},
      gilding: 'D3',
    );
    expect(d.gilded, _path('D3 B4 C4 D4 E4 F4').toSet());
    expect(d.progress[ElementTile.gilding], 6);
  });

  test('only the arc after a turn spreads from the rotated gold', () {
    final d = _deal(
      {'C4': '+', 'D4': '&', 'D2': '+'},
      goals: {'gilding': 49},
      gilding: 'E3',
    );
    final path = _path('D4 D4');
    final action = d.inspect(path)!;
    expect(d.gildingWave(action, 0), isEmpty);
    expect(d.gildingWave(action, 1), _path('D4 E4 F4').toSet());
    expect(d.gilded, {_i('E3')});
    expect(d.play(path), isTrue);
    expect(d.gilded, _path('E5 D4 E4 F4').toSet());
    expect(d.progress[ElementTile.gilding], 4);
  });

  test('Zinc arms a number that fires from where it falls', () {
    final deal = _deal(
      {'B2': '+', 'F2': '+', 'C5': '+', 'G5': '+'},
      ranks: {'C2': 5},
    );
    expect(deal.openingWaves.first.zincArcs, hasLength(2));
    final blast = deal.openingWaves[1];
    expect(blast.origin, _i('C3'));
    expect(blast.refillBefore!.board[blast.origin!], ElementTile.wand5);
    expect(deal.moves, 0);
  });

  test('replenished Zinc automatically discharges after a plain trace', () {
    final deal = _deal({'B1': '+'}, zincEvery: 3, goals: {'+': 2});
    final path = _path('C7 D7');
    final move = deal.inspect(path)!;
    expect(move.resolutions.last.zincArcs, [_path('B1 C1')]);
    expect(deal.moves, 0);
    expect(deal.play(path), isTrue);
    expect(deal.moves, 1);
    expect(deal.progress[ElementTile.zinc], 2);
    expect(deal.board, isNot(contains(ElementTile.zinc)));
  });

  test('Zinc settles before a previously armed card fires', () {
    final deal = _deal({'B1': '+', 'F4': '+', 'B7': r'$'}, ranks: {'A6': 3});
    final path = _path('B7');
    final waves = deal.inspect(path)!.resolutions;
    expect(waves[1].zincArcs, [_path('B4 C4 D4 E4 F4')]);
    expect(waves[2].origin, _i('A7'));
    expect(deal.play(path), isTrue);
    expect(deal.moves, 1);
  });

  test('Whirlwind hits its rounded area once, with no corner squares', () {
    final deal = _deal({'D4': r'$', 'E3': 'I', 'C4': '_', 'F4': 'F'});
    final path = _path('D4');
    final action = deal.inspect(path)!;
    expect(action.kind, ElementMove.whirlwind);
    expect(action.cells, hasLength(19));
    for (final cell in _path('B2 F2 B6 F6 C4 F4')) {
      expect(action.cells, isNot(contains(cell)));
    }
    expect(deal.play(path), isTrue);
    expect(deal.board[_i('E3')], ElementTile.warpedIron);
    expect(deal.progress[ElementTile.wand], 17);
    expect(deal.board, containsAll([ElementTile.blank, ElementTile.fool]));
    expect(deal.moves, 1);
  });

  test('Whirlwind spends the reserve sword and clips its edges', () {
    final deal = _deal({'B1': '.'});
    final reserve = ArcanaReserve(
      saved: [
        '0',
        for (final card in ArcanaReserve.cards)
          card == ElementTile.strength ? '1' : '0',
        'wheel=2',
      ],
    );
    expect(reserve.place(deal, _i('A1'), ElementTile.strength), isTrue);
    expect(deal.inspect([0])!.cells, hasLength(7));
    expect(reserve.count(ElementTile.strength), 0);
    expect(deal.play([0]), isTrue);
    expect(deal.progress[ElementTile.wand], 6);
  });

  test('elastic ends survive hits and reject incomplete traces', () {
    expect(() => _deal({'B2': ':'}), throwsFormatException);
    final deal = _deal({'B2': ':', 'F2': ':', 'D2': r'$'});
    expect(deal.play(_path('D2')), isTrue);
    expect(deal.hasElastic, isTrue);
    for (final route in [
      'B2',
      'B2 C2 D2',
      'B2 C3 D2 E2 F2',
      'B2 C2 B2',
      'B2 F2',
    ]) {
      expect(deal.play(_path(route)), isFalse, reason: route);
    }
    expect(deal.moves, 1);
    expect(deal.elasticPaths, isNotEmpty);
  });

  test('each clear connection scores one pair and preserves unused ends', () {
    const ends = {
      'B2': ':',
      'D2': ':',
      'F2': ':',
      'B5': ':',
      'D5': ':',
      'F5': ':',
    };
    final deal = _deal(ends, goals: {':': 3});
    expect(() => _deal(ends, goals: {':': 4}), throwsFormatException);
    expect(deal.canExtendElastic(_path('B2 C2 D2 E2 F2')), isFalse);
    final pairs = {
      for (final route in deal.elasticPaths) (route.first, route.last),
    };
    expect(pairs, hasLength(14));
    final live = ends.keys.map(_i).toSet();
    for (final (i, text) in [
      'D2 D3 D4 D5',
      'F2 E2 D2 C2 B2',
      'B5 C5 D5 E5 F5',
    ].indexed) {
      final path = _path(text);
      final move = deal.inspect(path)!;
      final gain = deal.gains(move);
      final before = deal.outstanding;
      expect(deal.play(path), isTrue);
      expect(before - deal.outstanding, gain);
      live.removeAll([path.first, path.last]);
      expect(deal.progress[ElementTile.elastic], i + 1);
      expect(deal.hasElastic, live.isNotEmpty);
      expect({
        for (final (cell, tile) in deal.board.indexed)
          if (tile == ElementTile.elastic) cell,
      }, live);
      expect(deal.canExtendElastic(path), isFalse);
    }
  });

  test('elastic follows either clear corner from either end', () {
    for (final text in ['B2 B3 B4 C4 D4 E4 F4', 'B2 C2 D2 E2 F2 F3 F4']) {
      final route = _path(text);
      for (final path in [route, route.reversed.toList()]) {
        final deal = _deal({'B2': ':', 'F4': ':', 'C4': 'O', 'E4': 'C'});
        final action = deal.inspect(path)!;
        expect(action.kind, ElementMove.elastic);
        expect(action.path, path);
        expect(action.cells, path.toSet());
        expect(deal.play(path), isTrue);
        expect(deal.hasElastic, isFalse);
        expect(deal.moves, 1);
      }
    }
  });

  test('bands cannot detour or pass through elements and obstacles', () {
    final deal = _deal({'B2': ':', 'F2': ':'});
    expect(deal.play(_path('B2 B3 B4 C4 D4 E4 F4 F3 F2')), isFalse);
    final path = _path('B2 C2 D2 E2 F2');
    for (final tile in ElementTile.values.where(
      (t) => t.coverElement || t.fixedObstacle || t == ElementTile.water,
    )) {
      deal.board[_i('D2')] = tile;
      expect(deal.inspect(path), isNull, reason: tile.name);
    }
    for (final tile in ElementTile.values.where((t) => t.card || t.trump)) {
      deal.board[_i('D2')] = tile;
      expect(deal.canExtendElastic(path), isTrue, reason: tile.name);
    }
    deal.scrolls.add(_i('D2'));
    expect(deal.canExtendElastic(path), isFalse);
    expect(deal.moves, 0);
  });

  test('a blocked corner never reroutes the snap through the other corner', () {
    final deal = _deal({'B2': ':', 'F4': ':', 'F2': 't'});
    final blocked = _path('B2 C2 D2 E2 F2 F3 F4');
    final open = _path('B2 B3 B4 C4 D4 E4 F4');
    expect(deal.canExtendElastic(blocked.take(2).toList()), isFalse);
    expect(deal.play(blocked), isFalse);
    expect(deal.elasticPaths, unorderedEquals([open, open.reversed.toList()]));
    expect(deal.inspect(open)!.cells, open.toSet());
    expect(deal.play(open), isTrue);
    expect(deal.moves, 1);
  });

  test('unused ends fall into a released pair’s lane and still score once', () {
    final deal = _deal(
      {'B2': ':', 'F2': ':', 'B4': ':', 'F4': ':', 'B6': ':', 'F6': ':'},
      goals: {':': 3},
    );
    for (final (index, row) in [6, 5, 4].indexed) {
      final path = _path('B$row C$row D$row E$row F$row');
      expect(deal.elasticPaths, contains(equals(path)));
      expect(deal.play(path), isTrue);
      expect(deal.progress[ElementTile.elastic], index + 1);
    }
    expect(deal.hasElastic, isFalse);
  });

  test('falling ends connect from their new squares and arm cards', () {
    final deal = _deal({'B2': ':', 'F2': ':'}, ranks: {'E2': 2});
    expect(deal.play(_path('B3 C3')), isTrue);
    expect(deal.board[_i('B3')], ElementTile.elastic);
    expect(deal.inspect(_path('B2 C2 D2 E2 F2')), isNull);
    final path = _path('B3 B2 C2 D2 E2 F2');
    expect(deal.elasticPaths, contains(equals(path)));
    expect(deal.inspect(path)!.resolutions[1].origin, _i('E2'));
    expect(deal.play(path), isTrue);
    expect(deal.hasElastic, isFalse);
  });

  test('lion jumps three or four and enters its den only on an exact jump', () {
    final deal = _deal({'B4': 'C', 'C4': 'S'}, den: 'E4', ranks: {'D4': 5});
    for (final route in [
      'A4 B4',
      'A4 B4 C4',
      'A4 B4 C4 C3',
      'A4 D4',
      'A4 B3 C2 D1',
    ]) {
      expect(deal.play(_path(route)), isFalse, reason: route);
    }
    expect(deal.lionLandings, _path('A1 A7 D4 E4').toSet());
    expect(
      deal.inspect(_path('A4 B4 C4 D4'))!.resolutions.first.origin,
      _i('D4'),
    );
    expect(deal.play(_path('A4 B4 C4 D4 E4')), isTrue);
    expect(deal.companionHome, isTrue);
    expect(_path('B4 C4 D4').map((i) => deal.board[i]), [
      ElementTile.cup,
      ElementTile.sword,
      ElementTile.wand5,
    ]);
    expect(deal.moves, 1);
  });

  test('obstacles block both lion landings and longer jumps', () {
    for (final tile in ['I', 'J', '#4', '[', ']', '?', '|', ':']) {
      final d = _deal(
        {'D4': tile, if (tile == ':') 'G1': ':'},
        facing: {if ('[]?'.contains(tile)) 'D4': 0},
        goals: {if (tile == '|') '|': 3},
        den: 'E4',
      );
      final start = _path('A4 B4 C4 D4');
      expect(d.lionLandings, isNot(contains(_i('D4'))), reason: tile);
      expect(d.canExtendLion(start), isFalse, reason: tile);
      expect(d.play(start), isFalse, reason: tile);
      expect(d.play([...start, _i('E4')]), isFalse, reason: tile);
      expect(d.moves, 0);
    }
  });

  test(
    'a lion clears its non-obstacle landing without hitting intervening cards',
    () {
      for (final entry in {
        'W': ElementTile.wand,
        '~': ElementTile.phosphorus,
      }.entries) {
        final deal = _deal(
          {'D4': entry.key, 'B4': 'C', 'C4': 'O'},
          goals: {entry.value.symbol: 99},
          den: 'E4',
        );
        expect(deal.play(_path('A4 B4 C4 D4')), isTrue);
        expect(deal.animalCell, _i('D4'));
        expect(deal.board[_i('D4')], ElementTile.water);
        expect(deal.progress[entry.value], 1);
        expect(deal.play(_path('D4 E4')), isFalse);
        expect(deal.play(_path('D4 C4 B4 A4')), isTrue);
        expect(deal.play(_path('A4 B4 C4 D4 E4')), isTrue);
      }
    },
  );

  test(
    'lion triggers Tin once, reserves its landing and allows ordinary cascades',
    () {
      final deal = _deal({'D4': 't', 'C4': 'I'}, den: 'G7', ranks: {'D7': 3});
      final jump = _path('A4 B4 C4 D4');
      expect(deal.inspect(jump), isNull);
      final open = _deal({'D4': 't', 'E4': 'I'}, den: 'G7', ranks: {'D7': 3});
      expect(open.inspect(jump)!.resolutions.first.targets, contains(_i('D7')));
      expect(open.play(jump), isTrue);
      expect(open.animalCell, _i('D4'));
      expect(open.board[_i('D4')], ElementTile.water);
      expect(open.board[_i('E4')], ElementTile.warpedIron);
      expect(open.moves, 1);
    },
  );

  test(
    'Lovers choice is distinct from jumping onto the next numbered card',
    () {
      final deal = _deal({'D4': 'L'}, den: 'G7', ranks: {'E4': 5});
      final path = _path('A4 B4 C4 D4');
      expect(deal.inspect(path), isNull);
      expect(deal.inspect([...path, _i('E4')])!.lionLanding, _i('E4'));
      final action = deal.lionChoices(path).single;
      expect(deal.inspect(action)!.effect.kind, ElementMove.attract);
      expect(deal.play(action), isTrue);
      expect(deal.animalCell, _i('D4'));
      expect(deal.board, isNot(contains(ElementTile.lovers)));
      expect(deal.moves, 1);
    },
  );

  test(
    'lion turns the Wheel in one move and preserves the choice on resume',
    () async {
      final catalog = _catalog(
        {'D4': '&', 'B1': '+', 'C3': ':', 'F3': ':'},
        den: 'G7',
        zincEvery: 5,
      );
      final path = _path('A4 B4 C4 D4');
      for (final clockwise in [true, false]) {
        String? saved;
        final active = ActiveDeal(
          catalog.puzzles.single,
          (value) async => saved = value,
        );
        final deal = active.elements;
        expect(deal.inspect(path), isNull);
        final choice = deal.lionChoices(path)[clockwise ? 0 : 1];
        expect(deal.inspect(choice)!.clockwise, clockwise);
        expect(deal.play(choice), isTrue);
        active.move(choice);
        await active.pending;
        final copy = ActiveDeal.restore(saved!, catalog, 0, null)!.elements;
        expect(copy.board, deal.board);
        expect(copy.level.elasticEnds, deal.level.elasticEnds);
        expect(copy.animalCell, deal.animalCell);
        expect(copy.homeCell, deal.homeCell);
        expect(copy.quarterTurns, clockwise ? 1 : 3);
        expect(copy.moves, 1);
      }
    },
  );

  test('Zinc keeps checking refills until there is no alignment', () {
    final deal = _deal({}, zincEvery: 1, goals: {'+': 4});
    final path = _path('C7 D7');
    final action = deal.inspect(path)!;
    expect(
      action.resolutions.where((w) => w.zincArcs.isNotEmpty),
      hasLength(24),
    );
    final option = deal
        .options(traceDepth: 2, includeShapes: false)
        .firstWhere(
          (move) =>
              move.path.first == path.first && move.path.last == path.last,
        );
    expect(option.resolutions.length, action.resolutions.length);
    expect(deal.play(path), isTrue);
    expect(deal.progress[ElementTile.zinc], 48);
    expect(deal.moves, 1);
  });

  test('a lion jump and its Zinc refill share the same preview and move', () {
    final deal = _deal({'B1': '+'}, den: 'G7', zincEvery: 1, goals: {'+': 3});
    final path = _path('A4 B4 C4 D4');
    final action = deal.inspect(path)!;
    expect(action.effect.resolutions.last.zincArcs, [_path('A1 B1')]);
    expect(deal.play(path), isTrue);
    expect(deal.progress[ElementTile.zinc], 50);
    expect(deal.animalCell, _i('D4'));
    expect(deal.moves, 1);
  });

  test('a lion triggers the full Whirlwind on landing and stays in place', () {
    final deal = _deal({
      'D4': r'$',
      'B4': 'C',
      'C4': 'S',
      'F4': 'I',
    }, den: 'G7');
    final jump = _path('A4 B4 C4 D4');
    final action = deal.inspect(jump)!;
    expect(action.effect.kind, ElementMove.whirlwind);
    expect(action.firstImpact, hasLength(21));
    expect(deal.play(jump), isTrue);
    expect(deal.animalCell, _i('D4'));
    expect(deal.board[_i('F4')], ElementTile.warpedIron);
    expect(deal.board, isNot(contains(ElementTile.strength)));
    expect(deal.progress[ElementTile.wand], 17);
    expect(deal.moves, 1);
  });

  test('any lion escape offers a closer takeoff and no direct jump home', () {
    final deal = _deal({}, den: 'E4', goals: {'W': 6});
    expect(deal.play(_path('A4 B4 C4 D4 E4')), isTrue);
    expect(deal.play(_path('A7 B7 C7')), isTrue);
    expect(deal.wander, isNotNull);
    final home = deal.homeCell!;
    expect(deal.lionLandings, isNot(contains(home)));
    final distance = deal.distance(deal.animalCell!, home);
    expect(
      deal.lionLandings.any((i) => deal.distance(i, home) < distance),
      isTrue,
    );
  });

  test(
    'Zinc and Whirlwind respect shield openings without breaking mirrors',
    () {
      final zinc = _deal(
        {'B4': '+', 'F4': '+', 'D4': '?', 'C4': '[', 'E4': ']'},
        facing: {'D4': 3, 'C4': 3, 'E4': 0},
      );
      expect(zinc.board[_i('D4')], ElementTile.mirror);
      expect(zinc.board[_i('E4')], ElementTile.cogwheel);
      expect(zinc.board, isNot(contains(ElementTile.shield)));
      final sword = _deal(
        {'C4': '[', 'D4': r'$', 'E4': ']', 'D5': '?'},
        facing: {'C4': 3, 'E4': 3, 'D5': 0},
        gilding: 'D1',
        goals: {'gilding': 49},
      );
      expect(sword.play(_path('D4')), isTrue);
      expect(sword.gilded, containsAll(_path('D1 D2 D4 D6')));
      expect(sword.gilded, isNot(contains(_i('D5'))));
      expect(sword.board[_i('D6')], ElementTile.mirror);
      expect(sword.board[_i('C6')], ElementTile.shield);
      expect(sword.board, isNot(contains(ElementTile.cogwheel)));
    },
  );
}
