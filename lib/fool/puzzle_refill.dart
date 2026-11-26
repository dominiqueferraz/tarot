import 'dart:math' as math;

import 'puzzle_definition.dart';
import 'stroke.dart';
import 'stroke_checker.dart';

class Fall {
  const Fall(this.suit, this.column, this.fromRow, this.toRow);

  final Suit suit;
  final int column;
  final int fromRow;
  final int toRow;
}

class PuzzleRefill {
  PuzzleRefill(this.puzzle, this.checker);

  final PuzzleDefinition puzzle;
  final StrokeChecker checker;
  late final _ribbonCursors = List<int>.filled(_size.columns, 0);
  late final _random = math.Random((puzzle.refill as GuidedRefill).seed);
  BoardSize get _size => puzzle.size;
  late final _fixedColumns = _pieceColumns(null);

  List<List<int>> _pieceColumns(int? markerCell) => [
    for (var column = 0; column < _size.columns; column++)
      [
        for (var row = _size.rows - 1; row >= 0; row--)
          if (puzzle.holdsPiece(
            row * _size.columns + column,
            markerCell: markerCell,
          ))
            row * _size.columns + column,
      ],
  ];
  late final _shapes = [
    for (final corners in checker.rectangleOutlines())
      (
        corners: corners,
        square:
            _size.columnOf(corners[2]) - _size.columnOf(corners[0]) ==
            _size.rowOf(corners[2]) - _size.rowOf(corners[0]),
        scoring: [
          for (final target in puzzle.targets.entries)
            if (target.key != puzzle.movingMarker?.start &&
                target.value.aimDirection == null &&
                _size.coversCell(corners, target.key))
              target.value.suit,
        ],
      ),
  ];

  ({List<Suit?> board, List<Fall> falls}) settle(
    List<Suit?> before,
    Stroke stroke, {
    required GuideMove? lesson,
    required bool keepPlayable,
    Map<int, Suit> arrivals = const {},
    int? markerCell,
  }) {
    final columns = markerCell == null
        ? _fixedColumns
        : _pieceColumns(markerCell);
    final next = List<Suit?>.filled(_size.cellCount, null);
    final falls = <Fall>[];
    for (final (from, to) in _fallPositions(columns, stroke.cleared)) {
      final suit = before[from]!;
      next[to] = suit;
      falls.add(
        Fall(suit, _size.columnOf(to), _size.rowOf(from), _size.rowOf(to)),
      );
    }
    final vacancies = [
      for (final column in columns)
        for (final cell in column)
          if (next[cell] == null) cell,
    ];
    _refill(next, vacancies, falls, lesson, arrivals, columns);
    if (keepPlayable) _keepBoardPlayable(next, falls, stroke, arrivals);
    return (board: List.unmodifiable(next), falls: List.unmodifiable(falls));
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
    Map<int, Suit> overrides,
    List<List<int>> columns,
  ) {
    final arrivals = List<int>.filled(_size.columns, 0);
    final refill = puzzle.refill;
    if (lesson == null && refill is GuidedRefill) {
      _guidedFill(next, vacancies, refill.supply, overrides, columns);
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
      final placed = overrides[cell] ?? suit;
      next[cell] = placed;
      falls.add(Fall(placed, column, -arrival - 1, _size.rowOf(cell)));
    }
  }

  void _guidedFill(
    List<Suit?> next,
    List<int> vacancies,
    List<Suit> supply,
    Map<int, Suit> overrides,
    List<List<int>> columns,
  ) {
    int? bestScore;
    final candidate = List<Suit?>.of(next);
    for (var sample = 0; sample < puzzle.rules.refillSamples; sample++) {
      for (final cell in vacancies) {
        final sampled = supply[_random.nextInt(supply.length)];
        candidate[cell] = overrides[cell] ?? sampled;
      }
      final score = _refillScore(candidate, columns);
      if (bestScore != null && score <= bestScore) continue;
      bestScore = score;
      for (final cell in vacancies) {
        next[cell] = candidate[cell];
      }
    }
  }

  void _keepBoardPlayable(
    List<Suit?> next,
    List<Fall> falls,
    Stroke stroke,
    Map<int, Suit> overrides,
  ) {
    if (checker.hasLegalStroke(next)) return;
    final refill = puzzle.refill;
    final supply = refill is GuidedRefill ? refill.supply : null;
    final changeable = {
      for (final (index, fall) in falls.indexed)
        if (fall.fromRow < 0 &&
            !overrides.containsKey(fall.toRow * _size.columns + fall.column))
          fall.toRow * _size.columns + fall.column: index,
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
        if (suit == null || (supply != null && !supply.contains(suit))) {
          continue;
        }
        replaceArrival(cell, suit);
        return;
      }
    }

    if (supply != null) {
      for (final shape in _shapes) {
        final arrivals = shape.corners.where(changeable.containsKey).toList();
        if (arrivals.isEmpty) continue;
        final fixedSuits = shape.corners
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
    final match = stroke.path.take(stroke.isRectangle ? 4 : 2).toSet();
    for (final (index, fall) in falls.indexed) {
      final cell = fall.toRow * _size.columns + fall.column;
      if (overrides.containsKey(cell)) continue;
      if (!match.contains(cell) || fall.suit == stroke.suit) continue;
      next[cell] = stroke.suit;
      falls[index] = Fall(stroke.suit, fall.column, fall.fromRow, fall.toRow);
    }
  }

  int _refillScore(List<Suit?> layout, List<List<int>> columns) {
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
        checker.matchingCorners(layout, shape.corners),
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
        final suit = checker.matchingCorners(projected, shape.corners);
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
