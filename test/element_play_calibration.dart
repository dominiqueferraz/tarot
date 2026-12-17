import 'dart:convert';
import 'dart:math';

import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

const calibrationHorizon = 36;
const calibrationAttempts = 256;
const calibrationSeeds = [0, 10000];

const _clearRateLow = 'clear rate low';
const _clearRateHigh = 'clear rate high';
const _reviewedAboveBandBoards = {'016'};

bool _usesLearnerResults(String id) => int.parse(id) <= 20;

enum ElementPlayer { learner, average }

typedef ElementAttempt = ({
  int? clearTurn,
  int guidedTurns,
  Map<ElementTile, int> missing,
  Map<ElementTile, int> dryTurns,
  Map<ElementTile, int> absentTurns,
  Map<ElementTile, int> unavailableTurns,
  int missedTurns,
  int diamonds,
  int longestSuitDrought,
  int freeTurns,
  int targetDiamondTurns,
});

typedef _VisibleMove = ({
  ElementStroke stroke,
  Map<ElementTile, double> advances,
  double value,
});

Set<ElementTile> elementGoalFocus(
  Map<ElementTile, int> remaining,
  ElementPlayer style,
  Random random,
) {
  final open = [
    for (final goal in remaining.entries)
      if (goal.value > 0) goal.key,
  ];
  if (open.length <= 2) return open.toSet();
  open.shuffle(random);
  return open.take(style == ElementPlayer.learner ? 1 : 2).toSet();
}

class _Player {
  _Player(this.style, int seed) : random = Random(seed) {
    final confidence = random.nextDouble();
    final learner = style == ElementPlayer.learner;
    shapes = (learner ? 1 : 2) + (confidence > .65 ? 1 : 0);
    traces = (learner ? 2 : 3) + (confidence > .45 ? 1 : 0);
    cards = (learner ? 1 : 2) + (confidence > .85 ? 1 : 0);
    lapse = (learner ? .20 : .10) + (1 - confidence) * .16;
    temperature = (learner ? .70 : .45) + (1 - confidence) * .45;
    diamondChance = (learner ? .10 : .24) + confidence * .12;
    chainBlur = (learner ? 4.5 : 3.5) + (1 - confidence) * 2;
    shapePreference = random.nextDouble() * .6 - .3;
    cardPreference = random.nextDouble() * .6 - .3;
  }

  final ElementPlayer style;
  final Random random;
  late final int shapes, traces, cards;
  late final double lapse, temperature, diamondChance, chainBlur;
  late final double shapePreference, cardPreference;

  List<ElementStroke> notice(
    List<ElementStroke> options,
    Set<ElementTile> focus,
  ) {
    final seeDiamond = random.nextDouble() < diamondChance;
    final outlines = <ElementStroke>[], chains = <ElementStroke>[];
    final actions = <ElementStroke>[];
    final seen = <String>{};
    for (final option in options) {
      final cells = option.path.toSet().toList()..sort();
      final destination = option.kind == ElementMove.make
          ? option.path.last
          : -1;
      if (!seen.add('${option.kind.index}:$destination:${cells.join(",")}')) {
        continue;
      }
      if (option.isShape) {
        if (option.kind != ElementMove.diamond || seeDiamond) {
          outlines.add(option);
        }
      } else if (option.kind == ElementMove.trace ||
          option.kind == ElementMove.spark) {
        chains.add(option);
      } else {
        actions.add(option);
      }
    }
    outlines.shuffle(random);
    final reach = {
      for (final chain in chains)
        chain: chain.cells.length + _gaussian(random) * chainBlur,
    };
    chains.sort((a, b) => reach[b]!.compareTo(reach[a]!));
    actions.shuffle(random);
    final buildIndex = actions.indexWhere(
      (action) =>
          (action.kind == ElementMove.make ||
              action.kind == ElementMove.crackFire) &&
          focus.any((goal) => goal.rank == action.path.length - 1),
    );
    if (buildIndex >= cards) actions[0] = actions[buildIndex];
    final noticed = [
      ...outlines.take(shapes),
      ...chains.take(traces),
      ...actions.take(cards),
    ];
    return noticed.isEmpty ? options : noticed;
  }

