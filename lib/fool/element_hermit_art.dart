part of 'element_page.dart';

class _PhosphorusMark extends CustomPainter {
  const _PhosphorusMark(this.tile);
  final ElementTile tile;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.shortestSide / 100);
    final (face, light, shadow) = switch (tile) {
      ElementTile.phosphorus => (0xfffffbea, 0xffffffff, 0xffbbcb9f),
      ElementTile.phosphorusRed => (0xffdb543b, 0xffffaf79, 0xff962f32),
      ElementTile.phosphorusViolet => (0xff9672c9, 0xffdab5ff, 0xff5f4288),
      _ => (0xff272938, 0xff777a99, 0xff161521),
    };
    final fill = Paint();
    final stroke = Paint()
      ..color = const Color(0xff44333a)
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    const tip = Offset(37, 9),
        shoulder = Offset(63, 33),
        base = Offset(44, 92),
        rim = Offset(12, 77);
    final crystal = Path()
      ..addPolygon([
        tip,
        shoulder,
        const Offset(72, 74),
        base,
        rim,
        const Offset(9, 38),
      ], true);
    canvas.drawPath(crystal, fill..color = Color(face));
    canvas.drawPath(
      Path()..addPolygon([
        tip,
        const Offset(9, 38),
        rim,
        const Offset(24, 69),
        const Offset(22, 39),
      ], true),
      fill..color = Color(light),
    );
    canvas.drawPath(
      Path()..addPolygon([
        tip,
        shoulder,
        const Offset(72, 74),
        base,
        const Offset(53, 70),
        const Offset(46, 41),
      ], true),
      fill..color = Color(shadow),
    );
    canvas.drawPath(crystal, stroke);
    canvas.drawPath(
      Path()
        ..moveTo(10, 38)
        ..lineTo(46, 41)
        ..lineTo(63, 33)
        ..moveTo(46, 41)
        ..lineTo(53, 70)
        ..lineTo(44, 92)
        ..moveTo(53, 70)
        ..lineTo(24, 69)
        ..lineTo(12, 77),
      stroke..strokeWidth = 2,
    );
    final shard = Path()
      ..addPolygon(const [
        Offset(47, 91),
        Offset(63, 55),
        Offset(88, 42),
        Offset(88, 68),
        Offset(72, 86),
      ], true);
    canvas.drawPath(shard, fill..color = Color(light));
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(47, 91),
        Offset(76, 62),
        Offset(88, 42),
        Offset(88, 68),
        Offset(72, 86),
      ], true),
      fill..color = Color(shadow),
    );
    canvas.drawPath(shard, stroke..strokeWidth = 3.5);
    for (var i = 0; i < tile.hits; i++) {
      canvas.drawCircle(
        Offset(30 + (i % 2) * 10, 51 + (i ~/ 2) * 10),
        3.7,
        fill
          ..color = tile == ElementTile.phosphorus
              ? const Color(0xff56623c)
              : const Color(0xfffff6d0),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PhosphorusMark old) => old.tile != tile;
}

void _drawMoth(Canvas canvas, {bool folded = false}) {
  final pen = Paint()
    ..color = const Color(0xff153c4e)
    ..strokeWidth = 3.5
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final paint = Paint();
  for (final sign in [-1.0, 1.0]) {
    canvas.save();
    canvas.scale(sign * (folded ? .58 : 1), 1);
    final tail = Path()
      ..moveTo(1, -8)
      ..cubicTo(29, -30, 45, 17, 25, 21)
      ..cubicTo(21, 34, 32, 35, 27, 45)
      ..cubicTo(20, 40, 11, 30, 10, 20)
      ..quadraticBezierTo(2, 16, 1, -8);
    canvas.drawPath(tail, paint..color = const Color(0xffa5ccab));
    canvas.drawPath(tail, pen);
    final wing = Path()
      ..moveTo(0, -10)
      ..cubicTo(10, -24, 34, -38, 48, -31)
      ..quadraticBezierTo(46, -11, 37, 4)
      ..cubicTo(28, 14, 16, -1, 3, 0)
      ..close();
    canvas.drawPath(wing, paint..color = const Color(0xffe2f0c1));
    canvas.drawPath(wing, pen);
    canvas.drawPath(
      Path()
        ..moveTo(7, -9)
        ..quadraticBezierTo(23, -24, 44, -26),
      pen..color = const Color(0xff478582),
    );
    pen.color = const Color(0xff153c4e);
    for (final dot in [const Offset(27, -10), const Offset(19, 12)]) {
      canvas.drawCircle(dot, 5.3, paint..color = pen.color);
      canvas.drawCircle(dot, 2.6, paint..color = const Color(0xffffda80));
    }
    canvas.drawPath(
      Path()
        ..moveTo(1, -13)
        ..quadraticBezierTo(3, -28, 14, -34),
      pen,
    );
    canvas.restore();
  }
  final body = Path()
    ..moveTo(0, 24)
    ..cubicTo(-9, 9, -8, -18, 0, -18)
    ..cubicTo(8, -18, 9, 9, 0, 24);
  canvas.drawPath(body, paint..color = const Color(0xffffdf96));
  canvas.drawPath(body, pen);
  canvas.drawCircle(const Offset(0, -15), 5.5, paint..color = pen.color);
}

void _drawLamp(Canvas canvas) {
  final paint = Paint();
  final line = Paint()
    ..color = const Color(0xff573c40)
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 4;
  canvas.drawCircle(
    const Offset(0, -7),
    42,
    paint
      ..shader = const RadialGradient(
        colors: [Color(0xffffda60), Color(0x00ffe68c)],
      ).createShader(const Rect.fromLTWH(-42, -49, 84, 84)),
  );
  paint.shader = null;
  final handle = Path()
    ..moveTo(24, 6)
    ..cubicTo(47, -13, 55, 21, 23, 26);
  canvas.drawPath(handle, line..strokeWidth = 7);
  final flame = Path()
    ..moveTo(-17, 6)
    ..cubicTo(-30, -16, -7, -25, -9, -44)
    ..cubicTo(19, -21, 12, 0, 1, 8);
  canvas.drawPath(flame, paint..color = const Color(0xffffb446));
  canvas.drawPath(flame, line..strokeWidth = 3);
  canvas.drawOval(
    const Rect.fromLTWH(-14, -19, 10, 26),
    paint..color = const Color(0xfffff6bb),
  );
  final bowl = Path()
    ..moveTo(-43, 4)
    ..lineTo(33, 4)
    ..quadraticBezierTo(26, 31, 6, 33)
    ..lineTo(16, 41)
    ..lineTo(-24, 41)
    ..lineTo(-14, 33)
    ..quadraticBezierTo(-36, 31, -43, 4)
    ..close();
  canvas.drawPath(bowl, paint..color = const Color(0xffd99d50));
  canvas.drawPath(bowl, line..strokeWidth = 4);
  canvas.drawPath(
    Path()
      ..moveTo(-39, 12)
      ..lineTo(30, 12)
      ..moveTo(-14, 33)
      ..lineTo(6, 33),
    line,
  );
}
