import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/stroke.dart';

import 'campaign_targets.dart';
import 'blind_calibration.dart';
import 'blind_player.dart';
import 'saved_puzzles.dart';
import 'replay_deal.dart';
import 'mechanic_usage.dart';

class _FirstFall extends ElementDeal {
  _FirstFall(super.puzzle, {required super.refillSeed});

  String? beforeSupport;

  @override
  void supportNextMove(Set<int> incoming) {
    if (incoming.isNotEmpty) beforeSupport ??= board.join();
    super.supportNextMove(incoming);
  }
}

int scoredGoals(ElementDeal deal) => deal.level.goals.entries.fold(
  0,
  (total, goal) => total + (deal.progress[goal.key] ?? 0).clamp(0, goal.value),
);

Iterable<ElementTile> survivingCards(ElementDeal deal) => [
  for (final (cell, tile) in deal.board.indexed)
    if (tile.numbered && (deal.fallRows[cell] ?? 0) <= deal.size.rowOf(cell))
      tile,
];

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = replayCatalog(source);
  final plainFixture = PuzzleDefinition.fromSavedBoard(
    {
      ...savedDealOverrides['80']['022'],
      'goals': <String, dynamic>{'a': 9},
    },
    allowsDiamonds: true,
    companions: false,
  );
  final playable = catalog;
  final variants = catalog.puzzles;
  final draws = Random(38);
  final seeds = <int?>[
    null,
    0,
    0xffffffff,
    for (var i = 0; i < 16; i++) draws.nextInt(1 << 32),
  ];

  test('a refill cannot leave the Hermit as the only move', () {
    final data = jsonDecode(source);
    final row = data['puzzles'].singleWhere((r) => r['id'] == '230');
    for (var v = PuzzleCatalog.boardVersion - 1; v >= 112; v--) {
      if (savedDealOverrides['$v']?['230'] case final Map patch) {
        row.addAll(patch);
      }
    }
    row['board'] = [
      '..WSW..',
      '.IIWIO.',
      'WIt]WCW',
      'CWWZ]tH',
      '[WISWW[',
      'S]CWC[O',
      '.W[CW..',
    ];
    row['moves'] = 32;
    row['goals']['I'] = 5;
    const pace = RefillPace.master;
    final puzzle = pace.targets(
      PuzzleCatalog.parse(jsonEncode(data)).puzzles[229],
    );
    for (final (seed, moves) in [
      (
        1932171135,
        'C4 B4 B5 B6;E1 G3 E5 C3 E1;D1 E1;E6 E7 D7;B6 B7;F4 F5;E6 E5',
      ),
      (
        4161795414,
        'E5 F5 G5;C4 B4 B5 A5;A4 A3 B3;D1 E1 E2;D1 E1 E2;E1 D1 C1 C2',
      ),
    ]) {
      final before = ReplayDeal(
        puzzle,
        pace: pace,
        refillSeed: seed,
        legacyRefillChoices: true,
      );
      final now = ElementDeal(puzzle, pace: pace, refillSeed: seed);
      for (final step in moves.split(';')) {
        final path = step.split(' ').map(puzzle.size.parseCell).toList();
        expect(before.play(path), isTrue);
        expect(now.play(path), isTrue);
      }
      expect(before.options().map((m) => m.kind).toSet(), {
        ElementMove.solitude,
      });
      expect(now.board, contains(ElementTile.hermit));
      final independent = now.options().firstWhere(
        (m) => !now.usesOptionalPower(m),
      );
      expect(now.play(independent.path), isTrue);
    }
  });

  test('recovery with plain Scrolls must not rely on a Pope repeat', () {
    final puzzle = catalog.savedDealPuzzle(catalog.puzzles[134], 112);
    for (final (seed, route) in [
      (
        4247712293,
        'D2 D3 E3;G3 F3 E3;B5 C5 D5;C5;E2 E1 D1;F3 G3;A4 B4 B5;B3 B4 B5;C1 C2 B2 B3;E3;D4 D5 D6;F3 G3;E2 E3 D3;E6 E7;D2 D1 E1;C1 D1;D1 E1;F3 F4;E4 E5;D1 E1 E2;D1 E1;D5 C5;D2 D1;D3 E3;E1 D1 D2',
      ),
      (
        2850266788,
        'D2 D3 E3;G3 F3 E3;C5 B5 B4;C5;F2 E2 D2;C4 C5 D5;B4 A4 A3;E6 E7 D7;E3 D3 C3;E2 E3 D3;A3 A4;E1 E2;A4 A5;F3 F2 E2;F2 F3 G3;B2 C2',
      ),
    ]) {
      final deal = ReplayDeal(puzzle, refillSeed: seed, plainScrolls: true);
      for (final step in route.split(';')) {
        expect(
          deal.play(step.split(' ').map(puzzle.size.parseCell).toList()),
          isTrue,
        );
      }
      expect(deal.board, contains(ElementTile.pope));
      final move = deal.options().firstWhere((m) => !deal.usesOptionalPower(m));
      expect(deal.play(move.path), isTrue);
    }
  });

  test('fresh deals draw from the full range on every board', () {
    final rows = jsonDecode(source)['puzzles'] as List;
    expect(rows.where((row) => row.containsKey('refillSeeds')), isEmpty);
    final random = Random(170), expected = Random(170);
    for (final puzzle in variants) {
      for (var i = 0; i < 64; i++) {
        expect(
          puzzle.elements.chooseRefillSeed(random),
          expected.nextInt(1 << 32),
          reason: puzzle.id,
        );
      }
    }
  });

  test('the first fall varies across the campaign before pair support', () {
    for (final puzzle in variants) {
      final draws = Random(224);
      final boards = <String>{};
      for (var i = 0; i < 24; i++) {
        final deal = _FirstFall(
          puzzle,
          refillSeed: puzzle.elements.chooseRefillSeed(draws),
        );
        while (deal.arrivals == 0 && !deal.finished) {
          final move =
              deal.lesson ??
              deal
                  .options(followOptionalGuide: false)
                  .reduce((a, b) => a.cells.length >= b.cells.length ? a : b)
                  .path;
          expect(deal.play(move), isTrue, reason: puzzle.id);
        }
        expect(deal.arrivals, greaterThan(0), reason: puzzle.id);
        boards.add(deal.beforeSupport ?? deal.board.join());
        if (boards.length > 1) break;
      }
      expect(boards.length, greaterThan(1), reason: puzzle.id);
    }
  });

  test('new intervals affect live arrivals while saved draws reproduce', () {
    final rows = jsonDecode(source)['puzzles'] as List;
    final puzzle = variants.firstWhere((p) => p.id == '016');
    expect(puzzle.elements.randomIntervals, contains(ElementTile.salt));
    final board = Map<String, dynamic>.of(rows[int.parse(puzzle.id) - 1])
      ..remove('randomIntervals');
    final original = PuzzleDefinition.fromSavedBoard(
      board,
      allowsDiamonds: puzzle.allowsDiamonds,
    );
    var varied = false;
    for (final seed in seeds.whereType<int>()) {
      final current = ElementDeal(puzzle, refillSeed: seed);
      final baseline = ElementDeal(original, refillSeed: seed);
      final legacy = ReplayDeal(puzzle, refillSeed: seed, legacySupply: true);
      final saved = ReplayDeal(original, refillSeed: seed, legacySupply: true);
      for (var i = 0; i < 6; i++) {
        final path = saved.options().first.path;
        expect(saved.play(path), isTrue);
        expect(legacy.play(path), isTrue);
        expect(legacy.board, saved.board);
        if (saved.finished) break;
      }
      for (var i = 0; i < 6; i++) {
        final path = baseline.options().first.path;
        expect(baseline.play(path), isTrue);
        expect(current.play(path), isTrue);
        if (baseline.board.join() != current.board.join()) {
          varied = true;
          break;
        }
        if (baseline.finished) break;
      }
    }
    expect(varied, isTrue);
  });

  test(
    'the live catalog enforces both dimensions of the five by five minimum',
    () {
      for (final (width, height) in [(5, 5), (4, 8), (8, 4)]) {
        final board = {
          'id': '001',
          'scene': 'farBank',
          'textKey': 'gatedCrossing',
          'moves': 24,
          'board': List.filled(height, 'W' * width),
          'goals': {'W': 30},
          'seed': 205,
          'foolArrival': 0,
          'maxRank': 0,
          'saltEvery': 0,
          'lesson': <String>[],
        };
        final data = jsonEncode({
          'version': 3,
          'puzzles': [board],
        });
        if (width == 5 && height == 5) {
          expect(replayCatalog(data).puzzles.single.size.columns, 5);
        } else {
          expect(() => replayCatalog(data), throwsFormatException);
          expect(
            PuzzleDefinition.fromSavedBoard(
              board,
              allowsDiamonds: false,
            ).size.rows,
            height,
          );
        }
      }
    },
  );

  test('the first refill varies without breaking compulsory gestures', () {
    for (final puzzle in variants.where((p) => p.compulsoryMoves > 0)) {
      final boards = <String>{};
      for (final seed in seeds.whereType<int>()) {
        for (final pace in RefillPace.values) {
          final deal = ElementDeal(
            pace.targets(puzzle),
            pace: pace,
            refillSeed: seed,
          );
          for (final path in puzzle.elements.guide) {
            expect(
              deal.play(path),
              isTrue,
              reason: '${puzzle.id} $seed $pace ${deal.moves}',
            );
            if (deal.moves == 1 && pace == RefillPace.standard) {
              boards.add(deal.board.join());
            }
          }
          expect(deal.lesson, isNull);
        }
      }
      expect(boards.length, greaterThan(1), reason: puzzle.id);
    }
  });
  bool collection(ElementTile tile) =>
      tile != ElementTile.mercury &&
      !tile.boardMark &&
      !tile.directional &&
      !tile.growingObstacle &&
      !{
        ElementTile.elastic,
        ElementTile.bell,
        ElementTile.stone,
        ElementTile.iron,
      }.contains(tile);

  test('a prepared cascade belongs to its unchanged deal and plays once', () {
    final puzzle = playable.puzzles.firstWhere(
      (p) => ElementDeal(p).options().any((move) => move.cascades),
    );
    final deal = ElementDeal(puzzle);
    final other = ElementDeal(puzzle);
    final route = deal
        .options()
        .firstWhere((move) => move.cascades)
        .path
        .toList();
    final prepared = deal.prepareMove(route)!;
    expect(prepared.stroke.cascades, isTrue);
    expect(other.playPrepared(prepared), isFalse);
    expect(other.play(route), isTrue);
    route.clear();
    expect(deal.playPrepared(prepared), isTrue);
    expect(deal.playPrepared(prepared), isFalse);
    expect(deal.board, other.board);
    expect(deal.progress, other.progress);
    expect(deal.moves, 1);
  });

  test('reserve placement invalidates a pending move', () {
    final deal = ElementDeal(playable.puzzles[235]);
    final pending = deal.prepareMove(deal.options().first.path)!;
    final cell = deal.board.asMap().keys.firstWhere(deal.canPlaceArcana);
    deal.board[cell] = ElementTile.fool;
    expect(deal.playPrepared(pending), isFalse);
    expect(deal.moves, 0);
    expect(deal.board[cell], ElementTile.fool);
  });

  test('seeded sulfur spacing varies and replays exactly on 028', () {
    List<String> patterns(bool legacy) {
      final locations = <String>[];
      for (var seed = 0; seed < 24; seed++) {
        final d = ReplayDeal(
          catalog.puzzles[27],
          refillSeed: seed,
          legacyIntervals: legacy,
        );
        expect(
          d.play('D1 G4 D7 A4 D1'.split(' ').map(d.size.parseCell).toList()),
          isTrue,
        );
        locations.add(
          d.board.indexed
              .where((e) => e.$2.isSulfur)
              .map((e) => e.$1)
              .join(','),
        );
      }
      return locations;
    }

    expect(patterns(true).toSet(), hasLength(1));
    final seeded = patterns(false);
    expect(seeded.toSet().length, greaterThan(1));
    expect(patterns(false), seeded);
  });

  test('the campaign rejects starting quantities below three', () {
    catalog.validateGoalQuantities();
    for (final key in ['C', 'scroll']) {
      for (final quantity in [1, 2]) {
        final data = jsonDecode(source) as Map;
        final puzzles = data['puzzles'] as List;
        final puzzle = puzzles.firstWhere((p) => p['goals'][key] != null);
        puzzle['goals'][key] = quantity;
        if (key == 'scroll') {
          puzzle['scrolls'] = (puzzle['scrolls'] as List)
              .take(quantity)
              .toList();
        }
        final altered = PuzzleCatalog.parse(jsonEncode(data));
        expect(altered.validateGoalQuantities, throwsFormatException);
      }
    }
  });

  test('the campaign rejects a tie introduced by adaptive pace', () {
    final data = jsonDecode(source) as Map;
    final eighth = (data['puzzles'] as List)[7];
    eighth['goals'] = {'O': 16, 'C': 19};
    final altered = PuzzleCatalog.parse(jsonEncode(data));
    expect(altered.validateGoalQuantities, throwsFormatException);
  });

  test('multiple numeric goals vary at every pace', () {
    for (final puzzle in variants) {
      for (final pace in RefillPace.values) {
        final goals = pace.targets(puzzle).elements.goals;
        if (goals.length > 1) {
          expect(
            goals.values.toSet().length,
            greaterThan(1),
            reason: '${puzzle.id} $pace $goals',
          );
        }
      }
    }
  });

  test('all quotas start at three or more and refillable goals need arrivals at every pace', () {
    for (final puzzle in variants) {
      for (final pace in RefillPace.values) {
        final adjusted = pace.targets(puzzle);
        final level = adjusted.elements;
        for (final goal in level.goals.entries) {
          expect(
            goal.value,
            greaterThanOrEqualTo(3),
            reason: '${puzzle.id} $pace ${goal.key}',
          );
        }
        for (final seed in seeds) {
          final deal = ElementDeal(adjusted, pace: pace, refillSeed: seed);
          for (final goal in level.goals.keys.where(
            (t) => t.fixedObstacle || t.boardMark || t.growingObstacle,
          )) {
            final units = switch (goal) {
              ElementTile.scroll => deal.scrolls.length,
              ElementTile.shutter => deal.shutters.length,
              ElementTile.flower => deal.flowers.length,
              ElementTile.vine => deal.vines.length,
              ElementTile.ink => deal.stains.length,
              ElementTile.gilding => deal.size.cellCount - deal.masked.length,
              ElementTile.canal => level.canalTarget,
              ElementTile.elastic =>
                deal.board.where((t) => t == goal).length ~/ 2,
              ElementTile.bell => deal.board.where((t) => t == goal).length * 3,
              _ => deal.board.where((t) => t.goalKey == goal).length,
            };
            expect(
              level.goals[goal],
              units,
              reason: '${puzzle.id} $pace $seed $goal',
            );
          }
          for (final goal in level.goals.keys.where(level.refills)) {
            final quota = level.goals[goal]!;
            final stock = deal.board
                .where((tile) => tile.goalKey == goal)
                .length;
            final reason = '${puzzle.id} $pace $seed $goal';
            expect(
              stock + (deal.progress[goal] ?? 0),
              lessThan(quota),
              reason: reason,
            );
          }
        }
      }
    }
  });
  test('the first puppy routes after High Water need multiple leads', () {
    final live = replayCatalog(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    for (final number in [9, 17]) {
      final deal = ElementDeal(live.puzzles[number - 1]);
      final leads = deal
          .options(traceDepth: 12, includeShapes: false)
          .where(deal.leadsCompanion);
      expect(leads, isNotEmpty);
      expect(leads.any((move) => move.path.last == deal.homeCell), isFalse);
    }
  });
  test('the guided Four hits only the Salt two cells away on 034', () {
    final puzzle = playable.puzzles[33];
    for (final seed in seeds) {
      final deal = ElementDeal(puzzle, refillSeed: seed);
      expect(deal.play(deal.lesson!), isTrue);
      final blast = deal.prepareMove(deal.lesson!)!;
      expect(blast.stroke.firstImpact.where((cell) => deal.board[cell].grain), [
        deal.size.parseCell('E3'),
      ]);
      expect(deal.playPrepared(blast), isTrue);
      expect(blast.stroke.cascades, isTrue);
      expect(deal.progress[ElementTile.salt], 2);
    }
  });
  test('Hard and Extra Hard boards have four Normal boards between them', () {
    var previous = -5;
    final live = replayCatalog(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    expect(live.puzzles[16].difficulty, PuzzleDifficulty.hard);
    for (final (index, puzzle) in live.puzzles.indexed) {
      if (puzzle.difficulty == PuzzleDifficulty.normal) continue;
      expect(index, greaterThanOrEqualTo(11), reason: puzzle.id);
      expect(index - previous, greaterThanOrEqualTo(5), reason: puzzle.id);
      previous = index;
    }
  });
  test('the Drawbridge counts its Purification lesson toward stars', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '016');
    expect(puzzle.compulsoryMoves, 1);
    expect(puzzle.limit, 33);
    expect(ElementDeal.starsForClear(puzzle, 22), 3);
    expect(ElementDeal.starsForClear(puzzle, 23), 2);
    expect(ElementDeal.starsForClear(puzzle, 26), 2);
    expect(ElementDeal.starsForClear(puzzle, 27), 1);
  });
  test('each board has distinct star cutoffs in total moves', () {
    for (final puzzle in catalog.puzzles) {
      final last = puzzle.limit;
      for (var used = 1; used <= last; used++) {
        final left = last - used;
        final expected = left * 3 >= last
            ? 3
            : left * 5 >= last
            ? 2
            : 1;
        expect(
          ElementDeal.starsForClear(puzzle, used),
          expected,
          reason: '${puzzle.id} at $used',
        );
      }
      expect(puzzle.par, inInclusiveRange(1, last - 2), reason: puzzle.id);
      expect(
        puzzle.twoStarMoves,
        inInclusiveRange(puzzle.par + 1, last - 1),
        reason: puzzle.id,
      );
      for (final (moves, expected) in [
        (puzzle.par, 3),
        (puzzle.par + 1, 2),
        (puzzle.twoStarMoves, 2),
        (puzzle.twoStarMoves + 1, 1),
        (last, 1),
      ]) {
        expect(
          ElementDeal.starsForClear(puzzle, moves),
          expected,
          reason: puzzle.id,
        );
      }
    }
  });
  test('live attempts finish within the adapted budget and closing waves preserve scores', () {
    final history = CampaignPace();
    final player = BlindPlayer(Persona.average, 0);
    final random = Random(731);
    for (final p in catalog.puzzles) {
      final (minMoves, maxMoves) = elementMoveBand(p.difficulty);
      expect(p.limit, inInclusiveRange(minMoves, maxMoves), reason: p.id);
      final pace = history.paceFor(p);
      final d = ElementDeal(
        pace.targets(p),
        pace: pace,
        practicedShapes: history.practicedShapes,
        refillSeed: p.elements.chooseRefillSeed(random),
      );
      player.beginDeal(random.nextInt(1 << 31));
      playBlind(
        p,
        player,
        history: history,
        startingDeal: d,
        onTurn: (_, _, _, _) {
          expect(
            d.board.where((tile) => tile == ElementTile.blank).length,
            lessThanOrEqualTo(d.blankLimit),
            reason: p.id,
          );
        },
      );
      expect(d.finished, isTrue);
      expect(d.remaining, greaterThanOrEqualTo(0));
      final progress = Map.of(d.progress);
      final moves = d.moves;
      final stars = d.stars;
      if (d.won) {
        expect(stars, ElementDeal.starsForClear(d.puzzle, moves));
        d.finishCascade();
        expect(
          d.board.indexed.where((e) => e.$2.numbered && !d.covered(e.$1)),
          isEmpty,
        );
      } else {
        expect(d.remaining, 0, reason: p.id);
        expect(stars, 0);
        final settled = List.of(d.board);
        expect(d.finishCascade(), isNull);
        expect(d.board, settled);
      }
      expect(d.progress, progress);
      expect(d.moves, moves);
      expect(d.stars, stars);
    }
  });

  test('a fifth Coin in a column is replaced across separate clears', () {
    final puzzle = PuzzleDefinition.fromSavedBoard(
      {
        ...savedDealOverrides['80']['011'],
        'goals': <String, dynamic>{'a': 13},
      },
      allowsDiamonds: false,
      companions: false,
    );
    final deal = ReplayDeal(
      puzzle,
      legacyShapeInterior: true,
      legacyCardSupply: true,
    );
    for (final path in deal.level.guide) {
      expect(deal.play(path), isTrue);
    }
    final arrivals = <ElementTile>[];
    for (final step in 'C1 C2;A4 A3;E3 F3;D5 C5;G3 G2;A6 A5;A2 A3'.split(';')) {
      final path = step.split(' ').map(deal.size.parseCell).toList();
      expect(deal.play(path), isTrue);
      for (final entry in deal.fallRows.entries) {
        if (deal.size.columnOf(entry.key) == 0 &&
            entry.value > deal.size.rowOf(entry.key)) {
          arrivals.add(deal.board[entry.key]);
        }
      }
    }
    final run = arrivals.indexed.any(
      (entry) =>
          entry.$1 + 4 < arrivals.length &&
          arrivals
              .skip(entry.$1)
              .take(4)
              .every((tile) => tile == ElementTile.coin),
    );
    expect(run, isTrue);
    for (var n = 4; n < arrivals.length; n++) {
      expect(
        arrivals.sublist(n - 4, n + 1),
        isNot(everyElement(ElementTile.coin)),
      );
    }
  });

  PuzzleDefinition refillFixture(
    String id,
    int moves,
    Map<String, int> goals, {
    List<String>? board,
  }) {
    final data = jsonDecode(File(PuzzleCatalog.assetPath).readAsStringSync());
    final row = (data['puzzles'] as List).singleWhere((row) => row['id'] == id);
    if (id == '022' || id == '019') {
      row
        ..clear()
        ..addAll(savedDealOverrides['80'][id]);
    }
    if (board != null) row['board'] = board;
    row['saltEvery'] = 5;
    if (id == '022') row['seed'] = 180317;
    for (final k in [
      'companion',
      'scrolls',
      'flowers',
      'shutters',
      'gilding',
    ]) {
      row.remove(k);
    }
    row.remove('saltStock');
    row['moves'] = moves;
    row['goals'] = goals;
    return replayCatalog(jsonEncode(data)).puzzles
        .singleWhere((p) => p.id == id);
  }

  test(
    'pre-cooldown refills cannot put Salt in the same gaps three moves running',
    () {
      final puzzle = refillFixture('022', 30, {'a': 18});
      final deal = ReplayDeal(
        puzzle,
        elementCooldown: false,
        legacyConnectedSalt: true,
      );
      final at = deal.size.parseCell;
      for (final step in ['A2 E2 E4 A4 A2', 'G4 F4 F3', 'G1 F1 F2', 'F2 F1']) {
        expect(deal.play(step.split(' ').map(at).toList()), isTrue);
        if (deal.moves < 2) continue;
        for (final cell in [at('F1'), at('F2')]) {
          expect(deal.fallRows[cell], greaterThan(deal.size.rowOf(cell)));
          expect(deal.board[cell].grain, deal.moves < 4);
        }
        if (deal.moves == 3) expect(deal.board[at('G1')].pip, isTrue);
      }
    },
  );

  test('a matching card cascade reproduces its Salt supply on retry', () {
    final puzzle = refillFixture(
      '019',
      24,
      {'a': 13},
      board: ['S_C_OW_', 'SCaSSaS', 'WaSSCCa', 'CaaOWOa', 'SSOSSWC', 'CCOC.Sa'],
    );
    final at = puzzle.size.parseCell;
    List<ElementTile> replay() {
      final deal = ElementDeal(puzzle);
      final first = 'A2 E2 E5 A5 A2'.split(' ').map(at).toList();
      deal.board[at('D3')] = ElementTile.sword2;
      final fall = deal.inspect(first)!.resolutions.last.refillBefore!;
      expect(fall.board, contains(ElementTile.salt));
      expect(deal.play(first), isTrue);
      expect(deal.board.where((t) => t.grain), isNotEmpty);
      return deal.board;
    }

    expect(replay(), replay());
  });

  test('the cooldown breaks a second full Sulfur refill', () {
    final puzzle = PuzzleDefinition.fromSavedBoard({
      'id': '132',
      'scene': 'foundry132',
      'textKey': 'foundry132',
      'lesson': <String>[],
      ...savedDealOverrides['42']['132'],
      ...savedDealOverrides['40']['132'],
      'goals': <String, dynamic>{'a': 7, 'u': 10, 't': 9},
      'maxRank': 7,
      'sulfurEvery': 5,
      'seed': 298565,
      'foolArrival': 0,
    }, allowsDiamonds: true);
    final deal = ElementDeal(puzzle);
    for (final step in ['E2 F2', 'F1 G1', 'A3 A4', 'C4 C5', 'A2 A3', 'A1 A2']) {
      final before = deal.arrivals;
      expect(
        deal.play(step.split(' ').map(deal.size.parseCell).toList()),
        isTrue,
      );
      if (deal.moves < 5) continue;
      expect(deal.arrivals - before, 2);
      final pair = [
        for (final cell in ['A1', 'A2']) deal.board[deal.size.parseCell(cell)],
      ];
      expect(pair.where((t) => t.isSulfur), hasLength(deal.moves == 6 ? 1 : 2));
      if (deal.moves == 6) expect(pair.any((t) => t.pip), isTrue);
    }
  });

  PuzzleDefinition suitRecoveryBoard(
    List<String> board,
    Map<String, int> goals,
    int seed,
    String card,
    int rank,
  ) {
    final data = jsonDecode(File(PuzzleCatalog.assetPath).readAsStringSync());
    data['puzzles'] = [
      {
        'id': '010',
        'scene': 'ferryBell',
        'textKey': 'ferryBell',
        'board': board,
        'goals': goals,
        'seed': seed,
        'openingValues': {card: rank},
        'maxRank': 3,
        'moves': 24,
        'saltEvery': 0,
        'foolArrival': 0,
        'lesson': [],
      },
    ];
    data['diamondFrom'] = '010';
    return replayCatalog(jsonEncode(data)).puzzles.single;
  }

  test('a sparse refill extends a pair without dealing a shape', () {
    final puzzle = suitRecoveryBoard(
      ['CCSWO', 'SWOCS', 'OCSWO', 'WSOCS', 'COCWS'],
      {'C': 27, 'O': 25},
      2,
      'D4',
      3,
    );
    final deal = ElementDeal(puzzle);
    final at = puzzle.size.parseCell;
    final pair = [at('A1'), at('B1')];
    expect(deal.play(pair), isTrue);
    expect(deal.options().any((move) => move.isShape), isFalse);
    expect(deal.inspect(pair)?.kind, ElementMove.trace);
    expect(deal.inspect([...pair, at('B2')])?.kind, ElementMove.trace);
    expect(deal.board.skip(2), puzzle.elements.opening.skip(2));
  });

  test('A suit deal refills absent Coins even while Cups score', () {
    final puzzle = suitRecoveryBoard(
      ['S_CSCO', 'SO_SOS', 'WWOCWO', 'SSOWSO', '.SOOS.'],
      {'C': 27, 'O': 25},
      136019,
      'B3',
      3,
    );
    final deal = ElementDeal(puzzle);
    for (final (i, t) in deal.board.indexed) {
      if (t.pip) deal.board[i] = ElementTile.cup;
    }
    deal.progress[ElementTile.coin] = 20;
    deal.progress[ElementTile.cup] = 10;
    expect(deal.board, isNot(contains(ElementTile.coin)));
    final cups = deal.progress[ElementTile.cup]!;
    expect(
      deal.play(['D1', 'E1', 'F1'].map(puzzle.size.parseCell).toList()),
      isTrue,
    );
    expect(deal.progress[ElementTile.cup], greaterThan(cups));
    expect(deal.progress[ElementTile.coin], 20);
    expect(
      deal
          .options(traceDepth: 2)
          .any(
            (move) =>
                move.kind == ElementMove.trace &&
                deal.board[move.path.first] == ElementTile.coin,
          ),
      isTrue,
    );
  });

  test('element goals have an unlocked supply and a playable rank', () {
    for (final puzzle in variants) {
      final number = int.parse(puzzle.id);
      final level = puzzle.elements;
      final goals = level.goals;
      expect(
        level.stones.length,
        greaterThanOrEqualTo(goals[ElementTile.stone] ?? 0),
        reason: puzzle.id,
      );
      expect(
        level.ironCells.length,
        greaterThanOrEqualTo(goals[ElementTile.iron] ?? 0),
        reason: puzzle.id,
      );
      final cardGoals = goals.keys.where((tile) => tile.pip);
      final count = switch (number) {
        4 || 6 || 8 => 2,
        10 => 3,
        _ => 1,
      };
      if (number <= 10) expect(cardGoals, hasLength(count), reason: puzzle.id);
      if (number > 10) {
        expect(goals.length, greaterThanOrEqualTo(2), reason: puzzle.id);
      }
      expect(
        goals.values,
        everyElement(greaterThanOrEqualTo(3)),
        reason: puzzle.id,
      );
      expect(
        goals.containsKey(ElementTile.salt),
        level.saltEvery > 0,
        reason: puzzle.id,
      );
      expect(
        goals.containsKey(ElementTile.sulfur),
        level.sulfurEvery > 0,
        reason: puzzle.id,
      );
      if (number < 25) expect(level.sulfurEvery, 0);
      if (number < 11) {
        expect(level.saltEvery, 0);
        expect(
          goals.keys.where(collection).every((tile) => tile.pip),
          isTrue,
          reason: puzzle.id,
        );
        continue;
      }
    }
  });

  test('campaign counters exclude numbered cards', () {
    for (final puzzle in variants) {
      final goals = puzzle.elements.goals;
      expect(
        goals.keys.where((tile) => tile.numbered),
        isEmpty,
        reason: puzzle.id,
      );
    }
  });

  test('optional guidance leaves the supply alone and earlier saves keep their guides', () {
    final boards = jsonDecode(source)['puzzles'] as List;

    for (final puzzle in catalog.puzzles) {
      final authored = ElementDeal(puzzle);
      final varied = ReplayDeal(
        puzzle,
        refillSeed: 4310,
        legacySupply: puzzle.compulsoryMoves > 0,
      );
      expect(varied.board, authored.board, reason: puzzle.id);
      if (puzzle.elements.optionalGuide) {
        final free = PuzzleDefinition.fromSavedBoard({
          ...boards[int.parse(puzzle.id) - 1] as Map<String, dynamic>,
          'lesson': <String>[],
          'optionalGuide': false,
        }, allowsDiamonds: puzzle.allowsDiamonds);
        final unguided = ElementDeal(free, refillSeed: 4310);
        for (final path in authored.level.guide) {
          expect(varied.play(path), isTrue, reason: puzzle.id);
          expect(unguided.play(path), isTrue, reason: puzzle.id);
          expect(varied.board, unguided.board, reason: puzzle.id);
          expect(varied.progress, unguided.progress, reason: puzzle.id);
          expect(varied.freeMoves, varied.moves);
        }
        continue;
      }
      for (final path in authored.level.guide) {
        expect(authored.play(path), isTrue, reason: puzzle.id);
        expect(varied.play(path), isTrue, reason: puzzle.id);
        expect(varied.board, authored.board, reason: puzzle.id);
        expect(varied.progress, authored.progress, reason: puzzle.id);
      }
    }
  });

  test('the opening trace drops a Cup into the fourth corner', () {
    final deal = ElementDeal(catalog.puzzles.first);
    final square = deal.level.guide[1];
    final corner = deal.size.parseCell('A4');
    final reverse = ElementDeal(deal.puzzle);
    expect(reverse.play(reverse.lesson!.reversed.toList()), isTrue);
    expect(deal.inspect(square), isNull);
    expect(deal.board[deal.size.parseCell('A3')], ElementTile.cup);
    expect(deal.board[corner], ElementTile.wand);
    expect(deal.inspect(deal.lesson!)?.kind, ElementMove.trace);
    expect(deal.play(deal.lesson!), isTrue);
    expect(deal.progress[ElementTile.cup] ?? 0, 0);
    expect(deal.gilded, isEmpty);
    expect(deal.board[corner], ElementTile.cup);
    expect(deal.fallRows[corner], 1);
    expect(deal.lesson, square);
    expect(deal.inspect(square)?.kind, ElementMove.rectangle);
    expect(deal.play(square), isTrue);
    expect(deal.progress[ElementTile.cup], greaterThan(0));
  });

  test('scoreless traces refill an unfinished suit within reach', () {
    for (final misses in [
      ['D1 C1 B1', 'D4 D3'],
      ['D1 C1', 'C5 B5', 'D4 D3'],
    ]) {
      final deal = ElementDeal(
        suitRecoveryBoard(
          ['OCCCSW', '.OOSWS', 'COOWOO', 'OS_WS.', 'OWWOW_'],
          {'S': 27, 'O': 23},
          102603,
          'B4',
          2,
        ),
      );
      List<int> path(String stroke) =>
          stroke.split(' ').map(deal.size.parseCell).toList();
      for (final miss in misses) {
        expect(deal.gains(deal.inspect(path(miss))!), 0);
        expect(deal.play(path(miss)), isTrue);
      }
      final rescue = deal.options().where(
        (stroke) =>
            deal.gains(stroke) > 0 &&
            stroke.path.any(
              (cell) => (deal.fallRows[cell] ?? 0) > deal.size.rowOf(cell),
            ),
      );
      expect(rescue, isNotEmpty, reason: misses.join(';'));
    }
  });

  test('the first remaining segment sets the allowed directions', () {
    final size = catalog.puzzles.first.size;
    final a = size.parseCell('B2'), right = size.parseCell('C2');
    final down = size.parseCell('C3'), across = size.parseCell('D2');
    expect(
      size.nextStrokeAxis([a, right], down, allowsDiamonds: true),
      StrokeAxis.orthogonal,
    );
    expect(
      size.nextStrokeAxis(
        [a, right],
        size.parseCell('D3'),
        allowsDiamonds: true,
      ),
      isNull,
    );
    expect(
      size.nextStrokeAxis([a, down], across, allowsDiamonds: true),
      StrokeAxis.diagonal,
    );
    expect(size.nextStrokeAxis([a, down], right, allowsDiamonds: true), isNull);
    expect(
      size.nextStrokeAxis([a], down, allowsDiamonds: true),
      StrokeAxis.diagonal,
    );
    expect(size.nextStrokeAxis([a], down, allowsDiamonds: false), isNull);
  });

  test('the third guided move closes a wide rectangle of Swords', () {
    final deal = ElementDeal(catalog.puzzles.first);
    expect(deal.play(deal.lesson!), isTrue);
    expect(deal.play(deal.lesson!), isTrue);
    final rect = deal.inspect(deal.lesson!)!;
    final corners = deal.size.rectangleCorners(rect.path)!;
    expect(corners.map((i) => deal.board[i]), everyElement(ElementTile.sword));
    final width =
        (deal.size.columnOf(corners[2]) - deal.size.columnOf(corners[0]))
            .abs() +
        1;
    final height =
        (deal.size.rowOf(corners[2]) - deal.size.rowOf(corners[0])).abs() + 1;
    expect(width, greaterThanOrEqualTo(5));
    expect(height, inInclusiveRange(3, width - 1));
    expect(deal.play(rect.path), isTrue);
    expect(deal.lesson, isNull);
  });

  test('suit traces remain playable before the blank-card debut', () {
    for (final puzzle in catalog.puzzles.take(4)) {
      final deal = ElementDeal(puzzle);
      while (deal.lesson != null) {
        expect(deal.play(deal.lesson!), isTrue);
      }
      final trace = deal.options().firstWhere(
        (a) => a.kind == ElementMove.trace,
      );
      expect(deal.play(trace.path), isTrue);
      expect(deal.board.any((t) => t.pip), isTrue);
    }
  });

  test('debut boundaries, blocked outlines and rejected actions', () {
    final first = ElementDeal(catalog.puzzles.first);
    expect(first.inspect([0, 1]), isNull);
    expect(first.play([0]), isFalse);
    expect(first.moves, 0);
    final water = ElementDeal(catalog.puzzles[1]);
    expect(water.inspect(water.lesson!)?.kind, ElementMove.rectangle);
    final gap = water.puzzle.masked.first;
    expect(
      water.outlines.every(
        (s) => !water.size.onRectanglePerimeter(s.path, gap),
      ),
      isTrue,
    );
    for (var i = 0; i < 24; i++) {
      final p = catalog.puzzles[i], l = p.elements;
      expect(
        l.opening.where((t) => t == ElementTile.blank).length,
        lessThanOrEqualTo(ElementDeal(p).blankLimit),
      );
      expect(l.maxRank, i < 4 || i == 17 ? 0 : 3);
      expect(p.allowsDiamonds, i >= 15);
      expect(l.saltEvery > 0, i >= 10);
      expect(l.goals.keys.any((t) => t.grain), i >= 10);
      expect(p.awardsFool, i == 18);
      expect(l.opening.contains(ElementTile.fool), i == 18);
    }
  });
  test('the Market Day field and the suit-to-card lesson survive a retry', () {
    final market = catalog.puzzles[9];
    expect((market.size.columns, market.size.rows), (8, 8));
    final deal = ElementDeal(catalog.puzzles[4]);
    expect((deal.size.columns, deal.size.rows), (8, 8));
    for (final (step, rank) in [2, 2, 3].indexed) {
      final trace = deal.lesson!;
      final endpoint = trace.last;
      expect(deal.inspect(trace)?.kind, ElementMove.make);
      final suit = deal.board[trace.first], before = Map.of(deal.progress);
      expect(deal.board[endpoint], ElementTile.blank);
      expect(trace.length, rank + 1);
      expect(deal.inspect(trace.take(rank).toList())?.kind, ElementMove.trace);
      expect(deal.inspect(trace.reversed.toList()), isNull);
      final scores = suit == ElementTile.cup;
      expect(
        deal.gains(deal.inspect(trace)!),
        greaterThanOrEqualTo(scores ? rank : 0),
      );
      expect(deal.play(trace), isTrue);
      expect(
        deal.progress[suit] ?? 0,
        (before[suit] ?? 0) + (scores ? rank : 0),
      );
      final landing = step == 0 ? deal.size.parseCell('B4') : endpoint;
      expect(deal.formedAt, landing);
      expect(deal.fallRows[landing], step == 0 ? 1 : 0);
      expect(deal.board[landing].rank, rank);
      expect(deal.board[landing].cardSuit, suit);
      if (step == 1) continue;
      expect(deal.lesson, [landing]);
      final tap = deal.inspect([landing])!;
      expect(tap.kind, ElementMove.tap);
      final diagonal = rank == 3;
      final targets = [
        for (final dx in [-1, 0, 1])
          for (final dy in [-1, 0, 1])
            if (diagonal
                ? dx.abs() == 1 && dy.abs() == 1
                : dx.abs() + dy.abs() == 1)
              deal.size.cellAt(
                deal.size.columnOf(landing) + dx,
                deal.size.rowOf(landing) + dy,
              )!,
      ];
      expect(tap.firstImpact, containsAll(targets));
      expect(targets.where((i) => deal.board[i].pip), hasLength(3));
      expect(tap.resolutions, hasLength(diagonal ? 2 : 1));
      if (diagonal) {
        final at = deal.size.parseCell,
            refill = tap.resolutions[1].refillBefore!;
        expect(deal.board[at('E3')], ElementTile.sword2);
        expect(refill.armed, [at('E4')]);
        expect(refill.falls[at('E4')], 1);
        expect(refill.board[at('E4')], ElementTile.sword2);
        expect(tap.resolutions.last.origin, at('E4'));
        expect(
          tap.resolutions.last.disappearing,
          containsAll(['D4', 'F4', 'E3', 'E5'].map(at)),
        );
        expect(refill.board[at('E3')], ElementTile.coin);
        expect(refill.board[at('E5')], ElementTile.cup);
        expect(refill.board[at('F4')], ElementTile.cup);
        final cups = deal.progress[ElementTile.cup] ?? 0;
        final retry = ElementDeal(deal.puzzle);
        while (retry.moves < deal.moves) {
          retry.play(retry.lesson!);
        }
        deal.inspect([landing]);
        expect(retry.play([landing]), isTrue);
        expect(deal.play([landing]), isTrue);
        expect(deal.progress[ElementTile.cup], cups + 3);
        expect(deal.progress, isNot(contains(ElementTile.coin)));
        expect(deal.moves, retry.moves);
        expect(deal.board, retry.board);
        expect(deal.progress, retry.progress);
        expect(deal.arrivals, retry.arrivals);
        continue;
      }
      final blank = deal.size.parseCell('C4');
      expect(deal.board[blank], ElementTile.blank);
      expect(tap.resolutions.single.absorbed, {blank: ElementTile.sword});
      final moves = deal.moves;
      expect(deal.play([landing]), isTrue);
      expect(deal.board[blank], ElementTile.sword);
      expect(deal.moves, moves + 1);
    }
    expect(ElementDeal(deal.puzzle).board, deal.level.opening);
  });
  test('only a terminal blank accepts two to four matching pips', () {
    final d = ElementDeal(catalog.puzzles[33]);
    final row = [for (var x = 0; x < 6; x++) d.size.cellAt(x, 4)!];
    for (final i in row) {
      d.board[i] = ElementTile.cup;
    }
    d.board[row.last] = ElementTile.blank;
    expect(d.inspect(row), isNull);
    expect(d.inspect(row.sublist(1))?.kind, ElementMove.make);
    expect(d.inspect(row.sublist(4)), isNull);
    d.board[row[2]] = ElementTile.sword;
    expect(d.inspect(row.sublist(1)), isNull);
    d.board[row[4]] = ElementTile.blank;
    expect(d.inspect(row.sublist(4)), isNull);
    expect(d.inspect(row.sublist(3)), isNull);
  });

  test('wide and tall Swords rectangles work from corners or sides', () {
    final deal = ElementDeal(catalog.puzzles.first);
    final cell = deal.size.parseCell;
    deal.scrolls.clear();
    deal.shutters.clear();
    for (final route in ['A1 E1 E3 A3 A1', 'B1 B6 D6 D1 B1']) {
      final corners = route.split(' ').map(cell).toList();
      deal.board.fillRange(0, deal.board.length, ElementTile.coin);
      for (final i in corners) {
        deal.board[i] = ElementTile.sword;
      }
      final area = deal.inspect(corners)!;
      expect(area.kind, ElementMove.rectangle);
      expect(area.cells, {
        ...(route.startsWith('A') ? 'B2 C2 D2' : 'C2 C3 C4 C5')
            .split(' ')
            .map(cell),
        for (var i = 0; i < deal.board.length; i++)
          if (deal.board[i] == ElementTile.sword) i,
      });
      expect(deal.inspect(corners.reversed.toList())?.cells, area.cells);
      deal.board[corners[1]] = ElementTile.cup;
      expect(deal.inspect(corners), isNull);
    }
    final perimeter = 'B1 C1 D1 E1 E2 E3 D3 C3 B3 A3 A2 A1 B1'
        .split(' ')
        .map(cell)
        .toList();
    for (final i in 'A1 E1 E3 A3'.split(' ').map(cell)) {
      deal.board[i] = ElementTile.sword;
    }
    expect(deal.inspect(perimeter)?.cells, {
      ...'B2 C2 D2'.split(' ').map(cell),
      for (final (i, t) in deal.board.indexed)
        if (t == ElementTile.sword) i,
    });
  });

  final footprintFixture = refillFixture(
    '034',
    36,
    {'a': 6, 'u': 4},
    board: [
      'SuO.CaOW',
      'OOa.O__O',
      'CuSSaSOa',
      'CSOOSSSS',
      'CCCC_COS',
      'WWC.S_SW',
    ],
  );

  test('numbered footprints and a diamond affect the right cells', () {
    final d = ElementDeal(footprintFixture), s = d.size;
    for (var i = 0; i < d.board.length; i++) {
      if (!d.puzzle.masked.contains(i)) d.board[i] = ElementTile.cup;
    }
    final c = s.parseCell('D4');
    for (final (tile, expected) in [
      (ElementTile.cup2, ['D3', 'E4', 'D5', 'C4']),
      (ElementTile.cup3, ['C3', 'E3', 'C5', 'E5']),
      (ElementTile.cup4, ['D3', 'E4', 'D5', 'C4', 'F4', 'B4']),
    ]) {
      d.board[c] = tile;
      expect(d.inspect([c])!.cells, expected.map(s.parseCell).toSet());
    }
    d.board[c] = ElementTile.salt;
    final corners = 'D3 E4 D5 C4 D3'.split(' ').map(s.parseCell).toList();
    d.scrolls.clear();
    final distant = s.parseCell('A1');
    final other = s.parseCell('A2');
    d.board[distant] = ElementTile.cup;
    d.board[other] = ElementTile.sword;
    final action = d.inspect(corners)!;
    expect(action.kind, ElementMove.diamond);
    expect(action.cells, contains(c));
    expect(action.cells, isNot(contains(other)));
    expect(action.cells, contains(distant));
  });
  test(
    'every eligible level resolves each effect on its own settled board',
    () {
      for (final puzzle in catalog.puzzles) {
        final deal = ElementDeal(puzzle);
        while (deal.lesson != null) {
          expect(deal.play(deal.lesson!), isTrue);
        }
        if (deal.level.maxRank < 2) continue;
        deal.stains.clear();
        deal.vines.clear();
        deal.scrolls.clear();
        deal.flowers.clear();
        deal.shutters.clear();
        deal.bellMarks.clear();
        for (var i = 0; i < deal.board.length; i++) {
          if (!deal.masked.contains(i) &&
              !deal.occupied(i) &&
              deal.wallStrengthAt(i) == 0 &&
              !deal.board[i].directional) {
            deal.board[i] = ElementTile.wand;
          }
        }
        final first = deal.board.indexed
            .firstWhere(
              (cell) =>
                  cell.$2.pip &&
                  deal.size.neighbours(cell.$1).any((n) => deal.board[n].pip),
            )
            .$1;
        final neighbor = deal.size
            .neighbours(first)
            .firstWhere((i) => deal.board[i].pip);
        deal.board[first] = ElementTile.wand2;
        deal.board[neighbor] = ElementTile.coin2;
        final tap = deal.inspect([first])!;
        expect(tap.resolutions.first.origin, first);
        expect(
          tap.resolutions[1].refillBefore!.board[tap.resolutions[1].origin!],
          ElementTile.coin2,
        );
        deal.board[first] = deal.board[neighbor] = ElementTile.wand;
        for (final diamond in [false, if (puzzle.allowsDiamonds) true]) {
          final outline = deal.outlines.firstWhere(
            (o) =>
                o.diamond == diamond &&
                o.inside.isNotEmpty &&
                o.area.every(
                  (i) =>
                      o.inside.contains(i) ||
                      (!deal.occupied(i) &&
                          deal.wallStrengthAt(i) == 0 &&
                          !deal.board[i].directional),
                ) &&
                o.inside.any((i) => deal.board[i].pip),
          );
          final source = outline.inside.firstWhere((i) => deal.board[i].pip);
          for (final cell in outline.path) {
            deal.board[cell] = ElementTile.cup;
          }
          deal.board[source] = ElementTile.cup2;
          expect(deal.inspect(outline.path), isNotNull, reason: puzzle.id);
          final shape = deal.inspect(outline.path)!;
          expect(shape.resolutions.first.origin, isNull);
          final shot = shape.resolutions
              .skip(1)
              .skipWhile(
                (stage) => stage.zincArcs.isNotEmpty && stage.origin == null,
              )
              .first;
          final refill = shot.refillBefore!;
          expect(shot.origin, isNotNull, reason: puzzle.id);
          expect(shape.resolutions[1].refillBefore!.armed.first, shot.origin);
          final landing = shot.origin!;
          expect(refill.armed.first, landing);
          expect(refill.board[landing].numbered, isTrue);
          for (final (i, stage) in shape.resolutions.indexed) {
            expect(stage.refillBefore == null, i == 0, reason: puzzle.id);
          }
          deal.board[source] = ElementTile.cup;
        }
      }
    },
  );

  test('006 offers the practice square and an independent first move', () {
    final puzzle = catalog.puzzles[5];
    final deal = ElementDeal(puzzle);
    expect(deal.level.guide, isEmpty);
    final square = 'E2 G2 G4 E4 E2'
        .split(' ')
        .map(puzzle.size.parseCell)
        .toList();
    expect(deal.inspect(square)!.cells, contains(puzzle.size.parseCell('F3')));
    expect(deal.play(square), isTrue);
    final fresh = ElementDeal(puzzle);
    final trace = fresh.options().firstWhere(
      (move) => move.kind == ElementMove.trace,
    );
    expect(fresh.play(trace.path), isTrue);
  });

  test('005 fires all matching cards from their new positions', () {
    final d = ElementDeal(catalog.puzzles[4]);
    final swords = 'A5 F5 F8 A8 A5'.split(' ').map(d.size.parseCell).toList();
    expect(d.puzzle.compulsoryMoves, 7);
    for (final path in [...d.level.guide, swords]) {
      if (d.moves == 7) {
        expect(d.lesson, isNull);
        expect(d.suggestedStroke, isNull);
        expect(d.remaining, 28);
      }
      final move = d.inspect(path)!;
      if (move.isShape) {
        final suit = d.board[path.first];
        final matching = {
          for (final (i, t) in d.board.indexed)
            if (t.numbered && t.cardSuit == suit) i,
        };
        expect(matching, isNotEmpty);
        expect(move.cells.where((i) => d.board[i].numbered).toSet(), matching);
        expect(
          move.resolutions.first.absorbed.values,
          everyElement(suit.filledCard(2)),
        );
        final refill = move.resolutions[1].refillBefore!;
        expect(
          refill.armed.map((i) => i - (refill.falls[i] ?? 0) * d.size.columns),
          matching.toList(),
        );
        expect(move.resolutions[1].origin, refill.armed.first);
      }
      expect(d.play(path), isTrue);
    }
  });

  test('016 purifies four grains in one move', () {
    final d = ElementDeal(catalog.puzzles[15]), at = d.size.parseCell;
    final move = d.inspect(d.lesson!)!;
    expect(move.kind, ElementMove.diamond);
    expect(move.firstImpact, {
      ...{'A1', 'G1', 'C2', 'D1'}.map(at),
      for (final (i, t) in d.board.indexed)
        if (t == ElementTile.cup) i,
    });
    expect(move.resolutions.single.absorbed, isEmpty);
    expect(d.play(move.path), isTrue);
    expect(d.progress[ElementTile.salt], 4);
    expect(d.lesson, isNull);
    expect(d.moves, 1);
  });

  test('a rectangle queues matching and enclosed cards in board order', () {
    final d = ElementDeal(plainFixture), at = d.size.parseCell;
    d.board.fillRange(0, d.board.length, ElementTile.wand);
    final path = 'B2 E2 E5 B5 B2'.split(' ').map(at).toList();
    for (final i in path) {
      d.board[i] = ElementTile.coin;
    }
    d.board[at('A1')] = ElementTile.coin2;
    d.board[at('C3')] = ElementTile.sword2;
    d.board[at('D3')] = ElementTile.blank;
    d.board[at('D4')] = ElementTile.coin3;
    d.board[at('G6')] = ElementTile.coin2;
    d.board[at('F6')] = ElementTile.coin;
    final stroke = d.inspect(path)!;
    expect(stroke.cells, {...path, ...'A1 C3 C4 D4 G6 F6'.split(' ').map(at)});
    expect(stroke.resolutions.first.absorbed, {at('D3'): ElementTile.coin2});
    expect(
      stroke.resolutions[1].refillBefore!.armed,
      'A1 C4 D4 G6'.split(' ').map(at).toList(),
    );
    final preview = d.gains(stroke);
    expect(d.play(path), isTrue);
    expect(scoredGoals(d), preview);
    expect(d.moves, 1);
  });

  for (final diamond in [false, true]) {
    test(
      'a ${diamond ? "diamond" : "square"} fills only eligible interior blanks and arms existing cards',
      () {
        final d = ElementDeal(plainFixture), at = d.size.parseCell;
        d.board.fillRange(0, d.board.length, ElementTile.sword);
        final path = (diamond ? 'D1 F3 D5 B3 D1' : 'B1 F1 F5 B5 B1')
            .split(' ')
            .map(at)
            .toList();
        for (final i in path) {
          d.board[i] = ElementTile.wand;
        }
        d.board[at('A1')] = ElementTile.wand;
        d.board[at('G6')] = ElementTile.wand2;
        d.board[at(diamond ? 'C2' : 'C1')] = ElementTile.blank;
        d.board[at('D3')] = ElementTile.blank;
        d.board[at('D2')] = ElementTile.stampedWand;
        d.board[at('D4')] = ElementTile.stampedCup;
        final stroke = d.inspect(path)!;
        expect(stroke.cells, {
          ...path,
          at('A1'),
          at('G6'),
          ...(diamond ? 'C3 E3' : 'C2 E2 C3 E3 C4 E4').split(' ').map(at),
        });
        expect(stroke.resolutions.first.absorbed, {
          at('D3'): ElementTile.wand2,
          at('D2'): ElementTile.wand2,
        });
        final usage = MechanicUsage()..before(d, stroke);
        expect(usage.used, containsAll(['stamp', 'rank2']));
        expect(usage.used, isNot(contains('make')));
        d.board[at('D2')] = ElementTile.stampedCup;
        final mismatch = MechanicUsage()..before(d, d.inspect(path)!);
        expect(mismatch.used, isNot(contains('stamp')));
        d.board[at('D2')] = ElementTile.stampedWand;
        expect(stroke.resolutions[1].refillBefore!.armed, hasLength(1));
        expect(d.play(path), isTrue);
        expect(d.moves, 1);
        expect(
          d.board.where((tile) => tile == ElementTile.wand2),
          hasLength(3),
        );
      },
    );
  }

  test('008 a Cups square fills C5 before the new Two falls to C7', () {
    final deal = ElementDeal(catalog.puzzles[7]);
    final at = deal.size.parseCell;
    final path = 'B3 E3 E6 B6 B3'.split(' ').map(at).toList();
    expect(deal.board[at('C5')], ElementTile.blank);
    expect(
      deal.inspect(path)!.resolutions.first.absorbed[at('C5')],
      ElementTile.cup2,
    );
    expect(deal.play(path), isTrue);
    expect(deal.board[at('C7')], ElementTile.cup2);
    expect(deal.fallRows[at('C7')], 2);
  });

  test('a cascade fires each card once and each blast hits Salt once', () {
    final d = ElementDeal(plainFixture), at = d.size.parseCell;
    for (var i = 0; i < d.board.length; i++) {
      d.board[i] = ElementTile.cup;
    }
    for (final label in ['C3', 'D3', 'C4']) {
      d.board[at(label)] = ElementTile.sword2;
    }
    final grain = at('D4');
    d.board[grain] = ElementTile.semi;
    final stroke = d.inspect([at('C3')])!;
    expect(stroke.resolutions.map((r) => r.origin), ['C3', 'D3', 'C4'].map(at));
    expect(stroke.resolutions[2].refillBefore!.board[grain].hits, 1);
    expect(stroke.resolutions.last.disappearing, contains(grain));
    final preview = d.gains(stroke);
    expect(d.play(stroke.path), isTrue);
    expect(d.moves, 1);
    expect(d.progress[ElementTile.salt], 1);
    expect(scoredGoals(d), preview);
    expect(survivingCards(d), isEmpty);
  });
  test('018 a purified grain hardens again every two untouched moves', () {
    final d = ReplayDeal(
      catalog.savedDealPuzzle(catalog.puzzles[17], 42),
      legacyShapeInterior: true,
    );
    final grain = d.size.parseCell('B3');
    for (final (step, expected) in [
      ('G7 G6 G5', ElementTile.settling),
      ('E7 E6 E5 F5', ElementTile.semi),
      ('D5 E6 D7 C6 D5', ElementTile.salt),
      ('C1 D1', ElementTile.settling),
      ('D7 D6 D5', ElementTile.semi),
      ('H3 H2', ElementTile.forming),
      ('F3 F2 F1', ElementTile.crystal),
    ]) {
      expect(d.play(step.split(' ').map(d.size.parseCell).toList()), isTrue);
      expect(d.board[grain], expected, reason: step);
    }
  });

  test('each diamond and each card footprint removes one Salt stage', () {
    for (final form in [
      ElementTile.salt,
      ElementTile.semi,
      ElementTile.crystal,
    ]) {
      for (final (route, card) in [
        ('F3 G4 F5 E4 F3', null),
        ('F3', ElementTile.coin2),
        ('E3', ElementTile.wand3),
        ('F2', ElementTile.sword4),
      ]) {
        final d = ElementDeal(footprintFixture), at = d.size.parseCell;
        while (d.lesson != null) {
          expect(d.play(d.lesson!), isTrue);
        }
        final path = route.split(' ').map(at).toList();
        d.scrolls.clear();
        for (var i = 0; i < d.board.length; i++) {
          if (!d.puzzle.masked.contains(i)) d.board[i] = ElementTile.cup;
        }
        if (card != null) d.board[path.first] = card;
        d.board[at('F4')] = form;
        final before = d.progress[ElementTile.salt] ?? 0;
        final shot = d.inspect(path)!;
        expect(shot.resolutions.single.targets, contains(at('F4')));
        expect(
          shot.resolutions.single.disappearing.contains(at('F4')),
          form.hits == 1,
        );
        expect(d.play(path), isTrue);
        expect(
          (d.progress[ElementTile.salt] ?? 0) - before,
          form.hits == 1 ? 1 : 0,
        );
        if (form.hits > 1) {
          final survivor = d.board.indexed.singleWhere(
            (e) => e.$2.grain && (d.fallRows[e.$1] ?? 0) <= d.size.rowOf(e.$1),
          );
          expect(
            survivor.$2,
            form.hits == 3 ? ElementTile.semi : ElementTile.salt,
          );
        }
      }
    }
  });

  test('Salt corners match across stages and hit each grain in reach once', () {
    for (final (route, diamond) in [
      ('B2 E2 E4 B4 B2', false),
      ('D1 F3 D5 B3 D1', true),
    ]) {
      final d = ElementDeal(plainFixture), at = d.size.parseCell;
      d.board.fillRange(0, d.board.length, ElementTile.wand);
      final path = route.split(' ').map(at).toList();
      final edge = at(diamond ? 'E2' : 'C2'),
          inside = at('D3'),
          outside = at('G6');
      for (final (i, tile) in [
        ElementTile.crystal,
        ElementTile.salt,
        ElementTile.semi,
        ElementTile.salt,
      ].indexed) {
        d.board[path[i]] = tile;
      }
      d.board[edge] = ElementTile.semi;
      d.board[inside] = ElementTile.salt;
      d.board[outside] = ElementTile.salt;
      final action = d.inspect(path.reversed.toList())!;
      expect(
        action.kind,
        diamond ? ElementMove.diamond : ElementMove.rectangle,
      );
      expect(
        d.options().any(
          (m) => m.kind == action.kind && m.cells.containsAll(path),
        ),
        isTrue,
      );
      expect(action.cells, containsAll({...path, edge, inside}));
      expect(action.cells.contains(outside), isTrue);
      expect(action.cells.contains(at('C3')), isTrue);
      final clears = {path[1], path[3], inside, outside};
      expect(
        action.resolutions.single.disappearing
            .where((i) => d.board[i].grain)
            .toSet(),
        clears,
      );
      expect(d.gains(action), clears.length);
      d.board[path[0]] = ElementTile.wand;
      expect(d.inspect(path), isNull);
      d.board[path[0]] = ElementTile.crystal;
      expect(d.play(path), isTrue);
      expect(d.progress[ElementTile.salt], clears.length);
      expect(d.board.where((t) => t == ElementTile.semi), hasLength(1));
      expect(
        d.board.indexed.where(
          (e) =>
              e.$2 == ElementTile.salt &&
              (d.fallRows[e.$1] ?? 0) <= d.size.rowOf(e.$1),
        ),
        hasLength(2),
      );
    }
  });

  test('Salt shapes respect fixed obstacles and fire enclosed cards', () {
    for (final route in ['C4 E4 E5 C5 C4', 'E1 G3 E5 C3 E1']) {
      final data = jsonDecode(File(PuzzleCatalog.assetPath).readAsStringSync());
      data['diamondFrom'] = '011';
      final d = ElementDeal(replayCatalog(jsonEncode(data)).puzzles[10]);
      final path = route.split(' ').map(d.size.parseCell).toList();
      for (final cell in path) {
        d.board[cell] = ElementTile.salt;
      }
      expect(d.inspect(path), isNull);
    }
    for (final route in ['B2 F2 F5 B5 B2', 'D1 F3 D5 B3 D1']) {
      final d = ElementDeal(plainFixture), at = d.size.parseCell;
      d.board.fillRange(0, d.board.length, ElementTile.wand);
      final path = route.split(' ').map(at).toList();
      for (final cell in path) {
        d.board[cell] = ElementTile.semi;
      }
      d.board[at('D3')] = ElementTile.cup3;
      d.board[at('G6')] = ElementTile.coin2;
      final shot = d.inspect(path)!;
      expect(shot.resolutions.first.targets, containsAll({...path, at('D3')}));
      expect(shot.resolutions.first.targets, isNot(contains(at('G6'))));
      expect(shot.resolutions[1].refillBefore!.armed, hasLength(1));
      expect(d.play(path), isTrue);
    }
  });

  test('an open Salt trace hits only the grains on its path', () {
    final d = ElementDeal(plainFixture), at = d.size.parseCell;
    d.board.fillRange(0, d.board.length, ElementTile.wand);
    for (final cell in ['B6', 'C6', 'D6', 'D5']) {
      d.board[at(cell)] = ElementTile.crystal;
    }
    d.board[at('C5')] = ElementTile.salt;
    final stroke = d.inspect([at('B6'), at('C6')])!;
    expect(stroke.hasAreaEffect, isFalse);
    expect(stroke.firstImpact, {at('B6'), at('C6')});
    expect(stroke.resolutions.single.disappearing, isEmpty);
    expect(d.gains(stroke), 0);
    expect(d.play(stroke.path), isTrue);
    expect(d.board[at('B6')], ElementTile.semi);
    expect(d.board[at('C6')], ElementTile.semi);
    expect(d.board[at('D6')], ElementTile.crystal);
    expect(d.board[at('C5')], ElementTile.settling);
    expect(d.play([at('C5'), at('C6'), at('D6')]), isTrue);
    expect(d.progress[ElementTile.salt], 1);
    expect(d.board[at('D6')], ElementTile.semi);
    expect(d.board[at('D5')], ElementTile.crystal);
  });

  test(
    'a suit rectangle hits enclosed Salt but skips Salt on and beyond the edge',
    () {
      final d = ElementDeal(plainFixture), at = d.size.parseCell;
      d.board.fillRange(0, d.board.length, ElementTile.wand);
      for (final cell in ['C3', 'D3', 'E3', 'F3', 'G3']) {
        d.board[at(cell)] = ElementTile.crystal;
      }
      final stroke = d.inspect('B2 D2 D4 B4 B2'.split(' ').map(at).toList())!;
      expect(stroke.firstImpact.where((i) => d.board[i].grain), [at('C3')]);
      expect(d.play(stroke.path), isTrue);
      expect(d.board.where((t) => t == ElementTile.crystal), hasLength(4));
    },
  );

  test(
    '011 leaves the first crystal for free play without handing out Twos',
    () {
      final p = catalog.puzzles[10];
      expect(p.compulsoryMoves, 3);
      for (final seed in seeds) {
        final d = ElementDeal(p, refillSeed: seed), at = d.size.parseCell;
        for (final stage in [
          ElementTile.salt,
          ElementTile.settling,
          ElementTile.semi,
        ]) {
          expect(d.board[at('F4')], stage);
          final stroke = d.inspect(d.lesson!)!;
          final gain = d.gains(stroke);
          final before = scoredGoals(d);
          expect(d.play(stroke.path), isTrue);
          expect(scoredGoals(d) - before, gain);
        }
        expect(d.lesson, isNull);
        expect(d.remaining, p.limit - 3);
        expect(d.progress[ElementTile.salt], 2);
        expect(d.progress[ElementTile.wand], 2);
        expect(d.board[at('B3')].hits, 1);
        expect(d.board[at('C3')].hits, 2);
        expect(d.level.opening.where((t) => t.numbered), isEmpty);
        final stop = d.suggestedStroke!;
        expect(stop.path, ['G2', 'G3', 'G4'].map(at));
        expect(d.play(stop.path), isTrue);
        expect(d.board[at('G4')].hits, 1);
        expect(d.board[at('F4')], ElementTile.crystal);
        final square = d.suggestedStroke!;
        expect(square.kind, ElementMove.rectangle);
        expect(square.firstImpact, contains(at('F4')));
        expect(d.play(square.path), isTrue);
        expect(d.suggestedStroke, isNull);
        expect(
          d.level.goals[ElementTile.salt]! - d.progress[ElementTile.salt]!,
          greaterThanOrEqualTo(10),
        );
        expect(d.progress[ElementTile.wand], 4);
      }
      expect(catalog.puzzles[11].elements.suggestions, isEmpty);
    },
  );

  test(
    'required and optional demonstrations leave every counter unfinished',
    () {
      for (final puzzle in variants) {
        final level = puzzle.elements;
        final count = max(level.guide.length, level.suggestions.length);
        if (count == 0) continue;
        for (final pace in RefillPace.values) {
          final target = pace.targets(puzzle);
          for (final seed in [null, 1, 123, 3456789, 3999999999]) {
            final d = ElementDeal(target, pace: pace, refillSeed: seed);
            final reason = '${puzzle.id} $pace $seed';
            for (var i = 0; i < count; i++) {
              final path = d.lesson ?? d.suggestedStroke?.path;
              if (puzzle.id == '021' && path == null) {
                expect(d.gilded, hasLength(1), reason: reason);
                expect(
                  d
                      .options(traceDepth: 4, followOptionalGuide: false)
                      .where(
                        (stroke) => d
                            .gildingWave(stroke, 0)
                            .difference(d.gilded)
                            .isNotEmpty,
                      ),
                  isEmpty,
                  reason: reason,
                );
                break;
              }
              expect(path, isNotNull, reason: reason);
              expect(d.play(path!), isTrue, reason: reason);
              for (final goal in d.level.goals.entries) {
                expect(
                  d.progress[goal.key] ?? 0,
                  lessThan(goal.value),
                  reason: '$reason ${goal.key} on move ${d.moves}',
                );
              }
            }
          }
        }
      }
    },
  );

  test(
    'an ordinary suit trace refills a fresh Salt pair with room in stock',
    () {
      final deal = ReplayDeal(
        catalog.savedDealPuzzle(catalog.puzzles[32], 82),
        refillSeed: 8,
        legacySupply: true,
      );
      final at = deal.size.parseCell;
      expect(deal.play(['F2', 'E2', 'D2'].map(at).toList()), isTrue);
      final ordinary = ['C1', 'D1', 'D2'].map(at).toList();
      expect(deal.board[ordinary.first].pip, isTrue);
      expect(deal.play(ordinary), isTrue);
      final freshPair = [at('C1'), at('D1')];
      expect(
        freshPair.map((cell) => deal.board[cell]),
        everyElement(ElementTile.salt),
      );
      final collected = deal.progress[ElementTile.salt] ?? 0;
      expect(deal.play(freshPair), isTrue);
      expect(deal.progress[ElementTile.salt], collected + 2);
    },
  );

  group('Matching elements rest for one paid move', () {
    ElementDeal deal(Map<String, int> supply, {bool assisted = false}) {
      final puzzle = replayCatalog(
        jsonEncode({
          'version': 3,
          'puzzles': [
            {
              'id': '101',
              'scene': 'farBank',
              'textKey': 'gatedCrossing',
              'board': List.filled(6, 'WWWWWW'),
              'lesson': [],
              'goals': assisted ? {'a': 9} : {'W': 99},
              'moves': 20,
              'seed': 4567,
              'maxRank': 6,
              'saltEvery': 0,
              'foolArrival': 0,
              ...supply,
            },
          ],
        }),
      ).puzzles.single;
      return ElementDeal(puzzle);
    }

    for (final (interval, piece) in [
      ('saltEvery', ElementTile.salt),
      ('sulfurEvery', ElementTile.sulfur),
      ('copperEvery', ElementTile.copperOre),
      ('tinEvery', ElementTile.tin),
      ('silverEvery', ElementTile.silver),
    ]) {
      test('${piece.name} cannot refill beside a surviving pair', () {
        final d = deal({interval: 1});
        expect(d.play([13, 14]), isTrue);
        expect(d.board.getRange(1, 3), everyElement(piece));
        expect(d.play([13, 14]), isTrue);
        expect(d.board.getRange(1, 3).every((tile) => tile.pip), isTrue);
        expect(d.board.getRange(7, 9).map((t) => t.base), everyElement(piece));
        expect(d.play([13, 14]), isTrue);
        expect(d.board.getRange(1, 3), everyElement(piece));
      });
    }

    test('a Sulfur pair blocks a Salt pair but permits a single arrival', () {
      final d = deal({'saltEvery': 1, 'sulfurEvery': 2});
      expect(d.play([13, 14]), isTrue);
      expect(d.board.getRange(1, 3), everyElement(ElementTile.sulfur));
      expect(d.play([13, 14]), isTrue);
      expect(d.board.getRange(1, 3).where((tile) => tile.grain), hasLength(1));
    });

    test('goal assistance still supplies a single isolated grain', () {
      final d = deal({'saltEvery': 99}, assisted: true);
      expect(d.play([13, 14]), isTrue);
      expect(d.board.getRange(1, 3), everyElement(ElementTile.salt));
      expect(d.play([1, 2]), isTrue);
      expect(d.board.where((tile) => tile.grain), hasLength(1));
    });
  });

  test('Salt traces mix stages and cannot fill a blank or join a pip', () {
    for (final puzzle in catalog.puzzles.skip(20)) {
      final d = ElementDeal(puzzle);
      while (d.lesson != null) {
        expect(d.play(d.lesson!), isTrue);
      }
      d.progress.clear();
      d.bellMarks.clear();
      d.stains.clear();
      d.vines.clear();
      d.scrolls.clear();
      d.flowers.clear();
      d.shutters.clear();
      for (var i = 0; i < d.board.length; i++) {
        if (!d.masked.contains(i) &&
            !d.occupied(i) &&
            d.wallStrengthAt(i) == 0 &&
            !d.board[i].directional) {
          d.board[i] = ElementTile.wand;
        }
      }
      final size = d.size;
      final first = d.board.indexed.firstWhere((entry) {
        final cell = entry.$1;
        return size.rowOf(cell) > 0 &&
            size.columnOf(cell) + 3 < size.columns &&
            [
              cell,
              cell + 1,
              cell + 2,
              cell + 3,
              cell - size.columns,
              cell + 1 - size.columns,
            ].every((i) => d.board[i].pip && !d.occupied(i));
      }).$1;
      final path = [first, first + 1, first + 2];
      d.board[path[0]] = ElementTile.salt;
      d.board[path[1]] = ElementTile.semi;
      d.board[path[2]] = ElementTile.crystal;
      d.board[first + 3] = ElementTile.blank;
      d.board[first - size.columns] = ElementTile.wand;
      expect(d.inspect([path.first]), isNull);
      expect(d.inspect([path.first, first + 1 - size.columns]), isNull);
      expect(d.inspect([...path, first + 3]), isNull);
      expect(d.inspect([first - size.columns, path.first]), isNull);
      expect(d.cardDestinations(path), isEmpty);
      expect(
        d.options().any((a) => a.path.join(',') == path.join(',')),
        isTrue,
      );
      final credit = d.level.goals.containsKey(ElementTile.salt) ? 1 : 0;
      expect(d.gains(d.inspect(path)!), greaterThanOrEqualTo(credit));
      expect(d.play(path.reversed.toList()), isTrue);
      expect(d.progress[ElementTile.salt] ?? 0, credit);
      expect(d.board[path[1]], ElementTile.salt, reason: puzzle.id);
      expect(d.board[path[2]], ElementTile.semi, reason: puzzle.id);
    }
  });

  test('older openings deal their pre-crystallised Salt fresh', () {
    final data = jsonDecode(
      File('assets/puzzles/elements.json').readAsStringSync(),
    );
    final level = data['puzzles'][18];
    for (
      var version = PuzzleCatalog.boardVersion - 1;
      version >= 90;
      version--
    ) {
      if (savedDealOverrides['$version']?['019'] case final Map patch) {
        level.addAll(patch.cast<String, dynamic>());
      }
    }
    level['board'][2] = 'W.CbcdCC';
    level['board'][3] = 'SOeOfggW';
    final d = ElementDeal(replayCatalog(jsonEncode(data)).puzzles[18]);
    expect(d.board.where((t) => t.grain), everyElement(ElementTile.salt));
  });

  test('repeating one Salt corridor falls short on the Broken Road', () {
    final puzzle = catalog.puzzles.singleWhere((p) => p.id == '017');
    for (var left = 0; left < puzzle.size.columns - 1; left++) {
      final deal = ElementDeal(puzzle);
      while (!deal.finished) {
        final local = deal.options(traceDepth: 4).where((stroke) {
          return stroke.path.every((cell) {
            final column = deal.size.columnOf(cell);
            return column == left || column == left + 1;
          });
        }).toList()..sort((a, b) => deal.gains(b).compareTo(deal.gains(a)));
        if (local.isEmpty) break;
        expect(deal.play(local.first.path), isTrue);
      }
      expect(deal.moves, greaterThan(0), reason: 'columns starting at $left');
      expect(
        deal.progress[ElementTile.salt] ?? 0,
        lessThan(deal.level.goals[ElementTile.salt]!),
        reason: 'columns starting at $left',
      );
    }
  });

  test('staged boards keep an element budget across the deal', () {
    for (final puzzle in catalog.puzzles.where(
      (p) => p.elements.stagedRefills,
    )) {
      final draws = Random(942);
      for (var seed = 0; seed < 6; seed++) {
        final deal = ElementDeal(
          puzzle,
          refillSeed: puzzle.elements.chooseRefillSeed(draws),
        );
        final supplied = {
          for (final element in ElementLevel.stagedElements)
            element: deal.board.where((tile) => tile.goalKey == element).length,
        };
        void checkStock(List<ElementTile> board, Map<int, int> falls) {
          if (puzzle.id == '017') {
            expect(board.where((tile) => tile.grain), hasLength(lessThan(5)));
          }
          for (final arrival in falls.entries) {
            final goal = board[arrival.key].goalKey;
            if (arrival.value > puzzle.size.rowOf(arrival.key) &&
                supplied.containsKey(goal)) {
              supplied.update(goal, (count) => count + 1);
            }
          }
        }

        playBlind(
          puzzle,
          BlindPlayer(Persona.average, seed),
          startingDeal: deal,
          onTurn: (_, stroke, _, _) {
            for (final wave in stroke.resolutions) {
              if (wave.refillBefore case final refill?) {
                checkStock(refill.board, refill.falls);
              }
            }
            checkStock(deal.board, deal.fallRows);
          },
        );
        for (final amount in supplied.entries) {
          final minimum = deal.won ? deal.level.goals[amount.key] ?? 0 : 0;
          expect(
            amount.value,
            inInclusiveRange(minimum, ElementLevel.stagedSupplyLimit),
            reason: '${puzzle.id} $seed ${amount.key.name}',
          );
        }
      }
    }
  });

  test('crowded element boards keep individual quotas small', () {
    for (final puzzle in variants) {
      final goals = Map.of(puzzle.elements.goals)
        ..removeWhere((k, v) => !collection(k));
      if (goals.length < 3) continue;
      if (goals.length == 3 && !goals.containsKey(ElementTile.salt)) continue;
      final cap = goals.length >= 4 ? 10 : 13;
      expect(
        goals.values,
        everyElement(lessThanOrEqualTo(cap)),
        reason: puzzle.id,
      );
    }
  });

  test('ordinary refills keep supplying completed Salt and Sulfur goals', () {
    final puzzle = PuzzleDefinition.fromSavedBoard({
      'id': '140',
      'scene': 'foundry140',
      'textKey': 'foundry140',
      'lesson': <String>[],
      ...savedDealOverrides['42']['140'],
      ...savedDealOverrides['40']['140'],
      'goals': <String, dynamic>{'a': 8, 'u': 10, 't': 8},
      'maxRank': 7,
      'seed': 304381,
      'foolArrival': 0,
    }, allowsDiamonds: true);
    final deal = ElementDeal(puzzle);
    for (final goal in [ElementTile.salt, ElementTile.sulfur]) {
      deal.progress[goal] = deal.level.goals[goal]!;
    }
    final supplied = <ElementTile>{};
    for (var turn = 0; turn < 5; turn++) {
      final path = <int>[];
      for (final (i, tile) in deal.board.indexed) {
        if (tile == ElementTile.water) continue;
        deal.board[i] = ElementTile.cup;
        if (deal.size.rowOf(i) == 2) path.add(i);
      }
      expect(deal.play(path), isTrue);
      supplied.addAll(deal.board.map((tile) => tile.goalKey));
    }
    expect(supplied, containsAll([ElementTile.salt, ElementTile.sulfur]));
  });

  test('drops use their authored Salt stages and unlocked suited cards', () {
    for (final puzzle in catalog.puzzles) {
      final opening = ElementDeal(puzzle);
      expect(
        opening.board.where((t) => t.grain),
        everyElement(ElementTile.salt),
      );
      for (final tile in opening.board.where((tile) => tile.numbered)) {
        expect(
          tile.rank,
          inInclusiveRange(2, opening.level.maxRank),
          reason: puzzle.id,
        );
      }
      final saltStages = <ElementTile>{};
      var droppedCard = false;
      void checkDrop(List<ElementTile> board, Map<int, int> falls) {
        for (final entry in falls.entries) {
          if (entry.value <= puzzle.size.rowOf(entry.key)) continue;
          final tile = board[entry.key];
          if (tile.grain) {
            saltStages.add(tile);
            if (!opening.level.stagedRefills) expect(tile, ElementTile.salt);
          }
          if (tile.numbered) {
            droppedCard = true;
            expect(tile.rank, inInclusiveRange(2, opening.level.maxRank));
            expect(tile.cardSuit?.pip, isTrue);
          }
        }
      }

      final draws = Random(953);
      for (var seed = 0; seed < 12; seed++) {
        final deal = ElementDeal(
          puzzle,
          refillSeed: puzzle.elements.chooseRefillSeed(draws),
        );
        playBlind(
          puzzle,
          BlindPlayer(Persona.average, seed),
          startingDeal: deal,
          onTurn: (_, stroke, _, _) {
            for (final stage in stroke.resolutions) {
              if (stage.refillBefore case final refill?) {
                checkDrop(refill.board, refill.falls);
              }
            }
            checkDrop(deal.board, deal.fallRows);
          },
        );
        if ((droppedCard || opening.level.maxRank == 0) &&
            (opening.level.saltEvery == 0 ||
                saltStages.isNotEmpty &&
                    (!opening.level.stagedRefills ||
                        saltStages.contains(ElementTile.salt) &&
                            saltStages.length > 1))) {
          break;
        }
      }
      expect(
        saltStages.isNotEmpty,
        opening.level.saltEvery > 0,
        reason: puzzle.id,
      );
      if (opening.level.stagedRefills && opening.level.saltEvery > 0) {
        expect(saltStages, contains(ElementTile.salt), reason: puzzle.id);
        expect(
          saltStages.any((tile) => tile.hits > 1),
          isTrue,
          reason: puzzle.id,
        );
      }
      if (droppedCard) {
        expect(
          opening.level.maxRank,
          greaterThanOrEqualTo(2),
          reason: puzzle.id,
        );
      }
    }
  });

  test('the unseeded reference replay reproduces the Fool shuffle', () {
    final d = ElementDeal(catalog.puzzles[18]), replay = ElementDeal(d.puzzle);
    final before = List.of(d.board);
    final tap = d.lesson!;
    expect(d.inspect(tap)!.kind, ElementMove.renew);
    expect(d.play(tap), true);
    expect(replay.play(tap), true);
    expect(d.arrivals, 1);
    expect(
      d.board,
      unorderedEquals([
        for (final (i, tile) in before.indexed)
          if (tile == ElementTile.fool)
            ElementTile.cup
          else if (d.covered(i))
            tile
          else
            tile.aged,
      ]),
    );
    final diamond = d.practiceDiamond!;
    expect(diamond.kind, ElementMove.diamond);
    expect(d.gains(diamond), greaterThanOrEqualTo(5));
    expect(d.board, replay.board);
    expect(
      d.board.indexed.where((e) => e.$2 != before[e.$1]).length,
      greaterThan(d.board.length ~/ 2),
    );
    expect(
      d.board.indexed
          .where((e) => !d.covered(e.$1) && e.$2.grain)
          .map((e) => e.$2),
      everyElement(ElementTile.settling),
    );
    expect(d.progress.values, everyElement(0));
    expect(d.lesson, isNull);
    expect(ElementTile.salt.aged.aged, ElementTile.semi);
    expect(ElementTile.semi.aged.aged, ElementTile.crystal);
  });
  test(
    'the Fool creates a Salt diamond and returns for independent practice',
    () {
      final p = catalog.puzzles[18];
      final diamonds = <String>{};
      expect(p.elements.foolArrival, 7);
      var diamondAvailable = false, twoAvailable = false;
      for (final seed in seeds) {
        final d = ElementDeal(p, refillSeed: seed);
        expect(
          d.outlines.where(
            (shape) =>
                shape.path.map((i) => d.board[i].base).toSet().length == 1,
          ),
          isEmpty,
        );
        expect(d.play(d.lesson!), isTrue);
        expect(d.suggestedStroke, isNull);
        final diamond = d.practiceDiamond!;
        diamonds.add(diamond.path.join(','));
        expect(diamond.kind, ElementMove.diamond);
        expect(
          d.scrolls.map((i) => d.board[i]),
          everyElement(ElementTile.salt),
        );
        expect(d.play(diamond.path), isTrue);
        expect(d.halfOpenScrolls, d.scrolls);
        expect(d.progress[ElementTile.salt], 6);
        expect(d.level.goals[ElementTile.salt], 10);
        expect(d.lesson, isNull);
        if (d.arrivals < d.level.foolArrival) {
          expect(d.practiceFoolArrived, isFalse);
          final trace = d.options().firstWhere(
            (move) => move.kind == ElementMove.trace,
          );
          expect(d.play(trace.path), isTrue);
        }
        final cap = d.board.indexOf(ElementTile.fool);
        expect(d.practiceFoolArrived, isTrue);
        expect(d.arrivals, greaterThanOrEqualTo(d.level.foolArrival));
        expect(cap, greaterThanOrEqualTo(0));
        expect(d.gilded, isEmpty);
        expect(d.scrolls, hasLength(3));
        expect(
          d.scrolls.map((i) => d.board[i].traceable),
          everyElement(isTrue),
        );
        expect(
          d.scrolls.map(d.size.columnOf),
          unorderedEquals(d.level.scrolls.map(d.size.columnOf)),
        );
        expect(d.inspect([cap])!.kind, ElementMove.renew);
        final wait = ElementDeal(p, refillSeed: seed);
        expect(wait.play(wait.lesson!), isTrue);
        expect(wait.play(diamond.path), isTrue);
        final trace = wait.options().firstWhere(
          (m) => m.kind == ElementMove.trace,
        );
        expect(wait.play(trace.path), isTrue);
        expect(wait.board, contains(ElementTile.fool));
        expect(d.play([cap]), isTrue);
        expect(d.practiceFoolArrived, isFalse);
        final options = d.options(traceDepth: 3);
        expect(options.where((m) => m.kind == ElementMove.trace), isNotEmpty);
        diamondAvailable |= options.any(
          (m) => m.kind == ElementMove.diamond && d.gains(m) > 0,
        );
        twoAvailable |= options.any(
          (m) => m.kind == ElementMove.make && m.path.length == 3,
        );
        expect(d.board, isNot(contains(ElementTile.fool)));
        expect(d.finished, isFalse);
      }
      expect(diamondAvailable, isTrue);
      expect(twoAvailable, isTrue);
      expect(diamonds.length, greaterThan(1));
    },
  );

  test(
    'the free Fool rearranges the same stock and helps about half the time',
    () {
      final data =
          jsonDecode(File(PuzzleCatalog.assetPath).readAsStringSync()) as Map;
      final level = data['puzzles'][18] as Map;
      level['lesson'] = [];
      data['puzzles'] = [level];
      data['diamondFrom'] = '019';

      List<int> opportunities(ElementDeal d) {
        var squares = 0,
            diamonds = 0,
            smallSquares = 0,
            smallDiamonds = 0,
            bestGain = 0;
        for (final move in d.options(traceDepth: 2).where((m) => m.isShape)) {
          final gain = d.gains(move);
          if (gain > bestGain) bestGain = gain;
          final p = move.path;
          final width = d.size.columnOf(p[1]) - d.size.columnOf(p.first);
          if (move.kind == ElementMove.diamond) {
            diamonds++;
            if (width == 1) smallDiamonds++;
          } else if (width == d.size.rowOf(p[2]) - d.size.rowOf(p.first)) {
            squares++;
            if (width == 1) smallSquares++;
          }
        }
        return [smallSquares, smallDiamonds, squares, diamonds, bestGain];
      }

      var improved = 0;
      for (var seed = 1; seed <= 256; seed++) {
        level['seed'] = seed;
        final puzzle = replayCatalog(jsonEncode(data)).puzzles.single;
        final deal = ElementDeal(puzzle), base = ElementDeal(puzzle);
        final cap = deal.board.indexOf(ElementTile.fool);
        for (final (i, tile) in base.board.indexed) {
          if (base.covered(i)) continue;
          base.board[i] = tile == ElementTile.fool
              ? ElementTile.values[seed % 4]
              : tile.aged;
        }
        expect(deal.play([cap]), isTrue);
        expect(deal.arrivals, 1);
        expect(deal.board, unorderedEquals(base.board), reason: 'seed $seed');
        expect(deal.board, isNot(base.board));
        final before = opportunities(base), after = opportunities(deal);
        for (var i = 0; i < before.length; i++) {
          expect(
            after[i],
            greaterThanOrEqualTo(before[i]),
            reason: 'seed $seed',
          );
        }
        if (after[0] + after[1] > before[0] + before[1]) improved++;
      }
      expect(improved, inInclusiveRange(110, 146));
    },
  );
}
