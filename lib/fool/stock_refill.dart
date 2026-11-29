part of 'puzzle_refill.dart';

typedef _Arrivals = ({
  List<Suit> suits,
  List<List<Suit>> stock,
  List<Suit?> layout,
  double score,
});

const _shortlistLength = 3;

class _StockRefill {
  _StockRefill(this._refill);

  final PuzzleRefill _refill;
  PuzzleDefinition get puzzle => _refill.puzzle;
  StrokeChecker get checker => _refill.checker;
  BoardSize get _size => puzzle.size;
  late final _opportunities = RefillOpportunities(puzzle, checker);
  late final _random = math.Random(puzzle.refill.seed);
  late List<List<Suit>> _stock = List.generate(_blocks.length, (_) => []);
  final _recentPaths = <Set<int>>[];

  late final List<List<Suit>> _blocks = switch (puzzle.refill) {
    RibbonRefill(:final columns) => [
      for (final column in columns) [for (final piece in column) piece.suit],
    ],
    GuidedRefill(:final supply) => [supply],
  };

  int _stockOf(int column) => puzzle.refill is RibbonRefill ? column : 0;

  void record(Stroke stroke) {
    _recentPaths.add(
      stroke.isShape
          ? stroke.path.toSet()
          : stroke.path.skip(stroke.path.length - 2).toSet(),
    );
    if (_recentPaths.length > 3) _recentPaths.removeAt(0);
  }

  void fill(
    List<Suit?> next,
    List<int> vacancies,
    Map<int, int> values,
    Map<int, int> progress,
    List<({int target, int from, int to})> markerSteps,
    Map<int, int> markerCells,
  ) {
    final targetCells = {
      for (final cell in puzzle.targets.keys) cell: markerCells[cell] ?? cell,
      for (final step in markerSteps) step.target: step.to,
    };
    final occupied = {
      for (final marker in puzzle.movingMarkers.keys) targetCells[marker]!,
    };
    final columns = occupied.isEmpty
        ? _refill._fixedColumns
        : _refill._pieceColumns(occupied);
    final ranks = Map.of(values);
    for (final step in markerSteps) {
      final value = ranks.remove(step.to);
      if (value != null) ranks[step.from] = value;
    }
    final shortlist = <_Arrivals>[];
    for (var sample = 0; sample < puzzle.rules.refillSamples; sample++) {
      final stock = [for (final pieces in _stock) List.of(pieces)];
      final layout = List.of(next);
      for (final cell in vacancies) {
        final index = _stockOf(_size.columnOf(cell));
        final pieces = stock[index];
        if (pieces.isEmpty) pieces.addAll(_blocks[index]);
        layout[cell] = pieces.removeAt(_random.nextInt(pieces.length));
      }
      final suits = [for (final cell in vacancies) layout[cell]!];
      for (final step in markerSteps) {
        layout[step.from] = layout[step.to];
        layout[step.to] = null;
      }
      final score =
          _flowScore(layout) +
          _opportunities.score(
            layout,
            ranks,
            progress,
            targetCells,
            _recentPaths,
          );
      shortlist
        ..add((suits: suits, stock: stock, layout: layout, score: score))
        ..sort((a, b) => b.score.compareTo(a.score));
      if (shortlist.length > _shortlistLength) shortlist.removeLast();
    }
    var best = shortlist.first;
    var bestScore = double.negativeInfinity;
    for (final arrivals in shortlist) {
      final score =
          arrivals.score +
          _setupScore(arrivals.layout, columns, ranks, progress, targetCells);
      if (score > bestScore) {
        best = arrivals;
        bestScore = score;
      }
    }
    _stock = best.stock;
    for (final (index, cell) in vacancies.indexed) {
      next[cell] = best.suits[index];
    }
  }

  Iterable<(int, int)> _pairs(List<Suit?> layout) sync* {
    for (var cell = 0; cell < _size.cellCount; cell++) {
      final suit = layout[cell];
      if (suit == null) continue;
      for (final neighbour in _size.neighbours(cell)) {
        if (cell < neighbour && layout[neighbour] == suit) {
          yield (cell, neighbour);
        }
      }
    }
  }

  double _flowScore(List<Suit?> layout) {
    final rules = puzzle.rules;
    final lowerRow = rules.firstLowerRow(_size);
    final matched = <int>{};
    var score = layout.whereType<Suit>().toSet().length;
    for (final (first, second) in _pairs(layout)) {
      matched
        ..add(first)
        ..add(second);
      score += _size.rowOf(first) >= lowerRow
          ? rules.refillLowerPairWeight
          : rules.refillOtherPairWeight;
    }
    final lower = matched.where((cell) => _size.rowOf(cell) >= lowerRow);
    score += 6 * lower.map(_size.rowOf).toSet().length;
    score += lower.map(_size.columnOf).toSet().length;
    return score.toDouble();
  }

  double _setupScore(
    List<Suit?> layout,
    List<List<int>> columns,
    Map<int, int> values,
    Map<int, int> progress,
    Map<int, int> targetCells,
  ) {
    final lowerRow = puzzle.rules.firstLowerRow(_size);
    final pairs = _pairs(layout).toList();
    final matched = {
      for (final (first, second) in pairs) ...[first, second],
    };
    final reachablePartners = <int>{};
    var bestSetup = 0.0;
    for (final (first, second) in pairs) {
      final positions = _refill._fallPositions(columns, {
        first,
        second,
      }).toList();
      final projected = List<Suit?>.filled(_size.cellCount, null);
      final ranks = <int, int>{};
      for (final (from, to) in positions) {
        projected[to] = layout[from];
        final value = values[from];
        if (value != null) ranks[to] = value;
      }
      for (final (from, to) in positions) {
        if (_size.rowOf(from) >= lowerRow &&
            !matched.contains(from) &&
            !reachablePartners.contains(from) &&
            _size
                .neighbours(to)
                .any((cell) => projected[cell] == projected[to])) {
          reachablePartners.add(from);
        }
      }
      if (bestSetup < 1) {
        bestSetup = math.max(
          bestSetup,
          _opportunities.bestOption(projected, ranks, progress, targetCells),
        );
      }
    }
    return 6 * bestSetup + math.min(4, reachablePartners.length);
  }
}
