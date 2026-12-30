part of 'element_page.dart';

class _StillImpact extends StatelessWidget {
  const _StillImpact(this.pitch, this.source, this.label);

  final double pitch;
  final bool source;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      shape: source ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: source ? null : BorderRadius.circular(pitch * .13),
      border: Border.all(color: const Color(0xff285961), width: pitch * .047),
      color: const Color(0x38f6cc61),
    ),
    child: source
        ? DecoratedBox(
            key: ValueKey('still-source-$label'),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xffffda76),
                width: pitch * .055,
              ),
            ),
          )
        : null,
  );
}

class _CascadeMark extends StatelessWidget {
  const _CascadeMark({
    required this.pitch,
    required this.laterHit,
    required this.firingWaves,
  });

  final double pitch;
  final bool laterHit;
  final List<int> firingWaves;

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF23636A);
    return Padding(
      padding: EdgeInsets.all(pitch * .06),
      child: Stack(
        children: [
          if (laterHit)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: teal, width: pitch * .044),
                  borderRadius: BorderRadius.circular(pitch * .14),
                ),
              ),
            ),
          if (firingWaves.isNotEmpty)
            Align(
              alignment: Alignment.topRight,
              child: Container(
                height: pitch * .35,
                constraints: BoxConstraints(minWidth: pitch * .35),
                padding: EdgeInsets.symmetric(horizontal: pitch * .05),
                decoration: BoxDecoration(
                  color: teal,
                  borderRadius: BorderRadius.circular(pitch * .09),
                ),
                child: FittedBox(
                  child: Text(
                    firingWaves.join('·'),
                    style: boardValueType(14, color: const Color(0xFFFFFAE9)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ElementGlyph extends StatelessWidget {
  const ElementGlyph(
    this.tile,
    this.artwork, {
    this.facing = 0,
    this.goalScale,
    super.key,
  });
  final double? goalScale;
  final int facing;
  final ElementTile tile;
  final Artwork artwork;
  @override
  Widget build(BuildContext context) {
    final glyph = _face(context);
    return tile.rotates ? glyph : _BoardRotation.upright(context, glyph);
  }

  Widget _face(BuildContext context) {
    if (tile == ElementTile.scroll) {
      return const CustomPaint(painter: _Parchment(0), size: Size.infinite);
    }
    if (tile.boardMark) return _markGlyph(tile);
    if (tile == ElementTile.bell) return const _BellFace(0);
    if (tile == ElementTile.fence) {
      return const CustomPaint(painter: _FenceGoal());
    }
    if (tile == ElementTile.ink || tile == ElementTile.vine) {
      return LayoutBuilder(
        builder: (context, constraints) => CustomPaint(
          painter: tile == ElementTile.vine
              ? ConnectedSprite(artwork.image(Art.connectedVine), 0)
              : InkPoolPainter(
                  InkPool(const BoardSize(1, 1), {0}),
                  constraints.biggest.shortestSide,
                ),
        ),
      );
    }
    if (tile == ElementTile.water) return const SizedBox.shrink();
    if (ArcanaReserve.cards.contains(tile)) {
      return ArcanaSymbol(_displayCard(tile));
    }
    if (tile == ElementTile.popessColumn) {
      return Padding(padding: const EdgeInsets.all(2), child: boardIcon(tile));
    }
    if (tile.directional) return wheelPiece(tile, facing: facing);
    if (tile == ElementTile.elastic &&
        context.dependOnInheritedWidgetOfExactType<_PieceInset>() != null) {
      return FractionalTranslation(
        translation: const Offset(2 / 224, -13 / 224),
        child: boardIcon(tile),
      );
    }
    if (tile == ElementTile.wild || tile == ElementTile.elastic) {
      return boardIcon(tile);
    }
    final beam = tile.isIron
        ? CustomPaint(
            painter: IronSprite(
              artwork.image(Art.connectedIron),
              tile == ElementTile.warpedIron ? 48 : 0,
            ),
          )
        : null;
    if (goalScale case final scale?) {
      final bounds = _goalBounds(tile);
      final drawing = _fitGoal(bounds, scale, beam ?? _materialFace(tile));
      final sign = _ElementSign.forTile(context, tile, frame: scale);
      if (sign == null) return drawing;
      return Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          drawing,
          FractionalTranslation(
            translation:
                Offset(
                  bounds.size.aspectRatio / 2 - .24,
                  .07 + (1 - _artBounds(tile).height / bounds.height) / 2,
                ) *
                scale,
            child: CustomPaint(foregroundPainter: sign),
          ),
        ],
      );
    }
    if (beam != null) return _MaterialGlyph(tile, face: beam);
    if (tile.grain) return _SaltGlyph(tile.hits);
    if (tile.material) {
      return _MaterialGlyph(switch (tile) {
        ElementTile.kindling => ElementTile.sulfur,
        ElementTile.burning => ElementTile.kindled,
        _ => tile,
      });
    }
    if (tile.pip) {
      return CustomPaint(
        painter: SuitPainter(artwork, {Suit.read(tile.symbol)}),
      );
    }
    if (tile == ElementTile.stone) {
      return CustomPaint(
        painter: _StoneWall(artwork, strength: 1, remaining: 1),
      );
    }
    final stock = _CardStock(tile);
    final card = Center(
      child: AspectRatio(
        aspectRatio: .76,
        child: CustomPaint(
          painter: stock,
          child: tile.numbered
              ? FractionallySizedBox(
                  widthFactor: .84,
                  heightFactor: .52,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: tile.rank == 10 ? 53 : 42,
                        child: FittedBox(
                          child: Text(
                            '${tile.rank}',
                            style: boardValueType(32, color: _CardStock.ink),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: tile.rank == 10 ? 47 : 58,
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: .84,
                            child: CustomPaint(
                              painter: ScoringSuitPainter(
                                artwork,
                                Suit.read(tile.cardSuit!.symbol),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : tile.stamped
              ? Center(
                  child: FractionallySizedBox(
                    widthFactor: .46,
                    heightFactor: .34,
                    child: Opacity(
                      opacity: .7,
                      child: CustomPaint(
                        painter: ScoringSuitPainter(
                          artwork,
                          Suit.read(tile.cardSuit!.symbol),
                        ),
                      ),
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
    return stock.ornamented ? Transform.scale(scale: 1.1, child: card) : card;
  }
}

class _ImpactLight {
  _ImpactLight(Color tint)
    : wash = Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [const Color(0xFFFFF3CA), tint, tint.withValues(alpha: 0)],
          const [0, .48, 1],
        );

  final Paint wash;
  final Paint glint = Paint();
  static final star = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.09, -.12, .72, 0)
    ..quadraticBezierTo(.09, .12, 0, 1)
    ..quadraticBezierTo(-.09, .12, -.72, 0)
    ..quadraticBezierTo(-.09, -.12, 0, -1)
    ..close();

  void paint(Canvas canvas, Offset at, double pitch, double phase) {
    if (phase <= 0 || phase >= 1) return;
    final strength = math.sin(math.pi * phase);
    final radius = pitch * (.32 + .32 * phase);
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.save();
    canvas.scale(radius);
    wash.color = const Color(0xFFFFFFFF).withValues(alpha: .68 * strength);
    canvas.drawCircle(Offset.zero, 1, wash);
    canvas.restore();
    canvas.translate(pitch * .22, -pitch * .22);
    canvas.scale(pitch * .19 * strength);
    glint.color = const Color(0xFFFFF8DF).withValues(alpha: strength);
    canvas.drawPath(star, glint);
    canvas.restore();
  }
}

class _CardCharge extends CustomPainter {
  _CardCharge(this.phase, this.start, this.end, this.firing)
    : super(repaint: phase);

  final Animation<double> phase;
  final double start, end;
  final bool firing;

  @override
  void paint(Canvas canvas, Size size) {
    final t = phase.value;
    final change = firing
        ? const Interval(.22, .56).transform(t)
        : const Interval(.40, .78, curve: Curves.easeOut).transform(t);
    final light = ui.lerpDouble(start, end, change)!;
    if (light <= 0) return;
    final h = math.min(size.height, size.width / .73);
    final rim = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: h * .73,
        height: h,
      ),
      Radius.circular(h * .08),
    );
    final brush = Paint()..style = PaintingStyle.stroke;
    canvas.drawRRect(
      rim,
      brush
        ..strokeWidth = h * (.08 + .05 * light)
        ..color = const Color(0xFF93531F).withValues(alpha: .85 * light),
    );
    canvas.drawRRect(
      rim,
      brush
        ..strokeWidth = h * .065
        ..color = const Color(0xFFFFE69A).withValues(alpha: light),
    );
  }

  @override
  bool shouldRepaint(_CardCharge old) =>
      old.phase != phase ||
      old.start != start ||
      old.end != end ||
      old.firing != firing;
}

class _CardBurst extends CustomPainter {
  final List<ElementTile> tiles;
  _CardBurst(
    this.action,
    this.index,
    this.progress,
    this.pitch,
    this.columns,
    this.tiles,
  ) : super(repaint: progress);
  final ElementStroke action;
  final int index;
  final Animation<double> progress;
  final double pitch;
  final int columns;

  Offset center(int cell) =>
      Offset((cell % columns + .5) * pitch, (cell ~/ columns + .5) * pitch);

  late final light = _ImpactLight(
    index.isEven ? const Color(0xFFF1BC58) : const Color(0xFF70CDBB),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final wave = action.resolutions[index];
    final reflected = <int>{};
    for (final (spell, ray) in [
      for (final ray in wave.reflectedPaths) (null, ray),
      ...wave.spellPaths,
    ]) {
      if (ray.length < 2) continue;
      reflected.addAll(ray.skip(1));
      final path = Path()..addPolygon(ray.map(center).toList(), false);
      final line = path.computeMetrics().first;
      final time = spell == null ? t : _spellCast.transform(t);
      final front = const Interval(.10, .52).transform(time) * line.length;
      final tail = const Interval(.42, .96).transform(time) * line.length;
      final trail = line.extractPath(tail, front);
      final beam = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = pitch * .105
        ..color = spell?.ink ?? const Color(0xff176b76);
      canvas.drawPath(trail, beam);
      beam
        ..strokeWidth = pitch * .041
        ..color = spell == null
            ? const Color(0xffb9f4e5)
            : const Color(0xfffff5cc);
      canvas.drawPath(trail, beam);
    }
    for (final cell in wave.disappearing) {
      if (tiles[cell] != ElementTile.antimony ||
          wave.reflectedPaths.any((ray) => ray.first == cell)) {
        continue;
      }
      final base = center(cell);
      var top = cell;
      while (top >= columns && wave.footprint.contains(top - columns)) {
        top -= columns;
      }
      final height = base.dy - center(top).dy + pitch * .36;
      final trail = Paint()
        ..color = const Color(0xffb7d4e5)
            .withValues(alpha: .78 * math.sin(t * math.pi))
        ..strokeWidth = pitch * .085
        ..strokeCap = StrokeCap.round;
      for (var target = cell - columns; target >= top; target -= columns) {
        final end = center(target);
        canvas.drawLine(end.translate(0, pitch * .34), end, trail);
      }
      final brush = Paint()
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      for (var j = 0; j < 17; j++) {
        final phase = (t * 1.5 - j * .03).clamp(0.0, 1.0);
        final alpha = math.sin(phase * math.pi);
        final at =
            base +
            Offset(math.sin(j * 7) * pitch * .25 * alpha, -height * phase);
        final tip = at.translate(0, -pitch * .19 * alpha);
        brush.color = const Color(0xff7191aa).withValues(alpha: alpha);
        brush.strokeWidth = pitch * .065;
        final streak = Path()
          ..moveTo(at.dx, at.dy)
          ..lineTo(tip.dx, tip.dy);
        canvas.drawPath(streak, brush);
        brush.color = const Color(0xffffffff).withValues(alpha: alpha);
        brush.strokeWidth = pitch * .032;
        canvas.drawPath(streak, brush);
      }
    }
    if (index == 0 && tiles[action.path.first] == ElementTile.antimony) {
      final metal = Paint()
        ..strokeWidth = pitch * .046
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xff80a7bd)
            .withValues(alpha: math.sin(t * math.pi));
      for (final source in wave.targets) {
        if (tiles[source] != ElementTile.tin) continue;
        for (final target in wave.footprint) {
          if (reflected.contains(target)) continue;
          if (source % columns == target % columns ||
              source ~/ columns == target ~/ columns) {
            canvas.drawLine(center(source), center(target), metal);
          }
        }
      }
      for (final pair in wave.reflections.entries) {
        canvas.drawLine(center(pair.key), center(pair.value), metal);
      }
      return;
    }
    if (index == 0 && action.kind == ElementMove.spark) {
      _paintMixedFire(
        canvas,
        action.resolutions.first.footprint.map(center),
        pitch,
        t,
      );
      return;
    }
    final fade = 1 - const Interval(.66, 1).transform(t);
    final echo = action.resolutions[index].echoOrigin;
    final ink = echo != null
        ? const Color(0xFFB47C17)
        : index.isEven
        ? const Color(0xFFA24B20)
        : const Color(0xFF176B76);
    final core = echo != null || index.isEven
        ? const Color(0xFFFFE0A0)
        : const Color(0xFFB9F4E5);
    final brush = Paint()..strokeCap = StrokeCap.round;
    final resolution = action.resolutions[index];
    if (action.kind == ElementMove.advance && index == 0) {
      final y = size.height * t;
      final bounds = Rect.fromLTWH(0, y - pitch, size.width, pitch * 2);
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = ui.Gradient.linear(
            bounds.topCenter,
            bounds.bottomCenter,
            const [Color(0x00ffce53), Color(0x99ffce53), Color(0x00ffce53)],
            const [0, .5, 1],
          ),
      );
      for (final i in resolution.targets) {
        final at = center(i);
        light.paint(canvas, at, pitch, (t - at.dy / size.height * .6) / .4);
      }
      return;
    }
    final source = echo ?? resolution.origin;
    final from = center(source ?? action.path.first);
    final reachCells = action.kind == ElementMove.renew
        ? resolution.targets
        : resolution.footprint;
    final furthest = reachCells.fold<double>(
      pitch,
      (reach, cell) => math.max(reach, (center(cell) - from).distance),
    );
    final cardBurst =
        source != null &&
        (index > 0 ||
            action.kind == ElementMove.attract ||
            action.kind == ElementMove.advance ||
            action.kind == ElementMove.order ||
            action.kind == ElementMove.tap ||
            action.kind == ElementMove.crackFire);
    for (final cell in resolution.targets) {
      final at = center(cell);
      final arrival = action.isShape && index == 0
          ? .10
          : cardBurst
          ? .46
          : .10 + .42 * (at - from).distance / furthest;
      light.paint(canvas, at, pitch, (t - arrival) / .46);
    }
    if (action.kind == ElementMove.transmute ||
        action.kind == ElementMove.equalize ||
        action.kind == ElementMove.solitude ||
        action.kind == ElementMove.grow) {
      return;
    }
    if (source == null && action.kind != ElementMove.trace) {
      final outline = Path()
        ..addPolygon(action.path.map(center).toList(), true);
      canvas.drawPath(
        outline,
        Paint()..color = ink.withValues(alpha: .20 * fade),
      );
      brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = pitch * .065
        ..strokeJoin = StrokeJoin.round
        ..color = ink.withValues(alpha: fade);
      canvas.drawPath(outline, brush);
    }
    if (source case final origin?) {
      final from = center(origin);
      brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = pitch * .045
        ..color = ink.withValues(alpha: .92 * fade);
      canvas.drawCircle(from, pitch * (.18 + .40 * t), brush);
      if (action.kind == ElementMove.renew) return;
      final advance = cardBurst
          ? const Interval(.22, .46).transform(t)
          : const Interval(.10, .52).transform(t);
      final front = furthest * advance;
      for (final cell in resolution.footprint) {
        if (reflected.contains(cell)) continue;
        final delta = center(cell) - from;
        final reach = cardBurst
            ? advance
            : delta.distance == 0
            ? 1.0
            : math.min(1.0, front / delta.distance);
        final tip = from + delta * reach;
        final tail = from + delta * (reach * t * .82);
        brush
          ..style = PaintingStyle.stroke
          ..strokeWidth = pitch * .105
          ..color = ink.withValues(alpha: .85 * fade);
        canvas.drawLine(tail, tip, brush);
        brush
          ..strokeWidth = pitch * .041
          ..color = core.withValues(alpha: fade);
        canvas.drawLine(tail, tip, brush);
      }
    }
  }

  @override
  bool shouldRepaint(_CardBurst old) =>
      old.action != action ||
      old.index != index ||
      old.pitch != pitch ||
      old.columns != columns ||
      old.progress != progress;
}

class _SaltRipple extends StatelessWidget {
  const _SaltRipple(this.step);
  final int step;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final delay = step * 140;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1.0 : -delay / 600, end: 1),
      duration: reduced
          ? Duration.zero
          : GameMotion.durationOf(context, Duration(milliseconds: delay + 600)),
      builder: (_, progress, _) {
        final t = progress.clamp(0.0, 1.0);
        final pulse = math.sin(t * math.pi);
        final diameter = .84 + .14 * pulse;
        return FractionallySizedBox(
          widthFactor: diameter,
          heightFactor: diameter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: gold.withValues(alpha: .55 + .45 * t),
                width: 1.6 + pulse * 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: paleGold.withValues(alpha: .55 + .4 * pulse),
                  blurRadius: 4 + 5 * pulse,
                  blurStyle: BlurStyle.outer,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SaltVapour extends CustomPainter {
  _SaltVapour(this.progress, this.cell) : super(repaint: progress);

  final Animation<double> progress;
  final int cell;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1) return;
    final brush = Paint();
    final side = size.shortestSide;
    for (var i = 0; i < 8; i++) {
      final lift = ((t - (i % 3) * .08) / .84).clamp(0.0, 1.0);
      final opacity = math.sin(math.pi * lift);
      final drift = math.sin(cell + i * 2.4 + lift * 2);
      final point = Offset(
        size.width / 2 + side * ((i - 3.5) * .068 + drift * lift * .12),
        size.height / 2 + side * (.15 - lift * (.44 + (i % 3) * .08)),
      );
      final radius = side * (.022 + .02 * lift);
      brush.color = const Color(0xFF82796B).withValues(alpha: .7 * opacity);
      canvas.drawCircle(point, radius, brush);
      brush.color = const Color(0xFFFFFAEB).withValues(alpha: opacity);
      canvas.drawCircle(point, radius * .72, brush);
    }
  }

  @override
  bool shouldRepaint(_SaltVapour old) =>
      old.progress != progress || old.cell != cell;
}

class _PieceInset extends InheritedWidget {
  _PieceInset({
    required double pitch,
    required this.canal,
    required this.underScroll,
    required Widget child,
  }) : super(
         child: Padding(
           padding: EdgeInsets.all(pitch * (canal ? .135 : .10)),
           child: child,
         ),
       );

  final bool canal, underScroll;

  @override
  bool updateShouldNotify(_PieceInset old) =>
      canal != old.canal || underScroll != old.underScroll;
}

class _ElementSign extends CustomPainter {
  const _ElementSign(this.tile, this.frame);

  static _ElementSign? forTile(
    BuildContext context,
    ElementTile tile, {
    double? frame,
  }) {
    if (!(SettingsScope.maybeOf(context)?.showElementSymbols ?? true)) {
      return null;
    }
    final inset = context.dependOnInheritedWidgetOfExactType<_PieceInset>();
    if (inset?.underScroll == true) return null;
    final canal = inset?.canal ?? false;
    return _ElementSign(
      tile.isIron ? ElementTile.iron : tile.base,
      frame ?? (canal ? .8 / .73 : 1),
    );
  }

  final ElementTile tile;

  final double frame;
  static final _paths = <ElementTile, Path>{};

  static Path _path(ElementTile tile) {
    final sign = Path();
    switch (tile) {
      case ElementTile.zinc:
        sign
          ..moveTo(-.12, -.12)
          ..lineTo(.12, -.12)
          ..lineTo(-.12, .12)
          ..lineTo(.12, .12)
          ..moveTo(-.095, 0)
          ..lineTo(.095, 0);
      case ElementTile.antimony:
        sign
          ..moveTo(-.13, -.05)
          ..lineTo(.13, -.05)
          ..cubicTo(.13, .2, -.13, .2, -.13, -.05);
        for (final x in [-.13, -.13 / 3, .13 / 3]) {
          sign
            ..moveTo(x, -.05)
            ..cubicTo(x, -.15, x + .26 / 3, -.15, x + .26 / 3, -.05);
        }
      case ElementTile.iron:
        sign
          ..addOval(
            Rect.fromCircle(center: const Offset(-.04, .04), radius: .09),
          )
          ..moveTo(.024, -.024)
          ..lineTo(.13, -.13)
          ..lineTo(.025, -.13)
          ..moveTo(.13, -.13)
          ..lineTo(.13, -.025);
      case ElementTile.tin:
        sign
          ..moveTo(-.12, -.08)
          ..cubicTo(-.12, -.19, .1, -.14, -.12, .055)
          ..lineTo(.13, .055)
          ..moveTo(.065, -.14)
          ..lineTo(.065, .14);
      case ElementTile.gold:
      case ElementTile.nugget:
        sign
          ..addOval(Rect.fromCircle(center: Offset.zero, radius: .114))
          ..addOval(Rect.fromCircle(center: Offset.zero, radius: .018));
      case ElementTile.lead:
        sign
          ..moveTo(-.06, -.14)
          ..lineTo(-.06, .07)
          ..moveTo(-.13, -.08)
          ..lineTo(.015, -.08)
          ..moveTo(-.06, .035)
          ..cubicTo(.02, -.085, .135, -.02, .055, .08)
          ..quadraticBezierTo(.0, .17, .11, .12);
      case ElementTile.silver:
        sign
          ..moveTo(.065, -.135)
          ..cubicTo(-.17, -.135, -.17, .135, .065, .135)
          ..cubicTo(-.05, .07, -.05, -.07, .065, -.135)
          ..close();
      case ElementTile.salt:
        sign
          ..addOval(Rect.fromCircle(center: Offset.zero, radius: .115))
          ..moveTo(-.115, 0)
          ..lineTo(.115, 0);
      case ElementTile.phosphorus:
        sign
          ..moveTo(0, -.165)
          ..lineTo(-.10, -.03)
          ..lineTo(.10, -.03)
          ..close()
          ..moveTo(0, -.03)
          ..lineTo(0, .19)
          ..moveTo(-.084, .045)
          ..lineTo(.084, .045)
          ..moveTo(-.084, .13)
          ..lineTo(.084, .13);
      case ElementTile.sulfur:
        sign
          ..moveTo(0, -.155)
          ..lineTo(-.095, -.005)
          ..lineTo(.095, -.005)
          ..close()
          ..moveTo(0, -.005)
          ..lineTo(0, .155)
          ..moveTo(-.075, .085)
          ..lineTo(.075, .085);
      case ElementTile.copperOre:
      case ElementTile.mercury:
        final mercury = tile == ElementTile.mercury;
        if (mercury) {
          sign
            ..moveTo(-.1775, -.16)
            ..cubicTo(-.14, -.06, .14, -.06, .1775, -.16);
        }
        sign
          ..addOval(
            Rect.fromCircle(
              center: Offset(0, mercury ? 0 : -.05),
              radius: mercury ? .085 : .11,
            ),
          )
          ..moveTo(0, mercury ? .085 : .06)
          ..lineTo(0, .195)
          ..moveTo(mercury ? -.11 : -.1775, .135)
          ..lineTo(mercury ? .11 : .1775, .135);
      default:
        break;
    }
    final bounds = switch (tile) {
      ElementTile.silver => const Rect.fromLTRB(-.11125, -.135, .065, .135),
      ElementTile.antimony => const Rect.fromLTRB(-.13, -.125, .13, .1375),
      ElementTile.tin => const Rect.fromLTRB(-.12, -.14, .13, .14),
      ElementTile.lead => const Rect.fromLTRB(-.13, -.14, .11, .138),
      _ => sign.getBounds(),
    };
    if (bounds.isEmpty) return sign;
    return sign
        .shift(-bounds.center)
        .transform(
          Matrix4.diagonal3Values(
            1 / bounds.width,
            1 / bounds.height,
            1,
          ).storage,
        );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide * frame;
    if (side <= 0) return;
    final sign = _paths.putIfAbsent(tile, () => _path(tile));
    final scale = .208 * side;
    final center = size.center(Offset.zero) + const Offset(.4, -.4) * side;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.drawPath(
      sign,
      Paint()
        ..color = const Color(0x998b9093)
        ..strokeWidth = .031 * side / scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ElementSign old) =>
      old.tile != tile || old.frame != frame;
}

class _SaltGlyph extends StatelessWidget {
  const _SaltGlyph(this.hits);
  final int hits;

  @override
  Widget build(BuildContext context) => _MaterialGlyph(switch (hits) {
    1 => ElementTile.salt,
    2 => ElementTile.semi,
    3 => ElementTile.crystal,
    _ => throw RangeError.range(hits, 1, 3, 'hits'),
  });
}

class _MaterialGlyph extends StatelessWidget {
  const _MaterialGlyph(this.tile, {this.face});
  final Widget? face;
  final ElementTile tile;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _ElementSign.forTile(context, tile),
      child: FractionalTranslation(
        translation: _materialOffset(tile),
        child: FractionallySizedBox(
          widthFactor: _materialScale(tile),
          heightFactor: _materialScale(tile),
          child: face ?? _materialFace(tile),
        ),
      ),
    );
  }
}

double _materialScale(ElementTile tile) {
  if (tile.grain) return .56 / _artBounds(tile).height;
  final span = tile.isSulfur || tile == ElementTile.moltenCopper ? .80 : .70;
  return span / _artBounds(tile).longestSide;
}

Offset _materialOffset(ElementTile tile) {
  final inset = switch (tile) {
    ElementTile.salt || ElementTile.semi || ElementTile.crystal => .05,
    ElementTile.lead ||
    ElementTile.copperIngot ||
    ElementTile.gold ||
    ElementTile.tin => .11,
    ElementTile.iron ||
    ElementTile.warpedIron ||
    ElementTile.copperOre ||
    ElementTile.silver => .08,
    _ => .065,
  };
  return Offset(-inset, inset) +
      (const Offset(.5, .5) - _artBounds(tile).center) * _materialScale(tile);
}

Widget _materialFace(ElementTile tile) {
  if (tile == ElementTile.salt) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        0,
        1.08,
        0,
        0,
        70,
        0,
        1.23,
        0,
        0,
        25,
        0,
        1.24,
        0,
        0,
        6,
        0,
        0,
        0,
        1,
        0,
      ]),
      child: boardIcon(ElementTile.sulfur),
    );
  }
  if (tile.grain) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        .73,
        0,
        0,
        0,
        68,
        0,
        .73,
        0,
        0,
        63,
        0,
        0,
        .73,
        0,
        57,
        0,
        0,
        0,
        1,
        0,
      ]),
      child: Transform.scale(scaleX: 1.08, child: boardIcon(tile)),
    );
  }
  if (tile.isSulfur) {
    const golden = ColorFilter.matrix([
      .95,
      0,
      0,
      0,
      0,
      0,
      .78,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]);
    const kindled = ColorFilter.matrix([
      .95,
      0,
      0,
      0,
      0,
      0,
      .55,
      0,
      0,
      -77,
      0,
      .22,
      0,
      0,
      -24,
      0,
      0,
      0,
      1,
      0,
    ]);
    return ColorFiltered(
      colorFilter: tile == ElementTile.kindled ? kindled : golden,
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          2,
          0,
          0,
          0,
          -162,
          0,
          1.62,
          0,
          0,
          -4,
          0,
          0,
          .85,
          0,
          24,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: boardIcon(ElementTile.sulfur),
      ),
    );
  }
  final icon = boardIcon(tile);
  return tile.isPhosphorus
      ? CustomPaint(foregroundPainter: _PhosphorusGlow(tile), child: icon)
      : icon;
}

