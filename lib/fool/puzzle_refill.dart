import 'dart:math' as math;

import 'puzzle_definition.dart';
import 'refill_opportunities.dart';
import 'stroke.dart';
import 'stroke_checker.dart';

part 'stock_refill.dart';

class Fall {
  const Fall(this.suit, this.column, this.fromRow, this.toRow, {this.value = 1})
    : power = null;

  const Fall.power(this.power, this.column, this.fromRow, this.toRow)
    : suit = null,
      value = 1;

  final Suit? suit;
  final BoardPower? power;
  final int column;
  final int fromRow;
  final int toRow;
  final int value;
}

class PuzzleRefill {
  PuzzleRefill(this.puzzle, this.checker);

  final PuzzleDefinition puzzle;
  final StrokeChecker checker;
  late final _stockRefill = _StockRefill(this);
  bool get _dealsFromStock =>
      puzzle.rankLimit == null && puzzle.rules.stockRefill;
  Stroke? _lastRankedStroke;
  int _consecutive = 0;
  late final _ribbonCursors = List<int>.filled(_size.columns, 0);
  late final _random = math.Random((puzzle.refill as GuidedRefill).seed);
  BoardSize get _size => puzzle.size;
  late final _fixedColumns = _pieceColumns(const {});
  late final _diamonds = checker.diamondOutlines().toList();

  List<List<int>> _pieceColumns(Set<int> occupied) => [
    for (var column = 0; column < _size.columns; column++)
      [
        for (var row = _size.rows - 1; row >= 0; row--)
          if (puzzle.holdsPiece(row * _size.columns + column, occupied))
            row * _size.columns + column,
      ],
  ];
  late final _shapes = [
    for (final corners in checker.rectangleOutlines(
      includeWildcardRectangles: false,
    ))
      (
        corners: corners,
        square: checker.isSquare(corners),
        scoring: [
          for (final target in puzzle.targets.entries)
            if (puzzle.hasFixedTarget(target.key) &&
                !target.value.isExact &&
                target.value.aimDirection == null &&
                _size.coversCell(corners, target.key))
              target.value.suit,
        ],
      ),
  ];

  ({
    List<Suit?> board,
    List<Fall> falls,
    Map<int, int> values,
    Map<int, BoardPower> powers,
  })
  settle(
    List<Suit?> before,
    Stroke stroke, {
    required GuideMove? lesson,
    required bool keepPlayable,
    Set<int> occupied = const {},
    Map<int, int> valuesBefore = const {},
    Map<int, BoardPower> powersBefore = const {},
    Map<int, int> progress = const {},
    List<({int target, int from, int to})> markerSteps = const [],
    Map<int, int> markerCells = const {},
  }) {
    final columns = occupied.isEmpty ? _fixedColumns : _pieceColumns(occupied);
    final next = List<Suit?>.filled(_size.cellCount, null);
    final values = <int, int>{};
    final falls = <Fall>[];
    final powers = <int, BoardPower>{};
    final removed = stroke.cleared.difference(stroke.powerReplacements);
    for (final (from, to) in _fallPositions(columns, removed)) {
      final power = stroke.powerReplacements.contains(from)
          ? BoardPower.cane
          : powersBefore[from];
      if (power != null) {
        powers[to] = power;
        falls.add(
          Fall.power(
            power,
            _size.columnOf(to),
            _size.rowOf(from),
            _size.rowOf(to),
          ),
        );
        continue;
      }
      final changed = stroke.effect[from];
      final suit = changed?.suit ?? before[from]!;
      final value =
          changed?.rank ?? stroke.packed[from] ?? valuesBefore[from] ?? 1;
      next[to] = suit;
      if (value > 1) values[to] = value;
      falls.add(
        Fall(
          suit,
          _size.columnOf(to),
          _size.rowOf(from),
          _size.rowOf(to),
          value: value,
        ),
      );
    }
    final vacancies = [
      for (final column in columns)
        for (final cell in column)
          if (next[cell] == null && !powers.containsKey(cell)) cell,
    ];
    if (_dealsFromStock) {
      _stockRefill.record(stroke);
    }
    _refill(
      next,
      vacancies,
      falls,
      lesson,
      columns,
      values,
      progress,
      stroke,
      markerSteps,
      markerCells,
    );
    if (keepPlayable) {
      _keepBoardPlayable(next, falls, stroke, values, powers, progress);
    }
    return (
      board: List.unmodifiable(next),
      falls: List.unmodifiable(falls),
      values: Map.unmodifiable(values),
      powers: Map.unmodifiable(powers),
    );
  }

  Iterable<(int, int)> _fallPositions(
    List<List<int>> columns,
    Set<int> cleared,
  ) sync* {
    for (final slots in columns) {
      var destination = 0;
      for (final cell in slots) {
        if (!cleared.contains(cell)) yield (cell, slots[destination++]);
      }
    }
  }

