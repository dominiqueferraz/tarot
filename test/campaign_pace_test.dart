import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final puzzles = catalog.puzzles;
  final practice = puzzles[5];

  const routes = {
    RefillPace.skilled: [
      ...[4, 0, 3, 1, 0, 0, 5, 1, 0, 0],
      ...[0, 0, 5, 0, 4, 0, 5, 1, 0, 0],
      ...[0, 0, 0, 0, 0, 4, 0, 4, 0, 0],
      ...[0, 0, 5, 0, 5, 0, 1, 4, 0, 2],
      ...[10, 5, 1, 1, 0, 0, 0, 2, 4, 0],
      ...[0, 10, 8, 40, 39, 0, 0, 3, 2, 1],
      ...[0, 0, 0, 1, 45, 2, 104, 3, 0, 46],
      ...[0, 5, 0, 0, 1, 0, 0, 0, 1, 0],
      ...[0, 0, 11, 3, 5, 0, 4, 3, 0, 0],
      ...[0, 0, 4, 0, 1, 4, 7, 0, 0, 6],
      ...[0, 0, 0, 39, 37, 1, 1, 0, 3, 6],
      ...[2, 0, 1, 2, 0, 2, 172, 1, 92, 1],
      ...[0, 0, 0, 0, 2, 0, 2, 9, 5, 0],
      ...[1, 0, 0, 0, 12, 0, 0, 0, 0, 0],
      ...[0, 0, 0, 2, 0, 0, 0, 0, 2, 0],
      ...[0, 1, 0, 0, 1, 0, 0, 0, 0, 0],
    ],
    RefillPace.blazing: [
      ...[4, 0, 2, 28, 0, 8, 94, 1, 0, 0],
      ...[0, 1, 43, 4, 9, 0, 31, 1, 0, 0],
      ...[0, 0, 0, 0, 0, 0, 0, 6, 0, 0],
      ...[0, 5, 1653, 9, 20, 0, 8, 8, 63, 6],
      ...[16, 42, 413, 33, 15, 0, 31, 1, 93, 0],
      ...[0, 128, 4, 171, 99, 0, 0, 47, 13, 1],
      ...[0, 1, 0, 4, 721, 2, 474, 9, 19, 100],
      ...[1, 21, 0, 2, 5, 7, 0, 0, 10, 28],
      ...[0, 5, 10, 14, 0, 0, 16, 17, 0, 4],
      ...[0, 0, 13, 0, 0, 4, 185, 0, 2, 9],
      ...[0, 3, 1, 129, 1072, 9, 16, 61, 10, 250],
      ...[3, 2, 2, 11, 82, 25, 422, 0, 731, 0],
      ...[0, 0, 3, 2, 7, 0, 3, 3, 77, 0],
      ...[0, 1, 0, 0, 3, 1, 1, 113, 3, 1],
      ...[0, 2, 0, 1, 0, 1, 0, 193, 0, 1],
      ...[0, 3, 0, 0, 2, 0, 1, 3, 0, 6],
    ],
  };
  for (final entry in routes.entries) {
    test('all levels have a three-star route at ${entry.key.name}', () {
      expect(entry.value, hasLength(puzzles.length));
      for (final (i, puzzle) in puzzles.indexed) {
        final seed = entry.value[i];
        final result = playBlind(
          puzzle,
          BlindPlayer(Persona.expert, seed),
          history: CampaignPace(saved: [entry.key.name]),
          refillSeed: puzzle.elements.chooseRefillSeed(Random(seed)),
          recordChoices: false,
        );
        expect(result.stars, 3, reason: puzzle.id);
      }
    });
  }

  test('refill pressure can start on the first free move of 021 and 023', () {
    for (final (index, stroke, salt) in [
      (20, 'D4 E5 D6 C5 D4', 14),
      (22, 'B2 C2', 15),
    ]) {
      final active = ActiveDeal(
        puzzles[index],
        null,
        history: CampaignPace(saved: ['blazing']),
      );
      final tuned = active.elements.puzzle;
      expect(tuned.limit, 33);
      expect(tuned.elements.goals[ElementTile.salt], salt);
      final normal = ElementDeal(tuned, refillSeed: 0);
      final fast = ElementDeal(
        tuned,
        pace: active.elements.pace,
        refillSeed: 0,
      );
      for (final path in tuned.elements.guide) {
        expect(normal.play(path), isTrue);
        expect(fast.play(path), isTrue);
        expect(fast.board, normal.board);
      }
      final free = stroke.split(' ').map(tuned.size.parseCell).toList();
      expect(normal.play(free), isTrue);
      expect(fast.play(free), isTrue);
      expect(fast.freeMoves, 1);
      expect(fast.progress, normal.progress);
      expect(fast.board, isNot(normal.board));
    }
  });

  test('adapted targets preserve every guide and the authored opening', () {
    for (final p in puzzles) {
      final original = p.elements.goals;
      for (final pace in RefillPace.values) {
        final tuned = pace.targets(p);
        expect(tuned.elements.opening, p.elements.opening, reason: p.id);
        expect(tuned.elements.goals.keys, original.keys);
        expect(tuned.limit, inInclusiveRange(p.limit - 3, p.limit));
        expect(tuned.par, tuned.limit * 2 ~/ 3);
        expect(tuned.twoStarMoves, tuned.limit * 4 ~/ 5);
        expect(tuned.par, greaterThan(p.compulsoryMoves));
        for (final entry in original.entries) {
          final quota = tuned.elements.goals[entry.key]!;
          if (!entry.key.pip && !entry.key.element) expect(quota, entry.value);
          expect(quota, greaterThanOrEqualTo(entry.value));
          if (p.elements.stagedRefills &&
              ElementLevel.stagedElements.contains(entry.key)) {
            expect(quota, lessThanOrEqualTo(ElementLevel.stagedSupplyLimit));
          }
        }
        if (p.compulsoryMoves == 0) continue;
        final normal = ElementDeal(p, refillSeed: 7);
        final fast = ElementDeal(tuned, pace: pace, refillSeed: 7);
        for (final path in p.elements.guide) {
          expect(normal.play(path), isTrue, reason: p.id);
          expect(fast.play(path), isTrue, reason: p.id);
          expect(fast.board, normal.board, reason: p.id);
          expect(fast.progress, normal.progress, reason: p.id);
          expect(fast.arrivals, normal.arrivals, reason: p.id);
        }
        expect(fast.finished, isFalse, reason: p.id);
        expect(fast.lesson, isNull, reason: p.id);
      }
      expect(p.elements.goals, same(original));
    }
  });

  test(
    'a previous format save keeps its targets through another save',
    () async {
      String? saved;
      final active = ActiveDeal.restore(
        '[13,"006",[],515882292,27,0,0,0,0,0,"blazing",0,0,0]',
        catalog,
        5,
        (s) async => saved = s,
        history: CampaignPace(saved: ['blazing']),
      )!;
      active.checkpoint();
      await active.pending;
      final restored = ActiveDeal.restore(
        saved!,
        catalog,
        5,
        null,
        history: active.history,
      )!;
      expect(restored.elements.level.goals, {ElementTile.wand: 35});
      expect(restored.elements.pace, RefillPace.blazing);
      restored.restart();
      expect(restored.elements.puzzle.limit, 30);
      expect(restored.elements.level.goals, {
        ElementTile.wand: 27,
        ElementTile.cup: 29,
      });
    },
  );

  test('the recorded opening raises pace without disrupting lessons', () {
    final history = CampaignPace();
    for (final (i, moves) in [10, 10, 9, 7, 16].indexed) {
      history.record(puzzles[i], moves, won: true);
      if (i == 1) expect(history.pace, RefillPace.standard);
      if (i == 2) expect(history.pace, RefillPace.confident);
    }
    expect(history.pace, RefillPace.blazing);
    final practice = catalog.savedDealPuzzle(puzzles[5], 27);
    final ordinary = ElementDeal(practice, refillSeed: 515882292);
    final fast = ElementDeal(
      history.pace.targets(practice),
      refillSeed: 515882292,
      pace: history.pace,
    );
    for (final stroke in ['F4', 'F3 E3 D3']) {
      final path = stroke.split(' ').map(practice.size.parseCell).toList();
      expect(fast.play(path), isTrue);
      expect(ordinary.play(path), isTrue);
    }
    expect(fast.progress, ordinary.progress);
    expect(fast.board[4], ElementTile.coin);
    expect(ordinary.board[4], ElementTile.wand);
  });

  test(
    'five comfortable wins in six reach Skilled even with a slower clear',
    () {
      final history = CampaignPace();
      for (final (i, moves) in [15, 14, 16, 21, 19, 19].indexed) {
        history.record(puzzles[i], moves, won: true);
      }
      expect(history.pace, RefillPace.skilled);
      for (final p in puzzles.skip(6).take(3)) {
        history.record(p, p.twoStarMoves, won: true);
      }
      expect(history.pace, RefillPace.confident);
    },
  );

  test(
    'one near miss is tolerated, consecutive narrow wins and losses ease play',
    () async {
      List<String>? state;
      final history = CampaignPace(save: (data) async => state = data);
      for (final p in puzzles.take(5)) {
        history.record(p, 8, won: true);
      }
      history.record(practice, practice.limit, won: true);
      await history.pending;
      final restored = CampaignPace(saved: state);
      expect(restored.pace, RefillPace.blazing);
      restored.record(practice, practice.limit, won: true);
      expect(restored.pace, RefillPace.skilled);
      restored.record(practice, practice.limit, won: false);
      expect(restored.pace, RefillPace.confident);
      restored.reset();
      expect(restored.pace, RefillPace.standard);
      expect(
        CampaignPace(saved: ['blazing', 'broken']).pace,
        RefillPace.standard,
      );
    },
  );

  test(
    'saved pace replays unchanged and retry uses the reduced pace',
    () async {
      final history = CampaignPace(saved: ['blazing']);
      String? saved;
      final active = ActiveDeal(
        practice,
        (value) async => saved = value,
        history: history,
      );
      final deal = active.elements;
      for (var i = 0; i < 3; i++) {
        final path = deal.options().first.path;
        expect(deal.play(path), isTrue);
        active.move(path);
      }
      await active.pending;
      final afterRestart = CampaignPace(saved: ['confident']);
      final resumed = ActiveDeal.restore(
        saved!,
        catalog,
        5,
        null,
        history: afterRestart,
      )!;
      expect(resumed.elements.pace, RefillPace.blazing);
      expect(resumed.elements.board, deal.board);
      expect(resumed.elements.puzzle.limit, deal.puzzle.limit);
      expect(resumed.elements.level.goals, deal.level.goals);
      while (!resumed.elements.finished) {
        final d = resumed.elements;
        final options = d.options().toList()
          ..sort((a, b) => d.gains(a).compareTo(d.gains(b)));
        final path = options.first.path;
        expect(d.play(path), isTrue);
        resumed.move(path);
      }
      expect(resumed.elements.won, isFalse);
      resumed.restart();
      expect(resumed.elements.pace, RefillPace.standard);
      expect(resumed.elements.puzzle, practice);
      final replay = ActiveDeal.restore(
        saved!,
        catalog,
        6,
        null,
        history: history,
      )!;
      expect(replay.history, isNull);
    },
  );
}
