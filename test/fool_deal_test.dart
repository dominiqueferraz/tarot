import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/stroke.dart';
import 'package:tarot_squared/fool/stroke_checker.dart' show StrokeChecker;

import 'campaign_replays.dart' show campaignClears;

final _source = jsonDecode(
  File('assets/puzzles/fool.json').readAsStringSync(),
) as Map<String, Object?>;
final catalog = PuzzleCatalog.parse(jsonEncode(_source));
final foolsStep = catalog.puzzles.first;

const openingSize = BoardSize(6, 6);

const guidedRoutes = [
  'C1 C2',
  'D1 F1 F3 D3 D1',
  'A2 D2 D4 A4 A2',
  'D2 F2 F5 D5 D2',
  'E2 E3',
  'E3 F3 F4 E4 E3',
];

List<int> cells(String route, {BoardSize size = openingSize}) =>
    route.split(' ').map(size.parseCell).toList();

PuzzleDefinition _puzzle(
  List<String> board,
  List<Map<String, Object?>> targets, {
  LinkHand? linkHand,
  bool diamonds = false,
  List<String>? ribbons,
  Map<String, Object?>? markerCircuit,
  List<Map<String, Object?>> guide = const [],
}) => PuzzleCatalog.parse(
  jsonEncode({
    'version': 2,
    if (diamonds) 'diamondFrom': 'fixture',
    'rules': _source['rules'],
    'puzzles': [
      {
        'id': 'fixture',
        'scene': 'quay',
        'textKey': 'lamplighter',
        'board': board,
        'targets': targets,
        if (linkHand != null) 'link': linkHand.name,
        'markerCircuit': ?markerCircuit,
        if (guide.isNotEmpty) 'guide': guide,
        'moves': 18,
        'par': 12,
        'refill': {
          'type': 'ribbons',
          'columns': ribbons ?? List.filled(board.first.length, 'WSCO'),
        },
      },
    ],
  }),
).puzzles.single;

Map<String, Object?> _target(String cell, String suit, String label) => {
  'cell': cell,
  'suit': suit,
  'quota': 50,
  'label': label,
};

PuzzleDefinition _linkBoard({
  LinkHand? hand = LinkHand.dealt,
  bool thirdTarget = false,
  bool moving = false,
}) => _puzzle(
  [
    'WWCCC',
    thirdTarget ? 'LWLCC' : 'LWWCC',
    'WWCOW',
    moving ? 'WCLWO' : 'WCLOO',
    'COCCO',
  ],
  [
    _target('A2', 'W', 'quayLamp'),
    _target('C4', 'O', 'paymentPan'),
    if (thirdTarget) _target('C2', 'C', 'millInlet'),
  ],
  linkHand: hand,
  ribbons: const ['W', 'W', 'C', 'C', 'C'],
  markerCircuit: moving ? {'cells': 'C4 D4'} : null,
);

