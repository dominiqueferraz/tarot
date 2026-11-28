import 'dart:math' as math;

import 'puzzle_definition.dart';
import 'stroke.dart';
import 'stroke_checker.dart';

class Fall {
  const Fall(
    this.suit,
    this.column,
    this.fromRow,
    this.toRow, {
    this.value = 1,
  });

  final Suit suit;
  final int column;
  final int fromRow;
  final int toRow;
  final int value;
}

class PuzzleRefill {
  PuzzleRefill(this.puzzle, this.checker);

  final PuzzleDefinition puzzle;
  final StrokeChecker checker;
  late final _ribbonCursors = List<int>.filled(_size.columns, 0);
  late final _random = math.Random((puzzle.refill as GuidedRefill).seed);
  BoardSize get _size => puzzle.size;
  late final _fixedColumns = _pieceColumns(const {});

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

  ({List<Suit?> board, List<Fall> falls, Map<int, int> values}) settle(
    List<Suit?> before,
    Stroke stroke, {
    required GuideMove? lesson,
    required bool keepPlayable,
    Set<int> occupied = const {},
    Map<int, int> valuesBefore = const {},
    Map<int, int> progress = const {},
  }) {
    final columns = occupied.isEmpty ? _fixedColumns : _pieceColumns(occupied);
    final next = List<Suit?>.filled(_size.cellCount, null);
    final values = <int, int>{};
    final falls = <Fall>[];
    final merge = stroke.merge;
    for (final (from, to) in _fallPositions(columns, stroke.cleared)) {
      final suit = before[from]!;
      final value = merge?.cell == from
          ? merge!.value
          : valuesBefore[from] ?? 1;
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
          if (next[cell] == null) cell,
    ];
    _refill(next, vacancies, falls, lesson, columns, values, progress);
    if (keepPlayable) _keepBoardPlayable(next, falls, stroke);
    return (
      board: List.unmodifiable(next),
      falls: List.unmodifiable(falls),
      values: Map.unmodifiable(values),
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
  ) {
    final arrivals = List<int>.filled(_size.columns, 0);
    final refill = puzzle.refill;
    if (lesson == null && refill is GuidedRefill) {
      _guidedFill(next, vacancies, refill.supply, columns, values, progress);
    }
    for (final cell in vacancies) {
      final column = _size.columnOf(cell);
      final arrival = arrivals[column]++;
      final Suit suit;
      if (lesson != null) {
        suit = lesson.arrivals[column][arrival];
      } else if (refill is RibbonRefill) {
        final ribbon = refill.columns[column];
        suit = ribbon[_ribbonCursors[column]++ % ribbon.length];
      } else {
        suit = next[cell]!;
      }
      next[cell] = suit;
      falls.add(Fall(suit, column, -arrival - 1, _size.rowOf(cell)));
    }
  }

  void _guidedFill(
    List<Suit?> next,
    List<int> vacancies,
    List<Suit> supply,
    List<List<int>> columns,
    Map<int, int> values,
    Map<int, int> progress,
  ) {
    int? bestScore;
    final candidate = List<Suit?>.of(next);
    for (var sample = 0; sample < puzzle.rules.refillSamples; sample++) {
      for (final cell in vacancies) {
        candidate[cell] = supply[_random.nextInt(supply.length)];
      }
      final score = _refillScore(candidate, columns, values, progress);
      if (bestScore != null && score <= bestScore) continue;
      bestScore = score;
      for (final cell in vacancies) {
        next[cell] = candidate[cell];
      }
    }
  }

  void _keepBoardPlayable(List<Suit?> next, List<Fall> falls, Stroke stroke) {
    if (checker.hasLegalStroke(next)) return;
    final refill = puzzle.refill;
    final supply = refill is GuidedRefill ? refill.supply : null;
    final changeable = {
      for (final (index, fall) in falls.indexed)
        if (fall.fromRow < 0) fall.toRow * _size.columns + fall.column: index,
    };
    bool hasSupply(int cell, Suit suit) => switch (refill) {
      RibbonRefill(:final columns) => columns[_size.columnOf(cell)].contains(
        suit,
      ),
      GuidedRefill(:final supply) => supply.contains(suit),
    };

    void replaceArrival(int cell, Suit suit) {
      final index = changeable[cell]!;
      final fall = falls[index];
      next[cell] = suit;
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
      falls[index] = Fall(stroke.suit, fall.column, fall.fromRow, fall.toRow);
    }
  }

  int _refillScore(
    List<Suit?> layout,
    List<List<int>> columns,
    Map<int, int> values,
    Map<int, int> progress,
  ) {
    final rules = puzzle.rules;
    final lowerRow = rules.firstLowerRow(_size);
    final pairs = <(int, int)>[];
    final matchedCells = <int>{};
    var score = layout.whereType<Suit>().toSet().length;
    for (var cell = 0; cell < _size.cellCount; cell++) {
      final suit = layout[cell];
      if (suit == null) continue;
      for (final neighbour in _size.neighbours(cell)) {
        if (layout[neighbour] != suit) continue;
        if (cell < neighbour) {
          pairs.add((cell, neighbour));
          matchedCells.addAll([cell, neighbour]);
          score += _size.rowOf(cell) >= lowerRow
              ? rules.refillLowerPairWeight
              : rules.refillOtherPairWeight;
        }
        if (checker.acceptsAim(
          _size.aimOf([cell, neighbour]),
          suit,
          cell,
          neighbour,
          value: values[neighbour] ?? 1,
          progress: progress,
        )) {
          score += rules.refillAimWeight;
        }
      }
    }
    final lowerMatches = matchedCells.where(
      (cell) => _size.rowOf(cell) >= lowerRow,
    );
    score += 6 * lowerMatches.map(_size.rowOf).toSet().length;
    score += lowerMatches.map(_size.columnOf).toSet().length;

    final ready = [
      for (final shape in _shapes)
        checker
            .rectangleSuits(layout, shape.corners, allowMixed: false)
            ?.singleOrNull,
    ];
    var bestReady = 0;
    var readyCount = 0;
    for (final (index, suit) in ready.indexed) {
      if (suit == null) continue;
      readyCount++;
      bestReady = math.max(bestReady, _shapeValue(index, suit));
    }
    if (pairs.isEmpty && readyCount == 0) return -1;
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
        final suit = checker
            .rectangleSuits(projected, shape.corners, allowMixed: false)
            ?.singleOrNull;
        if (suit != null && ready[index] != suit) {
          bestSetup = math.max(bestSetup, _shapeValue(index, suit));
        }
      }
    }
    return score + bestSetup ~/ 2 + math.min(4, reachablePartners.length);
  }

  int _shapeValue(int index, Suit suit) {
    final shape = _shapes[index];
    final targets = shape.scoring.where((scoring) => scoring == suit).length;
    return 2 + (shape.square ? 3 : 0) + 5 * math.min(2, targets);
  }
}
