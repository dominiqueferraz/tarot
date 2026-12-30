import 'dart:math' as math;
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

class IronSprite extends ConnectedSprite {
  const IronSprite(super.sheet, super.frame, {super.previous, super.remaining});

  static final _bends = <int, ui.Vertices>{};

  static ui.Vertices _bend(int frame) {
    final mask = frame % 16;
    final origin = Offset(mask % 8 * 224.0, mask ~/ 8 * 224.0);
    final phase = .34 * (frame ~/ 16) / 3;
    final points = <Offset>[];
    final texture = <Offset>[];
    final triangles = <int>[];
    const rows = [1.0, 42.0, 60.0, 149.0, 180.0, 223.0];
    const weights = [0.0, 0.0, 1.0, 1.0, .28, 0.0];
    const centering = [0.0, .68, 1.0, 1.0, 1.0, 0.0];
    const slopeWeights = [0.0, 0.0, 1.0, 1.0, .60, 0.0];
    for (var col = 0; col <= 37; col++) {
      final x = 1.0 + 6 * col;
      final t = ((x - 70) / 96).clamp(0.0, 1.0);
      final slope =
          40 *
          ((166.5 - x) / 120).clamp(0.0, 1.0) *
          ((x - 1) / 44).clamp(0.0, 1.0);
      final lift = 12 * ((x - 24) / 22).clamp(0.0, 1.0) * (1 - t);
      final drop = phase * (36 * math.pow(math.sin(math.pi * t), 1.45) - lift);
      final centerWeight = math.min(x - 1, 223 - x).clamp(0.0, 44.0) / 44;
      for (final (row, y) in rows.indexed) {
        final i = points.length;
        points.add(
          Offset(x, y + slope * slopeWeights[row] + drop * weights[row]) +
              const Offset(1, -18) * (centering[row] * centerWeight),
        );
        texture.add(origin + Offset(x, y));
        if (row > 0 && col > 0) {
          final j = i - rows.length;
          triangles.addAll([j - 1, j, i, j - 1, i, i - 1]);
        }
      }
    }
    return ui.Vertices(
      ui.VertexMode.triangles,
      points,
      textureCoordinates: texture,
      indices: triangles,
    );
  }

  @override
  void _draw(Canvas canvas, Size size, int index, double opacity) {
    final shader = ui.ImageShader(
      sheet,
      TileMode.clamp,
      TileMode.clamp,
      Matrix4.identity().storage,
      filterQuality: FilterQuality.low,
    );
    canvas.save();
    canvas.scale(size.width / 222, size.height / 222);
    canvas.translate(-1, -1);
    canvas.drawVertices(
      _bends.putIfAbsent(index, () => _bend(index)),
      BlendMode.srcOver,
      Paint()
        ..shader = shader
        ..color = Color.fromRGBO(255, 255, 255, opacity),
    );
    canvas.restore();
    shader.dispose();
  }
}

const vineGrowth = BoardMotion.coverDuration;

class ConnectedLayer extends StatelessWidget {
  const ConnectedLayer(
    this.artwork,
    this.grid,
    this.cells,
    this.pitch, {
    this.growing = const {},
    super.key,
  });
  final Artwork artwork;
  final BoardSize grid;
  final Set<int> cells, growing;
  final double pitch;

  @override
  Widget build(BuildContext context) {
    final sheet = artwork.image(Art.connectedVine);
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
    final variant = (grid.columnOf(i) + grid.rowOf(i)).isOdd;
    final frame = connectionMask(grid, i, cells.contains) + (variant ? 16 : 0);
    final drawing = CustomPaint(
      key: ValueKey(frame),
      size: Size.infinite,
      painter: ConnectedSprite(sheet, frame),
    );
    final sprite = frame % 16 == 0 ? BoardStyle.scaleIcon(drawing) : drawing;
    if (MediaQuery.disableAnimationsOf(context)) {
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