class _Reflection extends CustomPainter {
  _Reflection(this.from, this.to, this.pitch, this.progress)
    : super(repaint: progress);
  final Animation<double>? progress;
  final Offset from, to;
  final double pitch;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final direction = (to - from) / (to - from).distance;
    for (final (width, color) in [
      (.065, Colors.white),
      (.032, const Color(0xff516778)),
    ]) {
      pen
        ..color = color
        ..strokeWidth = pitch * width;
      canvas.drawLine(
        from + direction * pitch * .32,
        to - direction * pitch * .38,
        pen,
      );
      canvas.drawArc(
        Rect.fromCircle(center: to, radius: pitch * .39),
        math.pi * .27,
        math.pi * 1.46,
        false,
        pen,
      );
    }
    if (progress case final animation?) {
      final t = const Interval(.26, .82).transform(animation.value);
      if (t <= 0 || t >= 1) return;
      final at = Offset.lerp(from, to, t)!;
      final radius = pitch * .21 * math.sin(math.pi * t);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.scale(radius);
      canvas.drawPath(
        _ImpactLight.star,
        pen
          ..strokeWidth = .20
          ..color = const Color(0xff516778),
      );
      canvas.drawPath(
        _ImpactLight.star,
        pen
          ..style = PaintingStyle.fill
          ..color = Colors.white,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Reflection old) =>
      old.from != from ||
      old.to != to ||
      old.pitch != pitch ||
      old.progress != progress;
}

class _CardArrow extends CustomPainter {
  const _CardArrow(this.start, this.end, this.pitch);
  final Offset start, end;
  final double pitch;
  @override
  void paint(Canvas canvas, Size size) {
    final direction = (end - start) / (end - start).distance;
    final across = Offset(-direction.dy, direction.dx);
    final tip = end;
    final neck = tip - direction * (pitch * .28);
    final tail = start + direction * (pitch * .30);
    final arrow = Path()
      ..addPolygon([
        tail - across * (pitch * .045),
        neck - across * (pitch * .045),
        neck - across * (pitch * .145),
        tip,
        neck + across * (pitch * .145),
        neck + across * (pitch * .045),
        tail + across * (pitch * .045),
      ], true);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = paper
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = pitch * .065,
    );
    canvas.drawPath(arrow, Paint()..color = rust);
  }