  void _refill(
    List<Suit?> next,
    List<int> vacancies,
    List<Fall> falls,
    GuideMove? lesson,
    List<List<int>> columns,
    Map<int, int> values,
    Map<int, int> progress,
    Stroke stroke,
    List<({int target, int from, int to})> markerSteps,
    Map<int, int> markerCells,
  ) {
    final arrivals = List<int>.filled(_size.columns, 0);
    final refill = puzzle.refill;
    if (lesson == null) {
      if (_dealsFromStock) {
        _stockRefill.fill(
          next,
          vacancies,
          values,
          progress,
          markerSteps,
          markerCells,
        );
      } else if (refill is GuidedRefill) {
        _guidedFill(
          next,
          vacancies,
          refill,
          columns,
          values,
          progress,
          stroke,
          puzzle.rankLimit == null ? const [] : markerSteps,
          puzzle.rankLimit == null ? const {} : markerCells,
        );
      }
    }
    for (final cell in vacancies) {
      final column = _size.columnOf(cell);
      final arrival = arrivals[column]++;
      final Suit suit;
      var rank = 1;
      if (lesson != null) {
        (:suit, :rank) = lesson.arrivals[column][arrival];
      } else if (!_dealsFromStock && refill is RibbonRefill) {
        final ribbon = refill.columns[column];
        (:suit, :rank) = ribbon[_ribbonCursors[column]++ % ribbon.length];
      } else {
        suit = next[cell]!;
        rank = values[cell] ?? 1;
      }
      next[cell] = suit;
      if (rank > 1) values[cell] = rank;
      falls.add(
        Fall(suit, column, -arrival - 1, _size.rowOf(cell), value: rank),
      );
    }
  }

  void _guidedFill(
    List<Suit?> next,
    List<int> vacancies,
    GuidedRefill refill,
    List<List<int>> columns,
    Map<int, int> values,
    Map<int, int> progress,
    Stroke stroke,
    List<({int target, int from, int to})> markerSteps,
    Map<int, int> markerCells,
  ) {
    if (puzzle.rankLimit != null) _trackRankedStroke(stroke);
    int? bestScore;
    final GuidedRefill(:supply, :ranks) = refill;
    final candidateValues = Map<int, int>.of(values);
    var bestValues = values;
    final candidate = List<Suit?>.of(next);
    final projectedMarkers = Map.of(markerCells);
    for (final step in markerSteps) {
      projectedMarkers[step.target] = step.to;
    }
    final aimable = {
      for (final entry in projectedMarkers.entries)
        if (puzzle.movingMarkers[entry.key] case MarkerCircuit(:final gate)
            when gate == null ||
                (progress[gate] ?? 0) >= puzzle.targets[gate]!.quota)
          entry.value: entry.key
        else if (puzzle.movingMarkers[entry.key] is MarkerDrift)
          entry.value: entry.key,
    };
    final projectedColumns = markerSteps.isEmpty
        ? columns
        : _pieceColumns(projectedMarkers.values.toSet());
    for (var sample = 0; sample < puzzle.rules.refillSamples; sample++) {
      for (final cell in vacancies) {
        candidate[cell] = supply[_random.nextInt(supply.length)];
        if (ranks == null) continue;
        final rank = ranks[_random.nextInt(ranks.length)];
        if (rank > 1) {
          candidateValues[cell] = rank;
        } else {
          candidateValues.remove(cell);
        }
      }
      _limitDiamonds(candidate, vacancies, refill);
      final layout = markerSteps.isEmpty
          ? candidate
          : List<Suit?>.of(candidate);
      final projectedRanks = markerSteps.isEmpty
          ? candidateValues
          : Map<int, int>.of(candidateValues);
      for (final (:from, :to, target: _) in markerSteps) {
        layout[from] = layout[to];
        layout[to] = null;
        final rank = projectedRanks.remove(to);
        if (rank != null) projectedRanks[from] = rank;
      }
      final score = _refillScore(
        layout,
        projectedColumns,
        projectedRanks,
        progress,
        stroke,
        aimable,
      );
      if (bestScore != null && score <= bestScore) continue;
      bestScore = score;
      bestValues = Map.of(candidateValues);
      for (final cell in vacancies) {
        next[cell] = candidate[cell];
      }
    }
    values.addAll(Map.of(bestValues));
  }

  void _trackRankedStroke(Stroke stroke) {
    final previous = _lastRankedStroke;
    final target = stroke.delivery?.target;
    final repeats =
        previous != null &&
        (target != null
            ? previous.delivery?.target == target &&
                  _deliveryDirection(previous) == _deliveryDirection(stroke)
            : stroke.isShape &&
                  previous.shape == stroke.shape &&
                  previous.path.toSet().containsAll(stroke.path));
    _consecutive = repeats ? _consecutive + 1 : 1;
    _lastRankedStroke = stroke;
  }

