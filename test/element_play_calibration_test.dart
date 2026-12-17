import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'element_play_calibration.dart';
import 'element_replays.dart';

String _percent(double rate) => '${(rate * 100).toStringAsFixed(1)}%';

String _clears(ElementCohort cohort, int cap) =>
    '${cohort.winsBy(cap).length}/${cohort.attempts.length}';

String _turns(ElementCohort cohort, int cap) {
  final turns = cohort.winsBy(cap).map((attempt) => attempt.clearTurn!).toList()
    ..sort();
  if (turns.isEmpty) return '—';
  return [
    0.25,
    0.50,
    0.90,
  ].map((quantile) => turns[(quantile * turns.length).ceil() - 1]).join(' / ');
}

String _attemptDetails(ElementCalibrationResult result) {
  final puzzle = result.puzzle;
  final opening = ElementDeal(puzzle);
  while (opening.lesson != null &&
      !opening.level.optionalGuide &&
      !opening.finished) {
    if (!opening.play(opening.lesson!)) {
      throw StateError('Invalid guide on ${puzzle.id}');
    }
  }
  final remaining = [
    for (final goal in opening.level.goals.entries)
      '${goal.key.name} ${(goal.value - (opening.progress[goal.key] ?? 0)).clamp(0, goal.value)}',
  ].join(', ');
  final hits = opening.board
      .where((tile) => tile.grain)
      .fold(0, (total, tile) => total + tile.hits);
  final holdout = result.holdout;
  final learner = result.learnerHoldout;
  final failedCounters = holdout.blockerCounts.entries
      .map(
        (goal) =>
            '${goal.key.name} ${goal.value}/${learner.blockerCounts[goal.key]}',
      )
      .join(', ');
  String drought(int Function(ElementCohort, ElementTile) measure) => holdout
      .blockerCounts
      .keys
      .map(
        (goal) =>
            '${goal.name} ${measure(holdout, goal)}/${measure(learner, goal)}',
      )
      .join(', ');
  final absent = drought((cohort, goal) => cohort.absentTurnPercentile(goal));
  final unavailable = drought(
    (cohort, goal) => cohort.unavailableTurnPercentile(goal),
  );
  final dry = drought((cohort, goal) => cohort.dryTurnPercentile(goal));
  final wins = holdout.winsBy(puzzle.limit);
  final missed = holdout.attempts.where((run) => run.missedTurns > 0);
  final recovered = wins.where((run) => run.missedTurns > 0).length;
  final noDiamond = wins.where((run) => run.diamonds == 0).length;
  final suitDrought = holdout.attempts
      .map((run) => run.longestSuitDrought)
      .reduce((a, b) => a > b ? a : b);
  final diamondTurns = holdout.attempts.fold(
    0,
    (n, run) => n + run.targetDiamondTurns,
  );
  final freeTurns = holdout.attempts.fold(0, (n, run) => n + run.freeTurns);
  final diamondAvailability =
      puzzle.allowsDiamonds && opening.level.goals.keys.any((goal) => goal.pip)
      ? _percent(diamondTurns / freeTurns)
      : '—';
  return '| ${puzzle.id} | ${opening.remaining}, $remaining, $hits Salt hits '
      '| $failedCounters | $absent | $unavailable | $dry | $recovered/${missed.length} '
      '| $noDiamond/${wins.length} | $suitDrought | $diamondAvailability |';
}

