part of 'element_page.dart';

class _BellFace extends StatelessWidget {
  const _BellFace(this.marks, {this.active = false, this.strike});
  final int marks;
  final bool active;
  final Animation<double>? strike;

  @override
  Widget build(BuildContext context) {
    final face = CustomPaint(
      key: ValueKey('bell-$marks'),
      painter: _BellPainter(marks, strike),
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

class _BellPainter extends CustomPainter {
  _BellPainter(this.marks, this.strike) : super(repaint: strike);
  final int marks;
  final Animation<double>? strike;
  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final t = strike?.value ?? 0;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(side / (marks == 0 ? 110 : 132));
    canvas.translate(0, -37);
    canvas.rotate(.34 * math.sin(t * math.pi * 4) * (1 - t));
    canvas.translate(0, 37);
    if (marks == 1 && t > .65) canvas.scale((1 - t) / .35);
    const ink = Color(0xff864929);
    const brass = Color(0xffefb666);
    const gleam = Color(0xfffff3cd);
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final fill = Paint();
    canvas.drawOval(const Rect.fromLTRB(-5, -43, 5, -29), line);
    canvas.drawOval(const Rect.fromLTRB(-8, -32, 8, -26), fill..color = brass);
    canvas.drawOval(const Rect.fromLTRB(-8, -32, 8, -26), line);
    final skirt = Path()
      ..moveTo(-33, 21)
      ..cubicTo(-15, 7, -29, -28, 0, -28)
      ..cubicTo(29, -28, 15, 7, 33, 21)
      ..quadraticBezierTo(39, 27, 30, 29)
      ..quadraticBezierTo(0, 35, -30, 29)
      ..quadraticBezierTo(-39, 27, -33, 21)
      ..close();
    canvas.drawPath(
      skirt,
      fill
        ..shader = ui.Gradient.linear(
          const Offset(-30, 0),
          const Offset(30, 3),
          const [
            Color(0xffda864d),
            brass,
            gleam,
            Color(0xffffdb96),
            Color(0xffdb8548),
            Color(0xffffd397),
          ],
          const [0, .15, .32, .53, .82, 1],
        ),
    );
    canvas.drawPath(skirt, line);
    canvas.drawOval(
      const Rect.fromLTRB(-30, 23, 30, 31),
      fill
        ..shader = null
        ..color = const Color(0xffaa5a33),
    );
    canvas.drawLine(const Offset(0, 27), const Offset(0, 34), line);
    canvas.drawCircle(const Offset(0, 35), 6, fill..color = brass);
    canvas.drawCircle(const Offset(0, 35), 6, line);
    canvas.drawPath(
      Path()
        ..moveTo(-26, 14)
        ..quadraticBezierTo(0, 8, 26, 14),
      line..strokeWidth = 1.6,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-29, 18)
        ..quadraticBezierTo(0, 12, 29, 18),
      line..color = gleam,
    );
    final remaining = marks - (t > .35 ? 1 : 0);
    for (var i = 0; i < remaining; i++) {
      final x = (i - (remaining - 1) / 2) * 14;
      final diamond = Path()
        ..moveTo(x, -9)
        ..lineTo(x + 4.5, -2)
        ..lineTo(x, 5)
        ..lineTo(x - 4.5, -2)
        ..close();
      canvas.drawPath(diamond, fill..color = const Color(0xff175257));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BellPainter old) =>
      old.marks != marks || old.strike != strike;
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
