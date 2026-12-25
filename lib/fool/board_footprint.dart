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
      for (final corners in shapes) {
        var start = corners.last;
        gaps.moveTo(start.dx, start.dy);
        for (final end in corners) {
          if (edges.contains((start, end))) {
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
