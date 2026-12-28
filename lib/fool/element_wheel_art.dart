import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../artwork.dart';
import 'element_level.dart';

Widget wheelPiece(ElementTile tile, {int facing = 0}) {
  late final icon = boardIcon(tile);
  return switch (tile) {
    ElementTile.shield when facing == 1 => Transform.flip(
      flipX: true,
      child: icon,
    ),
    ElementTile.shield => RotatedBox(quarterTurns: facing + 1, child: icon),
    ElementTile.mirror => Transform.rotate(
      angle: facing * math.pi / 2 - math.pi / 4,
      child: const CustomPaint(painter: _Mirror()),
    ),
    ElementTile.cogwheel => RotatedBox(
      quarterTurns: facing,
      child: CustomPaint(foregroundPainter: const _Opening(), child: icon),
    ),
    _ => throw ArgumentError.value(tile),
  };
}

class _Opening extends CustomPainter {
  const _Opening();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 100);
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
    canvas.drawPath(
      arrow,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 4
        ..color = const Color(0xff892f27),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Opening old) => false;
}

class _Mirror extends CustomPainter {
  const _Mirror();

  static const _ink = Color(0xff4b3029);
  static const _brass = Color(0xffdf9936);

  Paint get _pen => Paint()
    ..color = _ink
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 4;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 100);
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

  @override
  bool shouldRepaint(_Mirror oldDelegate) => false;
}