  BoardDirection _deliveryDirection(Stroke stroke) =>
      BoardDirection.values.firstWhere(
        (direction) => _size.aimsAlong(
          stroke.cards.last,
          stroke.delivery!.cell,
          direction,
        ),
      );

  int _repeatPenalty(
    List<Suit?> board,
    Map<int, int> values,
    Map<int, int> progress,
    Stroke stroke,
  ) {
    if (puzzle.rankLimit == null ||
        !stroke.isShape && stroke.delivery == null) {
      return 0;
    }
    final repeat = checker.inspect(
      board,
      stroke.path,
      values: values,
      progress: progress,
    );
    if (repeat == null) return 0;
    if (stroke.isShape) return 16;
    return repeat.delivery == stroke.delivery ? 20 : 0;
  }

  void _limitDiamonds(
    List<Suit?> next,
    List<int> arrivals,
    GuidedRefill refill,
  ) {
    final limit = refill.diamonds;
    if (limit == null || !puzzle.allowsDiamonds) return;
    int weigh() {
      var ready = 0;
      var near = 0;
      for (final tips in _diamonds) {
        if (checker.diamondSuit(next, tips) != null) {
          ready++;
        } else if (_isNearDiamond(next, tips)) {
          near++;
        }
      }
      return math.max(0, ready - limit) * _diamonds.length + near;
    }

    final suits = refill.supply.toSet().toList();
    var weight = weigh();
    for (final cell in arrivals) {
      if (weight == 0) return;
      var best = next[cell]!;
      for (var index = 0; index < suits.length; index++) {
        final suit = suits[(index + cell) % suits.length];
        next[cell] = suit;
        final candidate = weigh();
        if (candidate < weight) {
          weight = candidate;
          best = suit;
        }
      }
      next[cell] = best;
    }
  }

  bool _isNearDiamond(List<Suit?> layout, List<int> tips) {
    final counts = <Suit, int>{};
    for (final cell in tips) {
      final suit = layout[cell];
      if (suit == null) return false;
      counts.update(suit, (count) => count + 1, ifAbsent: () => 1);
    }
    return counts.containsValue(3);
  }

  void _keepBoardPlayable(
    List<Suit?> next,
    List<Fall> falls,
    Stroke stroke,
    Map<int, int> values,
    Map<int, BoardPower> powers,
    Map<int, int> progress,
  ) {
    if (checker.hasLegalStroke(
      next,
      values: values,
      powers: powers,
      progress: progress,
    )) {
      return;
    }
    final refill = puzzle.refill;
    final supply = refill is GuidedRefill ? refill.supply : null;
    final changeable = {
      for (final (index, fall) in falls.indexed)
        if (fall.fromRow < 0) fall.toRow * _size.columns + fall.column: index,
    };
    bool hasSupply(int cell, Suit suit) => switch (refill) {
      RibbonRefill(:final columns) => columns[_size.columnOf(cell)].any(
        (piece) => piece.suit == suit,
      ),
      GuidedRefill(:final supply) => supply.contains(suit),
    };

    void replaceArrival(int cell, Suit suit) {
      final index = changeable[cell]!;
      final fall = falls[index];
      next[cell] = suit;
      values.remove(cell);
      falls[index] = Fall(suit, fall.column, fall.fromRow, fall.toRow);
    }

    for (final cell in changeable.keys) {
      for (final neighbour in _size.neighbours(cell)) {
        final suit = next[neighbour];
        if (suit == null || !hasSupply(cell, suit)) {
          continue;
        }
        replaceArrival(cell, suit);
        return;
      }
    }

    if (supply != null) {
      for (final corners in checker.rectangleOutlines()) {
        final arrivals = corners.where(changeable.containsKey).toList();
        if (arrivals.isEmpty) continue;
        if (corners.any(
          (cell) => next[cell] == null && !puzzle.hasFixedTarget(cell),
        )) {
          continue;
        }
        final fixedSuits = corners
            .where((cell) => !changeable.containsKey(cell))
            .map((cell) => next[cell])
            .whereType<Suit>()
            .toSet();
        if (fixedSuits.length > 1) continue;
        final suit = fixedSuits.singleOrNull ?? next[arrivals.first]!;
        if (!supply.contains(suit)) continue;
        for (final cell in arrivals) {
          replaceArrival(cell, suit);
        }
        return;
      }
      return;
    }
    final match = stroke.path.take(stroke.isShape ? 4 : 2).toSet();
    for (final (index, fall) in falls.indexed) {
      final cell = fall.toRow * _size.columns + fall.column;
      if (!changeable.containsKey(cell) ||
          !match.contains(cell) ||
          fall.suit == stroke.suit ||
          !hasSupply(cell, stroke.suit)) {
        continue;
      }
      next[cell] = stroke.suit;
      values.remove(cell);
      falls[index] = Fall(stroke.suit, fall.column, fall.fromRow, fall.toRow);
    }
  }

