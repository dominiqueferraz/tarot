import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/stroke.dart';

import 'campaign_targets.dart';
import 'element_replays.dart';

int scoredGoals(ElementDeal deal) => deal.level.goals.entries.fold(
  0,
  (total, goal) => total + (deal.progress[goal.key] ?? 0).clamp(0, goal.value),
);

Iterable<ElementTile> survivingCards(ElementDeal deal) => [
  for (final (cell, tile) in deal.board.indexed)
    if (tile.numbered && (deal.fallRows[cell] ?? 0) <= deal.size.rowOf(cell))
      tile,
];

void main() {
  final catalog = PuzzleCatalog.parse(
    File('assets/puzzles/elements.json').readAsStringSync(),
  );
  test('Hard and Extra Hard boards have four Normal boards between them', () {
    var previous = -5;
    for (final (index, puzzle) in catalog.puzzles.indexed) {
      if (puzzle.difficulty == PuzzleDifficulty.normal) continue;
      expect(index, greaterThanOrEqualTo(11), reason: puzzle.id);
      expect(index - previous, greaterThanOrEqualTo(5), reason: puzzle.id);
      previous = index;
    }
  });
  test('the Drawbridge rates all paid turns including its three lessons', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '016');
    expect(puzzle.compulsoryMoves, 3);
    expect(puzzle.limit, 30);
    expect(ElementDeal.starsForClear(puzzle, 20), 3);
    expect(ElementDeal.starsForClear(puzzle, 21), 2);
    expect(ElementDeal.starsForClear(puzzle, 24), 2);
    expect(ElementDeal.starsForClear(puzzle, 25), 1);
  });
  test('each board has distinct star cutoffs in total moves', () {
    for (final puzzle in catalog.puzzles) {
      final last = puzzle.limit;
      for (var used = 1; used <= last; used++) {
        final left = last - used;
        final expected = left * 3 >= last
            ? 3
            : left * 5 >= last
            ? 2
            : 1;
        expect(
          ElementDeal.starsForClear(puzzle, used),
          expected,
          reason: '${puzzle.id} at $used',
        );
      }
      expect(puzzle.par, inInclusiveRange(1, last - 2), reason: puzzle.id);
      expect(
        puzzle.twoStarMoves,
        inInclusiveRange(puzzle.par + 1, last - 1),
        reason: puzzle.id,
      );
      for (final (moves, expected) in [
        (puzzle.par, 3),
        (puzzle.par + 1, 2),
        (puzzle.twoStarMoves, 2),
        (puzzle.twoStarMoves + 1, 1),
        (last, 1),
      ]) {
        expect(
          ElementDeal.starsForClear(puzzle, moves),
          expected,
          reason: puzzle.id,
        );
      }
    }
  });
  for (final p in catalog.puzzles) {
    test('element deal ${p.id} clears, recovers and loses on its budget', () {
      final runs = elementReplays[p.id]!;
      expect(
        runs.keys,
        containsAll(['clear', 'alternate', 'recovery', 'loss']),
      );
      final reference = runs['clear']!.split(';').length;
      expect(reference, lessThanOrEqualTo(p.par));
      expect(runs['alternate'], isNot(runs['clear']));
      final (minMoves, maxMoves) = elementMoveBand(p.difficulty);
      expect(p.limit, inInclusiveRange(minMoves, maxMoves));
      if (int.parse(p.id) > 41 && p.elements!.opening.any((t) => t.stamped)) {
        expect(runs, contains('fillStamp'));
      }
      var orthogonalClear = false;
      for (final entry in runs.entries) {
        final d = ElementDeal(p);
        var filledStamp = false, transmuted = false;
        var freeMoves = 0, taps = 0, miss = false, freeDiamond = false;
        for (final text in entry.value.split(';')) {
          final path = text.split(' ').map(p.size.parseCell).toList();
          final action = d.inspect(path)!;
          if (action.kind == ElementMove.renew) taps++;
          if (d.lesson == null && action.kind == ElementMove.transmute) {
            transmuted = true;
          }
          if (action.kind == ElementMove.make && d.board[path.last].stamped) {
            filledStamp = true;
          }
          if (entry.key == 'recovery' && d.lesson == null && !miss) {
            final gain = d.gains(action);
            miss = d.options(traceDepth: 7).any((alt) => d.gains(alt) > gain);
          }
          if (d.lesson == null || d.level.optionalGuide) {
            freeMoves++;
            if (action.kind == ElementMove.diamond) freeDiamond = true;
          }
          expect(d.play(path), isTrue, reason: '${p.id} ${entry.key} $text');
          expect(
            d.board.where((tile) => tile == ElementTile.blank).length,
            lessThanOrEqualTo(d.blankLimit),
          );
        }
        expect(d.finished, isTrue);
        expect(d.won, entry.key != 'loss');
        if (d.won && !freeDiamond) orthogonalClear = true;
        if (entry.key == 'withoutDiamond') expect(freeDiamond, isFalse);
        expect(d.freeMoves, freeMoves);
        final expectedStars = switch (d.moves) {
          _ when !d.won => 0,
          _ when d.moves <= p.par => 3,
          _ when d.moves <= p.twoStarMoves => 2,
          _ => 1,
        };
        expect(d.stars, expectedStars, reason: '${p.id} ${entry.key}');
        if (!d.won || entry.key == 'lastMove') expect(d.remaining, 0);
        if (entry.key == 'recovery') expect(miss, isTrue);
        if (entry.key == 'otherFiring' && p.awardsFool) expect(taps, 2);
        if (entry.key == 'fillStamp') expect(filledStamp, isTrue);
        if (entry.key == 'withMagician') expect(transmuted, isTrue);
        if (entry.key == 'withoutMagician') expect(transmuted, isFalse);
        if (entry.key == 'withoutFool') expect(taps, 0);
        if (entry.key == 'withFool') {
          expect(taps, greaterThanOrEqualTo(p.awardsFool ? 2 : 1));
        }
      }
      if (p.difficulty == PuzzleDifficulty.normal) {
        expect(
          orthogonalClear,
          isTrue,
          reason: '${p.id} needs a clear without a free-play diamond',
        );
      }
      final outlines = <String, int>{};
      for (final step in runs['clear']!.split(';')) {
        final cells = step.split(' ');
        if (cells.length == 5 && cells.first == cells.last) {
          final key = (cells.take(4).toList()..sort()).join(' ');
          outlines.update(key, (v) => v + 1, ifAbsent: () => 1);
        }
      }
      final repeats = outlines.values.fold(0, (a, b) => a > b ? a : b);
      if (p.elements!.saltEvery > 0) {
        expect(repeats, lessThanOrEqualTo((reference * .45).ceil()));
      }
    });
  }
  test('a fifth Coin in a column is replaced across separate clears', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '011');
    final deal = ElementDeal(puzzle);
    for (final path in deal.level.guide) {
      expect(deal.play(path), isTrue);
    }
    final arrivals = <ElementTile>[];
    for (final step in [
      'H5 G5 G6',
      'G6 G5',
      'G2 G3',
      'G2 F2 F3',
      'D3 C3 C2',
      'A2 A3',
      'E5',
      'A2 E2 E5 A5 A2',
    ]) {
      final path = step.split(' ').map(deal.size.parseCell).toList();
      expect(deal.play(path), isTrue);
      for (final MapEntry(key: cell, value: fall) in deal.fallRows.entries) {
        if (deal.size.columnOf(cell) == 3 && fall > deal.size.rowOf(cell)) {
          arrivals.add(deal.board[cell]);
        }
      }
    }
    expect(arrivals.take(4), List.filled(4, ElementTile.coin));
    expect(arrivals[4].pip, isTrue);
    expect(arrivals[4], isNot(ElementTile.coin));
  });

  PuzzleDefinition refillFixture(
    String id,
    int moves,
    Map<String, int> goals, {
    List<String>? board,
  }) {
    final data = jsonDecode(File(PuzzleCatalog.assetPath).readAsStringSync());
    final row = (data['puzzles'] as List).singleWhere((row) => row['id'] == id);
    if (board != null) row['board'] = board;
    row['saltEvery'] = 5;
    row.remove('saltStock');
    row['moves'] = moves;
    row['goals'] = goals;
    return PuzzleCatalog.parse(jsonEncode(data)).puzzles
        .singleWhere((p) => p.id == id);
  }

  test(
    'mixed refills cannot put Salt in the same gaps three moves running',
    () {
      final puzzle = refillFixture('022', 30, {'a': 18, '3': 5});
      final deal = ElementDeal(puzzle);
      final at = deal.size.parseCell;
      for (final step in ['A2 E2 E4 A4 A2', 'G4 F4 F3', 'G1 F1 F2', 'F2 F1']) {
        expect(deal.play(step.split(' ').map(at).toList()), isTrue);
        if (deal.moves < 2) continue;
        for (final cell in [at('F1'), at('F2')]) {
          expect(deal.fallRows[cell], greaterThan(deal.size.rowOf(cell)));
          expect(deal.board[cell].grain, deal.moves < 4);
        }
        if (deal.moves == 3) expect(deal.board[at('G1')].pip, isTrue);
      }
    },
  );

  test('Salt blocked after a cascade takes a seeded fresh gap on retry', () {
    final puzzle = refillFixture(
      '019',
      24,
      {'a': 13, '2': 6, '3': 3},
      board: ['S_C_OW_', 'SCaSSaS', 'WaSSCCa', 'CaaOWOa', 'SSOSSWC', 'CCOC.Sa'],
    );
    final at = puzzle.size.parseCell;
    List<ElementTile> replay() {
      final deal = ElementDeal(puzzle);
      final first = 'A2 E2 E5 A5 A2'.split(' ').map(at).toList();
      final fall = deal.inspect(first)!.resolutions.last.refillBefore!;
      expect(fall.board[at('F1')], ElementTile.salt);
      expect(deal.play(first), isTrue);
      expect(deal.play([at('G4'), at('G3'), at('F3')]), isTrue);
      expect(deal.board[at('F1')], ElementTile.salt);
      expect(deal.play('C1 G1 G4 C4 C1'.split(' ').map(at).toList()), isTrue);
      expect(deal.board[at('F1')].pip, isTrue);
      expect(deal.board[at('D3')], ElementTile.salt);
      expect(deal.fallRows[at('D3')], greaterThan(2));
      expect(deal.board[at('C2')], ElementTile.blank);
      return deal.board;
    }

    expect(replay(), replay());
  });

  test('two full Sulfur refills can repeat and a third one varies', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '132');
    final deal = ElementDeal(puzzle);
    for (final step in [
      'E2 F2',
      'F1 G1',
      'A3 A4',
      'C4 C5',
      'A2 A3',
      'A1 A2',
      'A1 A2',
    ]) {
      final before = deal.arrivals;
      expect(
        deal.play(step.split(' ').map(deal.size.parseCell).toList()),
        isTrue,
      );
      if (deal.moves < 5) continue;
      expect(deal.arrivals - before, 2);
      final pair = [
        for (final cell in ['A1', 'A2']) deal.board[deal.size.parseCell(cell)],
      ];
      expect(pair.where((t) => t.isSulfur), hasLength(deal.moves == 7 ? 1 : 2));
      if (deal.moves == 7) expect(pair.any((t) => t.pip), isTrue);
    }
  });

  PuzzleDefinition suitRecoveryBoard(
    List<String> board,
    Map<String, int> goals,
    int seed,
    String card,
    int rank,
  ) {
    final data = jsonDecode(File(PuzzleCatalog.assetPath).readAsStringSync());
    data['puzzles'] = [
      {
        'id': '010',
        'scene': 'ferryBell',
        'textKey': 'ferryBell',
        'board': board,
        'goals': goals,
        'seed': seed,
        'openingValues': {card: rank},
        'maxRank': 3,
        'moves': 24,
        'saltEvery': 0,
        'foolArrival': 0,
        'lesson': [],
      },
    ];
    data['diamondFrom'] = '010';
    return PuzzleCatalog.parse(jsonEncode(data)).puzzles.single;
  }

  test('A suit deal refills absent Coins even while Cups score', () {
    final puzzle = suitRecoveryBoard(
      ['S_CSCO', 'SO_SOS', 'WWOCWO', 'SSOWSO', '.SOOS.'],
      {'C': 27, 'O': 25},
      136019,
      'B3',
      3,
    );
    final deal = ElementDeal(puzzle);
    final prefix =
        'C3 F3 F4 C4 C3;D5 C5;D1 E1 E3 D3 D1;A1 D1 D4 A4 A1;'
        'B2 E2 E5 B5 B2;C4 B4 B5 C5;C1 E1 E2 C2 C1;C2 C3 B3;'
        'C1 C2 C3;B3;D2 C2 B2 B3;F3 E3';
    for (final step in prefix.split(';')) {
      expect(
        deal.play(step.split(' ').map(puzzle.size.parseCell).toList()),
        isTrue,
      );
    }
    expect(deal.progress[ElementTile.coin], 20);
    expect(deal.board, isNot(contains(ElementTile.coin)));
    final cups = deal.progress[ElementTile.cup]!;
    expect(
      deal.play(['D1', 'E1', 'F1'].map(puzzle.size.parseCell).toList()),
      isTrue,
    );
    expect(deal.progress[ElementTile.cup], greaterThan(cups));
    expect(deal.progress[ElementTile.coin], 20);
    expect(
      deal
          .options(traceDepth: 2)
          .any(
            (move) =>
                move.kind == ElementMove.trace &&
                deal.board[move.path.first] == ElementTile.coin,
          ),
      isTrue,
    );
  });

  test('element debuts carry their goals and unlocked card ranks forward', () {
    for (final puzzle in catalog.puzzles) {
      final number = int.parse(puzzle.id);
      final level = puzzle.elements!;
      final goals = level.goals;
      expect(
        level.stones.length,
        greaterThanOrEqualTo(goals[ElementTile.stone] ?? 0),
        reason: puzzle.id,
      );
      expect(
        level.ironCells.length,
        greaterThanOrEqualTo(goals[ElementTile.iron] ?? 0),
        reason: puzzle.id,
      );
      final ranks = goals.keys.where((tile) => tile.numbered);
      expect(
        goals.values,
        everyElement(greaterThanOrEqualTo(3)),
        reason: puzzle.id,
      );
      expect(
        goals.containsKey(ElementTile.salt),
        number >= 11,
        reason: puzzle.id,
      );
      expect(
        goals.containsKey(ElementTile.sulfur),
        number >= 25,
        reason: puzzle.id,
      );
      if (number < 11) {
        expect(goals.keys.every((tile) => tile.pip), isTrue, reason: puzzle.id);
        continue;
      }
      expect(goals.keys.where((tile) => tile.pip), isEmpty, reason: puzzle.id);
      expect(ranks, isNotEmpty, reason: puzzle.id);
      for (final rank in ranks) {
        expect(rank.cardSuit, isNull, reason: puzzle.id);
        expect(
          level.opening.where((tile) => tile.rank == rank.rank).length,
          lessThan(goals[rank]!),
          reason: puzzle.id,
        );
        if (int.parse(puzzle.id) <= 160) {
          expect(rank.rank, lessThanOrEqualTo(6), reason: puzzle.id);
        }
        expect(
          rank.rank,
          inInclusiveRange(2, level.maxRank),
          reason: puzzle.id,
        );
      }
    }
  });

  test('the opening trace drops a Cup into the fourth corner', () {
    final deal = ElementDeal(catalog.puzzles.first);
    final square = deal.level.guide[1];
    final corner = deal.size.parseCell('A4');
    final reverse = ElementDeal(deal.puzzle);
    expect(reverse.play(reverse.lesson!.reversed.toList()), isTrue);
    expect(deal.inspect(square), isNull);
    expect(deal.board[deal.size.parseCell('A3')], ElementTile.cup);
    expect(deal.board[corner], ElementTile.wand);
    expect(deal.inspect(deal.lesson!)?.kind, ElementMove.trace);
    expect(deal.play(deal.lesson!), isTrue);
    expect(deal.progress, {ElementTile.wand: 2});
    expect(deal.board[corner], ElementTile.cup);
    expect(deal.fallRows[corner], 1);
    expect(deal.lesson, square);
    expect(deal.inspect(square)?.kind, ElementMove.rectangle);
    expect(deal.play(square), isTrue);
    expect(deal.progress[ElementTile.wand], greaterThan(2));
    expect(deal.progress[ElementTile.cup], greaterThan(0));
  });

  test('scoreless traces refill an unfinished suit within reach', () {
    for (final misses in [
      ['D1 C1 B1', 'D4 D3'],
      ['D1 C1', 'C5 B5', 'D4 D3'],
    ]) {
      final deal = ElementDeal(
        suitRecoveryBoard(
          ['OCCCSW', '.OOSWS', 'COOWOO', 'OS_WS.', 'OWWOW_'],
          {'S': 27, 'O': 23},
          102603,
          'B4',
          2,
        ),
      );
      List<int> path(String stroke) =>
          stroke.split(' ').map(deal.size.parseCell).toList();
      for (final miss in misses) {
        expect(deal.gains(deal.inspect(path(miss))!), 0);
        expect(deal.play(path(miss)), isTrue);
      }
      final rescue = deal.options().where(
        (stroke) =>
            deal.gains(stroke) > 0 &&
            stroke.path.any(
              (cell) => (deal.fallRows[cell] ?? 0) > deal.size.rowOf(cell),
            ),
      );
      expect(rescue, isNotEmpty, reason: misses.join(';'));
    }
  });

  test('the first remaining segment sets the allowed directions', () {
    final size = catalog.puzzles.first.size;
    final a = size.parseCell('B2'), right = size.parseCell('C2');
    final down = size.parseCell('C3'), across = size.parseCell('D2');
    expect(
      size.nextStrokeAxis([a, right], down, allowsDiamonds: true),
      StrokeAxis.orthogonal,
    );
    expect(
      size.nextStrokeAxis(
        [a, right],
        size.parseCell('D3'),
        allowsDiamonds: true,
      ),
      isNull,
    );
    expect(
      size.nextStrokeAxis([a, down], across, allowsDiamonds: true),
      StrokeAxis.diagonal,
    );
    expect(size.nextStrokeAxis([a, down], right, allowsDiamonds: true), isNull);
    expect(
      size.nextStrokeAxis([a], down, allowsDiamonds: true),
      StrokeAxis.diagonal,
    );
    expect(size.nextStrokeAxis([a], down, allowsDiamonds: false), isNull);
  });

  test('the third guided move closes a wide rectangle of Swords', () {
    final deal = ElementDeal(catalog.puzzles.first);
    expect(deal.play(deal.lesson!), isTrue);
    expect(deal.play(deal.lesson!), isTrue);
    final rect = deal.inspect(deal.lesson!)!;
    final corners = deal.size.rectangleCorners(rect.path)!;
    expect(corners.map((i) => deal.board[i]), everyElement(ElementTile.sword));
    final width =
        (deal.size.columnOf(corners[2]) - deal.size.columnOf(corners[0]))
            .abs() +
        1;
    final height =
        (deal.size.rowOf(corners[2]) - deal.size.rowOf(corners[0])).abs() + 1;
    expect(width, greaterThanOrEqualTo(5));
    expect(height, inInclusiveRange(3, width - 1));
    expect(deal.play(rect.path), isTrue);
    expect(deal.lesson, isNull);
  });

  test('suit traces remain playable before the blank-card debut', () {
    for (final puzzle in catalog.puzzles.take(4)) {
      final deal = ElementDeal(puzzle);
      while (deal.lesson != null) {
        expect(deal.play(deal.lesson!), isTrue);
      }
      final trace = deal.options().firstWhere(
        (a) => a.kind == ElementMove.trace,
      );
      expect(deal.play(trace.path), isTrue);
      expect(deal.board.every((t) => t.pip || t == ElementTile.water), isTrue);
    }
  });

  test('debut boundaries, water outlines and rejected actions', () {
    final first = ElementDeal(catalog.puzzles.first);
    expect(first.inspect([0, 1]), isNull);
    expect(first.play([0]), isFalse);
    expect(first.moves, 0);
    final water = ElementDeal(catalog.puzzles[1]);
    expect(water.inspect(water.lesson!)?.kind, ElementMove.rectangle);
    final gap = water.puzzle.masked.first;
    expect(
      water.outlines.every(
        (s) => !water.size.onRectanglePerimeter(s.path, gap),
      ),
      isTrue,
    );
    for (var i = 0; i < 24; i++) {
      final p = catalog.puzzles[i], l = p.elements!;
      expect(
        l.opening.where((t) => t == ElementTile.blank).length,
        lessThanOrEqualTo(ElementDeal(p).blankLimit),
      );
      expect(
        l.maxRank,
        i < 4
            ? 0
            : i < 22
            ? 3
            : 4,
      );
      expect(p.allowsDiamonds, i >= 15);
      expect(l.saltEvery > 0, i >= 10);
      expect(l.goals.keys.any((t) => t.grain), i >= 10);
      expect(p.awardsFool, i == 20);
      expect(l.opening.contains(ElementTile.fool), i == 20);
    }
  });
  test('the Market Day field and the suit-to-card lesson survive a retry', () {
    final market = catalog.puzzles[9];
    expect((market.size.columns, market.size.rows), (8, 8));
    final deal = ElementDeal(catalog.puzzles[4]);
    expect((deal.size.columns, deal.size.rows), (8, 8));
    for (final (step, rank) in [2, 2, 3].indexed) {
      final trace = deal.lesson!;
      final endpoint = trace.last;
      expect(deal.inspect(trace)?.kind, ElementMove.make);
      final suit = deal.board[trace.first], before = Map.of(deal.progress);
      expect(deal.board[endpoint], ElementTile.blank);
      expect(trace.length, rank + 1);
      expect(deal.inspect(trace.take(rank).toList())?.kind, ElementMove.trace);
      expect(deal.inspect(trace.reversed.toList()), isNull);
      final scores = suit == ElementTile.cup;
      expect(deal.gains(deal.inspect(trace)!), scores ? rank : 0);
      expect(deal.play(trace), isTrue);
      expect(deal.progress, {
        ...before,
        if (scores) suit: (before[suit] ?? 0) + rank,
      });
      final landing = step == 0 ? deal.size.parseCell('B4') : endpoint;
      expect(deal.formedAt, landing);
      expect(deal.fallRows[landing], step == 0 ? 1 : 0);
      expect(deal.board[landing].rank, rank);
      expect(deal.board[landing].cardSuit, suit);
      if (step == 1) continue;
      expect(deal.lesson, [landing]);
      final tap = deal.inspect([landing])!;
      expect(tap.kind, ElementMove.tap);
      final diagonal = rank == 3;
      final targets = [
        for (final dx in [-1, 0, 1])
          for (final dy in [-1, 0, 1])
            if (diagonal
                ? dx.abs() == 1 && dy.abs() == 1
                : dx.abs() + dy.abs() == 1)
              deal.size.cellAt(
                deal.size.columnOf(landing) + dx,
                deal.size.rowOf(landing) + dy,
              )!,
      ];
      expect(tap.firstImpact, containsAll(targets));
      expect(targets.where((i) => deal.board[i].pip), hasLength(3));
      expect(tap.resolutions, hasLength(diagonal ? 2 : 1));
      if (diagonal) {
        final at = deal.size.parseCell,
            refill = tap.resolutions[1].refillBefore!;
        expect(deal.board[at('E3')], ElementTile.sword2);
        expect(refill.armed, [at('E4')]);
        expect(refill.falls[at('E4')], 1);
        expect(refill.board[at('E4')], ElementTile.sword2);
        expect(tap.resolutions.last.origin, at('E4'));
        expect(
          tap.resolutions.last.disappearing,
          containsAll(['D4', 'F4', 'E3', 'E5'].map(at)),
        );
        expect(refill.board[at('E3')], ElementTile.coin);
        expect(refill.board[at('E5')], ElementTile.cup);
        expect(refill.board[at('F4')], ElementTile.cup);
        final cups = deal.progress[ElementTile.cup] ?? 0;
        final coins = deal.progress[ElementTile.coin] ?? 0;
        final retry = ElementDeal(deal.puzzle);
        while (retry.moves < deal.moves) {
          retry.play(retry.lesson!);
        }
        deal.inspect([landing]);
        expect(retry.play([landing]), isTrue);
        expect(deal.play([landing]), isTrue);
        expect(deal.progress[ElementTile.cup], cups + 3);
        expect(deal.progress[ElementTile.coin], coins + 3);
        expect(deal.moves, retry.moves);
        expect(deal.board, retry.board);
        expect(deal.progress, retry.progress);
        expect(deal.arrivals, retry.arrivals);
        continue;
      }
      final blank = deal.size.parseCell('C4');
      expect(deal.board[blank], ElementTile.blank);
      expect(tap.resolutions.single.absorbed, {blank: ElementTile.sword});
      final moves = deal.moves;
      expect(deal.play([landing]), isTrue);
      expect(deal.board[blank], ElementTile.sword);
      expect(deal.moves, moves + 1);
    }
    expect(ElementDeal(deal.puzzle).board, deal.level.opening);
  });
  test('only a terminal blank accepts two to four matching pips', () {
    final d = ElementDeal(catalog.puzzles[22]);
    final row = [for (var x = 0; x < 6; x++) d.size.cellAt(x, 4)!];
    for (final i in row) {
      d.board[i] = ElementTile.cup;
    }
    d.board[row.last] = ElementTile.blank;
    expect(d.inspect(row), isNull);
    expect(d.inspect(row.sublist(1))?.kind, ElementMove.make);
    expect(d.inspect(row.sublist(4)), isNull);
    d.board[row[2]] = ElementTile.sword;
    expect(d.inspect(row.sublist(1)), isNull);
    d.board[row[4]] = ElementTile.blank;
    expect(d.inspect(row.sublist(4)), isNull);
    expect(d.inspect(row.sublist(3)), isNull);
  });

  test('wide and tall Swords rectangles work from corners or sides', () {
    final deal = ElementDeal(catalog.puzzles.first);
    final cell = deal.size.parseCell;
    for (final route in ['A1 E1 E3 A3 A1', 'B1 B6 D6 D1 B1']) {
      final corners = route.split(' ').map(cell).toList();
      deal.board.fillRange(0, deal.board.length, ElementTile.coin);
      for (final i in corners) {
        deal.board[i] = ElementTile.sword;
      }
      final area = deal.inspect(corners)!;
      expect(area.kind, ElementMove.rectangle);
      expect(area.cells, {
        for (var i = 0; i < deal.board.length; i++)
          if (deal.size.coversCell(corners, i)) i,
      });
      expect(deal.inspect(corners.reversed.toList())?.cells, area.cells);
      deal.board[corners[1]] = ElementTile.cup;
      expect(deal.inspect(corners), isNull);
    }
    final perimeter = 'B1 C1 D1 E1 E2 E3 D3 C3 B3 A3 A2 A1 B1'
        .split(' ')
        .map(cell)
        .toList();
    for (final i in 'A1 E1 E3 A3'.split(' ').map(cell)) {
      deal.board[i] = ElementTile.sword;
    }
    expect(deal.inspect(perimeter)?.cells, hasLength(15));
  });

  test('numbered footprints and a diamond affect the right cells', () {
    final d = ElementDeal(catalog.puzzles[22]), s = d.size;
    for (var i = 0; i < d.board.length; i++) {
      if (!d.puzzle.masked.contains(i)) d.board[i] = ElementTile.cup;
    }
    final c = s.parseCell('D4');
    for (final (tile, expected) in [
      (ElementTile.cup2, ['D3', 'E4', 'D5', 'C4']),
      (ElementTile.cup3, ['C3', 'E3', 'C5', 'E5']),
      (ElementTile.cup4, ['D3', 'E4', 'D5', 'C4', 'F4', 'B4']),
    ]) {
      d.board[c] = tile;
      expect(d.inspect([c])!.cells, expected.map(s.parseCell).toSet());
    }
    d.board[c] = ElementTile.salt;
    final corners = 'D3 E4 D5 C4 D3'.split(' ').map(s.parseCell).toList();
    final distant = s.parseCell('A1');
    final other = s.parseCell('A2');
    d.board[distant] = ElementTile.cup;
    d.board[other] = ElementTile.sword;
    final action = d.inspect(corners)!;
    expect(action.kind, ElementMove.diamond);
    expect(action.cells, contains(c));
    expect(action.cells, isNot(contains(other)));
    expect(action.cells, isNot(contains(distant)));
  });
  test(
    'every eligible level resolves each effect on its own settled board',
    () {
      for (final puzzle in catalog.puzzles) {
        final deal = ElementDeal(puzzle);
        while (deal.lesson != null) {
          expect(deal.play(deal.lesson!), isTrue);
        }
        if (deal.level.maxRank < 2) continue;
        for (var i = 0; i < deal.board.length; i++) {
          if (!puzzle.masked.contains(i) && deal.wallStrengthAt(i) == 0) {
            deal.board[i] = ElementTile.wand;
          }
        }
        final first = deal.board.indexed
            .firstWhere(
              (cell) =>
                  cell.$2.pip &&
                  deal.size.neighbours(cell.$1).any((n) => deal.board[n].pip),
            )
            .$1;
        final neighbor = deal.size
            .neighbours(first)
            .firstWhere((i) => deal.board[i].pip);
        deal.board[first] = ElementTile.wand2;
        deal.board[neighbor] = ElementTile.coin2;
        final tap = deal.inspect([first])!;
        expect(tap.resolutions.first.origin, first);
        expect(
          tap.resolutions[1].refillBefore!.board[tap.resolutions[1].origin!],
          ElementTile.coin2,
        );
        deal.board[first] = deal.board[neighbor] = ElementTile.wand;
        for (final diamond in [false, if (puzzle.allowsDiamonds) true]) {
          final outline = deal.outlines.firstWhere(
            (o) =>
                o.diamond == diamond &&
                o.inside.isNotEmpty &&
                o.area.every(
                  (i) => o.inside.contains(i) || deal.wallStrengthAt(i) == 0,
                ) &&
                o.inside.any((i) => deal.board[i].pip),
          );
          final source = outline.inside.firstWhere((i) => deal.board[i].pip);
          for (final cell in outline.path) {
            deal.board[cell] = ElementTile.cup;
          }
          deal.board[source] = ElementTile.coin2;
          final shape = deal.inspect(outline.path)!;
          expect(shape.resolutions.first.origin, isNull);
          final shot = shape.resolutions[1];
          final refill = shot.refillBefore!;
          final landing = shot.origin!;
          expect(refill.armed.first, landing);
          expect(refill.board[landing].numbered, isTrue);
          for (final (i, stage) in shape.resolutions.indexed) {
            expect(stage.refillBefore == null, i == 0, reason: puzzle.id);
          }
          deal.board[source] = ElementTile.cup;
        }
      }
    },
  );

  test('006 offers the practice square and an independent first move', () {
    final puzzle = catalog.puzzles[5];
    final deal = ElementDeal(puzzle);
    expect(deal.level.guide, isEmpty);
    final square = 'E1 H1 H4 E4 E1'
        .split(' ')
        .map(puzzle.size.parseCell)
        .toList();
    expect(
      deal.inspect(square)!.resolutions[1].origin,
      puzzle.size.parseCell('F4'),
    );
    expect(deal.play(square), isTrue);
    final fresh = ElementDeal(puzzle);
    final trace = fresh.options().firstWhere(
      (move) => move.kind == ElementMove.trace,
    );
    expect(fresh.play(trace.path), isTrue);
  });

  test('both guided squares fire a card beyond their outline', () {
    for (final (id, step, kind, span, source, tile, targets) in [
      ('005', 6, ElementMove.rectangle, 3, 'B3', ElementTile.cup2, ['B4']),
      ('005', 7, ElementMove.rectangle, 4, 'D7', ElementTile.sword3, ['E7']),
    ]) {
      final puzzle = catalog.puzzles.firstWhere((p) => p.id == id);
      final deal = ElementDeal(puzzle), at = puzzle.size.parseCell;
      for (var i = 0; i < step; i++) {
        expect(deal.play(deal.lesson!), isTrue);
      }
      final path = deal.lesson!, card = at(source);
      expect(deal.board[card], tile);
      if (tile == ElementTile.cup2) expect(deal.formedAt, card);
      expect(deal.play([card]), isFalse);
      final shape = deal.inspect(path)!;
      expect(shape.kind, kind);
      expect(deal.size.rowOf(path[2]) - deal.size.rowOf(path.first) + 1, span);
      final shot = shape.resolutions[1];
      expect(shot.refillBefore!.armed, [shot.origin]);
      final landing = shot.origin!;
      expect(shot.refillBefore!.board[landing], tile);
      expect(
        landing - shot.refillBefore!.falls[landing]! * deal.size.columns,
        card,
      );
      if (tile == ElementTile.cup2) {
        expect(shot.refillBefore!.board[at('B2')], ElementTile.sword);
        expect(shot.footprint, {'B2', 'A3', 'C3', 'B4'}.map(at).toSet());
      } else {
        expect(shot.footprint, {'C7', 'E7'}.map(at).toSet());
      }
      for (final cell in targets.map(at)) {
        expect(shape.resolutions.first.disappearing, isNot(contains(cell)));
        expect(shot.disappearing, contains(cell));
      }
      expect(deal.play(path), isTrue);
      expect(deal.moves, step + 1);
      expect(shot.disappearing, contains(landing));
    }
  });
  test(
    '016 teaches Purification and cascades, then deals practice diamonds',
    () {
      final deal = ElementDeal(catalog.puzzles[15]), at = deal.size.parseCell;
      for (final (suit, span) in [
        (ElementTile.cup, 3),
        (ElementTile.wand, 5),
      ]) {
        final path = deal.lesson!, shape = deal.inspect(path)!;
        expect(shape.kind, ElementMove.diamond);
        expect(deal.board[path.first], suit);
        expect(
          deal.size.rowOf(path[2]) - deal.size.rowOf(path.first) + 1,
          span,
        );
        expect(shape.resolutions.single.origin, isNull);
        expect(shape.resolutions.single.absorbed, {
          if (suit == ElementTile.wand) at('D6'): ElementTile.wand2,
        });
        final tips = path.take(4).toList();
        expect(shape.cells, {
          for (var i = 0; i < deal.board.length; i++)
            if (deal.board[i].grain ||
                deal.board[i].pip && deal.size.coversDiamond(tips, i))
              i,
        });
        if (suit == ElementTile.cup) {
          expect(
            shape.firstImpact,
            'C1 D2 C3 B2 C2 A1 G1'.split(' ').map(at).toSet(),
          );
          expect(deal.gains(shape), 3);
        }
        expect(deal.play(path), isTrue);
        expect(
          deal.board,
          containsAll([ElementTile.sword3, ElementTile.sword2]),
        );
        if (suit == ElementTile.cup) expect(deal.progress[ElementTile.salt], 3);
        if (suit == ElementTile.wand) {
          expect(deal.board[at('D6')], ElementTile.wand2);
        }
      }
      final path = deal.lesson!, cascade = deal.inspect(path)!;
      expect(cascade.kind, ElementMove.diamond);
      expect(deal.board[path.first], ElementTile.sword);
      expect(deal.board[at('F3')], ElementTile.sword3);
      expect(deal.board[at('G6')], ElementTile.sword2);
      expect(cascade.resolutions.first.absorbed, {
        at('E4'): ElementTile.sword2,
      });
      final three = cascade.resolutions[1];
      expect(three.refillBefore!.armed, [at('F5')]);
      expect(three.origin, at('F5'));
      expect(three.targets, containsAll([at('G6'), at('E6')]));
      expect(cascade.resolutions[2].refillBefore!.armed, [at('E6'), at('G6')]);
      expect(cascade.resolutions[2].origin, at('E6'));
      expect(cascade.resolutions[3].origin, at('G6'));
      expect(deal.play(path), isTrue);
      expect(deal.lesson, isNull);
      expect(deal.moves, 3);
      for (final (route, suit, refilled) in [
        ('B4 C5 B6 A5 B4', ElementTile.wand, false),
        ('D1 F3 D5 B3 D1', ElementTile.cup, true),
        ('B1 C2 B3 A2 B1', ElementTile.cup, true),
      ]) {
        final practice = route.split(' ').map(at).toList();
        expect(deal.inspect(practice)!.kind, ElementMove.diamond);
        expect(deal.board[practice.first], suit);
        expect(
          practice
              .take(4)
              .any((tip) => (deal.fallRows[tip] ?? 0) > deal.size.rowOf(tip)),
          refilled,
        );
        expect(deal.play(practice), isTrue);
      }
    },
  );

  test('a rectangle queues edge and interior cards ahead of a card hit by its first blast', () {
    final d = ElementDeal(catalog.puzzles[21]), at = d.size.parseCell;
    d.board.fillRange(0, d.board.length, ElementTile.coin);
    d.board[at('C3')] = ElementTile.sword2;
    d.board[at('D2')] = ElementTile.cup3;
    d.board[at('C1')] = ElementTile.wand2;
    d.board[at('A6')] = ElementTile.coin2;
    d.board[at('D3')] = ElementTile.semi;
    d.board[at('D4')] = ElementTile.fool;
    final path = 'B2 E2 E5 B5 B2'.split(' ').map(at).toList();
    final stroke = d.inspect(path)!;
    expect(stroke.resolutions.map((r) => r.origin), [
      null,
      at('D3'),
      at('C5'),
      at('C6'),
    ]);
    expect(stroke.resolutions[1].refillBefore!.armed, [at('D3'), at('C5')]);
    expect(
      stroke.resolutions[2].refillBefore!.board[at('C5')],
      ElementTile.sword2,
    );
    expect(
      stroke.resolutions[3].refillBefore!.board[at('C6')],
      ElementTile.wand2,
    );
    expect(stroke.cells, isNot(contains(at('A6'))));
    expect(stroke.cells, isNot(contains(at('D4'))));
    final preview = d.gains(stroke);
    expect(d.play(path), isTrue);
    expect(d.moves, 1);
    expect(scoredGoals(d), preview);
    expect(survivingCards(d), contains(ElementTile.coin2));
    expect(d.board, contains(ElementTile.fool));
  });

  test('a diamond leaves distant matching pips and cards untouched', () {
    final d = ElementDeal(catalog.puzzles[21]), at = d.size.parseCell;
    d.board.fillRange(0, d.board.length, ElementTile.wand);
    final path = 'D1 F3 D5 B3 D1'.split(' ').map(at).toList();
    for (final i in path) {
      d.board[i] = ElementTile.coin;
    }
    d.board[at('C2')] = ElementTile.sword2;
    d.board[at('D3')] = ElementTile.cup3;
    d.board[at('G1')] = ElementTile.coin2;
    d.board[at('G6')] = ElementTile.coin;
    d.board[at('D4')] = ElementTile.salt;
    final stroke = d.inspect(path)!;
    expect(stroke.resolutions[1].origin, at('C4'));
    expect(stroke.resolutions[1].refillBefore!.armed, [at('C4'), at('D5')]);
    expect(stroke.resolutions[2].origin, at('D5'));
    expect(
      stroke.resolutions[2].refillBefore!.board[at('D5')],
      ElementTile.cup3,
    );
    expect(stroke.cells, isNot(contains(at('G6'))));
    expect(stroke.cells, isNot(contains(at('G1'))));
    expect(stroke.cells, isNot(contains(at('B4'))));
    expect(d.play(path), isTrue);
    expect(d.moves, 1);
    expect(survivingCards(d), [ElementTile.coin2]);
  });

  test('a cascade fires each card once and overlapping blasts damage Salt per card', () {
    final d = ElementDeal(catalog.puzzles[21]), at = d.size.parseCell;
    for (var i = 0; i < d.board.length; i++) {
      d.board[i] = ElementTile.cup;
    }
    for (final label in ['C3', 'D3', 'C4']) {
      d.board[at(label)] = ElementTile.sword2;
    }
    final grain = at('D4');
    d.board[grain] = ElementTile.semi;
    final stroke = d.inspect([at('C3')])!;
    expect(stroke.resolutions.map((r) => r.origin), ['C3', 'D3', 'C4'].map(at));
    expect(stroke.resolutions[2].refillBefore!.board[grain].hits, 1);
    expect(stroke.resolutions.last.disappearing, contains(grain));
    final preview = d.gains(stroke);
    expect(d.play(stroke.path), isTrue);
    expect(d.moves, 1);
    expect(d.progress[ElementTile.salt], 1);
    expect(scoredGoals(d), preview);
    expect(survivingCards(d), isEmpty);
  });
  test('each enclosure and each card footprint removes one Salt stage', () {
    for (final form in [
      ElementTile.salt,
      ElementTile.semi,
      ElementTile.crystal,
    ]) {
      for (final (route, card) in [
        ('E3 G3 G5 E5 E3', null),
        ('F3 G4 F5 E4 F3', null),
        ('F3', ElementTile.coin2),
        ('E3', ElementTile.wand3),
        ('F2', ElementTile.sword4),
      ]) {
        final d = ElementDeal(catalog.puzzles[22]), at = d.size.parseCell;
        while (d.lesson != null) {
          expect(d.play(d.lesson!), isTrue);
        }
        final path = route.split(' ').map(at).toList();
        for (var i = 0; i < d.board.length; i++) {
          if (!d.puzzle.masked.contains(i)) d.board[i] = ElementTile.cup;
        }
        if (card != null) d.board[path.first] = card;
        d.board[at('F4')] = form;
        final before = d.progress[ElementTile.salt] ?? 0;
        final shot = d.inspect(path)!;
        expect(shot.resolutions.single.targets, contains(at('F4')));
        expect(
          shot.resolutions.single.disappearing.contains(at('F4')),
          form.hits == 1,
        );
        expect(d.play(path), isTrue);
        expect(
          (d.progress[ElementTile.salt] ?? 0) - before,
          form.hits == 1 ? 1 : 0,
        );
        if (form.hits > 1) {
          final damaged = d.board.singleWhere(
            (t) => t == ElementTile.chipped || t == ElementTile.fractured,
          );
          expect(damaged.hits, form.hits - 1);
        }
      }
    }
  });

  test('Salt corners match across stages and hit each grain in reach once', () {
    for (final (route, diamond) in [
      ('B2 E2 E4 B4 B2', false),
      ('D1 F3 D5 B3 D1', true),
    ]) {
      final d = ElementDeal(catalog.puzzles[21]), at = d.size.parseCell;
      d.board.fillRange(0, d.board.length, ElementTile.wand);
      final path = route.split(' ').map(at).toList();
      final edge = at(diamond ? 'E2' : 'C2'),
          inside = at('D3'),
          outside = at('G6');
      for (final (i, tile) in [
        ElementTile.crystal,
        ElementTile.fractured,
        ElementTile.semi,
        ElementTile.salt,
      ].indexed) {
        d.board[path[i]] = tile;
      }
      d.board[edge] = ElementTile.chipped;
      d.board[inside] = ElementTile.salt;
      d.board[outside] = ElementTile.salt;
      final action = d.inspect(path.reversed.toList())!;
      expect(
        action.kind,
        diamond ? ElementMove.diamond : ElementMove.rectangle,
      );
      expect(
        d.options().any(
          (m) => m.kind == action.kind && m.cells.containsAll(path),
        ),
        isTrue,
      );
      expect(action.cells, containsAll({...path, edge, inside}));
      expect(action.cells.contains(outside), diamond);
      expect(action.cells.contains(at('C3')), isTrue);
      final clears = {path[1], path[3], inside, if (diamond) outside};
      expect(
        action.resolutions.single.disappearing
            .where((i) => d.board[i].grain)
            .toSet(),
        clears,
      );
      expect(d.gains(action), clears.length);
      d.board[path[0]] = ElementTile.wand;
      expect(d.inspect(path), isNull);
      d.board[path[0]] = ElementTile.crystal;
      expect(d.play(path), isTrue);
      expect(d.progress[ElementTile.salt], clears.length);
      expect(d.board.where((t) => t == ElementTile.chipped), hasLength(1));
      expect(d.board.where((t) => t == ElementTile.fractured), hasLength(2));
    }
  });

  test('Salt shapes respect water and only arm cards within their outline', () {
    for (final route in ['C4 E4 E5 C5 C4', 'E1 G3 E5 C3 E1']) {
      final data = jsonDecode(File(PuzzleCatalog.assetPath).readAsStringSync());
      data['diamondFrom'] = '011';
      final d = ElementDeal(PuzzleCatalog.parse(jsonEncode(data)).puzzles[10]);
      final path = route.split(' ').map(d.size.parseCell).toList();
      for (final cell in path) {
        d.board[cell] = ElementTile.salt;
      }
      expect(d.inspect(path), isNull);
    }
    for (final route in ['B2 F2 F5 B5 B2', 'D1 F3 D5 B3 D1']) {
      final d = ElementDeal(catalog.puzzles[21]), at = d.size.parseCell;
      d.board.fillRange(0, d.board.length, ElementTile.wand);
      final path = route.split(' ').map(at).toList();
      for (final cell in path) {
        d.board[cell] = ElementTile.semi;
      }
      d.board[at('D3')] = ElementTile.cup3;
      d.board[at('G6')] = ElementTile.coin2;
      final shot = d.inspect(path)!;
      expect(shot.resolutions, hasLength(2));
      expect(shot.resolutions.first.targets, contains(at('D3')));
      expect(shot.resolutions.first.targets, isNot(contains(at('G6'))));
      final blast = shot.resolutions.last;
      expect(blast.refillBefore!.board[blast.origin!], ElementTile.cup3);
      expect(d.play(path), isTrue);
    }
  });

  test(
    'touching several grains shares one hit around bends but never diagonally',
    () {
      final d = ElementDeal(catalog.puzzles[21]), at = d.size.parseCell;
      d.board.fillRange(0, d.board.length, ElementTile.wand);
      for (final cell in ['B6', 'C6', 'D6', 'D5', 'E5', 'F4', 'G6', 'A5']) {
        d.board[at(cell)] = ElementTile.crystal;
      }
      d.board[at('E5')] = ElementTile.semi;
      d.board[at('D5')] = ElementTile.salt;
      final stroke = d.inspect([at('B6'), at('C6')])!;
      expect(stroke.hasAreaEffect, isTrue);
      expect(
        stroke.firstImpact,
        ['B6', 'C6', 'D6', 'D5', 'E5'].map(at).toSet(),
      );
      expect(stroke.resolutions.single.disappearing, {at('D5')});
      expect(d.gains(stroke), 1);
      expect(d.play(stroke.path), isTrue);
      expect(d.progress[ElementTile.salt], 1);
      for (final cell in ['B6', 'C6', 'D6']) {
        expect(d.board[at(cell)], ElementTile.chipped);
      }
      expect(d.board[at('E5')], ElementTile.fractured);
      expect(d.board[at('F4')], ElementTile.crystal);
    },
  );

  test(
    'a rectangle reaching two grains also hits Salt beyond its edge once',
    () {
      final d = ElementDeal(catalog.puzzles[21]), at = d.size.parseCell;
      d.board.fillRange(0, d.board.length, ElementTile.wand);
      for (final cell in ['C3', 'D3', 'E3', 'F3', 'G3']) {
        d.board[at(cell)] = ElementTile.crystal;
      }
      final stroke = d.inspect('B2 D2 D4 B4 B2'.split(' ').map(at).toList())!;
      expect(stroke.firstImpact, contains(at('G3')));
      expect(d.play(stroke.path), isTrue);
      expect(d.board.where((t) => t == ElementTile.chipped), hasLength(5));
    },
  );

  test('the Salt lesson follows one full crystal down to a scored grain', () {
    final d = ElementDeal(catalog.puzzles[10]), at = d.size.parseCell;
    for (final (turn, expected) in [
      ElementTile.salt,
      ElementTile.settling,
      ElementTile.semi,
      ElementTile.forming,
      ElementTile.crystal,
      ElementTile.chipped,
      ElementTile.fractured,
    ].indexed) {
      expect(d.board[at('F4')], expected);
      final stroke = d.inspect(d.lesson!)!;
      expect(
        stroke.kind,
        [
          ElementMove.trace,
          ElementMove.trace,
          ElementMove.trace,
          ElementMove.tap,
          ElementMove.trace,
          ElementMove.tap,
          ElementMove.rectangle,
        ][turn],
      );
      if (stroke.isShape) {
        expect(d.board[at('E3')], ElementTile.wand);
        expect(d.board[at('E4')], ElementTile.blank);
        expect(stroke.resolutions.single.absorbed, {
          at('E4'): ElementTile.wand2,
        });
        expect(stroke.firstImpact, contains(at('E4')));
      }
      final gain = d.gains(stroke);
      final previous = d.progress[ElementTile.salt] ?? 0;
      final before = scoredGoals(d);
      expect(d.play(stroke.path), isTrue);
      expect(scoredGoals(d) - before, gain);
      expect(
        (d.progress[ElementTile.salt] ?? 0) - previous,
        [2, 0, 0, 3, 0, 0, 5][turn],
      );
    }
    expect(d.board[at('E5')], ElementTile.wand2);
    expect(d.progress[ElementTile.two], 2);
    expect(d.lesson, isNull);
    expect(d.progress[ElementTile.salt], 10);
    expect(d.inspect('G4 H5 G6 F5 G4'.split(' ').map(at).toList()), isNull);
    expect(d.won, isFalse);
  });

  test(
    'the Crossing pauses Salt refills while the guide leaves surplus grains',
    () {
      final deal = ElementDeal(catalog.puzzles[10]);
      while (deal.lesson != null) {
        expect(deal.play(deal.lesson!), isTrue);
      }
      final at = deal.size.parseCell;
      final ordinary = ['A2', 'A3'].map(at).toList();
      expect(deal.board[ordinary.first].pip, isTrue);
      expect(deal.play(ordinary), isTrue);

      expect(deal.board.where((tile) => tile.grain), hasLength(11));
      expect(deal.level.saltStock, 4);
    },
  );

  test(
    'an ordinary suit trace refills a fresh Salt pair with room in stock',
    () {
      final deal = ElementDeal(
        catalog.puzzles.singleWhere((p) => p.id == '033'),
      );
      final at = deal.size.parseCell;
      final ordinary = [at('B2'), at('B1')];
      expect(deal.board[ordinary.first].pip, isTrue);
      expect(deal.play(ordinary), isTrue);
      final freshPair = [at('B2'), at('B1')];
      expect(
        freshPair.map((cell) => deal.board[cell]),
        everyElement(ElementTile.salt),
      );
      final collected = deal.progress[ElementTile.salt] ?? 0;
      expect(deal.play(freshPair), isTrue);
      expect(deal.progress[ElementTile.salt], collected + 2);
    },
  );

  test('Salt traces mix stages and cannot fill a blank or join a pip', () {
    for (final puzzle in catalog.puzzles.skip(20)) {
      final d = ElementDeal(puzzle);
      while (d.lesson != null) {
        expect(d.play(d.lesson!), isTrue);
      }
      d.progress.clear();
      for (var i = 0; i < d.board.length; i++) {
        if (!puzzle.masked.contains(i) && d.wallStrengthAt(i) == 0) {
          d.board[i] = ElementTile.wand;
        }
      }
      final size = d.size;
      final first = d.board.indexed.firstWhere((entry) {
        final cell = entry.$1;
        return size.rowOf(cell) > 0 &&
            size.columnOf(cell) + 3 < size.columns &&
            [
              cell,
              cell + 1,
              cell + 2,
              cell + 3,
              cell - size.columns,
              cell + 1 - size.columns,
            ].every((i) => d.board[i].pip);
      }).$1;
      final path = [first, first + 1, first + 2];
      d.board[path[0]] = ElementTile.salt;
      d.board[path[1]] = ElementTile.semi;
      d.board[path[2]] = ElementTile.crystal;
      d.board[first + 3] = ElementTile.blank;
      d.board[first - size.columns] = ElementTile.wand;
      expect(d.inspect([path.first]), isNull);
      expect(d.inspect([path.first, first + 1 - size.columns]), isNull);
      expect(d.inspect([...path, first + 3]), isNull);
      expect(d.inspect([first - size.columns, path.first]), isNull);
      expect(d.cardDestinations(path), isEmpty);
      expect(
        d.options().any((a) => a.path.join(',') == path.join(',')),
        isTrue,
      );
      final credit = d.level.goals.containsKey(ElementTile.salt) ? 1 : 0;
      expect(d.gains(d.inspect(path)!), credit);
      expect(d.play(path.reversed.toList()), isTrue);
      expect(d.progress[ElementTile.salt] ?? 0, credit);
      expect(d.board[path[1]], ElementTile.fractured);
      expect(d.board[path[2]], ElementTile.chipped);
    }
  });

  test('older openings deal their pre-crystallised Salt fresh', () {
    final data = jsonDecode(
      File('assets/puzzles/elements.json').readAsStringSync(),
    );
    final level = data['puzzles'][20];
    level['board'][2] = 'W.CbcdCC';
    level['board'][3] = 'SOeOfggW';
    final d = ElementDeal(PuzzleCatalog.parse(jsonEncode(data)).puzzles[20]);
    expect(d.board.where((t) => t.grain), everyElement(ElementTile.salt));
  });

  test('repeating one Salt corridor falls short on the Broken Road', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '017');
    for (var left = 0; left < puzzle.size.columns - 1; left++) {
      final deal = ElementDeal(puzzle);
      while (!deal.finished) {
        final local = deal.options(traceDepth: 4).where((stroke) {
          return stroke.path.every((cell) {
            final column = deal.size.columnOf(cell);
            return column == left || column == left + 1;
          });
        }).toList()..sort((a, b) => deal.gains(b).compareTo(deal.gains(a)));
        if (local.isEmpty) break;
        expect(deal.play(local.first.path), isTrue);
      }
      expect(deal.moves, greaterThan(0), reason: 'columns starting at $left');
      expect(
        deal.progress[ElementTile.salt] ?? 0,
        lessThan(deal.level.goals[ElementTile.salt]!),
        reason: 'columns starting at $left',
      );
    }
  });

  test('staged boards keep an element budget across the deal', () {
    for (final puzzle in catalog.puzzles.where(
      (p) => p.elements!.stagedRefills,
    )) {
      for (final entry in elementReplays[puzzle.id]!.entries) {
        final deal = ElementDeal(puzzle);
        final supplied = {
          for (final element in ElementLevel.stagedElements)
            element: deal.board.where((tile) => tile.goalKey == element).length,
        };
        void checkStock(List<ElementTile> board, Map<int, int> falls) {
          if (puzzle.id == '017') {
            expect(board.where((tile) => tile.grain), hasLength(lessThan(5)));
          }
          for (final arrival in falls.entries) {
            final goal = board[arrival.key].goalKey;
            if (arrival.value > puzzle.size.rowOf(arrival.key) &&
                supplied.containsKey(goal)) {
              supplied.update(goal, (count) => count + 1);
            }
          }
        }

        for (final move in entry.value.split(';')) {
          final path = move.split(' ').map(puzzle.size.parseCell).toList();
          for (final wave in deal.inspect(path)!.resolutions) {
            if (wave.refillBefore case final refill?) {
              checkStock(refill.board, refill.falls);
            }
          }
          expect(deal.play(path), isTrue);
          checkStock(deal.board, deal.fallRows);
        }
        for (final amount in supplied.entries) {
          final minimum = deal.won ? deal.level.goals[amount.key] ?? 0 : 0;
          expect(
            amount.value,
            inInclusiveRange(minimum, ElementLevel.stagedSupplyLimit),
            reason: '${puzzle.id} ${entry.key} ${amount.key.name}',
          );
        }
      }
    }
  });

  test('crowded element boards keep individual quotas small', () {
    for (final puzzle in catalog.puzzles) {
      final goals = puzzle.elements!.goals;
      if (goals.length < 3) continue;
      if (goals.length == 3 && !goals.containsKey(ElementTile.salt)) continue;
      final cap = goals.length >= 4 ? 10 : 13;
      expect(
        goals.values,
        everyElement(lessThanOrEqualTo(cap)),
        reason: puzzle.id,
      );
    }
  });

  test('ordinary refills stop supplying completed Salt and Sulfur goals', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '140');
    final deal = ElementDeal(puzzle);
    for (final goal in [ElementTile.salt, ElementTile.sulfur]) {
      deal.progress[goal] = deal.level.goals[goal]!;
    }
    for (var turn = 0; turn < 5; turn++) {
      final path = <int>[];
      for (final (i, tile) in deal.board.indexed) {
        if (tile == ElementTile.water) continue;
        deal.board[i] = ElementTile.cup;
        if (deal.size.rowOf(i) == 2) path.add(i);
      }
      expect(deal.play(path), isTrue);
      expect(deal.board.any((tile) => tile.grain || tile.isSulfur), isFalse);
    }
  });

  test('drops use their authored Salt stages and unlocked suited cards', () {
    for (final puzzle in catalog.puzzles) {
      final opening = ElementDeal(puzzle);
      expect(
        opening.board.where((t) => t.grain),
        everyElement(ElementTile.salt),
      );
      if (!opening.level.stagedRefills) {
        expect(opening.board.any((t) => t.numbered), opening.level.maxRank > 0);
      }
      final saltStages = <ElementTile>{};
      var droppedCard = false;
      void checkDrop(List<ElementTile> board, Map<int, int> falls) {
        for (final entry in falls.entries) {
          if (entry.value <= puzzle.size.rowOf(entry.key)) continue;
          final tile = board[entry.key];
          if (tile.grain) {
            saltStages.add(tile);
            if (!opening.level.stagedRefills) expect(tile, ElementTile.salt);
          }
          if (tile.numbered) {
            droppedCard = true;
            expect(tile.rank, inInclusiveRange(2, opening.level.maxRank));
            expect(tile.cardSuit?.pip, isTrue);
            expect(
              opening.level.goals.containsKey(tile.goalKey),
              isFalse,
              reason: '${puzzle.id} dealt ${tile.name}',
            );
          }
        }
      }

      final routes = elementReplays[puzzle.id]!;
      for (final route in routes.values.toSet()) {
        final deal = ElementDeal(puzzle);
        for (final move in route.split(';')) {
          final path = move.split(' ').map(puzzle.size.parseCell).toList();
          for (final stage in deal.inspect(path)!.resolutions) {
            if (stage.refillBefore case final refill?) {
              checkDrop(refill.board, refill.falls);
            }
          }
          expect(deal.play(path), isTrue);
          checkDrop(deal.board, deal.fallRows);
        }
      }
      expect(
        saltStages.isNotEmpty,
        opening.level.saltEvery > 0,
        reason: puzzle.id,
      );
      if (opening.level.stagedRefills && opening.level.saltEvery > 0) {
        expect(saltStages, contains(ElementTile.salt), reason: puzzle.id);
        expect(
          saltStages.any((tile) => tile.hits > 1),
          isTrue,
          reason: puzzle.id,
        );
      }
      final eligibleRanks = Iterable<int>.generate(opening.level.maxRank + 1)
          .skip(2)
          .where(
            (rank) =>
                opening.level.goals.keys.every((goal) => goal.rank != rank),
          );
      expect(droppedCard, eligibleRanks.isNotEmpty, reason: puzzle.id);
    }
  });

  test(
    'the Fool lesson shuffles the full board and retry repeats the outcome',
    () {
      final d = ElementDeal(catalog.puzzles[20]), retry = ElementDeal(d.puzzle);
      final before = List.of(d.board);
      final tap = d.lesson!;
      expect(d.inspect(tap)!.kind, ElementMove.renew);
      expect(d.play(tap), true);
      expect(retry.play(tap), true);
      expect(d.arrivals, 1);
      expect(
        d.board,
        unorderedEquals([
          for (final tile in before)
            if (tile == ElementTile.fool) ElementTile.cup else tile.aged,
        ]),
      );
      for (final (text, kind, gain) in [
        ('A1 E1 E5 A5 A1', ElementMove.rectangle, 3),
        ('E2 G4 E6 C4 E2', ElementMove.diamond, 8),
        ('A4 B4 B5 A5 A4', ElementMove.rectangle, 0),
        ('F3 G4 F5 E4 F3', ElementMove.diamond, 8),
      ]) {
        final shape = d.inspect(
          text.split(' ').map(d.size.parseCell).toList(),
        )!;
        expect(shape.kind, kind);
        expect(d.gains(shape), gain);
      }
      expect(d.board, retry.board);
      expect(
        d.board.indexed.where((e) => e.$2 != before[e.$1]).length,
        greaterThan(d.board.length ~/ 2),
      );
      expect(d.board.where((t) => t.grain), everyElement(ElementTile.settling));
      expect(d.progress, isEmpty);
      expect(d.lesson, isNull);
      expect(ElementTile.salt.aged.aged, ElementTile.semi);
      expect(ElementTile.semi.aged.aged, ElementTile.crystal);
      expect(ElementTile.chipped.aged, ElementTile.chipped);
      expect(ElementTile.fractured.aged, ElementTile.fractured);
    },
  );
  test(
    'the free Fool rearranges the same stock and helps about half the time',
    () {
      final data =
          jsonDecode(File(PuzzleCatalog.assetPath).readAsStringSync()) as Map;
      final level = data['puzzles'][20] as Map;
      level['lesson'] = [];
      data['puzzles'] = [level];
      data['diamondFrom'] = '021';

      List<int> opportunities(ElementDeal d) {
        var squares = 0,
            diamonds = 0,
            smallSquares = 0,
            smallDiamonds = 0,
            bestGain = 0;
        for (final move in d.options(traceDepth: 2).where((m) => m.isShape)) {
          final gain = d.gains(move);
          if (gain > bestGain) bestGain = gain;
          final p = move.path;
          final width = d.size.columnOf(p[1]) - d.size.columnOf(p.first);
          if (move.kind == ElementMove.diamond) {
            diamonds++;
            if (width == 1) smallDiamonds++;
          } else if (width == d.size.rowOf(p[2]) - d.size.rowOf(p.first)) {
            squares++;
            if (width == 1) smallSquares++;
          }
        }
        return [smallSquares, smallDiamonds, squares, diamonds, bestGain];
      }

      var improved = 0;
      for (var seed = 1; seed <= 256; seed++) {
        level['seed'] = seed;
        final puzzle = PuzzleCatalog.parse(jsonEncode(data)).puzzles.single;
        final deal = ElementDeal(puzzle), base = ElementDeal(puzzle);
        final cap = deal.board.indexOf(ElementTile.fool);
        for (final (i, tile) in base.board.indexed) {
          base.board[i] = tile == ElementTile.fool
              ? ElementTile.values[seed % 4]
              : tile.aged;
        }
        expect(deal.play([cap]), isTrue);
        expect(deal.arrivals, 1);
        expect(deal.board, unorderedEquals(base.board), reason: 'seed $seed');
        expect(deal.board, isNot(base.board));
        final before = opportunities(base), after = opportunities(deal);
        for (var i = 0; i < before.length; i++) {
          expect(
            after[i],
            greaterThanOrEqualTo(before[i]),
            reason: 'seed $seed',
          );
        }
        if (after[0] + after[1] > before[0] + before[1]) improved++;
      }
      expect(improved, inInclusiveRange(110, 146));
    },
  );
}
