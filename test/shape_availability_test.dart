import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'campaign_targets.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  test('083 cannot finish a denied rectangle with incoming Mercury', () {
    final p = catalog.puzzles[82];
    const seed = 826025281;
    const pace = RefillPace.standard;
    final d = ElementDeal(
      pace.targets(p),
      refillSeed: seed,
      pace: pace,
      practicedShapes: true,
    );
    for (final path in ['G2 G1 F1 E1 E2', 'D1 D2 E2', 'E6 D6 D5 C5']) {
      expect(d.play(path.split(' ').map(d.size.parseCell).toList()), isTrue);
    }
    expect(d.shapeRoll.square, isFalse);
    expect(d.suppliedCells, isNotEmpty);
    expect(
      d.options().where(
        (m) =>
            m.kind == ElementMove.rectangle &&
            m.path.any(d.suppliedCells.contains),
      ),
      isEmpty,
    );
  });

  test('118 prevents incoming Sulfur from completing a denied diamond', () {
    final base = catalog.puzzles[117];
    final puzzle = base.withTargets(base.limit, {
      ...base.elements.goals,
      ElementTile.sulfur: 14,
    });
    const seed = 472;
    ElementDeal supply(bool complete) {
      final d = ElementDeal(puzzle, refillSeed: seed);
      d.moves = 29;
      d.shutters.clear();
      for (final goal in [
        ElementTile.mercury,
        ElementTile.shutter,
        ElementTile.salt,
        ElementTile.copperOre,
      ]) {
        d.progress[goal] = d.level.goals[goal]!;
      }
      final at = d.size.parseCell;
      for (final x in ['D2', 'F2', 'E3']) {
        d.board[at(x)] = ElementTile.sulfur;
      }
      for (final (i, xs) in [
        'A1 A5 E5',
        'F1 F4 E4',
        'G1 G7 E7',
        'H1 H8 E8',
      ].indexed) {
        for (final x in xs.split(' ')) {
          d.board[at(x)] = ElementTile.values[i];
        }
      }
      final stroke = ['B1', 'C1', 'D1', 'E1'].map(at).toList();
      for (final i in stroke) {
        d.board[i] = ElementTile.cup;
      }
      if (!complete) {
        d.board[at('E3')] = ElementTile.wand;
      }
      expect(d.play(stroke), isTrue);
      return d;
    }

    final control = supply(false);
    final d = supply(true);
    final corner = d.size.parseCell('E1');
    expect(control.board[corner].isSulfur, isTrue);
    expect(d.board[corner].isSulfur, isFalse);
    expect(d.shapeRoll.diamond, isFalse);
    expect(d.suppliedCells.any((i) => d.board[i].isSulfur), isTrue);
    expect(
      d.options().where(
        (m) =>
            m.kind == ElementMove.diamond &&
            m.path.any(d.suppliedCells.contains),
      ),
      isEmpty,
    );
    expect(d.forcedCards, isEmpty);
  });

  test('196 preserves the nugget square made by a split during a chain', () {
    final puzzle = catalog.puzzles[195];
    const seed = 1;
    final deal = ElementDeal(puzzle, refillSeed: seed);
    final at = deal.size.parseCell;
    deal.vines.remove(at('E7'));
    deal.facing.remove(at('F8'));
    for (final x in ['F7', 'F8', 'E8']) {
      deal.board[at(x)] = ElementTile.nugget;
    }
    for (final x in ['D7', 'D6']) {
      deal.board[at(x)] = ElementTile.cup2;
    }
    final action = deal.inspect([at('D6')])!;
    expect(action.cascades, isTrue);
    expect(deal.board[at('E7')], ElementTile.gold);
    expect(action.resolutions.last.absorbed[at('E7')], ElementTile.nugget);
    expect(deal.play(action.path), isTrue);
    expect(deal.shapeRoll.square, isFalse);
    final square = 'E7 F7 F8 E8 E7'.split(' ').map(at).toList();
    expect(square.any(deal.suppliedCells.contains), isFalse);
    expect(square.map((i) => deal.board[i]), everyElement(ElementTile.nugget));
    expect(deal.inspect(square)?.kind, ElementMove.rectangle);
  });

  ElementDeal afterGuide() {
    final deal = ElementDeal(catalog.puzzles.first);
    while (deal.lesson != null) {
      expect(deal.play(deal.lesson!), isTrue);
    }
    return deal;
  }

  test('a prepared square survives a clear that leaves its corners intact', () {
    final deal = afterGuide();
    final prepared = 'B5 D5 D6 B6 B5'
        .split(' ')
        .map(deal.size.parseCell)
        .toList();
    final corners = prepared.map((i) => deal.board[i]).toList();
    expect(deal.inspect(prepared)?.kind, ElementMove.rectangle);
    expect(
      deal.play('C2 E2 E3 C3 C2'.split(' ').map(deal.size.parseCell).toList()),
      isTrue,
    );
    expect(prepared.map((i) => deal.board[i]), corners);
    expect(deal.inspect(prepared)?.kind, ElementMove.rectangle);
  });

  PuzzleDefinition board(String id, {List<String>? rows, int rank = 0}) =>
      PuzzleDefinition.fromSavedBoard({
        'id': id,
        'scene': 'farBank',
        'textKey': 'gatedCrossing',
        'moves': 24,
        'board': rows ?? List.filled(5, 'WWWWW'),
        'goals': {'W': 60},
        'seed': 205,
        'foolArrival': 0,
        'maxRank': rank,
        'saltEvery': 0,
        'lesson': <String>[],
      }, allowsDiamonds: id.compareTo('016') >= 0);

  test(
    'a short trace sets up a square from settled pips after a free clear',
    () {
      final puzzle = board(
        '011',
        rows: ['OSWCO', 'WCOOS', 'WSOCW', 'CWOSS', 'CWCSS'],
      );
      final deal = ElementDeal(puzzle, refillSeed: 0);
      List<int> path(String text) =>
          text.split(' ').map(deal.size.parseCell).toList();
      expect(deal.play(path('D4 E4 E5 D5 D4')), isTrue);
      expect(
        deal.options().where((m) => m.kind == ElementMove.rectangle),
        isEmpty,
      );
      expect(deal.play(path('A4 A5')), isTrue);
      final next = path('A4 B4 B5 A5 A4');
      expect(next.any(deal.suppliedCells.contains), isFalse);
      expect(deal.inspect(next)?.kind, ElementMove.rectangle);
      expect(deal.play(next), isTrue);
    },
  );

  test('rescue and recovery accept the same three in forty diamond rolls', () {
    final base = catalog.puzzles[17];
    final puzzle = base.withTargets(base.limit, {ElementTile.sword: 20});
    final tips = 'F2 G3 F4 E3'.split(' ').map(puzzle.size.parseCell).toList();
    for (final turn in [1, 2, 3]) {
      var completed = 0;
      for (var bucket = 0; bucket < 2000; bucket++) {
        final deal = ElementDeal(puzzle, refillSeed: bucket << 8)..moves = turn;
        deal.scrolls.clear();
        final path = 'C5 C6 C7'.split(' ').map(puzzle.size.parseCell).toList();
        for (final i in path) {
          deal.board[i] = ElementTile.cup;
        }
        final trace = deal.inspect(path)!;
        deal.board.fillRange(0, deal.board.length, ElementTile.water);
        for (final tip in tips) {
          deal.board[tip] = ElementTile.sword;
        }
        deal.board[tips.first] = ElementTile.cup;
        deal.rescueRefill({tips.first}, trace);
        final rescued = deal.board[tips.first] == ElementTile.sword;
        deal.board[tips.first] = ElementTile.cup;
        deal.guideRefill(
          {tips.first},
          trace,
          helpRefill: true,
          practiceDiamonds: false,
        );
        expect(deal.board[tips.first] == ElementTile.sword, rescued);
        expect(rescued, ShapeRefillRoll(puzzle, bucket << 8, turn).diamond);
        if (rescued) completed++;
      }
      expect(completed, inInclusiveRange(120, 180));
    }
  });

  test('pace alone raises both independent rolls to five in forty', () {
    final p = board('016', rows: ['COWSC', 'CSOWS', 'WCOOW', 'SSWCW', 'OCSCW']);
    final deal = ElementDeal(p, refillSeed: 0)..moves = 12;
    expect(deal.play([0, 5]), isTrue);
    expect(deal.shapeRoll.chances, 5);
    expect(deal.strandedTurns, isEmpty);
  });

  test('random suit draws allow straight and bent traces', () {
    final puzzle = board('016');
    final path = 'A1 B1 B2 A2 A1'
        .split(' ')
        .map(puzzle.size.parseCell)
        .toList();
    final counts = List.filled(4, 0);
    final sizes = <int>{};
    final straight = <int>{};
    for (var seed = 0; seed < 4096; seed++) {
      final roll = ShapeRefillRoll(puzzle, seed, 1);
      if (roll.square || roll.diamond) continue;
      final deal = ElementDeal(puzzle, refillSeed: seed);
      expect(deal.play(path), isTrue);
      for (final i in deal.suppliedCells) {
        final suit = deal.board[i];
        if (suit.pip) counts[suit.index]++;
      }
      for (final action in deal.options(traceDepth: 5, includeShapes: false)) {
        if (action.kind != ElementMove.trace) continue;
        final cells = action.path;
        if (!cells.every((i) => deal.board[i].pip)) continue;
        if (cells.map(deal.size.rowOf).toSet().length == 1 ||
            cells.map(deal.size.columnOf).toSet().length == 1) {
          straight.add(cells.length);
        } else {
          sizes.add(cells.length);
        }
      }
    }
    expect(sizes, containsAll([4, 5]));
    expect(straight, containsAll([4, 5]));
    final total = counts.reduce((a, b) => a + b);
    for (final count in counts) {
      expect(count / total, closeTo(.25, .03));
    }
  });

  test('square and diamond rolls are independent on a full refill', () {
    final controlBoard = board('009');
    final early = board('010'), squares = board('011'), both = board('016');
    final path = 'A1 B1 B2 A2 A1'.split(' ').map(both.size.parseCell).toList();
    var squareCount = 0, diamondCount = 0, joint = 0;
    final seeds = Random(907);
    for (var i = 0; i < 100000; i++) {
      final seed = seeds.nextInt(1 << 32);
      final draw = ShapeRefillRoll(both, seed, 1);
      final square = draw.square, diamond = draw.diamond;
      if (square) squareCount++;
      if (diamond) diamondCount++;
      if (square && diamond) joint++;
      if (i >= 2000 && !(square && diamond)) continue;
      for (final puzzle in [early, squares, both]) {
        final deal = ElementDeal(puzzle, refillSeed: seed);
        expect(deal.play(path), isTrue);
        final makeSquare = square && puzzle != early;
        final makeDiamond = diamond && puzzle == both;
        final shapes = deal.options().where((move) => move.isShape);
        if (puzzle == early) {
          final roll = deal.shapeRoll;
          expect((roll.square, roll.diamond), (false, false));
          final control = ElementDeal(controlBoard, refillSeed: seed);
          expect(control.play(path), isTrue);
          expect(deal.board, control.board);
          continue;
        }
        expect(
          shapes.any((m) => m.kind == ElementMove.rectangle),
          makeSquare,
          reason: '${puzzle.id} $seed',
        );
        expect(
          shapes.any((m) => m.kind == ElementMove.diamond),
          makeDiamond,
          reason: '${puzzle.id} $seed',
        );
      }
    }
    expect(squareCount, inInclusiveRange(7200, 7800));
    expect(diamondCount, inInclusiveRange(7200, 7800));
    expect(joint, inInclusiveRange(470, 660));
  });

  test('the Drawbridge leaves an optional Wands diamond after the lesson', () {
    final puzzle = catalog.puzzles[15];
    final path = 'B4 C5 B6 A5 B4'
        .split(' ')
        .map(puzzle.size.parseCell)
        .toList();
    final boards = <String>{};
    final seeds = Random(224);
    for (var i = 0; i < 512; i++) {
      final deal = ElementDeal(puzzle, refillSeed: seeds.nextInt(1 << 32));
      expect(deal.play(deal.lesson!), isTrue);
      boards.add(deal.board.join());
      expect(deal.lesson, isNull);
      expect(deal.suggestedStroke, isNull);
      expect(deal.inspect(path)?.kind, ElementMove.diamond);
      expect(deal.play(path), isTrue);
      expect(deal.finished, isFalse);
    }
    expect(boards.length, greaterThan(1));
  });

  test(
    'a denied outline forces cards only where all four suits complete it',
    () {
      final puzzle = board(
        '018',
        rank: 3,
        rows: ['WWWCOS', 'WWWOSO', 'CCOCWS', 'OOCSOW', 'SSWOCS'],
      );
      const seed = 0;
      final deal = ElementDeal(puzzle, refillSeed: seed);
      final pair = [deal.size.parseCell('A1'), deal.size.parseCell('B1')];
      expect(deal.play(pair), isTrue);
      final roll = deal.shapeRoll;
      expect((roll.square, roll.diamond), (false, false));
      expect(deal.suppliedCells, unorderedEquals(pair));
      expect(deal.forcedCards, unorderedEquals(pair));
      expect(deal.shapeSupport, isEmpty);
      expect(deal.stalledRescue, isNull);
      for (final i in pair) {
        final card = deal.board[i];
        expect(card.numbered, isTrue);
        expect(deal.inspect([i]), isNotNull);
        for (final suit in ElementTile.values.where((t) => t.pip)) {
          deal.board[i] = suit;
          expect(
            deal.options().any(
              (m) => m.kind == ElementMove.rectangle && m.path.contains(i),
            ),
            isTrue,
          );
        }
        deal.board[i] = card;
      }
      expect(deal.play([pair.first]), isTrue);
    },
  );

  for (final (number, seed, square, diamond, label, route) in [
    (15, 333, true, false, 'D1', 'A1 B1;D1 D2'),
    (16, 2638, true, true, 'D3', 'C1 D2 C3 B2 C1'),
    (16, 22, false, true, 'B2', 'C1 D2 C3 B2 C1'),
  ]) {
    test(
      '$number distinguishes numbered assistance for rolls $square and $diamond',
      () {
        final puzzle = catalog.puzzles[number - 1];
        final deal = ElementDeal(puzzle, refillSeed: seed);
        for (final step in route.split(';')) {
          expect(
            deal.play(step.split(' ').map(deal.size.parseCell).toList()),
            isTrue,
          );
        }
        final roll = deal.shapeRoll;
        expect((roll.square, roll.diamond), (square, diamond));
        final cell = deal.size.parseCell(label);
        expect(deal.suppliedCells, contains(cell));
        expect(deal.stalledRescue, isNull);
        expect(deal.shapeSupport.contains(cell), square || diamond);
        expect(deal.forcedCards.contains(cell), !square && !diamond);
        expect(deal.board[cell].numbered, isTrue);
        expect(deal.play([cell]), isTrue);
      },
    );
  }

  test('ordinary refills leave room to build shapes in Normal play', () {
    var turns = 0, rectangles = 0, eligible = 0, diamonds = 0;
    double expectedSquares = 0, expectedDiamonds = 0;
    var afterSquare = 0,
        newSquares = 0,
        retained = 0,
        newDiamonds = 0,
        rolls = 0,
        diamondRolls = 0;
    for (final seed in [
      for (final base in calibrationSeeds)
        for (var offset = 0; offset < 12; offset++) base + offset,
    ]) {
      final player = BlindPlayer(Persona.experienced, seed);
      final history = CampaignPace();
      for (final (i, puzzle) in catalog.puzzles.indexed) {
        player.beginDeal(seed);
        final refill = puzzle.elements.chooseRefillSeed(
          Random(seed ^ (i * 0x9e3779b9)),
        );
        if (CampaignTarget.forPuzzle(puzzle) != CampaignTarget.normal) {
          playBlind(
            puzzle,
            player,
            history: history,
            refillSeed: refill,
            recordChoices: false,
          );
          continue;
        }
        final pace = history.paceFor(puzzle);
        final deal = ElementDeal(
          pace.targets(puzzle),
          refillSeed: refill,
          pace: pace,
          practicedShapes: history.practicedShapes,
        );
        var previousSquare = false;
        var before = List.of(deal.board);
        playBlind(
          puzzle,
          player,
          history: history,
          refillSeed: refill,
          recordChoices: false,
          onTurn: (view, stroke, remaining, considered) {
            if (deal.moves < puzzle.compulsoryMoves) {
              expect(deal.play(stroke.path), isTrue, reason: puzzle.id);
              return;
            }
            final options = deal
                .options(followOptionalGuide: false)
                .where((move) => move.isShape)
                .toList();
            final shapes = options.map((move) => move.kind).toSet();
            if (deal.moves > 0 && deal.suppliedCells.isNotEmpty) {
              final draw = deal.shapeRoll;
              final fresh = {
                for (final move in options)
                  if (move.path.take(4).any(deal.suppliedCells.contains))
                    move.kind,
              };
              if (puzzle.id.compareTo('011') >= 0) {
                expectedSquares += draw.chances / 40;
              }
              if (puzzle.allowsDiamonds) expectedDiamonds += draw.chances / 40;
              if (draw.square) rolls++;
              if (draw.diamond) diamondRolls++;
              if (fresh.contains(ElementMove.diamond)) newDiamonds++;
              if (fresh.contains(ElementMove.rectangle)) newSquares++;
              if (previousSquare) {
                afterSquare++;
                if (options
                    .where((m) => m.kind == ElementMove.rectangle)
                    .any(
                      (m) => m.path
                          .take(4)
                          .every((i) => before[i] == deal.board[i]),
                    )) {
                  retained++;
                }
              }
              expect(
                fresh.contains(ElementMove.rectangle) && !draw.square,
                isFalse,
                reason: '${puzzle.id} $seed ${deal.moves}',
              );
              expect(
                fresh.contains(ElementMove.diamond) && !draw.diamond,
                isFalse,
                reason: '${puzzle.id} $seed ${deal.moves}',
              );
            }
            previousSquare = stroke.kind == ElementMove.rectangle;
            if (previousSquare) before = List.of(deal.board);
            turns++;
            if (shapes.contains(ElementMove.rectangle)) rectangles++;
            if (puzzle.allowsDiamonds) eligible++;
            if (shapes.contains(ElementMove.diamond)) diamonds++;
            expect(deal.play(stroke.path), isTrue, reason: puzzle.id);
          },
        );
      }
    }
    expect(rectangles / turns, lessThan(.70));
    expect(diamonds / eligible, lessThan(.20));
    expect(afterSquare, greaterThan(200));
    expect(rolls / turns, closeTo(expectedSquares / turns, .005));
    expect(diamondRolls / eligible, closeTo(expectedDiamonds / eligible, .005));
    expect(newSquares, inInclusiveRange(1, rolls));
    expect(newDiamonds, inInclusiveRange(1, diamondRolls));
    expect(retained, greaterThan(0));
  });
}
