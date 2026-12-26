import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show mapEquals, setEquals;
import 'package:flutter/widgets.dart' hide Gradient;

import '../design_tokens.dart';
import 'stroke.dart';

Path _blot(int seed, double radius, double raggedness) {
  final random = math.Random(seed);
  final phase = random.nextDouble() * math.pi;
  final path = Path();
  for (var i = 0; i < 240; i++) {
    final angle = i * math.pi / 120;
    final r =
        radius *
        (1 +
            .15 * math.sin(3 * angle + phase) +
            .09 * math.sin(5 * angle - phase) +
            .07 * math.cos(9 * angle) +
            .04 * math.sin(19 * angle + phase) +
            raggedness * (random.nextDouble() - .5));
    final x = r * math.cos(angle);
    final y = r * math.sin(angle);
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  return path..close();
}

final _washes = [for (var i = 0; i < 4; i++) _blot(67 + i, 29, .19)];
final _bodies = [for (var i = 0; i < 4; i++) _blot(67 + i, 24, .13)];
final _cores = [for (var i = 0; i < 4; i++) _blot(67 + i, 19, .06)];
final _spatter = Path()
  ..addOval(const Rect.fromLTWH(46, 5, 5.3, 4.8))
  ..addOval(const Rect.fromLTWH(54, 2, 1.7, 1.7))
  ..addOval(const Rect.fromLTWH(51, 12, 1.3, 1.4))
  ..addOval(const Rect.fromLTWH(57, 29, 2.6, 2.4))
  ..addOval(const Rect.fromLTWH(49, 43, 4.3, 4.6))
  ..addOval(const Rect.fromLTWH(54, 50, 1.6, 1.8))
  ..addOval(const Rect.fromLTWH(16, 55, 3.8, 4.2))
  ..addOval(const Rect.fromLTWH(8, 58, 1.5, 1.7));

void _wash(Canvas canvas, int variant) {
  final paint = Paint();
  canvas.drawPath(_washes[variant], paint..color = const Color(0x3838475b));
  canvas.drawPath(
    _bodies[variant],
    paint
      ..shader = Gradient.radial(
        const Offset(-4, -5),
        32,
        const [
          Color(0xff080e19),
          Color(0xfa0c1420),
          Color(0xd9222d3d),
          Color(0x66485870),
        ],
        const [0, .54, .79, 1],
      ),
  );
  canvas.drawPath(
    _cores[variant],
    paint
      ..shader = null
      ..color = const Color(0x99060a10),
  );
}

class InkPool {
  InkPool(this.grid, Set<int> cells, Map<int, int> warnings)
    : stains = Set.unmodifiable(cells) {
    for (final entry in warnings.entries) {
      final seen = {entry.key};
      final pending = [entry.key];
      for (var i = 0; i < pending.length; i++) {
        final cell = pending[i];
        final adjacent = grid.neighbours(cell);
        if (adjacent.contains(entry.value)) {
          fronts[entry.value] = cell;
          break;
        }
        pending.addAll(adjacent.where(stains.contains).where(seen.add));
      }
    }
  }
  final BoardSize grid;
  final Set<int> stains;
  final fronts = <int, int>{};

  bool matches(InkPool other) =>
      grid == other.grid &&
      setEquals(stains, other.stains) &&
      mapEquals(fronts, other.fronts);
}

class FlowingInk extends StatefulWidget {
  const FlowingInk(this.pool, this.pitch, {super.key});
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
        const Duration(milliseconds: 1040),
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
      previous: previous,
      motion: motion,
    ),
  );
}

class InkPoolPainter extends CustomPainter {
  InkPoolPainter(
    this.pool,
    this.pitch, {
    this.origin = Offset.zero,
    this.previous,
    this.motion = const AlwaysStoppedAnimation(1.0),
  }) : super(repaint: motion);
  final InkPool pool;
  final double pitch;
  final Offset origin;
  final InkPool? previous;
  final Animation<double> motion;

