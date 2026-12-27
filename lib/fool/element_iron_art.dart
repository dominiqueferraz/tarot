part of 'element_page.dart';

Widget _ironSection(
  BuildContext context,
  List<ElementTile> board,
  int cell,
  BoardSize size, {
  Key? key,
  double bend = 0,
}) {
  final tile = board[cell];
  final beam = _materialFace(tile);
  return CustomPaint(
    key: key,
    painter: _IronLinks.at(board, cell, size),
    foregroundPainter: _ElementSign.forTile(context, tile),
    child: bend == 0 || tile == ElementTile.warpedIron
        ? beam
        : Stack(
            fit: StackFit.expand,
            children: [
              Opacity(opacity: 1 - bend, child: beam),
              Opacity(
                opacity: bend,
                child: _materialFace(ElementTile.warpedIron),
              ),
            ],
          ),
  );
}

class _IronLinks extends CustomPainter {
  const _IronLinks(this.links);
  final List<Offset> links;

  factory _IronLinks.at(List<ElementTile> board, int cell, BoardSize size) {
    final x = size.columnOf(cell), y = size.rowOf(cell);
    return _IronLinks([
      for (final direction in const [
        Offset(-1, 0),
        Offset(1, 0),
        Offset(0, -1),
        Offset(0, 1),
      ])
        if (size.cellAt(x + direction.dx.toInt(), y + direction.dy.toInt())
            case final i?)
          if (board[i].isIron) direction,
    ]);
  }

  @override
  void paint(Canvas canvas, Size size) {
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

    canvas.restore();
  }

  @override
  bool shouldRepaint(_IronLinks old) => !listEquals(old.links, links);
}
