part of 'campaign_page.dart';

class _CurrentStopRing extends CustomPainter {
  const _CurrentStopRing(this.chapter);
  final ChapterPainting? chapter;

  static const padding = EdgeInsets.all(10);

  @override
  void paint(Canvas canvas, Size size) {
    final rim = padding.deflateRect(Offset.zero & size).inflate(3.2);
    final ink = Paint()
      ..color = chapter?.accent ?? const Color(0xBB98532F)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.3;
    if (chapter != null) {
      canvas.drawOval(rim, ink);
      return;
    }
    canvas.drawArc(rim, .27, 3.8, false, ink);
    canvas.drawArc(rim.deflate(.6), 4.38, 1.72, false, ink);
  }

  @override
  bool shouldRepaint(_CurrentStopRing oldDelegate) =>
      oldDelegate.chapter != chapter;
}

const _pathCardIconSize = 34.0;
final _pathSubtitleStyle = labelType.copyWith(
  fontSize: 21,
  height: 1.12,
  letterSpacing: .15,
);
const _mapHeaderGap = 12.0;
const _trailFadeDepth = 34.0;

double _mountainBand(double viewportHeight, double remaining) =>
    math.min(48.0, viewportHeight * .075) *
    (remaining / _trailFadeDepth).clamp(0.0, 1.0);

class _IllustratedRoute {
  static const _pathPoses = {
    PuzzleScene.winter025: Art.walkingMagician,
    PuzzleScene.archive051: Art.walkingPopess,
    PuzzleScene.orchard076: Art.walkingEmpress,
    PuzzleScene.bridge101: Art.walkingEmperor,
    PuzzleScene.foundry121: Art.walkingPope,
    PuzzleScene.justice181: Art.walkingJustice,
    PuzzleScene.hermit201: Art.walkingHermit,
    PuzzleScene.wheel221: Art.walkingWheel,
    PuzzleScene.chariot161: Art.walkingChariot,
    PuzzleScene.lovers141: Art.walkingLovers,
  };

  _IllustratedRoute(this.viewport, List<PuzzleDefinition> puzzles)
    : entrances = {
        for (final (index, puzzle) in puzzles.indexed)
          if (index > 0 && _pathPoses[puzzle.scene] != null)
            index: _pathPoses[puzzle.scene]!,
      },
      width = math.min(viewport.width, CampaignStyle.maxWidth),
      phaseSpacing = math.min(
        CampaignStyle.phaseSpacing,
        math.max(
          CampaignStyle.minimumPhaseSpacing,
          viewport.height * CampaignStyle.phaseSpacingFraction,
        ),
      ),
      lowerMargin = (viewport.height * .22).clamp(
        math.min(72, viewport.height / 2),
        CampaignStyle.lowerMargin,
      ) {
    height = math.max(
      viewport.height,
      lowerMargin +
          CampaignStyle.upperMargin +
          phaseSpacing * (puzzles.length - 1),
    );
    const landmarks = [.46, .68, .45];
    stops = [
      for (var index = 0; index < puzzles.length; index++)
        Offset(
          index < landmarks.length
              ? width * landmarks[index]
              : width / 2 +
                    math.sin(index * 1.55 - .33) * math.min(width * .13, 64),
          height - lowerMargin - index * phaseSpacing,
        ),
    ];
  }

  final Size viewport;
  final Map<int, Art> entrances;

  double visibleTop(ScrollController scroll) =>
      height - viewport.height - (scroll.hasClients ? scroll.offset : 0);

  Offset bendAfter(int index) {
    final midpoint = Offset.lerp(stops[index], stops[index + 1], .48)!;
    if (entrances.containsKey(index + 1)) {
      return Offset(
        math.min(midpoint.dx + width * .20, width * .64),
        midpoint.dy,
      );
    }
    return midpoint + Offset(width * (index.isEven ? .095 : -.078), 0);
  }

