import 'dart:math';

import 'element_deal.dart';
import 'element_level.dart';
import 'puzzle_definition.dart';

extension CampaignGoals on PuzzleCatalog {
  void validateGoalQuantities() {
    for (final pace in RefillPace.values) {
      final history = _GoalHistory();
      for (final puzzle in puzzles) {
        final goals = pace.targets(puzzle).elements.goals;
        try {
          history.add(goals);
        } on FormatException catch (error) {
          throw FormatException(
            'Puzzle ${puzzle.id} at ${pace.name}: ${error.message}',
          );
        }
      }
      history.checkDistribution(pace);
    }
    for (final puzzle in puzzles) {
      for (final pace in RefillPace.values) {
        final adjusted = pace.targets(puzzle);
        final level = adjusted.elements;
        final deal = ElementDeal(adjusted, pace: pace);
        for (final goal in level.goals.keys.where(level.refills)) {
          final stock = deal.board.where((t) => t.goalKey == goal).length;
          if (stock + (deal.progress[goal] ?? 0) >= level.goals[goal]!) {
            throw FormatException(
              'Puzzle ${puzzle.id} at ${pace.name}: ${goal.name} needs arrivals.',
            );
          }
        }
      }
    }
  }
}

class _GoalHistory {
  final _recent = <List<int>>[];
  final _appearances = <ElementTile, List<int>>{};

  void add(Map<ElementTile, int> goals) {
    final values = goals.values.toList()..sort();
    final distinct = values.toSet();
    if (values.first < 3) {
      throw const FormatException('Each goal needs at least three.');
    }
    if (distinct.length < (values.length >= 4 ? 3 : min(2, values.length)) ||
        distinct.any((n) => values.where((v) => v == n).length > 2)) {
      throw FormatException('Insufficient variety in $values.');
    }
    if (_recent.reversed
        .take(2)
        .any((row) => row.join(',') == values.join(','))) {
      throw FormatException(
        'Repeated starting quantities $values within three levels.',
      );
    }
    if (_recent.length >= 3) {
      for (final n in distinct) {
        if (_recent.reversed.take(3).every((row) => row.contains(n))) {
          throw FormatException('Four consecutive levels include $n.');
        }
      }
    }
    for (final entry in goals.entries) {
      final past = _appearances[entry.key] ??= [];
      if (past.length >= 3 &&
          past.reversed.take(3).every((n) => n == entry.value)) {
        throw FormatException(
          '${entry.key.name} repeats ${entry.value} on four appearances.',
        );
      }
      past.add(entry.value);
    }
    _recent.add(values);
    if (_recent.length == 10) {
      final counters = _recent.expand((row) => row);
      if (_recent.where((row) => row.contains(3)).length > 6 ||
          counters.where((n) => n == 3).length * 4 > counters.length) {
        throw const FormatException(
          'Too many targets of three in the last ten levels.',
        );
      }
      _recent.removeAt(0);
    }
  }

  void checkDistribution(RefillPace pace) {
    for (final entry in _appearances.entries) {
      final values = entry.value;
      for (final n in values.toSet()) {
        final count = values.where((v) => v == n).length;
        if (count > (2 * values.length + 2) ~/ 3) {
          throw FormatException(
            '${entry.key.name} at ${pace.name} uses $n on $count of ${values.length} appearances.',
          );
        }
      }
    }
  }
}

enum RefillPace {
  standard,
  confident,
  skilled,
  blazing,
  master,
  supported,
  retryClose,
  retry,
  retryAgainClose,
  retryAgain,
}

extension CampaignTargets on RefillPace {
  bool get usesBlazingRefills =>
      this == RefillPace.blazing || this == RefillPace.master;

  RefillPace refillPressure(int freeMoves, PuzzleDifficulty tier) {
    final restore = switch (this) {
      RefillPace.retryClose => freeMoves % 5 == 0,
      RefillPace.retry =>
        tier == PuzzleDifficulty.superHard ? freeMoves.isOdd : freeMoves.isEven,
      RefillPace.retryAgainClose when tier == PuzzleDifficulty.hard =>
        freeMoves.isEven || freeMoves % 5 == 0,
      RefillPace.retryAgainClose => freeMoves % 3 != 0,
      RefillPace.retryAgain =>
        tier == PuzzleDifficulty.hard ? freeMoves % 3 != 1 : freeMoves % 4 != 0,
      _ => null,
    };
    if (restore == null) return this;
    return restore ? RefillPace.standard : RefillPace.blazing;
  }

