import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/stroke.dart';
import 'package:tarot_squared/fool/stroke_checker.dart' show StrokeChecker;

import 'campaign_replays.dart';

final _source = jsonDecode(
  File(PuzzleCatalog.assetPath).readAsStringSync(),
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

const parReplay = [
  ('A5 A6', 13),
  ('B4 C4', 13),
  ('C4 D4 D3 C3 C2 B2 B1 C1 D1 D2 E2 E3', 25),
  ('D2 E2 E5 D5 D2', 30),
];

List<int> cells(String route, {BoardSize size = openingSize}) =>
    route.split(' ').map(size.parseCell).toList();

PuzzleDefinition _puzzle(
  List<String> board,
  List<Map<String, Object?>> targets, {
  LinkHand? linkHand,
  List<String>? ribbons,
  Map<String, Object?>? markerCircuit,
  List<Map<String, Object?>> guide = const [],
}) => PuzzleCatalog.parse(
  jsonEncode({
    'version': 2,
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
  markerCircuit: moving ? {'cells': 'C4 D4'} : null,
);

void main() {
  for (final puzzle in catalog.puzzles) {
    test('level ${puzzle.id} clears and can fail with its authored layout', () {
      ({PuzzleDeal deal, String? sharedPair, bool spentLink}) replay(
        List<String> routes,
      ) {
        final deal = PuzzleDeal(puzzle);
        String? sharedPair;
        var spentLink = false;
        for (final step in routes) {
          final armLink = step.startsWith('LINK ');
          final path = cells(
            armLink ? step.substring(5) : step,
            size: puzzle.size,
          );
          final turn = deal.play(path, armLink: armLink);
          expect(turn, isNotNull, reason: step);
          if (turn == null) continue;
          spentLink = spentLink || turn.stroke.linkedTargets.isNotEmpty;
          if (turn.linkBefore case final TargetLink link
              when !turn.stroke.isRectangle &&
                  turn.stroke.gains.keys.where((cell) {
                        return deal.progressAt(cell) >
                            (turn.progressBefore[cell] ?? 0);
                      }).length >=
                      2) {
            sharedPair = (link.cells.toList()..sort()).join('/');
          }
        }
        return (deal: deal, sharedPair: sharedPair, spentLink: spentLink);
      }

      final clears = [
        replay(campaignClears[puzzle.id]!),
        for (final alternate in campaignAlternates[puzzle.id] ?? const [])
          replay(alternate),
      ];
      expect(clears.every((result) => result.deal.won), isTrue);
      expect(clears.any((result) => result.deal.moves <= puzzle.par), isTrue);
      if (puzzle.linkHand != null) {
        final sharedPairs = clears
            .map((result) => result.sharedPair)
            .nonNulls
            .toSet();
        expect(
          sharedPairs.length,
          greaterThanOrEqualTo(puzzle.id == '015' ? 2 : 1),
        );
        if (puzzle.id == '019') {
          expect(clears.any((result) => !result.spentLink), isTrue);
        }
      }
      final failure = replay(campaignLosses[puzzle.id]!).deal;
      expect(failure.moves, puzzle.limit);
      expect(failure.lost, isTrue);
    });
  }

  test(
    'campaign keeps one opening per numbered level and stages the lessons',
    () {
      expect(catalog.puzzles.map((puzzle) => puzzle.id), [
        for (var level = 1; level <= 19; level++)
          level.toString().padLeft(3, '0'),
      ]);
      for (final definition in (_source['puzzles'] as List).cast<Map>()) {
        expect(definition.keys, isNot(contains('openingVariants')));
        expect(definition.keys, isNot(contains('leapFinish')));
        final rows = (definition['board'] as List).cast<String>();
        expect(rows.every((row) => !row.contains('#')), isTrue);
      }
      for (final (index, puzzle) in catalog.puzzles.indexed) {
        expect(puzzle.linkHand, switch (index + 1) {
          11 => LinkHand.loaned,
          12 || 13 || 14 || 15 || 19 => LinkHand.dealt,
          _ => null,
        }, reason: puzzle.id);
        if (index == 0) expect(puzzle.masked, isEmpty);
        if (index >= 1 && index <= 4) expect(puzzle.masked, isNotEmpty);
        expect(puzzle.masked.every(puzzle.isWaterGap), isTrue);
        expect(
          puzzle.movingMarkers.length,
          index >= 15 ? 1 : 0,
          reason: puzzle.id,
        );
        expect(PuzzleDeal(puzzle).board, puzzle.opening);
      }
      expect(
        catalog.puzzles[1].guide.map((lesson) => lesson.cue),
        containsAll([GuideCue.waterRoute, GuideCue.waterEnclose]),
      );
    },
  );

  test('all authored guides can play in order and deal repeatably', () {
    for (final puzzle in catalog.puzzles) {
      final deal = PuzzleDeal(puzzle);
      final repeat = PuzzleDeal(puzzle);
      while (deal.guide != null) {
        final lesson = deal.guide!;
        final arm = lesson.cue == GuideCue.linkSquare;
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
      expect(deal.movesLeft, 19);
      expect(deal.guide, isNull);

      for (final (route, progress) in parReplay) {
        expect(deal.play(cells(route)), isNotNull, reason: route);
        expect(deal.progressAt(target), progress);
      }
      expect(deal.won, isTrue);
      expect(deal.stars, 3);
    },
  );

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
    final puzzle = catalog.puzzles.singleWhere((level) => level.id == '011');
    final size = puzzle.size;
    final inlet = size.parseCell('A3');
    final suit = puzzle.targets[inlet]!.suit;
    final ribbons = (puzzle.refill as RibbonRefill).columns;
    final unsupplied = {
      for (var column = 0; column < size.columns; column++)
        if (!ribbons[column].contains(suit) &&
            !puzzle.guide.any(
              (lesson) => lesson.arrivals[column].contains(suit),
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
    for (final corners in StrokeChecker(puzzle).rectangleOutlines()) {
      if (!size.coversCell(corners, inlet)) continue;
      expect(
        corners.any(
          (cell) => !puzzle.hasFixedTarget(cell) && lacksSupply(cell),
        ),
        isTrue,
        reason: corners.map(size.cellLabel).join(' '),
      );
    }
  });

  test(
    'the drawbridge explains sharing before the player finishes the pour',
    () {
      final puzzle = catalog.puzzles.singleWhere((level) => level.id == '011');
      final size = puzzle.size;
      final deal = PuzzleDeal(puzzle);
      final inlets = [size.parseCell('A3'), size.parseCell('C5')];

      expect(deal.play(puzzle.guide.first.path, armLink: true), isNotNull);
      expect(inlets.map(deal.progressAt), [0, 0]);
      expect(deal.play(puzzle.guide[1].path), isNotNull);
      expect(inlets.map(deal.progressAt), [2, 2]);
      expect(deal.guide, isNull);
      expect(deal.won, isFalse);
      expect(deal.play(cells('C7 C6', size: size)), isNotNull);
      expect(inlets.map(deal.progressAt), [2, 4]);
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
