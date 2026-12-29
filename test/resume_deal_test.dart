import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/campaign/phase_preview.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/campaign_progress.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show english, openPhase, showPhasePreview;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PuzzleCatalog catalog;
  late Artwork art;
  setUpAll(() async {
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    art = await Artwork.load();
  });

  test(
    'elastic goals count pairs on new boards and ends on older deals',
    () async {
      for (final number in [249, 250, 257, 260]) {
        final index = number - 1;
        final puzzle = catalog.puzzles[index];
        final old = ElementDeal(catalog.savedDealPuzzle(puzzle, 90));
        expect(old.level.goals[ElementTile.elastic], 2);
        expect(old.play(old.elasticPaths.first), isTrue);
        expect(old.progress[ElementTile.elastic], 2);
        final ends = puzzle.elements.elasticEnds;
        expect(ends, hasLength(6));
        expect(puzzle.elements.goals[ElementTile.elastic], 3);
        for (final start in ends) {
          final d = ElementDeal(puzzle);
          final routes = d.elasticPaths.where((path) => path.first == start);
          expect(
            routes.map((path) => path.last).toSet(),
            ends.difference({start}),
          );
        }
        String? saved;
        Future<void> save(String? value) async => saved = value;
        var active = ActiveDeal(puzzle, save, refillRandom: Random(number));
        for (var count = 1; count <= 3; count++) {
          final deal = active.elements;
          final path = deal.elasticPaths.last;
          expect(deal.play(path), isTrue);
          active.move(path);
          await active.pending;
          active = ActiveDeal.restore(saved!, catalog, index, save)!;
          expect(active.elements.board, deal.board);
          expect(active.elements.progress[ElementTile.elastic], count);
          expect(
            active.elements.board.where((t) => t == ElementTile.elastic),
            hasLength(6 - 2 * count),
          );
        }
      }
    },
  );
  test('013 resumes a falling scroll and keeps earlier deals fixed', () async {
    final puzzle = catalog.puzzles[12];
    String? saved;
    final active = ActiveDeal(puzzle, (value) async {
      saved = value;
    });
    final d = active.elements;
    final path = 'C2 E2 E3 C3 C2'.split(' ').map(d.size.parseCell).toList();
    expect(d.play(path), isTrue);
    active.move(path);
    await active.pending;
    expect(jsonDecode(saved!)[4], PuzzleCatalog.boardVersion);
    final current = ActiveDeal.restore(saved!, catalog, 12, (value) async {
      saved = value;
    })!;
    current.checkpoint();
    await current.pending;
    final reopened = ActiveDeal.restore(saved!, catalog, 12, null)!;
    expect(reopened.elements.scrolls, d.scrolls);
    expect(reopened.elements.board, d.board);
    expect(reopened.elements.halfOpenScrolls, d.halfOpenScrolls);
    expect(current.elements.scrolls, contains(d.size.parseCell('C3')));
    expect(current.elements.scrolls, contains(d.size.parseCell('B2')));
    expect(current.elements.board, d.board);
    final previous = jsonDecode(saved!) as List;
    for (final version in [91, 92]) {
      previous[4] = version;
      expect(
        ActiveDeal.restore(jsonEncode(previous), catalog, 12, null),
        isNull,
      );
    }
    previous[4] = 93;
    final earlier = ActiveDeal.restore(
      jsonEncode(previous),
      catalog,
      12,
      null,
    )!;
    expect(earlier.elements.scrolls, {d.size.parseCell('E4')});
    expect(earlier.elements.level.suggestions, isEmpty);
    earlier.restart();
    expect(earlier.elements.level.suggestions, hasLength(2));
    expect(earlier.elements.play(path), isTrue);
    expect(earlier.elements.scrolls, current.elements.scrolls);
  });

  for (final version in [
    56,
    58,
    60,
    62,
    64,
    66,
    68,
    70,
    72,
    78,
    80,
    82,
    83,
    84,
    85,
    86,
    88,
    89,
    90,
    93,
    94,
    95,
    96,
    98,
    100,
    101,
    105,
  ]) {
    test(
      'historical replay of version $version switches to the current board on restart',
      () async {
        final source = jsonDecode(
          await rootBundle.loadString(PuzzleCatalog.assetPath),
        );
        final patchVersion = version == 96 ? 98 : version;
        final previous = source['savedDealOverrides']['$patchVersion'] as Map;
        final previousChapters = catalog.puzzles.takeWhile(
          (p) => !p.scene.isStrength,
        );
        if (version >= 82) {
          expect(previous, isNotEmpty);
        } else if (version == 80) {
          expect(previous.keys, containsAll(['001', '003', '009']));
        } else if (version == 78) {
          expect(previous.keys, containsAll(['081', '146', '164', '234']));
        } else if (version == 56) {
          expect(
            previous.keys,
            containsAll(
              previousChapters
                  .where(
                    (p) => catalog
                        .savedDealPuzzle(p, 61)
                        .elements
                        .facing
                        .isNotEmpty,
                  )
                  .map((p) => p.id),
            ),
          );
        } else if (version == 58) {
          expect(previous.keys, containsAll(['176', '178', '182', '206']));
        } else if (version == 62) {
          expect(previous.keys, containsAll(['056', '176', '212', '231']));
        } else if (version == 64) {
          expect(
            previous.keys,
            unorderedEquals(
              previousChapters
                  .where(
                    (p) =>
                        catalog.savedDealPuzzle(p, 66).elements.bellCell >= 0,
                  )
                  .map((p) => p.id),
            ),
          );
        } else if (version == 66) {
          expect(previous.keys, contains('081'));
        } else if (version == 72) {
          expect(previous.keys, contains('071'));
        } else if (version == 70) {
          expect(
            previous.keys,
            unorderedEquals(
              previousChapters
                  .where(
                    (p) => catalog
                        .savedDealPuzzle(p, 78)
                        .elements
                        .vines
                        .isNotEmpty,
                  )
                  .map((p) => p.id),
            ),
          );
        } else if (version == 68) {
          expect(
            previous.keys,
            unorderedEquals(
              previousChapters
                  .where(
                    (p) => catalog
                        .savedDealPuzzle(p, 70)
                        .elements
                        .hasObstacleCounter,
                  )
                  .map((p) => p.id),
            ),
          );
        } else {
          expect(
            previous.keys,
            containsAll(['113', '223', '225', '228', '233', '236']),
          );
        }
        for (final entry in previous.entries) {
          final board = version >= 88
              ? {
                  ...source['puzzles'][int.parse(entry.key) - 1]
                      as Map<String, dynamic>,
                  for (
                    var v = PuzzleCatalog.boardVersion - 1;
                    v >= version;
                    v--
                  )
                    ...?source['savedDealOverrides']['$v']?[entry.key]
                        as Map<String, dynamic>?,
                }
              : entry.value;
          final old = PuzzleDefinition.fromSavedBoard(
            board,
            allowsDiamonds: version < 80 || int.parse(board['id']) >= 16,
          );
          final index = int.parse(old.id) - 1;
          final puzzle = catalog.puzzles[index];
          final before = ElementDeal(
            old,
            legacyGoalSupply: version < 86,
            legacyRotation: version < 88,
            legacyIntervals: version < 89,
            legacyCardSupply: version < 106,
            legacyShapeRefill: version < 100,
            legacyGilding: version <= 90,
            connectedGilding: version >= 98,
            fixedScrolls: version <= 93,
            legacyOpeningRules: version < 74,
            legacyAdjacency: version < 80,
            legacyObstacleHits: version < 82,
          );
          final path = before.options().first.path;
          expect(before.play(path), isTrue, reason: old.id);
          String? saved;
          final active = ActiveDeal.restore(
            jsonEncode([
              index < 10 ? 18 : 15,
              old.id,
              [
                [path, false, false],
              ],
              null,
              version <= 80 && old.elements.hasCompanion
                  ? version + 1
                  : version,
              0,
              0,
              0,
              0,
              0,
              'standard',
              0,
              0,
              0,
              false,
              if (index < 10) 0,
            ]),
            catalog,
            index,
            (value) async {
              saved = value;
            },
          );
          expect(active, isNotNull, reason: old.id);
          expect(active!.elements.board, before.board, reason: old.id);
          expect(active.elements.progress, before.progress, reason: old.id);
          expect(active.elements.remaining, before.remaining, reason: old.id);
          expect(
            active.elements.level.goals,
            old.elements.goals,
            reason: old.id,
          );
          if (version >= 88) {
            expect(active.elements.level.saltStock, old.elements.saltStock);
            expect(active.elements.level.saltEvery, old.elements.saltEvery);
          }
          expect(active.elements.facing, before.facing, reason: old.id);
          expect(
            active.elements.level.opening,
            before.level.opening,
            reason: old.id,
          );
          final next = before.options().first.path;
          expect(before.play(next), isTrue, reason: old.id);
          expect(active.elements.play(next), isTrue, reason: old.id);
          active.move(next);
          await active.pending;
          expect(
            jsonDecode(saved!)[4],
            version <= 80 && old.elements.hasCompanion ? version + 1 : version,
          );
          expect(ActiveDeal.isCurrentCheckpoint(saved!), isFalse);
          final resumed = ActiveDeal.restore(saved!, catalog, index, null)!;
          expect(resumed.elements.board, before.board, reason: old.id);
          expect(resumed.elements.progress, before.progress, reason: old.id);
          expect(resumed.elements.remaining, before.remaining, reason: old.id);
          active.restart();
          await active.pending;
          expect(jsonDecode(saved!)[4], PuzzleCatalog.boardVersion);
          expect(ActiveDeal.isCurrentCheckpoint(saved!), isTrue);
          final fresh = ActiveDeal.restore(
            saved!,
            catalog,
            index,
            null,
          )!.elements;
          expect(fresh.board, ElementDeal(puzzle).board, reason: old.id);
          expect(fresh.level.goals, puzzle.elements.goals, reason: old.id);
          expect(fresh.facing, puzzle.elements.facing, reason: old.id);
          expect(fresh.stains, puzzle.elements.stains, reason: old.id);
          expect(fresh.vines, puzzle.elements.vines, reason: old.id);
          expect(fresh.fences, puzzle.elements.fences, reason: old.id);
          expect(fresh.remaining, puzzle.limit, reason: old.id);
        }
      },
    );
  }

  test('resume restores the vine and its next turn', () async {
    final puzzle = catalog.puzzles.firstWhere(
      (p) =>
          p.elements.vines.isNotEmpty &&
          p.elements.guide.isEmpty &&
          !p.elements.hasCompanion,
    );
    String? saved;
    final current = ActiveDeal(puzzle, (value) async => saved = value);
    final first = current.elements
        .options()
        .firstWhere(
          (s) =>
              s.kind == ElementMove.trace &&
              !s.firstImpact.any(current.elements.vines.contains),
        )
        .path;
    expect(current.elements.play(first), isTrue);
    current.move(first);
    await current.pending;
    final resumed = ActiveDeal.restore(
      saved!,
      catalog,
      int.parse(puzzle.id) - 1,
      null,
    )!.elements;
    expect(resumed.vines.length, puzzle.elements.vines.length + 1);
    expect(resumed.vines, current.elements.vines);
    final next = current.elements.options().first.path;
    expect(current.elements.play(next), isTrue);
    expect(resumed.play(next), isTrue);
    expect(resumed.vines, current.elements.vines);
  });

  test('a saved deal keeps its opening until the next rotation', () {
    final d = ActiveDeal.restore(
      '[14,"212",[],null,52,0,0,0,0,0,"standard",0,0,0]',
      catalog,
      211,
      null,
    )!;
    final cell = d.elements.size.parseCell('E2');
    expect(d.elements.board[cell], ElementTile.sword);
    d.restart();
    expect(d.elements.board, ElementDeal(catalog.puzzles[211]).board);
  });

  test(
    'pre-reaction deals keep their Mercury lesson and rules until retry',
    () {
      final d = ActiveDeal.restore(
        '[14,"051",[],null,50,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        50,
        null,
      )!;
      final old = d.elements;
      final b6 = old.size.parseCell('B6');
      expect(old.board[b6].grain, isTrue);
      expect(old.play(old.lesson!, showSpread: true), isTrue);
      expect(old.lastSpread!.converted, {b6});
      expect(old.lastSpread!.explosions, {old.size.parseCell('D6')});
      d.restart();
      expect(d.elements.animal, Companion.owlet);
      final current = ElementDeal(catalog.puzzles[51]);
      expect(current.board[current.size.parseCell('B6')], ElementTile.coin);
      expect(current.play(current.lesson!, showSpread: true), isTrue);
      expect(current.lastSpread!.converted, {current.size.parseCell('B6')});
      expect(current.lastSpread!.explosions, isEmpty);
    },
  );

  test('rotation checkpoints keep the old obstacles until restart', () {
    for (final (id, version, stains, companion) in [
      ('147', 36, 0, false),
      ('194', 35, 2, true),
      ('194', 36, 2, false),
    ]) {
      final index = int.parse(id) - 1;
      final active = ActiveDeal.restore(
        '[14,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        index,
        null,
      )!;
      expect(active.elements.stains, hasLength(stains));
      expect(active.elements.level.hasCompanion, companion);
      active.restart();
      expect(active.elements.stains, catalog.puzzles[index].elements.stains);
      expect(
        active.elements.level.hasCompanion,
        catalog.puzzles[index].elements.hasCompanion,
      );
    }
  });

  test(
    'resume reproduces a pending pair cooldown and preserves older deals',
    () async {
      final puzzle = catalog.puzzles[36];
      final liveFirst = 'B2 B3 C3'
          .split(' ')
          .map(puzzle.size.parseCell)
          .toList();
      final first = 'B2 B3 C3 C4'
          .split(' ')
          .map(puzzle.size.parseCell)
          .toList();
      final next = 'C1 B1'.split(' ').map(puzzle.size.parseCell).toList();
      String? saved;
      final current = ActiveDeal(puzzle, (value) async => saved = value);
      expect(current.elements.play(liveFirst), isTrue);
      current.move(liveFirst);
      await current.pending;
      final resumed = ActiveDeal.restore(saved!, catalog, 36, null)!;
      final old = ActiveDeal.restore(
        '[14,"037",[],null,32,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        36,
        null,
      )!;
      expect(old.elements.puzzle.limit, 31);
      expect(old.elements.play(first), isTrue);
      final prior = ActiveDeal.restore(
        '[14,"037",[],null,46,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        36,
        null,
      )!;
      expect(prior.elements.play(first), isTrue);
      expect(old.elements.board, prior.elements.board);
      final liveNext = current.elements.options().first.path;
      for (final active in [current, resumed]) {
        expect(active.elements.play(liveNext), isTrue);
      }
      for (final active in [old, prior]) {
        expect(active.elements.play(next), isTrue);
      }
      expect(resumed.elements.board, current.elements.board);
      expect(prior.elements.board[1].pip, isTrue);
      expect(prior.elements.board[2].isSulfur, isTrue);
      expect(
        old.elements.board.getRange(1, 3),
        everyElement(ElementTile.sulfur),
      );
      old.restart();
      expect(old.elements.puzzle.limit, current.elements.puzzle.limit);
      expect(old.elements.play(liveFirst), isTrue);
      expect(old.elements.play(liveNext), isTrue);
      expect(old.elements.board, current.elements.board);
    },
  );

  test('Gold saves keep their boards and connected Salt until restart', () {
    for (final (id, version) in [('182', 47), ('186', 48)]) {
      final index = int.parse(id) - 1;
      final active = ActiveDeal.restore(
        '[14,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        index,
        null,
      )!;
      expect(active.elements.level.hasGold, isTrue);
      expect(active.elements.level.hasCompanion, id == '182');
      expect(active.elements.legacyConnectedSalt, isTrue);
      if (id == '186') expect(active.elements.level.saltEvery, 5);
      active.restart();
      expect(active.elements.legacyConnectedSalt, isFalse);
      expect(active.elements.board, ElementDeal(catalog.puzzles[index]).board);
      expect(
        active.elements.level.saltEvery,
        catalog.puzzles[index].elements.saltEvery,
      );
    }
  });

  test('saved Salt hits spread until the deal restarts', () {
    final active = ActiveDeal.restore(
      '[14,"011",[],null,48,0,0,0,0,0,"standard",0,0,0]',
      catalog,
      10,
      null,
    )!;
    Set<String> tracedGrains() {
      final d = active.elements;
      for (var i = 0; i < 2; i++) {
        expect(d.play(d.lesson!), isTrue);
      }
      return d.inspect(d.lesson!)!.firstImpact.map(d.size.cellLabel).toSet();
    }

    expect(active.elements.level.goals[ElementTile.salt], 15);
    expect(tracedGrains(), {'B3', 'B4', 'C4'});
    active.restart();
    expect(active.elements.level.goals[ElementTile.salt], 17);
    expect(tracedGrains(), {'B3', 'B4'});
  });

  test('saved Salt deals keep their supply and quotas until retry', () {
    for (final (id, version, salt, stock) in [
      ('011', 22, 13, 4),
      ('014', 22, 4, 3),
      ('022', 24, 8, 3),
      ('035', 22, 9, null),
      ('155', 24, 3, 4),
    ]) {
      final index = int.parse(id) - 1;
      final active = ActiveDeal.restore(
        '[13,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        index,
        null,
      )!;
      expect(active.elements.level.goals[ElementTile.salt], salt);
      expect(active.elements.level.saltStock, stock);
      expect(active.elements.level.hasCompanion, version == 24);
      if (id == '011') {
        expect(active.elements.board.where((t) => t.grain), hasLength(14));
      }
      active.restart();
      expect(active.elements.level, same(catalog.puzzles[index].elements));
      expect((
        active.elements.level.goals[ElementTile.salt],
        active.elements.level.saltStock,
      ), isNot((salt, stock)));
    }
  });

  test('a pre-plan save keeps its numbers and escort until retry', () {
    for (final version in [41, 42]) {
      final active = ActiveDeal.restore(
        '[14,"194",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        193,
        null,
      )!;
      expect(active.elements.level.hasCompanion, version == 41);
      expect(active.elements.level.maxRank, 10);
      expect(active.elements.level.stones, isNotEmpty);
      active.restart();
      expect(active.elements.level.maxRank, 0);
      expect(active.elements.level.hasLead, isTrue);
    }
  });

  test('element rotation preserves the previous board until retry', () {
    final active = ActiveDeal.restore(
      '[14,"116",[],null,40,0,0,0,0,0,"standard",0,0,0]',
      catalog,
      115,
      null,
    )!;
    final original = active.elements.level;
    expect(
      original.goals.keys,
      containsAll([ElementTile.salt, ElementTile.sulfur]),
    );
    active.restart();
    expect(
      active.elements.level.maxRank,
      catalog.puzzles[115].elements.maxRank,
    );
    final revised = catalog.savedDealPuzzle(catalog.puzzles[115], 42).elements;
    expect(
      revised.goals.keys,
      unorderedEquals([ElementTile.four, ElementTile.iron]),
    );
    expect(revised.saltEvery, 0);
    expect(revised.sulfurEvery, 0);
    expect(revised.opening.any((tile) => tile.grain || tile.isSulfur), isFalse);
  });

  test('a saved rank goal becomes a suit goal only on retry', () {
    final active = ActiveDeal.restore(
      '[13,"073",[],null,22,0,0,0,0,0,"standard",0,0,0]',
      catalog,
      72,
      null,
    )!;
    expect(active.elements.level.goals[ElementTile.three], 6);
    expect(active.elements.level.goals, isNot(contains(ElementTile.sword)));
    active.restart();
    expect(
      active.elements.level.goals[ElementTile.sword],
      catalog.puzzles[72].elements.goals[ElementTile.sword],
    );
    expect(active.elements.level.goals, isNot(contains(ElementTile.three)));
  });

  test('pre-escape checkpoints keep ordinary and companion budgets', () {
    for (final version in [20, 21, 23]) {
      final active = ActiveDeal.restore(
        version == 23
            ? '[12,"033",[],null,23,0,0,0,0,0,"standard",0,0]'
            : '[11,"033",[],null,$version,0,0,0,0,0,"standard",0]',
        catalog,
        32,
        null,
      )!;
      expect(active.elements.level.hasCompanion, version != 20);
      expect(active.elements.remaining, {20: 29, 21: 31, 23: 27}[version]);
      active.restart();
      expect(active.elements.level.hasCompanion, isTrue);
      expect(active.elements.remaining, catalog.puzzles[32].limit);
    }
  });

  test('a saved Four keeps its old impact until retry', () async {
    final puzzle = catalog.savedDealPuzzle(catalog.puzzles[30], 15);
    final wall = puzzle.size.parseCell('C3');
    final path = [puzzle.size.parseCell('E3')];
    String? saved;
    final active = ActiveDeal.restore(
      jsonEncode([
        10,
        '031',
        [
          [path, false, false],
        ],
        null,
        15,
        0,
        0,
        0,
        0,
        0,
        'standard',
      ]),
      catalog,
      30,
      (value) async => saved = value,
    )!;
    expect(active.elements.wallStrengthAt(wall), 0);
    active.checkpoint();
    await active.pending;
    final resumed = ActiveDeal.restore(saved!, catalog, 30, null)!;
    expect(resumed.elements.wallStrengthAt(wall), 0);
    expect(resumed.elements.legacyStoneMoves, resumed.elements.moves);
    resumed.restart();
    expect(resumed.elements.board, ElementDeal(catalog.puzzles[30]).board);
    final revised = ElementDeal(puzzle);
    expect(revised.play(path), isTrue);
    expect(revised.wallStrengthAt(wall), 2);
  });

  test('out-of-order wins keep skipped deals and their rewards unearned', () {
    final puzzles = catalog.puzzles;
    final initial = CampaignProgress(catalog, 0, const {});
    final ahead = initial.record(puzzles[2], 2);
    expect(ahead.checkpoint, '001');
    expect(ahead.completed, [puzzles[2]]);
    expect(ahead.unlocked(1), isFalse);
    expect(ahead.unlocked(2), isTrue);
    expect(ahead.unlocked(3), isTrue);
    expect(ahead.unlocked(4), isFalse);
    final restored = CampaignProgress(
      catalog,
      catalog.unlockedIndex(ahead.checkpoint),
      ahead.stars,
    );
    expect(restored.record(puzzles[2], 1), same(restored));
    final improved = restored.record(puzzles[2], 3);
    expect(improved.stars, {'003': 3});
    final caughtUp = improved.record(puzzles.first, 2).record(puzzles[1], 1);
    expect(caughtUp.checkpoint, '004');
    expect(caughtUp.completed, puzzles.take(3));
    expect(caughtUp.stars['003'], 3);
    final last = CampaignProgress(
      catalog,
      puzzles.length - 2,
      const {},
    ).record(puzzles.last, 2).record(puzzles[puzzles.length - 2], 3);
    expect(catalog.unlockedIndex(last.checkpoint), puzzles.length);
  });

  test(
    'an ahead deal resumes with pace until cleared, then as a replay',
    () async {
      final history = CampaignPace(saved: ['blazing']);
      String? saved;
      final active = ActiveDeal(catalog.puzzles[5], (s) async {
        saved = s;
      }, history: history);
      active.checkpoint();
      await active.pending;
      ActiveDeal? resume({
        bool bypass = false,
        Map<String, int> stars = const {},
      }) => ActiveDeal.restore(
        saved!,
        catalog,
        0,
        null,
        history: history,
        allowLockedLevels: bypass,
        savedStars: stars,
      );
      expect(resume(), isNull);
      expect(resume(bypass: true)!.history, same(history));
      expect(resume(stars: {'005': 2})!.history, same(history));
      expect(resume(stars: {'006': 2})!.history, isNull);
    },
  );

  for (final (id, next) in [('006', '007'), ('013', '014')]) {
    for (final replay in [false, true]) {
      testWidgets(
        'campaign pace follows the frontier on $id with replay=$replay',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(393, 852);
          addTearDown(tester.view.reset);
          final history = CampaignPace(saved: ['blazing']);
          await tester.pumpWidget(
            TarotSquaredApp(
              catalog: catalog,
              artwork: art,
              initialLanguage: 'en',
              initialCardEdition: CardEdition.engraved,
              unlockedPuzzle: replay ? next : id,
              history: history,
            ),
          );
          await showPhasePreview(tester, id);
          final preview = tester
              .widget<PhasePreview>(find.byType(PhasePreview))
              .puzzle;
          final live = catalog.puzzles[int.parse(id) - 1];
          final expected = replay ? live : RefillPace.blazing.targets(live);
          expect(preview.limit, expected.limit);
          expect(preview.elements.goals, expected.elements.goals);
          await tester.tap(find.text(english.play));
          await tester.pumpAndSettle();
          final active = tester
              .widget<ElementPage>(find.byType(ElementPage))
              .active!;
          expect(active.elements.puzzle.limit, preview.limit);
          expect(active.elements.level.goals, preview.elements.goals);
          expect(active.history, replay ? isNull : same(history));
          expect(
            active.elements.pace,
            replay ? RefillPace.standard : RefillPace.blazing,
          );
        },
      );
    }
  }

  test('adaptive refill differences survive resume and retry', () async {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '027');
    String? saved;
    final adaptive = ActiveDeal.restore(
      '[13,"027",[],null,22,0,0,0,0,0,"standard",0,0,0]',
      catalog,
      26,
      (value) async {
        saved = value;
      },
    )!;
    String? legacySave;
    final standard = ActiveDeal.restore('[1,"027",[]]', catalog, 26, (
      value,
    ) async {
      legacySave = value;
    })!;
    final opening = ['A3 B3 C3 D3 E3', 'E3', 'B4 C4', 'B1 C1'];
    for (final (i, stroke) in opening.indexed) {
      final path = stroke.split(' ').map(puzzle.size.parseCell).toList();
      expect(adaptive.elements.play(path), isTrue);
      expect(standard.elements.play(path), isTrue);
      adaptive.move(path);
      standard.move(path);
      if (i < opening.length - 1) {
        expect(adaptive.elements.board, standard.elements.board);
      }
    }
    expect(adaptive.elements.board, isNot(standard.elements.board));
    expect(adaptive.elements.progress, standard.elements.progress);
    await adaptive.pending;
    final restored = ActiveDeal.restore(saved!, catalog, 26, null)!;
    expect(restored.elements.board, adaptive.elements.board);
    expect(restored.elements.legacyRefills, isFalse);
    await standard.pending;
    final legacy = ActiveDeal.restore(legacySave!, catalog, 26, null)!;
    expect(legacy.elements.board, standard.elements.board);
    legacy.restart();
    expect(legacy.elements.legacyRefills, isFalse);
    restored.restart();
    expect(restored.elements.board, puzzle.elements.opening);
    expect(restored.elements.legacyRefills, isFalse);
  });

  test(
    'an older checkpoint keeps its past refill and uses current rules next',
    () async {
      final source = jsonDecode(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      ) as Map<String, dynamic>;
      final puzzle = PuzzleCatalog.parse(
        jsonEncode({
          ...source,
          'savedDealOverrides': {},
          'diamondFrom': '022',
          'puzzles': [
            {
              'id': '022',
              'scene': 'acrossTheWeir',
              'textKey': 'slackWater',
              'board': ['WOCSO', 'COWOC', 'WWOWS', 'CSWCC', 'SWCCC'],
              'goals': {'W': 18, 'C': 12},
              'seed': 10,
              'maxRank': 0,
              'saltEvery': 0,
              'foolArrival': 1,
              'magicianArrival': 3,
              'lesson': [],
              'moves': 30,
            },
          ],
        }),
      );
      final size = puzzle.puzzles.single.size;
      final past = ['E4', 'E5'].map(size.parseCell).toList();
      final next = ['C2', 'D3', 'C4', 'B3', 'C2'].map(size.parseCell).toList();
      String? saved;
      final active = ActiveDeal.restore(
        jsonEncode([
          3,
          '022',
          [
            [past, false, false],
          ],
        ]),
        puzzle,
        0,
        (value) async => saved = value,
      )!;
      final deal = active.elements;
      expect(deal.board, contains(ElementTile.fool));
      expect(deal.board, isNot(contains(ElementTile.magician)));
      expect(deal.play(next), isTrue);
      expect(deal.arrivals, 9);
      expect(deal.board, isNot(contains(ElementTile.magician)));
      active.move(next);
      await active.pending;
      final resumed = ActiveDeal.restore(saved!, puzzle, 0, null)!.elements;
      expect(resumed.board, deal.board);
      expect(resumed.remaining, deal.remaining);
    },
  );

  test(
    'version five replays the old diamond and switches to full sweeps',
    () async {
      final puzzle = catalog.puzzles[15];
      final path = puzzle.elements.guide.first;
      String? saved;
      final active = ActiveDeal.restore(
        jsonEncode([
          5,
          '016',
          [
            [path, false, false],
          ],
          null,
          5,
          0,
        ]),
        catalog,
        15,
        (value) async => saved = value,
      )!;
      final deal = active.elements;
      expect(deal.arrivals, 3);
      final diamond = deal.options().firstWhere(
        (m) => m.kind == ElementMove.diamond,
      );
      final suit = deal.board[diamond.path.first];
      expect(
        diamond.cells,
        containsAll([
          for (final (i, tile) in deal.board.indexed)
            if (tile == suit) i,
        ]),
      );
      expect(deal.play(diamond.path), isTrue);
      active.move(diamond.path);
      await active.pending;
      expect(
        ActiveDeal.restore(saved!, catalog, 15, null)!.elements.board,
        deal.board,
      );
    },
  );

  test(
    'version six restores Salt history then resumes normal ageing',
    () async {
      final size = catalog.puzzles[17].size;
      List<int> path(String step) =>
          step.split(' ').map(size.parseCell).toList();
      final actions = [
        for (final step in [
          'G7 G6 G5',
          'E7 E6 E5 F5',
          'D5 E6 D7 C6 D5',
          'D2 D3 C3',
          'D7 D6 D5',
        ])
          [path(step), false, false],
      ];
      String? saved;
      final active = ActiveDeal.restore(
        jsonEncode([6, '018', actions, null, 6, 0, 0]),
        catalog,
        17,
        (value) async => saved = value,
      )!;
      final deal = active.elements;
      final grain = size.parseCell('B3');
      expect(deal.board[grain], ElementTile.salt);
      for (final step in ['H3 H2', 'F3 F2 F1']) {
        final route = path(step);
        expect(deal.play(route), isTrue);
        active.move(route);
      }
      expect(deal.board[grain], ElementTile.semi);
      await active.pending;
      expect(
        ActiveDeal.restore(saved!, catalog, 17, null)!.elements.board,
        deal.board,
      );
    },
  );

  test(
    'version seven keeps previous square refills through a second save',
    () async {
      final puzzle = catalog.savedDealPuzzle(catalog.puzzles.first, 8);
      final old = ElementDeal(
        puzzle,
        legacyObstacleHits: true,
        legacySquareMoves: 4,
      );
      final current = ElementDeal(puzzle, legacyObstacleHits: true);
      final actions = <List<Object>>[];
      for (final step in [
        'A4 B4',
        'A2 C2 C4 A4 A2',
        'A2 F2 F4 A4 A2',
        'D3 E3 E6 D6 D3',
      ]) {
        final path = step.split(' ').map(puzzle.size.parseCell).toList();
        expect(old.play(path), isTrue);
        expect(current.play(path), isTrue);
        actions.add([path, false, false]);
      }
      expect(old.board, isNot(current.board));
      String? saved;
      final active = ActiveDeal.restore(
        jsonEncode([7, '001', actions, null, 8, 0, 0, 0]),
        catalog,
        0,
        (value) async => saved = value,
      )!;
      final deal = active.elements;
      expect(deal.board, old.board);
      expect(deal.legacySquareMoves, 4);
      final next = deal.options().first.path;
      expect(deal.play(next), isTrue);
      active.move(next);
      await active.pending;
      final restored = ActiveDeal.restore(saved!, catalog, 0, null)!.elements;
      expect(restored.board, deal.board);
      expect(restored.legacySquareMoves, 4);
    },
  );

  test(
    'a saved fire keeps its original Salt damage until the next move',
    () async {
      final puzzle = catalog.savedDealPuzzle(catalog.puzzles[28], 15);
      final old = ElementDeal(
        puzzle,
        legacyFireMoves: 3,
        legacyCardSupply: true,
        legacyConnectedSalt: true,
      );
      final fresh = ElementDeal(
        puzzle,
        legacyConnectedSalt: true,
        legacyCardSupply: true,
        legacyInteractions: true,
      );
      final actions = <List<Object>>[];
      for (final step in ['B4', 'D2 D1 C1 C2', 'C6 C5 D5 D4 E4']) {
        final path = step.split(' ').map(puzzle.size.parseCell).toList();
        expect(old.play(path), isTrue);
        expect(fresh.play(path), isTrue);
        actions.add([path, false, false]);
      }
      expect(old.board, isNot(fresh.board));
      String? saved;
      final active = ActiveDeal.restore(
        jsonEncode([9, '029', actions, null, 15, 0, 0, 0, 0, 0]),
        catalog,
        28,
        (value) async => saved = value,
      )!;
      expect(active.elements.board, old.board);
      final next = old.options().first.path;
      expect(active.elements.play(next), isTrue);
      active.move(next);
      await active.pending;
      final resumed = ActiveDeal.restore(saved!, catalog, 28, null)!.elements;
      expect(resumed.legacyFireMoves, 3);
      expect(resumed.board, active.elements.board);
    },
  );

  test('a saved diamond refill survives migration and another save', () async {
    final puzzle = catalog.savedDealPuzzle(catalog.puzzles[17], 42);
    final old = ElementDeal(
      puzzle,
      legacyDiamondMoves: 6,
      legacyCardSupply: true,
    );
    final current = ElementDeal(puzzle, legacyCardSupply: true);
    final actions = <List<Object>>[];
    for (final step in [
      'B5 C5 C4',
      'A3 B3',
      'G5 G6',
      'F6 E6',
      'F6 F5',
      'G5 F5',
    ]) {
      final path = step.split(' ').map(puzzle.size.parseCell).toList();
      expect(old.play(path), isTrue);
      expect(current.play(path), isTrue);
      actions.add([path, false, false]);
    }
    expect(old.board, isNot(current.board));
    String? saved;
    final active = ActiveDeal.restore(
      jsonEncode([9, '018', actions, null, 15, 0, 0, 0, 0, 0]),
      catalog,
      17,
      (value) async => saved = value,
    )!;
    expect(active.elements.board, old.board);
    final next = old.options().first.path;
    expect(old.play(next), isTrue);
    expect(active.elements.play(next), isTrue);
    active.move(next);
    await active.pending;
    final restored = ActiveDeal.restore(saved!, catalog, 17, null)!.elements;
    expect(restored.board, old.board);
    expect(restored.legacyDiamondMoves, 6);
  });

  test('013 keeps its saved budget until restart', () {
    final active = ActiveDeal.restore(
      '[15,"013",[],null,44,0,0,0,0,0,"standard",0,0,0,false]',
      catalog,
      12,
      null,
    )!;
    expect(active.elements.puzzle.limit, 35);
    active.restart();
    expect(active.elements.puzzle.limit, catalog.puzzles[12].limit);
  });

  test('old opening refills survive a move and a second save', () async {
    final puzzle = catalog.savedDealPuzzle(catalog.puzzles.first, 80);
    final old = ElementDeal(
      puzzle,
      legacyObstacleHits: true,
      legacyFollowUpMoves: 6,
    );
    final current = ElementDeal(puzzle, legacyObstacleHits: true);
    final actions = <List<Object>>[];
    for (final step in [
      'A4 B4',
      'A2 C2 C4 A4 A2',
      'A2 F2 F4 A4 A2',
      'D3 E3 E6 D6 D3',
      'C2 B2 B3',
      'A1 B1 B4 A4 A1',
    ]) {
      final path = step.split(' ').map(puzzle.size.parseCell).toList();
      expect(old.play(path), isTrue);
      expect(current.play(path), isTrue);
      actions.add([path, false, false]);
    }
    expect(old.board, isNot(current.board));
    String? saved;
    final active = ActiveDeal.restore(
      jsonEncode([
        15,
        '001',
        actions,
        null,
        44,
        0,
        0,
        0,
        0,
        0,
        'standard',
        0,
        0,
        0,
        false,
      ]),
      catalog,
      0,
      (value) async => saved = value,
    )!;
    expect(active.elements.board, old.board);
    final next = old.options().first.path;
    expect(active.elements.play(next), isTrue);
    active.move(next);
    await active.pending;
    final restored = ActiveDeal.restore(saved!, catalog, 0, null)!.elements;
    expect(restored.board, active.elements.board);
    expect(restored.legacyFollowUpMoves, 6);
    final invalid = jsonDecode(saved!) as List;
    invalid.last = 8;
    expect(ActiveDeal.restore(jsonEncode(invalid), catalog, 0, null), isNull);
  });

  test('old mixed hits replay only for the saved moves', () async {
    final puzzle = catalog.savedDealPuzzle(catalog.puzzles[24], 9);
    final old = ElementDeal(
      puzzle,
      legacySparkMoves: 2,
      legacyConnectedSalt: true,
    );
    final current = ElementDeal(puzzle);
    final actions = <List<Object>>[];
    for (final path in old.level.guide.take(2)) {
      expect(old.play(path), isTrue);
      expect(current.play(path), isTrue);
      actions.add([path, false, false]);
    }
    expect(old.board, isNot(current.board));
    String? saved;
    final active = ActiveDeal.restore(
      jsonEncode([8, '025', actions, null, 9, 0, 0, 0, 0]),
      catalog,
      24,
      (value) async => saved = value,
    )!;
    final deal = active.elements;
    expect(deal.board, old.board);
    final next = deal.lesson!;
    expect(deal.play(next), isTrue);
    active.move(next);
    await active.pending;
    final restored = ActiveDeal.restore(saved!, catalog, 24, null)!.elements;
    expect(restored.board, deal.board);
    expect(restored.legacySparkMoves, 2);
    expect(restored.legacyFireMoves, 2);
  });

  test('saved deals keep their original hatch lanes until retry', () {
    for (final (index, puzzle) in catalog.puzzles.indexed) {
      if (puzzle.elements.triangles.isEmpty) continue;
      final id = puzzle.id;
      final version = switch (id) {
        '193' => 36,
        '036' || '043' || '055' => 13,
        '004' || '007' || '014' || '019' || '029' || '163' || '173' => 31,
        _ => 14,
      };
      final active = ActiveDeal.restore(
        version >= 31
            ? '[14,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]'
            : '[9,"$id",[],null,$version,0,0,0,0,0]',
        catalog,
        index,
        null,
      )!;
      final original = catalog.savedDealPuzzle(puzzle, version).elements;
      expect(active.elements.level.triangles, original.triangles, reason: id);
      expect(active.elements.stains, original.stains, reason: id);
      active.restart();
      expect(active.elements.level.triangles, isNotEmpty);
    }
  });

  test('an interior slide keeps its supply when resumed mid-deal', () async {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '093');
    String? checkpoint;
    final active = ActiveDeal(puzzle, (value) async {
      checkpoint = value;
    }, refillRandom: Random(93));
    final first = active.elements.options().first.path;
    expect(active.elements.play(first), isTrue);
    active.move(first);
    await active.pending;
    final resumed = ActiveDeal.restore(checkpoint!, catalog, 92, null)!;
    expect(resumed.elements.board, active.elements.board);
    final next = active.elements.options().first.path;
    expect(active.elements.play(next), isTrue);
    expect(resumed.elements.play(next), isTrue);
    expect(resumed.elements.board, active.elements.board);
    expect(resumed.elements.fallRows, active.elements.fallRows);
  });

  test('Salt practice changes only take effect on a fresh deal', () {
    for (final (id, version, quota) in [
      ('020', 74, 8),
      ('021', 74, 9),
      ('022', 75, 11),
      ('023', 74, 9),
      ('023', 76, 9),
    ]) {
      final active = ActiveDeal.restore(
        '[14,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        int.parse(id) - 1,
        null,
      )!;
      final old = active.elements;
      expect(old.level.goals[ElementTile.salt], quota);
      if (id == '021') {
        expect(old.play(old.lesson!), isTrue);
        expect(old.play(old.options().first.path), isTrue);
        expect(old.board, isNot(contains(ElementTile.fool)));
      }
      if (id == '023') {
        for (final path in old.level.guide) {
          expect(old.play(path), isTrue);
        }
        expect(old.progress[ElementTile.salt], 3);
      }
      active.restart();
      expect(
        active.elements.level.goals,
        catalog.puzzles[int.parse(id) - 1].elements.goals,
      );
      if (id == '023') {
        final fresh = active.elements;
        for (final path in fresh.level.guide) {
          expect(fresh.play(path), isTrue);
        }
        expect(fresh.level.goals, catalog.puzzles[22].elements.goals);
      }
    }
  });

  test('opening deals keep their earlier goals and doors until restart', () {
    for (final (id, version, goal, quota, home) in [
      ('009', 26, ElementTile.coin, 20, 'E5'),
      ('017', 26, ElementTile.salt, 6, 'D5'),
      ('021', 25, ElementTile.salt, 9, null),
      ('023', 25, ElementTile.salt, 11, null),
    ]) {
      final phase = int.parse(id) - 1;
      final active = ActiveDeal.restore(
        '[13,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        phase,
        null,
      )!;
      final original = active.elements;
      expect(original.level.goals[goal], quota);
      expect(original.puzzle.limit, 36);
      expect(original.puzzle.difficulty, PuzzleDifficulty.normal);
      if (home != null) {
        expect(original.homeCell, original.size.parseCell(home));
      }
      if (id == '023') {
        expect(original.board[original.size.parseCell('F6')], ElementTile.cup);
      }
      active.restart();
      expect(active.elements.puzzle, catalog.puzzles[phase]);
      expect(active.elements.puzzle, isNot(original.puzzle));
    }
  });

  test('version eleven retains its rank and opening until retry', () {
    final active = ActiveDeal.restore(
      '[9,"017",[],null,11,0,0,0,0,0]',
      catalog,
      16,
      null,
    )!;
    final cell = active.elements.size.parseCell('E4');
    expect(active.elements.level.goals[ElementTile.two], 5);
    expect(active.elements.board[cell].rank, 3);
    active.restart();
    expect(active.elements.level.goals[ElementTile.scroll], 3);
    expect(active.elements.board, ElementDeal(catalog.puzzles[16]).board);
  });

  test('version ten keeps its pace and Salt limit until retry', () async {
    String? saved;
    final active = ActiveDeal.restore(
      '[9,"015",[],3072637405,10,0,0,0,0,0]',
      catalog,
      14,
      (value) async => saved = value,
    )!;
    final deal = active.elements;
    expect(deal.level.reduceSetup, isFalse);
    expect(deal.level.saltStock, 3);
    expect(deal.puzzle.limit, 32);
    for (final stroke in ['F1 F2', 'E2']) {
      final path = stroke.split(' ').map(deal.size.parseCell).toList();
      expect(deal.play(path), isTrue);
      active.move(path);
    }
    await active.pending;
    final restored = ActiveDeal.restore(saved!, catalog, 14, null)!;
    expect(restored.elements.board, deal.board);
    restored.restart();
    expect(restored.elements.level.reduceSetup, isTrue);
    expect(restored.elements.level.saltStock, 4);
    expect(restored.elements.puzzle.limit, catalog.puzzles[14].limit);
  });

  test('an earlier Mercury lesson keeps its original spread until retry', () {
    final original = ElementDeal(
      catalog.savedDealPuzzle(catalog.puzzles[50], 12),
      legacyMercury: true,
      legacyInteractions: true,
    );
    final first = original.lesson!;
    expect(original.play(first, showSpread: true), isTrue);
    expect(original.lastSpread!.converted.length, greaterThan(1));
    final active = ActiveDeal.restore(
      jsonEncode([
        9,
        '051',
        [
          [first, false, false],
        ],
        null,
        12,
        0,
        0,
        0,
        0,
        0,
      ]),
      catalog,
      50,
      null,
    )!;
    expect(active.elements.board, original.board);
    active.restart();
    expect(active.elements.animal, Companion.owlet);
    final current = ElementDeal(catalog.puzzles[51]);
    expect(current.play(current.lesson!, showSpread: true), isTrue);
    expect(current.lastSpread!.converted, {current.size.parseCell('B6')});
    expect(current.play(current.lesson!), isTrue);
  });

  test('the saved Sulfur lesson changes only on retry', () {
    final active = ActiveDeal.restore(
      '[7,"025",[],null,7,0,0,0]',
      catalog,
      24,
      null,
    )!;
    expect(active.elements.level.sulfurLines, isFalse);
    active.restart();
    expect(active.elements.animal, Companion.kitten);
    expect(catalog.puzzles[25].elements.sulfurLines, isTrue);
  });

  test('resuming keeps the saved quota and retry uses the current quota', () {
    final active = ActiveDeal.restore('[2,"013",[]]', catalog, 12, null)!;
    expect(active.elements.level.goals[ElementTile.salt], 6);
    expect(active.elements.puzzle.limit, 35);
    active.restart();
    expect(active.elements.level.goals, catalog.puzzles[12].elements.goals);
    expect(active.elements.puzzle.limit, catalog.puzzles[12].limit);
  });

  test('version 96 gold ends when the puppy restarts without Gilding', () {
    final old = ActiveDeal.restore(
      '[15,"022",[],53,96,0,0,0,0,0,"standard",0,0,0,false]',
      catalog,
      21,
      null,
    )!;
    final route = ['E3', 'E2', 'D2'].map(old.elements.size.parseCell).toList();
    expect(old.elements.gilded, isEmpty);
    expect(old.elements.play(route), isTrue);
    expect(old.elements.gilded, route.toSet());
    old.restart();
    expect(old.elements.gilded, isEmpty);
    expect(old.elements.level.gilding, isFalse);
    expect(old.elements.level.hasCompanion, isTrue);
    expect(old.elements.level.scrolls, hasLength(3));
    final practice = ElementDeal(catalog.puzzles[22]);
    expect(practice.gilded, hasLength(1));
  });

  test('historical replay keeps version 90 guide supply until retry', () async {
    final p = catalog.puzzles[15];
    final path = p.elements.guide.single;
    final before = ElementDeal(
      catalog.savedDealPuzzle(p, 90),
      legacyCardSupply: true,
      refillSeed: 98,
      legacySupply: true,
      legacyGilding: true,
      fixedScrolls: true,
    );
    expect(before.play(path), isTrue);
    String? saved;
    final old = ActiveDeal.restore(
      jsonEncode([
        15,
        p.id,
        [
          [path, false, false],
        ],
        98,
        90,
        0,
        0,
        0,
        0,
        0,
        'standard',
        0,
        0,
        0,
        false,
      ]),
      catalog,
      15,
      (s) async => saved = s,
      refillRandom: Random(21),
    )!;
    expect(old.elements.board, before.board);
    final next = before.options().first.path;
    expect(before.play(next), isTrue);
    expect(old.elements.play(next), isTrue);
    old.move(next);
    await old.pending;
    expect(ActiveDeal.isCurrentCheckpoint(saved!), isFalse);
    expect(
      ActiveDeal.restore(saved!, catalog, 15, null)!.elements.board,
      before.board,
    );
    old.restart();
    expect(old.elements.legacySupply, isFalse);
    expect(old.elements.play(path), isTrue);
    expect(old.elements.board, isNot((ElementDeal(p)..play(path)).board));
    old.move(path);
    await old.pending;
    expect(ActiveDeal.isCurrentCheckpoint(saved!), isTrue);
    final reopened = ActiveDeal.restore(saved!, catalog, 15, null)!;
    expect(reopened.elements.refillSeed, old.elements.refillSeed);
    expect(reopened.elements.board, old.elements.board);
  });

  for (final id in [
    '001',
    '005',
    '011',
    '020',
    '052',
    '142',
    '162',
    '229',
    '249',
  ]) {
    test(
      '$id fresh refill seeds vary from the first fall and survive resume',
      () async {
        final puzzle = catalog.puzzles.firstWhere((p) => p.id == id);
        final random = Random(14);
        String? saved;
        final first = ActiveDeal(puzzle, (value) async {
          saved = value;
        }, refillRandom: random);
        final second = ActiveDeal(puzzle, null, refillRandom: random);
        final originalSeed = first.elements.refillSeed;
        expect(second.elements.refillSeed, isNot(originalSeed));
        expect(first.elements.board, second.elements.board);

        for (final path in puzzle.elements.guide) {
          expect(first.elements.play(path), isTrue);
          expect(second.elements.play(path), isTrue);
          first.move(path);
          if (first.elements.moves == 1) {
            expect(first.elements.board, isNot(second.elements.board));
          }
        }

        final normalMove = first.elements
            .options()
            .firstWhere((m) => m.kind == ElementMove.trace)
            .path;
        expect(first.elements.play(normalMove), isTrue);
        first.move(normalMove);
        expect(first.elements.moves, puzzle.elements.guide.length + 1);
        await first.pending;

        final resumed = ActiveDeal.restore(
          saved!,
          catalog,
          catalog.puzzles.indexOf(puzzle),
          null,
          refillRandom: random,
        )!;
        expect(resumed.elements.board, first.elements.board);
        expect(resumed.elements.refillSeed, originalSeed);
        resumed.restart();
        expect(resumed.elements.refillSeed, isNot(originalSeed));
        expect(resumed.elements.board, puzzle.elements.opening);
      },
    );
  }

  test('leaving after resume refunds the original stock and charge', () async {
    String? saved;
    final active = ActiveDeal(catalog.puzzles[40], (value) async {
      saved = value;
    });
    final opening = ['27', '1', '0'];
    final reserve = ArcanaReserve(saved: opening);
    active.beginReserve(reserve);
    final cell = reserve.placeRandomly(active.elements, ElementTile.fool)!;
    active.place(ElementTile.fool, cell);
    await active.pending;
    final restored = ActiveDeal.restore(saved!, catalog, 40, null)!;
    final next = ArcanaReserve(saved: opening);
    restored.beginReserve(next);
    expect(next.count(ElementTile.fool), 0);
    expect(restored.elements.board, active.elements.board);
    restored.clear();
    expect(next.count(ElementTile.fool), 1);
    expect(next.chance, 27);
  });

  test('a placed reserve card survives without spending it again', () async {
    String? saved;
    final active = ActiveDeal(catalog.puzzles[40], (value) async {
      saved = value;
    });
    final reserve = ArcanaReserve(saved: ['0', '1', 'wheel=1']);
    final deal = active.elements;
    final cell = reserve.placeRandomly(deal, ElementTile.fool)!;
    active.place(ElementTile.fool, cell);
    await active.pending;
    final restored = ActiveDeal.restore(saved!, catalog, 40, null)!;
    expect(restored.elements.board, deal.board);
    expect(reserve.count(ElementTile.fool), 0);
  });

  testWidgets('Play resumes from Home after hearts recover', (tester) async {
    final puzzle = catalog.puzzles[2];
    var now = DateTime.utc(2026);
    String? saved;
    final lives = [
      'v2',
      '${now.add(const Duration(minutes: 20)).millisecondsSinceEpoch}',
    ];
    Future<void> launch() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: puzzle.id,
          savedDeal: saved,
          savedHelp: const ['companion.puppy'],
          saveDeal: (value) async {
            saved = value;
          },
          savedLives: lives,
          lifeClock: () => now,
        ),
      );
      await tester.pumpAndSettle();
    }

    ElementPage page() => tester.widget<ElementPage>(find.byType(ElementPage));
    await launch();
    await openPhase(tester, puzzle.id);
    expect(page().lives.remaining, 4);
    expect(saved, isNotNull);
    final rect = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = rect.width / puzzle.size.columns;
    final gesture = await tester.startGesture(
      rect.topLeft + Offset(.5 * pitch, 3.5 * pitch),
    );
    for (var i = 1; i < 6; i++) {
      await gesture.moveTo(
        rect.topLeft + Offset((i + .5) * pitch, 3.5 * pitch),
      );
    }
    await gesture.up();
    await tester.pumpAndSettle();
    final before = page().active!.elements;
    expect(before.moves, 1);
    expect(find.text(english.puppyHint), findsNothing);
    expect(ActiveDeal.restore(saved!, catalog, 0, null), isNull);
    now = now.add(const Duration(minutes: 21));
    await launch();
    expect(find.byType(ElementPage), findsNothing);
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();
    final after = page().active!.elements;
    expect(find.text(english.puppyHint), findsNothing);
    expect(after, isNot(same(before)));
    expect(after.board, before.board);
    expect(after.progress, before.progress);
    expect(after.remaining, before.remaining);
    expect(page().lives.remaining, 5);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    expect(saved, isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();
    expect(find.byType(ElementPage), findsNothing);
    expect(find.byKey(Key('phase-${puzzle.id}')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
