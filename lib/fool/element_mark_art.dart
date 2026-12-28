part of 'element_page.dart';

const _flowerGrowth = Duration(milliseconds: 1300);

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
            child:
                pollinators.isEmpty || MediaQuery.disableAnimationsOf(context)
                ? _markGlyph(ElementTile.flower)
                : TweenAnimationBuilder<double>(
                    key: ValueKey(('pollen', deal.moves, i)),
                    duration: GameMotion.durationOf(context, _flowerGrowth),
                    tween: Tween(begin: 0, end: 1),
                    builder: (_, value, _) {
                      if (pollinators.contains(i)) {
                        return CustomPaint(
                          painter: _Emblem(ElementTile.flower, value),
                        );
                      }
                      final origin = pollinators.reduce(
                        (a, b) =>
                            deal.distance(i, a) <= deal.distance(i, b) ? a : b,
                      );
                      final flight = (value / .65).clamp(0.0, 1.0);
                      final bloom = Curves.easeOutBack.transform(
                        ((value - .65) / .35).clamp(0.0, 1.0),
                      );
                      return Transform.translate(
                        offset:
                            (at(origin) - at(i)) * (1 - flight) -
                            Offset(0, pitch * .55 * math.sin(math.pi * flight)),
                        child: Transform.scale(
                          scale: .24 + .76 * bloom,
                          child: flight < 1
                              ? const DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xffffb444),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(0xbfb84c19),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                )
                              : _markGlyph(ElementTile.flower),
                        ),
                      );
                    },
                  ),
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
  _CanalBed(this.deal, this.pitch, [this.filling = const {}, this.phase = 1]);
  final Set<int> filling;
  final double phase;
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

      final fillingGate = filling.contains(route[wet - 1]) && phase < 1;
      final water = channel(route.take(fillingGate ? wet - 1 : wet));
      if (fillingGate) {
        final tip = Offset.lerp(
          center(route[wet - 2]),
          center(route[wet - 1]),
          phase,
        )!;
        water.lineTo(tip.dx, tip.dy);
      }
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

class _Gilding extends StatelessWidget {
  const _Gilding(
    this.deal,
    this.pitch, {
    this.newGold = const [],
    this.firing,
    this.wave = 0,
    this.falling = false,
    this.motion = const AlwaysStoppedAnimation(1),
  });
  final List<int> newGold;
  final ElementStroke? firing;
  final int wave;
  final bool falling;
  final Animation<double> motion;
  final ElementDeal deal;
  final double pitch;

  @override
  Widget build(BuildContext context) {
    final visible = {...deal.gilded};
    var arriving = newGold;
    final action = firing;
    int? origin;
    if (action != null) {
      for (var i = 0; i < wave; i++) {
        visible.addAll(deal.gildingWave(action, i));
      }
      arriving = falling
          ? const []
          : deal.gildingWave(action, wave).difference(visible).toList();
      if (action.resolutions.isNotEmpty &&
          (wave > 0 || action.kind != ElementMove.crackFire)) {
        final shot = action.resolutions[wave];
        origin = shot.origin ?? shot.echoOrigin;
      }
      visible.addAll(arriving);
    }
    final source = origin;
    final delays = <int, double>{
      for (final (i, cell) in arriving.indexed)
        cell: source == null
            ? .6 * i / arriving.length
            : .085 * math.min(6, deal.distance(source, cell)),
    };
    Widget layer(double t) {
      bool reached(int cell) =>
          visible.contains(cell) && (delays[cell] ?? -1) < t;
      Widget mark(int cell) {
        final start = delays[cell];
        final phase = start == null ? 1.0 : ((t - start) / .4).clamp(0.0, 1.0);
        final index = phase < 1 ? arriving.indexOf(cell) : -1;
        final from = source ?? (index > 0 ? arriving[index - 1] : cell);
        final grid = deal.size;
        final direction = Offset(
          (grid.columnOf(from) - grid.columnOf(cell)).sign.toDouble(),
          (grid.rowOf(from) - grid.rowOf(cell)).sign.toDouble(),
        );
        return Positioned(
          key: ValueKey('gilded-${grid.cellLabel(cell)}'),
          left: grid.columnOf(cell) * pitch,
          top: grid.rowOf(cell) * pitch,
          width: pitch,
          height: pitch,
          child: CustomPaint(
            painter: _GoldLeaf(
              cell,
              connectionMask(grid, cell, reached),
              phase,
              direction,
            ),
          ),
        );
      }

      return Stack(
        children: [
          for (final i in visible)
            if (reached(i)) mark(i),
        ],
      );
    }

    if (arriving.isEmpty || MediaQuery.disableAnimationsOf(context)) {
      return layer(1);
    }
    if (action != null) {
      return AnimatedBuilder(
        animation: motion,
        builder: (_, _) => layer(motion.value),
      );
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey(('gilding', deal.moves)),
      tween: Tween(begin: 0, end: 1),
      duration: GameMotion.durationOf(
        context,
        const Duration(milliseconds: 800),
      ),
      builder: (_, t, _) => layer(t),
    );
  }
}

