import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../artwork.dart';
import '../design_tokens.dart';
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
  static const _shore = Color(0xFF496568);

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

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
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
        filterQuality: FilterQuality.medium,
      );
      canvas.restore();
    }

    final line = Paint()..isAntiAlias = false;
    for (var cell = 0; cell < grid.cellCount; cell++) {
      if (waterCells.contains(cell)) continue;
      final column = grid.columnOf(cell);
      final row = grid.rowOf(cell);
      final left = xs[column];
      final top = ys[row];
      final right = xs[column + 1];
      final bottom = ys[row + 1];
      final west = grid.cellAt(column - 1, row);
      final north = grid.cellAt(column, row - 1);
      final east = grid.cellAt(column + 1, row);
      final south = grid.cellAt(column, row + 1);

      if (north == null || waterCells.contains(north)) {
        line.color = north == null ? _frame : _shore;
        canvas.drawRect(
          north == null
              ? Rect.fromLTRB(left, top, right, top + frameRule)
              : Rect.fromLTRB(left, top - frameRule, right, top),
          line,
        );
      } else {
        line.color = BoardStyle.gridInk;
        canvas.drawRect(Rect.fromLTRB(left, top, right, top + gridRule), line);
      }
      if (west == null || waterCells.contains(west)) {
        line.color = west == null ? _frame : _shore;
        canvas.drawRect(
          west == null
              ? Rect.fromLTRB(left, top, left + frameRule, bottom)
              : Rect.fromLTRB(left - frameRule, top, left, bottom),
          line,
        );
      } else {
        line.color = BoardStyle.gridInk;
        canvas.drawRect(
          Rect.fromLTRB(left, top, left + gridRule, bottom),
          line,
        );
      }
      if (east == null || waterCells.contains(east)) {
        line.color = east == null ? _frame : _shore;
        canvas.drawRect(
          east == null
              ? Rect.fromLTRB(right - frameRule, top, right, bottom)
              : Rect.fromLTRB(right, top, right + frameRule, bottom),
          line,
        );
      }
      if (south == null || waterCells.contains(south)) {
        line.color = south == null ? _frame : _shore;
        canvas.drawRect(
          south == null
              ? Rect.fromLTRB(left, bottom - frameRule, right, bottom)
              : Rect.fromLTRB(left, bottom, right, bottom + frameRule),
          line,
        );
      }
    }
    canvas.save();
    canvas.clipPath(playableClip(size, size), doAntiAlias: false);
    paintImage(
      canvas: canvas,
      rect: (Offset.zero & size).inflate(1.5),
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
