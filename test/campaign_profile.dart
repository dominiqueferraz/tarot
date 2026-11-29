import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:tarot_squared/fool/puzzle_deal.dart';

import 'campaign_players.dart';

const _runsAllowed = 2;
const _siblingSupplies = 4;
const _siblingRuns = 12;

enum DifficultyCheck {
  clears('players who clear', percent: true),
  threeStars('players who earn three stars', percent: true),
  pacing('typical moves / limit'),
  recovery('planner clears after two weak opening strokes', percent: true),
  midgameRecovery(
    'planner clears after one weak mid-deal stroke',
    percent: true,
  ),
  approaches('distinct winning approaches'),
  backToBack('back-to-back repeated strokes', percent: true),
  streak('longest repeated streak'),
  recurrence('recurring boards', percent: true),
  loopShare('goal earned from one outline or trace', percent: true),
  drought('longest scoring drought'),
  outcomeSpread('planner spread on this supply'),
  supplySwing('supply effect on pacing'),
  spareGap('moves between fastest verified clear and 20% spare'),
  pacingStep('pacing change from the previous level in its tier'),
  tierGap('pacing below the typical Normal level');

  const DifficultyCheck(this.label, {this.percent = false});

  final String label;
  final bool percent;

  String format(num value) => percent
      ? '${(value * 100).toStringAsFixed(1)}%'
      : value is int
      ? '$value'
      : value.toStringAsFixed(2);
}

typedef DifficultyBand = ({num minimum, num maximum});

const _any = double.infinity;

Map<DifficultyCheck, DifficultyBand> difficultyBands(
  PuzzleDifficulty difficulty,
) {
  final (clears, threeStars, pacing, recovery) = switch (difficulty) {
    PuzzleDifficulty.normal => (
      (minimum: .7, maximum: 1),
      (minimum: .4, maximum: .65),
      (minimum: .65, maximum: .9),
      .75,
    ),
    PuzzleDifficulty.hard => (
      (minimum: .6, maximum: .85),
      (minimum: .25, maximum: .5),
      (minimum: .75, maximum: 1),
      .5,
    ),
    PuzzleDifficulty.superHard => (
      (minimum: .35, maximum: .65),
      (minimum: .1, maximum: .35),
      (minimum: .85, maximum: 1.1),
      .25,
    ),
  };
  return {
    DifficultyCheck.clears: clears,
    DifficultyCheck.threeStars: threeStars,
    DifficultyCheck.pacing: pacing,
    DifficultyCheck.recovery: (minimum: recovery, maximum: 1),
    DifficultyCheck.midgameRecovery: (minimum: recovery, maximum: 1),
    DifficultyCheck.approaches: (minimum: 2, maximum: _any),
    DifficultyCheck.backToBack: (minimum: 0, maximum: .08),
    DifficultyCheck.streak: (minimum: 0, maximum: 3),
    DifficultyCheck.recurrence: (minimum: 0, maximum: .02),
    DifficultyCheck.loopShare: (minimum: 0, maximum: .5),
    DifficultyCheck.drought: (minimum: 0, maximum: 5),
    DifficultyCheck.outcomeSpread: (minimum: 0, maximum: .35),
    DifficultyCheck.supplySwing: (minimum: 0, maximum: .08),
    DifficultyCheck.spareGap: (
      minimum: 0,
      maximum: difficulty == PuzzleDifficulty.normal ? 0 : _any,
    ),
    DifficultyCheck.pacingStep: (minimum: 0, maximum: .25),
    DifficultyCheck.tierGap: (minimum: 0, maximum: 0),
  };
}

num bandDistance(DifficultyBand band, num value) => value < band.minimum
    ? band.minimum - value
    : math.max(0, value - band.maximum);

Map<DifficultyCheck, num> difficultyFailures(
  PuzzleDifficulty difficulty,
  Map<DifficultyCheck, num> measures,
) {
  final bands = difficultyBands(difficulty);
  return {
    for (final entry in measures.entries)
      if (bandDistance(bands[entry.key]!, entry.value) > 0)
        entry.key: entry.value,
  };
}

