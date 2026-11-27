import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../artwork.dart';
import '../design_tokens.dart';
import 'puzzle_definition.dart';

part 'gameplay_compositions.dart';

typedef _GameplayStage = ({Rect stage, Rect window, Rect? title});

typedef PaintedTargetFeedback = ({
  TargetKind kind,
  double progress,
  double pulse,
});

class PaintedPuzzleScene extends StatelessWidget {
  const PaintedPuzzleScene({
    required this.scene,
    required this.artwork,
    super.key,
  });

  static const aspectRatio = 1.85;

  static String assetFor(PuzzleScene scene) =>
      GameplayComposition.forScene(scene).hasPaintedFool
      ? GameplayPainting.assetFor(scene)
      : 'assets/art/launch/${scene.name}.webp';

  final PuzzleScene scene;
  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final composition = GameplayComposition.forScene(scene);
    final asset = assetFor(scene);
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: composition.hasPaintedFool
          ? LayoutBuilder(
              builder: (context, constraints) {
                final painting = composition.previewPainting(
                  constraints.biggest,
                );
                return Stack(
                  children: [
                    Positioned.fromRect(
                      rect: painting,
                      child: Image.asset(
                        asset,
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                        frameBuilder: (context, child, frame, _) {
                          if (frame == null) return child;
                          return CustomPaint(
                            foregroundPainter: _PreviewFoolPainter(
                              composition,
                              artwork,
                            ),
                            child: child,
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            )
          : Image.asset(
              asset,
              fit: BoxFit.cover,
              alignment: const Alignment(0, .36),
              excludeFromSemantics: true,
            ),
    );
  }
}

class _PreviewFoolPainter extends CustomPainter {
  const _PreviewFoolPainter(this.composition, this.artwork);

  final GameplayComposition composition;
  final Artwork artwork;

  @override
  void paint(Canvas canvas, Size size) =>
      composition.paintFool(canvas, artwork, Offset.zero & size);

  @override
  bool shouldRepaint(_PreviewFoolPainter oldDelegate) =>
      composition != oldDelegate.composition || artwork != oldDelegate.artwork;
}

class GameplayPainting extends StatefulWidget {
  const GameplayPainting({
    required this.scene,
    required this.artwork,
    required this.artAnchor,
    required this.titleAnchor,
    required this.trayAnchor,
    required this.feedback,
    required this.animation,
    required this.child,
    super.key,
  });

  static String assetFor(PuzzleScene scene) {
    final suffix = GameplayComposition.forScene(scene).hasPaintedFool
        ? '-plate'
        : '';
    return 'assets/art/gameplay/${scene.name}$suffix.webp';
  }

  final PuzzleScene scene;
  final Artwork artwork;
  final GlobalKey artAnchor;
  final GlobalKey titleAnchor;
  final GlobalKey trayAnchor;
  final Map<TargetLabel, PaintedTargetFeedback> Function() feedback;
  final Listenable animation;
  final Widget child;

  @override
  State<GameplayPainting> createState() => _GameplayPaintingState();
}

class _GameplayPaintingState extends State<GameplayPainting> {
  final _world = GlobalKey();
  ImageStream? _stream;
  ImageInfo? _picture;
  late final _listener = ImageStreamListener(_receiveImage);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(GameplayPainting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scene != oldWidget.scene) _resolve();
  }

  void _resolve() {
    final stream = AssetImage(GameplayPainting.assetFor(widget.scene))
        .resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _picture?.dispose();
    _picture = null;
    _stream = stream..addListener(_listener);
  }

  void _receiveImage(ImageInfo image, bool synchronousCall) {
    _picture?.dispose();
    setState(() => _picture = image);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _picture?.dispose();
    super.dispose();
  }

  _GameplayStage? _stage(Size size) {
    final world = _world.currentContext?.findRenderObject();
    final anchor = widget.artAnchor.currentContext?.findRenderObject();
    final tray = widget.trayAnchor.currentContext?.findRenderObject();
    final plaque = widget.titleAnchor.currentContext?.findRenderObject();
    if (world is! RenderBox ||
        anchor is! RenderBox ||
        tray is! RenderBox ||
        !anchor.hasSize ||
        !tray.hasSize) {
      return null;
    }
    final stage =
        anchor.localToGlobal(Offset.zero, ancestor: world) & anchor.size;
    final board = tray.localToGlobal(Offset.zero, ancestor: world);
    final window = stage.right < board.dx
        ? Rect.fromLTWH(0, 0, (stage.right + board.dx) / 2, size.height)
        : Rect.fromLTWH(0, 0, size.width, board.dy);
    final title = plaque is RenderBox && plaque.hasSize
        ? plaque.localToGlobal(Offset.zero, ancestor: world) & plaque.size
        : null;
    return (stage: stage, window: window, title: title);
  }

  @override
  Widget build(BuildContext context) {
    final composition = GameplayComposition.forScene(widget.scene);
    final image = _picture?.image;
    final evening =
        widget.scene == PuzzleScene.nightFishing ||
        widget.scene == PuzzleScene.landingLight;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: evening ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: paper,
        child: Stack(
          key: _world,
          fit: StackFit.expand,
          children: [
            if (image != null)
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _SceneryPainter(
                      image,
                      composition,
                      widget.artwork,
                      _stage,
                    ),
                  ),
                ),
              ),
            if (image != null)
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _GoalLightPainter(
                      composition,
                      Size(image.width.toDouble(), image.height.toDouble()),
                      _stage,
                      widget.feedback,
                      widget.animation,
                    ),
                  ),
                ),
              ),
            widget.child,
          ],
        ),
      ),
    );
  }
}