  double depthAt(double y, double visibleTop) =>
      ((y - visibleTop) / (viewport.height - lowerMargin)).clamp(0.0, 1.0);

  Offset project(Offset point, double visibleTop) {
    final depth = depthAt(point.dy, visibleTop);
    final rise = .13 * (viewport.height - lowerMargin) * depth * (1 - depth);
    final band = _mountainBand(viewport.height, visibleTop);
    final groundDepth =
        ((point.dy - visibleTop - band) /
                math.max(1.0, viewport.height - lowerMargin - band))
            .clamp(0.0, 1.0);
    final center = width * .50;
    return Offset(center + (point.dx - center) * groundDepth, point.dy - rise);
  }

  final double width;
  final double phaseSpacing;
  final double lowerMargin;
  late final double height;
  late final List<Offset> stops;
}

class _TrailPainter extends CustomPainter {
  _TrailPainter({
    required this.chapter,
    required this.scroll,
    required this.puzzles,
    required this.progress,
    required this.titleCenter,
  }) : super(repaint: scroll);

  final ChapterPalette? chapter;
  final ScrollController scroll;
  final List<PuzzleDefinition> puzzles;
  final CampaignProgress progress;
  final double titleCenter;

  @override
  void paint(Canvas canvas, Size size) {
    if (!scroll.hasClients || !scroll.position.hasContentDimensions) return;
    final viewportHeight = scroll.position.viewportDimension;
    if (viewportHeight <= 0) return;
    final route = _IllustratedRoute(Size(size.width, viewportHeight), puzzles);
    final viewportTop = size.height - viewportHeight;
    final mapInset = (size.width - route.width) / 2;
    final visibleTop = scroll.position.maxScrollExtent - scroll.offset;
    final visibleBottom = visibleTop + viewportHeight;
    final title = Offset(titleCenter - mapInset, -_mapHeaderGap - 12);
    final titleReveal = (1 - visibleTop / _trailFadeDepth).clamp(0.0, 1.0);
    final fadeTop =
        visibleTop +
        _mountainBand(viewportHeight, visibleTop) -
        titleReveal * (_mapHeaderGap + _trailFadeDepth + 24);
    final first = route.stops.first;
    final points = [
      Offset(route.width * .075, first.dy + route.lowerMargin * .32),
      for (final (i, stop) in route.stops.indexed) ...[
        route.project(stop, visibleTop),
        if (i + 1 < route.stops.length)
          route.project(route.bendAfter(i), visibleTop),
      ],
      Offset(title.dx, title.dy + 38),
    ];

    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, viewportTop + title.dy, size.width, size.height),
    );
    canvas.translate(mapInset, viewportTop - visibleTop);
    for (var i = 0; i < points.length - 1; i++) {
      final from = points[i];
      final to = points[i + 1];
      if (to.dy > visibleBottom + 22) continue;
      if (from.dy < fadeTop - 14) break;
      final last = i == points.length - 2;
      final span = (to - from).distance / 3;
      Offset handle(Offset direction) =>
          direction * (span / math.max(1.0, direction.distance));
      final incoming = i == 0 ? Offset(to.dx - from.dx, 0) : to - points[i - 1];
      final outgoing = last ? const Offset(0, -1) : points[i + 2] - from;
      final c1 = from + handle(incoming);
      final c2 = to - handle(outgoing);
      final segment = Path()
        ..moveTo(from.dx, from.dy)
        ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, to.dx, to.dy);
      if (last) segment.lineTo(title.dx, title.dy);
      _drawTrail(
        canvas,
        segment,
        chapter: chapter,
        bottom: visibleBottom,
        cleared: i > 0 && progress.cleared((i - 1) ~/ 2),
        leadIn: i == 0,
        fadeTop: fadeTop,
        depthAt: (y) => route.depthAt(y, visibleTop),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrailPainter oldDelegate) =>
      oldDelegate.chapter != chapter ||
      oldDelegate.progress != progress ||
      oldDelegate.titleCenter != titleCenter ||
      oldDelegate.puzzles != puzzles ||
      oldDelegate.scroll != scroll;
}