List<String> debtProblems(
  String id,
  PuzzleDifficulty difficulty,
  Map<DifficultyCheck, num> measures,
  Map<DifficultyCheck, num> debt,
) {
  final bands = difficultyBands(difficulty);
  const tolerance = .0051;
  final problems = [
    for (final check in debt.keys)
      if (!measures.containsKey(check))
        '$id no longer measures ${check.label}. Remove its recorded debt.',
  ];
  for (final entry in measures.entries) {
    final check = entry.key;
    final band = bands[check]!;
    final distance = bandDistance(band, entry.value);
    final recorded = debt[check];
    final allowed = band.maximum == _any
        ? 'at least ${check.format(band.minimum)}'
        : 'between ${check.format(band.minimum)} and '
              '${check.format(band.maximum)}';
    final measured =
        '$id ${check.label} is ${check.format(entry.value)} and belongs '
        '$allowed.';
    if (distance <= 0) {
      if (recorded != null) problems.add('$measured Remove its recorded debt.');
      continue;
    }
    if (recorded == null) {
      problems.add('$measured Fix the level or review it as new debt.');
      continue;
    }
    final change = distance - bandDistance(band, recorded);
    if (change > tolerance) {
      problems.add(
        '$measured It was ${check.format(recorded)}. Fix the level.',
      );
    } else if (change < -tolerance) {
      problems.add(
        '$measured It improved from ${check.format(recorded)}. Record the '
        'better value.',
      );
    }
  }
  return problems;
}

Map<String, Map<DifficultyCheck, num>> campaignCurve(
  Iterable<LevelProfile> profiles,
) {
  final normal = [
    for (final profile in profiles)
      if (profile.difficulty == PuzzleDifficulty.normal)
        profile[DifficultyCheck.pacing],
  ]..sort();
  final previous = <PuzzleDifficulty, num>{};
  final curve = <String, Map<DifficultyCheck, num>>{};
  for (final profile in profiles) {
    final pacing = profile[DifficultyCheck.pacing];
    final before = previous[profile.difficulty];
    curve[profile.id] = {
      if (before != null) DifficultyCheck.pacingStep: (pacing - before).abs(),
      if (profile.difficulty != PuzzleDifficulty.normal && normal.isNotEmpty)
        DifficultyCheck.tierGap: math.max(
          0,
          normal[normal.length ~/ 2] - pacing,
        ),
    };
    previous[profile.difficulty] = pacing;
  }
  return curve;
}

String debtEntry(String id, Map<DifficultyCheck, num> failures) {
  if (failures.isEmpty) return '';
  final lines = failures.entries.map(
    (entry) =>
        '    DifficultyCheck.${entry.key.name}: '
        '${entry.value is int ? entry.value : entry.value.toStringAsFixed(5)},',
  );
  return ["  '$id': {", ...lines, '  },'].join('\n');
}

class LevelProfile {
  LevelProfile({
    required this.id,
    required this.difficulty,
    required this.limit,
    required this.measures,
    required this.clearRates,
    required this.medians,
    required this.fastest,
    required this.siblingPacing,
    required this.choiceShare,
    required this.supply,
    this.midgameWitness,
    this.rankedMechanicUse = const {},
  });

  final String id;
  final PuzzleDifficulty difficulty;
  final int limit;
  final Map<DifficultyCheck, num> measures;
  final Map<PlayerStyle, double> clearRates;
  final Map<PlayerStyle, int> medians;
  final List<String>? fastest;
  final List<double> siblingPacing;
  final double choiceShare;
  final String supply;
  final ({int missedMove, String skippedScore, List<String> route})?
  midgameWitness;
  final Map<RankedMechanic, double> rankedMechanicUse;

  num operator [](DifficultyCheck check) => measures[check]!;

  Map<DifficultyCheck, num> get failures =>
      difficultyFailures(difficulty, measures);

  String get summary {
    String player(PlayerStyle style) =>
        '${style.name} ${(clearRates[style]! * 100).round()}% '
        'at ${medians[style]}';
    return '$id ${difficulty.name}, limit $limit | '
        '${[PlayerStyle.casual, PlayerStyle.steady, PlayerStyle.planner].map(player).join(', ')} | '
        'fastest ${fastest?.length ?? 'none'} | '
        '${measures.entries.map((entry) => '${entry.key.name} ${entry.key.format(entry.value)}').join(', ')} | '
        'choice ${(choiceShare * 100).round()}% | '
        'sibling pacing ${siblingPacing.map((pace) => pace.toStringAsFixed(2)).join('/')} | '
        '$supply';
  }
}

