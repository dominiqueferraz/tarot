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
    if (tile.frozen) {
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
    }
  }

  @override
  bool shouldRepaint(_ArchiveMark old) => old.tile != tile;
}

class _MercuryReaction extends CustomPainter {
  _MercuryReaction(
    this.artwork,
    this.spread,
    this.phase,
    this.pitch,
    this.columns,
    this.sign,
  ) : super(repaint: phase);
  final Artwork artwork;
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
      artwork.paint(
        canvas,
        Art.mercury,
        origin: Offset(.43, .58) * side,
        scale: side * .84 / Art.mercury.rasterSize.width,
      );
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
