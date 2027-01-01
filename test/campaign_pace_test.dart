import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';

import 'package:tarot_squared/fool/puzzle_definition.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final puzzles = catalog.puzzles;
  final practice = puzzles[5];

  test('088 caps Master at the live limit', () {
    final current = puzzles[87];
    expect(RefillPace.master.targets(current).limit, 14);
    expect(RefillPace.retryClose.targets(current).limit, 14);
    expect(RefillPace.retry.targets(current).limit, current.limit);
    expect(RefillPace.blazing.targets(current).limit, 12);
    expect(current.limit, 15);
    expect(current.elements.tuning.masterFloor, 14);
  });

  test('exceptional wins count more than ordinary fast wins', () {
    final ordinary = CampaignPace();
    final dominant = CampaignPace();
    final p = puzzles[20];
    for (var i = 0; i < 5; i++) {
      final comfortable = p.limit * 3 ~/ 5;
      ordinary.record(p, i < 2 ? (p.limit - 1) ~/ 2 : comfortable, won: true);
      dominant.record(p, i < 2 ? p.limit ~/ 3 : comfortable, won: true);
    }
    expect(ordinary.pace, RefillPace.skilled);
    expect(dominant.pace, RefillPace.blazing);
  });

  test(
    'one close loss after strong wins is protected across launches',
    () async {
      List<String>? saved;
      final h = CampaignPace(save: (v) async => saved = v);
      final p = puzzles[20];
      for (var n = 0; n < 5; n++) {
        h.record(p, 10, won: true, combinations: 3);
      }
      await h.pending;
      final decisive = CampaignPace(saved: saved);
      decisive.record(p, p.limit, won: false, outstanding: 2);
      expect(decisive.pace, RefillPace.skilled);
      h.record(p, p.limit, won: false, outstanding: 1);
      await h.pending;
      final resumed = CampaignPace(saved: saved);
      expect(resumed.pace, RefillPace.blazing);
      expect(resumed.practicedShapes, isTrue);
      resumed.record(p, p.limit, won: false, outstanding: 1);
      expect(resumed.pace, RefillPace.confident);
      expect(resumed.practicedShapes, isFalse);
    },
  );

  test('new saves retain shape practice and limits', () async {
    final p = puzzles[12];
    final h = CampaignPace(saved: ['blazing', 'fast+', 'fast+']);
    String? saved;
    final a = ActiveDeal(p, (s) async => saved = s, history: h);
    final d = a.elements;
    for (var i = 0; i < 6; i++) {
      final path = d.options().first.path;
      expect(d.play(path), isTrue);
      a.move(path);
    }
    await a.pending;
    h.reset();
    final restored = ActiveDeal.restore(
      saved!,
      catalog,
      12,
      null,
      history: h,
    )!.elements;
    expect(restored.practicedShapes, isTrue);
    expect(restored.puzzle.limit, d.puzzle.limit);
    expect(restored.board, d.board);
    expect(restored.combinations, d.combinations);
  });

  test(
    'mastery persists across setbacks while retries ease on the failed deal',
    () async {
      List<String>? state;
      final h = CampaignPace(save: (s) async => state = s);
      final normal = puzzles[20], hard = puzzles[34], extra = puzzles[48];
      for (int i = 0; i < 16; i++) {
        h.record(normal, 15, won: true, combinations: 3);
      }
      expect(h.paceFor(hard), RefillPace.master);
      expect(h.paceFor(puzzles.first), h.pace);
      final active = ActiveDeal(hard, (_) async {}, history: h);
      expect(active.elements.puzzle.limit, 21);
      final longer = ActiveDeal(puzzles[53], null, history: h);
      expect(longer.elements.puzzle.limit, 19);
      h.record(
        active.elements.puzzle,
        active.elements.puzzle.limit,
        won: false,
      );
      await h.pending;
      final restored = CampaignPace(saved: state);
      expect(restored.paceFor(hard), RefillPace.retry);
      expect(restored.paceFor(extra), RefillPace.master);
      for (var n = 0; n < 20; n++) {
        restored.record(hard, hard.limit, won: false);
      }
      expect(restored.paceFor(extra), RefillPace.master);
      restored.record(hard, 5, won: true);
      expect(restored.paceFor(hard), RefillPace.master);
      for (var n = 0; n < 32; n++) {
        restored.record(normal, normal.limit, won: true);
      }
      expect(restored.paceFor(extra), RefillPace.standard);
      h.reset();
      expect(h.paceFor(hard), RefillPace.standard);
    },
  );

  test(
    'Master retries preserve relief and shortfall across launches',
    () async {
      for (final puzzle in puzzles.where(
        (p) => p.difficulty != PuzzleDifficulty.normal,
      )) {
        for (final close in [true, false]) {
          List<String>? saved;
          Future<void> save(List<String> data) async {
            saved = data;
          }

          var h = CampaignPace(save: save);
          for (var i = 0; i < 16; i++) {
            h.record(puzzles[20], 12, won: true);
          }
          var previous = 0;
          for (final expected in [
            RefillPace.master,
            close ? RefillPace.retryClose : RefillPace.retry,
            close ? RefillPace.retryAgainClose : RefillPace.retryAgain,
            RefillPace.standard,
            RefillPace.standard,
          ]) {
            final deal = ActiveDeal(puzzle, null, history: h).elements;
            expect(deal.pace, expected, reason: puzzle.id);
            expect(deal.puzzle.limit, inInclusiveRange(previous, puzzle.limit));
            expect(deal.puzzle.elements.goals, puzzle.elements.goals);
            previous = deal.puzzle.limit;
            h.record(
              deal.puzzle,
              previous,
              won: false,
              outstanding: close ? 1 : 3,
            );
            await h.pending;
            h = CampaignPace(saved: saved, save: save);
          }
          h.record(puzzle, previous, won: true);
          expect(h.paceFor(puzzle), RefillPace.master);
        }
      }
    },
  );

  test('near misses grant fewer ordinary refill turns at each step', () {
    for (final difficulty in [
      PuzzleDifficulty.hard,
      PuzzleDifficulty.superHard,
    ]) {
      final steps = [
        RefillPace.retryClose,
        RefillPace.retry,
        RefillPace.retryAgainClose,
        RefillPace.retryAgain,
      ];
      final ordinary = [
        for (final pace in steps)
          [for (int i = 1; i <= 60; i++) pace.refillPressure(i, difficulty)]
              .where((p) => p == RefillPace.standard)
              .length,
      ];
      expect(
        ordinary,
        difficulty == PuzzleDifficulty.hard
            ? [12, 30, 36, 40]
            : [12, 30, 40, 45],
      );
    }
  });

  test(
    'the latest shortfall determines relief and switching deals resets it',
    () {
      final h = CampaignPace();
      for (var i = 0; i < 16; i++) {
        h.record(puzzles[20], 12, won: true);
      }
      final hard = puzzles[34], extra = puzzles[48];
      h.record(hard, 21, won: false, outstanding: 3);
      expect(h.paceFor(hard), RefillPace.retry);
      h.record(hard, 22, won: false, outstanding: 1);
      expect(h.paceFor(hard), RefillPace.retryAgainClose);
      h.record(extra, 14, won: false, outstanding: 1);
      expect(h.paceFor(extra), RefillPace.retryClose);
      expect(h.paceFor(hard), RefillPace.master);
      h.record(puzzles[20], 34, won: false);
      expect(h.paceFor(puzzles[20]), RefillPace.standard);
      h.reset();
      expect(h.paceFor(extra), RefillPace.standard);
    },
  );

  test(
    'resume retains launch settings when the effort history changes',
    () async {
      for (final (index, pace) in [
        (16, RefillPace.supported),
        (87, RefillPace.supported),
        (48, RefillPace.master),
        (34, RefillPace.retry),
        (48, RefillPace.retryAgainClose),
      ]) {
        final history = CampaignPace();
        final normal = puzzles[20];
        for (var i = 0; i < 32; i++) {
          history.record(
            normal,
            pace == RefillPace.supported ? normal.limit : 12,
            won: true,
          );
        }
        if (pace == RefillPace.retry || pace == RefillPace.retryAgainClose) {
          history.record(
            puzzles[index],
            puzzles[index].limit,
            won: false,
            outstanding: 2,
          );
          if (pace == RefillPace.retryAgainClose) {
            history.record(
              puzzles[index],
              puzzles[index].limit,
              won: false,
              outstanding: 1,
            );
          }
        }
        String? saved;
        final active = ActiveDeal(
          puzzles[index],
          (s) async => saved = s,
          history: history,
        );
        final deal = active.elements;
        expect(deal.pace, pace);
        final path = deal.options().first.path;
        expect(deal.play(path), isTrue);
        active.move(path);
        await active.pending;
        history.reset();
        final resumed = ActiveDeal.restore(
          saved!,
          catalog,
          index,
          null,
          history: history,
        )!.elements;
        expect(resumed.pace, pace);
        expect(resumed.puzzle.limit, deal.puzzle.limit);
        expect(resumed.level.goals, deal.level.goals);
        expect(resumed.board, deal.board);
      }
    },
  );

  test('retries cannot build mastery from a single board', () {
    final h = CampaignPace();
    final p = puzzles[20];
    for (var n = 0; n < 30; n++) {
      h.record(p, p.limit, won: false);
      h.record(p, 4, won: true);
    }
    expect(h.paceFor(puzzles[34]), isNot(RefillPace.master));
  });

  test('sustained difficulty enables calibrated support', () {
    final history = CampaignPace();
    final normal = puzzles[20];
    for (var i = 0; i < 32; i++) {
      history.record(normal, normal.limit, won: true);
    }
    expect(history.paceFor(normal), RefillPace.standard);
    expect(history.paceFor(puzzles[48]), RefillPace.standard);
    for (final p in puzzles) {
      final support =
          const {'017', '024', '088', '129'}.contains(p.id) ||
          p.difficulty == PuzzleDifficulty.hard && p.id != '035';
      expect(history.paceFor(p) == RefillPace.supported, support, reason: p.id);
    }
  });

  test('refill pressure applies to the first draw on lessons', () {
    final p = puzzles[42];
    final tuned = RefillPace.blazing.targets(p);
    var changed = 0;
    for (var seed = 0; seed < 64; seed++) {
      final normal = ElementDeal(tuned, refillSeed: seed);
      final fast = ElementDeal(
        tuned,
        pace: RefillPace.blazing,
        refillSeed: seed,
      );
      for (final path in tuned.elements.guide) {
        expect(normal.play(path), isTrue);
        expect(fast.play(path), isTrue);
        if (normal.moves == 1 && normal.board.join() != fast.board.join()) {
          changed++;
        }
      }
      expect(fast.freeMoves, 0);
      expect(fast.combinations, 0);
    }
    expect(changed, greaterThan(0));
  });

  test('adapted targets preserve every guide and the authored opening', () {
    for (final p in puzzles) {
      final original = p.elements.goals;
      for (final pace in RefillPace.values) {
        final tuned = pace.targets(p);
        expect(tuned.elements.opening, p.elements.opening, reason: p.id);
        expect(tuned.elements.goals.keys, original.keys);
        if (pace == RefillPace.skilled || pace == RefillPace.blazing) {
          final blazing = pace == RefillPace.blazing;
          final cut = p.tutorial ? (blazing ? 3 : 2) : (blazing ? 5 : 3);
          final expected = Map.of(original);
          final counters = original.length + (p.elements.hasCompanion ? 1 : 0);
          if (p.difficulty == PuzzleDifficulty.normal &&
              counters <= (p.tutorial ? 2 : 3)) {
            final suit = original.keys.where((g) => g.pip).firstOrNull;
            if (suit != null) {
              expected[suit] =
                  original[suit]! + (original[suit]! * cut / 20).ceil();
            } else if (original.length <= 2) {
              for (final goal in [ElementTile.salt, ElementTile.sulfur]) {
                final count = original[goal];
                if (count == null || count >= 15) continue;
                expected[goal] = count + 1;
                break;
              }
            }
          }
          expect(tuned.elements.goals, expected, reason: '${p.id} $pace');
          if (p.tutorial) {
            expect(
              tuned.limit,
              min(p.limit, max(24, p.limit - cut)),
              reason: '${p.id} $pace',
            );
          }
        }
        if (pace == RefillPace.supported &&
            const {'088', '129'}.contains(p.id)) {
          expect(tuned.limit, p.limit + 1);
        } else if (pace == RefillPace.supported &&
            p.difficulty == PuzzleDifficulty.hard) {
          expect(tuned.limit, inInclusiveRange(p.limit, min(24, p.limit + 2)));
        } else {
          expect(tuned.limit, inInclusiveRange(p.limit - 5, p.limit));
        }
        expect(tuned.par, tuned.limit * 2 ~/ 3);
        expect(tuned.twoStarMoves, tuned.limit * 4 ~/ 5);
        expect(tuned.par, greaterThan(p.compulsoryMoves));
        for (final entry in original.entries) {
          final quota = tuned.elements.goals[entry.key]!;
          if (!entry.key.pip && !entry.key.element) expect(quota, entry.value);
          if (pace == RefillPace.supported &&
              const {'017', '024'}.contains(p.id) &&
              entry.key == ElementTile.salt) {
            expect(quota, entry.value - 1);
          } else {
            expect(quota, greaterThanOrEqualTo(entry.value));
          }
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
          expect(fast.freeMoves, 0, reason: p.id);
          expect(fast.combinations, 0, reason: p.id);
        }
        expect(fast.finished, isFalse, reason: p.id);
        expect(fast.lesson, isNull, reason: p.id);
      }
      expect(p.elements.goals, same(original));
    }
  });

  test('the recorded opening raises pace without disrupting lessons', () {
    final history = CampaignPace();
    for (final (i, moves) in [10, 10, 9, 7, 16].indexed) {
      history.record(puzzles[i], moves, won: true);
      if (i == 1) expect(history.pace, RefillPace.standard);
      if (i == 2) expect(history.pace, RefillPace.confident);
    }
    expect(history.pace, RefillPace.blazing);
    final practice = puzzles[5];
    final fast = ElementDeal(
      history.pace.targets(practice),
      pace: history.pace,
      refillSeed: 515882292,
    );
    for (final path in practice.elements.guide) {
      expect(fast.play(path), isTrue);
    }
  });

  test(
    'five comfortable wins in six reach Skilled even with a slower clear',
    () {
      final history = CampaignPace();
      for (final (i, moves) in [16, 15, 17, 23, 21, 19].indexed) {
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
