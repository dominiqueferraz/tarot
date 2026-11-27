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
  });

  final Suit suit;
  final List<int> path;
  final Set<int> cleared;
  final Map<int, int> gains;
  int get totalGain => gains.values.fold(0, (total, value) => total + value);
  final StrokeShape? shape;
  bool get isRectangle => shape == StrokeShape.rectangle;
  bool get isDiamond => shape == StrokeShape.diamond;
  bool get isShape => shape != null;
  final Set<int> linkedTargets;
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
    bool armLink = false,
  }) {
    if (path.length < 2 ||
        path.any((cell) => cell < 0 || cell >= _size.cellCount)) {
      return null;
    }
    if (path.first == path.last) {
      final corners = _size.rectangleCorners(path);
      if (corners != null) {
        return _shape(board, corners, StrokeShape.rectangle, armLink);
      }
      if (!puzzle.allowsDiamonds) return null;
      final diamond = _size.diamondCorners(path);
      return diamond == null
          ? null
          : _shape(board, diamond, StrokeShape.diamond, armLink);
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
    final targets = !acceptsAim(target, suit, path[path.length - 2], path.last)
        ? const <int>{}
        : (link?.cells.contains(target) ?? false)
        ? link!.cells
        : {target!};
    return Stroke(
      suit,
      List.unmodifiable(path),
      path.toSet(),
      Map.unmodifiable({for (final cell in targets) cell: path.length}),
    );
  }

  bool acceptsAim(int? cell, Suit suit, int previous, int end) {
    final target = puzzle.targets[cell];
    if (target == null || target.suit != suit) return false;
    final direction = target.aimDirection;
    return direction == null || _size.aimsAlong(previous, end, direction);
  }

  bool _outlineIsOpen(List<int> corners) =>
      !puzzle.masked.any((cell) => _size.onRectanglePerimeter(corners, cell));

  Suit? matchingCorners(List<Suit?> layout, List<int> corners) {
    Suit? match;
    for (final cell in corners) {
      final suit = layout[cell];
      if (suit == null) {
        if (!puzzle.hasFixedTarget(cell)) return null;
      } else {
        if (match != null && match != suit) return null;
        match = suit;
      }
    }
    return match;
  }

  Stroke? _shape(
    List<Suit?> board,
    List<int> corners,
    StrokeShape shape,
    bool armLink,
  ) {
    final diamond = shape == StrokeShape.diamond;
    final covers = diamond ? _size.coversDiamond : _size.coversCell;
    final open = diamond
        ? _diamondOutlineIsOpen(corners)
        : _outlineIsOpen(corners);
    if (!open) return null;

    final a = corners[0];
    final b = corners[2];
    final square =
        (_size.columnOf(a) - _size.columnOf(b)).abs() ==
        (_size.rowOf(a) - _size.rowOf(b)).abs();
    final targets = corners.where(puzzle.hasFixedTarget).toSet();
    final links = armLink && (diamond || square) && targets.length >= 2;
    if (diamond && targets.isNotEmpty && !links) return null;

    final cornerSuit = matchingCorners(board, corners);
    if (cornerSuit == null) return null;
    final cleared = <int>{};
    var localMatchingPieces = 0;
    for (var cell = 0; cell < _size.cellCount; cell++) {
      final suit = board[cell];
      if (suit == null) continue;
      final covered = covers(corners, cell);
      if (diamond ? suit == cornerSuit : covered) cleared.add(cell);
      if (covered && suit == cornerSuit) localMatchingPieces++;
    }
    final pieceGain = localMatchingPieces * puzzle.rules.cornerProgressPerPiece;
    final gains = {
      for (final entry in puzzle.targets.entries)
        if (puzzle.hasFixedTarget(entry.key) &&
            entry.value.suit == cornerSuit &&
            entry.value.aimDirection == null &&
            covers(corners, entry.key))
          entry.key:
              pieceGain +
              (targets.contains(entry.key) ? 0 : puzzle.rules.shapeProgress),
    };
    return Stroke(
      cornerSuit,
      [...corners, corners.first],
      cleared,
      Map.unmodifiable(gains),
      shape: shape,
      linkedTargets: links ? Set.unmodifiable(targets) : const {},
    );
  }

  bool _diamondOutlineIsOpen(List<int> corners) =>
      !puzzle.masked.any((cell) => _size.onDiamondPerimeter(corners, cell));

  bool hasLegalStroke(List<Suit?> layout, {bool canLink = false}) {
    for (var cell = 0; cell < _size.cellCount; cell++) {
      final suit = layout[cell];
      if (suit != null &&
          _size.neighbours(cell).any((next) => layout[next] == suit)) {
        return true;
      }
    }
    if (rectangleOutlines().any(
      (corners) => matchingCorners(layout, corners) != null,
    )) {
      return true;
    }
    return puzzle.allowsDiamonds &&
        diamondOutlines().any((corners) {
          final targets = corners.where(puzzle.hasFixedTarget).length;
          return (targets == 0 || (canLink && targets >= 2)) &&
              matchingCorners(layout, corners) != null;
        });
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

  Iterable<List<int>> rectangleOutlines() sync* {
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
            if (_outlineIsOpen(corners)) yield corners;
          }
        }
      }
    }
  }
}
