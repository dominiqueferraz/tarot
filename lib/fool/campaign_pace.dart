import 'dart:math';

import 'element_level.dart';
import 'puzzle_definition.dart';

enum RefillPace { standard, confident, skilled, blazing }

extension CampaignTargets on RefillPace {
  PuzzleDefinition targets(PuzzleDefinition puzzle) {
    final extra = switch (this) {
      RefillPace.standard || RefillPace.confident => 0,
      RefillPace.skilled => 2,
      RefillPace.blazing => 3,
    };
    if (extra == 0 || puzzle.difficulty == PuzzleDifficulty.superHard) {
      return puzzle;
    }
    final hard = puzzle.difficulty == PuzzleDifficulty.hard;
    final floor = hard ? 16 : 24;
    final reduction = hard ? extra - 1 : extra;
    final moves = min(puzzle.limit, max(floor, puzzle.limit - reduction));
    final goals = Map.of(puzzle.elements.goals);
    if (!hard && goals.length < 3) {
      for (final key in [
        ...goals.keys.where((g) => g.pip),
        ElementTile.salt,
        ElementTile.sulfur,
      ]) {
        final count = goals[key];
        if (count == null) continue;
        if (key.pip) {
          goals[key] = count + (count * extra / 20).ceil();
          break;
        }
        if (count < ElementLevel.stagedSupplyLimit) {
          goals[key] = count + 1;
          break;
        }
      }
    }
    return puzzle.withTargets(moves, goals);
  }
}

enum _Result { narrow, steady, comfortable, fast }

class CampaignPace {
  CampaignPace({List<String>? saved, this.save}) {
    if (saved == null || saved.isEmpty || saved.length > 7) return;
    final pace = RefillPace.values.asNameMap()[saved.first];
    final results = saved
        .skip(1)
        .map((key) => _Result.values.asNameMap()[key])
        .toList();
    if (pace == null || results.contains(null)) return;
    _pace = pace;
    _recent.addAll(results.cast<_Result>());
  }

  final Future<void> Function(List<String>)? save;
  final _recent = <_Result>[];
  RefillPace _pace = RefillPace.standard;
  Future<void> pending = Future.value();

  RefillPace get pace => _pace;

  void reset() {
    _recent.clear();
    _pace = RefillPace.standard;
  }

  _Result _result(PuzzleDefinition puzzle, int moves) {
    if (moves * 2 < puzzle.limit) return _Result.fast;
    final comfortable = puzzle.difficulty == PuzzleDifficulty.normal
        ? puzzle.limit * 3 ~/ 5
        : puzzle.par;
    if (moves <= comfortable) return _Result.comfortable;
    return moves <= puzzle.twoStarMoves ? _Result.steady : _Result.narrow;
  }

  void record(PuzzleDefinition puzzle, int moves, {required bool won}) {
    if (!won) {
      _ease();
    } else {
      _recent.add(_result(puzzle, moves));
      if (_recent.length > 6) _recent.removeAt(0);
      bool comfortable(_Result result) =>
          result.index >= _Result.comfortable.index;
      final latest = _recent.reversed.take(3);
      if (_recent.length >= 2 &&
          latest.take(2).every((r) => r == _Result.narrow)) {
        _ease();
      } else if (_recent.where(comfortable).length >= 5) {
        _pace = _recent.where((r) => r == _Result.fast).length >= 3
            ? RefillPace.blazing
            : RefillPace.skilled;
      } else if (_recent.length >= 3 && latest.every(comfortable)) {
        if (_pace == RefillPace.standard) _pace = RefillPace.confident;
      } else if (_recent.length >= 3 && !latest.any(comfortable)) {
        _ease();
      }
    }
    if (save case final write?) {
      final state = [_pace.name, for (final result in _recent) result.name];
      pending = pending.then((_) => write(state));
    }
  }

  void _ease() {
    _recent.clear();
    if (_pace != RefillPace.standard) {
      _pace = RefillPace.values[_pace.index - 1];
    }
  }
}
