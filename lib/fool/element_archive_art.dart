part of 'element_page.dart';

class _ThreatMark extends CustomPainter {
  const _ThreatMark(this.dx, this.dy);
  final int dx, dy;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide);
    canvas.rotate(math.atan2(dy, dx));
    final mark = Path()
      ..moveTo(.44, -.12)
      ..lineTo(.31, 0)
      ..lineTo(.44, .12);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      mark,
      brush
        ..color = paper
        ..strokeWidth = .115,
    );
    canvas.drawPath(
      mark,
      brush
        ..color = const Color(0xff384d60)
        ..strokeWidth = .065,
    );
  }

  @override
  bool shouldRepaint(_ThreatMark old) => dx != old.dx || dy != old.dy;
}

class _ArchiveMark extends CustomPainter {
  const _ArchiveMark(this.tile);
  final ElementTile tile;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(side);
    final ink = Paint()
      ..color = const Color(0xff354657)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .045
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final fill = Paint();
    if (tile == ElementTile.mercury) {
      const center = Offset(0, .04);
      canvas.drawOval(
        const Rect.fromLTWH(-.33, .26, .68, .1),
        fill..color = const Color(0x50515859),
      );
      canvas.drawCircle(
        center,
        .32,
        fill
          ..shader = const RadialGradient(
            center: Alignment(-.4, -.6),
            radius: .94,
            colors: [
              Color(0xffffffff),
              Color(0xffb3cbd2),
              Color(0xff46556a),
              Color(0xffb9c1c0),
            ],
            stops: [0, .36, .72, 1],
          ).createShader(Rect.fromCircle(center: center, radius: .32)),
      );
      canvas.drawCircle(center, .32, ink);
      canvas.drawOval(
        const Rect.fromLTWH(-.16, -.17, .21, .085),
        Paint()..color = paper,
      );
    } else if (tile.frozen) {
      final ice = Path()
        ..moveTo(-.43, -.28)
        ..lineTo(-.30, -.43)
        ..lineTo(.42, -.40)
        ..lineTo(.45, .25)
        ..lineTo(.28, .42)
        ..lineTo(-.43, .37)
        ..close();
      canvas.drawPath(ice, fill..color = const Color(0x458fd3e7));
      canvas.drawPath(ice, ink..color = const Color(0xff477e95));
      canvas.drawPath(
        Path()
          ..moveTo(-.4, .22)
          ..lineTo(-.26, .11)
          ..lineTo(-.26, -.02)
          ..moveTo(.38, -.26)
          ..lineTo(.20, -.13),
        ink
          ..color = const Color(0xffeaf6fa)
          ..strokeWidth = .06,
      );
    } else if (tile == ElementTile.cracked) {
      final card = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-.32, -.44, .64, .88),
        const Radius.circular(.045),
      );
      canvas.drawRRect(card, fill..color = paper);
      canvas.drawRRect(card, ink);
      canvas.drawPath(
        Path()
          ..moveTo(.11, -.42)
          ..lineTo(-.08, -.12)
          ..lineTo(.09, -.025)
          ..lineTo(-.12, .25)
          ..lineTo(-.11, .42)
          ..moveTo(-.025, .12)
          ..lineTo(.17, .15)
          ..lineTo(.28, .07),
        ink
          ..color = const Color(0xff704635)
          ..strokeWidth = .055,
      );
    } else {
      if (tile == ElementTile.priestessColumn) canvas.rotate(math.pi / 2);
      final book = Path()
        ..moveTo(-.45, -.22)
        ..quadraticBezierTo(-.18, -.31, 0, -.16)
        ..quadraticBezierTo(.18, -.31, .45, -.22)
        ..lineTo(.42, .23)
        ..quadraticBezierTo(.18, .14, 0, .29)
        ..quadraticBezierTo(-.2, .13, -.42, .23)
        ..close();
      canvas.drawPath(
        book.shift(const Offset(0, .045)),
        fill..color = const Color(0xff354657),
      );
      canvas.drawPath(book, fill..color = const Color(0xfff0deb3));
      canvas.drawPath(book, ink);
      canvas.drawLine(
        const Offset(0, -.14),
        const Offset(0, .24),
        ink..strokeWidth = .035,
      );
      for (final x in [-.26, .10]) {
        canvas.drawLine(Offset(x, -.07), Offset(x + .14, -.055), ink);
        canvas.drawLine(Offset(x, .02), Offset(x + .12, .035), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_ArchiveMark old) => old.tile != tile;
}

class _MercuryReaction extends CustomPainter {
  _MercuryReaction(this.spread, this.phase, this.pitch, this.columns)
    : super(repaint: phase);
  final MercurySpread spread;
  final Animation<double> phase;
  final double pitch;
  final int columns;
  Offset center(int i) =>
      Offset((i % columns + .5) * pitch, (i ~/ columns + .5) * pitch);

  final light = _ImpactLight(const Color(0xFF92ADC6));
  late final arrivals = _arrivals();

  Map<int, double> _arrivals() {
    final sources = [
      for (final (i, tile) in spread.board.indexed)
        if (tile == ElementTile.mercury || spread.explosions.contains(i))
          center(i),
    ];
    return {
      for (final i in spread.converted)
        i:
            .16 +
            .09 *
                sources.fold<double>(
                  3,
                  (nearest, source) =>
                      math.min(nearest, (center(i) - source).distance / pitch),
                ),
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOut.transform(phase.value);
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = pitch * .05
      ..color = const Color(0xff556c85).withValues(alpha: 1 - t);
    for (final i in spread.explosions) {
      canvas.drawCircle(center(i), pitch * (.18 + 1.25 * t), ink);
    }
    for (final i in spread.flames) {
      canvas.save();
      canvas.translate(center(i).dx - pitch / 2, center(i).dy - pitch / 2);
      _SulfurFlame(t).paint(canvas, Size.square(pitch));
      canvas.restore();
    }
    for (final i in spread.converted) {
      canvas.save();
      final local = ((phase.value - arrivals[i]!) / .50).clamp(0.0, 1.0);
      light.paint(canvas, center(i), pitch, local);
      final side = pitch * .8 * Curves.easeOut.transform(local);
      canvas.translate(center(i).dx - side / 2, center(i).dy - side / 2);
      const _ArchiveMark(ElementTile.mercury).paint(canvas, Size.square(side));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MercuryReaction old) =>
      old.spread != spread ||
      old.pitch != pitch ||
      old.columns != columns ||
      old.phase != phase;
}
