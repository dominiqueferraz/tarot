import 'dart:math' as math;

import 'puzzle_definition.dart';
import 'stroke.dart';

enum StrokeShape { rectangle, diamond }

class Stroke {
  const Stroke(
    this.suit,
    this.path,
    this.cleared,
    this.gains, {
    this.shape,
    this.linkedTargets = const {},
    this.merge,
    this.deliveries = const {},
    this.cornerSuits,
  });

  final Suit suit;
  final Set<Suit>? cornerSuits;
  Set<Suit> get suits => cornerSuits ?? {suit};
  final List<int> path;
  final Set<int> cleared;
  final Map<int, int> gains;
  int get totalGain => gains.values.fold(0, (total, value) => total + value);
  final StrokeShape? shape;
  bool get isRectangle => shape == StrokeShape.rectangle;
  bool get isDiamond => shape == StrokeShape.diamond;
  bool get isShape => shape != null;
  final Set<int> linkedTargets;
  final ({int cell, int value})? merge;
  final Map<int, Set<Suit>> deliveries;
}

class TargetLink {
  const TargetLink(this.cells, this.movesLeft);

  final Set<int> cells;
  final int movesLeft;
}

class StrokeChecker {
  const StrokeChecker(this.puzzle);

  final PuzzleDefinition puzzle;
  BoardSize get _size => puzzle.size;

  Stroke? inspect(
    List<Suit?> board,
    List<int> path, {
    TargetLink? link,
    Map<int, int> aimableMarkers = const {},
    Map<int, int> values = const {},
    Map<int, int> progress = const {},
    bool armLink = false,
  }) {
    if (path.length < 2 ||
        path.any((cell) => cell < 0 || cell >= _size.cellCount)) {
      return null;
    }
    if (path.first == path.last) {
      final corners = _size.rectangleCorners(path);
      if (corners != null) {
        return _shape(
          board,
          corners,
          StrokeShape.rectangle,
          armLink,
          values,
          progress,
        );
      }
      if (!puzzle.allowsDiamonds) return null;
      final diamond = _size.diamondCorners(path);
      return diamond == null
          ? null
          : _shape(
              board,
              diamond,
              StrokeShape.diamond,
              armLink,
              values,
              progress,
            );
    }
    final suit = board[path.first];
    if (suit == null || path.toSet().length != path.length) return null;
    for (var i = 1; i < path.length; i++) {
      if (board[path[i]] != suit ||
          !_size.neighbours(path[i - 1]).contains(path[i])) {
        return null;
      }
    }
    final aim = _size.aimOf(path);
    final target =
        aimableMarkers[aim] ??
        (puzzle.movingMarkers.containsKey(aim) ? null : aim);
    final previous = path[path.length - 2];
    final end = path.last;
    final value = values[end] ?? 1;
    final cleared = path.toSet();
    final accepted = acceptsAim(
      target,
      suit,
      previous,
      end,
      value: value,
      progress: progress,
    );
    final gains = <int, int>{};
    final deliveries = <int, Set<Suit>>{};
    ({int cell, int value})? merge;
    if (accepted) {
      final recipients = (link?.cells.contains(target) ?? false)
          ? link!.cells
          : {target!};
      if (puzzle.groupsTraces) {
        for (final cell in recipients) {
          if (!_matchesRequest(cell, suit, value, progress)) continue;
          gains[cell] = 1;
          deliveries[cell] = Set.unmodifiable([suit]);
        }
      } else {
        final count = path.where((cell) => (values[cell] ?? 1) == value).length;
        for (final cell in recipients) {
          gains[cell] = count;
        }
      }
    } else if (puzzle.groupsTraces) {
      final sum = path.fold(0, (total, cell) => total + (values[cell] ?? 1));
      if (sum <= 5) {
        cleared.remove(end);
        merge = (cell: end, value: sum);
      }
    }
    return Stroke(
      suit,
      List.unmodifiable(path),
      cleared,
      Map.unmodifiable(gains),
      merge: merge,
      deliveries: Map.unmodifiable(deliveries),
    );
  }

  bool acceptsAim(
    int? cell,
    Suit suit,
    int previous,
    int end, {
    int value = 1,
    Map<int, int> progress = const {},
  }) {
    final target = puzzle.targets[cell];
    if (target == null ||
        !target.acceptsCard(suit, value) ||
        puzzle.groupsTraces && (progress[cell] ?? 0) >= target.quota) {
      return false;
    }
    final direction = target.aimDirection;
    return direction == null || _size.aimsAlong(previous, end, direction);
  }

  bool _matchesRequest(int cell, Suit suit, int value, Map<int, int> progress) {
    final target = puzzle.targets[cell];
    return target != null &&
        target.acceptsCard(suit, value) &&
        (progress[cell] ?? 0) < target.quota;
  }

  bool _outlineIsOpen(List<int> corners) =>
      !puzzle.masked.any((cell) => _size.onRectanglePerimeter(corners, cell));

  bool isSquare(List<int> corners) {
    final a = corners[0];
    final b = corners[2];
    return (_size.columnOf(a) - _size.columnOf(b)).abs() ==
        (_size.rowOf(a) - _size.rowOf(b)).abs();
  }

