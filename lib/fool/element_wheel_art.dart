import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'element_level.dart';

Widget wheelPiece(ElementTile tile, {int facing = 0}) => RotatedBox(
  quarterTurns: tile == ElementTile.cogwheel ? facing : 0,
  child: CustomPaint(painter: _Clockwork(tile, facing)),
);

class _Clockwork extends CustomPainter {
  const _Clockwork(this.tile, this.facing);

  final int facing;

  final ElementTile tile;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 100);
    switch (tile) {
      case ElementTile.antimony:
        _crystals(canvas);
      case ElementTile.mirror:
        _mirror(canvas);
      case ElementTile.shield:
        _shield(canvas);
      case ElementTile.cogwheel:
        _gear(canvas);
      default:
        throw ArgumentError.value(tile);
    }
    canvas.restore();
  }

  void _crystals(Canvas canvas) {
    final pen = Paint()
      ..color = const Color(0xff282634)
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3.5;
    final fill = Paint();
    void shard(double x, double y, double angle, double width, double length) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      final tip = Offset(-width * .3, -length);
      final left = Offset(-width, 14 - length);
      final right = Offset(width, 12 - length);
      final ridge = Offset(width * .2, 21 - length);
      final foot = Offset(width * .15, -2);
      final shape = Path()
        ..addPolygon([
          tip,
          right,
          Offset(width, -9),
          foot,
          Offset(-width, -6),
          left,
        ], true);
      canvas.drawPath(shape, fill..color = const Color(0xff34394b));
      canvas.drawPath(
        Path()..addPolygon([tip, left, Offset(-width, -6), foot, ridge], true),
        fill..color = const Color(0xff97a4b6),
      );
      canvas.drawPath(
        Path()..addPolygon([tip, left, ridge, right], true),
        fill..color = const Color(0xfff8fcff),
      );
      canvas.drawPath(
        Path()
          ..moveTo(ridge.dx, ridge.dy)
          ..lineTo(foot.dx, foot.dy)
          ..lineTo(-4, -9)
          ..close(),
        fill,
      );
      canvas.drawPath(shape, pen);
      canvas.restore();
    }

    shard(-9, 41, -.52, 13, 62);
    shard(0, 44, -.1, 16, 88);
    shard(9, 42, .55, 12, 60);
    shard(-1, 47, .16, 11, 46);
  }

  static const _ink = Color(0xff4b3029);
  static const _light = Color(0xffffe7a8);
  static const _brass = Color(0xffdf9936);

  Paint get _pen => Paint()
    ..color = _ink
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 4;

  void _mirror(Canvas canvas) {
    canvas.save();
    canvas.rotate(facing * math.pi / 2 - math.pi / 4);
    final rim = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-48, -14, 96, 28),
      const Radius.circular(6),
    );
    final paint = Paint()..color = _ink;
    canvas.drawRRect(rim, paint);
    canvas.drawRRect(rim, _pen);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-46, 4, 92, 9),
        const Radius.circular(4),
      ),
      paint..color = _brass,
    );
    for (final x in [-37.0, 37.0]) {
      canvas.drawCircle(Offset(x, 8), 3, paint..color = _ink);
    }
    canvas.clipRRect(rim);
    canvas.drawRect(
      const Rect.fromLTWH(-48, -14, 96, 14),
      paint..color = const Color(0xff39b7cf),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-48, -14, 96, 4),
      paint..color = const Color(0xffcaffff),
    );
    paint
      ..color = const Color(0xfff1ffff)
      ..strokeWidth = 5;
    for (final x in [-30.0, -21.0, 20.0]) {
      canvas.drawLine(Offset(x, 0), Offset(x + 10, -14), paint);
    }
    canvas.restore();
  }

  void _shield(Canvas canvas) {
    canvas.save();
    if (facing == 1) {
      canvas.scale(-1, 1);
    } else {
      canvas.rotate((facing + 1) * math.pi / 2);
    }
    canvas.rotate(.14);
    final strap = Path()
      ..moveTo(-8, -12)
      ..cubicTo(-39, -12, -39, 21, -8, 21);
    canvas.drawPath(strap, _pen..strokeWidth = 13);
    canvas.drawPath(
      strap,
      _pen
        ..strokeWidth = 6
        ..color = const Color(0xffc47b48),
    );
    canvas.translate(9, -1);
    canvas.scale(.85, 1.05);
    final body = Path()
      ..moveTo(0, -38)
      ..quadraticBezierTo(17, -27, 36, -29)
      ..lineTo(35, -5)
      ..cubicTo(34, 16, 21, 30, 0, 40)
      ..cubicTo(-21, 30, -34, 16, -35, -5)
      ..lineTo(-36, -29)
      ..quadraticBezierTo(-17, -27, 0, -38)
      ..close();
    final fill = Paint();
    canvas.drawPath(body, fill..color = _brass);
    canvas.drawPath(body, _pen);
    canvas.scale(.75);
    canvas.drawPath(body, fill..color = const Color(0xff225963));
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(
      const Rect.fromLTRB(-38, -40, 0, -3),
      fill..color = const Color(0xfffff4d9),
    );
    canvas.drawRect(const Rect.fromLTRB(0, -3, 38, 41), fill);
    canvas.restore();
    canvas.drawPath(body, _pen..strokeWidth = 3);
    canvas.restore();
  }

  void _gear(Canvas canvas) {
    final pen = _pen;
    final fill = Paint();
    Offset point(double step, double radius) =>
        Offset.fromDirection(math.pi * (step / 4 - .5), radius);
    final rim = Path()..moveTo(16, -29);
    for (var tooth = 1; tooth < 8; tooth++) {
      for (final (offset, radius) in const [
        (-.30, 34.0),
        (-.20, 46.0),
        (.20, 46.0),
        (.30, 34.0),
      ]) {
        final p = point(tooth + offset, radius);
        rim.lineTo(p.dx, p.dy);
      }
    }
    rim
      ..lineTo(-16, -29)
      ..lineTo(-11, -16)
      ..lineTo(11, -16)
      ..close();
    canvas.drawPath(rim, fill..color = _brass);
    canvas.drawPath(rim, pen);
    canvas.drawCircle(Offset.zero, 22, fill..color = _light);
    canvas.drawCircle(Offset.zero, 22, pen);
    canvas.drawCircle(Offset.zero, 10, fill..color = _ink);
    _opening(canvas);
  }

  void _opening(Canvas canvas) {
    final arrow = Path()
      ..moveTo(-7, -46)
      ..lineTo(7, -46)
      ..lineTo(7, -28)
      ..lineTo(16, -28)
      ..lineTo(0, -10)
      ..lineTo(-16, -28)
      ..lineTo(-7, -28)
      ..close();
    canvas.drawPath(arrow, Paint()..color = const Color(0xfffff8eb));
    canvas.drawPath(arrow, _pen..color = const Color(0xff892f27));
  }

  @override
  bool shouldRepaint(_Clockwork old) =>
      old.tile != tile || old.facing != facing;
}
