part of 'element_page.dart';

extension ScrollArt on ScrollSpell {
  Color get ink => switch (this) {
    ScrollSpell.fire => const Color(0xffb33a20),
    ScrollSpell.water => const Color(0xff17638c),
    ScrollSpell.air => const Color(0xff745193),
    ScrollSpell.earth => const Color(0xff416736),
  };

  String label(AppLocalizations s) => switch (this) {
    ScrollSpell.fire => s.scrollFire,
    ScrollSpell.water => s.scrollWater,
    ScrollSpell.air => s.scrollAir,
    ScrollSpell.earth => s.scrollEarth,
  };
}

class _BoardMarks extends StatelessWidget {
  const _BoardMarks(
    this.deal,
    this.pitch,
    this.pollinators,
    this.flowers, {
    this.opened = const {},
    required this.scrolls,
    required this.halfOpenScrolls,
    required this.inscriptions,
    this.fall,
    this.release,
    this.hits = const {},
  });
  final Map<int, ScrollSpell> inscriptions;
  final Set<int> opened, pollinators, flowers, scrolls, halfOpenScrolls, hits;
  final Animation<double>? release;
  final Widget Function(int, Widget)? fall;
  final ElementDeal deal;
  final double pitch;

  Widget scroll(int i) {
    final half = halfOpenScrolls.contains(i);
    final phase = half && hits.contains(i) ? release : null;
    final cover = _ScrollCover(
      key: phase != null
          ? ValueKey('scroll-release-${deal.size.cellLabel(i)}')
          : null,
      half: half,
      spell: half ? inscriptions[i] : null,
      release: phase,
    );
    return fall?.call(i, cover) ?? cover;
  }

