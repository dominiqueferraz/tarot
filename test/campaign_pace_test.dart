import 'dart:convert';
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

  List<List<int>> route(PuzzleDefinition puzzle, String steps) => [
    for (final step in steps.split(';'))
      step.split(' ').map(puzzle.size.parseCell).toList(),
  ];

  test('a stalled Salt deal offers Purification without scoring it', () async {
    final p = puzzles[19];
    final paths = route(
      p,
      'C4 C5 B5;C4 C5;C5;E5;E5 F5;E5 F5;E5 F5;D2 D3 D4 D5;D5;D3;'
      'E4 E3 F3 F4 E4;C4 B4 A4 A5;E3 E4 F4;D3 D4 D5;D2 D1 E1 E2 D2;'
      'D3 D4 C4 C5;C5',
    );
    const seed = 1734698778;
    final diamond = route(p, 'B1 C2 B3 A2 B1').single;
    final checkpoint = jsonEncode([
      14,
      p.id,
      [
        for (final path in paths) [path, false, false],
      ],
      seed,
      29,
      0,
      0,
      0,
      0,
      0,
      'confident',
      0,
      0,
      0,
    ]);
    String? saved;
    final previous = ActiveDeal.restore(
      checkpoint,
      catalog,
      19,
      (s) async => saved = s,
    )!;
    previous.checkpoint();
    await previous.pending;
    final old = ActiveDeal.restore(saved!, catalog, 19, null)!.elements;
    expect(old.board, previous.elements.board);
    expect(old.inspect(diamond), isNull);
    final fresh = ElementDeal(p, refillSeed: seed, pace: RefillPace.confident);
    for (final path in paths) {
      expect(fresh.play(path), isTrue);
    }
    expect(fresh.moves, old.moves);
    expect(fresh.progress, old.progress);
    expect(fresh.board.where((t) => t.grain), hasLength(4));
    expect(fresh.inspect(diamond)?.kind, ElementMove.diamond);
    expect(fresh.play(diamond), isTrue);
    expect(fresh.moves, paths.length + 1);
    previous.restart();
    expect(previous.elements.adaptiveRecovery, isTrue);
  });

  test('before diamonds a spare Two can reach the stranded crystal', () {
    final p = RefillPace.blazing.targets(puzzles[11]);
    final d = ElementDeal(p, pace: RefillPace.blazing, refillSeed: 3319448294);
    for (final path in route(
      p,
      'C2 D2;A3 A4;B4;B3 B4 A4 A5;B4 C4;D3 D4 C4 C5;C5;C4 C5;C2 C3 C4;C4;C2 C3',
    )) {
      expect(d.play(path), isTrue);
    }
    expect(d.board[p.size.parseCell('B1')], ElementTile.crystal);
    expect(d.board[p.size.parseCell('C1')].rank, 2);
    expect(
      d.inspect(route(p, 'C1').single)!.cells,
      contains(p.size.parseCell('B1')),
    );
    expect(p.allowsDiamonds, isFalse);
  });

  test('a lagging Three can be made at two different blanks', () {
    final p = RefillPace.skilled.targets(puzzles[11]);
    final d = ElementDeal(p, pace: RefillPace.skilled, refillSeed: 1361326145);
    for (final path in route(
      p,
      'C2 D2;A3 A4;B4;B3 B4 A4 A5;C4 B4;C4 C3 D3 D4 C4;D2 D3 C3;B1 B2;D3 D2 C2 B2;C2 D2 D1 C1;C3;C2 D2 D3 C3 C2',
    )) {
      expect(d.play(path), isTrue);
    }
    expect(d.board.any((tile) => tile.rank == 3), isFalse);
    for (final path in route(p, 'B3 C3 C4 C5;D4 E4 E5 F5')) {
      expect(d.inspect(path)?.kind, ElementMove.make);
    }
  });

  test('high pace raises suit pressure and keeps rank and Salt recovery', () {
    final suit = puzzles[12];
    final skilled = RefillPace.skilled.targets(suit);
    final blazing = RefillPace.blazing.targets(suit);
    expect([skilled.limit, blazing.limit], [33, 31]);
    expect(skilled.elements.goals[ElementTile.wand], 37);
    expect(blazing.elements.goals[ElementTile.wand], 40);
    for (final pace in [RefillPace.skilled, RefillPace.blazing]) {
      for (final p in puzzles) {
        final before = pace.targets(p, legacy: true);
        final after = pace.targets(p);
        if (p.tutorial) {
          expect(after.limit, before.limit);
          expect(after.elements.goals, before.elements.goals);
        }
        for (final g in before.elements.goals.keys.where((g) => !g.pip)) {
          expect(
            after.elements.goals[g],
            before.elements.goals[g],
            reason: p.id,
          );
        }
      }
    }
  });

  test('exceptional wins count more than ordinary fast wins', () {
    final ordinary = CampaignPace();
    final dominant = CampaignPace();
    for (final moves in [17, 17, 21, 21, 21]) {
      ordinary.record(puzzles[18], moves, won: true);
      dominant.record(puzzles[18], moves == 17 ? 10 : moves, won: true);
    }
    expect(ordinary.pace, RefillPace.skilled);
    expect(dominant.pace, RefillPace.blazing);
  });

  test(
    'one close loss after strong wins is protected across launches',
    () async {
      List<String>? saved;
      final h = CampaignPace(save: (v) async => saved = v);
      final p = puzzles[18];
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

  test(
    'new saves retain shape practice and old saves retain earlier limits',
    () async {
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
      expect(restored.puzzle.limit, 31);
      expect(restored.board, d.board);
      expect(restored.combinations, d.combinations);
      final old = ActiveDeal.restore(
        '[14,"013",[],null,31,0,0,0,0,0,"blazing",0,0,0]',
        catalog,
        12,
        (s) async => saved = s,
        history: CampaignPace(saved: ['blazing']),
      )!;
      old.checkpoint();
      await old.pending;
      expect(
        ActiveDeal.restore(saved!, catalog, 12, null)!.elements.puzzle.limit,
        31,
      );
      expect(old.elements.level.goals[ElementTile.wand], 37);
      old.restart();
      expect(old.elements.puzzle.limit, 31);
      expect(old.elements.level.goals[ElementTile.wand], 40);
    },
  );

  test(
    'mastery persists across setbacks while retries ease on the failed deal',
    () async {
      List<String>? state;
      final h = CampaignPace(save: (s) async => state = s);
      final normal = puzzles[18], hard = puzzles[143], extra = puzzles[48];
      for (int i = 0; i < 16; i++) {
        h.record(normal, 15, won: true, combinations: 3);
      }
      expect(h.paceFor(hard), RefillPace.master);
      expect(h.paceFor(puzzles.first), h.pace);
      final active = ActiveDeal(hard, (_) async {}, history: h);
      expect(active.elements.puzzle.limit, 21);
      h.record(active.elements.puzzle, 21, won: false);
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
            h.record(puzzles[18], 12, won: true);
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

  test(
    'an older failed Master save stays at Standard for the remaining retries',
    () {
      final h = CampaignPace(saved: ['standard', 'loss', 'v2:1:035:55,52']);
      final hard = puzzles[34];
      expect(h.paceFor(hard), RefillPace.standard);
      h.record(hard, hard.limit, won: false);
      expect(h.paceFor(hard), RefillPace.standard);
      expect(h.paceFor(puzzles[48]), RefillPace.master);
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
        h.record(puzzles[18], 12, won: true);
      }
      final hard = puzzles[34], extra = puzzles[48];
      h.record(hard, 21, won: false, outstanding: 3);
      expect(h.paceFor(hard), RefillPace.retry);
      h.record(hard, 22, won: false, outstanding: 1);
      expect(h.paceFor(hard), RefillPace.retryAgainClose);
      h.record(extra, 14, won: false, outstanding: 1);
      expect(h.paceFor(extra), RefillPace.retryClose);
      expect(h.paceFor(hard), RefillPace.master);
      h.record(puzzles[18], 34, won: false);
      expect(h.paceFor(puzzles[18]), RefillPace.standard);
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
        final normal = puzzles[18];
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
    final p = puzzles[18];
    for (var n = 0; n < 30; n++) {
      h.record(p, p.limit, won: false);
      h.record(p, 4, won: true);
    }
    expect(h.paceFor(puzzles[34]), isNot(RefillPace.master));
  });

  test('sustained difficulty enables calibrated support', () {
    final history = CampaignPace();
    final normal = puzzles[18];
    for (var i = 0; i < 32; i++) {
      history.record(normal, normal.limit, won: true);
    }
    expect(history.paceFor(normal), RefillPace.standard);
    expect(history.paceFor(puzzles[48]), RefillPace.standard);
    const seeds = {
      '017': 5,
      '024': 0,
      '043': 10,
      '054': 10,
      '075': 6,
      '088': 4,
      '129': 40,
      '104': 0,
      '124': 3,
      '138': 0,
      '144': 3,
      '154': 1,
      '159': 0,
      '170': 0,
      '175': 0,
      '185': 1,
      '190': 0,
      '199': 0,
      '205': 1,
      '210': 1,
    };
    for (final puzzle in puzzles.where((p) => seeds.containsKey(p.id))) {
      expect(history.paceFor(puzzle), RefillPace.supported);
      final seed = seeds[puzzle.id]!;
      final result = playBlind(
        puzzle,
        BlindPlayer(Persona.expert, seed),
        history: CampaignPace(saved: ['supported']),
        refillSeed: puzzle.elements.chooseRefillSeed(Random(seed)),
        recordChoices: false,
      );
      expect(result.stars, 3, reason: puzzle.id);
    }
  });

  int routeStars(PuzzleDefinition puzzle, RefillPace pace, int seed) {
    final supply = puzzle.elements.chooseRefillSeed(Random(seed));
    final route = puzzle.id == '017'
        ? switch (pace) {
            RefillPace.blazing || RefillPace.master => 'G1 F1 E1 E2 D2;F3 F2;F1 F2;D2 D3 C3;D1 D2;E1 D1 C1 B1;B1;A3 A2 A1 B1;C1;C3 C4;C4 C5 C6;C5 C4 D4 D3;E4',
            RefillPace.retryClose => 'G1 F1 E1 E2 D2;F3 F2;F1 F2;D2 D3 C3;D1 D2;E1 D1 C1 B1;B1;A3 A2 A1 B1;C1;C3 C4;C4 C5 C6;C3 C4 D4 D3;C1 G1 G5 C5 C1',
            RefillPace.retry || RefillPace.retryAgainClose => 'G1 F1 E1 E2 D2;B4 B3;C1 C2 B2 B3;D2 D3 C3;C1 D1 D2 D3;D3;E5 D5 D4 C4;D4;C3 C4 C5 C6;A2 A1 B1 B2;F3 F4;E2 G2 G4 E4 E2;E5 F5 F4;F5 F4',
            RefillPace.retryAgain => 'G1 F1 E1 E2 D2;F3 F2;F1 F2;F2 F1 E1 D1;D2 D3 C3;D2 D1;D3;C3 C4;C4 C5 C6;E1 D1 C1 B1;B1;A1 B1 B2 C2;B1 B2 A2 A1;D2',
            _ => null,
          }
        : null;
    if (route != null) {
      final deal = ElementDeal(
        pace.targets(puzzle),
        pace: pace,
        refillSeed: supply,
      );
      for (final step in route.split(';')) {
        expect(
          deal.play(step.split(' ').map(puzzle.size.parseCell).toList()),
          isTrue,
          reason: step,
        );
      }
      return deal.stars;
    }
    return playBlind(
      puzzle,
      BlindPlayer(Persona.expert, seed),
      history: CampaignPace(saved: [pace.name]),
      refillSeed: supply,
      recordChoices: false,
    ).stars;
  }

  test('three-star routes survive every stage of Master retries', () {
    const stages = [
      RefillPace.retryClose,
      RefillPace.retry,
      RefillPace.retryAgainClose,
      RefillPace.retryAgain,
    ];
    const seeds = {
      '017': [74, 26, 26, 74],
      '024': [0, 0, 0, 0],
      '035': [0, 0, 0, 0],
      '043': [13, 18, 18, 18],
      '049': [27, 0, 1, 30],
      '054': [38, 38, 38, 38],
      '067': [3, 3, 3, 43],
      '075': [9, 6, 6, 7],
      '083': [47, 269, 47, 35],
      '088': [245, 245, 245, 49],
      '097': [2, 19, 55, 2],
      '104': [6, 0, 0, 6],
      '109': [112, 1, 20, 1],
      '117': [39, 39, 39, 39],
      '124': [16, 16, 16, 44],
      '129': [1194, 40, 1617, 40],
      '138': [4, 0, 0, 6],
      '144': [1, 0, 0, 5],
      '149': [42, 0, 15, 0],
      '154': [12054, 71, 71, 263],
      '159': [1, 2, 2, 2],
      '170': [5, 6, 5, 3],
      '175': [0, 0, 0, 0],
      '185': [6, 7, 6, 1],
      '190': [6, 0, 0, 0],
      '199': [16, 3, 3, 3],
      '205': [1, 4, 1, 1],
      '210': [12, 12, 12, 12],
      '216': [17, 1, 14, 1],
    };
    for (final puzzle in puzzles.where(
      (p) => p.difficulty != PuzzleDifficulty.normal,
    )) {
      for (final (i, pace) in stages.indexed) {
        final seed = seeds[puzzle.id]![i];
        expect(
          routeStars(puzzle, pace, seed),
          3,
          reason: '${puzzle.id} ${pace.name}',
        );
      }
    }
  });

  const routes = {
    RefillPace.skilled: [
      ...[4, 1, 2, 1, 1, 0, 1, 1, 0, 0],
      ...[0, 1, 4, 23, 9, 0, 5, 0, 0, 0],
      ...[0, 1, 0, 0, 0, 4, 0, 8, 0, 1],
      ...[0, 0, 1, 3, 0, 4, 7, 0, 8, 2],
      ...[4, 11, 8, 0, 110, 0, 13, 0, 739, 3],
      ...[0, 8, 1, 38, 5, 0, 653, 5, 3, 0],
      ...[0, 0, 0, 30, 150, 2, 3, 1, 0, 3],
      ...[0, 72, 4, 1, 6, 0, 2, 2, 4, 15],
      ...[0, 5, 47, 0, 10, 0, 103, 171, 2, 4],
      ...[0, 4, 4, 1, 1, 4, 2, 1, 5, 10],
      ...[0, 3, 0, 70, 157, 37, 4, 14, 12, 0],
      ...[12, 40, 0, 34, 2, 6, 39, 1, 3, 3],
      ...[0, 1, 1, 0, 39, 1, 0, 1, 686, 7],
      ...[1, 47, 0, 0, 118, 5, 1, 23, 1, 1],
      ...[0, 0, 9, 43, 55, 0, 0, 0, 0, 16],
      ...[0, 3, 1, 46, 12, 1, 4, 1, 1, 4],
      ...[0, 0, 0, 0, 1, 0, 5, 23, 5, 393],
      ...[0, 2, 7, 0, 0, 0, 2, 0, 0, 1],
      ...[0, 0, 10, 4, 47, 0, 0, 0, 4, 41],
      ...[0, 0, 1, 1, 2, 3, 1, 0, 3, 3],
      ...[0, 0, 2, 7, 1, 0, 1, 1, 3, 12],
      ...[58, 0, 0, 4, 0, 1, 1, 0, 0, 0],
    ],
    RefillPace.blazing: [
      ...[4, 2, 4, 0, 17, 8, 1, 1, 0, 0],
      ...[0, 0, 5162, 23, 90, 0, 74, 14, 0, 0],
      ...[0, 1, 0, 0, 0, 0, 0, 18, 6, 2],
      ...[0, 5, 10, 0, 0, 4, 22, 24, 5, 12],
      ...[59, 59, 851, 33, 6, 0, 195, 3, 439, 4],
      ...[0, 320, 1, 38, 262, 0, 6251, 1, 4, 3],
      ...[0, 0, 0, 57, 13, 2, 3, 3, 1, 12],
      ...[1, 516, 2, 2, 9, 14, 2, 8, 0, 27],
      ...[0, 384, 400, 38, 3, 0, 3030, 245, 26, 2],
      ...[2, 105, 2, 6, 0, 7, 38, 16, 8, 17],
      ...[0, 2, 4, 70, 3391, 280, 1, 133, 133, 28],
      ...[13, 277, 5, 34, 102, 638, 39, 5, 15, 29],
      ...[0, 0, 1, 16, 3, 1, 0, 1, 1194, 2],
      ...[1, 369, 0, 6, 0, 16, 5, 99, 3, 4],
      ...[0, 0, 32, 43, 76, 1, 0, 0, 42, 39],
      ...[0, 8, 4, 1077, 8, 1, 4, 1, 28, 63],
      ...[0, 0, 5, 0, 1, 0, 33, 22, 31, 23],
      ...[0, 0, 12, 2, 3, 6, 2, 1, 5, 1],
      ...[0, 1, 29, 6, 47, 0, 2, 0, 15, 93],
      ...[0, 1, 0, 4, 50, 23, 4, 8, 16, 6],
      ...[0, 0, 71, 37, 1, 78, 1, 0, 237, 12],
      ...[2, 0, 1, 7, 4, 5, 1, 18, 1, 0],
    ],
    RefillPace.master: [
      ...[4, 2, 4, 0, 17, 8, 1, 1, 0, 0],
      ...[0, 1, 1, 3, 1, 0, 74, 14, 0, 0],
      ...[0, 1, 0, 0, 0, 0, 0, 18, 0, 7],
      ...[0, 5, 0, 0, 0, 4, 22, 0, 5, 5],
      ...[4, 8, 851, 33, 6, 0, 52, 2, 10, 0],
      ...[0, 26, 1, 38, 10, 0, 360, 1, 4, 0],
      ...[0, 0, 4, 15, 5, 2, 3, 0, 1, 5],
      ...[1, 59, 2, 2, 9, 0, 2, 0, 0, 1],
      ...[0, 5, 2769, 12, 18, 0, 0, 245, 3, 2],
      ...[2, 42, 2, 6, 0, 3, 38, 9, 5, 9],
      ...[0, 2, 1, 13, 501, 78, 1, 7, 133, 7],
      ...[2, 14, 5, 34, 26, 11, 39, 1, 3, 6],
      ...[0, 0, 1, 16, 20, 1, 0, 3, 1194, 2],
      ...[1, 53, 0, 3, 0, 18, 1, 14, 7, 4],
      ...[0, 0, 17, 4, 45, 0, 0, 0, 403, 2],
      ...[0, 8, 3, 2935, 8, 0, 4, 3, 28, 64],
      ...[0, 0, 8, 3, 1, 0, 5, 2, 13, 15],
      ...[1, 1, 4, 1, 3, 7, 2, 1, 0, 1],
      ...[0, 0, 10, 6, 12, 0, 1, 0, 4, 6],
      ...[0, 1, 2, 1, 1, 4, 1, 10, 16, 6],
      ...[0, 1, 5, 7, 1, 9, 1, 0, 15, 12],
      ...[957, 0, 0, 7, 4, 17, 1, 0, 3, 2],
    ],
  };
  for (final entry in routes.entries) {
    test('all levels have a three-star route at ${entry.key.name}', () {
      expect(entry.value, hasLength(puzzles.length));
      for (final (i, puzzle) in puzzles.indexed) {
        final seed = entry.value[i];
        if (puzzle.id == '211' && entry.key == RefillPace.blazing) {
          final deal = ElementDeal(
            entry.key.targets(puzzle),
            pace: entry.key,
            refillSeed: puzzle.elements.chooseRefillSeed(Random(seed)),
          );
          const steps =
              'E4;C6 D6 D7;D4 E4 E5 D5 D4;E3 G5 E7 C5 E3;D5 E6 D7 C6 D5;'
              'C6 D6;C5 D5 D7 C7 C5;D4 D5 C5 B5;C2 D2;C3 G3 G4 C4 C3;'
              'A4 D4 D5 A5 A4;A3 B3;F2 G2 G3 F3 F2;H3 H4 G4 F4;'
              'B2 C2 C6 B6 B2;A3 B3 C3';
          for (final path in route(puzzle, steps)) {
            expect(deal.play(path), isTrue, reason: puzzle.id);
          }
          expect(deal.stars, 3, reason: puzzle.id);
          continue;
        }
        expect(routeStars(puzzle, entry.key, seed), 3, reason: puzzle.id);
      }
    });
  }

  test('refill pressure follows the guides on 021 and 023', () {
    for (final (index, stroke, salt, limit) in [
      (20, 'D4 E5 D6 C5 D4', 10, 33),
      (22, 'F2 G2 G3;G3', 10, 33),
    ]) {
      final active = ActiveDeal(
        puzzles[index],
        null,
        history: CampaignPace(saved: ['blazing']),
      );
      final tuned = active.elements.puzzle;
      expect(tuned.limit, limit);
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
      final moves = stroke.split(';');
      for (final move in moves) {
        final free = move.split(' ').map(tuned.size.parseCell).toList();
        expect(normal.play(free), isTrue);
        expect(fast.play(free), isTrue);
      }
      expect(fast.freeMoves, moves.length);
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
