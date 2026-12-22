part of 'element_page.dart';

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
      const center = Offset(-.055, .075);
      const radius = .27;
      canvas.save();
      canvas.translate(-.025, center.dy + radius);
      canvas.scale(.93, .2);
      canvas.drawCircle(
        Offset.zero,
        .39,
        fill
          ..shader = const RadialGradient(
            colors: [Color(0x94354657), Color(0x40354657), Color(0x00354657)],
            stops: [0, .46, 1],
          ).createShader(const Rect.fromLTWH(-.39, -.39, .78, .78)),
      );
      canvas.restore();
      canvas.drawCircle(
        center,
        radius,
        fill
          ..shader = const RadialGradient(
            center: Alignment(-.32, -.46),
            radius: .78,
            colors: [
              Color(0xffffffff),
              Color(0xffd7e4e8),
              Color(0xff9cafbc),
              Color(0xff586b80),
              Color(0xffcfdee2),
            ],
            stops: [0, .34, .63, .83, 1],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
      canvas.drawCircle(center, radius, ink..strokeWidth = .032);
      canvas.drawOval(
        const Rect.fromLTWH(-.21, -.10, .16, .07),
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
      if (tile == ElementTile.popessColumn) canvas.rotate(math.pi / 2);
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
  _MercuryReaction(this.spread, this.phase, this.pitch, this.columns, this.sign)
    : super(repaint: phase);
  final MercurySpread spread;
  final _ElementSign? sign;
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
      sign?.paint(canvas, Size.square(side));
      const _ArchiveMark(ElementTile.mercury).paint(canvas, Size.square(side));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MercuryReaction old) =>
      old.sign?.tile != sign?.tile ||
      old.spread != spread ||
      old.pitch != pitch ||
      old.columns != columns ||
      old.phase != phase;
}
