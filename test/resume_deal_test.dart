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

  test('elastic goals count one pair per move across saves', () async {
    for (final number in [249, 250, 257, 260]) {
      final index = number - 1;
      final puzzle = catalog.puzzles[index];
      final ends = puzzle.elements.elasticEnds;
      final pairs = puzzle.elements.goals[ElementTile.elastic]!;
      expect(pairs, greaterThanOrEqualTo(3));
      expect(ends, hasLength(2 * pairs));
      final opening = ElementDeal(puzzle);
      final visible = ends
          .where((i) => opening.board[i] == ElementTile.elastic)
          .toSet();
      expect(
        visible.length + opening.pendingUnits(ElementTile.elastic) * 2,
        ends.length,
      );
      expect(opening.elasticPaths.map((p) => p.first).toSet(), visible);
      for (final route in opening.elasticPaths) {
        expect(opening.inspect(route)?.kind, ElementMove.elastic);
        expect(route.length, opening.distance(route.first, route.last) + 1);
      }
      String? saved;
      Future<void> save(String? value) async => saved = value;
      var active = ActiveDeal(puzzle, save, refillRandom: Random(number));
      for (var count = 1; count <= pairs; count++) {
        final deal = active.elements;
        while (deal.elasticPaths.isEmpty && !deal.finished) {
          final next = deal
              .options()
              .where((m) => !deal.usesOptionalPower(m))
              .reduce((a, b) => a.cells.length >= b.cells.length ? a : b)
              .path;
          expect(deal.play(next), isTrue);
          active.move(next);
          expect(deal.progress[ElementTile.elastic] ?? 0, count - 1);
        }
        expect(deal.finished, isFalse, reason: puzzle.id);
        final path = deal.lesson ?? deal.elasticPaths.first;
        active.checkpoint();
        await active.pending;
        final restored = ActiveDeal.restore(saved!, catalog, index, save)!;
        expect(deal.play(path), isTrue);
        expect(restored.elements.play(path), isTrue);
        restored.move(path);
        await restored.pending;
        if (deal.finished) {
          expect(count, pairs);
          expect(deal.won, isTrue);
          expect(saved, isNull);
          active = restored;
        } else {
          active = ActiveDeal.restore(saved!, catalog, index, save)!;
        }
        expect(active.elements.board, deal.board);
        expect(active.elements.progress[ElementTile.elastic], count);
        expect(
          active.elements.board.where((t) => t == ElementTile.elastic),
          hasLength(
            ends.length -
                2 * (count + active.elements.pendingUnits(ElementTile.elastic)),
          ),
        );
      }
    }
  });
  test('later Lead, Gold and Mercury deliveries survive resume', () async {
    for (final (number, goal) in [
      (162, ElementTile.lead),
      (186, ElementTile.gold),
      (101, ElementTile.mercury),
    ]) {
      final puzzle = catalog.puzzles[number - 1];
      String? checkpoint;
      final active = ActiveDeal(puzzle, (value) async {
        checkpoint = value;
      }, refillRandom: Random(number));
      final d = active.elements;
      expect(d.pendingUnits(goal), greaterThan(0));
      active.checkpoint();
      await active.pending;
      bool delivered = false;
      while (!d.finished && !delivered) {
        final path = d.lesson ?? d.options(traceDepth: 3).first.path;
        final count = d.pendingUnits(goal);
        final restored = ActiveDeal.restore(
          checkpoint!,
          catalog,
          number - 1,
          null,
        )!.elements;
        expect(restored.pendingUnits(goal), count);
        expect(restored.play(path), isTrue);
        expect(d.play(path), isTrue);
        active.move(path);
        await active.pending;
        expect(restored.board, d.board);
        expect(restored.progress, d.progress);
        expect(restored.pendingUnits(goal), d.pendingUnits(goal));
        if (d.pendingUnits(goal) < count &&
            d.suppliedCells.any((i) => d.board[i] == goal)) {
          delivered = true;
          if (goal.delivery) {
            expect(
              d.suppliedCells
                  .where((i) => d.board[i] == goal)
                  .map(d.size.rowOf),
              everyElement(0),
            );
          }
        }
      }
      expect(delivered, isTrue, reason: puzzle.id);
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
        final opening = deal.flowers.length;
        expect(
          opening + deal.pendingUnits(ElementTile.flower),
          p.elements.flowers.length,
        );
        for (final cell in deal.flowers) {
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
        expect(
          deal.flowers.length + deal.pendingUnits(ElementTile.flower),
          p.elements.flowers.length,
          reason: p.id,
        );
        expect(deal.progress[ElementTile.flower] ?? 0, 0);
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
        expect(deal.progress[ElementTile.flower], greaterThan(0));
        expect(
          deal.flowers.contains(hit.path.last),
          deal.board[hit.path.last] == ElementTile.flower,
        );
        if (deal.flowers.contains(hit.path.last)) {
          expect(
            deal.suppliedCells.contains(hit.path.last) ||
                deal.fallRows.containsKey(hit.path.last),
            isTrue,
          );
        }
        expect(
          deal.progress[ElementTile.flower],
          p.elements.flowers.length -
              deal.flowers.length -
              deal.pendingUnits(ElementTile.flower),
        );
        expect(restored.elements.play(hit.path), isTrue);
        restored.move(hit.path);
        await restored.pending;
        final resumed = ActiveDeal.restore(saved!, catalog, index, null)!;
        expect(resumed.elements.board, deal.board, reason: p.id);
        expect(resumed.elements.flowers, deal.flowers);
        expect(resumed.elements.progress, deal.progress);
        resumed.restart();
        expect(resumed.elements.flowers, ElementDeal(p).flowers);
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
      expect(restored.elements.scrolls, ElementDeal(puzzle).scrolls);
      expect(restored.elements.pendingUnits(ElementTile.scroll), 1);
    },
  );

  test('013 resumes a falling scroll and rejects incompatible saves', () async {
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
    expect(current.elements.scrolls, contains(d.size.parseCell('E4')));
    expect(current.elements.pendingUnits(ElementTile.scroll), 1);
    expect(current.elements.board, d.board);
    final changed = jsonDecode(saved!) as List;
    changed[4] = PuzzleCatalog.boardVersion - 1;
    expect(ActiveDeal.restore(jsonEncode(changed), catalog, 12, null), isNull);
  });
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

  test('resume reproduces a pending pair cooldown', () async {
    final puzzle = catalog.puzzles[36];
    final liveFirst = 'A1 B1 B2'.split(' ').map(puzzle.size.parseCell).toList();
    String? saved;
    final current = ActiveDeal(puzzle, (value) async => saved = value);
    expect(current.elements.play(liveFirst), isTrue);
    current.move(liveFirst);
    await current.pending;
    final resumed = ActiveDeal.restore(saved!, catalog, 36, null)!;
    final liveNext = current.elements.options().first.path;
    for (final active in [current, resumed]) {
      expect(active.elements.play(liveNext), isTrue);
    }
    expect(resumed.elements.board, current.elements.board);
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
        expect(
          resumed.elements.board,
          ElementDeal(puzzle, refillSeed: resumed.elements.refillSeed).board,
        );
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
