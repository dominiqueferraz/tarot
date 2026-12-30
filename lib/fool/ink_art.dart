import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart' hide Gradient, Image;

import '../design_tokens.dart';
import 'element_level.dart';
import 'stroke.dart';

class InkPool {
  InkPool(
    this.grid,
    Set<int> cells, {
    List<ElementTile> tiles = const [],
    Set<int> covers = const {},
  }) : stains = Set.unmodifiable(cells),
       clearance = Set.unmodifiable(
         {
           ...covers,
           for (final (i, tile) in tiles.indexed)
             if (!tile.pip) i,
         }..removeAll(cells),
       );
  final Set<int> clearance;
  final BoardSize grid;
  final Set<int> stains;
  bool matches(InkPool other) =>
      grid == other.grid && setEquals(stains, other.stains);
}

class FlowingInk extends StatefulWidget {
  const FlowingInk(this.pool, this.pitch, {this.texture, super.key});
  final Image? texture;
  final InkPool pool;
  final double pitch;

  @override
  State<FlowingInk> createState() => _FlowingInkState();
}

class _FlowingInkState extends State<FlowingInk>
    with SingleTickerProviderStateMixin {
  late final motion = AnimationController(vsync: this, value: 1);
  InkPool? previous;

  @override
  void didUpdateWidget(FlowingInk oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pool.matches(oldWidget.pool)) return;
    previous = oldWidget.pool;
    if (MediaQuery.disableAnimationsOf(context)) {
      motion.value = 1;
    } else {
      motion.duration = GameMotion.durationOf(
        context,
        BoardMotion.coverDuration,
      );
      motion.forward(from: 0);
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: InkPoolPainter(
      widget.pool,
      widget.pitch,
      texture: widget.texture,
      previous: previous,
      motion: motion,
    ),
  );
}

class InkPoolPainter extends CustomPainter {
  InkPoolPainter(
    this.pool,
    this.pitch, {
    this.texture,
    this.origin = Offset.zero,
    this.previous,
    this.motion = const AlwaysStoppedAnimation(1.0),
  }) : super(repaint: motion);
  final Image? texture;
  final InkPool pool;
  final double pitch;
  final Offset origin;
  final InkPool? previous;
  final Animation<double> motion;

  @override
  bool shouldRepaint(InkPoolPainter old) =>
      old.texture != texture ||
      old.pitch != pitch ||
      old.origin != origin ||
      !pool.matches(old.pool) ||
      !setEquals(pool.clearance, old.pool.clearance) ||
      old.motion != motion;

  @override
  void paint(Canvas canvas, Size size) {
    if (pool.stains.isEmpty) return;
    final grid = pool.grid;
    final wet = _Wash(grid);
    final drops = Path();
    final pigment = <Offset>[];
    final t = motion.value;
    final old = previous;
    for (final cell in pool.stains) {
      final x = grid.columnOf(cell), y = grid.rowOf(cell);
      final phase = cell * 2.399963;
      final center = Offset(x + .5, y + .5);
      final site =
          center + Offset(math.sin(phase), math.cos(phase * 1.7)) * .052;
      final fresh = old != null && !old.stains.contains(cell) && t < 1;
      if (fresh && t == 0) continue;
      final growth = fresh ? Curves.easeInOut.transform(t) : 1.0;
      var start = site;
      if (fresh) {
        for (final neighbour in grid.neighbours(cell)) {
          if (old.stains.contains(neighbour) &&
              pool.stains.contains(neighbour)) {
            start = Offset(
              grid.columnOf(neighbour) + .5,
              grid.rowOf(neighbour) + .5,
            );
            break;
          }
        }
      }
      final reach = fresh
          ? Curves.easeOut.transform((t * 1.65).clamp(0, 1))
          : 1.0;
      final point = Offset.lerp(start, site, reach)!;
      wet.occupied.add(cell);
      wet.add(point, start == site ? growth : .46 + .54 * growth);
      if (cell % 3 == 0) pigment.add(point * 64);
      if (!fresh && cell.isEven) {
        for (var j = 0; j < 4; j++) {
          final corner = (cell ~/ 2 + j) % 4;
          final dx = corner.isEven ? 1 : -1;
          final dy = corner < 2 ? 1 : -1;
          final next = grid.cellAt(x + dx, y + dy);
          if (next == null ||
              pool.stains.contains(next) ||
              pool.clearance.contains(next) ||
              pool.stains.contains(grid.cellAt(x + dx, y)) ||
              pool.stains.contains(grid.cellAt(x, y + dy))) {
            continue;
          }
          final edge =
              center +
              Offset(
                dx * (.56 + .02 * math.cos(phase)),
                dy * (.57 + .02 * math.sin(phase)),
              );
          drops.addOval(
            Rect.fromCircle(
              center: edge * 64,
              radius: 2 + .6 * math.cos(phase),
            ),
          );
          break;
        }
      }
    }
    for (final cell in pool.clearance) {
      wet.leaveSpace(cell);
    }
    final path = wet.contour();
    final paint = Paint();
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(pitch / 64);
    canvas.drawPath(drops, paint..color = const Color(0xff262953));
    canvas.drawPath(
      path,
      paint
        ..shader = Gradient.linear(
          Offset.zero,
          const Offset(280, 360),
          const [
            Color(0xff1c1b38),
            Color(0xff303869),
            Color(0xff24264a),
            Color(0xff2a325c),
            Color(0xff18172f),
          ],
          const [0, .26, .54, .8, 1],
          TileMode.mirror,
        ),
    );
    canvas.clipPath(path);
    if (texture case final image?) {
      final paint = Paint()..filterQuality = FilterQuality.medium;
      for (final cell in pool.stains) {
        final dst = Rect.fromLTWH(
          grid.columnOf(cell) * 64.0,
          grid.rowOf(cell) * 64.0,
          64,
          64,
        );
        canvas.drawImageRect(
          image,
          Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
          dst,
          paint,
        );
      }
    }
    for (final point in pigment) {
      final radius = 87 + 24 * math.sin(point.dx * .19);
      final color = math.sin(point.dy * .12 + point.dx) > .15
          ? const Color(0x66415390)
          : const Color(0x6013112b);
      canvas.drawCircle(
        point,
        radius,
        paint
          ..shader = Gradient.radial(point, radius, [
            color,
            color.withAlpha(0),
          ]),
      );
    }
    canvas.drawPath(
      path.shift(const Offset(1.8, 2.1)),
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65
        ..shader = Gradient.linear(
          Offset.zero,
          const Offset(41, 54),
          const [
            Color(0x00ecf6ff),
            Color(0x00ecf6ff),
            Color(0xe8ecf6ff),
            Color(0x00ecf6ff),
            Color(0x00ecf6ff),
          ],
          const [0, .23, .43, .63, 1],
          TileMode.mirror,
        ),
    );
    canvas.restore();
  }
}