typedef _Job = ({
  PlayerStyle style,
  int firstSeed,
  int runs,
  int stumbles,
  int stumbleAfter,
  int sibling,
});

Future<LevelProfile> profileLevel(
  String catalogSource,
  String id, {
  List<List<String>> savedRoutes = const [],
}) async {
  final puzzle = PuzzleCatalog.parse(catalogSource).puzzles
      .singleWhere((puzzle) => puzzle.id == id);
  final stopAt = puzzle.limit * _runsAllowed;
  final jobs = <_Job>[];
  void schedule(
    PlayerStyle style,
    int runs, {
    int stumbles = 0,
    int stumbleAfter = 0,
    int sibling = 0,
  }) {
    const batch = 4;
    for (var start = 0; start < runs; start += batch) {
      jobs.add((
        style: style,
        firstSeed: 1000 + start,
        runs: math.min(batch, runs - start),
        stumbles: stumbles,
        stumbleAfter: stumbleAfter,
        sibling: sibling,
      ));
    }
  }

  schedule(PlayerStyle.casual, 20);
  schedule(PlayerStyle.steady, 20);
  schedule(PlayerStyle.planner, 20);
  schedule(PlayerStyle.looper, 8);
  schedule(PlayerStyle.tracer, 8);
  schedule(PlayerStyle.shaper, 8);
  schedule(PlayerStyle.planner, 12, stumbles: 2);
  if (puzzle.rankLimit != null) {
    schedule(PlayerStyle.planner, 12, stumbles: 1, stumbleAfter: 3);
  }
  for (var sibling = 1; sibling <= _siblingSupplies; sibling++) {
    schedule(PlayerStyle.planner, _siblingRuns, sibling: sibling);
  }

  final results = List<List<PlayedRun>?>.filled(jobs.length, null);
  var next = 0;
  Future<void> work() async {
    while (next < jobs.length) {
      final index = next++;
      final job = jobs[index];
      final source = _supplySource(catalogSource, id, stopAt, job.sibling);
      results[index] = await Isolate.run(
        () => _playJob(source, id, job, stopAt),
      );
    }
  }

  await Future.wait([
    for (var worker = 0; worker < Platform.numberOfProcessors; worker++) work(),
  ]);
  List<PlayedRun> runs(
    PlayerStyle style, {
    int stumbles = 0,
    int stumbleAfter = 0,
    int sibling = 0,
  }) => [
    for (final (index, job) in jobs.indexed)
      if (job.style == style &&
          job.stumbles == stumbles &&
          job.stumbleAfter == stumbleAfter &&
          job.sibling == sibling)
        ...results[index]!,
  ];

  final limit = puzzle.limit;
  int median(List<PlayedRun> runs) {
    final moves = [for (final run in runs) run.won ? run.moves : stopAt]
      ..sort();
    return moves[moves.length ~/ 2];
  }

  double clearRate(List<PlayedRun> runs) => runs.isEmpty
      ? 0
      : runs.where((run) => run.clearedWithin(limit)).length / runs.length;

  final planner = runs(PlayerStyle.planner);
  final steady = runs(PlayerStyle.steady);
  final everyday = [...planner, ...steady];
  final players = [...everyday, ...runs(PlayerStyle.casual)];
  final fresh = [
    for (final style in PlayerStyle.values) ...runs(style),
    ...runs(PlayerStyle.planner, stumbles: 2),
    ...runs(PlayerStyle.planner, stumbles: 1, stumbleAfter: 3),
  ];
  final table = CampaignTable(puzzle);
  final clears =
      [
          for (final route in savedRoutes) table.replay(route),
          ...fresh,
        ].where((run) => run.clearedWithin(limit)).toList()
        ..sort((a, b) => a.moves.compareTo(b.moves));
  final fastest = clears.firstOrNull;
  final playerClears = players
      .where((run) => run.clearedWithin(limit))
      .toList();
  final withinLimit = [
    for (final run in everyday)
      _RepeatSummary.of(run, limit, puzzle.guide.length),
  ];
  List<double> pace(List<PlayedRun> runs) => [
    for (final run in runs) (run.won ? run.moves : stopAt) / limit,
  ];
  final siblingPaces = [
    pace(planner.take(_siblingRuns).toList()),
    for (var sibling = 1; sibling <= _siblingSupplies; sibling++)
      pace(runs(PlayerStyle.planner, sibling: sibling)),
  ];
  final plannerPace = pace(planner)..sort();
  final choices = withinLimit.expand((run) => run.choices).toList();
  final midgame = runs(
    PlayerStyle.planner,
    stumbles: 1,
    stumbleAfter: 3,
  ).where((run) => run.misses.isNotEmpty).toList();
  final recoveries = midgame.where((run) => run.clearedWithin(limit)).toList()
    ..sort((a, b) => a.moves.compareTo(b.moves));
  final witness = recoveries.firstOrNull;
  return LevelProfile(
    id: id,
    difficulty: puzzle.difficulty,
    limit: limit,
    measures: {
      DifficultyCheck.clears: clearRate(players),
      DifficultyCheck.threeStars:
          players.where((run) => run.clearedWithin(puzzle.par)).length /
          players.length,
      DifficultyCheck.pacing: median(players) / limit,
      DifficultyCheck.recovery: clearRate(
        runs(PlayerStyle.planner, stumbles: 2),
      ),
      if (puzzle.rankLimit != null)
        DifficultyCheck.midgameRecovery: clearRate(midgame),
      DifficultyCheck.approaches: clears
          .map((run) => run.approach)
          .toSet()
          .length,
      DifficultyCheck.backToBack: _mean(
        withinLimit.map((run) => run.backToBack),
      ),
      DifficultyCheck.streak: _highDecile(
        withinLimit.map((run) => run.longestStreak),
      ),
      DifficultyCheck.recurrence: _mean(
        [
          ...withinLimit,
          for (final run in runs(PlayerStyle.looper))
            _RepeatSummary.of(run, limit, puzzle.guide.length),
        ].map((run) => run.recurringShare),
      ),
      DifficultyCheck.loopShare: _mean(
        withinLimit.map((run) => run.strongestShare(puzzle)),
      ),
      DifficultyCheck.drought: _highDecile(
        withinLimit.map((run) => run.longestDrought),
      ),
      DifficultyCheck.outcomeSpread:
          plannerPace[plannerPace.length * 9 ~/ 10] -
          plannerPace[plannerPace.length ~/ 10],
      DifficultyCheck.supplySwing: supplyEffect(siblingPaces),
      if (puzzle.rankLimit != null && fastest != null)
        DifficultyCheck.spareGap: (limit - fastest.moves - (limit / 5).round())
            .abs(),
    },
    clearRates: {
      for (final style in PlayerStyle.values) style: clearRate(runs(style)),
    },
    medians: {
      for (final style in PlayerStyle.values) style: median(runs(style)),
    },
    fastest: fastest?.route,
    siblingPacing: [for (final paces in siblingPaces) _mean(paces)],
    choiceShare: choices.isEmpty
        ? 0
        : choices.where((count) => count > 1).length / choices.length,
    midgameWitness: witness == null
        ? null
        : (
            missedMove: witness.misses.single,
            skippedScore: witness.missedScores[witness.misses.single]!,
            route: witness.route,
          ),
    rankedMechanicUse: {
      if (puzzle.rankLimit != null && playerClears.isNotEmpty)
        for (final mechanic in RankedMechanic.values)
          mechanic:
              playerClears
                  .where((run) => run.freePlayMechanics.contains(mechanic))
                  .length /
              playerClears.length,
    },
    supply: switch (puzzle.refill) {
      RibbonRefill(:final columns) =>
        'ribbons of ${columns.map((column) => column.length).join('/')}',
      GuidedRefill(:final supply) => 'guided from ${supply.length} weights',
    },
  );
}