class GameplayComposition {
  const GameplayComposition(
    this.foreground,
    this.goals, {
    required this.foolHead,
    required this.foolFeet,
    this.foolLeft,
    this.foolShadow = 0,
    this.foolLight,
  });

  static const imageAspectRatio = 944 / 1680;

  final Rect foreground;
  final Map<TargetLabel, Rect> goals;
  final Rect foolHead;
  final double foolFeet;
  final double? foolLeft;
  final double foolShadow;
  final Color? foolLight;

  bool get hasPaintedFool => foolLeft != null;

  double get _foolCenter => (foolHead.top + foolFeet) / 2;

  static GameplayComposition forScene(PuzzleScene scene) =>
      _gameplayCompositions[scene]!;

  double sceneHeightFor(double width) =>
      width / imageAspectRatio * foreground.height;

  double portraitGapFor(double width, Iterable<TargetLabel> targets) {
    final center = _foolCenter;
    final imageHeight = width / imageAspectRatio;
    var extent = (foolFeet - foolHead.top) / 2;
    for (final label in targets) {
      final goal = goals[label];
      if (goal == null) continue;
      extent = math.max(
        extent,
        math.max(center - goal.top, goal.bottom - center),
      );
    }
    return 2 * (extent * imageHeight + BoardStyle.spacing);
  }

  Rect headBoundsIn(Rect painting) {
    if (!hasPaintedFool) return _inImage(foolHead, painting);
    final figure = _foolBounds(painting);
    return _inImage(const Rect.fromLTRB(.02, 0, .77, .28), figure);
  }

  Rect _foolBounds(Rect painting) {
    final height = (foolFeet - foolHead.top) * painting.height;
    return Rect.fromLTWH(
      painting.left + foolLeft! * painting.width,
      painting.top + foolHead.top * painting.height,
      height * Art.paintedFool.rasterSize!.aspectRatio,
      height,
    );
  }

  Rect previewPainting(Size window) {
    final height = window.width / imageAspectRatio;
    final top = (window.height / 2 - foreground.center.dy * height).clamp(
      math.min(0.0, window.height - height),
      0.0,
    );
    return Rect.fromLTWH(0, top.toDouble(), window.width, height);
  }

