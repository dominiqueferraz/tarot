part of 'element_page.dart';

class _BoardMarks extends StatelessWidget {
  final Artwork artwork;
  const _BoardMarks(
    this.artwork,
    this.deal,
    this.pitch,
    this.pollinators,
    this.flowers,
  );
  final Set<int> pollinators, flowers;
  final ElementDeal deal;
  final double pitch;

  @override
  Widget build(BuildContext context) {
    Offset at(int i) =>
        Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) * pitch;
    final tied = deal.knots;
    return Stack(
      children: [
        for (final i in deal.gilded)
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: at(i),
              width: pitch * .94,
              height: pitch * .94,
            ),
            child: const CustomPaint(painter: _GildedRim()),
          ),
        for (final i in deal.shutters)
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: at(i),
              width: pitch * .67,
              height: pitch * .67,
            ),
            child: CustomPaint(
              painter: _Shutter(deal.openShutters.contains(i)),
            ),
          ),
        for (final i in flowers)
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: at(i),
              width: pitch * .62,
              height: pitch * .62,
            ),
            child: pollinators.contains(i)
                ? TweenAnimationBuilder<double>(
                    key: ValueKey((deal.moves, i)),
                    duration: const Duration(milliseconds: 850),
                    tween: Tween(begin: 0, end: 1),
                    builder: (_, value, _) => CustomPaint(
                      painter: _Emblem(ElementTile.flower, value),
                    ),
                  )
                : _markGlyph(ElementTile.flower),
          ),
        if (deal.level.knots.isNotEmpty || tied.isNotEmpty)
          Positioned.fill(
            key: const ValueKey(Art.connectedKnot),
            child: ConnectedLayer(
              artwork,
              Art.connectedKnot,
              deal.size,
              tied,
              pitch,
              loose: deal.looseKnots,
            ),
          ),
      ],
    );
  }
}

class _GildedRim extends CustomPainter {
  const _GildedRim();
  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width;
    final rect = (Offset.zero & size).deflate(unit * .032);
    final rim = RRect.fromRectAndRadius(rect, Radius.circular(unit * .14));
    final pen = Paint()..style = PaintingStyle.stroke;
    canvas.drawRRect(
      rim,
      pen
        ..strokeWidth = unit * .062
        ..color = const Color(0xff985719),
    );
    canvas.drawRRect(
      rim,
      pen
        ..strokeWidth = unit * .043
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xffffef90),
            Color(0xffef9b12),
            Color(0xfffff8bb),
            Color(0xffffc12b),
            Color(0xffd5850a),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GildedRim oldDelegate) => false;
}

Widget _markGlyph(ElementTile tile) => switch (tile) {
  ElementTile.canal => const CustomPaint(
    painter: _CanalIcon(),
    size: Size.infinite,
  ),
  ElementTile.shutter => const CustomPaint(
    painter: _Shutter(false),
    size: Size.infinite,
  ),
  ElementTile.knot || ElementTile.flower => CustomPaint(
    painter: _Emblem(tile),
    size: Size.infinite,
  ),
  _ => boardIcon(tile),
};

class _Shutter extends CustomPainter {
  const _Shutter(this.parted);
  final bool parted;

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.shortestSide / 100);
    final paint = Paint();
    const outline = Color(0xff85402b);
    const wood = Color(0xffd48752);
    const edge = Color(0xffffce89);
    final inset = parted ? 17.0 : 0.0;
    final width = 41 - inset;
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.scale(sign, 1);
      c.translate(inset, 0);
      final frame = RRect.fromRectAndRadius(
        Rect.fromLTRB(0, -42, width, 42),
        const Radius.circular(2),
      );
      c.drawRRect(frame, paint..color = wood);
      c.drawRRect(
        frame,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..color = outline,
      );
      c.drawLine(
        const Offset(2, -39),
        Offset(width - 2, -39),
        paint
          ..color = edge
          ..strokeWidth = 2,
      );
      final paper = Rect.fromLTRB(6, -34, width - 6, 31);
      paint
        ..style = PaintingStyle.fill
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xfffff6d7), Color(0xffffe5b8), Color(0xffe4c498)],
        ).createShader(paper);
      c.drawRect(paper, paint);
      paint
        ..shader = null
        ..style = PaintingStyle.stroke
        ..color = outline
        ..strokeWidth = 2;
      c.drawRect(paper, paint);
      if (!parted) c.drawLine(paper.topCenter, paper.bottomCenter, paint);
      for (int row = 1; row < 4; row++) {
        final y = paper.top + paper.height * row / 4;
        c.drawLine(Offset(paper.left, y), Offset(paper.right, y), paint);
        c.drawLine(
          Offset(paper.left + 1, y - 1.9),
          Offset(paper.right - 1, y - 1.9),
          paint
            ..color = wood
            ..strokeWidth = 1.6,
        );
        paint
          ..color = outline
          ..strokeWidth = 2;
      }
      final pull = RRect.fromRectAndRadius(
        const Rect.fromLTWH(.7, -7, 7, 15),
        const Radius.circular(3),
      );
      c.drawRRect(
        pull,
        paint
          ..style = PaintingStyle.fill
          ..color = outline,
      );
      c.drawRRect(pull.deflate(2), paint..color = const Color(0xffffc360));
      c.drawLine(
        Offset(3, 35),
        Offset(width - 3, 35),
        paint
          ..color = edge
          ..strokeWidth = 2,
      );
      c.restore();
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Shutter old) => old.parted != parted;
}

