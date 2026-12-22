enum BoardDirection {
  north(0, -1),
  east(1, 0),
  south(0, 1),
  west(-1, 0);

  const BoardDirection(this.dx, this.dy);

  final int dx;
  final int dy;
}

enum StrokeAxis { orthogonal, diagonal }

class BoardSize {
  const BoardSize(this.columns, this.rows);

  final int columns;
  final int rows;

  int get cellCount => columns * rows;
  double get aspectRatio => columns / rows;

  int parseCell(String value) {
    final match = RegExp(r'^([A-Z]+)([1-9][0-9]*)$').firstMatch(value);
    if (match != null) {
      var column = 0;
      for (final letter in match[1]!.codeUnits) {
        column = column * 26 + letter - 64;
        if (column > columns) break;
      }
      final row = int.tryParse(match[2]!);
      if (row != null) {
        final cell = cellAt(column - 1, row - 1);
        if (cell != null) return cell;
      }
    }
    throw FormatException('Invalid board coordinate: $value.');
  }

  String cellLabel(int cell) {
    var column = columnOf(cell) + 1;
    var letters = '';
    while (column > 0) {
      column--;
      letters = String.fromCharCode(65 + column % 26) + letters;
      column ~/= 26;
    }
    return '$letters${rowOf(cell) + 1}';
  }

  int columnOf(int cell) => cell % columns;
  int rowOf(int cell) => cell ~/ columns;

  int? cellAt(int column, int row) {
    if (column < 0 || column >= columns || row < 0 || row >= rows) {
      return null;
    }
    return row * columns + column;
  }

  StrokeAxis? strokeAxis(int from, int to) {
    final dx = (columnOf(to) - columnOf(from)).abs();
    final dy = (rowOf(to) - rowOf(from)).abs();
    if (dx == 0 && dy == 0) return null;
    if (dx == 0 || dy == 0) return StrokeAxis.orthogonal;
    return dx == dy ? StrokeAxis.diagonal : null;
  }

  StrokeAxis? nextStrokeAxis(
    List<int> path,
    int cell, {
    required bool allowsDiamonds,
  }) {
    final next = strokeAxis(path.last, cell);
    if (next == StrokeAxis.diagonal && !allowsDiamonds ||
        path.length > 1 && next != strokeAxis(path.first, path[1])) {
      return null;
    }
    return next;
  }

  Iterable<int> alignedSteps(int from, int to) sync* {
    final dx = columnOf(to) - columnOf(from);
    final dy = rowOf(to) - rowOf(from);
    final distance = dx == 0 ? dy.abs() : dx.abs();
    final step = dy.sign * columns + dx.sign;
    for (var index = 1; index <= distance; index++) {
      yield from + index * step;
    }
  }

  Iterable<int> neighbours(int cell) sync* {
    final column = columnOf(cell);
    final row = rowOf(cell);
    if (column > 0) yield cell - 1;
    if (column < columns - 1) yield cell + 1;
    if (row > 0) yield cell - columns;
    if (row < rows - 1) yield cell + columns;
  }

  int? aimOf(List<int> path) {
    if (path.length < 2) return null;
    final end = path.last;
    final previous = path[path.length - 2];
    return cellAt(
      columnOf(end) + (columnOf(end) - columnOf(previous)).sign,
      rowOf(end) + (rowOf(end) - rowOf(previous)).sign,
    );
  }

  bool aimsAlong(int previous, int end, BoardDirection direction) =>
      (columnOf(end) - columnOf(previous)).sign == direction.dx &&
      (rowOf(end) - rowOf(previous)).sign == direction.dy;

  int? jumpOver(int start, int end) {
    final dx = columnOf(end) - columnOf(start);
    final dy = rowOf(end) - rowOf(start);
    if (!(dx.abs() == 2 && dy == 0 || dy.abs() == 2 && dx == 0)) {
      return null;
    }
    return cellAt(columnOf(start) + dx ~/ 2, rowOf(start) + dy ~/ 2);
  }

  bool coversCell(List<int> corners, int cell) {
    final a = corners[0];
    final b = corners[2];
    return _between(columnOf(cell), columnOf(a), columnOf(b)) &&
        _between(rowOf(cell), rowOf(a), rowOf(b));
  }

  bool onRectanglePerimeter(List<int> corners, int cell) {
    if (!coversCell(corners, cell)) return false;
    final a = corners[0];
    final b = corners[2];
    final column = columnOf(cell);
    final row = rowOf(cell);
    return column == columnOf(a) ||
        column == columnOf(b) ||
        row == rowOf(a) ||
        row == rowOf(b);
  }

  List<int>? rectangleCorners(List<int> path) =>
      _outlineCorners(path, diagonal: false);

  List<int>? diamondCorners(List<int> path) {
    final corners = _outlineCorners(path, diagonal: true);
    if (corners == null) return null;
    final first = corners.first;
    final next = corners[1];
    final radius = (columnOf(first) - columnOf(next)).abs();
    return corners.asMap().entries.every((corner) {
          final end = corners[(corner.key + 1) % corners.length];
          return (columnOf(corner.value) - columnOf(end)).abs() == radius;
        })
        ? corners
        : null;
  }

  int _diamondDistance(List<int> corners, int cell) {
    final column = (columnOf(corners[0]) + columnOf(corners[2])) ~/ 2;
    final row = (rowOf(corners[0]) + rowOf(corners[2])) ~/ 2;
    return (columnOf(cell) - column).abs() + (rowOf(cell) - row).abs();
  }

  int _diamondRadius(List<int> corners) =>
      (columnOf(corners[0]) - columnOf(corners[1])).abs();

  bool coversDiamond(List<int> corners, int cell) =>
      _diamondDistance(corners, cell) <= _diamondRadius(corners);

  bool onDiamondPerimeter(List<int> corners, int cell) =>
      _diamondDistance(corners, cell) == _diamondRadius(corners);

  List<int>? _outlineCorners(List<int> path, {required bool diagonal}) {
    if (path.length < 5 || path.first != path.last) return null;
    final sides = <(int, int)>[];
    final edge = path.length - 1;
    if (path.take(edge).toSet().length != edge) return null;

    for (var i = 0; i < edge; i++) {
      final dx = columnOf(path[i + 1]) - columnOf(path[i]);
      final dy = rowOf(path[i + 1]) - rowOf(path[i]);
      if (diagonal ? dx == 0 || dx.abs() != dy.abs() : dx != 0 && dy != 0) {
        return null;
      }
      sides.add((dx.sign, dy.sign));
    }

    final corners = <int>[];
    for (var i = 0; i < edge; i++) {
      final incoming = sides[(i - 1) % edge];
      final outgoing = sides[i];
      if (incoming == (-outgoing.$1, -outgoing.$2)) return null;
      if (incoming != outgoing) corners.add(path[i]);
    }
    return corners.length == 4 ? corners : null;
  }
}

bool _between(int value, int a, int b) => (value - a) * (value - b) <= 0;

enum StrokeShape { rectangle, diamond }
