part of 'element_page.dart';

class _IronBarrier extends CustomPainter {
  const _IronBarrier(this.tile, {this.links = const [], this.bend = 0});

  factory _IronBarrier.at(
    List<ElementTile> board,
    int cell,
    BoardSize size, {
    double bend = 0,
  }) {
    final x = size.columnOf(cell), y = size.rowOf(cell);
    return _IronBarrier(
      board[cell],
      bend: bend,
      links: [
        for (final direction in const [
          Offset(-1, 0),
          Offset(1, 0),
          Offset(0, -1),
          Offset(0, 1),
        ])
          if (size.cellAt(x + direction.dx.toInt(), y + direction.dy.toInt())
              case final i?)
            if (board[i].isIron) direction,
      ],
    );
  }

  final ElementTile tile;
  final List<Offset> links;
  final double bend;

  @override
  void paint(Canvas canvas, Size size) {
    final warp = tile == ElementTile.warpedIron ? 1.0 : bend;
    canvas.save();
    canvas.scale(size.width, size.height);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 1, 1));

    final paint = Paint();
    const joint = Offset(.5, .63);
    for (final direction in links) {
      final end = joint + direction * .65;
      paint
        ..color = const Color(0xff354247)
        ..strokeWidth = .105;
      canvas.drawLine(joint, end, paint);
      final edge = direction.dx == 0
          ? const Offset(-.016, 0)
          : const Offset(0, -.016);
      paint
        ..color = const Color(0xffa0a6a0)
        ..strokeWidth = .032;
      canvas.drawLine(joint + edge, end + edge, paint);
    }

    canvas.translate(0, .14);
    final topLeft = Offset(.17, .41 - .035 * warp);
    final topRight = Offset(.76, .275 - .025 * warp);
    final lipLeft = Offset(.10, .52 - .035 * warp);
    final lipRight = Offset(.71, .40 - .025 * warp);
    final footLeft = Offset(.11, .69 - .05 * warp);
    final footRight = Offset(.75, .57 - .04 * warp);
    final farCorner = Offset(.875, .425 - .035 * warp);
    final backFold = Offset(.46, .345 + .17 * warp);
    final lipFold = Offset(.41, .46 + .18 * warp);
    final footFold = Offset(.42, .63 + .18 * warp);

    Path face(List<Offset> corners) => Path()..addPolygon(corners, true);
    final body = face([
      topLeft,
      backFold,
      topRight,
      farCorner,
      footRight,
      footFold,
      footLeft,
      lipLeft,
    ]);
    canvas.drawPath(
      body.shift(const Offset(.014, .029)),
      paint..color = const Color(0x50372d27),
    );
    canvas.drawPath(body, paint..color = const Color(0xff4f5c62));
    canvas.drawPath(
      face([topLeft, backFold, lipFold, lipLeft]),
      paint..color = const Color(0xffc0c4bc),
    );
    canvas.drawPath(
      face([backFold, topRight, lipRight, lipFold]),
      paint
        ..color = Color.lerp(
          const Color(0xffb5bcb6),
          const Color(0xff929c9a),
          warp,
        )!,
    );
    canvas.drawPath(
      face([lipFold, lipRight, footRight, footFold]),
      paint
        ..color = Color.lerp(
          const Color(0xff526065),
          const Color(0xff68767a),
          warp,
        )!,
    );
    canvas.drawPath(
      face([topRight, farCorner, footRight, lipRight]),
      paint..color = const Color(0xff39464b),
    );
    paint
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = .023
      ..color = const Color(0xff333c3c);
    canvas.drawPath(body, paint);
    final lip = Path()
      ..moveTo(lipLeft.dx, lipLeft.dy)
      ..lineTo(lipFold.dx, lipFold.dy)
      ..lineTo(lipRight.dx, lipRight.dy);
    canvas.drawPath(
      lip,
      paint
        ..strokeWidth = .02
        ..color = const Color(0xffd6d8c9),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IronBarrier old) =>
      old.tile != tile || old.bend != bend || !listEquals(old.links, links);
}
