import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../artwork.dart';
import '../visuals.dart' show BoardStyle, GameViewport, PaperSurface, paper;
import 'chapter_painting.dart';
import 'chapter_panorama.dart';
import 'puzzle_definition.dart';

part 'gameplay_compositions.dart';

typedef _GameplayStage = ({Rect stage, Rect window, Rect? header});

typedef PaintedTargetFeedback = ({
  TargetKind kind,
  double progress,
  double pulse,
});

class PaintedPuzzleScene extends StatelessWidget {
  const PaintedPuzzleScene({
    required this.scene,
    this.level,
    required this.artwork,
    super.key,
  });

  static const aspectRatio = 1.85;

  final PuzzleScene scene;
  final int? level;
  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final chapter = ChapterPainting.forLevel(level ?? 0);
    if (chapter != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: ColoredBox(
          color: ChapterPanorama.forLevel(level!).paperColor,
          child: Image.asset(
            chapter.asset(level!),
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
        ),
      );
    }
    final composition = GameplayComposition.forScene(scene);
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Positioned.fromRect(
                rect: composition.previewPainting(constraints.biggest),
                child: Image.asset(
                  GameplayPainting.assetFor(scene),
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
      composition.paintCharacter(canvas, artwork, Offset.zero & size);

  @override
  bool shouldRepaint(_PreviewFoolPainter oldDelegate) =>
      composition != oldDelegate.composition || artwork != oldDelegate.artwork;
}

class GameplayPainting extends StatefulWidget {
  const GameplayPainting({
    required this.scene,
    this.level,
    required this.artwork,
    required this.artAnchor,
    required this.landscape,
    required this.headerAnchor,
    required this.trayAnchor,
    this.feedback = noFeedback,
    this.animation,
    required this.child,
    super.key,
  });

  static Map<TargetLabel, PaintedTargetFeedback> noFeedback() => const {};

  ChapterPanorama? get panorama =>
      chapter == null ? null : ChapterPanorama.forLevel(level!);
  String get asset => panorama?.assetFor(landscape) ?? assetFor(scene);
  ChapterPainting? get chapter => ChapterPainting.forLevel(level ?? 0);

  static String assetFor(PuzzleScene scene) =>
      'assets/art/scenes/${scene.name}-plate.webp';

  final PuzzleScene scene;
  final int? level;
  final Artwork artwork;
  final GlobalKey artAnchor;
  final bool landscape;
  final GlobalKey headerAnchor;
  final GlobalKey trayAnchor;
  final Map<TargetLabel, PaintedTargetFeedback> Function() feedback;
  final Listenable? animation;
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
    if (widget.asset != oldWidget.asset) _resolve();
  }

  void _resolve() {
    final stream = AssetImage(widget.asset)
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
    final headerBox = widget.headerAnchor.currentContext?.findRenderObject();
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
    final window = Rect.fromLTWH(0, 0, size.width, board.dy);
    final header = headerBox is RenderBox && headerBox.hasSize
        ? headerBox.localToGlobal(Offset.zero, ancestor: world) & headerBox.size
        : null;
    return (stage: stage, window: window, header: header);
  }

  @override
  Widget build(BuildContext context) {
    MediaQuery.paddingOf(context);
    final composition = widget.chapter == null
        ? GameplayComposition.forScene(widget.scene)
        : null;
    final image = _picture?.image;
    final chapter = widget.chapter;
    final evening =
        chapter == null &&
        (widget.scene == PuzzleScene.nightFishing ||
            widget.scene == PuzzleScene.landingLight);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: evening ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: paper,
        child: Stack(
          key: _world,
          fit: StackFit.expand,
          children: [
            if (chapter != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      chapter.sky,
                      widget.panorama!.paperColor,
                      chapter.ground,
                    ],
                    stops: const [0, .35, 1],
                  ),
                ),
              )
            else if (widget.scene.hasLandscapePainting)
              const PaperSurface(child: SizedBox.expand()),
            if (image != null)
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _SceneryPainter(
                      image,
                      composition,
                      widget.artwork,
                      _stage,
                      widget.panorama,
                    ),
                  ),
                ),
              ),
            if (composition != null &&
                image != null &&
                widget.animation != null)
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _GoalLightPainter(
                      composition,
                      Size(image.width.toDouble(), image.height.toDouble()),
                      _stage,
                      widget.feedback,
                      widget.animation!,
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
    required this.foolLeft,
    this.foolLight,
    this.framingTop,
    this.character = Art.fool,
    this.imageAspectRatio = _portraitAspect,
  });

  static const _portraitAspect = 944 / 1680;
  final double imageAspectRatio;

  bool get isLandscape => imageAspectRatio > 1;

  final Rect foreground;
  final Map<TargetLabel, Rect> goals;
  final Rect foolHead;
  final double foolFeet;
  final double foolLeft;
  final Color? foolLight;
  final Art character;

  final double? framingTop;

  double get _subjectTop => framingTop ?? foolHead.top;
  double get _subjectCenter => (_subjectTop + foolFeet) / 2;

  static GameplayComposition forScene(PuzzleScene scene) {
    if (scene.hasLandscapePainting) {
      const aspect = 3 / 2;
      const stageHeight = .19 * aspect / _portraitAspect;
      final figure = _landscapeFigurePlacements[scene]!;
      final top = figure.feet - figure.height;
      return GameplayComposition(
        Rect.fromLTRB(0, top - .035, 1, figure.feet + .035),
        {},
        foolHead: Rect.fromLTWH(
          figure.left,
          top,
          figure.height * .8,
          figure.height * .25,
        ),
        foolFeet: figure.feet,
        foolLeft: figure.left,
        character: scene.isFoundry
            ? Art.pope
            : scene.isBridge
            ? Art.emperor
            : scene.isArchive
            ? Art.archivist
            : Art.empress,
        framingTop: figure.feet - stageHeight,
        imageAspectRatio: aspect,
      );
    }
    if (!scene.isWinter) return _gameplayCompositions[scene]!;
    final archive = scene == PuzzleScene.winter050;
    const archiveSign = Rect.fromLTWH(.38, .296, .106, .064);
    final figure = _winterFigurePlacements[scene]!;
    final top = figure.feet - figure.height;
    return GameplayComposition(
      Rect.fromLTRB(
        .005,
        archive ? .286 : math.min(.32, top - .03),
        .99,
        figure.feet + .025,
      ),
      archive ? const {TargetLabel.harbourLamp: archiveSign} : const {},
      foolHead: Rect.fromLTWH(
        figure.left,
        top,
        figure.height * .8,
        figure.height * .25,
      ),
      foolFeet: figure.feet,
      foolLeft: figure.left,
      framingTop: archive ? archiveSign.top : null,
      character: Art.magician,
    );
  }

  double get _subjectHeight {
    final center = _subjectCenter;
    var extent = (foolFeet - _subjectTop) / 2;
    for (final goal in goals.values) {
      extent = math.max(
        extent,
        math.max(center - goal.top, goal.bottom - center),
      );
    }
    return 2 * extent;
  }

  Rect headBoundsIn(Rect painting) {
    final figure = _foolBounds(painting);
    return _inImage(const Rect.fromLTRB(.02, 0, .82, .25), figure);
  }

  Rect _foolBounds(Rect painting) {
    final height = (foolFeet - foolHead.top) * painting.height;
    return Rect.fromLTWH(
      painting.left + foolLeft * painting.width,
      painting.top + foolHead.top * painting.height,
      height * character.rasterSize.aspectRatio,
      height,
    );
  }

  Rect previewPainting(Size window) {
    final height = window.width / imageAspectRatio;
    final centeredTop = window.height / 2 - foreground.center.dy * height;
    final groundTop = window.height - (foolFeet + .025) * height;
    final top = math
        .min(centeredTop, groundTop)
        .clamp(math.min(0.0, window.height - height), 0.0);
    return Rect.fromLTWH(0, top.toDouble(), window.width, height);
  }

  void paintCharacter(Canvas canvas, Artwork artwork, Rect painting) {
    final figure = _foolBounds(painting);
    final sprite = character;
    sprite.paintFooting(canvas, figure);
    final scale = figure.height / sprite.rasterSize.height;
    final pivot = sprite.pivot * scale;
    artwork.paint(
      canvas,
      sprite,
      origin: figure.topLeft + pivot,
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

  Rect place(Size image, Rect stage, Rect window, {Rect? header}) {
    final top = header?.bottom ?? stage.top;
    final midpoint = (top + window.bottom) / 2;
    final fullHeight = image.height * window.width / image.width;
    final height = math.min(
      fullHeight,
      math.max(1.0, window.bottom - top - 2 * BoardStyle.spacing) /
          _subjectHeight,
    );
    final width = height * image.aspectRatio;
    return Rect.fromLTWH(
      window.center.dx - width / 2,
      midpoint - _subjectCenter * height,
      width,
      height,
    );
  }

  Rect _inImage(Rect fraction, Rect image) => Rect.fromLTWH(
    image.left + fraction.left * image.width,
    image.top + fraction.top * image.height,
    fraction.width * image.width,
    fraction.height * image.height,
  );
}

class _SceneryPainter extends CustomPainter {
  const _SceneryPainter(
    this.image,
    this.composition,
    this.artwork,
    this.stage,
    this.panorama,
  );
  final ChapterPanorama? panorama;

  final ui.Image image;
  final GameplayComposition? composition;
  final Artwork artwork;
  final _GameplayStage? Function(Size) stage;

  @override
  void paint(Canvas canvas, Size size) {
    final anchor = stage(size);
    if (size.isEmpty || anchor == null || anchor.stage.isEmpty) return;
    if (panorama case final scene?) {
      final rect = GameViewport.isLarge(size)
          ? scene.stageFrame(anchor.stage, size)
          : scene.frame(
              anchor.header ?? anchor.stage.topLeft & Size.zero,
              anchor.window,
              centerX: anchor.stage.center.dx,
            );
      if (!rect.isEmpty) {
        scene.paint(
          canvas,
          image,
          rect,
          viewport: size,
          subjectWidth: anchor.stage.width,
        );
      }
      return;
    }
    final composition = this.composition!;
    final source = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final painting = composition.place(
      source.size,
      anchor.stage,
      anchor.window,
      header: anchor.header,
    );
    final brush = Paint()
      ..isAntiAlias = false
      ..filterQuality = FilterQuality.medium;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (composition.isLandscape) {
      canvas.saveLayer(painting, Paint());
      canvas.drawImageRect(image, source, painting, brush);
      canvas.drawRect(
        painting,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(
            painting.topCenter,
            painting.bottomCenter,
            const [
              Color(0x00FFFFFF),
              Color(0xFFFFFFFF),
              Color(0xFFFFFFFF),
              Color(0x00FFFFFF),
            ],
            [0, .14, math.max(.87, composition.foolFeet + .025), 1],
          ),
      );
      canvas.restore();
      composition.paintCharacter(canvas, artwork, painting);
      canvas.restore();
      return;
    }
    if (painting.left > 0.01) {
      _paintArchive(canvas, image, painting, size.width);
      composition.paintCharacter(canvas, artwork, painting);
      canvas.restore();
      return;
    }
    canvas.drawImageRect(image, source, painting, brush);
    if (painting.top > 0) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, source.width, 1),
        Rect.fromLTRB(painting.left, 0, painting.right, painting.top),
        brush,
      );
    }
    if (painting.bottom < size.height) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, source.height - 1, source.width, 1),
        Rect.fromLTRB(
          painting.left,
          painting.bottom,
          painting.right,
          size.height,
        ),
        brush,
      );
    }
    composition.paintCharacter(canvas, artwork, painting);
    canvas.restore();
  }

  static void _paintArchive(
    Canvas canvas,
    ui.Image image,
    Rect rect,
    double width,
  ) {
    final bleed = (rect.height * .34).clamp(36.0, 110.0);
    final panorama = Rect.fromLTRB(
      0,
      rect.top - bleed,
      width,
      rect.bottom + bleed,
    );
    final transform = Matrix4.identity()
      ..translateByDouble(rect.left, rect.top, 0, 1)
      ..scaleByDouble(
        rect.width / image.width,
        rect.height / image.height,
        1,
        1,
      );
    final shader = ui.ImageShader(
      image,
      TileMode.clamp,
      TileMode.clamp,
      transform.storage,
      filterQuality: FilterQuality.medium,
    );
    void mask(Rect area, double length) {
      const white = Color(0xFFFFFFFF);
      const clear = Color(0x00FFFFFF);
      final d = length / area.height;
      canvas.drawRect(
        area,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(
            area.topCenter,
            area.bottomCenter,
            const [
              clear,
              Color(0x23FFFFFF),
              Color(0xD8FFFFFF),
              white,
              white,
              Color(0xD8FFFFFF),
              Color(0x23FFFFFF),
              clear,
            ],
            [0, d * .25, d * .75, d, 1 - d, 1 - d * .75, 1 - d * .25, 1],
          ),
      );
    }

    canvas.save();
    canvas.clipRect(panorama);
    canvas.saveLayer(panorama, Paint());
    final sigma = bleed * .14;
    canvas.drawRect(
      panorama,
      Paint()
        ..shader = shader
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: TileMode.clamp,
        ),
    );
    final sharp = rect.left <= 3
        ? Rect.fromLTRB(0, rect.top, width, rect.bottom)
        : rect;
    canvas.saveLayer(sharp, Paint());
    canvas.drawRect(sharp, Paint()..shader = shader);
    mask(sharp, rect.height * .09);
    if (rect.left > 3) {
      final d = (rect.left / rect.width).clamp(.01, .06);
      canvas.drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(
            rect.centerLeft,
            rect.centerRight,
            const [
              Color(0x00FFFFFF),
              Color(0xFFFFFFFF),
              Color(0xFFFFFFFF),
              Color(0x00FFFFFF),
            ],
            [0, d, 1 - d, 1],
          ),
      );
    }
    canvas.restore();
    mask(panorama, bleed + rect.height * .055);
    canvas.restore();
    canvas.restore();
    shader.dispose();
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
      header: anchor.header,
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