  void paintFool(Canvas canvas, Artwork artwork, Rect painting) {
    if (!hasPaintedFool) return;
    final figure = _foolBounds(painting);
    final scale = figure.height / Art.paintedFool.rasterSize!.height;
    const shadow = Color(0xFF332622);

    canvas.save();
    canvas.translate(figure.left, figure.bottom);
    canvas.saveLayer(
      Rect.fromLTRB(
        -figure.height * .25,
        -figure.height * .03,
        figure.width + figure.height * .25,
        figure.height * .14,
      ),
      Paint()
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: figure.height * .009,
          sigmaY: figure.height * .007,
        ),
    );
    canvas.transform(
      Float64List.fromList([
        1,
        0,
        0,
        0,
        -foolShadow,
        -.095,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        1,
      ]),
    );
    artwork.paint(
      canvas,
      Art.paintedFool,
      origin: Offset(0, -figure.height),
      scale: scale,
      opacity: .25,
      colorFilter: const ColorFilter.mode(shadow, BlendMode.srcIn),
    );
    canvas.restore();
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(figure.width * .30, 0),
        width: figure.width * .31,
        height: figure.height * .029,
      ),
      Paint()
        ..color = shadow.withValues(alpha: .38)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, figure.height * .006),
    );
    canvas.restore();

    artwork.paint(
      canvas,
      Art.paintedFool,
      origin: figure.topLeft,
      scale: scale,
      colorFilter: switch (foolLight) {
        final light? => ColorFilter.mode(light, BlendMode.modulate),
        null => null,
      },
    );
  }

  ({double top, double bottom}) foolVerticalBoundsIn(Rect painting) => (
    top: painting.top + foolHead.top * painting.height,
    bottom: painting.top + foolFeet * painting.height,
  );

  Rect place(
    Size image,
    Rect stage,
    Rect window, {
    bool portrait = false,
    Rect? title,
  }) {
    if (portrait) {
      final painted = image * (window.width / image.width);
      final midpoint = ((title?.bottom ?? stage.top) + window.bottom) / 2;
      return Offset(window.left, midpoint - _foolCenter * painted.height) &
          painted;
    }

    final painting = _placeWide(image, stage, window);
    final clearance = title?.inflate(10);
    final head = headBoundsIn(painting);
    if (clearance != null && head.overlaps(clearance)) {
      return painting.shift(Offset(0, clearance.bottom - head.top));
    }
    return painting;
  }

  Rect _placeWide(Size image, Rect stage, Rect window) {
    final focus = _inImage(foreground, Offset.zero & image);
    final cover = math.max(
      window.width / image.width,
      window.height / image.height,
    );
    final scale = math.min(
      cover,
      math.min(window.width / focus.width, stage.height / focus.height),
    );
    final painted = image * scale;
    final left = _position(
      preferred: window.center.dx - focus.center.dx * scale,
      coverStart: window.right - painted.width,
      coverEnd: window.left,
      focusStart: window.left - focus.left * scale,
      focusEnd: window.right - focus.right * scale,
    );
    final top = _position(
      preferred: stage.center.dy - focus.center.dy * scale,
      coverStart: window.bottom - painted.height,
      coverEnd: window.top,
      focusStart: stage.top - focus.top * scale,
      focusEnd: stage.bottom - focus.bottom * scale,
    );
    return Offset(left, top) & painted;
  }

  double _position({
    required double preferred,
    required double coverStart,
    required double coverEnd,
    required double focusStart,
    required double focusEnd,
  }) {
    final start = math.max(coverStart, focusStart);
    final end = math.min(coverEnd, focusEnd);
    if (start <= end) return preferred.clamp(start, end);
    if (coverStart <= coverEnd) return preferred.clamp(coverStart, coverEnd);
    return preferred.clamp(focusStart, math.max(focusStart, focusEnd));
  }

  Rect _inImage(Rect fraction, Rect image) => Rect.fromLTWH(
    image.left + fraction.left * image.width,
    image.top + fraction.top * image.height,
    fraction.width * image.width,
    fraction.height * image.height,
  );
}

class _SceneryPainter extends CustomPainter {
  const _SceneryPainter(this.image, this.composition, this.artwork, this.stage);

  final ui.Image image;
  final GameplayComposition composition;
  final Artwork artwork;
  final _GameplayStage? Function(Size) stage;

  @override
  void paint(Canvas canvas, Size size) {
    final anchor = stage(size);
    if (size.isEmpty || anchor == null || anchor.stage.isEmpty) return;
    final source = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final portrait = anchor.window.width == size.width;
    final painting = composition.place(
      source.size,
      anchor.stage,
      anchor.window,
      portrait: portrait,
      title: anchor.title,
    );
    final brush = Paint()..filterQuality = FilterQuality.medium;
    canvas.save();
    canvas.clipRect(portrait ? Offset.zero & size : anchor.window);
    if (portrait && painting.bottom < size.height) {
      _paintTerrain(
        canvas,
        size,
        source,
        painting,
        anchor.window.bottom,
        brush,
      );
    } else {
      _paintScenery(canvas, source, painting, brush);
    }
    composition.paintFool(canvas, artwork, painting);
    canvas.restore();
  }

  void _paintScenery(Canvas canvas, Rect source, Rect painting, Paint brush) {
    canvas.drawImageRect(image, source, painting, brush);
    if (painting.top <= 0) return;
    const skyFraction = .18;
    canvas.drawImageRect(
      image,
      Rect.fromLTRB(0, 0, source.right, source.height * skyFraction),
      Rect.fromLTRB(
        painting.left,
        0,
        painting.right,
        painting.top + painting.height * skyFraction,
      ),
      brush,
    );
  }

