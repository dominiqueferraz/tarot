import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../artwork.dart';
import 'element_level.dart';

Widget wheelPiece(ElementTile tile, {int facing = 0}) {
  final icon = boardIcon(tile);
  return switch (tile) {
    ElementTile.shield when facing == 1 => Transform.flip(
      flipX: true,
      child: icon,
    ),
    ElementTile.shield => RotatedBox(quarterTurns: facing + 1, child: icon),
    ElementTile.mirror => Transform.rotate(
      angle: facing * math.pi / 2 - math.pi / 4,
      child: icon,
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
