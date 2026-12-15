import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../artwork.dart';
import '../design_tokens.dart';
import 'chapter_painting.dart';
import 'puzzle_definition.dart';

class BoardFootprintPainter extends CustomPainter {
  const BoardFootprintPainter({
    required this.puzzle,
    required this.artwork,
    this.devicePixelRatio = 1,
  });

  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final double devicePixelRatio;

  static const _frame = Color(0xFFC3BCAF);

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

  Path playableClip(Size size, Size units) {
    final (:xs, :ys) = _edges(size);
    final scaleX = units.width / size.width;
    final scaleY = units.height / size.height;
    final grid = puzzle.size;
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & units);
    for (final cell in puzzle.masked) {
      final column = grid.columnOf(cell);
      final row = grid.rowOf(cell);
      path.addRect(
        Rect.fromLTRB(
          xs[column] * scaleX,
          ys[row] * scaleY,
          xs[column + 1] * scaleX,
          ys[row + 1] * scaleY,
        ),
      );
    }
    return path;
  }

  void _paintChapter(Canvas canvas, Size size, ChapterPainting chapter) {
    final (:xs, :ys) = _edges(size);
    final bounds = Offset.zero & size;
    final grid = puzzle.size;
    final gaps = Path();
    canvas.drawRect(bounds, Paint()..color = const Color(0xFFFFFFFF));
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
    for (final cell in puzzle.masked.where(puzzle.isWaterGap)) {
      final col = grid.columnOf(cell);
      final row = grid.rowOf(cell);
      gaps.addRect(Rect.fromLTRB(xs[col], ys[row], xs[col + 1], ys[row + 1]));
    }
    if (!gaps.getBounds().isEmpty) {
      canvas.save();
      canvas.clipPath(gaps, doAntiAlias: false);
      canvas.drawColor(const Color(0xFFFFFFFF), BlendMode.srcOver);
      final hatch = Paint()
        ..color = chapter.accent.withValues(alpha: .27)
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
    if (chapter != null) return _paintChapter(canvas, size, chapter);
    final grid = puzzle.size;
    final pixel = 1 / devicePixelRatio;
    final gridRule =
        math.max(1.0, (devicePixelRatio * .80).roundToDouble()) * pixel;
    final frameRule =
        math.max(2.0, (devicePixelRatio * 1.15).roundToDouble()) * pixel;
    final (:xs, :ys) = _edges(size);
    final waterCells = puzzle.masked.where(puzzle.isWaterGap).toSet();
    final water = Path();
    final fill = Paint()..isAntiAlias = false;
    for (var cell = 0; cell < grid.cellCount; cell++) {
      final column = grid.columnOf(cell);
      final row = grid.rowOf(cell);
      final tile = Rect.fromLTRB(
        xs[column],
        ys[row],
        xs[column + 1],
        ys[row + 1],
      );
      if (waterCells.contains(cell)) {
        water.addRect(tile);
        continue;
      }
      fill.color = puzzle.hasFixedTarget(cell)
          ? BoardStyle.targetCell
          : (row + column).isEven
          ? BoardStyle.lightCell
          : BoardStyle.shadedCell;
      canvas.drawRect(tile, fill);
    }
    if (waterCells.isNotEmpty) {
      canvas.save();
      canvas.clipPath(water, doAntiAlias: false);
      paintImage(
        canvas: canvas,
        rect: water.getBounds(),
        image: artwork.image(Art.water),
        fit: BoxFit.cover,
        colorFilter: ColorFilter.mode(
          celadonWash.withValues(alpha: .60),
          BlendMode.srcOver,
        ),
        filterQuality: FilterQuality.medium,
      );
      canvas.restore();
    }

    final line = Paint()
      ..isAntiAlias = false
      ..color = BoardStyle.gridInk;
    for (var cell = 0; cell < grid.cellCount; cell++) {
      if (waterCells.contains(cell)) continue;
      final column = grid.columnOf(cell);
      final row = grid.rowOf(cell);
      final left = xs[column];
      final top = ys[row];
      final north = grid.cellAt(column, row - 1);
      final west = grid.cellAt(column - 1, row);

      if (north != null && !waterCells.contains(north)) {
        canvas.drawRect(
          Rect.fromLTRB(left, top, xs[column + 1], top + gridRule),
          line,
        );
      }
      if (west != null && !waterCells.contains(west)) {
        canvas.drawRect(
          Rect.fromLTRB(left, top, left + gridRule, ys[row + 1]),
          line,
        );
      }
    }
    final bounds = Offset.zero & size;
    canvas.save();
    canvas.clipRect(bounds, doAntiAlias: false);
    canvas.drawRect(
      bounds.deflate(frameRule / 2),
      Paint()
        ..isAntiAlias = false
        ..color = _frame
        ..style = PaintingStyle.stroke
        ..strokeWidth = frameRule,
    );
    paintImage(
      canvas: canvas,
      rect: bounds.inflate(1.5),
      image: artwork.image(Art.gridInk),
      scale: 2,
      centerSlice: const Rect.fromLTRB(8, 8, 350.5, 426.5),
      fit: BoxFit.fill,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(BoardFootprintPainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      puzzle != oldDelegate.puzzle ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