  _VisibleMove choose(List<_VisibleMove> options) {
    if (random.nextDouble() < lapse) {
      return options[random.nextInt(options.length)];
    }
    final weights = [
      for (final option in options)
        exp(option.value.clamp(-4, 6) / temperature),
    ];
    var draw = random.nextDouble() * weights.reduce((a, b) => a + b);
    for (final (index, weight) in weights.indexed) {
      draw -= weight;
      if (draw <= 0) return options[index];
    }
    return options.last;
  }
}

double _gaussian(Random random) =>
    sqrt(-2 * log(1 - random.nextDouble())) * cos(2 * pi * random.nextDouble());

int elementTraceReach(ElementPlayer style, Map<ElementTile, int> remaining) =>
    max(style == ElementPlayer.learner ? 7 : 8, elementScanDepth(remaining));

Map<ElementTile, int> _remaining(ElementDeal deal) => {
  for (final goal in deal.level.goals.entries)
    goal.key: max(0, goal.value - (deal.progress[goal.key] ?? 0)),
};

class _GoalDrought {
  final _turns = <ElementTile, int>{};
  final longest = <ElementTile, int>{};

  void record(Set<ElementTile> needed, Set<ElementTile> available) {
    for (final goal in needed) {
      final turns = available.contains(goal) ? 0 : (_turns[goal] ?? 0) + 1;
      _turns[goal] = turns;
      if (turns > (longest[goal] ?? 0)) longest[goal] = turns;
    }
  }
}

int elementScanDepth(Map<ElementTile, int> remaining) => remaining.entries.fold(
  4,
  (depth, goal) => goal.value > 0 ? max(depth, goal.key.rank) : depth,
);

Map<ElementTile, double> visibleElementAdvances(
  ElementDeal deal,
  ElementStroke stroke,
  Map<ElementTile, int> remaining,
) {
  final result = <ElementTile, double>{};
  void add(ElementTile goal, double progress) {
    if ((remaining[goal] ?? 0) == 0) return;
    result.update(goal, (value) => value + progress, ifAbsent: () => progress);
  }

  if (stroke.kind == ElementMove.grow ||
      stroke.kind == ElementMove.transmute ||
      stroke.kind == ElementMove.renew) {
    return result;
  }
  if (stroke.kind == ElementMove.make || stroke.kind == ElementMove.crackFire) {
    final rank = stroke.path.length - 1;
    final goal = ElementTile.values.firstWhere(
      (tile) => tile.rank == rank && tile.cardSuit == null,
      orElse: () => ElementTile.blank,
    );
    add(goal, stroke.kind == ElementMove.make ? .35 : 1);
  }
  for (final cell in stroke.cells) {
    final tile = deal.board[cell];
    if (tile.numbered) {
      if (stroke.hasAreaEffect) add(tile.goalKey, .65);
    } else if (tile.frozen) {
      add(tile.cardSuit!, .3);
    } else if (tile == ElementTile.stone) {
      add(tile, min(1, 1 / max(1, deal.wallStrengthAt(cell))));
    } else if (tile != ElementTile.burning) {
      add(tile.goalKey, 1 / tile.hits);
    }
  }
  if (stroke.kind == ElementMove.tap) {
    add(deal.board[stroke.path.first].goalKey, 1);
  }
  return result;
}

