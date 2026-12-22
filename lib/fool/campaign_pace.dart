import 'puzzle_definition.dart';

enum RefillPace { standard, confident, skilled, blazing }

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

  RefillPace forPuzzle(PuzzleDefinition puzzle) {
    final level = puzzle.elements;
    if (level == null ||
        puzzle.compulsoryMoves > 0 ||
        level.diamondPractice ||
        level.stagedRefills) {
      return RefillPace.standard;
    }
    return _pace;
  }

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
    if (puzzle.elements == null) return;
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
