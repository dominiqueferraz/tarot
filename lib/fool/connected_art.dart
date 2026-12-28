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

const vineGrowth = Duration(milliseconds: 980);

class ConnectedLayer extends StatelessWidget {
  const ConnectedLayer(
    this.artwork,
    this.art,
    this.grid,
    this.cells,
    this.pitch, {
    this.loose = const {},
    this.growing = const {},
    super.key,
  });
  final Artwork artwork;
  final Art art;
  final BoardSize grid;
  final Set<int> cells, loose, growing;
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
              child: cells.contains(i) ? _sprite(context, i, sheet) : null,
            ),
          ),
      ],
    );
  }

  Widget _sprite(BuildContext context, int i, ui.Image sheet) {
    final variant = art == Art.connectedVine
        ? (grid.columnOf(i) + grid.rowOf(i)).isOdd
        : loose.contains(i);
    final frame = connectionMask(grid, i, cells.contains) + (variant ? 16 : 0);
    final sprite = CustomPaint(
      key: ValueKey(frame),
      size: Size.infinite,
      painter: ConnectedSprite(sheet, frame),
    );
    if (art != Art.connectedVine || MediaQuery.disableAnimationsOf(context)) {
      return sprite;
    }
    final source = growing.contains(i)
        ? grid
              .neighbours(i)
              .where((c) => cells.contains(c) && !growing.contains(c))
              .firstOrNull
        : null;
    final origin = source == null
        ? Alignment.center
        : Alignment(
            (grid.columnOf(source) - grid.columnOf(i)).toDouble(),
            (grid.rowOf(source) - grid.rowOf(i)).toDouble(),
          );
    return TweenAnimationBuilder<double>(
      key: ValueKey(frame),
      duration: GameMotion.durationOf(context, vineGrowth),
      curve: Curves.easeInOut,
      tween: Tween(begin: source == null ? 1 : 0, end: 1),
      child: sprite,
      builder: (_, progress, child) =>
          ClipRect(clipper: _VineReveal(origin, progress), child: child),
    );
  }
}

class _VineReveal extends CustomClipper<Rect> {
  const _VineReveal(this.origin, this.progress);
  final Alignment origin;
  final double progress;

  @override
  Rect getClip(Size size) => origin.inscribe(
    Size(
      size.width * (origin.x == 0 ? 1 : progress),
      size.height * (origin.y == 0 ? 1 : progress),
    ),
    Offset.zero & size,
  );

  @override
  bool shouldReclip(_VineReveal old) =>
      old.progress != progress || old.origin != origin;
}