void main() {
  test('archive targets start at three or more', () {
    for (final file in ['fool', 'marks']) {
      final levels = PuzzleCatalog.parse(
        File('assets/puzzles/$file.json').readAsStringSync(),
      );
      for (final puzzle in levels.puzzles) {
        for (final target in puzzle.targets.values) {
          expect(
            target.quota,
            greaterThanOrEqualTo(3),
            reason: '$file ${puzzle.id} ${target.label}',
          );
        }
      }
    }
  });

  test(
    'campaign keeps one opening per numbered level and stages the lessons',
    () {
      expect(catalog.puzzles.length, 25);
      expect(catalog.puzzles.map((puzzle) => puzzle.id), [
        for (var level = 1; level <= catalog.puzzles.length; level++)
          level.toString().padLeft(3, '0'),
      ]);
      for (final definition in (_source['puzzles'] as List).cast<Map>()) {
        expect(definition.keys, isNot(contains('openingVariants')));
        expect(definition.keys, isNot(contains('leapFinish')));
      }
      for (final (index, puzzle) in catalog.puzzles.indexed) {
        if (index < 25) {
          expect(puzzle.linkHand, switch (index + 1) {
            16 => LinkHand.loaned,
            17 || 18 || 19 || 20 || 25 => LinkHand.dealt,
            _ => null,
          }, reason: puzzle.id);
          expect(
            puzzle.movingMarkers.length,
            index >= 20 ? 1 : 0,
            reason: puzzle.id,
          );
        }
        expect(puzzle.allowsDiamonds, index >= 10, reason: puzzle.id);
        if (index == 0) expect(puzzle.masked, isEmpty);
        if (index >= 1 && index <= 4) expect(puzzle.masked, isNotEmpty);
        expect(puzzle.masked.every(puzzle.isWaterGap), isTrue);
        expect(PuzzleDeal(puzzle).board, puzzle.opening);
      }
      final mooring = catalog.puzzles[10];
      final lesson = mooring.guide.single;
      expect(lesson.cue, GuideCue.diamond);
      final corners = mooring.size.diamondCorners(lesson.path)!;
      expect(
        mooring.size.rowOf(corners[2]) - mooring.size.rowOf(corners[0]),
        2,
      );
      expect(
        mooring.size.columnOf(corners[1]) - mooring.size.columnOf(corners[3]),
        2,
      );
      expect(catalog.puzzles[15].guide.first.cue, GuideCue.linkSquare);
      expect(
        catalog.puzzles[1].guide.map((lesson) => lesson.cue),
        containsAll([GuideCue.waterRoute, GuideCue.waterEnclose]),
      );
    },
  );

  test('catalogs reject a ninth column or row, including water', () {
    for (final board in [
      ['WLWWWWWW.'],
      ['WL', ...List.filled(7, 'WW'), '..'],
    ]) {
      expect(
        () => _puzzle(board, [
          {'cell': 'B1', 'suit': 'W', 'quota': 1, 'label': 'trailMarker'},
        ]),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('8 columns and 8 rows'),
          ),
        ),
      );
    }
  });

  test('larger boards recur irregularly with mid-sized boards most common', () {
    final stretch = catalog.puzzles.skip(9);
    expect(
      [
        for (final puzzle in stretch)
          if (puzzle.size.cellCount > 49)
            (puzzle.id, puzzle.size.columns, puzzle.size.rows),
      ],
      [('010', 8, 8), ('018', 8, 8), ('024', 7, 8)],
    );
    expect(
      stretch.where((puzzle) {
        final size = puzzle.size;
        return size.columns >= 6 &&
            size.columns <= 7 &&
            size.rows >= 6 &&
            size.rows <= 7;
      }).length,
      greaterThanOrEqualTo(stretch.length ~/ 2),
    );
  });

  test('large boards use the space between targets', () {
    for (final puzzle in catalog.puzzles.where(
      (puzzle) => const {'010', '018'}.contains(puzzle.id),
    )) {
      final size = puzzle.size;
      final targets = puzzle.targets.keys.toList();
      for (final (index, a) in targets.indexed) {
        for (final b in targets.skip(index + 1)) {
          final distance =
              (size.columnOf(a) - size.columnOf(b)).abs() +
              (size.rowOf(a) - size.rowOf(b)).abs();
          expect(distance, greaterThanOrEqualTo(6), reason: puzzle.id);
        }
      }
    }
  });

  test('three-target layouts stagger rows and columns through play', () {
    for (final puzzle in catalog.puzzles.where(
      (puzzle) => const {'010', '020', '025'}.contains(puzzle.id),
    )) {
      final size = puzzle.size;
      final fixed = puzzle.targets.keys.where(puzzle.hasFixedTarget);
      final arrangements = puzzle.movingMarkers.isEmpty
          ? [fixed]
          : [
              for (final cell
                  in (puzzle.movingMarkers.values.single as MarkerCircuit)
                      .cells)
                [...fixed, cell],
            ];
      for (final targets in arrangements) {
        expect(
          targets.map(size.rowOf).toSet(),
          hasLength(3),
          reason: puzzle.id,
        );
        expect(
          targets.map(size.columnOf).toSet(),
          hasLength(3),
          reason: puzzle.id,
        );
      }
    }
  });

  test('all authored guides can play in order and deal repeatably', () {
    for (final puzzle in catalog.puzzles) {
      final deal = PuzzleDeal(puzzle);
      final repeat = PuzzleDeal(puzzle);
      while (deal.guide != null) {
        final lesson = deal.guide!;
        final arm = lesson.cue.createsLink;
        expect(deal.demonstration, isNotNull, reason: puzzle.id);
        if (arm) {
          expect(deal.play(lesson.path), isNull);
          expect(deal.linkAvailable, isTrue);
        }
        final turn = deal.play(lesson.path, armLink: arm);
        expect(turn, isNotNull, reason: puzzle.id);
        expect(repeat.play(lesson.path, armLink: arm), isNotNull);
        expect(repeat.board, deal.board);
        expect(repeat.link?.cells, deal.link?.cells);
        expect(
          puzzle.targets.keys.map(repeat.progressAt),
          puzzle.targets.keys.map(deal.progressAt),
        );
      }
    }
  });

  test(
    'the Fool’s Step still follows the guided handoff and clears at par',
    () {
      final puzzle = foolsStep;
      final deal = PuzzleDeal(puzzle);
      final target = puzzle.size.parseCell('E4');
      expect(deal.board[target], isNull);
      for (final route in guidedRoutes) {
        expect(deal.play(cells(route)), isNotNull, reason: route);
      }
      expect(deal.progressAt(target), 13);
      expect(deal.movesLeft, puzzle.limit - guidedRoutes.length);
      expect(deal.guide, isNull);

      for (final route in campaignClears[puzzle.id]!.skip(
        puzzle.guide.length,
      )) {
        expect(deal.play(cells(route)), isNotNull, reason: route);
      }
      expect(deal.progressAt(target), puzzle.targets[target]!.quota);
      expect(deal.won, isTrue);
      expect(deal.stars, 3);
    },
  );

  test(
    'a symmetric diamond clears one suit globally and only scores locally',
    () {
      const board = [
        'SCCCCCC',
        'CCCSCCC',
        'CCSCLCC',
        'CSCLSSC',
        'CCCLCCC',
        'CCCSCCC',
        'LCCCCCS',
      ];
      final targets = [
        _target('D4', 'S', 'bowCord'),
        _target('E3', 'S', 'sternCord'),
        _target('D5', 'C', 'millInlet'),
        _target('A7', 'S', 'mooringCord'),
      ];
      final puzzle = _puzzle(board, targets, diamonds: true);
      final size = puzzle.size;
      final deal = PuzzleDeal(puzzle);
      List<int> route(String path) => cells(path, size: size);

      expect(size.diamondCorners(route('D1 F3 E4 C2 D1')), isNull);
      expect(size.diamondCorners(route('D1 E2 D3 C2 D1')), isNotNull);
      final move = route('D2 E3 F4 E5 D6 C5 B4 C3 D2');
      expect(PuzzleDeal(_puzzle(board, targets)).inspect(move), isNull);
      final fromSide = deal.inspect(route('E3 F4 D6 B4 D2 E3'));
      final preview = deal.inspect(move)!;
      expect(preview.isDiamond, isTrue);
      expect(fromSide?.cleared, preview.cleared);
      expect(preview.cleared, {
        for (final (cell, suit) in deal.board.indexed)
          if (suit == Suit.sword) cell,
      });
      expect(preview.gains, {
        size.parseCell('D4'): 10,
        size.parseCell('E3'): 10,
      });
      final turn = deal.play(move.reversed.toList())!;
      expect(turn.stroke.gains, preview.gains);
      expect(deal.moves, 1);
      expect(
        turn.falls.where((fall) => fall.fromRow < 0).length,
        preview.cleared.length,
      );

      final insideWater = [...board]..[3] = 'CS.LSSC';
      final onWater = [...board]..[4] = 'CCCL.CC';
      expect(
        PuzzleDeal(_puzzle(insideWater, targets, diamonds: true)).inspect(move),
        isNotNull,
      );
      expect(
        PuzzleDeal(_puzzle(onWater, targets, diamonds: true)).inspect(move),
        isNull,
      );
    },
  );

  test('diamonds keep the Link charge and require pieces at their tips', () {
    final puzzle = _puzzle(
      ['CCSCC', 'CCCCC', 'SCSLS', 'CCCCC', 'CCSCC'],
      [_target('D3', 'S', 'bowCord')],
      diamonds: true,
      linkHand: LinkHand.dealt,
    );
    final deal = PuzzleDeal(puzzle);
    final diamond = cells('C1 E3 C5 A3 C1', size: puzzle.size);
    expect(deal.play(diamond, armLink: true)?.stroke.linkedTargets, isEmpty);
    expect(deal.link, isNull);
    expect(deal.linkAvailable, isTrue);

    final wildcard = _puzzle(
      ['CCSCC', 'CCCCC', 'SCSLL', 'CCCCC', 'CCSCC'],
      [_target('D3', 'S', 'bowCord'), _target('E3', 'O', 'paymentPan')],
      diamonds: true,
      linkHand: LinkHand.dealt,
    );
    expect(PuzzleDeal(wildcard).inspect(diamond, armLink: true), isNull);
  });

  test('a square needs an armed, dealt Fool to create a link', () {
    for (final hand in [null, LinkHand.dealt]) {
      final puzzle = _linkBoard(hand: hand);
      final route = cells('A2 C2 C4 A4 A2', size: puzzle.size);
      final ordinary = PuzzleDeal(puzzle);
      final incidental = ordinary.play(route)!;
      expect(
        incidental.stroke.gains.keys,
        contains(puzzle.size.parseCell('A2')),
      );
      expect(incidental.stroke.linkedTargets, isEmpty);
      expect(ordinary.link, isNull);
      expect(ordinary.linkAvailable, hand != null);

      final armed = PuzzleDeal(puzzle);
      final move = armed.play(route, armLink: true);
      expect(move?.stroke.gains, incidental.stroke.gains);
      expect(armed.link?.movesLeft, hand == null ? null : 2);
      expect(armed.linkAvailable, isFalse);
    }
  });

  test(
    'only the qualifying square spends the charge, and the link expires',
    () {
      final puzzle = _linkBoard();
      final deal = PuzzleDeal(puzzle);
      List<int> route(String path) => cells(path, size: puzzle.size);
      final square = route('A2 C2 C4 A4 A2');
      final miss = route('D1 E1');
      final hit = route('E4 D4');
      final lamp = puzzle.size.parseCell('A2');
      final pan = puzzle.size.parseCell('C4');

      expect(deal.play(route('A1 C1'), armLink: true), isNull);
      expect(deal.play(miss, armLink: true)?.stroke.gains, isEmpty);
      expect(deal.linkAvailable, isTrue);
      expect(deal.inspect(square, armLink: true)?.linkedTargets, {lamp, pan});
      expect(deal.linkAvailable, isTrue);
      expect(deal.play(square, armLink: true)?.stroke.linkedTargets, {
        lamp,
        pan,
      });
      expect(deal.linkAvailable, isFalse);
      expect(deal.link?.movesLeft, 2);
      expect(deal.play(miss)?.stroke.gains, isEmpty);
      expect(deal.link?.movesLeft, 1);
      final previousLamp = deal.progressAt(lamp);
      expect(deal.play(hit, armLink: true)?.stroke.gains, {lamp: 2, pan: 2});
      expect(deal.progressAt(lamp), previousLamp + 2);
      expect(deal.progressAt(pan), 2);
      expect(deal.link, isNull);
      expect(deal.linkAvailable, isFalse);
      expect(PuzzleDeal(puzzle).linkAvailable, isTrue);
    },
  );

  test('the drawbridge inlet on A3 cannot receive Cups without Link', () {
    final puzzle = catalog.puzzles.singleWhere((level) => level.id == '016');
    expect(puzzle.groupsTraces, isFalse);
    final size = puzzle.size;
    final inlet = size.parseCell('A3');
    final suit = puzzle.targets[inlet]!.suit;
    final ribbons = (puzzle.refill as RibbonRefill).columns;
    final unsupplied = {
      for (var column = 0; column < size.columns; column++)
        if (!ribbons[column].any((piece) => piece.suit == suit) &&
            !puzzle.guide.any(
              (lesson) =>
                  lesson.arrivals[column].any((piece) => piece.suit == suit),
            ) &&
            !puzzle.opening.indexed.any(
              (entry) => size.columnOf(entry.$1) == column && entry.$2 == suit,
            ))
          column,
    };
    bool lacksSupply(int cell) => unsupplied.contains(size.columnOf(cell));
    final row = size.rowOf(inlet);
    final column = size.columnOf(inlet);

    for (final direction in BoardDirection.values) {
      final adjacent = size.cellAt(column + direction.dx, row + direction.dy);
      final previous = size.cellAt(
        column + 2 * direction.dx,
        row + 2 * direction.dy,
      );
      if (adjacent == null || previous == null) continue;
      if (!puzzle.holdsPiece(adjacent, const {}) ||
          !puzzle.holdsPiece(previous, const {})) {
        continue;
      }
      expect(
        [adjacent, previous].any(lacksSupply),
        isTrue,
        reason: direction.name,
      );
    }
    final checker = StrokeChecker(puzzle);
    for (final corners in checker.diamondOutlines()) {
      if (size.coversDiamond(corners, inlet)) {
        expect(
          corners,
          contains(inlet),
          reason: corners.map(size.cellLabel).join(' '),
        );
      }
    }
    for (final corners in checker.rectangleOutlines()) {
      if (!size.coversCell(corners, inlet)) continue;
      expect(
        corners.any(
          (cell) => puzzle.holdsPiece(cell, const {}) && lacksSupply(cell),
        ),
        isTrue,
        reason: corners.map(size.cellLabel).join(' '),
      );
    }
  });

  test(
    'the drawbridge explains sharing before the player finishes the pour',
    () {
      final puzzle = catalog.puzzles.singleWhere((level) => level.id == '016');
      final size = puzzle.size;
      final deal = PuzzleDeal(puzzle);
      final inlets = puzzle.targets.keys;

      expect(deal.play(puzzle.guide.first.path, armLink: true), isNotNull);
      expect(inlets.map(deal.progressAt), [0, 0]);
      expect(deal.play(puzzle.guide[1].path), isNotNull);
      expect(inlets.map(deal.progressAt), [3, 3]);
      expect(deal.guide, isNull);
      expect(deal.won, isFalse);
      for (final route in campaignClears[puzzle.id]!.skip(
        puzzle.guide.length,
      )) {
        expect(deal.play(cells(route, size: size)), isNotNull);
      }
      expect(
        inlets.map(deal.progressAt),
        puzzle.targets.values.map((target) => target.quota),
      );
      expect(deal.won, isTrue);
    },
  );

  test('a square can link three fixed targets for three subsequent moves', () {
    final puzzle = _linkBoard(thirdTarget: true);
    final deal = PuzzleDeal(puzzle);
    final move = deal.play(
      cells('A2 C2 C4 A4 A2', size: puzzle.size),
      armLink: true,
    );
    expect(move?.stroke.linkedTargets, puzzle.targets.keys.toSet());
    expect(deal.link?.movesLeft, 3);
    final hit = cells('E4 D4', size: puzzle.size);
    expect(deal.play(hit)?.stroke.gains, {
      for (final cell in puzzle.targets.keys) cell: 2,
    });
    expect(deal.link?.movesLeft, 2);
  });

  test('a vacated berth and moving target cannot join a link', () {
    final puzzle = _linkBoard(moving: true);
    final deal = PuzzleDeal(puzzle);
    List<int> route(String path) => cells(path, size: puzzle.size);
    expect(deal.play(route('D1 E1')), isNotNull);
    expect(deal.markerCells.values.single, puzzle.size.parseCell('D4'));
    final square = deal.play(route('A2 C2 C4 A4 A2'), armLink: true);
    expect(square, isNotNull);
    expect(square?.stroke.linkedTargets, isEmpty);
    expect(deal.linkAvailable, isTrue);
  });

  test('a skiff moves through water that stays empty after refill', () {
    final puzzle = _puzzle(
      ['OOOOO', 'OO..O', 'OO..O', 'OOOOO'],
      [_target('C2', 'O', 'skiffFare')],
      markerCircuit: {'cells': 'C2 C3 D3 D2'},
    );
    final deal = PuzzleDeal(puzzle);
    final circuit = puzzle.movingMarkers.values.single as MarkerCircuit;
    List<int> route(String path) => cells(path, size: puzzle.size);

    expect(circuit.cells, everyElement(puzzle.isWaterGap));
    expect(deal.inspect(route('A3 B3'))?.gains, isEmpty);
    expect(deal.inspect(route('A2 D2 D4 A4 A2')), isNull);
    final enclosing = deal.inspect(route('A1 E1 E4 A4 A1'))!;
    expect(enclosing.isRectangle, isTrue);
    expect(enclosing.gains, isEmpty);
    expect(enclosing.cleared, isNot(contains(circuit.start)));
    final delivery = deal.play(route('A2 B2'))!;
    expect(delivery.stroke.gains, {circuit.start: 2});
    expect(delivery.markerSwaps.single.to, puzzle.size.parseCell('C3'));
    expect(deal.inspect(route('A2 B2'))?.gains ?? {}, isEmpty);
    for (final cell in circuit.cells) {
      expect(deal.board[cell], isNull);
      expect(deal.values[cell], isNull);
      expect(deal.powers[cell], isNull);
    }
  });

  test('a skiff circuit rejects a route with a land berth', () {
    expect(
      () => _puzzle(
        ['OOOO', 'OO.O', 'OO..', 'OOOO'],
        [_target('C2', 'O', 'skiffFare')],
        markerCircuit: {'cells': 'C2 C3 D3 D2'},
      ),
      throwsFormatException,
    );
  });

  test('water blocks the outline and the trace but can sit inside a shape', () {
    final puzzle = _puzzle(
      ['WWWWW', 'WW.WW', 'WWLWW', 'WWWWW'],
      [_target('C3', 'W', 'quayLamp')],
    );
    final deal = PuzzleDeal(puzzle);
    final water = puzzle.size.parseCell('C2');
    List<int> route(String path) => cells(path, size: puzzle.size);
    expect(puzzle.isWaterGap(water), isTrue);
    expect(puzzle.isWaterGap(puzzle.size.parseCell('B2')), isFalse);
    expect(deal.play(route('B2 D2')), isNull);
    expect(deal.play(route('B1 D1 D2 B2 B1')), isNull);
    final enclosing = deal.play(route('A1 E1 E4 A4 A1'));
    expect(enclosing?.stroke.isRectangle, isTrue);
    expect(enclosing?.stroke.cleared, isNot(contains(water)));
    expect(deal.board[water], isNull);
  });

  test(
    'a different path to the same endpoint does not consume guide arrivals',
    () {
      final puzzle = _puzzle(
        ['WWW', 'WWW', 'WWL'],
        [_target('C3', 'W', 'quayLamp')],
        guide: [
          {
            'cue': 'aim',
            'path': 'A1 B1 C1 C2',
            'hint': [1.5, 1.5, 'top'],
            'arrivals': ['W', 'W', 'WW'],
          },
        ],
      );
      final deal = PuzzleDeal(puzzle);
      List<int> route(String path) => cells(path, size: puzzle.size);
      expect(deal.play(route('A1 A2 B2 C2')), isNull);
      expect(deal.moves, 0);
      expect(deal.play(route('A1 B1 C1 C2'))?.stroke.totalGain, 4);
      expect(deal.guide, isNull);
    },
  );

  test(
    'measured ribbon recovery never supplies a suit absent from a column',
    () {
      final puzzle = _puzzle(
        ['WWL'],
        [_target('C1', 'C', 'quayLamp')],
        ribbons: ['C', 'S', 'O'],
      );
      final deal = PuzzleDeal(puzzle);
      final move = deal.play(cells('A1 B1', size: puzzle.size));
      expect(deal.board, [Suit.cup, Suit.sword, null]);
      expect(move?.falls.map((fall) => fall.suit), [Suit.cup, Suit.sword]);
    },
  );

  test('puzzle coordinates support multiple letters and digits', () {
    const board = BoardSize(30, 20);
    for (final value in ['A1', 'Z20', 'AA10', 'AD20']) {
      expect(board.cellLabel(board.parseCell(value)), value);
    }
    expect(() => board.parseCell('AE20'), throwsFormatException);
  });
}
