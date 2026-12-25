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
      'C2 D2;A3 A4;B4;B3 B4 A4 A5;C4 B4;C4 C3 D3 D4 C4;C3 D3 D2 E2 E1;B2 B1 C1 C2 B2;C4',
    )) {
      expect(d.play(path), isTrue);
    }
    expect(d.board.any((tile) => tile.rank == 3), isFalse);
    for (final path in route(p, 'D2 D1 C1 B1;D4 E4 E5 F5')) {
      expect(d.inspect(path)?.kind, ElementMove.make);
    }
  });

  test('high pace raises suit pressure and keeps rank and Salt recovery', () {
    final suit = puzzles[12];
    final skilled = RefillPace.skilled.targets(suit);
    final blazing = RefillPace.blazing.targets(suit);
    expect([skilled.limit, blazing.limit], [32, 30]);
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
      expect(restored.puzzle.limit, 30);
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
      expect(old.elements.puzzle.limit, 30);
      expect(old.elements.level.goals[ElementTile.wand], 40);
    },
  );

  test(
    'mastery persists across setbacks while retries ease on the failed deal',
    () async {
      List<String>? state;
      final h = CampaignPace(save: (s) async => state = s);
      final normal = puzzles[18], hard = puzzles[34], extra = puzzles[48];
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
      '043': 3,
      '054': 2,
      '075': 1,
      '088': 0,
      '129': 15,
      '104': 8,
      '124': 0,
      '138': 2,
      '144': 0,
      '154': 0,
      '159': 0,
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

  test('three-star routes survive every stage of Master retries', () {
    const stages = [
      RefillPace.retryClose,
      RefillPace.retry,
      RefillPace.retryAgainClose,
      RefillPace.retryAgain,
    ];
    const seeds = {
      '017': [1381, 155, 155, 73],
      '024': [0, 0, 0, 0],
      '035': [20, 11, 11, 24],
      '043': [552, 57, 68, 27],
      '049': [320, 8, 73, 30],
      '054': [171, 234, 234, 85],
      '067': [258, 43, 23, 43],
      '075': [0, 5, 1, 4],
      '083': [787, 33, 0, 33],
      '088': [21, 138, 138, 0],
      '097': [185, 23, 55, 23],
      '104': [133, 30, 30, 14],
      '109': [32, 11, 1, 1],
      '117': [422, 21, 14, 14],
      '124': [0, 2, 0, 0],
      '129': [208, 201, 5, 77],
      '138': [31, 2, 2, 7],
      '144': [5, 3, 3, 1],
      '149': [205, 48, 12, 12],
      '154': [0, 0, 0, 0],
      '159': [0, 0, 0, 0],
      '170': [0, 0, 0, 0],
      '175': [9, 3, 3, 1],
    };
    for (final puzzle in puzzles.where(
      (p) => p.difficulty != PuzzleDifficulty.normal,
    )) {
      for (final (i, pace) in stages.indexed) {
        final seed = seeds[puzzle.id]![i];
        final result = playBlind(
          puzzle,
          BlindPlayer(Persona.expert, seed),
          history: CampaignPace(saved: [pace.name]),
          refillSeed: puzzle.elements.chooseRefillSeed(Random(seed)),
          recordChoices: false,
        );
        expect(result.stars, 3, reason: '${puzzle.id} ${pace.name}');
      }
    }
  });

  const routes = {
    RefillPace.skilled: [
      ...[4, 0, 3, 1, 0, 0, 1, 1, 0, 0],
      ...[0, 0, 6, 23, 9, 0, 73, 1, 0, 0],
      ...[0, 0, 0, 0, 0, 4, 0, 8, 0, 7],
      ...[0, 0, 23, 3, 32, 1, 7, 1, 4, 2],
      ...[10, 7, 215, 1, 1, 0, 14, 2, 161, 3],
      ...[0, 46, 3, 171, 3, 0, 1, 5, 2, 1],
      ...[0, 1, 0, 4, 10, 5, 917, 6, 0, 19],
      ...[0, 8, 2, 0, 1, 0, 2, 0, 1, 0],
      ...[0, 0, 33, 3, 6, 0, 4, 3, 2, 0],
      ...[0, 1, 9, 0, 1, 4, 55, 0, 2, 7],
      ...[0, 2, 0, 301, 42, 2, 1, 5, 3, 4],
      ...[12, 0, 1, 0, 1, 2, 422, 1, 3, 3],
      ...[0, 0, 0, 3, 5, 1, 1, 5, 5, 2],
      ...[1, 1, 0, 0, 10, 3, 0, 17, 2, 1],
      ...[0, 0, 0, 2, 0, 0, 0, 0, 31, 0],
      ...[0, 1, 0, 0, 2, 0, 0, 0, 0, 0],
      ...[0, 0, 1, 0, 0, 0, 0, 0, 1, 0],
      ...[0, 0, 0, 0, 3, 0, 0, 0, 0, 0],
    ],
    RefillPace.blazing: [
      ...[4, 0, 2, 0, 0, 8, 1, 1, 0, 0],
      ...[0, 2, 1109, 23, 346, 0, 1381, 2, 0, 0],
      ...[0, 0, 0, 0, 0, 0, 0, 18, 6, 12],
      ...[0, 5, 176, 9, 862, 0, 22, 24, 124, 26],
      ...[199, 42, 1735, 33, 89, 0, 195, 1, 814, 0],
      ...[0, 320, 4, 192, 99, 0, 0, 11, 6, 1],
      ...[0, 1, 4, 37, 721, 2, 2360, 9, 19, 19],
      ...[1, 21, 0, 2, 5, 14, 2, 0, 10, 17],
      ...[0, 5, 787, 14, 0, 0, 10, 17, 3, 4],
      ...[2, 45, 13, 3, 0, 3, 185, 2, 2, 17],
      ...[0, 3, 3, 2725, 1405, 114, 21, 138, 169, 250],
      ...[3, 18, 2, 3, 82, 3, 422, 4, 5029, 0],
      ...[0, 3, 5, 2, 39, 3, 3, 7, 226, 6],
      ...[0, 1, 0, 0, 7, 3, 0, 166, 36, 1],
      ...[0, 30, 2, 6, 0, 1, 2, 298, 0, 1],
      ...[0, 3, 0, 0, 2, 0, 1, 15, 3, 6],
      ...[0, 0, 0, 0, 0, 0, 0, 0, 1, 0],
      ...[0, 1, 3, 0, 9, 1, 0, 0, 0, 3],
    ],
    RefillPace.master: [
      ...[4, 0, 2, 0, 0, 8, 1, 1, 0, 0],
      ...[0, 1, 7, 10, 4, 0, 1381, 0, 0, 0],
      ...[0, 0, 0, 0, 0, 0, 0, 18, 0, 7],
      ...[0, 5, 48, 5, 20, 0, 22, 0, 3, 6],
      ...[16, 42, 1735, 33, 5, 0, 12, 1, 320, 0],
      ...[0, 26, 4, 192, 99, 0, 0, 4, 6, 1],
      ...[0, 1, 4, 37, 721, 2, 474, 9, 19, 10],
      ...[1, 8, 0, 2, 5, 0, 2, 0, 10, 123],
      ...[0, 5, 787, 14, 0, 0, 7, 21, 2, 4],
      ...[2, 3, 13, 1, 0, 3, 185, 0, 2, 9],
      ...[0, 3, 0, 2725, 173, 9, 16, 11, 40, 250],
      ...[2, 18, 2, 3, 82, 2, 422, 0, 5029, 0],
      ...[0, 3, 3, 2, 2, 0, 3, 3, 226, 0],
      ...[0, 1, 0, 0, 7, 3, 0, 31, 6, 1],
      ...[0, 2, 0, 1, 0, 1, 2, 248, 205, 1],
      ...[0, 3, 0, 0, 2, 0, 1, 3, 0, 6],
      ...[0, 0, 0, 0, 0, 0, 0, 0, 1, 0],
      ...[1, 1, 1, 0, 9, 1, 0, 0, 0, 1],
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
    for (final (index, stroke, salt, limit) in [
      (20, 'D4 E5 D6 C5 D4', 12, 33),
      (22, 'B2 C2', 14, 31),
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