void _drawTrail(
  Canvas canvas,
  Path segment, {
  required ChapterPalette? chapter,
  required bool cleared,
  required bool leadIn,
  required double fadeTop,
  required double bottom,
  required double Function(double) depthAt,
}) {
  Paint wash(Color color) {
    final clear = color.withValues(alpha: 0);
    final span = math.max(bottom - fadeTop, 1.0);
    return Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, fadeTop),
        Offset(0, fadeTop + span),
        [clear, color, color, chapter == null ? color : clear],
        [0, math.min(10 / span, .25), 1 - math.min(60 / span, .25), 1],
      );
  }

  final soil = wash(
    chapter != null
        ? Color.lerp(chapter.mist, chapter.accent, cleared ? .48 : .23)!
        : cleared
        ? const Color(0xB5BE9668)
        : const Color(0xAADEC399),
  );
  final shoulder =
      wash(chapter?.accent.withValues(alpha: .52) ?? const Color(0x555F533D))
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.1;
  final paleInk = wash(chapter?.mist ?? const Color(0xB4F9EACB))
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final grain = wash(const Color(0xA48D734F))
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  for (final metric in segment.computeMetrics()) {
    final left = <Offset>[];
    final right = <Offset>[];
    final edgeMarks = Path();
    final flecks = Path();
    final wornGround = Path();
    final count = (metric.length / 3.5).ceil();
    for (var i = 0; i <= count; i++) {
      final tangent = metric.getTangentForOffset(metric.length * i / count)!;
      final p = tangent.position;
      final normal = Offset(-tangent.vector.dy, tangent.vector.dx);
      final depth = depthAt(p.dy);
      final emergence = leadIn
          ? (metric.length * i / count / 27).clamp(0.0, 1.0)
          : 1.0;
      final width = (.72 + 13 * depth * depth) * emergence;
      final edge = chapter != null
          ? 0.0
          : width *
                (.07 * math.sin(p.dy * .18) +
                    .045 * math.sin(p.dx * .53 + p.dy * .31));
      left.add(p - normal * (width + edge));
      right.add(p + normal * (width - edge * .6));
      if (i == 0) continue;
      if (chapter != null) {
        if (i == 1) {
          edgeMarks.moveTo(right.first.dx, right.first.dy);
          final start = Offset.lerp(left.first, right.first, .16)!;
          wornGround.moveTo(start.dx, start.dy);
        }
        edgeMarks.lineTo(right[i].dx, right[i].dy);
        final stripe = Offset.lerp(left[i], right[i], .16)!;
        wornGround.lineTo(stripe.dx, stripe.dy);
        continue;
      }
      if (math.sin(p.dy * .12) + math.cos(p.dx * .21) > -.15) {
        edgeMarks.moveTo(right[i - 1].dx, right[i - 1].dy);
        edgeMarks.lineTo(right[i].dx, right[i].dy);
      }
      final past = Offset.lerp(left[i - 1], right[i - 1], .24)!;
      final here = Offset.lerp(left[i], right[i], .24)!;
      if (depth > .18 && math.sin(p.dy * .057 + p.dx * .034) > -.25) {
        wornGround.moveTo(past.dx, past.dy);
        wornGround.lineTo(here.dx, here.dy);
      }
      if (depth > .25 && i % 3 == 1) {
        final side = math.sin(p.dy * .81 + p.dx * .27);
        final start = p + normal * (width * side);
        final end = start + tangent.vector * depth * (1.1 + side.abs() * 2.4);
        flecks.moveTo(start.dx, start.dy);
        flecks.lineTo(end.dx, end.dy);
      }
    }
    canvas.drawPath(
      Path()..addPolygon([...left, ...right.reversed], true),
      soil,
    );
    canvas.drawPath(edgeMarks, shoulder);
    canvas.drawPath(wornGround, paleInk);
    canvas.drawPath(flecks, grain);
  }
}
