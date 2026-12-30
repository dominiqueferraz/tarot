part of 'element_page.dart';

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
        origin:
            (const Offset(.5, .5) + _materialOffset(ElementTile.mercury)) *
            side,
        scale:
            side *
            _materialScale(ElementTile.mercury) /
            Art.mercury.rasterSize.width,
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

class _CardStock extends CustomPainter {
  const _CardStock(this.tile);

  final ElementTile tile;
  bool get ornamented =>
      tile.numbered || tile.stamped || tile == ElementTile.cracked;

  static const ink = Color(0xff42281d);
  static const gilt = Color(0xffcfaa71);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 78, size.height / 100);
    final face = RRect.fromRectAndRadius(
      const Rect.fromLTWH(2, 2, 74, 94),
      const Radius.circular(11),
    );
    final fill = Paint();
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(
      face.shift(const Offset(0, 3)),
      fill..color = const Color(0x42684123),
    );
    canvas.drawRRect(
      face,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xfffffaf0), Color(0xfffffdf6), Color(0xffffedcc)],
        ).createShader(face.outerRect),
    );
    canvas.drawRRect(
      face,
      line
        ..strokeWidth = 2.4
        ..color = const Color(0xffb69573),
    );
    if (ornamented) {
      final ornament = Path()
        ..moveTo(11, 23)
        ..quadraticBezierTo(11, 14, 19, 14)
        ..lineTo(29, 14)
        ..moveTo(49, 14)
        ..lineTo(59, 14)
        ..quadraticBezierTo(67, 14, 67, 23);
      final star = Path()
        ..moveTo(39, 7)
        ..quadraticBezierTo(40, 13, 46, 14)
        ..quadraticBezierTo(40, 15, 39, 21)
        ..quadraticBezierTo(38, 15, 32, 14)
        ..quadraticBezierTo(38, 13, 39, 7);
      for (var end = 0; end < 2; end++) {
        canvas.drawPath(
          ornament,
          line
            ..strokeWidth = 2
            ..color = gilt,
        );
        canvas.drawPath(star, fill..color = gilt);
        canvas.translate(78, 98);
        canvas.scale(-1, -1);
      }
      if (tile.stamped) {
        const center = Offset(39, 50);
        canvas.drawCircle(center, 22, fill..color = const Color(0xffffedc9));
        canvas.drawCircle(center, 22, line..strokeWidth = 2.5);
      } else if (tile == ElementTile.cracked) {
        canvas.clipRRect(face);
        final split = Path()
          ..moveTo(0, 66)
          ..lineTo(26, 54)
          ..lineTo(22, 43)
          ..lineTo(48, 49)
          ..lineTo(57, 35)
          ..lineTo(78, 30)
          ..moveTo(48, 49)
          ..lineTo(44, 60)
          ..lineTo(54, 69);
        canvas.drawPath(
          split.shift(const Offset(3, 1)),
          line
            ..strokeWidth = 6
            ..color = const Color(0xffeac68e),
        );
        canvas.drawPath(
          split,
          line
            ..strokeWidth = 4.5
            ..color = ink,
        );
      }
    } else if (!tile.numbered) {
      canvas.drawRRect(
        face.deflate(7),
        line
          ..strokeWidth = 2
          ..color = gilt,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CardStock old) => old.tile != tile;
}