List<PlayedRun> _playJob(String source, String id, _Job job, int stopAt) {
  final table = CampaignTable(
    PuzzleCatalog.parse(source).puzzles
        .singleWhere((puzzle) => puzzle.id == id),
  );
  return [
    for (var run = 0; run < job.runs; run++)
      table.play(
        job.style,
        job.firstSeed + run,
        stopAt: stopAt,
        stumbles: job.stumbles,
        stumbleAfter: job.stumbleAfter,
      ),
  ];
}

String _supplySource(String source, String id, int moves, int sibling) {
  final catalog = jsonDecode(source) as Map<String, Object?>;
  for (final entry in catalog['puzzles']! as List<Object?>) {
    final puzzle = entry! as Map<String, Object?>;
    if (puzzle['id'] != id) continue;
    puzzle['moves'] = moves;
    if (sibling == 0) continue;
    final refill = puzzle['refill']! as Map<String, Object?>;
    switch (refill['type']) {
      case 'guided':
        refill['seed'] = (refill['seed']! as int) + 1000 * sibling;
      case 'ribbons':
        final random = math.Random(sibling);
        refill['columns'] = [
          for (final column in (refill['columns']! as List).cast<String>())
            _rotateRibbon(column, random),
        ];
    }
  }
  return jsonEncode(catalog);
}

