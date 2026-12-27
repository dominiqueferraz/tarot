part of 'element_page.dart';

class _OrchardMark extends CustomPainter {
  const _OrchardMark(this.tile);

  final ElementTile tile;
  static const outline = Color(0xff543728);
  static const copper = Color(0xffbf724b);
  static const glint = Color(0xffffd29a);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide);
    if (tile.isCopper) {
      canvas.translate(-.055, .105);
      canvas.scale(.84);
    }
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

    switch (tile) {
      case ElementTile.copperOre:
        fill(
          Path()
            ..moveTo(-.41, .14)
            ..lineTo(-.32, -.16)
            ..lineTo(-.13, -.32)
            ..lineTo(.03, -.25)
            ..lineTo(.19, -.31)
            ..lineTo(.37, -.10)
            ..lineTo(.43, .14)
            ..lineTo(.22, .32)
            ..lineTo(-.18, .31)
            ..close(),
          const Color(0xff926846),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-.33, .10)
            ..lineTo(-.12, -.10)
            ..lineTo(.02, -.02)
            ..lineTo(.20, -.21)
            ..moveTo(-.11, -.10)
            ..lineTo(-.01, .20),
          pen
            ..color = glint
            ..strokeWidth = .065,
        );
      case ElementTile.moltenCopper:
        fill(
          Path()
            ..moveTo(-.46, .17)
            ..quadraticBezierTo(-.48, .02, -.27, -.03)
            ..quadraticBezierTo(-.27, -.16, -.08, -.16)
            ..cubicTo(.04, -.17, .08, -.03, .20, -.06)
            ..cubicTo(.42, -.09, .51, .09, .39, .22)
            ..cubicTo(.24, .32, .08, .25, -.02, .30)
            ..quadraticBezierTo(-.37, .37, -.46, .17)
            ..close(),
          const Color(0xffe78d44),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-.30, .11)
            ..quadraticBezierTo(-.17, .02, -.04, .06)
            ..moveTo(.18, .14)
            ..lineTo(.28, .12),
          pen
            ..color = const Color(0xffffe0a0)
            ..strokeWidth = .05,
        );
      case ElementTile.copperIngot:
        fill(
          Path()
            ..moveTo(-.41, .20)
            ..lineTo(-.32, -.11)
            ..lineTo(-.09, -.27)
            ..lineTo(.35, -.22)
            ..lineTo(.43, .06)
            ..lineTo(.17, .25)
            ..close(),
          copper,
        );
        fill(
          Path()
            ..moveTo(-.32, -.11)
            ..lineTo(-.09, -.27)
            ..lineTo(.35, -.22)
            ..lineTo(.13, -.06)
            ..close(),
          glint,
        );
        canvas.drawLine(const Offset(.13, -.06), const Offset(.17, .25), pen);
      case ElementTile.empress:
        fill(
          Path()
            ..moveTo(-.05, -.24)
            ..cubicTo(.12, -.30, .15, -.12, .21, -.03)
            ..cubicTo(.29, .08, .40, .19, .30, .34)
            ..cubicTo(.20, .50, -.15, .50, -.30, .35)
            ..cubicTo(-.43, .21, -.31, .04, -.22, -.06)
            ..cubicTo(-.14, -.15, -.15, -.22, -.05, -.24)
            ..close(),
          const Color(0xffe3ad43),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-.19, .17)
            ..quadraticBezierTo(-.22, .23, -.16, .28),
          pen
            ..color = const Color(0xffffdc85)
            ..strokeWidth = .055,
        );
        pen
          ..color = outline
          ..strokeWidth = .043;
        canvas.drawPath(
          Path()
            ..moveTo(-.015, -.21)
            ..quadraticBezierTo(-.02, -.36, .09, -.47),
          pen,
        );
        fill(
          Path()
            ..moveTo(.025, -.32)
            ..quadraticBezierTo(.10, -.52, .38, -.43)
            ..quadraticBezierTo(.28, -.20, .025, -.32)
            ..close(),
          const Color(0xff628453),
        );
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(_OrchardMark old) => old.tile != tile;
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

class _OrchardVine extends CustomPainter {
  static const cardOpacity = .60;

