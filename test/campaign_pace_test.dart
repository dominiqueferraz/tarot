import 'dart:io';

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

  test('the recorded opening raises pace without disrupting lessons', () {
    final history = CampaignPace();
    for (final (i, moves) in [10, 10, 9, 7, 16].indexed) {
      history.record(puzzles[i], moves, won: true);
      if (i == 1) expect(history.forPuzzle(practice), RefillPace.standard);
      if (i == 2) expect(history.forPuzzle(practice), RefillPace.confident);
    }
    expect(history.forPuzzle(practice), RefillPace.blazing);
    for (final i in [0, 4, 10, 15, 16, 22, 24]) {
      expect(history.forPuzzle(puzzles[i]), RefillPace.standard);
    }
    final ordinary = ElementDeal(practice, refillSeed: 515882292);
    final fast = ElementDeal(
      practice,
      refillSeed: 515882292,
      pace: history.forPuzzle(practice),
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
      expect(history.forPuzzle(practice), RefillPace.skilled);
      for (final p in puzzles.skip(6).take(3)) {
        history.record(p, p.twoStarMoves, won: true);
      }
      expect(history.forPuzzle(practice), RefillPace.confident);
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
      expect(restored.forPuzzle(practice), RefillPace.blazing);
      restored.record(practice, practice.limit, won: true);
      expect(restored.forPuzzle(practice), RefillPace.skilled);
      restored.record(practice, practice.limit, won: false);
      expect(restored.forPuzzle(practice), RefillPace.confident);
      restored.reset();
      expect(restored.forPuzzle(practice), RefillPace.standard);
      expect(
        CampaignPace(saved: ['blazing', 'broken']).forPuzzle(practice),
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
      final deal = active.elements!;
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
      expect(resumed.elements!.pace, RefillPace.blazing);
      expect(resumed.elements!.board, deal.board);
      while (!resumed.elements!.finished) {
        final d = resumed.elements!;
        final options = d.options().toList()
          ..sort((a, b) => d.gains(a).compareTo(d.gains(b)));
        final path = options.first.path;
        expect(d.play(path), isTrue);
        resumed.move(path);
      }
      expect(resumed.elements!.won, isFalse);
      resumed.restart();
      expect(resumed.elements!.pace, RefillPace.standard);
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