  int _masterLimit(PuzzleDefinition puzzle) => max(
    puzzle.limit - 5,
    puzzle.elements.tuning.masterFloor ?? max(24, puzzle.limit - 2),
  );

  PuzzleDefinition targets(PuzzleDefinition puzzle, {bool legacy = false}) {
    final relief = switch (this) {
      RefillPace.retryClose => 0,
      RefillPace.retry || RefillPace.retryAgainClose => 1,
      RefillPace.retryAgain =>
        puzzle.difficulty == PuzzleDifficulty.hard ? 1 : 2,
      _ => null,
    };
    if (relief != null) {
      if (puzzle.tutorial || puzzle.difficulty == PuzzleDifficulty.normal) {
        return puzzle;
      }
      final limit = min(puzzle.limit, _masterLimit(puzzle) + relief);
      return puzzle.withTargets(limit, puzzle.elements.goals);
    }
    if (this == RefillPace.supported) {
      final tuning = puzzle.elements.tuning;
      if (tuning.supportSalt != 0) {
        final goals = Map.of(puzzle.elements.goals);
        goals[ElementTile.salt] = goals[ElementTile.salt]! + tuning.supportSalt;
        return puzzle.withTargets(puzzle.limit, goals);
      }
      if (tuning.supportMoves == 0) return puzzle;
      if (tuning.supportMoves != null &&
          puzzle.difficulty != PuzzleDifficulty.hard) {
        return puzzle.withTargets(
          puzzle.limit + tuning.supportMoves!,
          puzzle.elements.goals,
        );
      }
      if (puzzle.difficulty != PuzzleDifficulty.hard || puzzle.limit >= 24) {
        return puzzle;
      }
      return puzzle.withTargets(
        min(24, puzzle.limit + (tuning.supportMoves ?? 2)),
        puzzle.elements.goals,
      );
    }
    if (this == RefillPace.standard || this == RefillPace.confident) {
      return puzzle;
    }
    final master = this == RefillPace.master && !puzzle.tutorial;
    final blazing = !master && usesBlazingRefills;
    final stronger = !legacy && !puzzle.tutorial;
    final reduction = stronger ? (blazing ? 5 : 3) : (blazing ? 3 : 2);
    final (floor, cut) = switch (puzzle.difficulty) {
      PuzzleDifficulty.normal => (24, reduction),
      PuzzleDifficulty.hard => (
        stronger && puzzle.limit >= 20 ? 18 : 16,
        stronger && !puzzle.elements.hasCompanion ? reduction : reduction - 1,
      ),
      PuzzleDifficulty.superHard when stronger => blazing ? (11, 3) : (12, 2),
      PuzzleDifficulty.superHard => (puzzle.limit, 0),
    };
    final moves = min(
      puzzle.limit,
      master
          ? _masterLimit(puzzle)
          : max(
              blazing ? puzzle.elements.tuning.blazingFloor ?? floor : floor,
              puzzle.limit - cut,
            ),
    );
    final goals = Map.of(puzzle.elements.goals);
    if (puzzle.difficulty == PuzzleDifficulty.normal &&
        goals.length + (puzzle.elements.hasCompanion ? 1 : 0) <=
            (stronger ? 3 : 2)) {
      for (final key in [
        ...goals.keys.where((g) => g.pip),
        ElementTile.salt,
        ElementTile.sulfur,
      ]) {
        final count = goals[key];
        if (count == null) continue;
        if (key.pip) {
          goals[key] = count + (count * (master ? 2 : reduction) / 20).ceil();
          break;
        }
        if (goals.length < 3 && count < ElementLevel.stagedSupplyLimit) {
          goals[key] = count + 1;
          break;
        }
      }
    }
    if (moves == puzzle.limit && puzzle.difficulty != PuzzleDifficulty.normal) {
      return puzzle;
    }
    return puzzle.withTargets(moves, goals);
  }
}

