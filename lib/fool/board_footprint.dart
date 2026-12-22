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
      gaps.addPolygon(corners, true);
      var from = corners.last;
      for (final to in corners) {
        final onFrame =
            from.dx == to.dx && (to.dx == 0 || to.dx == size.width) ||
            from.dy == to.dy && (to.dy == 0 || to.dy == size.height);
        if (!onFrame && !edges.remove((to, from))) edges.add((from, to));
        from = to;
      }
    }
    if (!gaps.getBounds().isEmpty) {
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
      final outline = Path();
      for (final (start, end) in edges) {
        outline
          ..moveTo(start.dx, start.dy)
          ..lineTo(end.dx, end.dy);
      }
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
