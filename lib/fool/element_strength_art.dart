part of 'element_page.dart';

class _ElasticRoute extends CustomPainter {
  _ElasticRoute(this.points, this.pitch, this.progress)
    : super(repaint: progress);
  final List<Offset> points;
  final double pitch;
  final Animation<double>? progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress?.value ?? 0;
    final end = points.length - 1;
    final left =
        const Interval(0, .85, curve: Curves.easeInQuad).transform(t) * end / 2;
    final right = end - left;
    Offset at(double i) =>
        Offset.lerp(points[i.floor()], points[i.ceil()], i % 1)!;
    final from = at(left), to = at(right);
    final line = Path()..moveTo(from.dx, from.dy);
    for (var i = left.floor() + 1; i < right; i++) {
      line.lineTo(points[i].dx, points[i].dy);
    }
    line.lineTo(to.dx, to.dy);
    final opacity = 1 - const Interval(.85, 1).transform(t);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (final (width, color) in [
      (.155, const Color(0xFF79383B)),
      (.098, const Color(0xFFF07348)),
      (.035, const Color(0xFFFFD79A)),
    ]) {
      paint
        ..color = color.withValues(alpha: opacity)
        ..strokeWidth = pitch * width;
      canvas.drawPath(line, paint);
      canvas.drawCircle(from, pitch * .17, paint);
      canvas.drawCircle(to, pitch * .17, paint);
    }
    if (t >= .85) {
      paint
        ..color = const Color(0xFFFFB330).withValues(alpha: opacity)
        ..strokeWidth = pitch * .08;
      canvas.drawCircle(from, pitch * (.22 + .4 * (1 - opacity)), paint);
    }
  }

  @override
  bool shouldRepaint(_ElasticRoute old) =>
      pitch != old.pitch ||
      progress != old.progress ||
      !listEquals(points, old.points);
}

class _ZincArcs extends CustomPainter {
  _ZincArcs(this.spans, this.pitch, this.progress) : super(repaint: progress);
  final List<(Offset, Offset)> spans;
  final double pitch;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final opacity = 1 - const Interval(.65, 1).transform(t);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (final (from, to) in spans) {
      final axis = to - from;
      final across = Offset(-axis.dy, axis.dx) / axis.distance;
      final steps = (axis.distance / pitch * 6).round();
      final line = Path()..moveTo(from.dx, from.dy);
      for (var i = 1; i < steps; i++) {
        final jitter = math.sin(i * 4.2 + (t * 12).floor());
        final point =
            from + axis * (i / steps) + across * (pitch * .11 * jitter);
        line.lineTo(point.dx, point.dy);
      }
      line.lineTo(to.dx, to.dy);
      for (final (width, color) in [
        (.24, const Color(0x553EABDF)),
        (.12, const Color(0xFF237DAE)),
        (.063, const Color(0xFFB1FBFF)),
        (.029, Colors.white),
      ]) {
        paint
          ..strokeWidth = pitch * width
          ..color = color.withValues(alpha: color.a * opacity);
        canvas.drawPath(line, paint);
        for (final point in [from, to]) {
          canvas.drawCircle(point, pitch * (.1 + .17 * t), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ZincArcs old) =>
      pitch != old.pitch ||
      progress != old.progress ||
      !listEquals(spans, old.spans);
}

class _Whirlwind extends StatelessWidget {
  const _Whirlwind(this.center, this.pitch, this.progress);
  final Offset center;
  final double pitch;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final side = pitch * 2.8;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fromRect(
          rect: Rect.fromCenter(
            center: center,
            width: side * 2,
            height: side * 2,
          ),
          child: AnimatedBuilder(
            key: const Key('whirlwind'),
            animation: progress,
            child: SizedBox.square(
              dimension: side,
              child: boardIcon(ElementTile.strength),
            ),
            builder: (_, child) {
              final t = progress.value;
              final fade = 1 - const Interval(.84, 1).transform(t);
              final grow = const Interval(
                0,
                .19,
                curve: Curves.easeOut,
              ).transform(t);
              return Opacity(
                opacity: fade,
                child: Transform.rotate(
                  angle: math.pi * 2 * Curves.easeInOut.transform(t),
                  child: Transform.scale(
                    scale: .27 + .73 * grow,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const SweepGradient(
                          stops: [0, .48, .747, .75, 1],
                          colors: [
                            Color(0x00AD1750),
                            Color(0x00AD1750),
                            Color(0xBBE76394),
                            Color(0x00AD1750),
                            Color(0x00AD1750),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Transform.translate(
                          offset: Offset(0, -side * .32 * grow),
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
