import 'package:flutter/widgets.dart';

import 'chapter_painting.dart';
import 'puzzle_definition.dart';

class BoardFootprintPainter extends CustomPainter {
  const BoardFootprintPainter({
    required this.puzzle,
    this.devicePixelRatio = 1,
  });

  final PuzzleDefinition puzzle;
  final double devicePixelRatio;

  ({List<double> xs, List<double> ys}) _edges(Size size) {
    double snap(double value) =>
        (value * devicePixelRatio).roundToDouble() / devicePixelRatio;
    final grid = puzzle.size;
    return (
      xs: [
        for (var column = 0; column < grid.columns; column++)
          snap(size.width * column / grid.columns),
        size.width,
      ],
      ys: [
        for (var row = 0; row < grid.rows; row++)
          snap(size.height * row / grid.rows),
        size.height,
      ],
    );
  }

  void _paintChapter(Canvas canvas, Size size, ChapterPainting chapter) {
    final (:xs, :ys) = _edges(size);
    final bounds = Offset.zero & size;
    final grid = puzzle.size;
    final gaps = Path();
    final outline = Path();
    final shapes = <List<Offset>>[];
    final edges = <(Offset, Offset)>{};
    canvas.drawRect(bounds, Paint()..color = const Color(0xFFFFFFFF));
    for (final cell in puzzle.masked.where(puzzle.isWaterGap)) {
      final col = grid.columnOf(cell);
      final row = grid.rowOf(cell);
      final rect = Rect.fromLTRB(xs[col], ys[row], xs[col + 1], ys[row + 1]);
      final direction = puzzle.elements.triangles[cell] ?? 0;
      final corners = [
        if (direction >= 0) rect.topLeft,
        if (direction <= 0) rect.topRight,
        rect.bottomRight,
        rect.bottomLeft,
      ];
      shapes.add(corners);
      var from = corners.last;
      for (final to in corners) {
        final onFrame =
            from.dx == to.dx && (to.dx == 0 || to.dx == size.width) ||
            from.dy == to.dy && (to.dy == 0 || to.dy == size.height);
        if (!onFrame && !edges.remove((to, from))) edges.add((from, to));
        from = to;
      }
    }
    if (shapes.isNotEmpty) {
      final inset = size.width / grid.columns * .05;
      final shifts = <Offset, Offset>{};
      for (final (a, b) in edges) {
        final axis = b - a;
        if (axis.dx != 0 && axis.dy != 0) continue;
        final normal = Offset(-axis.dy.sign, axis.dx.sign) * inset;
        for (final vertex in [a, b]) {
          final old = shifts[vertex] ?? Offset.zero;
          shifts[vertex] = Offset(
            normal.dx == 0 ? old.dx : normal.dx,
            normal.dy == 0 ? old.dy : normal.dy,
          );
        }
      }
      final trim = size.width / grid.columns * .18;
      for (final corners in shapes.where((shape) => shape.length == 3)) {
        final top = corners.first;
        final tip = corners.singleWhere((point) => point.dx != top.dx);
        final topShift = shifts[top] ?? Offset.zero;
        final tipShift = shifts[tip] ?? Offset.zero;
        shifts[top] = Offset(topShift.dx, trim - inset);
        shifts[tip] = Offset((top.dx - tip.dx).sign * trim, tipShift.dy);
      }
      Offset position(Offset point) => point + (shifts[point] ?? Offset.zero);
      for (final corners in shapes) {
        var previous = corners.last;
        var start = position(previous);
        gaps.moveTo(start.dx, start.dy);
        for (final corner in corners) {
          final end = position(corner);
          if (edges.contains((previous, corner))) {
            outline.moveTo(start.dx, start.dy);
            final axis = end - start;
            final diagonal = axis.dx != 0 && axis.dy != 0;
            final count = diagonal ? 6 : 4;
            final step = axis / count.toDouble();
            final normal = Offset(-step.dy, step.dx) * .14;
            for (var i = 0; i < count; i++) {
              final control =
                  start + step * (i + .5) + (i.isEven ? normal : -normal);
              final point = start + step * (i + 1.0);
              gaps.quadraticBezierTo(
                control.dx,
                control.dy,
                point.dx,
                point.dy,
              );
              outline.quadraticBezierTo(
                control.dx,
                control.dy,
                point.dx,
                point.dy,
              );
            }
          } else {
            gaps.lineTo(end.dx, end.dy);
          }
          previous = corner;
          start = end;
        }
        gaps.close();
      }
      canvas.save();
      canvas.clipPath(gaps);
      final hatch = Paint()
        ..color = chapter.accent.withValues(alpha: .48)
        ..strokeWidth = .5;
      for (double x = 0; x < size.width + size.height; x += 6) {
        canvas.drawLine(
          Offset(x, 0),
          Offset(x - size.height, size.height),
          hatch,
        );
      }
      canvas.restore();
      canvas.drawPath(
        outline,
        Paint()
          ..color = chapter.accent.withValues(alpha: .8)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = .8,
      );
    }
    canvas.drawRect(
      bounds.deflate(.4),
      Paint()
        ..color = chapter.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final chapter = ChapterPainting.forLevel(
      ChapterPainting.levelFor(puzzle) ?? 0,
    );
    _paintChapter(canvas, size, chapter ?? ChapterPainting.fool);
  }

  @override
  bool shouldRepaint(BoardFootprintPainter oldDelegate) =>
      puzzle != oldDelegate.puzzle ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
