import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/campaign/cascade_audio.dart';
import 'package:tarot_squared/campaign/phase_preview.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/campaign_progress.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_audio.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

import 'saved_board_support.dart';
import 'saved_puzzles.dart';
import 'historical_deal.dart';
import 'replay_deal.dart';
import 'app_test.dart' show english, openPhase, showPhasePreview;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PuzzleCatalog catalog;
  late Artwork art;
  setUpAll(() async {
    catalog = replayCatalog(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    art = await Artwork.load();
  });

  test('the previous free elastic route belongs only to historical replay', () {
    final puzzle = catalog.puzzles[248];
    final prior = catalog.savedDealPuzzle(puzzle, 114);
    final path = 'B2 B3 B4 C4 D4 E4 F4 F3 F2'
        .split(' ')
        .map(puzzle.size.parseCell)
        .toList();
    expect(ReplayDeal(prior, legacyBands: true).play(path), isTrue);
    expect(ElementDeal(puzzle).play(path), isFalse);
  });

  test(
    'elastic goals count pairs on new boards and ends on older deals',
    () async {
      for (final number in [249, 250, 257, 260]) {
        final index = number - 1;
        final puzzle = catalog.puzzles[index];
        final old = ReplayDeal(
          catalog.savedDealPuzzle(puzzle, 90),
          legacyBands: true,
          legacyShapeInterior: true,
        );
        expect(old.level.goals[ElementTile.elastic], 2);
        expect(old.play(old.elasticPaths.first), isTrue);
        expect(old.progress[ElementTile.elastic], 2);
        final ends = puzzle.elements.elasticEnds;
        final pairs = puzzle.elements.goals[ElementTile.elastic]!;
        expect(pairs, greaterThanOrEqualTo(3));
        expect(ends, hasLength(2 * pairs));
        final opening = ElementDeal(puzzle);
        expect(opening.elasticPaths.map((p) => p.first).toSet(), ends);
        for (final route in opening.elasticPaths) {
          expect(opening.inspect(route)?.kind, ElementMove.elastic);
          expect(route.length, opening.distance(route.first, route.last) + 1);
        }
        String? saved;
        Future<void> save(String? value) async => saved = value;
        var active = ActiveDeal(puzzle, save, refillRandom: Random(number));
        for (var count = 1; count <= pairs; count++) {
          final deal = active.elements;
          final path = deal.lesson ?? deal.elasticPaths.first;
          expect(deal.play(path), isTrue);
          active.move(path);
          await active.pending;
          active = HistoricalDeal.restore(saved!, catalog, index, save)!;
          expect(active.elements.board, deal.board);
          expect(active.elements.progress[ElementTile.elastic], count);
          expect(
            active.elements.board.where((t) => t == ElementTile.elastic),
            hasLength(ends.length - 2 * count),
          );
        }
      }
    },
  );
  test(
    'flowers survive a miss and replay the same hits and falls after saving',
    () async {
      for (final (index, p) in catalog.puzzles.indexed) {
        if (p.elements.flowers.isEmpty) continue;
        String? saved;
        Future<void> write(String? value) async {
          saved = value;
        }

        final active = ActiveDeal(p, write, refillRandom: Random(index));
        final deal = active.elements;
        for (final cell in p.elements.flowers) {
          expect(deal.board[cell], ElementTile.flower, reason: p.id);
        }
        final miss = deal
            .options(includeShapes: false, followOptionalGuide: false)
            .firstWhere((m) {
              if (m.path.length != 2 ||
                  m.resolutions.any((wave) => wave.seedFlights.isNotEmpty)) {
                return false;
              }
              final trial = ActiveDeal(
                p,
                null,
                refillRandom: Random(index),
              ).elements;
              return trial.play(m.path) &&
                  trial
                      .options(followOptionalGuide: false)
                      .any((next) => trial.flowers.contains(next.path.last));
            });
        expect(deal.play(miss.path), isTrue);
        expect(deal.flowers, p.elements.flowers, reason: p.id);
        active.move(miss.path);
        final hit = deal
            .options(followOptionalGuide: false)
            .firstWhere((m) => deal.flowers.contains(m.path.last));
        expect(
          hit.resolutions.first.seedFlights[hit.path.last],
          hasLength(3),
          reason: p.id,
        );
        await active.pending;
        final restored = ActiveDeal.restore(saved!, catalog, index, write)!;
        expect(
          restored.elements.inspect(hit.path)!.resolutions.first.seedFlights,
          hit.resolutions.first.seedFlights,
          reason: p.id,
        );
        final sounds = MarkSounds(deal);
        expect(deal.play(hit.path), isTrue);
        expect(sounds.changes(deal), contains(BoardSound.root));
        expect(deal.flowers, isNot(contains(hit.path.last)));
        expect(deal.board[hit.path.last], isNot(ElementTile.flower));
        expect(
          deal.progress[ElementTile.flower],
          p.elements.flowers.length - deal.flowers.length,
        );
        expect(restored.elements.play(hit.path), isTrue);
        restored.move(hit.path);
        await restored.pending;
        final resumed = ActiveDeal.restore(saved!, catalog, index, null)!;
        expect(resumed.elements.board, deal.board, reason: p.id);
        expect(resumed.elements.flowers, deal.flowers);
        expect(resumed.elements.progress, deal.progress);
        resumed.restart();
        expect(resumed.elements.flowers, p.elements.flowers);
      }
    },
  );

  test(
    '013 remembers the same first reveal across two saves and a retry',
    () async {
      final puzzle = catalog.puzzles[12];
      String? saved;
      Future<void> write(String? value) async {
        saved = value;
      }

      final active = ActiveDeal(puzzle, write, refillRandom: Random(58));
      final d = active.elements;
      final path = d.level.suggestions.first;
      expect(d.play(path), isTrue);
      active.move(path);
      await active.pending;
      final revealed = d.board[path.last];
      final current = ActiveDeal.restore(saved!, catalog, 13, write)!;
      expect(current.elements.inscriptions, d.inscriptions);
      expect(current.elements.board, d.board);
      current.checkpoint();
      await current.pending;
      final restored = ActiveDeal.restore(saved!, catalog, 13, null)!;
      final second = d.level.suggestions.last;
      expect(restored.elements.play(second), isTrue);
      expect(restored.elements.board[path.last], revealed);
      expect(restored.elements.progress[ElementTile.scroll], 1);
      restored.restart();
      expect(restored.elements.halfOpenScrolls, isEmpty);
      expect(restored.elements.scrolls, puzzle.elements.scrolls);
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
    final current = HistoricalDeal.restore(saved!, catalog, 12, (value) async {
      saved = value;
    })!;
    current.checkpoint();
    await current.pending;
    final reopened = HistoricalDeal.restore(saved!, catalog, 12, null)!;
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
        HistoricalDeal.restore(jsonEncode(previous), catalog, 12, null),
        isNull,
      );
    }
    previous[4] = 93;
    final earlier = HistoricalDeal.restore(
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
        final previous = savedDealOverrides['$patchVersion'] as Map;
        expect(previous, isNotEmpty);
        var incompatible = 0;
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
                    ...?savedDealOverrides['$v']?[entry.key]
                        as Map<String, dynamic>?,
                }
              : entry.value;
          late final PuzzleDefinition old;
          try {
            old = PuzzleDefinition.fromSavedBoard(
              board,
              allowsDiamonds: version < 80 || int.parse(board['id']) >= 16,
            );
          } on FormatException catch (error) {
            expect(error.message, startsWith('Unknown element tile:'));
            final index = int.parse(entry.key) - 1;
            expect(
              supportsBoard(catalog, catalog.puzzles[index], version),
              isFalse,
            );
            incompatible++;
            continue;
          }
          final index = int.parse(old.id) - 1;
          final puzzle = catalog.puzzles[index];
          final before = ReplayDeal(
            old,
            legacyGoalSupply: version < 86,
            legacyRotation: version < 88,
            legacyIntervals: version < 89,
            legacyLion: version < 110,
            legacyBands: version < 115,
            legacyShapeInterior: version < 116,
            legacyBell: version < 110,
            legacyCardSupply: version < 106,
            legacySpreadRecovery: version < 119,
            legacyShapeRefill: version < 100,
            legacyGilding: version <= 90,
            connectedGilding: version >= 98,
            contactGilding: version >= 108,
            fixedScrolls: version <= 93,
            plainScrolls: version < 109,
            legacyOpeningRules: version < 74,
            legacyAdjacency: version < 80,
            legacyObstacleHits: version < 82,
          );
          final path = before.options().first.path;
          expect(before.play(path), isTrue, reason: old.id);
          String? saved;
          final active = HistoricalDeal.restore(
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
          final resumed = HistoricalDeal.restore(saved!, catalog, index, null)!;
          expect(resumed.elements.board, before.board, reason: old.id);
          expect(resumed.elements.progress, before.progress, reason: old.id);
          expect(resumed.elements.remaining, before.remaining, reason: old.id);
          active.restart();
          await active.pending;
          expect(jsonDecode(saved!)[4], PuzzleCatalog.boardVersion);
          expect(ActiveDeal.isCurrentCheckpoint(saved!), isTrue);
          final fresh = HistoricalDeal.restore(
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
        expect(
          incompatible,
          const {
                56: 6,
                58: 3,
                60: 4,
                62: 61,
                64: 4,
                66: 44,
                70: 16,
                72: 10,
                78: 39,
                80: 113,
              }[version] ??
              0,
        );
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
    final resumed = HistoricalDeal.restore(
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

  test('rotation checkpoints keep the old obstacles until restart', () {
    for (final (id, version, stains, companion) in [
      ('194', 35, 2, true),
      ('194', 36, 2, false),
    ]) {
      final index = int.parse(id) - 1;
      final active = HistoricalDeal.restore(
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

  test('resume reproduces a pending pair cooldown', () async {
    final puzzle = catalog.puzzles[36];
    final liveFirst = 'B2 B3 C3'.split(' ').map(puzzle.size.parseCell).toList();
    String? saved;
    final current = ActiveDeal(puzzle, (value) async => saved = value);
    expect(current.elements.play(liveFirst), isTrue);
    current.move(liveFirst);
    await current.pending;
    final resumed = HistoricalDeal.restore(saved!, catalog, 36, null)!;
    final liveNext = current.elements.options().first.path;
    for (final active in [current, resumed]) {
      expect(active.elements.play(liveNext), isTrue);
    }
    expect(resumed.elements.board, current.elements.board);
  });

  test('Gold saves keep their boards and connected Salt until restart', () {
    for (final (id, version) in [('182', 47)]) {
      final index = int.parse(id) - 1;
      final active = HistoricalDeal.restore(
        '[14,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        index,
        null,
      )!;
      expect(active.elements.level.hasGold, isTrue);
      expect(active.elements.level.hasCompanion, id == '182');
      expect(active.elements.legacyConnectedSalt, isTrue);
      active.restart();
      expect(active.elements.legacyConnectedSalt, isFalse);
      expect(active.elements.board, ElementDeal(catalog.puzzles[index]).board);
      expect(
        active.elements.level.saltEvery,
        catalog.puzzles[index].elements.saltEvery,
      );
    }
  });

  test('saved Salt deals keep their supply and quotas until retry', () {
    for (final (id, version, salt, stock) in [('155', 24, 3, 4)]) {
      final index = int.parse(id) - 1;
      final active = HistoricalDeal.restore(
        '[13,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        index,
        null,
      )!;
      expect(active.elements.level.goals[ElementTile.salt], salt);
      expect(active.elements.level.saltStock, stock);
      expect(active.elements.level.hasCompanion, version == 24);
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
      final active = HistoricalDeal.restore(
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
      }) => HistoricalDeal.restore(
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

  test(
    'an older checkpoint keeps its past refill and uses current rules next',
    () async {
      final source = jsonDecode(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      ) as Map<String, dynamic>;
      final puzzle = replayCatalog(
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
      final active = HistoricalDeal.restore(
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
      final resumed = HistoricalDeal.restore(saved!, puzzle, 0, null)!.elements;
      expect(resumed.board, deal.board);
      expect(resumed.remaining, deal.remaining);
    },
  );

  test(
    'version seven keeps previous square refills through a second save',
    () async {
      final puzzle = catalog.savedDealPuzzle(catalog.puzzles.first, 8);
      final old = ReplayDeal(
        puzzle,
        legacyObstacleHits: true,
        legacyShapeInterior: true,
        legacySquareMoves: 4,
      );
      final current = ReplayDeal(
        puzzle,
        legacyShapeInterior: true,
        legacyObstacleHits: true,
      );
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
      final active = HistoricalDeal.restore(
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
      final restored = HistoricalDeal.restore(
        saved!,
        catalog,
        0,
        null,
      )!.elements;
      expect(restored.board, deal.board);
      expect(restored.legacySquareMoves, 4);
    },
  );

  test(
    'a saved fire keeps its original Salt damage until the next move',
    () async {
      final puzzle = catalog.savedDealPuzzle(catalog.puzzles[28], 15);
      final old = ReplayDeal(
        puzzle,
        legacyFireMoves: 3,
        legacyCardSupply: true,
        legacyConnectedSalt: true,
      );
      final fresh = ReplayDeal(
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
      final active = HistoricalDeal.restore(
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
      final resumed = HistoricalDeal.restore(
        saved!,
        catalog,
        28,
        null,
      )!.elements;
      expect(resumed.legacyFireMoves, 3);
      expect(resumed.board, active.elements.board);
    },
  );

  test('a saved diamond refill survives migration and another save', () async {
    final puzzle = catalog.savedDealPuzzle(catalog.puzzles[17], 42);
    final old = ReplayDeal(
      puzzle,
      legacyShapeInterior: true,
      legacyDiamondMoves: 6,
      legacyCardSupply: true,
    );
    final current = ReplayDeal(
      puzzle,
      legacyShapeInterior: true,
      legacyCardSupply: true,
    );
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
    final active = HistoricalDeal.restore(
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
    final restored = HistoricalDeal.restore(
      saved!,
      catalog,
      17,
      null,
    )!.elements;
    expect(restored.board, old.board);
    expect(restored.legacyDiamondMoves, 6);
  });

  test('013 keeps its saved budget until restart', () {
    final active = HistoricalDeal.restore(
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
    final old = ReplayDeal(
      puzzle,
      legacyObstacleHits: true,
      legacyShapeInterior: true,
      legacyFollowUpMoves: 6,
    );
    final current = ReplayDeal(
      puzzle,
      legacyShapeInterior: true,
      legacyObstacleHits: true,
    );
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
    final active = HistoricalDeal.restore(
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
    final restored = HistoricalDeal.restore(saved!, catalog, 0, null)!.elements;
    expect(restored.board, active.elements.board);
    expect(restored.legacyFollowUpMoves, 6);
    final invalid = jsonDecode(saved!) as List;
    invalid.last = 8;
    expect(
      HistoricalDeal.restore(jsonEncode(invalid), catalog, 0, null),
      isNull,
    );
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
      if (!supportsBoard(catalog, puzzle, version)) continue;
      final active = HistoricalDeal.restore(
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
    final resumed = HistoricalDeal.restore(checkpoint!, catalog, 92, null)!;
    expect(resumed.elements.board, active.elements.board);
    final next = active.elements.options().first.path;
    expect(active.elements.play(next), isTrue);
    expect(resumed.elements.play(next), isTrue);
    expect(resumed.elements.board, active.elements.board);
    expect(resumed.elements.fallRows, active.elements.fallRows);
  });

  test('opening deals keep their earlier goals and doors until restart', () {
    for (final (id, version, goal, quota, home) in [
      ('009', 26, ElementTile.coin, 20, 'E5'),
    ]) {
      final phase = int.parse(id) - 1;
      final active = HistoricalDeal.restore(
        '[13,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        phase,
        null,
      )!;
      final original = active.elements;
      expect(original.level.goals[goal], quota);
      expect(original.puzzle.limit, 36);
      expect(original.puzzle.difficulty, PuzzleDifficulty.normal);
      expect(original.homeCell, original.size.parseCell(home));
      active.restart();
      expect(active.elements.puzzle, catalog.puzzles[phase]);
      expect(active.elements.puzzle, isNot(original.puzzle));
    }
  });

  test('version ten keeps its pace and Salt limit until retry', () async {
    String? saved;
    final active = HistoricalDeal.restore(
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
    final restored = HistoricalDeal.restore(saved!, catalog, 14, null)!;
    expect(restored.elements.board, deal.board);
    restored.restart();
    expect(restored.elements.level.reduceSetup, isTrue);
    expect(restored.elements.level.saltStock, 4);
    expect(restored.elements.puzzle.limit, catalog.puzzles[14].limit);
  });

  test('version 96 gold ends when the puppy restarts without Gilding', () {
    final old = HistoricalDeal.restore(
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
    final before = ReplayDeal(
      catalog.savedDealPuzzle(p, 90),
      legacyCardSupply: true,
      refillSeed: 98,
      legacyShapeInterior: true,
      legacySupply: true,
      legacyGilding: true,
      fixedScrolls: true,
    );
    expect(before.play(path), isTrue);
    String? saved;
    final old = HistoricalDeal.restore(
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
      HistoricalDeal.restore(saved!, catalog, 15, null)!.elements.board,
      before.board,
    );
    old.restart();
    expect(old.elements.legacySupply, isFalse);
    expect(old.elements.play(path), isTrue);
    expect(old.elements.board, isNot((ElementDeal(p)..play(path)).board));
    old.move(path);
    await old.pending;
    expect(ActiveDeal.isCurrentCheckpoint(saved!), isTrue);
    final reopened = HistoricalDeal.restore(saved!, catalog, 15, null)!;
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

        final resumed = HistoricalDeal.restore(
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
    final restored = HistoricalDeal.restore(saved!, catalog, 40, null)!;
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
    final restored = HistoricalDeal.restore(saved!, catalog, 40, null)!;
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
    expect(HistoricalDeal.restore(saved!, catalog, 0, null), isNull);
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