enum _Result { loss, narrow, steady, comfortable, fast, exceptional }

typedef _Attempt = ({_Result result, bool shapes});

class CampaignLaunch {
  CampaignLaunch(PuzzleDefinition puzzle, CampaignPace? history)
    : this.atPace(
        puzzle,
        history?.paceFor(puzzle) ?? RefillPace.standard,
        history?.practicedShapes ?? false,
      );

  CampaignLaunch.atPace(
    PuzzleDefinition original,
    this.pace,
    this.practicedShapes,
  ) : puzzle = pace.targets(original);

  final PuzzleDefinition puzzle;
  final RefillPace pace;
  final bool practicedShapes;

  ElementDeal start({required int? refillSeed}) => ElementDeal(
    puzzle,
    pace: pace,
    practicedShapes: practicedShapes,
    refillSeed: refillSeed,
  );
}

class CampaignPace {
  CampaignPace({List<String>? saved, this.save}) {
    if (saved == null || saved.isEmpty) return;
    final extended =
        saved.last.startsWith('v2:') || saved.last.startsWith('v3:');
    final entries = extended ? saved.sublist(0, saved.length - 1) : saved;
    if (entries.isEmpty || entries.length > 7) return;
    final pace = RefillPace.values.asNameMap()[entries.first];
    if (pace == null) return;
    final results = <_Attempt>[];
    for (final entry in entries.skip(1)) {
      final shapes = entry.endsWith('+');
      final result = _Result.values
          .asNameMap()[shapes ? entry.substring(0, entry.length - 1) : entry];
      if (result == null) return;
      results.add((result: result, shapes: shapes));
    }
    if (extended) {
      final fields = saved.last.split(':');
      if (!const {'0', '1'}.contains(fields[1])) return;
      if (fields.first == 'v3') {
        if (fields.length != 6) return;
        final losses = int.tryParse(fields[4]);
        if (losses == null ||
            losses < 0 ||
            losses > 3 ||
            !const {'0', '1'}.contains(fields[5])) {
          return;
        }
        _losses = losses;
        _nearMiss = fields[5] == '1';
      } else {
        if (fields.length != 4) return;
        _losses = fields[2].isEmpty ? 0 : 3;
      }
      final samples = fields[3]
          .split(',')
          .where((v) => v.isNotEmpty)
          .map(int.tryParse)
          .toList();
      if (samples.length > 32 ||
          samples.any((v) => v == null || v.abs() > 200)) {
        return;
      }
      _samples.addAll(samples.cast<int>());
      _master = fields[1] == '1';
      _failed = fields[2];
    }
    _pace = pace;
    _recent.addAll(results);
  }

  final Future<void> Function(List<String>)? save;
  final _recent = <_Attempt>[];
  bool get practicedShapes => _recent.where((a) => a.shapes).length >= 2;
  RefillPace _pace = RefillPace.standard;
  Future<void> pending = Future.value();

  RefillPace get pace => _pace;

  final _samples = <int>[];
  bool _master = false;
  String _failed = '';
  int _losses = 0;
  bool _nearMiss = false;

  double get _meanEffort => _samples.reduce((a, b) => a + b) / _samples.length;

  RefillPace paceFor(PuzzleDefinition p) {
    if (p.tutorial) return pace;
    final tuning = p.elements.tuning;
    final effort =
        tuning.supportEffort ??
        (p.difficulty == PuzzleDifficulty.hard ? 78 : null);
    if (!tuning.supportDisabled &&
        effort != null &&
        _samples.length >= tuning.supportAfter &&
        _meanEffort >= effort) {
      return RefillPace.supported;
    }
    if (!_master) return pace;
    if (_failed != p.id) return RefillPace.master;
    if (p.difficulty == PuzzleDifficulty.normal) return RefillPace.standard;
    return switch (_losses) {
      1 => _nearMiss ? RefillPace.retryClose : RefillPace.retry,
      2 => _nearMiss ? RefillPace.retryAgainClose : RefillPace.retryAgain,
      _ => RefillPace.standard,
    };
  }