void _paintRope(Canvas c, Path path, double unit, {bool crossing = false}) {
  final brush = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = crossing ? StrokeCap.butt : StrokeCap.round;
  for (final (width, dy, color) in const [
    (17.0, 0.0, Color(0xff86412c)),
    (11.8, 0.0, Color(0xffd9814e)),
    (9.0, -1.3, Color(0xffffbd70)),
    (3.2, -3.5, Color(0xffffe1a5)),
  ]) {
    c.drawPath(
      path.shift(Offset(0, dy * unit)),
      brush
        ..color = color
        ..strokeWidth = width * unit,
    );
  }
}

class _Emblem extends CustomPainter {
  const _Emblem(this.tile, [this.phase = 0]);
  final double phase;
  final ElementTile tile;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.shortestSide / 100);
    final pen = Paint()
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    void shape(Path p, Color color, double weight) {
      final rect = p.getBounds();
      pen.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(color, const Color(0xfffff4cc), .58)!,
          color,
          Color.lerp(color, const Color(0xffb34b32), .30)!,
        ],
        stops: const [0, .55, 1],
      ).createShader(rect);
      c.drawPath(p, pen..style = PaintingStyle.fill);
      pen.shader = null;
      c.drawPath(
        p,
        pen
          ..style = PaintingStyle.stroke
          ..color = const Color(0xff93432d)
          ..strokeWidth = weight,
      );
    }

    if (tile == ElementTile.flower) {
      final openness = math.sin(math.pi * phase);
      c.translate(0, 4);
      for (final side in [-1, 1]) {
        c.save();
        c.scale(side.toDouble(), 1);
        shape(
          Path()
            ..moveTo(-2, 28)
            ..cubicTo(15, 8, 26, 24, 46, 14)
            ..cubicTo(39, 37, 18, 47, -2, 28)
            ..close(),
          const Color(0xff77aa96),
          3,
        );
        c.drawLine(
          const Offset(6, 26),
          const Offset(33, 26),
          pen..strokeWidth = 2,
        );
        c.restore();
      }
      shape(
        Path()
          ..moveTo(0, 20)
          ..cubicTo(-34, -1, -17, -41, 0, -50)
          ..cubicTo(18, -42, 34, -2, 0, 20)
          ..close(),
        const Color(0xffdf624c),
        3,
      );
      for (final side in [-1, 1]) {
        c.save();
        c.scale(side.toDouble(), 1);
        c.rotate(openness * .56);
        shape(
          Path()
            ..moveTo(0, 21)
            ..cubicTo(-3, -23, 19, -27, 35, -37)
            ..cubicTo(46, -14, 31, 12, 0, 21)
            ..close(),
          const Color(0xffff9678),
          3,
        );
        c.restore();
      }
      for (int i = -1; i <= 1; i++) {
        final tip = Offset(
          i * (10 + 6 * openness),
          -28 - 13 * openness + i.abs() * 5,
        );
        c.drawLine(
          Offset.zero,
          tip,
          pen
            ..color = const Color(0xff81452a)
            ..strokeWidth = 2.4,
        );
        shape(
          Path()..addOval(Rect.fromCircle(center: tip, radius: 4.5)),
          const Color(0xffffcf58),
          2,
        );
      }
      for (final side in [-1, 1]) {
        c.save();
        c.scale(side.toDouble(), 1);
        c.rotate(openness * .42);
        shape(
          Path()
            ..moveTo(-7, 21)
            ..cubicTo(8, -10, 20, -6, 45, -15)
            ..cubicTo(44, 7, 30, 32, -7, 21)
            ..close(),
          const Color(0xfff5705e),
          3,
        );
        c.drawPath(
          Path()
            ..moveTo(16, 15)
            ..quadraticBezierTo(31, 9, 38, -6),
          pen
            ..strokeWidth = 3
            ..color = const Color(0xffffbc92),
        );
        c.restore();
      }
      shape(
        Path()
          ..moveTo(0, 25)
          ..cubicTo(-17, 18, -16, -2, 0, -12)
          ..cubicTo(16, -2, 17, 18, 0, 25)
          ..close(),
        const Color(0xffffb47b),
        3,
      );
      if (phase > .17 && phase < 1) {
        final t = (phase - .17) / .83;
        for (int i = 0; i < 15; i++) {
          final angle = i * 2.4;
          final point = Offset(
            math.cos(angle) * (8 + 86 * t) * (1 - i % 3 * .14),
            -31 - 135 * t + 100 * t * t + math.sin(angle) * 45 * t,
          );
          c.drawCircle(
            point,
            (3.5 + i % 3) * (1 - t * t),
            pen
              ..style = PaintingStyle.fill
              ..color = const Color(0xffeda728),
          );
        }
      }
    } else {
      c.translate(0, 5);
      final loop = Path();
      final crossings = Path();
      for (var i = 0; i < 3; i++) {
        final angle = i * 2 * math.pi / 3;
        Offset point(double t) => Offset(
          13.6 * (math.sin(t) + 2 * math.sin(2 * t)),
          13.6 * (math.cos(t) - 2 * math.cos(2 * t)),
        );
        final start = angle + math.acos(-.25);
        final end = start + 2 * math.pi / 3;
        final arc = [
          for (var j = 0; j <= 64; j++) point(start + (end - start) * j / 64),
        ];
        if (phase > 0 && i == 0) {
          loop.addPolygon(arc.take(24).toList(), false);
          loop.addPolygon(arc.skip(41).toList(), false);
        } else {
          loop.addPolygon(arc, false);
        }
        crossings.addPolygon([
          for (var j = -10; j <= 10; j++) point(start + j * .025),
        ], false);
      }
      _paintRope(c, loop, 1);
      _paintRope(c, crossings, 1, crossing: true);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Emblem old) => tile != old.tile || phase != old.phase;
}