Future<List<ElementCalibrationResult>> _measureAll(
  ElementCalibration calibration,
  int workers,
) async {
  final dart = '${Platform.environment['FLUTTER_ROOT']}/bin/dart';
  final scratch = await Directory.systemTemp.createTemp('calibration');
  final kernel = '${scratch.path}/worker.dill';
  final compiled = await Process.run(dart, [
    'compile',
    'kernel',
    'test/element_calibration_worker.dart',
    '-o',
    kernel,
  ]);
  if (compiled.exitCode != 0) throw StateError('${compiled.stderr}');
  final boards = calibration.catalog.puzzles.length;
  final jobs = [
    for (var index = boards - 1; index >= 0; index--)
      for (final profile in ElementPlayer.values)
        for (final seed in calibrationSeeds) (index, profile, seed),
  ];
  final attempts = <(int, ElementPlayer, int), List<ElementAttempt>>{};
  var next = 0;
  Future<void> work() async {
    final process = await Process.start(dart, [kernel]);
    process.stderr.listen(stderr.add);
    final replies = StreamIterator(
      process.stdout.transform(utf8.decoder).transform(const LineSplitter()),
    );
    while (next < jobs.length) {
      final job = jobs[next++];
      final (index, profile, seed) = job;
      process.stdin.writeln('$index ${profile.name} $seed');
      await process.stdin.flush();
      if (!await replies.moveNext()) {
        throw StateError('Calibration worker stopped at board ${index + 1}');
      }
      attempts[job] = [
        for (final attempt in jsonDecode(replies.current) as List)
          decodeElementAttempt(attempt as Map<String, dynamic>),
      ];
    }
    await process.stdin.close();
    await process.exitCode;
  }

  try {
    await Future.wait([for (var w = 0; w < workers; w++) work()]);
  } finally {
    await scratch.delete(recursive: true);
  }
  return [
    for (var index = 0; index < boards; index++)
      calibration.assemble(
        index,
        (profile, seed) => attempts[(index, profile, seed)]!,
      ),
  ];
}

Iterable<String> _starSummary(
  List<ElementCalibrationResult> results,
  List<String> regressions,
) sync* {
  for (final name in [
    'onboarding',
    ...PuzzleDifficulty.values.map((tier) => tier.name),
  ]) {
    final boards = results.where(
      (r) => (r.onboarding ? 'onboarding' : r.puzzle.difficulty.name) == name,
    );
    final rates = ElementStarRates(boards.map((b) => b.checking));
    double weightedTarget(double Function(ElementCalibrationResult) target) =>
        boards.fold<double>(
          0,
          (sum, board) =>
              sum +
              target(board) * board.checking.winsBy(board.puzzle.limit).length,
        ) /
        rates.wins;
    for (final board in boards) {
      final share = board.checking.threeStarShare(board.puzzle.limit);
      if (share < board.threeStarFloor) {
        regressions.add(
          '${board.puzzle.id} three stars ${_percent(share)}, minimum ${_percent(board.threeStarFloor)}',
        );
      }
    }
    for (final (rating, share, goal) in [
      ('three stars', rates.share(3), weightedTarget((b) => b.threeStarTarget)),
      (
        'at least two stars',
        rates.share(3) + rates.share(2),
        weightedTarget((b) => b.atLeastTwoTarget),
      ),
    ]) {
      if ((share - goal).abs() > .05 + 1e-9) {
        regressions.add(
          '$name $rating ${_percent(share)}, target ${_percent(goal)}',
        );
      }
    }
    yield '| $name | ${rates.wins}/${rates.attempts} '
        '| ${rates.counts[3]}/${rates.attempts} (${_percent(rates.perAttempt)}) '
        '| ${_percent(rates.share(3))} | ${_percent(rates.share(2))} | ${_percent(rates.share(1))} |';
  }
}

