part of 'element_page.dart';

class _FenceGoal extends CustomPainter {
  const _FenceGoal();

  @override
  void paint(Canvas canvas, Size size) {
    const outline = Color(0xff543728);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide);
    final brush = Paint();
    final pen = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = .036
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void fill(Path shape, Color colour) {
      canvas.drawPath(shape, brush..color = colour);
      canvas.drawPath(shape, pen);
    }

    for (final x in [-.32, .32]) {
      fill(
        Path()
          ..moveTo(x - .08, .37)
          ..lineTo(x - .08, -.28)
          ..lineTo(x, -.39)
          ..lineTo(x + .08, -.28)
          ..lineTo(x + .08, .37)
          ..close(),
        const Color(0xff9d603c),
      );
    }
    for (final y in [-.13, .13]) {
      fill(
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(0, y), width: .96, height: .15),
            const Radius.circular(.038),
          ),
        ),
        const Color(0xffce9259),
      );
      for (final x in [-.32, .32]) {
        canvas.drawCircle(Offset(x, y), .035, brush..color = outline);
      }
    }
  }

  @override
  bool shouldRepaint(_FenceGoal oldDelegate) => false;
}

class _PressJaws extends CustomPainter {
  const _PressJaws();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width, size.height);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final y in [.20, .80]) {
      for (final x in [.21, .79]) {
        final jaw = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: .19, height: .095),
          const Radius.circular(.025),
        );
        canvas.drawRRect(jaw, Paint()..color = const Color(0xffc7965e));
        canvas.drawRRect(
          jaw,
          pen
            ..color = const Color(0xff66462b)
            ..strokeWidth = .025,
        );
        canvas.drawCircle(
          Offset(x, y),
          .021,
          Paint()..color = const Color(0xff58423c),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PressJaws old) => false;
}

const _coveredOpacity = .40;