ElementAttempt simulateElementPlayer(
  PuzzleDefinition puzzle,
  int seed,
  ElementPlayer style, {
  required int authoredLimit,
}) {
  final player = _Player(style, seed);
  final attention = Random(seed ^ 0x9e3779b9);
  final deal = ElementDeal(puzzle, refillBudget: authoredLimit);
  final noticedDrought = _GoalDrought();
  final availableDrought = _GoalDrought();
  final pieceDrought = _GoalDrought();
  final suitAbsent = <ElementTile, int>{};
  var longestSuitDrought = 0, freeTurns = 0, targetDiamondTurns = 0;
  var guidedTurns = 0, missedTurns = 0, diamonds = 0;
  Map<ElementTile, int>? missingAtLimit;
  while (!deal.finished) {
    final lesson = deal.lesson;
    final guided =
        lesson != null &&
        (!deal.level.optionalGuide ||
            player.random.nextDouble() <
                (style == ElementPlayer.learner ? .8 : .55));
    List<int> path;
    if (guided) {
      path = lesson;
      if (!deal.level.optionalGuide) guidedTurns++;
    } else {
      final remaining = _remaining(deal);
      final options = deal
          .options(
            traceDepth: elementTraceReach(style, remaining),
            followOptionalGuide: false,
          )
          .toList();
      if (options.isEmpty) throw StateError('No legal move on ${puzzle.id}');
      if (deal.moves < authoredLimit) {
        freeTurns++;
        for (final goal in remaining.entries) {
          if (!goal.key.pip || goal.value == 0) continue;
          final run = deal.board.contains(goal.key)
              ? 0
              : (suitAbsent[goal.key] ?? 0) + 1;
          suitAbsent[goal.key] = run;
          longestSuitDrought = max(longestSuitDrought, run);
        }
        if (options.any(
          (s) =>
              s.kind == ElementMove.diamond &&
              deal.board[s.path.first].pip &&
              (remaining[deal.board[s.path.first]] ?? 0) > 0,
        )) {
          targetDiamondTurns++;
        }
      }
      final focus = elementGoalFocus(remaining, style, attention);
      final noticed = [
        for (final stroke in player.notice(options, focus))
          (
            stroke: stroke,
            advances: visibleElementAdvances(deal, stroke, remaining),
          ),
      ];
      final choices = [
        for (final option in noticed)
          (
            stroke: option.stroke,
            advances: option.advances,
            value:
                option.advances.entries
                    .where((e) => focus.contains(e.key))
                    .fold(
                      0.0,
                      (value, goal) =>
                          value +
                          sqrt(
                            min(goal.value, remaining[goal.key]!.toDouble()),
                          ),
                    ) +
                (option.stroke.isShape ? player.shapePreference : 0.0) +
                (option.stroke.kind == ElementMove.tap
                    ? player.cardPreference
                    : 0.0) +
                min(option.stroke.cells.length, 16) * .045,
          ),
      ];
      final chosen = player.choose(choices);
      path = chosen.stroke.path;
      if (deal.moves < authoredLimit) {
        if (chosen.stroke.kind == ElementMove.diamond) diamonds++;
        if (choices.any((option) => option.advances.isNotEmpty) &&
            chosen.advances.isEmpty) {
          missedTurns++;
        }
        final needed = {
          for (final goal in remaining.entries)
            if (goal.value > 0) goal.key,
        };
        final seen = {for (final option in noticed) ...option.advances.keys};
        noticedDrought.record(needed, seen);
        final available = {...seen};
        for (final option in options) {
          if (available.containsAll(needed)) break;
          available.addAll(
            visibleElementAdvances(deal, option, remaining).keys,
          );
        }
        availableDrought.record(needed, available);
        pieceDrought.record(needed, {
          for (final tile in deal.board)
            if (tile != ElementTile.burning && (!tile.grain || tile.hits == 1))
              tile.goalKey,
        });
      }
    }
    if (!deal.play(path)) {
      throw StateError(
        'Invalid simulated turn ${deal.moves + 1} on ${puzzle.id}',
      );
    }
    if (deal.moves == authoredLimit) {
      missingAtLimit = _remaining(deal);
    }
  }
  return (
    clearTurn: deal.won ? deal.moves : null,
    guidedTurns: guidedTurns,
    missing: missingAtLimit ?? _remaining(deal),
    dryTurns: noticedDrought.longest,
    absentTurns: pieceDrought.longest,
    unavailableTurns: availableDrought.longest,
    missedTurns: missedTurns,
    diamonds: diamonds,
    longestSuitDrought: longestSuitDrought,
    freeTurns: freeTurns,
    targetDiamondTurns: targetDiamondTurns,
  );
}

Map<String, Object?> encodeElementAttempt(ElementAttempt attempt) {
  Map<String, int> tiles(Map<ElementTile, int> counts) => {
    for (final MapEntry(:key, :value) in counts.entries) key.name: value,
  };
  return {
    'clearTurn': attempt.clearTurn,
    'guidedTurns': attempt.guidedTurns,
    'missing': tiles(attempt.missing),
    'dryTurns': tiles(attempt.dryTurns),
    'absentTurns': tiles(attempt.absentTurns),
    'unavailableTurns': tiles(attempt.unavailableTurns),
    'missedTurns': attempt.missedTurns,
    'diamonds': attempt.diamonds,
    'longestSuitDrought': attempt.longestSuitDrought,
    'freeTurns': attempt.freeTurns,
    'targetDiamondTurns': attempt.targetDiamondTurns,
  };
}