class _Wash {
  _Wash(this.grid);
  final BoardSize grid;
  static const samples = 12;
  late final width = grid.columns * samples + 3;
  late final height = grid.rows * samples + 3;
  late final density = Float64List(width * height);
  void add(Offset site, double radius) {
    if (radius <= 0) return;
    final x = site.dx * samples + 1, y = site.dy * samples + 1;
    final limit = radius * samples * 1.4;
    final falloff = -3.6 / (radius * radius * samples * samples);
    for (
      var j = math.max(1, (y - limit).floor());
      j <= math.min(height - 2, (y + limit).ceil());
      j++
    ) {
      final dy = j - y;
      for (
        var i = math.max(1, (x - limit).floor());
        i <= math.min(width - 2, (x + limit).ceil());
        i++
      ) {
        final dx = i - x;
        density[j * width + i] += math.exp((dx * dx + dy * dy) * falloff);
      }
    }
  }

  void leaveSpace(int cell) {
    final cx = grid.columnOf(cell) * samples + samples ~/ 2 + 1;
    final cy = grid.rowOf(cell) * samples + samples ~/ 2 + 1;
    final extent = samples ~/ 2 + 3;
    for (
      var j = math.max(1, cy - extent);
      j <= math.min(height - 2, cy + extent);
      j++
    ) {
      for (
        var i = math.max(1, cx - extent);
        i <= math.min(width - 2, cx + extent);
        i++
      ) {
        final k = j * width + i;
        if (density[k] == 0) continue;
        final dx = math.max(0.0, (i - cx).abs() / samples - .41);
        final dy = math.max(0.0, (j - cy).abs() / samples - .41);
        final distance = math.sqrt(dx * dx + dy * dy) - .18;
        density[k] = math.min(density[k], .46 + distance * 3.5);
      }
    }
  }

  Path contour() {
    final path = Path()..fillType = PathFillType.evenOdd;
    for (var k = 0; k < density.length; k++) {
      final x = (k % width - 1) / samples, y = (k ~/ width - 1) / samples;
      var d = density[k] - .46;
      if (d > -.33) {
        final wave =
            .082 * math.sin(5 * x + 3 * y) +
            .045 * math.cos(7 * y - 4 * x) +
            .018 * math.sin(12 * x + 11 * y);
        d += wave;
        final cell = grid.cellAt(x.floor(), y.floor());
        if (cell != null && !occupied.contains(cell)) {
          final distance = math.max((x % 1 - .5).abs(), (y % 1 - .5).abs());
          d = math.min(d, (distance - .44) * 3 + wave * .13);
        }
      }
      density[k] = d;
    }
    final links = <int, List<int>>{};
    void link(int a, int b) {
      (links[a] ??= []).add(b);
      (links[b] ??= []).add(a);
    }

    for (var y = 0; y < height - 1; y++) {
      for (var x = 0; x < width - 1; x++) {
        final k = y * width + x;
        final a = density[k] > 0,
            b = density[k + 1] > 0,
            c = density[k + width + 1] > 0,
            d = density[k + width] > 0;
        if (a == b && b == c && c == d) continue;
        final top = k * 2,
            right = top + 3,
            bottom = top + width * 2,
            left = top + 1;
        if (a != b) {
          if (b != c) {
            link(top, right);
            if (c != d) link(bottom, left);
          } else {
            link(top, c != d ? bottom : left);
          }
        } else if (b != c) {
          link(right, c != d ? bottom : left);
        } else {
          link(bottom, left);
        }
      }
    }
    while (links.isNotEmpty) {
      final start = links.keys.first;
      var edge = start, previous = -1;
      final points = <Offset>[];
      do {
        final k = edge ~/ 2;
        final other = k + (edge.isEven ? 1 : width);
        final f = density[k] / (density[k] - density[other]);
        points.add(
          Offset(
                k % width - 1 + (edge.isEven ? f : 0),
                k ~/ width - 1 + (edge.isOdd ? f : 0),
              ) *
              (64 / samples),
        );
        final pair = links.remove(edge)!;
        final next = pair.first == previous ? pair.last : pair.first;
        previous = edge;
        edge = next;
      } while (edge != start);
      _smoothLoop(path, points);
    }
    return path;
  }

  final occupied = <int>{};
}

void _smoothLoop(Path path, List<Offset> points) {
  final start = (points.last + points.first) / 2;
  path.moveTo(start.dx, start.dy);
  for (var i = 0; i < points.length; i++) {
    final point = points[i];
    final end = (point + points[(i + 1) % points.length]) / 2;
    path.quadraticBezierTo(point.dx, point.dy, end.dx, end.dy);
  }
  path.close();
}
