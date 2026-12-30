import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'saved_puzzles.dart';
import 'replay_deal.dart';
import 'campaign_targets.dart';

void main() {
  final catalog = replayCatalog(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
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
      deal.play('A2 F2 F5 A5 A2'.split(' ').map(deal.size.parseCell).toList()),
      isTrue,
    );
    expect(prepared.map((i) => deal.board[i]), corners);
    expect(deal.inspect(prepared)?.kind, ElementMove.rectangle);
  });

  test('a short trace can set up the next square after a free clear', () {
    final deal = afterGuide();
    List<int> path(String text) =>
        text.split(' ').map(deal.size.parseCell).toList();
    expect(deal.play(path('D4 F4 F6 D6 D4')), isTrue);
    expect(
      deal.options().where((move) => move.kind == ElementMove.rectangle),
      isEmpty,
    );
    expect(deal.play(path('B1 B2')), isTrue);
    expect(deal.inspect(path('B1 C1 C2 B2 B1'))?.kind, ElementMove.rectangle);
  });

  test('010 can now supply a winning Wands square after the third move', () {
    final puzzle = catalog.savedDealPuzzle(catalog.puzzles[9], 27);
    final current = ReplayDeal(
      puzzle,
      legacyShapeInterior: true,
      refillSeed: 3281074554,
    );
    final previous = ReplayDeal(
      puzzle,
      refillSeed: 3281074554,
      legacyShapeInterior: true,
      legacyFollowUpMoves: 3,
    );
    List<int> path(String text) =>
        text.split(' ').map(puzzle.size.parseCell).toList();
    for (final stroke in [
      'B6 B7 B8 C8',
      'B7 C7',
      'B7 B6 B5 C5 D5 E5 F5 G5 H5 H6 H7 G7 F7 E7 D7 C7 B7',
    ]) {
      expect(previous.play(path(stroke)), isTrue);
      expect(current.play(path(stroke)), isTrue);
    }
    expect(current.progress, previous.progress);
    expect(
      previous.options().where(
        (m) =>
            m.kind == ElementMove.rectangle &&
            previous.board[m.path.first] == previous.level.goals.keys.single,
      ),
      isEmpty,
    );
    expect(current.play(path('D8 D7 E7 E8 D8')), isTrue);
    expect(current.won, isTrue);
  });

  test('001–010 offer a new follow-up about once in five clears', () {
    var opportunities = 0, fresh = 0;
    for (final offset in calibrationSeeds) {
      for (var seed = offset; seed < offset + 16; seed++) {
        final player = BlindPlayer(Persona.average, seed);
        final history = CampaignPace();
        for (final (i, puzzle) in catalog.puzzles.take(10).indexed) {
          player.beginDeal(seed);
          final refill = puzzle.elements.chooseRefillSeed(
            Random(seed ^ (i * 0x9e3779b9)),
          );
          final deal = ElementDeal(
            history.paceFor(puzzle).targets(puzzle),
            refillSeed: refill,
            pace: history.paceFor(puzzle),
            practicedShapes: history.practicedShapes,
          );
          playBlind(
            puzzle,
            player,
            history: history,
            refillSeed: refill,
            recordChoices: false,
            onTurn: (view, stroke, remaining, considered) {
              final square =
                  deal.lesson == null && stroke.kind == ElementMove.rectangle;
              final before = square ? List.of(deal.board) : null;
              expect(deal.play(stroke.path), isTrue);
              if (before == null || deal.finished) return;
              opportunities++;
              final shapes = deal
                  .options(followOptionalGuide: false)
                  .takeWhile((m) => m.isShape);
              if (shapes.any(
                (m) => deal.size
                    .rectangleCorners(m.path)!
                    .any((j) => before[j] != deal.board[j]),
              )) {
                fresh++;
              }
            },
          );
        }
      }
    }
    expect(fresh / opportunities, inInclusiveRange(.16, .24));
  });

  test('rescue and recovery accept the same one in twenty diamond rolls', () {
    final base = catalog.puzzles[17];
    final puzzle = base.withTargets(base.limit, {ElementTile.sword: 20});
    final tips = 'F2 G3 F4 E3'.split(' ').map(puzzle.size.parseCell).toList();
    for (final turn in [1, 2, 3]) {
      var completed = 0;
      for (var bucket = 0; bucket < 20; bucket++) {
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
        if (rescued) completed++;
      }
      expect(completed, 1);
    }
  });

  test('square and diamond rolls are independent on a full refill', () {
    PuzzleDefinition board(String id) => PuzzleDefinition.fromSavedBoard({
      'id': id,
      'scene': 'farBank',
      'textKey': 'gatedCrossing',
      'moves': 24,
      'board': List.filled(5, 'WWWWW'),
      'goals': {'W': 60},
      'seed': 205,
      'foolArrival': 0,
      'maxRank': 0,
      'saltEvery': 0,
      'lesson': <String>[],
    }, allowsDiamonds: id.compareTo('016') >= 0);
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
        if (!makeSquare && !makeDiamond) {
          final control = ReplayDeal(
            puzzle,
            refillSeed: seed,
            legacyShapeRefill: true,
          );
          expect(control.play(path), isTrue);
          expect(deal.board, control.board);
          continue;
        }
        final shapes = deal.options().takeWhile((move) => move.isShape);
        if (makeSquare) {
          expect(
            shapes.any(
              (m) =>
                  m.kind == ElementMove.rectangle &&
                  (deal.size.columnOf(m.path[1]) -
                              deal.size.columnOf(m.path[0]))
                          .abs() ==
                      (deal.size.rowOf(m.path[2]) - deal.size.rowOf(m.path[1]))
                          .abs(),
            ),
            isTrue,
          );
        }
        if (makeDiamond) {
          expect(shapes.any((m) => m.kind == ElementMove.diamond), isTrue);
        }
      }
    }
    expect(squareCount, inInclusiveRange(4700, 5300));
    expect(diamondCount, inInclusiveRange(4700, 5300));
    expect(joint, inInclusiveRange(180, 320));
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

  test('ordinary refills leave room to build shapes in Normal play', () {
    var turns = 0, rectangles = 0, eligible = 0, diamonds = 0;
    var afterShape = 0, consecutive = 0;
    var afterSquare = 0, newSquares = 0, retained = 0;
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
        var previousShape = false;
        var previousSquare = false;
        var before = List.of(deal.board);
        playBlind(
          puzzle,
          player,
          history: history,
          refillSeed: refill,
          recordChoices: false,
          onTurn: (view, stroke, remaining, considered) {
            if (deal.lesson != null) {
              expect(deal.play(stroke.path), isTrue, reason: puzzle.id);
              return;
            }
            final options = deal
                .options(followOptionalGuide: false)
                .takeWhile((move) => move.isShape)
                .toList();
            final shapes = options.map((move) => move.kind).toSet();
            if (previousSquare) {
              final draw = ShapeRefillRoll(puzzle, refill, deal.moves);
              if (!draw.square && !draw.diamond) {
                afterSquare++;
                final corners = options
                    .where((move) => move.kind == ElementMove.rectangle)
                    .map((move) => deal.size.rectangleCorners(move.path)!);
                if (corners.any(
                  (cells) => cells.any((i) => before[i] != deal.board[i]),
                )) {
                  newSquares++;
                }
                if (corners.any(
                  (cells) => cells.every((i) => before[i] == deal.board[i]),
                )) {
                  retained++;
                }
              }
            }
            previousSquare = stroke.kind == ElementMove.rectangle;
            if (previousSquare) before = List.of(deal.board);
            turns++;
            if (shapes.contains(ElementMove.rectangle)) rectangles++;
            if (puzzle.allowsDiamonds) eligible++;
            if (shapes.contains(ElementMove.diamond)) diamonds++;
            if (previousShape) {
              afterShape++;
              if (shapes.isNotEmpty) consecutive++;
            }
            previousShape = stroke.isShape;
            expect(deal.play(stroke.path), isTrue, reason: puzzle.id);
          },
        );
      }
    }
    expect(rectangles / turns, lessThan(.70));
    expect(diamonds / eligible, lessThan(.20));
    expect(consecutive / afterShape, lessThan(.60));
    expect(afterSquare, greaterThan(200));
    expect(newSquares / afterSquare, inInclusiveRange(.02, .08));
    expect(retained, greaterThan(0));
  });
}