ElementAttempt decodeElementAttempt(Map<String, dynamic> json) {
  Map<ElementTile, int> tiles(String key) => {
    for (final MapEntry(:key, :value)
        in (json[key] as Map<String, dynamic>).entries)
      ElementTile.values.byName(key): value as int,
  };
  return (
    clearTurn: json['clearTurn'] as int?,
    guidedTurns: json['guidedTurns'] as int,
    missing: tiles('missing'),
    dryTurns: tiles('dryTurns'),
    absentTurns: tiles('absentTurns'),
    unavailableTurns: tiles('unavailableTurns'),
    missedTurns: json['missedTurns'] as int,
    diamonds: json['diamonds'] as int,
    longestSuitDrought: json['longestSuitDrought'] as int,
    freeTurns: json['freeTurns'] as int,
    targetDiamondTurns: json['targetDiamondTurns'] as int,
  );
}

class ElementCalibration {
  ElementCalibration(String json)
    : catalog = PuzzleCatalog.parse(json),
      horizon = PuzzleCatalog.parse(_extendedBudget(json));

  static String _extendedBudget(String source) {
    final data = jsonDecode(source) as Map<String, dynamic>;
    for (final row in (data['puzzles'] as List).cast<Map<String, dynamic>>()) {
      row['moves'] = max(row['moves'] as int, calibrationHorizon);
    }
    return jsonEncode(data);
  }

  final PuzzleCatalog catalog, horizon;

  bool teachesNear(int index) => catalog.puzzles
      .skip(max(0, index - 2))
      .take(min(3, index + 1))
      .any(
        (p) =>
            p.elements!.guide.isNotEmpty ||
            p.elements!.reserveLesson.isNotEmpty,
      );

  List<ElementAttempt> sample(int index, ElementPlayer profile, int firstSeed) {
    final limit = catalog.puzzles[index].limit;
    return [
      for (var i = 0; i < calibrationAttempts; i++)
        simulateElementPlayer(
          horizon.puzzles[index],
          firstSeed + i,
          profile,
          authoredLimit: limit,
        ),
    ];
  }

  ElementCalibrationResult measure(int index) =>
      assemble(index, (profile, seed) => sample(index, profile, seed));

  ElementCalibrationResult assemble(
    int index,
    List<ElementAttempt> Function(ElementPlayer profile, int seed) attempts,
  ) {
    final puzzle = catalog.puzzles[index];
    ElementCohort cohort(ElementPlayer profile, int seed) =>
        ElementCohort(attempts(profile, seed), puzzle);
    return ElementCalibrationResult(
      typical: cohort(ElementPlayer.average, calibrationSeeds[0]),
      learner: cohort(ElementPlayer.learner, calibrationSeeds[0]),
      holdout: cohort(ElementPlayer.average, calibrationSeeds[1]),
      learnerHoldout: cohort(ElementPlayer.learner, calibrationSeeds[1]),
      teaching: teachesNear(index),
    );
  }
}

(int, int) elementMoveBand(PuzzleDifficulty tier) => switch (tier) {
  PuzzleDifficulty.normal => (24, 36),
  PuzzleDifficulty.hard => (16, 24),
  PuzzleDifficulty.superHard => (1, 15),
};

class ElementCohort {
  ElementCohort(this.attempts, this.puzzle);

  final List<ElementAttempt> attempts;
  final PuzzleDefinition puzzle;

  List<ElementAttempt> winsBy(int cap) => attempts.where((attempt) {
    final turn = attempt.clearTurn;
    return turn != null && turn <= cap;
  }).toList();

  double rate(int cap) => winsBy(cap).length / attempts.length;

  double shareOfWins(int cap, bool Function(ElementAttempt) matches) {
    final wins = winsBy(cap);
    return wins.isEmpty ? 0 : wins.where(matches).length / wins.length;
  }

  double threeStarShare(int cap) => shareOfWins(
    cap,
    (run) =>
        ElementDeal.starsForClear(puzzle, run.clearTurn! - run.guidedTurns) ==
        3,
  );

  double get shortfall {
    final goals = puzzle.elements!.goals;
    final total = attempts.fold(0.0, (total, run) {
      return total +
          goals.entries.fold(0.0, (ratio, goal) {
            return ratio + run.missing[goal.key]! / goal.value;
          });
    });
    return total / (attempts.length * goals.length);
  }

