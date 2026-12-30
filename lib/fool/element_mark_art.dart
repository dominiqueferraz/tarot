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
    this.flights,
    this.flowers, {
    this.opened = const {},
    this.shutters,
    required this.scrolls,
    required this.halfOpenScrolls,
    required this.inscriptions,
    this.fall,
    this.release,
    this.hits = const {},
  });
  final Map<int, ScrollSpell> inscriptions;
  final Map<int, List<int>> flights;
  final Set<int>? shutters;
  final Set<int> opened, flowers, scrolls, halfOpenScrolls, hits;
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
    final face = BoardStyle.scaleIcon(cover);
    return fall?.call(i, face) ?? face;
  }

  @override
  Widget build(BuildContext context) {
    Offset at(int i) =>
        Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) * pitch;
    return Stack(
      children: [
        for (final i in shutters ?? deal.shutters)
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: at(i),
              width: pitch * .67 * BoardStyle.iconScale,
              height: pitch * .67 * BoardStyle.iconScale,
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
                    builder: (_, t, _) => _shutter(t),
                  )
                : _shutter(deal.openShutters.contains(i) ? 1 : 0),
          ),
        for (final i in flowers)
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: at(i),
              width: pitch * .62 * BoardStyle.iconScale,
              height: pitch * .62 * BoardStyle.iconScale,
            ),
            child: flights.containsKey(i) && release != null
                ? AnimatedBuilder(
                    animation: release!,
                    builder: (_, _) => Transform.scale(
                      scale: 1 + .13 * math.sin(math.pi * release!.value),
                      child: boardIcon(ElementTile.flower),
                    ),
                  )
                : boardIcon(ElementTile.flower),
          ),
        if (flights.isNotEmpty && release != null)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                key: const Key('flower-seeds'),
                painter: _SeedFlights(
                  [
                    for (final entry in flights.entries)
                      for (final (index, target) in entry.value.indexed)
                        (at(entry.key), at(target), index),
                  ],
                  pitch,
                  release!,
                ),
              ),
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
      builder: (_, value, _) => value == 0
          ? boardIcon(ElementTile.scroll)
          : CustomPaint(painter: _Parchment(value, spell)),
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
    const width = 1.55;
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

Widget _shutter(double parted) {
  final panels = boardIcon(ElementTile.shutter);
  if (parted == 0) return panels;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final side in [-1.0, 1.0])
        Expanded(
          child: Transform.scale(
            alignment: Alignment(side * .7, 0),
            scaleX: 1 - .40 * parted,
            child: ClipRect(
              child: FractionallySizedBox(
                alignment: Alignment(side, 0),
                widthFactor: 2,
                child: panels,
              ),
            ),
          ),
        ),
    ],
  );
}

class _SeedFlights extends CustomPainter {
  _SeedFlights(this.routes, this.pitch, this.phase) : super(repaint: phase);
  final List<(Offset, Offset, int)> routes;
  final double pitch;
  final Animation<double> phase;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..strokeCap = StrokeCap.round;
    for (final (start, end, index) in routes) {
      final t = ((phase.value - .1 - index * .055) / .74).clamp(0.0, 1.0);
      if (t == 0) continue;
      final delta = end - start;
      final bend =
          Offset(-delta.dy, delta.dx) /
          delta.distance *
          pitch *
          [-1.05, .55, 1.25][index];
      final mid = (start + end) * .5 + bend;
      final control = Offset(
        mid.dx.clamp(pitch * .18, size.width - pitch * .18),
        mid.dy.clamp(pitch * .18, size.height - pitch * .18),
      );
      Offset at(double u) =>
          start * ((1 - u) * (1 - u)) +
          control * (2 * u * (1 - u)) +
          end * (u * u);
      for (var j = 9; j > 0; j--) {
        canvas.drawLine(
          at(math.max(0, t - j * .018)),
          at(math.max(0, t - (j - 1) * .018)),
          pen
            ..color = const Color(0xffffcf54).withValues(alpha: (10 - j) * .085)
            ..strokeWidth = pitch * .009 * (10 - j),
        );
      }
      canvas.save();
      final point = at(t);
      canvas.translate(point.dx, point.dy);
      canvas.rotate((point - at(math.max(0, t - .01))).direction);
      canvas.scale(pitch);
      final seed = Path()
        ..moveTo(-.16, 0)
        ..quadraticBezierTo(.09, -.17, .1, 0)
        ..quadraticBezierTo(.09, .17, -.16, 0)
        ..close();
      canvas.drawPath(
        seed,
        pen
          ..style = PaintingStyle.fill
          ..color = const Color(0xffffcb48),
      );
      canvas.drawPath(
        seed,
        pen
          ..style = PaintingStyle.stroke
          ..color = const Color(0xff74311a)
          ..strokeWidth = .025,
      );
      canvas.drawCircle(
        const Offset(.025, -.022),
        .03,
        pen
          ..style = PaintingStyle.fill
          ..color = const Color(0xfffffae4),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SeedFlights old) =>
      routes != old.routes || pitch != old.pitch || phase != old.phase;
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