  Set<Suit>? rectangleSuits(
    List<Suit?> layout,
    List<int> corners, {
    bool allowMixed = true,
  }) {
    final square = isSquare(corners);
    final canMix = allowMixed && puzzle.allowsMixedSquares && square;
    final suits = <Suit>{};
    var wildCorners = 0;
    for (final cell in corners) {
      final suit = layout[cell];
      if (suit == null) {
        if (!puzzle.hasFixedTarget(cell)) return null;
        wildCorners++;
        if (!square && wildCorners > 1) return null;
      } else {
        suits.add(suit);
        if (!canMix && suits.length > 1) return null;
      }
    }
    return suits.isEmpty ? null : suits;
  }

  Suit? _diamondSuit(List<Suit?> layout, List<int> corners) {
    final suit = layout[corners.first];
    return suit != null && corners.every((cell) => layout[cell] == suit)
        ? suit
        : null;
  }

  Stroke? _shape(
    List<Suit?> board,
    List<int> corners,
    StrokeShape shape,
    bool armLink,
    Map<int, int> values,
    Map<int, int> progress,
  ) {
    final diamond = shape == StrokeShape.diamond;
    final covers = diamond ? _size.coversDiamond : _size.coversCell;
    final open = diamond
        ? _diamondOutlineIsOpen(corners)
        : _outlineIsOpen(corners);
    if (!open) return null;

    final square = !diamond && isSquare(corners);
    final targets = corners.where(puzzle.hasFixedTarget).toSet();
    final links = armLink && square && targets.length >= 2;

    final diamondSuit = diamond ? _diamondSuit(board, corners) : null;
    final suits = diamond
        ? (diamondSuit == null ? null : {diamondSuit})
        : rectangleSuits(board, corners);
    if (suits == null) return null;
    final cleared = <int>{};
    final localRanks = <(Suit, int), int>{};
    for (var cell = 0; cell < _size.cellCount; cell++) {
      final suit = board[cell];
      if (suit == null) continue;
      final covered = covers(corners, cell);
      if (!(diamond ? suit == diamondSuit : covered)) continue;
      cleared.add(cell);
      if (covered) {
        localRanks.update(
          (suit, values[cell] ?? 1),
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }
    final gains = <int, int>{};
    final deliveries = <int, Set<Suit>>{};
    final groupsTraces = puzzle.groupsTraces;
    for (final entry in puzzle.targets.entries) {
      final cell = entry.key;
      final target = entry.value;
      if (!puzzle.hasFixedTarget(cell) ||
          target.aimDirection != null ||
          !covers(corners, cell)) {
        continue;
      }
      final count = localRanks[(target.suit, target.rank)] ?? 0;
      if (groupsTraces) {
        final remaining = target.quota - (progress[cell] ?? 0);
        if (count == 0 || remaining <= 0) continue;
        deliveries[cell] = Set.unmodifiable([target.suit]);
        gains[cell] = math.min(count, remaining);
        continue;
      }
      if (suits.singleOrNull != target.suit) continue;
      final pieceGain = count * puzzle.rules.cornerProgressPerPiece;
      final bonus = targets.contains(cell) ? 0 : puzzle.rules.shapeProgress;
      if (pieceGain + bonus > 0) {
        gains[cell] = pieceGain + bonus;
      }
    }
    return Stroke(
      Suit.values.firstWhere(suits.contains),
      [...corners, corners.first],
      cleared,
      Map.unmodifiable(gains),
      shape: shape,
      linkedTargets: links ? Set.unmodifiable(targets) : const {},
      deliveries: Map.unmodifiable(deliveries),
      cornerSuits: Set.unmodifiable(suits),
    );
  }

  bool _diamondOutlineIsOpen(List<int> corners) =>
      !puzzle.masked.any((cell) => _size.onDiamondPerimeter(corners, cell));

  bool hasLegalStroke(List<Suit?> layout) {
    for (var cell = 0; cell < _size.cellCount; cell++) {
      final suit = layout[cell];
      if (suit != null &&
          _size.neighbours(cell).any((next) => layout[next] == suit)) {
        return true;
      }
    }
    if (rectangleOutlines().any(
      (corners) => rectangleSuits(layout, corners) != null,
    )) {
      return true;
    }
    return puzzle.allowsDiamonds &&
        diamondOutlines().any(
          (corners) => _diamondSuit(layout, corners) != null,
        );
  }

  Iterable<List<int>> diamondOutlines() sync* {
    for (var row = 1; row < _size.rows - 1; row++) {
      for (var column = 1; column < _size.columns - 1; column++) {
        for (
          var radius = 1;
          column - radius >= 0 &&
              column + radius < _size.columns &&
              row - radius >= 0 &&
              row + radius < _size.rows;
          radius++
        ) {
          final corners = [
            _size.cellAt(column, row - radius)!,
            _size.cellAt(column + radius, row)!,
            _size.cellAt(column, row + radius)!,
            _size.cellAt(column - radius, row)!,
          ];
          if (_diamondOutlineIsOpen(corners)) yield corners;
        }
      }
    }
  }

  Iterable<List<int>> rectangleOutlines({
    bool includeWildcardRectangles = true,
  }) sync* {
    for (var top = 0; top < _size.rows - 1; top++) {
      for (var bottom = top + 1; bottom < _size.rows; bottom++) {
        for (var left = 0; left < _size.columns - 1; left++) {
          for (var right = left + 1; right < _size.columns; right++) {
            final corners = [
              top * _size.columns + left,
              top * _size.columns + right,
              bottom * _size.columns + right,
              bottom * _size.columns + left,
            ];
            if (_outlineIsOpen(corners) &&
                (isSquare(corners) ||
                    corners.where(puzzle.hasFixedTarget).length <=
                        (includeWildcardRectangles ? 1 : 0))) {
              yield corners;
            }
          }
        }
      }
    }
  }
}