class _GoldLeaf extends CustomPainter {
  const _GoldLeaf(this.cell, this.mask, this.phase, this.direction);
  final int cell, mask;
  final double phase;
  final Offset direction;

  static const _foil = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xffc3841b),
      Color(0xfff4be42),
      Color(0xffffe583),
      Color(0xffd4971c),
      Color(0xfff6c54a),
      Color(0xffbd7916),
    ],
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    const rect = Rect.fromLTWH(0, 0, 100, 100);
    canvas.clipRect(rect);
    final start = rect.center + direction * 50;
    final radius =
        (rect.center + Offset(direction.dx.abs(), direction.dy.abs()) * 50)
            .distance *
        phase;
    if (phase < 1) {
      canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: start, radius: radius)),
      );
    }
    final paint = Paint()..color = const Color(0xfffff3cc);
    canvas.drawRect(rect, paint);
    for (var i = 0; i < 4; i++) {
      if (mask & (1 << i) == 0) {
        _edge(canvas, cell * 4 + i);
      } else {
        canvas.drawRect(
          const Rect.fromLTWH(7, 0, 86, 1),
          paint..color = const Color(0xfff3d387),
        );
      }
      canvas.translate(100, 0);
      canvas.rotate(math.pi / 2);
    }
    if (phase < 1) {
      canvas.drawCircle(
        start,
        radius,
        Paint()
          ..color = const Color(0xffffd465)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9,
      );
    }
    canvas.restore();
  }

  void _edge(Canvas canvas, int seed) {
    final rng = math.Random(seed);
    final edge = Path()..lineTo(0, 7);
    for (var x = 1; x < 20; x++) {
      edge.lineTo(x * 5, 5.5 + 3 * rng.nextDouble());
    }
    edge
      ..lineTo(100, 7)
      ..lineTo(100, 0)
      ..close();
    final foil = Paint()
      ..shader = _foil.createShader(
        Rect.fromLTWH(-35 * rng.nextDouble(), 0, 135, 8),
      );
    canvas.drawPath(edge, foil);
    final flake = Paint()..color = const Color(0xffb97c1b);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 100, 1.5), flake);
    for (var i = 0; i < 24; i++) {
      final x = rng.nextDouble() * 100;
      final y = rng.nextDouble() * 7 + 1;
      flake.color = i.isEven
          ? const Color(0xb0fff5b2)
          : const Color(0x70b4700b);
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..lineTo(x + 2, y + 2.6)
          ..lineTo(x + 2 + rng.nextDouble() * 7, y - 1)
          ..close(),
        flake,
      );
    }
  }

  @override
  bool shouldRepaint(_GoldLeaf old) =>
      old.mask != mask ||
      old.phase != phase ||
      old.cell != cell ||
      old.direction != direction;
}