  @override
  Widget build(BuildContext context) {
    Offset at(int i) =>
        Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) * pitch;
    return Stack(
      children: [
        for (final i in deal.shutters)
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: at(i),
              width: pitch * .67,
              height: pitch * .67,
            ),
            child:
                opened.contains(i) && !MediaQuery.disableAnimationsOf(context)
                ? TweenAnimationBuilder<double>(
                    key: ValueKey(('shutter', deal.moves, i)),
                    tween: Tween(begin: 0, end: 1),
                    curve: Curves.easeOutCubic,
                    duration: GameMotion.durationOf(
                      context,
                      BoardMotion.coverDuration,
                    ),
                    builder: (_, t, _) => CustomPaint(painter: _Shutter(t)),
                  )
                : CustomPaint(
                    painter: _Shutter(deal.openShutters.contains(i) ? 1 : 0),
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
                    duration: GameMotion.durationOf(
                      context,
                      BoardMotion.coverDuration,
                    ),
                    tween: Tween(begin: 0, end: 1),
                    builder: (_, value, _) {
                      if (pollinators.contains(i)) {
                        return CustomPaint(painter: _Flower(value));
                      }
                      final origin = pollinators.reduce(
                        (a, b) =>
                            deal.distance(i, a) <= deal.distance(i, b) ? a : b,
                      );
                      final flight = (value / .65).clamp(0.0, 1.0);
                      final bloom = Curves.easeOutBack.transform(
                        ((value - .65) / .35).clamp(0.0, 1.0),
                      );
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Transform.scale(
                            key: ValueKey(
                              'flower-block-${deal.size.cellLabel(i)}',
                            ),
                            scale: .68 + .32 * bloom,
                            child: _markGlyph(ElementTile.flower),
                          ),
                          if (flight < 1)
                            Transform.translate(
                              offset:
                                  (at(origin) - at(i)) * (1 - flight) -
                                  Offset(
                                    0,
                                    pitch * .55 * math.sin(math.pi * flight),
                                  ),
                              child: Transform.scale(
                                scale: .25,
                                child: const DecoratedBox(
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
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
          ),
        for (final i in scrolls)
          Positioned(
            key: ValueKey(('scroll', i)),
            left: deal.size.columnOf(i) * pitch,
            top: deal.size.rowOf(i) * pitch,
            width: pitch,
            height: pitch,
            child: scroll(i),
          ),
      ],
    );
  }
}

const _spellCast = Interval(.30, 1);

class _ScrollCover extends StatelessWidget {
  const _ScrollCover({
    required this.half,
    required this.spell,
    this.release,
    super.key,
  });
  final bool half;
  final ScrollSpell? spell;
  final Animation<double>? release;

  @override
  Widget build(BuildContext context) {
    if (release case final phase?) {
      return AnimatedBuilder(
        animation: phase,
        builder: (_, _) => Opacity(
          opacity: 1 - const Interval(.65, 1).transform(phase.value),
          child: CustomPaint(
            key: phase.value >= _spellCast.begin
                ? const Key('scroll-unfurled')
                : null,
            painter: _Parchment(
              .5 +
                  .5 *
                      Interval(
                        0,
                        _spellCast.begin,
                        curve: Curves.easeOut,
                      ).transform(phase.value),
              spell,
            ),
          ),
        ),
      );
    }
    return TweenAnimationBuilder<double>(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : GameMotion.durationOf(context, const Duration(milliseconds: 280)),
      curve: Curves.easeInOut,
      tween: Tween(end: half ? .5 : 0),
      builder: (_, value, _) => CustomPaint(painter: _Parchment(value, spell)),
    );
  }
}

class _Parchment extends CustomPainter {
  const _Parchment(this.openness, [this.spell]);
  final ScrollSpell? spell;
  final double openness;

  @override
  void paint(Canvas c, Size size) {
    const ink = Color(0xff85402b);
    final width = math.max(1.55, 55 / size.shortestSide);
    final pen = Paint()..strokeJoin = StrokeJoin.round;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = ink
      ..strokeWidth = width;
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.shortestSide / 100);
    c.translate(-50, -50);
    final tied = (1 - openness * 4).clamp(0.0, 1.0);
    final top = 50 - 35 * openness - 3 * math.min(openness, 1 - openness);
    final bottom = 100 - top;

    void paper(Path shape, List<Color> colors) {
      pen.color = const Color(0xffffffff);
      pen.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(shape.getBounds());
      c.drawPath(shape, pen);
      pen.shader = null;
      c.drawPath(shape, line);
    }

    if (openness > 0) {
      final sheet = Path()
        ..moveTo(17, top)
        ..quadraticBezierTo(20, 50, 17, bottom)
        ..lineTo(83, bottom)
        ..quadraticBezierTo(80, 50, 83, top)
        ..close();
      paper(sheet, const [
        Color(0xffe0ac69),
        Color(0xffffefca),
        Color(0xfffff6dc),
        Color(0xffffedc3),
        Color(0xffdfa460),
      ]);
      c.save();
      c.clipPath(sheet);
      final trim = Paint()
        ..color = const Color(0xffd7a05d)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      for (final sign in [-1, 1]) {
        c.save();
        c.translate(50, 50);
        c.scale(sign.toDouble());
        c.drawPath(
          Path()
            ..moveTo(-27, 24)
            ..quadraticBezierTo(-25, 0, -27, -24)
            ..quadraticBezierTo(-22, -24, -22, -28)
            ..lineTo(22, -28)
            ..quadraticBezierTo(22, -24, 27, -24),
          trim,
        );
        c.restore();
      }
      if (spell case final magic?) {
        c.save();
        c.translate(50, 50);
        c.scale((openness * 1.65).clamp(0.0, 1.0));
        final inscription = Paint()
          ..style = PaintingStyle.stroke
          ..blendMode = BlendMode.multiply
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = magic.ink.withValues(alpha: .92)
          ..strokeWidth = 3;
        c.save();
        c.translate(-14, 0);
        if (magic == ScrollSpell.water || magic == ScrollSpell.earth) {
          c.scale(1, -1);
        }
        c.drawPath(
          Path()
            ..moveTo(0, -10)
            ..lineTo(10, 8)
            ..lineTo(-10, 8)
            ..close(),
          inscription,
        );
        if (magic == ScrollSpell.earth || magic == ScrollSpell.air) {
          c.drawLine(const Offset(-10, 1), const Offset(10, 1), inscription);
        }
        c.restore();
        c.translate(14, 0);
        c.rotate(math.atan2(magic.dy, magic.dx));
        c.drawLine(const Offset(-11, 0), const Offset(11, 0), inscription);
        for (final sign in [-1.0, 1.0]) {
          c.drawPath(
            Path()
              ..moveTo(5 * sign, -6)
              ..lineTo(11 * sign, 0)
              ..lineTo(5 * sign, 6),
            inscription,
          );
        }
        c.restore();
      }
      c.restore();
    }

    void curl(double y, bool flip) {
      c.save();
      c.translate(flip ? 100 : 0, y);
      if (flip) c.scale(-1, 1);
      final h = 6.5 + 5.5 * tied;
      final r = 5 + 2 * tied;
      final tube = Path()
        ..moveTo(15, -h)
        ..quadraticBezierTo(50, 1 - h, 85, -h)
        ..cubicTo(92, -h, 92, h, 85, h)
        ..quadraticBezierTo(50, h - 1, 15, h)
        ..arcToPoint(Offset(15, -h), radius: Radius.elliptical(r, h))
        ..close();
      paper(tube, const [
        Color(0xffffe6ae),
        Color(0xfffff1cc),
        Color(0xfff8d498),
        Color(0xffdfa062),
      ]);
      final glint = Paint()
        ..color = const Color(0xfffffae5)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.4;
      c.drawLine(Offset(25, -h * .55), Offset(37, -h * .55), glint);
      c.drawLine(Offset(65, -h * .55), Offset(79, -h * .55), glint);
      final curl = Path()
        ..moveTo(15, -h)
        ..arcToPoint(Offset(15, h), radius: Radius.elliptical(r, h))
        ..cubicTo(15 - r, h, 15 - r * .76, -h * .45, 15, -h * .45)
        ..quadraticBezierTo(15 + r * .58, -h * .45, 15, h * .22);
      c.drawPath(curl, line..strokeWidth = width * .85);
      line.strokeWidth = width;
      c.restore();
    }

    curl(top, false);
    if (openness > 0) curl(bottom, true);
    if (tied > 0) {
      c.save();
      c.translate(50, 50);
      c.scale(tied);
      const rim = Rect.fromLTRB(-16, -16, 16, 16);
      pen.shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xffffa676), Color(0xffd7583d), Color(0xffa73529)],
      ).createShader(rim);
      c.drawCircle(Offset.zero, 16, pen);
      pen.shader = null;
      c.drawCircle(Offset.zero, 16, line);
      c.drawCircle(Offset.zero, 12.5, pen..color = const Color(0xffb6422b));
      c.drawCircle(
        Offset.zero,
        12.5,
        line
          ..color = const Color(0xffffb66d)
          ..strokeWidth = 1.1,
      );
      final star = Path()..moveTo(0, -10);
      for (var i = 1; i <= 4; i++) {
        final angle = i * math.pi / 2;
        star.quadraticBezierTo(
          2 * math.sin(angle - math.pi / 4),
          -2 * math.cos(angle - math.pi / 4),
          10 * math.sin(angle),
          -10 * math.cos(angle),
        );
      }
      c.drawPath(star..close(), pen..color = const Color(0xffffe5a1));
      c.restore();
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Parchment old) =>
      old.openness != openness || old.spell != spell;
}

Widget _markGlyph(ElementTile tile) => switch (tile) {
  ElementTile.canal => const CustomPaint(
    painter: _CanalIcon(),
    size: Size.infinite,
  ),
  ElementTile.shutter => const CustomPaint(
    painter: _Shutter(0),
    size: Size.infinite,
  ),
  ElementTile.flower => const CustomPaint(
    painter: _Flower(),
    size: Size.infinite,
  ),
  _ => boardIcon(tile),
};

class _Shutter extends CustomPainter {
  const _Shutter(this.parted);
  final double parted;

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.shortestSide / 100);
    final paint = Paint();
    const outline = Color(0xff85402b);
    const wood = Color(0xffd48752);
    const edge = Color(0xffffce89);
    final inset = 17.0 * parted;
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
      if (parted == 0) c.drawLine(paper.topCenter, paper.bottomCenter, paint);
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

class _Flower extends CustomPainter {
  const _Flower([this.phase = 0]);
  final double phase;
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
    c.restore();
  }

  @override
  bool shouldRepaint(_Flower old) => phase != old.phase;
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
      duration: GameMotion.durationOf(context, BoardMotion.coverDuration),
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
