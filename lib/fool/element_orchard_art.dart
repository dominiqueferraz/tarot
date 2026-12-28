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

enum _Fastening { roots, press }

class _OrchardFastening extends CustomPainter {
  const _OrchardFastening(this.kind);
  final _Fastening kind;

  static _OrchardFastening? forCell(
    int cell,
    Set<int> roots,
    Set<int> presses,
  ) {
    if (roots.contains(cell)) return const _OrchardFastening(_Fastening.roots);
    if (presses.contains(cell)) {
      return const _OrchardFastening(_Fastening.press);
    }
    return null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width, size.height);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (kind == _Fastening.roots) {
      final roots = Path()
        ..moveTo(.40, .67)
        ..quadraticBezierTo(.44, .77, .51, .80)
        ..quadraticBezierTo(.43, .85, .28, .89)
        ..lineTo(.17, .87)
        ..moveTo(.40, .85)
        ..lineTo(.36, .93)
        ..moveTo(.50, .80)
        ..quadraticBezierTo(.63, .84, .74, .91)
        ..lineTo(.84, .89)
        ..moveTo(.68, .87)
        ..lineTo(.68, .94)
        ..moveTo(.50, .80)
        ..lineTo(.51, .93);
      canvas.drawPath(
        roots,
        pen
          ..color = const Color(0xfff5e5c3)
          ..strokeWidth = .068,
      );
      canvas.drawPath(
        roots,
        pen
          ..color = const Color(0xff704628)
          ..strokeWidth = .035,
      );
    } else {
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
  }

  @override
  bool shouldRepaint(_OrchardFastening old) => old.kind != kind;
}

class _OrchardFence extends CustomPainter {
  _OrchardFence(
    this.grid,
    Set<Fence> rails,
    this.pitch,
    List<ElementTile> tiles, {
    this.origin = Offset.zero,
  }) : rails = Set.of(rails),
       gaps = {
         for (final (i, tile) in tiles.indexed)
           if (tile == ElementTile.water) i,
       };

  final BoardSize grid;
  final Set<Fence> rails;
  final Set<int> gaps;
  final double pitch;
  final Offset origin;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(pitch);
    const bark = Color(0xff613e29);
    const willow = Color(0xffbe824e);
    const hazel = Color(0xff9d603c);
    const glint = Color(0xffffd59c);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void weave(Path strand, Color wood) {
      for (final (width, color) in [
        (.054, bark),
        (.035, wood),
        (.011, glint),
      ]) {
        canvas.drawPath(
          strand,
          brush
            ..color = color
            ..strokeWidth = width,
        );
      }
    }

    final over = Path()
      ..moveTo(0, -.032)
      ..cubicTo(.21, -.063, .28, .051, .5, .04);
    final under = Path()
      ..moveTo(0, .032)
      ..cubicTo(.18, .056, .32, -.051, .5, -.04);
    final stake = Path()
      ..moveTo(.494, -.078)
      ..lineTo(.506, .078);
    final posts = <Offset, Offset?>{};
    void connect(Offset post, Offset outward) {
      posts[post] = posts.containsKey(post) ? null : outward;
    }

    for (final (a, b) in rails) {
      final start = Offset(
        grid.columnOf(b).toDouble(),
        grid.rowOf(b).toDouble(),
      );
      final vertical = grid.rowOf(a) == grid.rowOf(b);
      final along = vertical ? const Offset(0, 1) : const Offset(1, 0);
      connect(start, -along);
      connect(start + along, along);
      canvas.save();
      canvas.translate(start.dx, start.dy);
      if (vertical) canvas.rotate(math.pi / 2);
      weave(stake, hazel);
      weave(under, hazel);
      weave(over, willow);
      canvas.translate(1, 0);
      canvas.scale(-1, 1);
      weave(over, willow);
      weave(under, hazel);
      canvas.restore();
    }
    brush.style = PaintingStyle.fill;
    for (final entry in posts.entries) {
      final post = entry.key;
      final outward = entry.value;
      if (outward != null && _canReach(post, outward)) {
        canvas.save();
        canvas.translate(post.dx, post.dy);
        canvas.rotate(outward.direction);
        _looseEnd(canvas, bark, willow, hazel, glint);
        canvas.restore();
        continue;
      }
      canvas.drawCircle(post, .072, brush..color = bark);
      canvas.drawCircle(post, .055, brush..color = willow);
      canvas.drawCircle(
        post + const Offset(-.006, -.009),
        .042,
        brush..color = glint,
      );
      canvas.drawCircle(post, .023, brush..color = hazel);
    }
    canvas.restore();
  }

  bool _canReach(Offset post, Offset outward) {
    final middle = post + outward * .5;
    final side = Offset(-outward.dy, outward.dx) * .5;
    bool open(Offset cell) {
      final index = grid.cellAt(cell.dx.floor(), cell.dy.floor());
      return index != null && !gaps.contains(index);
    }

    return open(middle + side) && open(middle - side);
  }

  void _looseEnd(
    Canvas canvas,
    Color bark,
    Color willow,
    Color hazel,
    Color glint,
  ) {
    final brush = Paint();
    final tip = Path()
      ..moveTo(-.026, -.06)
      ..cubicTo(.14, -.08, .20, .105, .395, .075)
      ..cubicTo(.215, .17, .125, -.02, -.026, -.004)
      ..close();
    final grain = Path()
      ..moveTo(0, -.032)
      ..cubicTo(.135, -.042, .205, .105, .337, .087)
      ..cubicTo(.20, .13, .12, -.022, 0, -.016)
      ..close();
    void splint(Color wood) {
      canvas.drawPath(tip, brush..color = bark);
      canvas.save();
      canvas.translate(0, -.009);
      canvas.scale(.86, .72);
      canvas.drawPath(tip, brush..color = wood);
      canvas.drawPath(grain, brush..color = glint);
      canvas.restore();
    }

    canvas.save();
    canvas.scale(.72, -1.15);
    splint(hazel);
    canvas.restore();
    splint(willow);
  }

  @override
  bool shouldRepaint(_OrchardFence old) =>
      old.pitch != pitch ||
      old.grid != grid ||
      old.origin != origin ||
      !setEquals(old.rails, rails) ||
      !setEquals(old.gaps, gaps);
}

const _coveredOpacity = .60;
