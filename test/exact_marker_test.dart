import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';

PuzzleDeal _deal(
  List<String> board,
  List<Map<String, Object?>> targets, {
  Map<String, int> openingValues = const {},
  String? circuit,
  bool link = false,
  bool mixedSquares = false,
  bool diamonds = false,
}) {
  final catalog = PuzzleCatalog.parse(
    jsonEncode({
      'version': 2,
      if (mixedSquares) 'mixedSquaresFrom': '001',
      if (diamonds) 'diamondFrom': '001',
      'rules': {
        'shapeProgress': 4,
        'cornerProgressPerPiece': 1,
        'refillSamples': 4,
        'refillLowerRow': 4,
        'refillLowerPairWeight': 2,
        'refillOtherPairWeight': 1,
        'refillAimWeight': 3,
      },
      'puzzles': [
        {
          'id': '001',
          'scene': 'market',
          'textKey': 'twoPans',
          'board': board,
          'targets': targets,
          'openingValues': openingValues,
          if (circuit != null) 'markerCircuit': {'cells': circuit},
          if (link) 'link': 'loaned',
          'moves': 18,
          'par': 12,
          'refill': {
            'type': 'ribbons',
            'columns': List.generate(
              board.first.length,
              (column) => ['WCO', 'WSO', 'CWO', 'OCS'][column % 4],
            ),
          },
        },
      ],
    }),
  );
  return PuzzleDeal(catalog.puzzles.single);
}

Map<String, Object?> _exact(
  String cell,
  Map<String, int> requirements, {
  int? quota,
}) => {
  'cell': cell,
  'label': 'paymentPan',
  'requirements': requirements,
  'quota': ?quota,
};

List<int> _path(PuzzleDeal deal, String path) =>
    path.split(' ').map(deal.puzzle.size.parseCell).toList();