  void _measure(PuzzleDefinition p, int moves, bool won, int combinations) {
    final retry = _failed == p.id;
    _failed = won ? '' : p.id;
    if (retry ||
        p.difficulty != PuzzleDifficulty.normal ||
        p.tutorial && (int.tryParse(p.id) ?? 12) > 11 ||
        moves <= 0) {
      return;
    }
    final effort =
        100 * moves / p.limit +
        (won ? 0 : 15) -
        min(20, 50 * combinations / moves);
    _samples.add(
      (effort +
              (p.tutorial
                  ? 16
                  : _master
                  ? -20
                  : 0))
          .round(),
    );
    if (_samples.length > 32) _samples.removeAt(0);
    if (_samples.length >= 16) {
      _master = _meanEffort <= (_master ? 71 : 59);
    }
  }

  void reset() {
    _samples.clear();
    _master = false;
    _failed = '';
    _losses = 0;
    _nearMiss = false;
    _recent.clear();
    _pace = RefillPace.standard;
  }

  _Result _result(PuzzleDefinition puzzle, int moves) {
    if (moves * 3 <= puzzle.limit) return _Result.exceptional;
    if (moves * 2 < puzzle.limit) return _Result.fast;
    final comfortable = puzzle.difficulty == PuzzleDifficulty.normal
        ? puzzle.limit * 3 ~/ 5
        : puzzle.par;
    if (moves <= comfortable) return _Result.comfortable;
    return moves <= puzzle.twoStarMoves ? _Result.steady : _Result.narrow;
  }

  void recordDeal(ElementDeal deal) => record(
    deal.puzzle,
    deal.moves,
    won: deal.won,
    outstanding: deal.outstanding,
    combinations: deal.combinations,
  );

  void record(
    PuzzleDefinition puzzle,
    int moves, {
    required bool won,
    int? outstanding,
    int combinations = 0,
  }) {
    _losses = won
        ? 0
        : _failed == puzzle.id
        ? min(3, _losses + 1)
        : 1;
    _nearMiss = !won && outstanding == 1;
    _measure(puzzle, moves, won, combinations);
    bool comfortable(_Attempt a) => a.result.index >= _Result.comfortable.index;
    final previousLoss = _recent.lastOrNull?.result == _Result.loss;
    final close =
        outstanding == 1 &&
        _recent.length >= 3 &&
        _recent.reversed.take(3).every(comfortable);
    if (!won && !close) _ease(previousLoss ? 2 : 1);
    _recent.add((
      result: won ? _result(puzzle, moves) : _Result.loss,
      shapes: won && moves * 2 < puzzle.limit && combinations >= 3,
    ));
    if (_recent.length > 6) _recent.removeAt(0);
    if (won) {
      final latest = _recent.reversed.take(3);
      final comfortableWins = _recent.where(comfortable).length;
      final exceptional = _recent
          .where((a) => a.result == _Result.exceptional)
          .length;
      final fast = _recent.where((a) => a.result == _Result.fast).length;
      if (_recent.length >= 2 &&
          latest.take(2).every((a) => a.result == _Result.narrow)) {
        _ease();
      } else if (comfortableWins >= 5 ||
          exceptional >= 2 && comfortableWins >= 4) {
        _pace = fast + 2 * exceptional >= 3
            ? RefillPace.blazing
            : RefillPace.skilled;
      } else if (_recent.length >= 3 && latest.every(comfortable)) {
        if (_pace == RefillPace.standard) _pace = RefillPace.confident;
      } else if (_recent.length >= 3 && !latest.any(comfortable)) {
        _ease();
      }
    }
    if (save case final write?) {
      final state = [
        _pace.name,
        for (final a in _recent) a.result.name + (a.shapes ? '+' : ''),
        "v3:${_master ? 1 : 0}:$_failed:${_samples.join(',')}:$_losses:${_nearMiss ? 1 : 0}",
      ];
      pending = pending.then((_) => write(state));
    }
  }

  void _ease([int steps = 1]) {
    _recent.clear();
    _pace = RefillPace.values[max(0, _pace.index - steps)];
  }
}