String _rotateRibbon(String ribbon, math.Random random) {
  final pieces = RegExp(r'[WCSO][1-5]?')
      .allMatches(ribbon)
      .map((match) => match.group(0)!)
      .toList();
  final offset = random.nextInt(pieces.length);
  return [...pieces.skip(offset), ...pieces.take(offset)].join();
}

class _RepeatSummary {
  _RepeatSummary._(
    this.footprints,
    this.progress,
    this.choices,
    this.recurrences,
  );

  factory _RepeatSummary.of(PlayedRun run, int limit, int guided) {
    final free = math.max(0, limit - guided);
    return _RepeatSummary._(
      run.footprints.take(free).toList(),
      run.progress.take(free).toList(),
      run.scoringChoices.take(free).toList(),
      run.recurrences.take(free).toList(),
    );
  }

  final List<String> footprints;
  final List<Map<int, int>> progress;
  final List<int> choices;
  final List<bool> recurrences;

  double get recurringShare =>
      recurrences.where((recurred) => recurred).length /
      math.max(1, recurrences.length);

  double get backToBack {
    var repeats = 0;
    for (var index = 1; index < footprints.length; index++) {
      if (footprints[index] == footprints[index - 1]) repeats++;
    }
    return repeats / math.max(1, footprints.length - 1);
  }

  int get longestStreak {
    var longest = 0;
    var current = 0;
    String? previous;
    for (final footprint in footprints) {
      current = footprint == previous ? current + 1 : 1;
      previous = footprint;
      longest = math.max(longest, current);
    }
    return longest;
  }

  int get longestDrought {
    var longest = 0;
    var current = 0;
    for (final earned in progress) {
      current = earned.isEmpty ? current + 1 : 0;
      longest = math.max(longest, current);
    }
    return longest;
  }

  double strongestShare(PuzzleDefinition puzzle) {
    final points = <(int, String), int>{};
    final uses = <(int, String), int>{};
    for (final (index, earned) in progress.indexed) {
      for (final entry in earned.entries) {
        final key = (entry.key, footprints[index]);
        points.update(
          key,
          (total) => total + entry.value,
          ifAbsent: () => entry.value,
        );
        uses.update(key, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    var strongest = 0.0;
    for (final entry in points.entries) {
      if (uses[entry.key]! < 2) continue;
      strongest = math.max(
        strongest,
        entry.value / puzzle.targets[entry.key.$1]!.quota,
      );
    }
    return strongest;
  }
}

double supplyEffect(List<List<double>> paces) {
  final means = paces.map(_mean).toList();
  final withinRuns = [
    for (final group in paces) _variance(group) / group.length,
  ];
  return math.sqrt(math.max(0, _variance(means) - _mean(withinRuns)));
}

double _variance(List<double> values) {
  final mean = _mean(values);
  return values.fold(0.0, (sum, value) => sum + math.pow(value - mean, 2)) /
      math.max(1, values.length - 1);
}

double _mean(Iterable<double> values) {
  var sum = 0.0;
  var count = 0;
  for (final value in values) {
    sum += value;
    count++;
  }
  return count == 0 ? 0 : sum / count;
}

int _highDecile(Iterable<int> values) {
  final ordered = values.toList()..sort();
  return ordered[(ordered.length - 1) * 9 ~/ 10];
}