  @override
  bool shouldRepaint(_CardArrow old) =>
      start != old.start || end != old.end || pitch != old.pitch;
}

void _paintGuideHand(
  Canvas canvas,
  Size size,
  Artwork artwork,
  Offset target,
  double pitch,
  List<Offset> occupied, {
  HintTail? tail,
}) {
  const sides = {
    HintTail.top: Offset(0, 1),
    HintTail.left: Offset(1, 0),
    HintTail.right: Offset(-1, 0),
    HintTail.bottom: Offset(0, -1),
  };
  for (final side in sides.entries) {
    if (side.key == tail) continue;
    final direction = side.value;
    final center = target + direction * (pitch * .84);
    final vertical = direction.dx == 0;
    final bounds = Rect.fromCenter(
      center: center,
      width: pitch * (vertical ? .36 : .62),
      height: pitch * (vertical ? .62 : .36),
    );
    if (!(Offset.zero & size).contains(bounds.topLeft) ||
        !(Offset.zero & size).contains(bounds.bottomRight) ||
        occupied.any(
          (cell) => bounds.overlaps(
            Rect.fromCenter(center: cell, width: pitch, height: pitch),
          ),
        )) {
      continue;
    }
    final tip = target + direction * (pitch * .56);
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(direction.direction - math.pi / 2);
    artwork.paint(canvas, Art.hand, scale: pitch / 100);
    canvas.restore();
    return;
  }
}