  (double, double) interval(int cap) {
    final p = rate(cap), n = attempts.length, z = 1.96;
    final correction = z * z / n;
    final center = (p + correction / 2) / (1 + correction);
    final margin =
        z * sqrt(p * (1 - p) / n + correction / (4 * n)) / (1 + correction);
    return (center - margin, center + margin);
  }

  Map<ElementTile, int> get blockerCounts => {
    for (final goal in puzzle.elements!.goals.keys)
      goal: attempts.where((run) => run.missing[goal]! > 0).length,
  };

  int dryTurnPercentile(ElementTile goal) {
    return _droughtPercentile((run) => run.dryTurns[goal]);
  }

  int absentTurnPercentile(ElementTile goal) {
    return _droughtPercentile((run) => run.absentTurns[goal]);
  }

  int unavailableTurnPercentile(ElementTile goal) {
    return _droughtPercentile((run) => run.unavailableTurns[goal]);
  }

  int _droughtPercentile(int? Function(ElementAttempt) read) {
    final turns = attempts.map((run) => read(run) ?? 0).toList()..sort();
    return turns[(turns.length * .9).ceil() - 1];
  }
}

class ElementStarRates {
  ElementStarRates(Iterable<ElementCohort> cohorts) {
    for (final cohort in cohorts) {
      final puzzle = cohort.puzzle;
      attempts += cohort.attempts.length;
      for (final run in cohort.winsBy(puzzle.limit)) {
        final stars = ElementDeal.starsForClear(
          puzzle,
          run.clearTurn! - run.guidedTurns,
        );
        counts[stars]++;
      }
    }
  }

  int attempts = 0;
  final counts = [0, 0, 0, 0];
  int get wins => counts[1] + counts[2] + counts[3];
  double share(int stars) => wins == 0 ? 0 : counts[stars] / wins;
  double get perAttempt => attempts == 0 ? 0 : counts[3] / attempts;
}

class ElementCalibrationResult {
  ElementCalibrationResult({
    required this.typical,
    required this.learner,
    required this.holdout,
    required this.learnerHoldout,
    required this.teaching,
  });

  final ElementCohort typical, learner, holdout, learnerHoldout;
  final bool teaching;
  PuzzleDefinition get puzzle => typical.puzzle;
  bool get onboarding => int.parse(puzzle.id) <= 11;
  ElementCohort get tuning => onboarding ? learner : typical;
  ElementCohort get checking => onboarding ? learnerHoldout : holdout;

  double get clearTarget => onboarding
      ? .99
      : switch (puzzle.difficulty) {
          PuzzleDifficulty.normal => .80,
          PuzzleDifficulty.hard => .50,
          PuzzleDifficulty.superHard => .25,
        };

  double get threeStarFloor => switch (puzzle.difficulty) {
    PuzzleDifficulty.normal => .75,
    PuzzleDifficulty.hard => .50,
    PuzzleDifficulty.superHard => .25,
  };

  double get threeStarTarget {
    if (onboarding) return .90;
    final remaining = max(0, 161 - int.parse(puzzle.id));
    return threeStarFloor + remaining / 1000;
  }

  double get atLeastTwoTarget => (2 + threeStarTarget) / 3;

  (int, int) get recommendedStars {
    final last = puzzle.limit - puzzle.compulsoryMoves;
    final wins = tuning.winsBy(puzzle.limit);
    if (wins.isEmpty) throw StateError('No calibration wins on ${puzzle.id}');
    int cutoff(int first, int end, double target) =>
        _closest(first, end, end, (moves) {
          final count = wins
              .where((run) => run.clearTurn! - run.guidedTurns <= moves)
              .length;
          return (count / wins.length - target).abs();
        });
    final moves = [for (final run in wins) run.clearTurn! - run.guidedTurns]
      ..sort();
    final minimum = moves[(wins.length * threeStarFloor * 1.05).ceil() - 1];
    if (minimum > last - 2) {
      throw StateError('No room for all three ratings on ${puzzle.id}');
    }
    final three = cutoff(max(1, minimum), last - 2, threeStarTarget);
    final two = cutoff(three + 1, last - 1, atLeastTwoTarget);
    return (three, two);
  }

  int get recommendedMoves {
    final (minMoves, maxMoves) = elementMoveBand(puzzle.difficulty);
    final guide = puzzle.compulsoryMoves;
    return _closest(
      min(maxMoves, max(minMoves, guide + 1)),
      maxMoves,
      puzzle.limit,
      (cap) => (tuning.rate(cap) - clearTarget).abs(),
    );
  }

