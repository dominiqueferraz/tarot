import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../artwork.dart';
import '../design_tokens.dart';
import 'stroke.dart';

int connectionMask(BoardSize grid, int cell, bool Function(int) contains) {
  final x = grid.columnOf(cell), y = grid.rowOf(cell);
  var mask = 0;
  for (final (index, (dx, dy)) in const [
    (0, -1),
    (1, 0),
    (0, 1),
    (-1, 0),
  ].indexed) {
    final neighbor = grid.cellAt(x + dx, y + dy);
    if (neighbor != null && contains(neighbor)) mask |= 1 << index;
  }
  return mask;
}

class ConnectedSprite extends CustomPainter {
  const ConnectedSprite(
    this.sheet,
    this.frame, {
    this.previous,
    this.remaining = 0,
  });
  final int? previous;
  final double remaining;
  final ui.Image sheet;
  final int frame;

  @override
  void paint(Canvas canvas, Size size) {
    if (previous == null || remaining < 1) _draw(canvas, size, frame, 1);
    if (previous != null && remaining > 0) {
      _draw(canvas, size, previous!, remaining);
    }
  }

  void _draw(Canvas canvas, Size size, int index, double opacity) {
    const side = 224.0;
    final columns = sheet.width ~/ side;
    final source = Rect.fromLTWH(
      index % columns * side,
      index ~/ columns * side,
      side,
      side,
    );
    canvas.drawImageRect(
      sheet,
      source.deflate(1),
      Offset.zero & size,
      Paint()
        ..color = Color.fromRGBO(255, 255, 255, opacity)
        ..filterQuality = FilterQuality.low
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(ConnectedSprite old) =>
      sheet != old.sheet ||
      frame != old.frame ||
      previous != old.previous ||
      remaining != old.remaining;
}

class ConnectedLayer extends StatelessWidget {
  const ConnectedLayer(
    this.artwork,
    this.art,
    this.grid,
    this.cells,
    this.pitch, {
    this.loose = const {},
    super.key,
  });
  final Artwork artwork;
  final Art art;
  final BoardSize grid;
  final Set<int> cells, loose;
  final double pitch;

  @override
  Widget build(BuildContext context) {
    final sheet = artwork.image(art);
    return Stack(
      children: [
        for (var i = 0; i < grid.cellCount; i++)
          Positioned(
            key: ValueKey(i),
            left: grid.columnOf(i) * pitch,
            top: grid.rowOf(i) * pitch,
            width: pitch,
            height: pitch,
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : GameMotion.durationOf(
                      context,
                      const Duration(milliseconds: 300),
                    ),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: cells.contains(i) ? _sprite(i, sheet) : null,
            ),
          ),
      ],
    );
  }

  Widget _sprite(int i, ui.Image sheet) {
    final variant = art == Art.connectedVine
        ? (grid.columnOf(i) + grid.rowOf(i)).isOdd
        : loose.contains(i);
    final frame = connectionMask(grid, i, cells.contains) + (variant ? 16 : 0);
    return CustomPaint(
      key: ValueKey(frame),
      size: Size.infinite,
      painter: ConnectedSprite(sheet, frame),
    );
  }
}