class _CanalBed extends CustomPainter {
  _CanalBed(this.deal, this.pitch);
  final ElementDeal deal;
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    Offset center(int cell) =>
        Offset(deal.size.columnOf(cell) + .5, deal.size.rowOf(cell) + .5) *
        pitch;
    final ink = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final route in deal.level.canals) {
      final wet = route.takeWhile(deal.hasWater).length;
      Path channel(Iterable<int> cells) {
        final points = cells.map(center);
        return Path()..addPolygon(points.toList(), false);
      }

      final water = channel(route.take(wet));
      void stroke(Path p, double width, int color) {
        canvas.drawPath(
          p,
          ink
            ..strokeWidth = pitch * width
            ..color = Color(color),
        );
      }

      if (wet + 1 < route.length) {
        final path = channel(route.skip(wet));
        stroke(path, .89, 0xff856944);
        stroke(path, .84, 0xffead4a2);
        stroke(path, .77, 0xffcfb88e);
      }
      if (wet < route.length) {
        final inlet = channel([route[wet - 1], route[wet]]);
        stroke(inlet, .42, 0xff1e586d);
        stroke(inlet, .35, 0xffb1f3ee);
        stroke(inlet, .26, 0xff63bfd4);
      }
      stroke(water, .89, 0xff1e586d);
      stroke(water, .84, 0xffb1f3ee);
      stroke(water, .77, 0xff63bfd4);
      if (wet < route.length) {
        final gate = center(route[wet]);
        final ring = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: gate,
            width: pitch * .83,
            height: pitch * .83,
          ),
          Radius.circular(pitch * .18),
        );
        canvas.drawRRect(ring, Paint()..color = const Color(0xfff2d8a8));
        canvas.drawRRect(
          ring,
          ink
            ..color = const Color(0xff61351e)
            ..strokeWidth = pitch * .085,
        );
        canvas.drawRRect(
          ring,
          ink
            ..color = const Color(0xffffbe47)
            ..strokeWidth = pitch * .046,
        );
        for (final dx in [-1, 1]) {
          for (final dy in [-1, 1]) {
            canvas.drawCircle(
              gate + Offset(dx * .357, dy * .357) * pitch,
              pitch * .035,
              Paint()..color = const Color(0xfffff4c4),
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CanalBed oldDelegate) => true;
}

class _CanalIcon extends CustomPainter {
  const _CanalIcon();
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 100, size.height / 100);
    final brush = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final (width, color) in [
      (19.0, 0xff55351c),
      (12.0, 0xffce853d),
      (4.0, 0xffffd993),
    ]) {
      for (final x in [19.0, 81.0]) {
        c.drawLine(
          Offset(x, 19),
          Offset(x, 77),
          brush
            ..color = Color(color)
            ..strokeWidth = width,
        );
      }
      c.drawLine(const Offset(13, 25), const Offset(87, 25), brush);
    }
    for (final y in [49.0, 76.0]) {
      final wave = Path()
        ..moveTo(12, y)
        ..cubicTo(38, y - 22, 62, y + 22, 88, y);
      for (final (width, color) in [
        (23.0, 0xff15475f),
        (16.0, 0xff45b5ce),
        (5.0, 0xffcafbf1),
      ]) {
        c.drawPath(
          wave,
          brush
            ..color = Color(color)
            ..strokeWidth = width,
        );
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_CanalIcon oldDelegate) => false;
}