  double get typicalRate =>
      (typical.rate(puzzle.limit) + holdout.rate(puzzle.limit)) / 2;
  double get learnerRate =>
      (learner.rate(puzzle.limit) + learnerHoldout.rate(puzzle.limit)) / 2;

  String get observedTier => onboarding
      ? (learnerRate >= clearTarget ? 'Onboarding' : 'Onboarding below target')
      : switch (typicalRate) {
          < .20 => 'Below Extra Hard band',
          < .375 => 'Extra Hard',
          < .65 => 'Hard',
          <= .85 => 'Normal',
          _ => 'Above Normal band',
        };

  List<String> findings({double? previousLearnerRate}) {
    final limit = puzzle.limit;
    final intervals = [tuning.interval(limit), checking.interval(limit)];
    final lower = onboarding ? .99 : clearTarget - .05;
    final upper = onboarding ? 1.0 : clearTarget + .05;
    final reviewLearners = teaching && _usesLearnerResults(puzzle.id);
    final learnerFloor = switch (puzzle.difficulty) {
      PuzzleDifficulty.normal => .50,
      PuzzleDifficulty.hard => .25,
      PuzzleDifficulty.superHard => .10,
    };
    final (minMoves, maxMoves) = elementMoveBand(puzzle.difficulty);
    final proposed = checking.interval(recommendedMoves);
    return [
      if (limit < minMoves || limit > maxMoves) 'budget outside tier',
      if (intervals.every((range) => range.$2 < lower)) _clearRateLow,
      if (intervals.every((range) => range.$1 > upper)) _clearRateHigh,
      if (proposed.$2 < lower || proposed.$1 > upper)
        'candidate budget misses target',
      if (reviewLearners &&
          !onboarding &&
          [
            learner,
            learnerHoldout,
          ].every((c) => c.interval(limit).$2 < learnerFloor))
        'learner clear rate low',
      if (reviewLearners &&
          previousLearnerRate != null &&
          previousLearnerRate - learnerRate > .25)
        'learner difficulty jump',
    ];
  }
}

int _closest(int first, int last, int current, double Function(int) distance) {
  var best = first, bestDistance = double.infinity;
  for (var candidate = first; candidate <= last; candidate++) {
    final score = distance(candidate);
    if (score < bestDistance - 1e-9 ||
        ((score - bestDistance).abs() <= 1e-9 &&
            (candidate - current).abs() < (best - current).abs())) {
      best = candidate;
      bestDistance = score;
    }
  }
  return best;
}

Map<String, Object> elementCalibrationSnapshot(
  ElementCalibrationResult result, {
  double? previousLearnerRate,
}) => {
  'scores': [
    result.typicalRate,
    result.learnerRate,
    1 - (result.typical.shortfall + result.holdout.shortfall) / 2,
    1 - (result.learner.shortfall + result.learnerHoldout.shortfall) / 2,
  ],
  'findings': result.findings(previousLearnerRate: previousLearnerRate),
};

List<String> elementCalibrationRegressions(
  String boardId,
  Map<String, Object?>? baseline,
  Map<String, Object?> current,
) {
  final newFindings = (current['findings'] as List).cast<String>().toSet();
  final bandFailures = [
    if (newFindings.contains(_clearRateLow)) _clearRateLow,
    if (newFindings.contains(_clearRateHigh) &&
        !_reviewedAboveBandBoards.contains(boardId))
      _clearRateHigh,
  ];
  if (baseline == null) {
    return ['missing reviewed calibration baseline', ...bandFailures];
  }
  final reviewLearners = _usesLearnerResults(boardId);
  final names = {
    0: 'average clears',
    if (reviewLearners) 1: 'learner clears',
    2: 'average goal completion',
    if (reviewLearners) 3: 'learner goal completion',
  };
  final oldScores = (baseline['scores'] as List).cast<num>();
  final newScores = (current['scores'] as List).cast<num>();
  final oldFindings = (baseline['findings'] as List).cast<String>().toSet();
  return [
    ...{...bandFailures, ...newFindings.difference(oldFindings)},
    for (final MapEntry(key: i, value: name) in names.entries)
      if (oldScores[i] - newScores[i] > .05)
        '$name fell from ${(100 * oldScores[i]).toStringAsFixed(1)}% '
            'to ${(100 * newScores[i]).toStringAsFixed(1)}%',
  ];
}
