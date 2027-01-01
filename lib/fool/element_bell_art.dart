part of 'element_page.dart';

class _BellFace extends StatelessWidget {
  const _BellFace(
    this.marks, {
    this.active = false,
    this.strike,
    this.hits = 1,
  });
  final int marks, hits;
  final bool active;
  final Animation<double>? strike;

  @override
  Widget build(BuildContext context) {
    final bell = FractionallySizedBox(
      widthFactor: marks == 0 ? .90 : .78,
      heightFactor: marks == 0 ? .90 : .78,
      child: CustomPaint(
        key: ValueKey('bell-$marks'),
        foregroundPainter: _BellMarks(marks, strike, hits),
        child: boardIcon(ElementTile.bell),
      ),
    );
    final face = strike == null
        ? bell
        : AnimatedBuilder(
            animation: strike!,
            child: bell,
            builder: (_, child) {
              final t = strike!.value;
              return Transform.rotate(
                alignment: const Alignment(0, -.56),
                angle: .34 * math.sin(t * math.pi * 4) * (1 - t),
                child: Transform.scale(
                  scale: marks == hits && t > .65 ? (1 - t) / .35 : 1,
                  child: child,
                ),
              );
            },
          );
    if (!active || MediaQuery.disableAnimationsOf(context)) return face;
    return LessonMotion(
      active: true,
      child: Builder(
        builder: (context) {
          final t = LessonMotion.of(context);
          return Transform.rotate(
            alignment: Alignment.topCenter,
            angle: math.sin(t * math.pi * 32) * .018 * math.sin(t * math.pi),
            child: face,
          );
        },
      ),
    );
  }
}

class _BellMarks extends CustomPainter {
  _BellMarks(this.marks, this.strike, this.hits) : super(repaint: strike);
  final int marks, hits;
  final Animation<double>? strike;
  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final t = strike?.value ?? 0;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(side / 100);
    final fill = Paint();
    final remaining = marks - (t > .35 ? hits : 0);
    if (marks > 0 && remaining < 3) {
      final crack = Path()
        ..moveTo(-26, 25)
        ..lineTo(-16, 13)
        ..lineTo(-20, 7)
        ..lineTo(-13, -4)
        ..lineTo(-15, -13);
      if (remaining < 2) {
        crack
          ..moveTo(25, 25)
          ..lineTo(15, 12)
          ..lineTo(20, 3)
          ..lineTo(12, -9)
          ..lineTo(15, -22)
          ..moveTo(12, -9)
          ..lineTo(4, -16);
      }
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 4
        ..color = const Color(0xfff5ce83);
      canvas.drawPath(crack, stroke);
      canvas.drawPath(
        crack,
        stroke
          ..strokeWidth = 2.6
          ..color = const Color(0xff39212a),
      );
    }
    for (var i = 0; i < remaining; i++) {
      final x = (i - (remaining - 1) / 2) * 14;
      final diamond = Path()
        ..moveTo(x, -9)
        ..lineTo(x + 4.5, -2)
        ..lineTo(x, 5)
        ..lineTo(x - 4.5, -2)
        ..close();
      canvas.drawPath(diamond, fill..color = const Color(0xff175257));
      canvas.drawPath(
        diamond,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0xfffff3cd),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BellMarks old) =>
      old.marks != marks || old.hits != hits || old.strike != strike;
}

class _EchoPulse extends CustomPainter {
  _EchoPulse(this.phase, this.pitch, this.origin, this.choices)
    : super(repaint: phase);
  final Animation<double> phase;
  final double pitch;
  final Offset origin;
  final List<Offset> choices;

  @override
  void paint(Canvas canvas, Size size) {
    final range = choices.fold(
      pitch,
      (d, c) => math.max(d, (c - origin).distance),
    );
    final t = phase.value;
    final radius =
        pitch * .30 +
        range * Curves.easeOut.transform((t / .83).clamp(0.0, 1.0));
    final paint = Paint()..style = PaintingStyle.stroke;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawCircle(
      origin,
      radius,
      paint
        ..strokeWidth = pitch * .08
        ..color = const Color(0xfffff3ad).withValues(alpha: .85 * (1 - t)),
    );
    canvas.drawCircle(
      origin,
      radius + pitch * .05,
      paint
        ..strokeWidth = pitch * .035
        ..color = const Color(0xffa65416).withValues(alpha: .8 * (1 - t)),
    );
    canvas.drawCircle(
      origin,
      radius * .77,
      paint
        ..strokeWidth = pitch * .02
        ..color = const Color(0xffc67835).withValues(alpha: .72 * (1 - t)),
    );
    for (final c in choices) {
      if ((c - origin).distance > radius) continue;
      final halo = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: pitch * .88, height: pitch * .88),
        Radius.circular(pitch * .18),
      );
      canvas.drawRRect(
        halo,
        paint
          ..color = const Color(0xff18575b)
          ..strokeWidth = pitch * .066,
      );
      canvas.drawRRect(
        halo,
        paint
          ..color = const Color(0xffffde77)
          ..strokeWidth = pitch * .034,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EchoPulse old) => true;
}