class _InkPath extends CustomPainter {
  const _InkPath(
    this.points,
    this.tail,
    this.occupied,
    this.filling,
    this.pitch,
    this.artwork,
  );
  final List<Offset> points;
  final HintTail? tail;
  final List<Offset> occupied;
  bool get guide => tail != null;
  final bool filling;
  final Artwork artwork;
  final double pitch;
  @override
  void paint(Canvas c, Size s) {
    if (points.isEmpty) return;
    final pen = Paint()
      ..color = guide ? rust.withValues(alpha: .72) : ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = guide ? 2.8 : 4;
    if (points.length > 1) {
      final line = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        final end = filling && i == points.length - 1
            ? Offset.lerp(points[i - 1], points[i], .36)!
            : points[i];
        line.lineTo(end.dx, end.dy);
      }
      c.drawPath(line, pen);
    }
    final guidedTap = guide && points.length == 1;
    c.drawCircle(points.first, pitch * (guidedTap ? .41 : .23), pen);
    if (guide) {
      _paintGuideHand(c, s, artwork, points.first, pitch, occupied, tail: tail);
    }
    if (guide && !filling && points.length > 1) {
      final a = points.first, b = points[1], delta = b - a;
      final dir = delta / delta.distance,
          mid = a + delta * .52,
          perp = Offset(-dir.dy, dir.dx);
      c.drawLine(mid, mid - dir * 9 + perp * 5, pen);
      c.drawLine(mid, mid - dir * 9 - perp * 5, pen);
    }
  }

  @override
  bool shouldRepaint(_InkPath old) => true;
}
