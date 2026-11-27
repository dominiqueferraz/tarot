import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../visuals.dart';
import 'puzzle_definition.dart';

class BoardFootprintPainter extends CustomPainter {
  const BoardFootprintPainter({
    required this.puzzle,
    required this.abstractStyle,
    this.devicePixelRatio = 1,
  });

  final PuzzleDefinition puzzle;
  final bool abstractStyle;
  final double devicePixelRatio;

  static const _frame = Color(0xFF80603C);
  static const _grid = Color(0xFFC4AF8C);
  static const _abstractGrid = Color(0xFFC5B697);
  static const _shore = Color(0xFF496568);
  static const _waterline = Color(0xFFB6D6C9);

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
          ? (abstractStyle ? const Color(0xFFDDCCA3) : const Color(0xFFEBD7AD))
          : (row + column).isEven
          ? (abstractStyle ? paper : const Color(0xFFFCF3DF))
          : (abstractStyle ? const Color(0xFFF0E6CD) : const Color(0xFFF7E9CB));
      canvas.drawRect(tile, fill);
    }
    if (waterCells.isNotEmpty) {
      final pitch = math.min(
        size.width / grid.columns,
        size.height / grid.rows,
      );
      _paintWater(canvas, size, water, pitch, pixel);
    }

    final drawFrame = !abstractStyle || waterCells.isNotEmpty;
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
        if (drawFrame) {
          line.color = north == null ? _frame : _shore;
          canvas.drawRect(
            north == null
                ? Rect.fromLTRB(left, top, right, top + frameRule)
                : Rect.fromLTRB(left, top - frameRule, right, top),
            line,
          );
        }
      } else {
        line.color = abstractStyle ? _abstractGrid : _grid;
        canvas.drawRect(Rect.fromLTRB(left, top, right, top + gridRule), line);
      }
      if (west == null || waterCells.contains(west)) {
        if (drawFrame) {
          line.color = west == null ? _frame : _shore;
          canvas.drawRect(
            west == null
                ? Rect.fromLTRB(left, top, left + frameRule, bottom)
                : Rect.fromLTRB(left - frameRule, top, left, bottom),
            line,
          );
        }
      } else {
        line.color = abstractStyle ? _abstractGrid : _grid;
        canvas.drawRect(
          Rect.fromLTRB(left, top, left + gridRule, bottom),
          line,
        );
      }
      if (drawFrame && (east == null || waterCells.contains(east))) {
        line.color = east == null ? _frame : _shore;
        canvas.drawRect(
          east == null
              ? Rect.fromLTRB(right - frameRule, top, right, bottom)
              : Rect.fromLTRB(right, top, right + frameRule, bottom),
          line,
        );
      }
      if (drawFrame && (south == null || waterCells.contains(south))) {
        line.color = south == null ? _frame : _shore;
        canvas.drawRect(
          south == null
              ? Rect.fromLTRB(left, bottom - frameRule, right, bottom)
              : Rect.fromLTRB(left, bottom, right, bottom + frameRule),
          line,
        );
      }
    }
  }

  void _paintWater(
    Canvas canvas,
    Size size,
    Path water,
    double pitch,
    double pixel,
  ) {
    canvas.save();
    canvas.clipPath(water, doAntiAlias: false);
    canvas.drawPaint(
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: abstractStyle
              ? const [Color(0xFF657D80), Color(0xFF47666C)]
              : const [Color(0xFF719A94), Color(0xFF477786)],
        ).createShader(Offset.zero & size),
    );
    final ripple = Paint()
      ..color = _waterline.withValues(alpha: abstractStyle ? .24 : .45)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(pixel, pitch * .021);
    final waves = Path();
    for (var row = 0; row * pitch * .44 < size.height; row++) {
      final y = pitch * (.21 + row * .44);
      final start = (row.isEven ? -.65 : -.11) * pitch;
      for (var x = start; x < size.width; x += pitch * 1.31) {
        waves
          ..moveTo(x, y)
          ..quadraticBezierTo(
            x + pitch * .33,
            y - pitch * .08,
            x + pitch * .69,
            y,
          );
      }
    }
    canvas.drawPath(waves, ripple);
    canvas.restore();
  }

  @override
  bool shouldRepaint(BoardFootprintPainter oldDelegate) =>
      puzzle != oldDelegate.puzzle ||
      abstractStyle != oldDelegate.abstractStyle ||
      devicePixelRatio != oldDelegate.devicePixelRatio;
}
