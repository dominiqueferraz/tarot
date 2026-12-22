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
    canvas.drawRect(bounds, Paint()..color = const Color(0xFFFFFFFF));
    for (final cell in puzzle.masked.where(puzzle.isWaterGap)) {
      final col = grid.columnOf(cell);
      final row = grid.rowOf(cell);
      gaps.addRect(Rect.fromLTRB(xs[col], ys[row], xs[col + 1], ys[row + 1]));
    }
    if (!gaps.getBounds().isEmpty) {
      canvas.save();
      canvas.clipPath(gaps, doAntiAlias: false);
      final hatch = Paint()
        ..color = chapter.accent.withValues(alpha: .34)
        ..strokeWidth = .5;
      for (double x = 0; x < size.width + size.height; x += 6) {
        canvas.drawLine(
          Offset(x, 0),
          Offset(x - size.height, size.height),
          hatch,
        );
      }
      canvas.restore();
    }
    final line = Paint()
      ..strokeWidth = .7
      ..color = chapter.accent.withValues(alpha: .36);
    final dot = Paint()..color = chapter.accent.withValues(alpha: .78);
    for (var i = 1; i < xs.length - 1; i++) {
      canvas.drawLine(Offset(xs[i], 0), Offset(xs[i], size.height), line);
    }
    for (var j = 1; j < ys.length - 1; j++) {
      canvas.drawLine(Offset(0, ys[j]), Offset(size.width, ys[j]), line);
      for (var i = 1; i < xs.length - 1; i++) {
        canvas.drawCircle(Offset(xs[i], ys[j]), .9, dot);
      }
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