  void _paintTerrain(
    Canvas canvas,
    Size size,
    Rect source,
    Rect painting,
    double trayTop,
    Paint brush,
  ) {
    final scale = math.max(
      size.width / source.width,
      size.height / source.height,
    );
    final terrainSize = source.size * scale;
    final terrain =
        Offset(
          (size.width - terrainSize.width) / 2,
          size.height - terrainSize.height,
        ) &
        terrainSize;
    final lowerForeground = composition._inImage(
      composition.foreground,
      terrain,
    );
    final blendTop = math.min(
      painting.bottom - 1,
      math.max(trayTop, lowerForeground.bottom + 12),
    );
    final blendBottom = math.min(painting.bottom, blendTop + size.width * .22);
    final blend = Rect.fromLTRB(0, blendTop, size.width, blendBottom);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, blendTop, size.width, size.height),
      doAntiAlias: false,
    );
    canvas.drawImageRect(image, source, terrain, brush);
    canvas.restore();

    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, 0, size.width, blendTop),
      doAntiAlias: false,
    );
    _paintScenery(canvas, source, painting, brush);
    canvas.restore();

    canvas.saveLayer(blend, Paint());
    canvas.clipRect(blend, doAntiAlias: false);
    canvas.drawImageRect(image, source, painting, brush);
    canvas.drawRect(
      blend,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.linear(blend.topLeft, blend.bottomLeft, const [
          Color(0xFFFFFFFF),
          Color(0x00FFFFFF),
        ]),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SceneryPainter oldDelegate) => true;
}

class _GoalLightPainter extends CustomPainter {
  _GoalLightPainter(
    this.composition,
    this.imageSize,
    this.stage,
    this.feedback,
    Listenable animation,
  ) : super(repaint: animation);

  final GameplayComposition composition;
  final Size imageSize;
  final _GameplayStage? Function(Size) stage;
  final Map<TargetLabel, PaintedTargetFeedback> Function() feedback;

  @override
  void paint(Canvas canvas, Size size) {
    final anchor = stage(size);
    if (size.isEmpty || anchor == null || anchor.stage.isEmpty) return;
    final painting = composition.place(
      imageSize,
      anchor.stage,
      anchor.window,
      portrait: anchor.window.width == size.width,
      title: anchor.title,
    );
    for (final MapEntry(key: label, value: state) in feedback().entries) {
      final region = composition.goals[label];
      final progress = state.progress.clamp(0.0, 1.0);
      final pulse = state.pulse.clamp(0.0, 1.0);
      if (region == null || (progress == 0 && pulse == 0)) continue;
      final position = composition._inImage(region, painting);
      canvas.save();
      canvas.translate(position.center.dx, position.center.dy);
      canvas.scale(position.width / 2, position.height / 2);
      _paintFeedback(canvas, state.kind, progress, pulse);
      canvas.restore();
    }
  }

  void _paintFeedback(
    Canvas canvas,
    TargetKind kind,
    double progress,
    double pulse,
  ) {
    const bounds = Rect.fromLTRB(-1, -1, 1, 1);
    final color = switch (kind) {
      TargetKind.lantern || TargetKind.marker => const Color(0xFFFFCA65),
      TargetKind.inlet || TargetKind.barrel => const Color(0xFF6DD6CC),
      TargetKind.cord => const Color(0xFFFFE9B6),
      TargetKind.pan ||
      TargetKind.bell ||
      TargetKind.skiff => const Color(0xFFFFDA89),
    };
    if (kind == TargetKind.inlet) {
      final surface = 1 - progress * 2;
      canvas.save();
      canvas.clipPath(Path()..addOval(bounds));
      canvas.drawRect(
        Rect.fromLTRB(-1, surface, 1, 1),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: .54),
              color.withValues(alpha: .18),
            ],
          ).createShader(bounds),
      );
      canvas.restore();
    } else {
      final radius = kind == TargetKind.lantern ? 1.2 + progress * .45 : 1.2;
      final glow = Rect.fromCircle(center: Offset.zero, radius: radius);
      canvas.drawOval(
        glow,
        Paint()
          ..blendMode = BlendMode.screen
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: .75 * progress),
              color.withValues(alpha: .44 * progress),
              color.withValues(alpha: 0),
            ],
            stops: const [0, .54, 1],
          ).createShader(glow),
      );
    }
    if (pulse > 0) {
      canvas.drawOval(
        bounds.inflate(pulse * .26),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .07
          ..color = color.withValues(alpha: .62 * pulse),
      );
    }
  }

  @override
  bool shouldRepaint(_GoalLightPainter oldDelegate) => true;
}
