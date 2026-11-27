import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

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
  const PaintedPuzzleScene({required this.scene, super.key});

  static const aspectRatio = 1.85;

  static String assetFor(PuzzleScene scene) =>
      'assets/art/launch/${scene.name}.webp';

  final PuzzleScene scene;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(9),
    child: Image.asset(
      assetFor(scene),
      fit: BoxFit.cover,
      alignment: const Alignment(0, .36),
      excludeFromSemantics: true,
    ),
  );
}

class GameplayPainting extends StatefulWidget {
  const GameplayPainting({
    required this.scene,
    required this.artAnchor,
    required this.titleAnchor,
    required this.trayAnchor,
    required this.feedback,
    required this.animation,
    required this.child,
    super.key,
  });

  static String assetFor(PuzzleScene scene) =>
      'assets/art/gameplay/${scene.name}.webp';

  final PuzzleScene scene;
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
        : Rect.fromLTWH(0, 0, size.width, board.dy + BoardStyle.trayInset);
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
                    painter: _SceneryPainter(image, composition, _stage),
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
    this.zoomPortrait = false,
  });

  static const imageAspectRatio = 944 / 1680;

  final Rect foreground;
  final Map<TargetLabel, Rect> goals;
  final Rect foolHead;
  final bool zoomPortrait;

  static GameplayComposition forScene(PuzzleScene scene) =>
      _gameplayCompositions[scene]!;

  double sceneHeightFor(double width) =>
      width / imageAspectRatio * foreground.height;

  Rect headBoundsIn(Rect painting) => _inImage(foolHead, painting);

  Rect place(
    Size image,
    Rect stage,
    Rect window, {
    bool portrait = false,
    Rect? title,
  }) {
    var painting = _place(image, stage, window, portrait: portrait);
    final clearance = title?.inflate(10);
    final head = headBoundsIn(painting);
    if (clearance != null && head.overlaps(clearance)) {
      painting = painting.shift(Offset(0, clearance.bottom - head.top));
    }
    if (!portrait) return painting;

    final foregroundBottom = _inImage(foreground, painting).bottom;
    final drop = math.min(18.0, math.max(0.0, stage.bottom - foregroundBottom));
    final lowered = painting.shift(Offset(0, drop));
    return clearance != null && headBoundsIn(lowered).overlaps(clearance)
        ? painting
        : lowered;
  }

  Rect _place(Size image, Rect stage, Rect window, {required bool portrait}) {
    final focus = _inImage(foreground, Offset.zero & image);
    final widthScale = window.width / image.width;
    if (portrait) {
      final top = math.min(
        window.top,
        stage.bottom - focus.bottom * widthScale,
      );
      final goalTop = goals.values.fold(
        1.0,
        (top, goal) => math.min(top, goal.top),
      );
      if (top + goalTop * image.height * widthScale >=
          stage.top - BoardStyle.headingStatusHeight) {
        return Offset(window.left, top) & (image * widthScale);
      }
      if (zoomPortrait) {
        final scale = math.min(
          (window.width - 4) / focus.width,
          (stage.bottom - window.top) / focus.bottom,
        );
        if (scale > widthScale) {
          final left = (window.center.dx - focus.center.dx * scale).clamp(
            window.right - image.width * scale,
            window.left,
          );
          return Offset(left, window.top) & (image * scale);
        }
      }
    }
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
  const _SceneryPainter(this.image, this.composition, this.stage);

  final ui.Image image;
  final GameplayComposition composition;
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