  int _refillScore(
    List<Suit?> layout,
    List<List<int>> columns,
    Map<int, int> values,
    Map<int, int> progress,
    Stroke stroke,
    Map<int, int> markers,
  ) {
    final rules = puzzle.rules;
    final limit = puzzle.rankLimit;
    int valueOf(int cell) => values[cell] ?? 1;
    final lowerRow = rules.firstLowerRow(_size);
    final pairs = <(int, int)>[];
    final matchedCells = <int>{};
    var score = layout.whereType<Suit>().toSet().length;
    for (var cell = 0; cell < _size.cellCount; cell++) {
      final suit = layout[cell];
      if (suit == null) continue;
      for (final neighbour in _size.neighbours(cell)) {
        if (layout[neighbour] != suit) continue;
        final total = valueOf(cell) + valueOf(neighbour);
        if (cell < neighbour && (limit == null || total <= limit)) {
          pairs.add((cell, neighbour));
          matchedCells.addAll([cell, neighbour]);
          score += _size.rowOf(cell) >= lowerRow
              ? rules.refillLowerPairWeight
              : rules.refillOtherPairWeight;
        }
        final aimed =
            limit == null &&
            checker.acceptsAim(
              _size.aimOf([cell, neighbour]),
              suit,
              cell,
              neighbour,
              value: valueOf(neighbour),
              progress: progress,
            );
        if (aimed) {
          score += rules.refillAimWeight;
        }
      }
    }
    final deliveryLanes = limit == null
        ? const <int, Map<BoardDirection, int>>{}
        : checker.shortDeliveryLanes(
            layout,
            values,
            progress,
            markers: markers,
          );
    for (final lanes in deliveryLanes.values) {
      score +=
          rules.refillAimWeight *
          (5 +
              (lanes.containsValue(2) ? 3 : 0) +
              math.min(2, lanes.length - 1));
    }
    score -= _repeatPenalty(layout, values, progress, stroke);
    if (stroke.delivery case final delivery?
        when limit != null && _consecutive > 1) {
      final sameLane =
          deliveryLanes[delivery.target]?.containsKey(
            _deliveryDirection(stroke),
          ) ??
          false;
      if (sameLane) score -= 12 * math.min(3, _consecutive - 1);
    }
    final lowerMatches = matchedCells.where(
      (cell) => _size.rowOf(cell) >= lowerRow,
    );
    score += 6 * lowerMatches.map(_size.rowOf).toSet().length;
    score += lowerMatches.map(_size.columnOf).toSet().length;

    final ready = [
      for (final shape in _shapes) _readyMark(layout, shape.corners),
    ];
    var bestReady = 0;
    var readyCount = 0;
    for (final (index, suit) in ready.indexed) {
      if (suit == null) continue;
      readyCount++;
      bestReady = math.max(bestReady, _shapeValue(index, suit));
    }
    if (pairs.isEmpty && readyCount == 0 && deliveryLanes.isEmpty) return -1;
    score += bestReady + math.min(3, readyCount);

    final reachablePartners = <int>{};
    var bestSetup = 0;
    for (final (first, second) in pairs) {
      final positions = _fallPositions(columns, {first, second}).toList();
      final projected = List<Suit?>.filled(_size.cellCount, null);
      for (final (from, to) in positions) {
        projected[to] = layout[from];
      }
      for (final (from, to) in positions) {
        if (_size.rowOf(from) >= lowerRow &&
            !matchedCells.contains(from) &&
            !reachablePartners.contains(from) &&
            _size
                .neighbours(to)
                .any((cell) => projected[cell] == projected[to])) {
          reachablePartners.add(from);
        }
      }
      for (final (index, shape) in _shapes.indexed) {
        final suit = _readyMark(projected, shape.corners);
        if (suit != null && ready[index] != suit) {
          bestSetup = math.max(bestSetup, _shapeValue(index, suit));
        }
      }
    }
    return score + bestSetup ~/ 2 + math.min(4, reachablePartners.length);
  }

  Suit? _readyMark(List<Suit?> layout, List<int> corners) {
    final suits = checker.rectangleSuits(layout, corners, allowMixed: false);
    return puzzle.rankLimit == null ? suits?.singleOrNull : suits?.firstOrNull;
  }

  int _shapeValue(int index, Suit suit) {
    final shape = _shapes[index];
    if (puzzle.rankLimit != null) return 2;
    final targets = shape.scoring.where((scoring) => scoring == suit).length;
    return 2 + (shape.square ? 3 : 0) + 5 * math.min(2, targets);
  }
}