void main() {
  const fare = ['SOWC', 'WOOS', 'SCCL', 'CWSW'];

  test(
    'merge value survives a support clear and falls into an aimed delivery',
    () {
      final deal = _deal(
        ['SOWC', 'WOOS', 'LCCL', 'CWSW'],
        [
          _exact('D3', {'O': 2}),
          {'cell': 'A3', 'label': 'millInlet', 'suit': 'C', 'quota': 1},
        ],
      );
      final [origin, merge] = _path(deal, 'B2 C2');
      final [coin, stack, marker] = _path(deal, 'B3 C3 D3');
      final merging = deal.inspect([origin, merge])!;
      expect(merging.merge, (cell: merge, value: 2));
      expect(merging.cleared, {origin});
      expect(deal.inspect([merge, origin])?.merge, (cell: origin, value: 2));
      expect(deal.play([origin, merge])?.valuesBefore, isEmpty);
      expect(deal.valueAt(merge), 2);
      final drop = deal.play([stack, coin])!;
      final basin = deal.puzzle.size.parseCell('A3');
      expect(drop.stroke.gains, {basin: 1});
      expect(drop.stroke.merge, isNull);
      expect(drop.valuesBefore, {merge: 2});
      expect(drop.falls.singleWhere((fall) => fall.value == 2).toRow, 2);
      expect(deal.valueAt(stack), 2);
      expect(deal.play([coin, stack])?.stroke.deliveries, {
        marker: {Suit.coin},
      });
      expect(deal.progressAt(marker), 1);
      expect(deal.valueAt(stack), 1);
      expect(deal.won, isTrue);
    },
  );

  test('two singles aimed at a Two form a group without delivering', () {
    final deal = _deal(
      ['SOWC', 'WOOS', 'SOOL', 'CWSW'],
      [
        _exact('D3', {'O': 2}),
      ],
    );
    final [first, last, marker] = _path(deal, 'B3 C3 D3');
    final miss = deal.play([first, last])!;
    expect(miss.stroke.deliveries, isEmpty);
    expect(miss.stroke.merge, (cell: last, value: 2));
    expect(miss.stroke.cleared, {first});
    expect(deal.progressAt(marker), 0);
  });

  test('implicit and explicit Ace requests match the final card', () {
    for (final ace in [
      {'cell': 'D3', 'label': 'paymentPan', 'suit': 'O', 'quota': 2},
      _exact('D3', {'O': 1}, quota: 2),
    ]) {
      final deal = _deal(
        ['SOWC', 'WOOS', 'SOOL', 'CWSL'],
        [
          ace,
          _exact('D4', {'C': 2}),
        ],
        openingValues: {'B3': 2},
      );
      final [first, end, marker] = _path(deal, 'B3 C3 D3');
      final hit = deal.inspect([first, end])!;
      expect(hit.gains, {marker: 1});
      expect(hit.deliveries, {
        marker: {Suit.coin},
      });
      expect(hit.merge, isNull);

      final missed = _deal(
        ['SOWC', 'WOOS', 'SOOL', 'CWSL'],
        [
          ace,
          _exact('D4', {'C': 2}),
        ],
        openingValues: {'C3': 2},
      ).inspect([first, end])!;
      expect(missed.gains, isEmpty);
      expect(missed.merge, (cell: end, value: 3));
    }
  });

  test('a grouping line over the value limit clears without clamping', () {
    final deal = _deal(
      ['SOWC', 'WOOS', 'SOOL', 'CWSW'],
      [
        _exact('D3', {'O': 2}),
      ],
      openingValues: {'B3': 3, 'C3': 3},
    );
    final path = _path(deal, 'B3 C3');
    final turn = deal.play(path)!;
    expect(turn.stroke.merge, isNull);
    expect(turn.stroke.deliveries, isEmpty);
    expect(turn.stroke.cleared, path.toSet());
    expect(deal.values, isEmpty);
  });

  test('quota-only boards keep ordinary line clears on a miss', () {
    final deal = _deal(fare, [
      {'cell': 'D3', 'label': 'millInlet', 'suit': 'W', 'quota': 5},
    ]);
    final path = _path(deal, 'B3 C3');
    final turn = deal.play(path)!;
    expect(deal.puzzle.groupsTraces, isFalse);
    expect(turn.stroke.merge, isNull);
    expect(turn.stroke.gains, isEmpty);
    expect(turn.stroke.cleared, path.toSet());
  });

  test('separate markers keep their own delivered suit and value', () {
    final deal = _deal(
      ['SOWCW', 'WOOSW', 'SOOLW', 'CWCCL', 'WSSCW'],
      [
        _exact('D3', {'O': 2}),
        _exact('E4', {'C': 2}),
      ],
      openingValues: {'C3': 2, 'D4': 2},
    );
    final [coinMarker, cupMarker] = _path(deal, 'D3 E4');
    final first = deal.play(_path(deal, 'B3 C3'))!;
    expect(first.stroke.gains, {coinMarker: 1});
    expect(deal.progressAt(coinMarker), 1);
    expect(deal.progressAt(cupMarker), 0);
    expect(deal.won, isFalse);
    final second = deal.play(_path(deal, 'C4 D4'))!;
    expect(second.progressBefore, {coinMarker: 1, cupMarker: 0});
    expect(second.stroke.gains, {cupMarker: 1});
    expect(deal.progressAt(coinMarker), 1);
    expect(deal.progressAt(cupMarker), 1);
    expect(deal.won, isTrue);
  });

  test('an aimed trace credits one card toward a larger quota', () {
    final deal = _deal(
      ['SOWC', 'WOOS', 'SOOL', 'CWSW'],
      [
        _exact('D3', {'O': 2}, quota: 2),
      ],
      openingValues: {'B3': 2, 'C3': 2},
    );
    final marker = deal.puzzle.size.parseCell('D3');
    final hit = deal.play(_path(deal, 'B3 C3'))!;
    expect(hit.stroke.gains, {marker: 1});
    expect(deal.progressAt(marker), 1);
    expect(deal.finished, isFalse);
  });

  test('a shape credits individual matching cards up to each quota', () {
    final deal = _deal(
      ['WWWWWW', 'WWWWWW', 'WOOLWO', 'WWOLLW', 'WWWWWW', 'WWWWWW'],
      [
        _exact('D3', {'O': 2}, quota: 3),
        _exact('D4', {'O': 2}, quota: 1),
        _exact('E4', {'O': 3}, quota: 2),
      ],
      openingValues: {'B3': 2, 'C3': 2, 'C4': 3, 'F3': 2},
      mixedSquares: true,
    );
    final [first, capped, otherRank] = _path(deal, 'D3 D4 E4');
    final shape = deal.play(_path(deal, 'B2 E2 E5 B5 B2'))!;
    expect(shape.stroke.gains, {first: 2, capped: 1, otherRank: 1});
    expect(deal.progressAt(first), 2);
    expect(deal.progressAt(capped), 1);
    expect(deal.progressAt(otherRank), 1);
    expect(deal.won, isFalse);
  });

  test('a square delivers only exact pieces inside or on its boundary', () {
    final deal = _deal(
      ['WWCWWW', 'WWWCWW', 'WWOLWC', 'WCSLWW', 'WWWWWW', 'WCWWWW'],
      [
        _exact('D3', {'O': 2}),
        _exact('D4', {'C': 2}),
      ],
      openingValues: {'C3': 2, 'B4': 3, 'F3': 2},
    );
    final [coinMarker, cupMarker] = _path(deal, 'D3 D4');
    final square = deal.play(_path(deal, 'B2 E2 E5 B5 B2'))!;
    expect(square.stroke.deliveries, {
      coinMarker: {Suit.coin},
    });
    expect(square.stroke.gains, {coinMarker: 1});
    expect(deal.progressAt(cupMarker), 0);
    expect(deal.won, isFalse);
  });

  test('mixed squares deliver Aces and higher ranks by the same rule', () {
    const board = ['WWCWWW', 'WWCWSW', 'WWCLWW', 'WCWLWW', 'WOWWWW', 'WCWWWW'];
    const targets = [
      {'cell': 'D3', 'label': 'millInlet', 'suit': 'C', 'quota': 20},
      {
        'cell': 'D4',
        'label': 'paymentPan',
        'requirements': {'O': 2},
      },
    ];
    final legacy = _deal(board, targets);
    final revised = _deal(
      board,
      targets,
      mixedSquares: true,
      openingValues: {'B5': 2},
    );
    const squarePath = 'B2 E2 E5 B5 B2';
    final square = revised.inspect(_path(revised, squarePath))!;
    final [ace, marker] = _path(revised, 'D3 D4');
    expect(legacy.inspect(_path(legacy, squarePath)), isNull);
    expect(square.suits, {Suit.wand, Suit.sword, Suit.coin});
    expect(square.gains, {ace: 3, marker: 1});
    expect(square.deliveries, {
      ace: {Suit.cup},
      marker: {Suit.coin},
    });
    expect(revised.inspect(_path(revised, 'B2 E2 E4 B4 B2')), isNull);
  });

  test('a diamond clears one suit board-wide and delivers only locally cleared pieces', () {
    final deal = _deal(
      ['SSOWO', 'WWSWC', 'OOLCO', 'WLLWS', 'WSOWW'],
      [
        _exact('C3', {'O': 2}, quota: 3),
        _exact('C4', {'C': 2}),
        _exact('B4', {'O': 3}),
      ],
      openingValues: {'C1': 2, 'B3': 2, 'D3': 2, 'E1': 2},
      link: true,
      diamonds: true,
    );
    final [
      coinMarker,
      cupMarker,
      higherCoinMarker,
      insideCoin,
      insideCup,
      outsideCoin,
    ] = _path(
      deal,
      'C3 C4 B4 B3 D3 E1',
    );
    final diamond = deal.play(_path(deal, 'C1 E3 C5 A3 C1'), armLink: true)!;
    expect(diamond.stroke.suits, {Suit.coin});
    expect(diamond.stroke.cleared, containsAll([insideCoin, outsideCoin]));
    expect(diamond.stroke.cleared, isNot(contains(insideCup)));
    expect(diamond.stroke.deliveries, {
      coinMarker: {Suit.coin},
    });
    expect(diamond.stroke.gains, {coinMarker: 2});
    expect(deal.progressAt(coinMarker), 2);
    expect(deal.progressAt(cupMarker), 0);
    expect(deal.progressAt(higherCoinMarker), 0);
    expect(diamond.stroke.linkedTargets, isEmpty);
    expect(deal.linkAvailable, isTrue);
    expect(deal.board[insideCup], Suit.cup);
    expect(deal.valueAt(insideCup), 2);
  });

  test('the same pan accepts quota or ranked scoring from either shape', () {
    const board = ['WSOSO', 'SOOOW', 'OOLCO', 'WOOOW', 'WSOWW'];
    const opening = {'B3': 2, 'E1': 3};
    const ordinaryPan = {
      'cell': 'C3',
      'label': 'paymentPan',
      'suit': 'O',
      'quota': 20,
    };
    for (final (path, quotaGain) in [
      ('B2 D2 D4 B4 B2', 10),
      ('C1 E3 C5 A3 C1', 14),
    ]) {
      final ordinary = _deal(
        board,
        [ordinaryPan],
        openingValues: opening,
        diamonds: true,
        mixedSquares: true,
      );
      final ace = _deal(
        ['WSOSO', 'SOOOL', 'OOLCO', 'WOOOW', 'WSOWW'],
        [
          ordinaryPan,
          _exact('E2', {'S': 2}),
        ],
        openingValues: opening,
        diamonds: true,
        mixedSquares: true,
      );
      final ranked = _deal(
        board,
        [
          _exact('C3', {'O': 2}),
        ],
        openingValues: opening,
        diamonds: true,
        mixedSquares: true,
      );
      final higherRank = _deal(
        board,
        [
          _exact('C3', {'O': 3}),
        ],
        openingValues: opening,
        diamonds: true,
        mixedSquares: true,
      );
      final marker = ordinary.puzzle.size.parseCell('C3');
      final outsideCoin = ordinary.puzzle.size.parseCell('E1');
      final ordinaryStroke = ordinary.play(_path(ordinary, path))!.stroke;
      final aceStroke = ace.play(_path(ace, path))!.stroke;
      final rankedStroke = ranked.play(_path(ranked, path))!.stroke;
      final higherStroke = higherRank.play(_path(higherRank, path))!.stroke;
      expect(ranked.puzzle.targets[marker]?.label, TargetLabel.paymentPan);
      expect(ranked.puzzle.targets[marker]?.kind, TargetKind.pan);
      expect(rankedStroke.cleared, ordinaryStroke.cleared);
      expect(higherStroke.cleared, ordinaryStroke.cleared);
      expect(ordinaryStroke.gains, {marker: quotaGain});
      expect(ordinaryStroke.deliveries, isEmpty);
      expect(aceStroke.gains, {marker: quotaGain - 4});
      expect(aceStroke.deliveries, {
        marker: {Suit.coin},
      });
      expect(rankedStroke.gains, {marker: 1});
      expect(rankedStroke.deliveries, {
        marker: {Suit.coin},
      });
      expect(
        higherStroke.cleared.contains(outsideCoin),
        higherStroke.isDiamond,
      );
      expect(higherStroke.gains, isEmpty);
    }
  });

  test('diamonds reject a matching ranked marker tip while Link is armed', () {
    final deal = _deal(
      ['SSOWO', 'WWSWC', 'OOCCL', 'WSWWS', 'WSOWW'],
      [
        _exact('E3', {'O': 2}),
      ],
      link: true,
      diamonds: true,
    );
    expect(deal.inspect(_path(deal, 'C1 E3 C5 A3 C1'), armLink: true), isNull);
  });

  test('a rectangle accepts one fixed marker and three matching corners', () {
    final deal = _deal(
      ['SWOWS', 'WLOWW', 'SSWWS', 'SWWWW', 'OCWOC'],
      [
        _exact('B2', {'O': 2}),
      ],
      link: true,
      mixedSquares: true,
    );
    expect(deal.inspect(_path(deal, 'B2 D2 D4 B4 B2')), isNotNull);
    final rectangle = _path(deal, 'B2 E2 E4 B4 B2');
    final stroke = deal.play(rectangle, armLink: true)!.stroke;
    expect(stroke.cleared, hasLength(11));
    expect(stroke.suits, {Suit.wand});
    expect(stroke.linkedTargets, isEmpty);
    expect(deal.linkAvailable, isTrue);

    final mixed = _deal(
      ['SWOWS', 'WLOWW', 'SSWWS', 'SWWWC', 'OCWOC'],
      [
        _exact('B2', {'O': 2}),
      ],
      mixedSquares: true,
    );
    expect(mixed.play(rectangle), isNull);
    expect(mixed.moves, 0);

    final twoMarkers = _deal(
      ['SWOWS', 'WLOWW', 'SSWWS', 'SWWWL', 'OCWOC'],
      [
        _exact('B2', {'O': 2}),
        _exact('E4', {'O': 2}),
      ],
      link: true,
      mixedSquares: true,
    );
    expect(twoMarkers.play(rectangle, armLink: true), isNull);
    expect(twoMarkers.linkAvailable, isTrue);

    final moving = _deal(
      ['SWOWS', 'WLOWW', 'SSWWS', 'SWWWW', 'OCWOC'],
      [
        {'cell': 'B2', 'label': 'floatingLantern', 'suit': 'W', 'quota': 8},
      ],
      circuit: 'B2 C2',
    );
    expect(moving.play(rectangle), isNull);
  });

  test('a Link square scores matching cards regardless of marker rank', () {
    final deal = _deal(
      ['SCWC', 'WLOW', 'OWWC', 'SWWL', 'WWCS'],
      [
        _exact('B2', {'O': 2}),
        {'cell': 'D4', 'label': 'quayLamp', 'suit': 'W', 'quota': 10},
      ],
      link: true,
    );
    final square = deal.play(_path(deal, 'B2 D2 D4 B4 B2'), armLink: true)!;
    final [exact, quota] = _path(deal, 'B2 D4');
    expect(square.stroke.linkedTargets, {exact, quota});
    expect(square.stroke.deliveries, {
      quota: {Suit.wand},
    });
    expect(square.stroke.gains, {quota: 5});
    expect(deal.progressAt(exact), 0);
  });

  test(
    'a linked delivery reaches only markers that ask for its suit and value',
    () {
      for (final otherRequirement in [
        {'O': 3},
        {'C': 2},
      ]) {
        final deal = _deal(
          ['SWWLS', 'CSWSC', 'SLSLS', 'WOOWC', 'COOSC'],
          [
            _exact('B3', {'O': 2}),
            _exact('D3', {'O': 2}),
            _exact('D1', otherRequirement),
          ],
          openingValues: {'B4': 2},
          link: true,
        );
        final [west, east, north] = _path(deal, 'B3 D3 D1');
        final square = deal.play(_path(deal, 'B1 D1 D3 B3 B1'), armLink: true)!;
        expect(square.stroke.linkedTargets, {west, east, north});
        final delivery = deal.play(_path(deal, 'B5 B4'))!;
        expect(delivery.stroke.deliveries, {
          west: {Suit.coin},
          east: {Suit.coin},
        });
        expect(deal.progressAt(north), 0, reason: '$otherRequirement');
        expect(deal.won, isFalse);
      }
    },
  );

  test('a moving marker swaps a numbered piece with its value intact', () {
    final deal = _deal(
      ['SOWC', 'WOLS', 'SCCL', 'CWSW'],
      [
        _exact('D3', {'C': 2}),
        {'cell': 'C2', 'label': 'floatingLantern', 'suit': 'W', 'quota': 8},
      ],
      openingValues: {'C3': 2},
      circuit: 'C2 C3',
    );
    final [from, to] = _path(deal, 'C2 C3');
    expect(deal.play(_path(deal, 'B1 B2'))?.markerSwaps, [
      (target: from, from: from, to: to),
    ]);
    expect(deal.board[from], Suit.cup);
    expect(deal.valueAt(from), 2);
    expect(deal.values.containsKey(to), isFalse);
  });

  test('a ranked marker requires exactly one suit', () {
    expect(() => _deal(fare, [_exact('D3', {})]), throwsFormatException);
    expect(
      () => _deal(fare, [
        _exact('D3', {'O': 2, 'C': 2}),
      ]),
      throwsFormatException,
    );
  });
}
