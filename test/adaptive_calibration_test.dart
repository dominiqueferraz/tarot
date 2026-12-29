import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'adaptive_calibration.dart';
import 'blind_calibration.dart';
import 'blind_player.dart';
import 'campaign_targets.dart';
import 'rank_opportunities.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final puzzles = catalog.puzzles;
  const goals = {Tile.salt: 5, Tile.three: 3};
  test('legacy 015 withholds Salt only when ahead on the fourth move', () {
    final puzzle = catalog.savedDealPuzzle(puzzles[14], 81);
    final current = ElementDeal(
      puzzle,
      legacyObstacleHits: true,
      legacySupply: true,
      refillSeed: 5015,
    );
    final assisted = ElementDeal(
      puzzle,
      legacyObstacleHits: true,
      legacySupply: true,
      refillSeed: 5015,
      legacyRefills: true,
    );
    final onPace = ElementDeal(
      puzzle,
      legacyObstacleHits: true,
      legacySupply: true,
      refillSeed: 5015,
      refillBudget: 16,
    );
    for (final stroke in ['C3 F3 F4 C4 C3', 'B4 A4', 'G5 G4 G3', 'B1 A1']) {
      final path = stroke.split(' ').map(current.size.parseCell).toList();
      for (final deal in [current, assisted, onPace]) {
        expect(deal.board, current.board);
      }
      for (final deal in [current, assisted, onPace]) {
        expect(deal.play(path), isTrue);
      }
    }
    expect(current.progress, {ElementTile.coin: 9, ElementTile.salt: 5});
    expect(current.board.take(2), [ElementTile.coin, ElementTile.sword]);
    expect(assisted.board.take(2), [ElementTile.salt, ElementTile.salt]);
    expect(onPace.board, assisted.board);
  });

  test('legacy 015 still offers Salt after passing up the early pair', () {
    final deal = ElementDeal(
      catalog.savedDealPuzzle(puzzles[14], 81),
      legacyObstacleHits: true,
      legacySupply: true,
      refillSeed: 3072637405,
    );
    for (final stroke in [
      'F1 F2',
      'E2',
      'B3',
      'B4 A4',
      'C5 C4 C3 C2 C1 D1 D2 D3 D4 D5 C5',
    ]) {
      expect(
        deal.play(stroke.split(' ').map(deal.size.parseCell).toList()),
        isTrue,
      );
    }
    final pair = ['F3', 'F4'].map(deal.size.parseCell).toList();
    expect(pair.every((cell) => deal.board[cell].grain), isTrue);
    expect(deal.play(pair), isTrue);
  });

  test('legacy 019 can leave a Three to build on the sixth move', () {
    final puzzle = catalog.savedDealPuzzle(puzzles[18], 81);
    final previous = ElementDeal(
      catalog.savedDealPuzzle(puzzle, 9),
      legacyObstacleHits: true,
      legacySupply: true,
      refillSeed: 3174456136,
    );
    final current = ElementDeal(
      puzzle,
      legacyObstacleHits: true,
      legacySupply: true,
      refillSeed: 3174456136,
    );
    for (final stroke in [
      'B3 B4 C4',
      'C5',
      'E1 D1 D2 D3',
      'D3',
      'A3 B3 B4 B5',
      'B5',
    ]) {
      final path = stroke.split(' ').map(current.size.parseCell).toList();
      expect(current.board, previous.board);
      expect(previous.play(path), isTrue);
      expect(current.play(path), isTrue);
    }
    expect(current.progress, previous.progress);
    expect(current.progress, {ElementTile.three: 3, ElementTile.salt: 4});
    expect(current.board.first, ElementTile.coin);
    expect(previous.board.first, ElementTile.cup);
  });

  test('all policies begin on 001, preserving its opening and guide', () {
    for (final system in System.values) {
      final h = History(system);
      final deal = TrialDeal(puzzles.first, h, 0);
      expect(deal.board, deal.level.opening);
      deal.dry = 2;
      deal.prepare(visible(deal), deal.lesson!);
      expect(deal.levelShift, 0);
      while (deal.lesson != null) {
        expect(deal.play(deal.lesson!), isTrue);
      }
      deal.prepare(visible(deal), [0]);
      expect(deal.levelShift, system == System.current ? 0 : 1);
      h.record(CampaignTarget.forPuzzle(puzzles.first).rate, 0, goals, goals);
      expect(h.errors.length, h.remembers ? 1 : 0);
    }
  });

  test(
    'first results accumulate by tier, saturate, then return toward standard',
    () {
      final h = History(System.adaptive);
      for (var i = 0; i < 15; i++) {
        h.record(.75, 0, goals, goals);
        if (i < 4) expect(h.support, 0);
      }
      expect(h.support, 2);
      for (var i = 0; i < 5; i++) {
        h.record(.75, i == 0 ? 0 : 1, goals, {});
      }
      expect(h.support, 1);
      for (var i = 0; i < 20; i++) {
        h.record(.5, 3, goals, {});
      }
      expect(h.support, -2);
      expect(h.skill, isEmpty);
      final other = History(System.adaptive);
      for (var i = 0; i < 5; i++) {
        other.record(.25, i == 0 ? 1 : 0, goals, goals);
      }
      expect(other.support, 0);
    },
  );

  test('only personalised support distinguishes missed goals', () {
    for (final system in System.values) {
      final h = History(system);
      final missed = RankEvidence()
        ..record(possible: true, advanced: false, otherProgress: false);
      h.record(.75, 0, goals, {Tile.three: 2}, evidence: {Tile.three: missed});
      if (system == System.personalised) {
        expect(h.skill[Tile.three], greaterThan(.2));
        expect(h.skill[Tile.salt], 0);
        final used = RankEvidence()
          ..record(possible: true, advanced: true, otherProgress: false);
        h.record(.75, 3, goals, {}, evidence: {Tile.three: used});
        expect(h.skill[Tile.three], lessThan(.2));
      } else {
        expect(h.skill, isEmpty);
      }
    }
  });

  test(
    'a third attempt offsets reduced support without changing the move cap',
    () {
      final h = History(System.adaptive)..support = -2;
      final p = puzzles.firstWhere((p) => p.elements.guide.isEmpty);
      for (final retry in [0, 1, 2]) {
        final d = TrialDeal(p, h, retry);
        d.prepare(visible(d), [0]);
        expect(d.levelShift, retry == 2 ? 1 : -2);
        expect(d.remaining, p.limit);
      }
    },
  );

  test(
    'the current arm agrees with the unmodified play loop on every board',
    () {
      for (final (i, puzzle) in puzzles.indexed) {
        final normal = playBlind(puzzle, BlindPlayer(Persona.average, i));
        final trial = TrialDeal(puzzle, History(System.current), 0)
          ..run(BlindPlayer(Persona.average, i));
        expect(trial.stars, normal.stars, reason: puzzle.id);
        expect(trial.moves, normal.moves, reason: puzzle.id);
        expect(remaining(trial), normal.left, reason: puzzle.id);
        expect(trial.easier + trial.harder, 0);
      }
    },
  );
}