  _OrchardVine(this.grid, Set<int> cells, this.pitch) : cells = Set.of(cells);

  final BoardSize grid;
  final Set<int> cells;
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    const bark = Color(0xff273d29);
    const sap = Color(0xff85a444);
    const sun = Color(0xffe4d879);
    final brush = Paint();
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    void stem(Path path, double width) {
      canvas.drawPath(
        path.shift(const Offset(.014, .024)),
        pen
          ..strokeWidth = width + .023
          ..color = const Color(0x5323180b),
      );
      canvas.drawPath(
        path,
        pen
          ..strokeWidth = width + .018
          ..color = bark,
      );
      canvas.drawPath(
        path,
        pen
          ..strokeWidth = width
          ..color = sap,
      );
      canvas.drawPath(
        path.shift(const Offset(-.005, -.008)),
        pen
          ..strokeWidth = width * .32
          ..color = sun,
      );
    }

    void leaf(double x, double y, double angle, double length) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.scale(length);
      final blade = Path()
        ..cubicTo(.12, -.47, .6, -.34, 1, -.13)
        ..cubicTo(.69, .05, .38, .53, 0, 0);
      canvas.drawPath(blade, brush..color = const Color(0xff527b37));
      canvas.drawPath(
        Path()
          ..cubicTo(.12, -.47, .6, -.34, 1, -.13)
          ..quadraticBezierTo(.45, -.13, 0, 0),
        brush..color = const Color(0xffb2c858),
      );
      canvas.drawPath(
        blade,
        pen
          ..color = bark
          ..strokeWidth = .078,
      );
      canvas.drawPath(
        Path()
          ..moveTo(.04, 0)
          ..quadraticBezierTo(.36, -.12, .8, -.13),
        pen
          ..color = const Color(0xffd9db85)
          ..strokeWidth = .055,
      );
      canvas.restore();
    }

    canvas.save();
    canvas.scale(pitch);
    Offset center(int i) => Offset(grid.columnOf(i) + .5, grid.rowOf(i) + .5);
    for (final cell in cells) {
      final c = center(cell);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      for (final next in grid.neighbours(cell)) {
        if (next <= cell || !cells.contains(next)) continue;
        canvas.save();
        if (grid.columnOf(next) == grid.columnOf(cell)) {
          canvas.rotate(math.pi / 2);
        }
        stem(
          Path()
            ..moveTo(.22, -.08)
            ..cubicTo(.41, -.25, .61, .22, .78, .08),
          .04,
        );
        leaf(.53, .024, -.87, .24);
        canvas.restore();
      }
      canvas.restore();
    }
    for (final cell in cells) {
      final c = center(cell);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      if ((grid.columnOf(cell) + grid.rowOf(cell)).isOdd) canvas.scale(-1, 1);
      stem(
        Path()
          ..moveTo(-.45, .40)
          ..cubicTo(-.20, .33, -.36, .01, -.14, -.10)
          ..cubicTo(.07, -.21, .28, -.09, .43, -.43),
        .042,
      );
      stem(
        Path()
          ..moveTo(-.35, .31)
          ..cubicTo(-.18, .08, .08, .24, .20, .02)
          ..cubicTo(.30, -.16, .21, -.28, .36, -.35),
        .025,
      );
      stem(
        Path()
          ..moveTo(.28, -.22)
          ..cubicTo(.51, -.27, .49, .01, .37, -.02)
          ..quadraticBezierTo(.30, -.04, .37, -.1),
        .013,
      );
      stem(
        Path()
          ..moveTo(-.28, .16)
          ..cubicTo(-.47, .20, -.48, -.03, -.37, -.04)
          ..quadraticBezierTo(-.29, -.04, -.33, .03),
        .013,
      );
      leaf(-.29, .18, 2.80, .18);
      leaf(-.21, -.04, -2.05, .265);
      leaf(-.13, -.1, -1.33, .18);
      leaf(.06, .13, 1.84, .23);
      leaf(.18, .06, .74, .255);
      leaf(.28, -.21, -2.29, .26);
      leaf(.32, -.29, -.41, .17);
      leaf(-.32, .27, .68, .235);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrchardVine old) =>
      grid != old.grid || pitch != old.pitch || !setEquals(cells, old.cells);
}
