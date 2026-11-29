import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/stroke.dart' show BoardDirection;
import 'package:tarot_squared/fool/stroke_checker.dart' show StrokeChecker;

import 'campaign_players.dart';
import 'marks_replays.dart';

const _catalogPath = 'assets/puzzles/marks.json';

PuzzleDefinition _puzzle(
  List<String> board,
  List<String> ranks, {
  String suit = 'W',
  String? requests,
  int quota = 20,
  String? aimDirection,
  int limit = 3,
  bool powers = false,
  bool pivots = false,
  bool diamonds = false,
}) {
  final row = board.indexWhere((line) => line.contains('L'));
  final cell = '${String.fromCharCode(65 + board[row].indexOf('L'))}${row + 1}';
  return PuzzleCatalog.parse(
    jsonEncode({
      'version': 2,
      'rankLimit': limit,
      'diamondFrom': diamonds ? '001' : null,
      'rules': {
        'shapeProgress': 4,
        'cornerProgressPerPiece': 1,
        'refillSamples': 1,
        'refillLowerRow': 4,
        'refillLowerPairWeight': 1,
        'refillOtherPairWeight': 1,
        'refillAimWeight': 1,
      },
      'puzzles': [
        {
          'id': '001',
          'scene': 'ridge',
          'textKey': 'foolsStep',
          'board': board,
          'ranks': ranks,
          'target': {
            'cell': cell,
            'label': 'trailMarker',
            'suit': ?(requests == null ? suit : null),
            'requests': ?requests,
            'quota': ?(requests == null ? quota : null),
            'aimDirection': ?aimDirection,
          },
          'powers': powers,
          'pivots': pivots,
          'moves': 24,
          'par': 19,
          'refill': {
            'type': 'ribbons',
            'columns': [for (var i = 0; i < board.first.length; i++) 'W2CSO3'],
          },
        },
      ],
    }),
  ).puzzles.single;
}

List<int> _path(PuzzleDefinition puzzle, String cells) =>
    (cells.startsWith('RANK ') ? cells.substring(5) : cells)
        .split(' ')
        .map(puzzle.size.parseCell)
        .toList();

Stroke? _draw(PuzzleDefinition puzzle, String cells) =>
    PuzzleDeal(puzzle).inspect(_path(puzzle, cells));

List<String>? _probedClear(PuzzleDefinition puzzle) {
  final table = CampaignTable(puzzle);
  for (final style in [PlayerStyle.planner, PlayerStyle.steady]) {
    for (var seed = 0; seed < 8; seed++) {
      final run = table.play(style, seed, stopAt: puzzle.par);
      if (run.clearedWithin(puzzle.par)) return run.route;
    }
  }
  return null;
}

