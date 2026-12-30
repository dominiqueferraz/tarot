part of 'element_page.dart';

class _PhosphorusGlow extends CustomPainter {
  const _PhosphorusGlow(this.tile);
  final ElementTile tile;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final intensity = (4 - tile.hits) / 3;
    final center = Offset(.5, .44) * side;
    final radius = side * (.13 + .24 * intensity);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [
            const Color(0xfffffce0).withValues(alpha: .34 + .66 * intensity),
            const Color(0xffffbd46).withValues(alpha: .78 * intensity),
            const Color(0x00ffae29),
          ],
          const [0, .44, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_PhosphorusGlow old) => old.tile != tile;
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