void main() {
  final catalog = File(PuzzleCatalog.assetPath).readAsStringSync();
  final calibration = ElementCalibration(catalog);
  const baselinePath = 'test/element_calibration_baseline.json';

  test('attention follows unfinished counters as a crowded deal clears', () {
    final remaining = {
      ElementTile.salt: 7,
      ElementTile.sulfur: 5,
      ElementTile.seven: 1,
      ElementTile.tin: 4,
      ElementTile.copperOre: 0,
    };
    for (final profile in ElementPlayer.values) {
      final random = Random(17), replay = Random(17);
      final seen = <ElementTile>{};
      for (var turn = 0; turn < 24; turn++) {
        final focus = elementGoalFocus(remaining, profile, random);
        expect(focus, elementGoalFocus(remaining, profile, replay));
        expect(focus, hasLength(profile == ElementPlayer.learner ? 1 : 2));
        seen.addAll(focus);
      }
      expect(seen, remaining.keys.where((g) => remaining[g]! > 0).toSet());
      final pair = {...remaining, ElementTile.salt: 0, ElementTile.tin: 0};
      expect(elementGoalFocus(pair, profile, random), {
        ElementTile.sulfur,
        ElementTile.seven,
      });
    }
  });

  test('Salt softening is visible progress even before the counter moves', () {
    final puzzle = calibration.catalog.puzzles.firstWhere((p) => p.id == '016');
    final deal = ElementDeal(puzzle);
    final path = ['C1', 'C2'].map(deal.size.parseCell).toList();
    deal.board[path.first] = ElementTile.crystal;
    deal.board[path.last] = ElementTile.semi;
    final move = deal.inspect(path)!;
    expect(deal.gains(move), 0);
    expect(
      visibleElementAdvances(deal, move, deal.level.goals)[ElementTile.salt],
      closeTo(1 / 3 + 1 / 2, .0001),
    );
  });

  test('a requested Five or Six can enter the simulated scan', () {
    expect(elementScanDepth({ElementTile.five: 1}), 5);
    expect(elementScanDepth({ElementTile.six: 1}), 6);
    expect(elementScanDepth({ElementTile.six: 0, ElementTile.salt: 12}), 4);
  });

  test('visible scores are independent of upcoming cascade refills', () {
    final raw = jsonDecode(catalog) as Map<String, dynamic>;
    final row = (raw['puzzles'] as List)
        .cast<Map<String, dynamic>>()
        .singleWhere((row) => row['id'] == '063');
    final first = ElementDeal(
      calibration.catalog.puzzles.singleWhere((p) => p.id == '063'),
    );
    row['seed'] = 1;
    final alternative = PuzzleCatalog.parse(jsonEncode(raw)).puzzles
        .singleWhere((p) => p.id == '063');
    final second = ElementDeal(alternative);
    expect(second.board, first.board);
    final path = 'B2 C2 D2'.split(' ').map(first.size.parseCell).toList();
    final move = first.inspect(path)!;
    final other = second.inspect(path)!;
    expect(move.cascades, isTrue);
    expect(first.gains(move), isNot(second.gains(other)));
    expect(
      visibleElementAdvances(first, move, first.level.goals),
      visibleElementAdvances(second, other, second.level.goals),
    );
  });

  ElementCohort cohort(PuzzleDefinition puzzle, List<int?> turns) =>
      ElementCohort([
        for (final turn in turns)
          (
            clearTurn: turn,
            guidedTurns: puzzle.compulsoryMoves,
            missing: const {},
            dryTurns: const {},
            absentTurns: const {},
            unavailableTurns: const {},
            missedTurns: 0,
            diamonds: 0,
            longestSuitDrought: 0,
            freeTurns: (turn ?? puzzle.limit) - puzzle.compulsoryMoves,
            targetDiamondTurns: 0,
          ),
      ], puzzle);

  test('win-rate tuning and stars with tutorial credit are separate', () {
    final puzzle = calibration.catalog.puzzles.firstWhere((p) => p.id == '016');
    final atPar = puzzle.par + puzzle.compulsoryMoves;
    final tuning = cohort(puzzle, [
      ...List.filled(50, atPar),
      ...List.filled(14, atPar + 1),
      ...List.filled(11, 32),
      ...List.filled(25, null),
    ]);
    final holdout = cohort(puzzle, [
      ...List.filled(10, atPar),
      ...List.filled(20, 32),
      ...List.filled(70, null),
    ]);
    final result = ElementCalibrationResult(
      typical: tuning,
      learner: tuning,
      holdout: holdout,
      learnerHoldout: holdout,
      teaching: false,
    );
    expect(result.recommendedMoves, 32);
    expect(tuning.threeStarShare(32), closeTo(50 / 75, 1e-9));
    expect(holdout.threeStarShare(32), closeTo(10 / 30, 1e-9));
    expect(result.observedTier, 'Extra Hard');
    expect(result.findings(), contains('candidate budget misses target'));
  });

  test('three-star targets ease onboarding and decline to fixed floors', () {
    final previous = <PuzzleDifficulty, double>{};
    for (final puzzle in calibration.catalog.puzzles) {
      final sample = cohort(puzzle, [puzzle.limit]);
      final result = ElementCalibrationResult(
        typical: sample,
        learner: sample,
        holdout: sample,
        learnerHoldout: sample,
        teaching: false,
      );
      final floor = switch (puzzle.difficulty) {
        PuzzleDifficulty.normal => .75,
        PuzzleDifficulty.hard => .50,
        PuzzleDifficulty.superHard => .25,
      };
      final target = result.threeStarTarget;
      expect(
        target,
        inInclusiveRange(floor, previous[puzzle.difficulty] ?? floor + .15),
      );
      if (int.parse(puzzle.id) <= 11) expect(target, .90);
      if (puzzle.id == '140') expect(target, closeTo(.771, 1e-9));
      previous[puzzle.difficulty] = target;
    }
  });

  test('cutoffs use tuning wins, credit required moves and keep holdout independent', () {
    final puzzle = calibration.catalog.puzzles.singleWhere(
      (p) => p.id == '016',
    );
    final guide = puzzle.compulsoryMoves;
    final tuning = cohort(puzzle, [
      ...List.filled(6, guide + 5),
      ...List.filled(12, guide + 6),
      guide + 7,
      guide + 8,
      ...List.filled(5, null),
    ]);
    final holdout = cohort(puzzle, List.filled(25, puzzle.limit));
    final result = ElementCalibrationResult(
      typical: tuning,
      learner: holdout,
      holdout: holdout,
      learnerHoldout: holdout,
      teaching: false,
    );
    expect(result.threeStarTarget, closeTo(.895, 1e-9));
    expect(result.recommendedStars, (6, 7));
    expect(ElementStarRates([holdout]).share(1), 1);
  });

  test('regressions catch worsening losses when clear rates are flat', () {
    expect(
      elementCalibrationRegressions(
        '020',
        {
          'scores': [0.50, 0.0, 0.85, 0.85],
          'findings': ['learner clear rate low'],
        },
        {
          'scores': [0.50, 0.0, 0.85, 0.75],
          'findings': ['learner clear rate low', 'learner difficulty jump'],
        },
      ),
      [
        'learner difficulty jump',
        'learner goal completion fell from 85.0% to 75.0%',
      ],
    );
  });

  test('learner findings and score checks end after 020', () {
    for (final id in ['020', '021']) {
      final puzzle = calibration.catalog.puzzles.singleWhere((p) => p.id == id);
      final losses = cohort(puzzle, List.filled(256, null));
      final result = ElementCalibrationResult(
        typical: losses,
        learner: losses,
        holdout: losses,
        learnerHoldout: losses,
        teaching: true,
      );
      final findings = result.findings(previousLearnerRate: 1);
      expect(findings, contains('clear rate low'));
      expect(findings.contains('learner clear rate low'), id == '020');
      expect(findings.contains('learner difficulty jump'), id == '020');
      expect(
        elementCalibrationRegressions(
          id,
          {
            'scores': [.8, .7, .9, .8],
            'findings': <String>[],
          },
          {
            'scores': [.7, .5, .8, .6],
            'findings': <String>[],
          },
        ),
        [
          'average clears fell from 80.0% to 70.0%',
          if (id == '020') 'learner clears fell from 70.0% to 50.0%',
          'average goal completion fell from 90.0% to 80.0%',
          if (id == '020') 'learner goal completion fell from 80.0% to 60.0%',
        ],
      );
    }
  });

  test('a new board needs a reviewed calibration baseline', () {
    const inBand = {
      'scores': [.75, .60, .95, .90],
      'findings': <String>[],
    };
    expect(elementCalibrationRegressions('121', null, inBand), [
      'missing reviewed calibration baseline',
    ]);
    expect(elementCalibrationRegressions('121', inBand, inBand), isEmpty);
  });

  test('a baseline update cannot waive a board’s authored clear-rate band', () {
    const aboveBand = {
      'scores': [.99, .85, .99, .98],
      'findings': ['clear rate high'],
    };
    const belowBand = {
      'scores': [.40, .25, .85, .80],
      'findings': ['clear rate low'],
    };
    expect(elementCalibrationRegressions('121', aboveBand, aboveBand), [
      'clear rate high',
    ]);
    expect(elementCalibrationRegressions('121', belowBand, belowBand), [
      'clear rate low',
    ]);
    expect(elementCalibrationRegressions('016', aboveBand, aboveBand), isEmpty);
    expect(elementCalibrationRegressions('016', belowBand, belowBand), [
      'clear rate low',
    ]);
  });

  test('element campaign calibration matches the reviewed baseline', () async {
    final baseline = jsonDecode(
      File(baselinePath).readAsStringSync(),
    ) as Map<String, dynamic>;
    final workers = max(4, Platform.numberOfProcessors - 2);
    final results = (await _measureAll(calibration, workers))
      ..sort(
        (a, b) => int.parse(a.puzzle.id).compareTo(int.parse(b.puzzle.id)),
      );
    final observed = <String, Object>{};
    final regressions = <String>[];
    final summary = [
      '# Element campaign difficulty',
      '',
      'Each profile has $calibrationAttempts attempts per cohort. The two cohorts use '
          'decision seeds starting at ${calibrationSeeds[0]} and ${calibrationSeeds[1]}. '
          'With three or more unfinished goals, the average player focuses on two '
          'and the learner on one. Both can advance other goals incidentally. '
          'Three-star and short wins are shares of holdout wins at the authored limit. '
          'Only compulsory guide strokes are credited for stars. '
          'Observed tiers use average clears at the authored cap. Candidate caps preserve '
          'the authored tier and its refill behaviour. Candidates are fitted on calibration '
          'seeds and checked against holdout seeds. The forecast keeps refill pacing at '
          'the authored cap. Changing that cap needs a fresh calibration. '
          'Learner results inform calibration through 020 and are descriptive from 021. Rates are simulated.',
      '',
      '## Star ratings',
      '',
      'The first cohort sets the cutoffs. Holdout wins below use learners through 011 and average players thereafter. '
          'Both cutoffs count chosen moves only. The three rating shares use wins as their denominator.',
      '',
      '| Tier | Wins / attempts | Three stars / attempts | Three stars / wins | Two stars / wins | One star / wins |',
      '|---|---:|---:|---:|---:|---:|',
      ..._starSummary(results, regressions),
      '',
      '## Board results',
      '',
      '| Level | Authored tier | Cap / three-star moves / two-star moves | Saved fastest / recovery | Average-player clears | Learner clears '
          '| Observed tier | Candidate cap | Candidate holdout clears '
          '| Holdout clear moves (25th / median / 90th) | Three-star wins | Wins in ≤4 moves | Review |',
      '|---|---|---:|---:|---:|---:|---|---:|---:|---:|---:|---:|---|',
    ];
    final details = [
      '',
      '## Holdout play observations',
      '',
      'Paired values show average / learner unless the column specifies one profile. '
          'Salt hits describe the grains visible when the compulsory guide ends. '
          'Drought columns show the 90th percentile of the longest run in each attempt. '
          'Piece drought counts turns with no copy of the needed piece. For Salt it counts '
          'grains that clear in one hit and for Sulfur it counts collectible stages. '
          'The available and noticed columns measure progress through legal strokes and through '
          'the player’s sampled strokes. Softening Salt advances it.',
      '',
      '| Level | Post-guide moves, remaining goals and visible Salt hits '
          '| Unfinished goal counts | Piece drought | No available advance | No noticed advance | Average-player clears after a missed score '
          '| Average-player clears without a free-play diamond | Average-player suit drought '
          '| Average-player turns offering a needed suit diamond |',
      '|---|---|---|---|---|---|---:|---:|---:|---:|',
    ];
    for (final (index, result) in results.indexed) {
      final puzzle = result.puzzle;
      final previous = index == 0 ? null : results[index - 1];
      final consecutive =
          int.parse(puzzle.id) - int.parse(previous?.puzzle.id ?? '0') == 1;
      final snapshot = elementCalibrationSnapshot(
        result,
        previousLearnerRate: consecutive ? previous?.learnerRate : null,
      );
      observed[puzzle.id] = snapshot;
      final existing = baseline[puzzle.id] as Map<String, dynamic>?;
      for (final reason in elementCalibrationRegressions(
        puzzle.id,
        existing,
        snapshot,
      )) {
        regressions.add('${puzzle.id} $reason');
      }
      final findings = (snapshot['findings']! as List<String>).join(', ');
      final cap = puzzle.limit;
      final candidate = result.recommendedMoves;
      final authoredTier = result.onboarding
          ? 'onboarding'
          : puzzle.difficulty.name;
      final cutoffs = result.recommendedStars;
      if ((puzzle.par, puzzle.twoStarMoves) != cutoffs) {
        regressions.add(
          '${puzzle.id} star cutoffs ${puzzle.par}/${puzzle.twoStarMoves}, calibrated $cutoffs',
        );
      }
      final replays = elementReplays[puzzle.id];
      final fastest = replays?['clear'] == null
          ? null
          : fastestElementClear(replays!);
      final recovery = replays?['recovery']?.split(';').length;
      if (fastest == null || recovery == null) {
        regressions.add('${puzzle.id} missing clear or recovery replay');
      }
      summary.add(
        '| ${puzzle.id} | $authoredTier | $cap / ${puzzle.par} / ${puzzle.twoStarMoves} '
        '| ${fastest ?? "—"} / ${recovery ?? "—"} '
        '| ${_clears(result.typical, cap)} · ${_clears(result.holdout, cap)} '
        '| ${_clears(result.learner, cap)} · ${_clears(result.learnerHoldout, cap)} '
        '| ${result.observedTier} | $candidate '
        '| ${_clears(result.checking, candidate)} '
        '| ${_turns(result.checking, cap)} | ${_percent(result.checking.threeStarShare(cap))} '
        '| ${_percent(result.checking.shareOfWins(cap, (run) => run.clearTurn! <= 4))} '
        '| ${findings.isEmpty ? "—" : findings} |',
      );
      details.add(_attemptDetails(result));
    }
    final file = File('build/element-difficulty.md');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync('${[...summary, ...details].join('\n')}\n');
    File('build/element-calibration-candidate.json').writeAsStringSync(
      '${const JsonEncoder.withIndent("  ").convert(observed)}\n',
    );
    final reviewCount = observed.values
        .cast<Map<String, Object>>()
        .where((row) => (row['findings']! as List).isNotEmpty)
        .length;
    stdout.writeln(
      'Calibration review: $reviewCount of ${results.length} boards have findings. See ${file.path}.',
    );
    expect(
      regressions,
      isEmpty,
      reason: 'Review ${file.path} for calibration regressions',
    );
  }, timeout: const Timeout(Duration(minutes: 20)));
}