void main() {
  group('cards', () {
    Stroke? rankUp(String ranks, String path, {int limit = 3}) {
      final puzzle = _puzzle(
        ['WWWW', 'CSCS', 'SCSL'],
        [ranks, '1111', '1110'],
        limit: limit,
      );
      return PuzzleDeal(puzzle).inspect(_path(puzzle, path), rankUp: true);
    }

    test('only two orthogonal neighbors of one suit can rank up', () {
      final pair = rankUp('1111', 'A1 B1')!;
      expect(pair.packed, {1: 2});
      expect(pair.aimedCell, isNull);
      expect(pair.hasCaneMotion, isFalse);
      expect(rankUp('2111', 'A1 B1')?.cleared, {0});
      expect(rankUp('2111', 'A1 C1'), isNull);
      expect(rankUp('1111', 'A1 B2'), isNull);
      expect(rankUp('1111', 'A1 A2'), isNull);
      expect(rankUp('1111', 'A1 B1 C1'), isNull);
      expect(rankUp('2311', 'A1 B1'), isNull);
      expect(rankUp('3311', 'A1 B1'), isNull);
    });

    test('rank-up overflow stays in the source cell', () {
      final puzzle = _puzzle(
        ['WWCS', 'CSCS', 'SCSL'],
        ['2211', '1111', '1110'],
      );
      final deal = PuzzleDeal(puzzle);
      deal.play(_path(puzzle, 'A1 B1'), rankUp: true);
      expect(deal.board.take(2), [Suit.wand, Suit.wand]);
      expect([deal.valueAt(0), deal.valueAt(1)], [1, 3]);
    });

    test('tracing a pair or a longer chain clears every card', () {
      final puzzle = _puzzle(
        ['WWWW', 'CSCS', 'SCSL'],
        ['3333', '1111', '1110'],
      );
      final pair = _draw(puzzle, 'A1 B1')!;
      expect(pair.cleared, {0, 1});
      expect(pair.packed, isEmpty);
      final chain = _draw(puzzle, 'A1 B1 C1 D1')!;
      expect(chain.cleared, {0, 1, 2, 3});
      expect(chain.packed, isEmpty);
      expect(chain.aimedCell, isNull);
    });
  });

  group('targets', () {
    Stroke? draw(
      String row,
      String ranks,
      String path, {
      String? requests,
      String? aimDirection,
    }) => _draw(
      _puzzle(
        [row, 'CSCSCS'],
        [ranks, '111111'],
        requests: requests,
        aimDirection: aimDirection,
      ),
      path,
    );

    test('a path into a target delivers the card it makes', () {
      final stroke = draw('WWLSOC', '110111', 'A1 B1 C1')!;
      expect(stroke.card, 2);
      expect(stroke.aimedCell, 2);
      expect(stroke.gains.values.single, 2);
      expect(stroke.cleared, {0, 1});
      expect(draw('WWLSOC', '110111', 'A1 B1')!.gains, isEmpty);
    });

    test('a delivery needs two cards', () {
      expect(draw('SWLSOC', '130111', 'B1 C1'), isNull);
      expect(draw('WWLSOC', '130111', 'A1 B1 C1')!.gains.values.single, 4);
    });

    test('a pip target counts the whole chain and leaves no remainder', () {
      final stroke = draw('WWWLOC', '222011', 'A1 B1 C1 D1')!;
      expect(stroke.card, 3);
      expect(stroke.gains.values.single, 6);
      expect(stroke.packed, isEmpty);
      expect(stroke.cleared, {0, 1, 2});
    });

    test('a request advances once and clears the whole trace', () {
      final stroke = draw('WWWLOC', '223011', 'A1 B1 C1 D1', requests: 'W')!;
      expect(stroke.gains.values.single, 1);
      expect(stroke.card, 3);
      expect(stroke.packed, isEmpty);
      expect(stroke.cleared, {0, 1, 2});
      final two = draw('WWWLOC', '222011', 'A1 B1 C1 D1', requests: 'W')!;
      expect(two.gains.values.single, 1);
      expect(two.card, 2);
      expect(two.packed, stroke.packed);
    });

    test('the path cannot turn at its last card', () {
      final puzzle = _puzzle(
        ['WSCS', 'WLCS', 'WSCS'],
        ['1111', '1011', '1111'],
      );
      expect(_draw(puzzle, 'A1 A2 B2'), isNull);
      final corner = _puzzle(
        ['WWCS', 'WLCS', 'CWSS'],
        ['1111', '1011', '1111'],
      );
      expect(_draw(corner, 'A2 A1 B1 B2'), isNull);
      final straight = _puzzle(
        ['WWSC', 'SWCS', 'CLSC'],
        ['1111', '1111', '1011'],
      );
      expect(_draw(straight, 'A1 B1 B2 B3')!.gains.values.single, 3);
    });

    test('another suit or direction cannot enter', () {
      expect(draw('CCLSOW', '110111', 'A1 B1 C1'), isNull);
      expect(
        draw('WWLSOC', '110111', 'A1 B1 C1', aimDirection: 'west'),
        isNull,
      );
      expect(draw('WWLSOC', '110111', 'A1 B1 C1', requests: 'C W'), isNull);
    });

    test('jump blocking follows the current request', () {
      final puzzle = _puzzle(
        ['WWLWCC', 'CSCSCS'],
        ['110111', '111111'],
        requests: 'W C',
      );
      final target = puzzle.targets.keys.single;
      final checker = StrokeChecker(puzzle);
      Stroke? inspect(String path, int progress) => checker.inspect(
        puzzle.opening,
        _path(puzzle, path),
        values: puzzle.openingValues,
        progress: {target: progress},
      );
      expect(inspect('A1 B1 C1 D1', 0), isNull);
      expect(inspect('A1 B1 C1 D1', 1)!.path, _path(puzzle, 'A1 B1 D1'));
      expect(inspect('A1 B1 C1 D1', 2)!.path, _path(puzzle, 'A1 B1 D1'));
      expect(inspect('A1 B1 C1', 1), isNull);
      expect(inspect('A1 B1 C1', 2), isNull);
    });

    test('refill counts only lanes that can deliver the current request', () {
      final puzzle = _puzzle(
        ['WWWLCC', 'CSCSCS'],
        ['113021', '111111'],
        requests: 'C W',
      );
      final checker = StrokeChecker(puzzle);
      final target = puzzle.targets.keys.single;
      Map<BoardDirection, int>? lanes(int filled) => checker.shortDeliveryLanes(
        puzzle.opening,
        puzzle.openingValues,
        {target: filled},
      )[target];
      expect(lanes(0), {BoardDirection.west: 2});
      expect(lanes(1), {BoardDirection.east: 2});
      expect(lanes(2), isNull);
    });

    test('each hit switches the requested suit', () {
      final puzzle = _puzzle(
        ['WWLCC', 'CSCSC'],
        ['11031', '11111'],
        requests: 'W C',
      );
      final target = puzzle.targets.keys.single;
      final deal = PuzzleDeal(puzzle);
      expect(deal.inspect(_path(puzzle, 'E1 D1 C1')), isNull);
      deal.play(_path(puzzle, 'A1 B1 C1'));
      expect(deal.progressAt(target), 1);
      expect(deal.inspect(_path(puzzle, 'A1 B1 C1')), isNull);
      deal.play(_path(puzzle, 'E1 D1 C1'));
      expect(deal.won, isTrue);
    });
  });

  group('jumps', () {
    Stroke? draw(String row, String ranks, String path) =>
        _draw(_puzzle([row, 'CSCSCS'], [ranks, '111111']), path);

    test('a step reaches as far as the card made so far', () {
      expect(draw('WWSLOC', '111011', 'A1 B1 D1')!.gains.values.single, 2);
      expect(draw('WWSOLC', '111101', 'A1 B1 E1'), isNull);
      expect(draw('WWSOLC', '121101', 'A1 B1 E1')!.gains.values.single, 3);
      expect(draw('WSWLOC', '111011', 'A1 C1 D1'), isNull);
    });

    test('a jump can join a matching card before the target', () {
      final stroke = draw('WSWLOC', '211011', 'A1 C1 D1')!;
      expect(stroke.path, [0, 2, 3]);
      expect(stroke.card, 3);
      expect(stroke.cleared, {0, 2});
    });

    test('a drag across the skipped cells is the same jump', () {
      expect(draw('WSWLOC', '211011', 'A1 B1 C1 D1')!.path, [0, 2, 3]);
      expect(draw('WWSOLC', '121101', 'A1 B1 C1 D1 E1')!.path, [0, 1, 4]);
    });

    test('a jump crosses water', () {
      expect(draw('WW.LOC', '110011', 'A1 B1 D1')!.gains.values.single, 2);
      expect(draw('WW..LC', '110001', 'A1 B1 E1'), isNull);
    });

    test('a jump stops at the next matching card', () {
      expect(draw('WWLSOC', '310111', 'A1 C1'), isNull);
    });

    test('a jump skips another suit’s target when it has enough rank', () {
      final puzzle = _puzzle(['OOLOCS', 'CSCSCS'], ['110111', '111111']);
      final deal = PuzzleDeal(puzzle);
      final start = _path(puzzle, 'B1');
      final target = puzzle.size.parseCell('C1');
      expect(deal.canJumpPast(start, target), isFalse);
      expect(deal.canJumpPast(_path(puzzle, 'A1 B1'), target), isTrue);

      final jump = draw('OOLOCS', '110111', 'A1 B1 D1')!;
      expect(jump.card, 3);
      expect(draw('OOLOCS', '110111', 'A1 B1 C1 D1')?.path, jump.path);
      expect(draw('OOLOCS', '110111', 'A1 B1 C1'), isNull);
      expect(draw('WWLWOC', '110111', 'A1 B1 D1'), isNull);
      expect(draw('WWLWOC', '110111', 'A1 B1 C1')?.totalGain, 2);
    });
  });

  group('pivots', () {
    const board = ['SWCCLO', 'CSOSCS'];
    const ranks = ['111101', '111111'];

    test('a trace can change suit on a shared rank', () {
      final joined = _draw(
        _puzzle(board, ranks, suit: 'C', pivots: true),
        'B1 C1 D1 E1',
      )!;
      expect(joined.suit, Suit.cup);
      expect(joined.gains.values.single, 3);
      expect(
        _draw(
          _puzzle(board, ['121101', '111111'], suit: 'C', pivots: true),
          'B1 C1 D1 E1',
        ),
        isNull,
      );
    });

    test('a built Four reaches across three gaps and counts earlier suits', () {
      final puzzle = _puzzle(
        ['WCC...L', 'CSOCSWC'],
        ['3310000', '1111111'],
        suit: 'C',
        limit: 4,
        pivots: true,
      );
      final stroke = _draw(puzzle, 'A1 B1 C1 D1 E1 F1 G1')!;
      expect(stroke.card, 4);
      expect(stroke.suit, Suit.cup);
      expect(stroke.totalGain, 7);
      expect(stroke.cleared, {0, 1, 2});
    });

    test('without pivots a trace keeps one suit', () {
      expect(_draw(_puzzle(board, ranks, suit: 'C'), 'B1 C1 D1 E1'), isNull);
    });

    test('a pivoted trace clears all the suits it joins', () {
      final puzzle = _puzzle(
        ['WWCOSL', 'CSOSCS'],
        ['122110', '111111'],
        pivots: true,
      );
      final stroke = _draw(puzzle, 'A1 B1 C1')!;
      expect(stroke.suit, Suit.cup);
      expect(stroke.packed, isEmpty);
      expect(stroke.cleared, {0, 1, 2});
    });
  });

  group('marker powers', () {
    Stroke hit(String suit, {bool powers = true}) => _draw(
      _puzzle(
        ['OCSOC', '${suit * 2}LCO', 'COWSC'],
        ['12311', '11021', '11231'],
        suit: suit,
        powers: powers,
      ),
      'A2 B2 C2',
    )!;

    test('Wands raise the cards around the target', () {
      final effect = hit('W').effect;
      expect(effect[1], (suit: Suit.cup, rank: 3));
      expect(effect[2], (suit: Suit.sword, rank: 3));
      expect(effect[3], (suit: Suit.coin, rank: 2));
      expect(effect.keys, unorderedEquals([1, 2, 3, 8, 11, 12, 13]));
    });

    test('Cups turn the cards around the target one step', () {
      final effect = hit('C').effect;
      expect(effect[3], (suit: Suit.sword, rank: 3));
      expect(effect[8], (suit: Suit.coin, rank: 1));
      expect(effect[2], (suit: Suit.cup, rank: 2));
    });

    test('Swords clear the cards around the target', () {
      final stroke = hit('S');
      expect(stroke.effect, isEmpty);
      expect(stroke.cleared, containsAll([1, 2, 3, 8, 11, 12, 13]));
    });

    test('Coins give the cards around the target the rank that entered', () {
      final effect = hit('O').effect;
      expect(effect.values.map((piece) => piece.rank).toSet(), {2});
      expect(effect[2]?.suit, Suit.sword);
    });

    test('powers apply only where a level enables them', () {
      expect(hit('W', powers: false).effect, isEmpty);
    });

    test('the settled board keeps the changed cards', () {
      final puzzle = _puzzle(
        ['OCSOC', 'WWLCO', 'COWSC'],
        ['12311', '11021', '11231'],
        powers: true,
      );
      final deal = PuzzleDeal(puzzle);
      deal.play(_path(puzzle, 'A2 B2 C2'));
      expect(deal.valueAt(8), 3);
      expect(deal.valueAt(13), 3);
    });
  });

  group('shapes', () {
    Stroke? close(
      List<String> board,
      List<String> ranks,
      String path, {
      int limit = 3,
    }) => _draw(_puzzle(board, ranks, limit: limit), path);

    const mixed = ['WCCO', 'COCS', 'SWOL'];
    const aces = ['1111', '1111', '1110'];
    const square = 'A1 C1 C3 A3 A1';
    const rectangle = 'A1 D1 D2 A2 A1';

    test('shared ranks accept four different suits', () {
      expect(close(mixed, aces, square)?.suits, Suit.values.toSet());
      expect(close(mixed, aces, rectangle)?.isRectangle, isTrue);
    });

    test('shared ranks refuse repeated suits in a mixed outline', () {
      expect(close(['WCCO', 'COCS', 'SWCL'], aces, square), isNull);
      expect(close(['WCCO', 'COCO', 'SWOL'], aces, rectangle), isNull);
    });

    test('mixed ranks work with one suit or one of each suit', () {
      const wands = ['WCWO', 'COCS', 'WCWL'];
      const ranks = ['1121', '2113', '3130'];
      expect(close(wands, ranks, square)?.suits, {Suit.wand});
      expect(close(mixed, ranks, square)?.suits, Suit.values.toSet());
      expect(close(mixed, ranks, rectangle)?.isRectangle, isTrue);
      expect(close(['WCCO', 'COCS', 'SWCL'], ranks, square), isNull);
    });

    test('a target is never a corner', () {
      expect(close(mixed, aces, 'C2 D2 D3 C3 C2'), isNull);
    });

    test('a shape clears inside and never scores', () {
      final stroke = close(
        ['WCWO', 'WLSC', 'WOWS'],
        ['2121', '2021', '2121'],
        square,
      )!;
      expect(stroke.cleared, hasLength(8));
      expect(stroke.gains, isEmpty);
      expect(stroke.effect, isEmpty);
    });
  });

  group('diamonds', () {
    Stroke? close(
      List<String> ranks, {
      List<String> board = const ['OSWCL', 'CWOWS', 'SCWOC'],
      bool diamonds = true,
      int limit = 3,
    }) => _draw(
      _puzzle(board, ranks, diamonds: diamonds, limit: limit),
      'C1 D2 C3 B2 C1',
    );

    test('a suit diamond clears every card of that suit', () {
      final stroke = close(
        ['22110', '22121', '22312'],
        board: const ['OSWCL', 'WWOWS', 'SCWOW'],
      )!;
      expect(stroke.isDiamond, isTrue);
      expect(stroke.gains, isEmpty);
      expect(stroke.cleared, {2, 5, 6, 8, 12, 14});
    });

    test('a shared tip rank leaves other suits in place', () {
      final stroke = close(
        ['21120', '21212', '22132'],
        board: const ['WSWCL', 'OWOWS', 'SCWOW'],
      )!;
      expect(stroke.cleared, {0, 2, 6, 8, 12, 14});
    });

    test('diamonds refuse a mixture of suits at any ranks', () {
      for (final board in [
        ['OSCCL', 'CWOSS', 'SCOOC'],
        ['OSCCL', 'CWOSS', 'SCCOC'],
      ]) {
        expect(close(['21110', '31212', '12122'], board: board), isNull);
        expect(close(['21210', '31212', '12322'], board: board), isNull);
      }
    });

    test('the refill deals fewer diamonds', () {
      final data = jsonDecode(
        File(_catalogPath).readAsStringSync(),
      ) as Map<String, Object?>;
      final level = (data['puzzles']! as List)
          .cast<Map<String, Object?>>()
          .singleWhere((puzzle) => puzzle['id'] == data['diamondFrom']);
      int readyDiamonds({required bool limited}) {
        final refill = Map<String, Object?>.of(
          level['refill']! as Map<String, Object?>,
        );
        refill.remove('shapePractice');
        if (limited) refill['diamonds'] = 0;
        if (!limited) refill.remove('diamonds');
        final puzzle = PuzzleCatalog.parse(
          jsonEncode({
            ...data,
            'puzzles': [
              {...level, 'refill': refill},
            ],
          }),
        ).puzzles.single;
        final checker = StrokeChecker(puzzle);
        final deal = PuzzleDeal(puzzle);
        var ready = 0;
        while (!deal.finished) {
          final guide = deal.guide;
          if (guide != null) {
            deal.play(guide.path);
            continue;
          }
          ready += checker
              .diamondOutlines()
              .where((tips) => checker.diamondSuit(deal.board, tips) != null)
              .length;
          final paths = [
            for (final corners in checker.rectangleOutlines())
              [...corners, corners.first],
            for (var cell = 0; cell < deal.board.length; cell++)
              if (deal.board[cell] != null)
                for (final next in checker.stepsFrom(
                  deal.board,
                  deal.values,
                  cell,
                ))
                  if (deal.board[next] != null) [cell, next],
          ];
          deal.play(paths.firstWhere((path) => deal.inspect(path) != null));
        }
        return ready;
      }

      expect(
        readyDiamonds(limited: true),
        lessThan(readyDiamonds(limited: false) * .6),
      );
    });

    test('diamonds must be enabled and can only turn on cards', () {
      expect(close(['11210', '12121', '11211'], diamonds: false), isNull);
      final marker = _puzzle(
        ['OSLCW', 'CWOWS', 'SCWOC'],
        ['11011', '12121', '11111'],
        diamonds: true,
      );
      expect(_draw(marker, 'C1 D2 C3 B2 C1'), isNull);
    });
  });

  group('Fool and canes', () {
    test('the Fool previews a reproducible set of four canes', () {
      final puzzle = PuzzleCatalog.parse(File(_catalogPath).readAsStringSync())
          .puzzles
          .singleWhere((level) => level.id == '016');
      final deal = PuzzleDeal(puzzle);
      final path = puzzle.guide.first.path;
      final preview = deal.inspect(path)!;
      expect(preview.card, 4);
      expect(preview.powerReplacements, hasLength(4));
      expect(deal.inspect(path)!.powerReplacements, preview.powerReplacements);
      final turn = deal.play(path)!;
      expect(turn.stroke.powerReplacements, preview.powerReplacements);
      expect(
        turn.stroke.caneLaunches.keys,
        unorderedEquals(preview.powerReplacements),
      );
      expect(
        turn.stroke.caneLaunches.values,
        everyElement((
          fool: deal.puzzle.openingPowers.keys.single,
          sweptBy: null,
        )),
      );
      expect(deal.powers.values, everyElement(BoardPower.cane));
      expect(deal.powers, hasLength(4));
    });

    test('a cane clears across its aim and queues perpendicular sweeps', () {
      final puzzle = PuzzleCatalog.parse(File(_catalogPath).readAsStringSync())
          .puzzles
          .singleWhere((level) => level.id == '016');
      final deal = PuzzleDeal(puzzle);
      deal.play(puzzle.guide.first.path);
      final basin = puzzle.size.parseCell('D5');
      final aimed = deal.inspect(_path(puzzle, 'F5 E5 D5'))!;
      expect(aimed.delivery, (target: basin, cell: basin));
      expect(aimed.aimedCell, basin);
      expect(aimed.hasCaneMotion, isTrue);
      expect(aimed.caneGains, {basin: 2});

      final sweep = deal.play(puzzle.guide.last.path)!.stroke;
      expect(
        sweep.caneSweeps.map(
          (wave) => (puzzle.size.cellLabel(wave.origin), wave.horizontal),
        ),
        [('A5', true), ('E5', false)],
      );
      expect(sweep.caneSweeps.first.sweptBy, isNull);
      expect(sweep.caneSweeps.last.sweptBy, puzzle.size.parseCell('A5'));
      expect(sweep.caneGains, {basin: 2});
      expect(sweep.caneSources, {
        basin: {puzzle.size.parseCell('F5')},
      });
      expect(
        sweep.caneCards.keys.toSet(),
        sweep.caneCards.keys.toSet().intersection(sweep.cleared),
      );
      expect(deal.powers, hasLength(2));
    });

    test('a sweep consumes the Fool and resolves its four replacements', () {
      final puzzle = _puzzle(
        ['CCCCCC', 'CCCCCC', 'CCCCCC', 'CCCCCC', 'CCCCCL'],
        ['111111', '111111', '111111', '111111', '111110'],
        suit: 'C',
      );
      final index = puzzle.size.parseCell;
      final powers = {
        index('B2'): BoardPower.cane,
        index('C2'): BoardPower.cane,
        index('D2'): BoardPower.cane,
        index('C3'): BoardPower.fool,
      };
      final board = puzzle.opening.toList();
      for (final cell in powers.keys) {
        board[cell] = null;
      }
      final stroke = StrokeChecker(puzzle)
          .inspect(board, _path(puzzle, 'A2 B2'), powers: powers)!;
      expect(
        stroke.caneSweeps.map((wave) => puzzle.size.cellLabel(wave.origin)),
        ['B2', 'C2', 'D2'],
      );
      expect(stroke.cleared, contains(index('C3')));
      expect(
        stroke.caneLaunches.values,
        everyElement((fool: index('C3'), sweptBy: index('C2'))),
      );
      expect(stroke.powerReplacements, hasLength(4));
      expect(stroke.powerReplacements.intersection(stroke.cleared), isEmpty);
      expect(stroke.caneCards, isNotEmpty);
      expect(stroke.gains, isEmpty);
    });

    test('a sweep feeds a moving marker at its occupied berth', () {
      final puzzle = PuzzleCatalog.parse(File(_catalogPath).readAsStringSync())
          .puzzles
          .singleWhere((level) => level.id == '024');
      final index = puzzle.size.parseCell;
      final skiff = index('E4');
      final berth = index('F4');
      final cane = index('F3');
      final opening = puzzle.opening.toList()..[cane] = null;
      final moved = opening.toList()
        ..[skiff] = opening[berth]
        ..[berth] = null;
      final checker = StrokeChecker(puzzle);
      final path = _path(puzzle, 'F2 F3');
      final powers = {cane: BoardPower.cane};
      final progress = {index('B3'): 30};
      expect(
        checker
            .inspect(
              opening,
              path,
              powers: powers,
              progress: progress,
              aimableMarkers: {skiff: skiff},
              values: puzzle.openingValues,
            )!
            .caneGains,
        isEmpty,
      );
      final hit = checker.inspect(
        moved,
        path,
        powers: powers,
        progress: progress,
        aimableMarkers: {berth: skiff},
        values: puzzle.openingValues,
      )!;
      expect(hit.caneGains, {skiff: 1});
      expect(hit.caneSources, {
        skiff: {index('F9')},
      });
    });

    test('a sweep does not advance a suit request', () {
      final puzzle = _puzzle(
        ['WWCWC', 'WCCCL', 'SCSCC'],
        ['11111', '11230', '11111'],
        suit: 'C',
        requests: 'C W',
      );
      final cane = puzzle.size.parseCell('B2');
      final marker = puzzle.size.parseCell('E2');
      final board = puzzle.opening.toList()..[cane] = null;
      final stroke = StrokeChecker(puzzle).inspect(
        board,
        _path(puzzle, 'A2 B2'),
        powers: {cane: BoardPower.cane},
        values: puzzle.openingValues,
      )!;
      expect(stroke.caneGains, isEmpty);
      expect(stroke.caneCards.keys, containsAll(_path(puzzle, 'C2 D2')));
      expect(stroke.cleared, isNot(contains(marker)));
    });

    test('new canes can join a cascade in the same stroke', () {
      final puzzle = PuzzleCatalog.parse(File(_catalogPath).readAsStringSync())
          .puzzles
          .singleWhere((level) => level.id == '016');
      final index = puzzle.size.parseCell;
      final powers = {
        index('B2'): BoardPower.fool,
        index('C2'): BoardPower.cane,
      };
      final board = puzzle.opening.toList()
        ..[index('B2')] = null
        ..[index('C2')] = null
        ..[index('B3')] = Suit.cup;
      final stroke = StrokeChecker(puzzle)
          .inspect(board, _path(puzzle, 'A2 B2 C2'), powers: powers, move: 15)!;
      expect(
        stroke.caneSweeps.map((wave) => puzzle.size.cellLabel(wave.origin)),
        ['C2', 'D2', 'F2', 'D6', 'E6'],
      );
      expect(stroke.powerReplacements, isEmpty);
      expect(
        stroke.caneLaunches.keys,
        unorderedEquals(_path(puzzle, 'D2 F2 D6 E6')),
      );
      expect(
        stroke.caneLaunches.values,
        everyElement((fool: index('B2'), sweptBy: null)),
      );
      expect(stroke.caneGains, isEmpty);
    });

    test('covering the Fool with a rectangle also triggers it', () {
      final puzzle = _puzzle(
        ['CCCC', 'CCCC', 'CCCL'],
        ['1111', '1111', '1110'],
      );
      final fool = puzzle.size.parseCell('B2');
      final board = puzzle.opening.toList()..[fool] = null;
      final stroke = StrokeChecker(puzzle).inspect(
        board,
        _path(puzzle, 'A1 C1 C3 A3 A1'),
        powers: {fool: BoardPower.fool},
      )!;
      expect(stroke.isRectangle, isTrue);
      expect(stroke.cleared, contains(fool));
      expect(stroke.powerReplacements, hasLength(4));
    });
  });

  group('moving markers', () {
    final catalog = PuzzleCatalog.parse(File(_catalogPath).readAsStringSync());

    test(
      'the lantern moves after an aimed hit and swaps the displaced card',
      () {
        final puzzle = catalog.puzzles.singleWhere(
          (level) => level.id == '021',
        );
        final deal = PuzzleDeal(puzzle);
        final start = puzzle.size.parseCell('E1');
        final second = puzzle.size.parseCell('E2');
        final piece = deal.board[second];
        final rank = deal.valueAt(second);
        final first = deal.play(puzzle.guide.first.path)!;
        expect(first.stroke.delivery?.cell, start);
        expect(first.markerSwaps.single, (
          target: start,
          from: start,
          to: second,
        ));
        expect(deal.board[start], piece);
        expect(deal.valueAt(start), rank);
        expect(deal.board[second], isNull);
        expect(deal.markerCells[start], second);
        final hit = deal.play(puzzle.guide.last.path)!;
        expect(hit.stroke.delivery?.cell, second);
        expect(deal.markerCells[start], puzzle.size.parseCell('E3'));
        expect(hit.stroke.aimedCell, second);
        expect(deal.progressAt(start), 9);
      },
    );

    test('the lantern visits more than two berths and repeats on a replay', () {
      final puzzle = catalog.puzzles.singleWhere((level) => level.id == '021');
      final route = marksReplays[puzzle.id]!.loss.split('/');
      Set<int> visit() {
        final deal = PuzzleDeal(puzzle);
        final visited = {...deal.markerCells.values};
        for (final step in route) {
          final turn = deal.play(
            _path(puzzle, step),
            rankUp: step.startsWith('RANK '),
          )!;
          for (final swap in turn.markerSwaps) {
            expect(puzzle.size.neighbours(swap.from), contains(swap.to));
            visited.add(swap.to);
          }
        }
        return visited;
      }

      final first = visit();
      expect(first, hasLength(6));
      expect(visit().toList(), first.toList());
    });

    test('the skiff stays put while its cord is closed', () {
      final puzzle = catalog.puzzles.singleWhere((level) => level.id == '024');
      final deal = PuzzleDeal(puzzle);
      final skiff = puzzle.size.parseCell('E4');
      final cord = puzzle.size.parseCell('B3');
      expect(deal.inspect(_path(puzzle, 'C4 D4 E4')), isNull);
      final route = marksReplays[puzzle.id]!.clear.split('/');
      var opened = false;
      for (final step in route) {
        final path = _path(puzzle, step);
        final rankUp = step.startsWith('RANK ');
        final stroke = deal.inspect(path, rankUp: rankUp)!;
        final projected = {
          for (final target in puzzle.targets.keys)
            target: deal.progressAt(target) + (stroke.gains[target] ?? 0),
        };
        final swaps = deal.markerStepsAfter(projected);
        final turn = deal.play(path, rankUp: rankUp)!;
        expect(turn.markerSwaps, swaps);
        if (deal.progressAt(cord) < puzzle.targets[cord]!.quota) {
          expect(turn.markerSwaps, isEmpty);
          expect(deal.progressAt(skiff), 0);
          expect(deal.aimableMarkerCells(), isEmpty);
        } else if (!opened) {
          opened = true;
          expect(turn.markerSwaps.single.target, skiff);
          expect(deal.aimableMarkerCells(), {swaps.single.to: skiff});
        }
      }
      expect(opened, isTrue);
      expect(deal.won, isTrue);
    });
  });

  group('playtest catalog', () {
    final catalog = PuzzleCatalog.parse(File(_catalogPath).readAsStringSync());

    for (final (id, shape) in [
      ('001', RefillShape.square),
      ('011', RefillShape.diamond),
    ]) {
      test(
        '$id offers a new ${shape.name} on about half of eligible refills',
        () {
          final data = jsonDecode(File(_catalogPath).readAsStringSync()) as Map;
          final level = (data['puzzles'] as List).singleWhere(
            (p) => p['id'] == id,
          ) as Map;
          expect((level['refill'] as Map)['shapePractice'], shape.name);
          final catalogData = {
            ...data,
            'puzzles': [level],
          };
          if (shape == RefillShape.square) catalogData.remove('diamondFrom');

          const samples = 128;
          var formed = 0;
          for (var seed = 0; seed < samples; seed++) {
            final puzzle = PuzzleCatalog.parse(
              jsonEncode({
                ...catalogData,
                'puzzles': [
                  {
                    ...level,
                    'refill': {...(level['refill'] as Map), 'seed': seed},
                  },
                ],
              }),
            ).puzzles.single;
            final checker = StrokeChecker(puzzle);
            final deal = PuzzleDeal(puzzle);
            for (final lesson in puzzle.guide) {
              expect(
                deal.play(lesson.path, rankUp: lesson.cue == GuideCue.merge),
                isNotNull,
              );
            }
            final strokes = [
              for (final corners in checker.rectangleOutlines())
                ?deal.inspect([...corners, corners.first]),
            ]..sort((a, b) => b.cleared.length.compareTo(a.cleared.length));
            final turn = deal.play(strokes.first.path)!;
            final arrivals = {
              for (final fall in turn.falls)
                if (fall.fromRow < 0)
                  puzzle.size.cellAt(fall.column, fall.toRow),
            };
            final outlines = shape == RefillShape.square
                ? checker.rectangleOutlines().where(checker.isSquare)
                : checker.diamondOutlines();
            if (outlines.any(
              (corners) =>
                  corners.any(arrivals.contains) &&
                  deal.inspect([...corners, corners.first]) != null,
            )) {
              formed++;
            }
          }
          expect(formed / samples, closeTo(.5, .1));
        },
      );
    }

    late final Future<Map<String, List<String>?>> clears =
        Future.wait([
          for (final puzzle in catalog.puzzles)
            Isolate.run(() => _probedClear(puzzle)),
        ]).then(
          (routes) => {
            for (final (index, route) in routes.indexed)
              catalog.puzzles[index].id: route,
          },
        );

    test('old playtest help respects the new diamond and Fool debuts', () {
      Set<HelpMechanic> reveals(int clearedCount) => HelpProgress(
        catalog: catalog,
        clearedCount: clearedCount,
        saved: ['diamond', 'fool', 'cane', 'links'],
      ).revealed;
      expect(reveals(9), isNot(contains(HelpMechanic.diamond)));
      expect(reveals(10), contains(HelpMechanic.diamond));
      expect(reveals(14), isNot(contains(HelpMechanic.fool)));
      expect(reveals(14), isNot(contains(HelpMechanic.cane)));
      expect(reveals(15), containsAll([HelpMechanic.fool, HelpMechanic.cane]));
      expect(reveals(16), isNot(contains(HelpMechanic.links)));
    });

    test(
      'optional Fool levels have a par clear that leaves him on the board',
      () {
        for (final puzzle in catalog.puzzles.where(
          (puzzle) =>
              puzzle.openingPowers.containsValue(BoardPower.fool) &&
              !puzzle.awardsFool,
        )) {
          final deal = PuzzleDeal(puzzle);
          final alternate = marksReplays[puzzle.id]!.alternate;
          for (final step in alternate.split('/')) {
            final turn = deal.play(
              _path(puzzle, step),
              rankUp: step.startsWith('RANK '),
            );
            expect(turn?.stroke.powerReplacements, isEmpty, reason: step);
          }
          expect(
            deal.powers.values,
            contains(BoardPower.fool),
            reason: puzzle.id,
          );
          expect(deal.stars, 3, reason: puzzle.id);
        }
      },
    );

    test('introduces core mechanics at their campaign debuts', () {
      PuzzleDefinition first(bool Function(PuzzleDefinition) uses) =>
          catalog.puzzles.firstWhere(uses);
      expect(catalog.puzzles.map((puzzle) => puzzle.id), [
        for (var level = 1; level <= 24; level++)
          level.toString().padLeft(3, '0'),
      ]);
      expect(
        first(
          (puzzle) =>
              puzzle.targets.values.any((target) => target.switchesSuit),
        ).id,
        '006',
      );
      expect(catalog.puzzles.any((puzzle) => puzzle.markerPowers), isFalse);
      expect(catalog.puzzles.any((puzzle) => puzzle.pivots), isFalse);
      expect(first((puzzle) => puzzle.movingMarkers.isNotEmpty).id, '021');
      expect(first((puzzle) => puzzle.allowsDiamonds).id, '011');
      expect(first((puzzle) => puzzle.awardsFool).id, '016');
      expect(first((puzzle) => puzzle.openingPowers.isNotEmpty).id, '016');
      expect(
        catalog.puzzles.every((puzzle) => puzzle.linkHand == null),
        isTrue,
      );
      for (final puzzle in catalog.puzzles) {
        expect(
          puzzle.openingValues.values.toSet(),
          int.parse(puzzle.id) <= 3 ? isEmpty : everyElement(isIn({2, 3, 4})),
        );
        for (final target in puzzle.targets.values) {
          if (!target.switchesSuit) expect(target.quota % 5, 0);
          expect(target.quota, lessThanOrEqualTo(50));
        }
      }
    });

    test(
      'the first three levels open with Aces and keep guided arrivals Aces',
      () {
        for (final puzzle in catalog.puzzles) {
          final refill = puzzle.refill;
          if (refill is! GuidedRefill) continue;
          expect(
            refill.ranks!.toSet(),
            puzzle.id == '001' ? {1} : {1, 2, 3, 4},
          );
          if (int.parse(puzzle.id) > 3) continue;
          expect(puzzle.openingValues, isEmpty);
          for (final lesson in puzzle.guide) {
            for (final column in lesson.arrivals) {
              expect(column.every((piece) => piece.rank == 1), isTrue);
            }
          }
        }
      },
    );

    test('001 and 002 jump with the Two their trace makes', () {
      for (final (level, lesson) in [(1, 2), (2, 0)]) {
        final deal = PuzzleDeal(catalog.puzzles[level - 1]);
        final strokes = [
          for (final move in deal.puzzle.guide)
            deal.play(move.path, rankUp: move.cue == GuideCue.merge)!.stroke,
        ];
        final jump = strokes[lesson];
        expect(jump.card, 2);
        expect(jump.gains.values.single, 2);
        expect(
          deal.puzzle.size.neighbours(jump.cards.last),
          isNot(contains(jump.path.last)),
        );
      }
    });

    test('004 is Hard and opens with three ways to reach the cord', () {
      final puzzle = catalog.puzzles.singleWhere(
        (puzzle) => puzzle.id == '004',
      );
      final target = puzzle.targets.keys.single;
      expect(puzzle.difficulty, PuzzleDifficulty.hard);
      final checker = StrokeChecker(puzzle);
      expect(
        checker
            .shortDeliveryLanes(
              puzzle.opening,
              puzzle.openingValues,
              {},
            )[target]
            ?.keys,
        unorderedEquals([
          BoardDirection.north,
          BoardDirection.south,
          BoardDirection.west,
        ]),
      );
    });

    for (final puzzle in catalog.puzzles) {
      test('${puzzle.id} offers a short aim when free play starts', () {
        final deal = PuzzleDeal(puzzle);
        for (final lesson in puzzle.guide) {
          expect(
            deal.play(lesson.path, rankUp: lesson.cue == GuideCue.merge),
            isNotNull,
            reason: lesson.cue.name,
          );
        }
        final checker = StrokeChecker(puzzle);
        expect(
          checker
              .shortDeliveryLanes(
                deal.board,
                deal.values,
                {
                  for (final target in puzzle.targets.keys)
                    target: deal.progressAt(target),
                },
                markers: {
                  for (final marker in deal.markerCells.entries)
                    if (puzzle.movingMarkers[marker.key]
                        case MarkerCircuit(:final gate)
                        when gate == null ||
                            deal.progressAt(gate) >=
                                puzzle.targets[gate]!.quota)
                      marker.value: marker.key,
                },
              )
              .values
              .expand((lanes) => lanes.values),
          contains(2),
        );
      });

      test('${puzzle.id} opening rectangles cycle out', () {
        PuzzleDeal freePlay() {
          final deal = PuzzleDeal(puzzle);
          for (final lesson in puzzle.guide) {
            expect(
              deal.play(lesson.path, rankUp: lesson.cue == GuideCue.merge),
              isNotNull,
            );
          }
          return deal;
        }

        final opening = freePlay();
        for (final corners in StrokeChecker(puzzle).rectangleOutlines()) {
          final path = [...corners, corners.first];
          if (opening.inspect(path) == null) continue;
          final deal = freePlay();
          for (var i = 0; i < 4 && deal.inspect(path) != null; i++) {
            expect(deal.play(path), isNotNull);
          }
          expect(
            deal.inspect(path),
            isNull,
            reason: path.map(puzzle.size.cellLabel).join(' '),
          );
        }
      });

      test('${puzzle.id} has two clears, a recovery and a loss', () async {
        final replays = marksReplays[puzzle.id]!;
        Set<(int, int)> play(
          String line, {
          bool recovery = false,
          bool loss = false,
        }) {
          final deal = PuzzleDeal(puzzle);
          final aims = <(int, int)>{};
          for (final trace in line.split('/')) {
            final guided = deal.guide != null;
            final turn = deal.play(
              _path(puzzle, trace),
              rankUp: trace.startsWith('RANK '),
            )!;
            if (recovery && deal.moves == deal.guideLength + 1) {
              expect(turn.stroke.totalGain, 0, reason: trace);
            }
            final delivery = turn.stroke.delivery;
            if (!guided && delivery != null) {
              aims.add((delivery.target, turn.stroke.cards.last));
            }
            if (!guided) {
              for (final entry in turn.stroke.caneSources.entries) {
                for (final source in entry.value) {
                  aims.add((entry.key, source));
                }
              }
            }
            expect(
              deal.values.values.every((rank) => rank <= puzzle.rankLimit!),
              isTrue,
            );
          }
          expect(deal.won, !loss);
          expect(deal.lost, loss);
          if (!recovery && !loss) {
            expect(deal.moves, lessThanOrEqualTo(puzzle.par));
          }
          return aims;
        }

        final primary = play(replays.clear);
        final alternate = play(replays.alternate);
        expect(
          alternate.firstOrNull != primary.firstOrNull ||
              alternate.difference(primary).isNotEmpty,
          isTrue,
        );
        play(replays.recover, recovery: true);
        play(replays.loss, loss: true);
        expect(
          (await clears)[puzzle.id],
          isNotNull,
          reason:
              'Ranked probe should find a clear within par for ${puzzle.id}',
        );
      });
    }
  });
}