  @override
  bool shouldRepaint(InkPoolPainter old) =>
      old.pitch != pitch ||
      old.origin != origin ||
      !pool.matches(old.pool) ||
      old.motion != motion;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = pool.grid;
    final t = motion.value;
    final old = previous;
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(pitch / 64);
    Offset center(int i) =>
        Offset(grid.columnOf(i) * 64 + 32, grid.rowOf(i) * 64 + 32);
    int variant(int i) => (grid.columnOf(i) + 3 * grid.rowOf(i)) % 4;
    bool fresh(int i) => old != null && !old.stains.contains(i);
    double phase(double start, double end) =>
        Curves.easeInOut.transform(((t - start) / (end - start)).clamp(0, 1));
    double arrival(int i) => fresh(i) ? phase(.19 + (i % 4) * .035, .84) : 1;
    for (final cell in pool.stains) {
      for (final next in grid.neighbours(cell)) {
        if (next <= cell || !pool.stains.contains(next)) continue;
        final target = fresh(cell) ? cell : next;
        final source = target == cell ? next : cell;
        final fromFront = old?.fronts[target] == source;
        final travel = phase(0, .48 + (target % 4) * .04);
        final reach = !fresh(target)
            ? 1.0
            : fromFront
            ? .65 + .35 * travel
            : phase(.36, .87);
        if (reach > 0) {
          _flow(
            canvas,
            center(source),
            center(target),
            reach,
            arrival(target),
            cell * 37 + next,
          );
        }
      }
      final adjacent = grid.neighbours(cell).where(pool.stains.contains);
      for (final horizontal in adjacent.where(
        (j) => grid.rowOf(j) == grid.rowOf(cell),
      )) {
        for (final vertical in adjacent.where(
          (j) => grid.columnOf(j) == grid.columnOf(cell),
        )) {
          final wet = math.min(
            arrival(cell),
            math.min(arrival(horizontal), arrival(vertical)),
          );
          if (wet == 0) continue;
          final c = center(cell);
          final dx = (center(horizontal).dx - c.dx).sign;
          final dy = (center(vertical).dy - c.dy).sign;
          canvas.save();
          canvas.translate(c.dx, c.dy);
          canvas.scale(dx * wet, dy * wet);
          _corner(canvas, variant(cell));
          canvas.restore();
        }
      }
    }
    for (final entry in pool.fronts.entries) {
      final start = center(entry.value);
      final end = center(entry.key);
      final progress = old?.fronts[entry.key] == entry.value || old == null
          ? 1.0
          : phase(fresh(entry.value) ? .54 : .18, 1);
      final seed =
          math.min<int>(entry.key, entry.value) * 37 +
          math.max<int>(entry.key, entry.value);
      if (progress > 0) {
        _flow(canvas, start, end, .65 * progress, 0, seed);
      }
    }
    for (final i in pool.stains) {
      final scale = arrival(i);
      if (scale == 0) continue;
      final c = center(i);
      final source = old?.fronts[i];
      final root = source == null
          ? c
          : Offset.lerp(c, center(source), .22 * (1 - scale))!;
      canvas.save();
      canvas.translate(root.dx, root.dy);
      if (source != null && scale < 1) {
        final long = math.sqrt(scale);
        final across = scale * (.75 + .25 * scale);
        final horizontal = grid.rowOf(source) == grid.rowOf(i);
        canvas.scale(horizontal ? long : across, horizontal ? across : long);
      } else {
        canvas.scale(scale);
      }
      canvas.rotate(variant(i) * math.pi / 2);
      canvas.translate(-32, -32);
      canvas.drawPath(_spatter, Paint()..color = const Color(0xf2101926));
      canvas.save();
      canvas.translate(25, 26);
      _wash(canvas, variant(i));
      canvas.restore();
      canvas.translate(33, 40);
      canvas.scale(.43, .58);
      _wash(canvas, (variant(i) + 1) % 4);
      canvas.restore();
    }
    canvas.restore();
  }
}

void _corner(Canvas canvas, int variant) {
  final radius = 39.0 + variant * 3;
  final edge = Path()
    ..moveTo(0, 0)
    ..lineTo(radius, 6)
    ..cubicTo(22, 13, 14, 17, 7, radius)
    ..lineTo(0, radius)
    ..close();
  canvas.drawPath(
    edge,
    Paint()
      ..color = const Color(0x96202b3c)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.6),
  );
  canvas.translate(16, 16);
  canvas.rotate(math.pi / 4);
  canvas.scale(.49, .83);
  _wash(canvas, variant);
}

void _flow(
  Canvas canvas,
  Offset from,
  Offset to,
  double reach,
  double width,
  int seed,
) {
  final forward = from.dx < to.dx || from.dy < to.dy;
  final length = reach * 64;
  final phase = (seed % 23) * .71;
  final direction = forward ? 1.0 : -1.0;
  canvas.save();
  canvas.translate(from.dx, from.dy);
  canvas.rotate((to - from).direction);
  double along(double x) => forward ? x : 64 - x;
  double axis(double x) {
    final u = along(x) / 64;
    return direction *
        (5.5 * math.sin(math.pi * u + phase) +
            2.2 * math.sin(7 * u + phase * 2));
  }

  final radius = 5.7 + 8 * width;
  for (final (extra, color) in const [
    (4.0, Color(0x49374760)),
    (1.0, Color(0xbf192538)),
    (-3.0, Color(0xb407101d)),
  ]) {
    final path = Path();
    for (final side in [-1, 1]) {
      for (var i = 0; i <= length.ceil(); i++) {
        final x = side == -1
            ? math.min(i.toDouble(), length)
            : math.max(0.0, length - i);
        final u = along(x);
        final a = phase + direction * side * 2.3;
        final ripple =
            2.6 * math.sin(.16 * u + a) +
            1.6 * math.sin(.43 * u + a) +
            .88 * math.sin(2.2 * u + a);
        final taper = (1 - width) * (1 - x / length);
        final r = radius + extra + taper * 11 + ripple * (.55 + .45 * width);
        final y = axis(x) + side * r;
        if (i == 0 && side == -1) {
          path.moveTo(x, y);
        } else if (i == 0) {
          path.quadraticBezierTo(x + radius + extra, axis(x), x, y);
        } else {
          path.lineTo(x, y);
        }
      }
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }
  if (width < 1) {
    canvas.translate(length, axis(length));
    final scale = (1 - width) * .32;
    canvas.scale(scale);
    _wash(canvas, seed % 4);
    canvas.drawCircle(
      const Offset(25, -22),
      5,
      Paint()..color = const Color(0xce101926),
    );
    canvas.drawCircle(
      const Offset(32, -6),
      3,
      Paint()..color = const Color(0xb8101926),
    );
  }
  canvas.restore();
}
