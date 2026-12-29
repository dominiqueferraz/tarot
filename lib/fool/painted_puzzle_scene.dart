import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../visuals.dart' show GameViewport, paper;
import 'chapter_painting.dart';
import 'chapter_panorama.dart';

typedef _GameplayStage = ({Rect stage, Rect window, Rect? header});

class PaintedPuzzleScene extends StatelessWidget {
  const PaintedPuzzleScene({
    required this.level,
    required this.hasStars,
    super.key,
  });

  static const aspectRatio = 1.85;

  final int level;
  final bool hasStars;

  @override
  Widget build(BuildContext context) {
    final panorama = ChapterPanorama.forLevel(level);
    final crop = panorama.previewCrop(hasStars: hasStars);
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: ColoredBox(
        color: panorama.paperColor,
        child: FittedBox(
          child: SizedBox.fromSize(
            size: crop.size,
            child: Stack(
              children: [
                Positioned.fromRect(
                  rect: (Offset.zero & ChapterPanorama.sheet).shift(
                    -crop.topLeft,
                  ),
                  child: Image.asset(
                    panorama.assetFor(false),
                    fit: BoxFit.cover,
                    filterQuality: ChapterPanorama.sampling,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GameplayPainting extends StatefulWidget {
  const GameplayPainting({
    required this.level,
    required this.artAnchor,
    required this.landscape,
    required this.headerAnchor,
    required this.trayAnchor,
    required this.child,
    super.key,
  });

  ChapterPanorama get panorama => ChapterPanorama.forLevel(level);
  String get asset => panorama.assetFor(landscape);
  ChapterPainting get chapter => panorama.chapter;
  final int level;
  final GlobalKey artAnchor;
  final bool landscape;
  final GlobalKey headerAnchor;
  final GlobalKey trayAnchor;
  final Widget child;

  @override
  State<GameplayPainting> createState() => _GameplayPaintingState();
}

class _GameplayPaintingState extends State<GameplayPainting> {
  final _world = GlobalKey();
  final _layout = ValueNotifier<_GameplayStage?>(null);
  void _checkLayout(Duration _) {
    if (!mounted) return;
    final box = _world.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize) _layout.value = _stage(box.size);
  }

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
    _layout.dispose();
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
    WidgetsBinding.instance.addPostFrameCallback(_checkLayout);
    final image = _picture?.image;
    final chapter = widget.chapter;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: paper,
        child: Stack(
          key: _world,
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    chapter.sky,
                    widget.panorama.paperColor,
                    chapter.ground,
                  ],
                  stops: const [0, .35, 1],
                ),
              ),
            ),
            if (image != null)
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _SceneryPainter(
                      image,
                      _stage,
                      widget.panorama,
                      _layout,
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

class _SceneryPainter extends CustomPainter {
  _SceneryPainter(this.image, this.stage, this.panorama, Listenable layout)
    : super(repaint: layout);
  final ChapterPanorama panorama;

  final ui.Image image;
  final _GameplayStage? Function(Size) stage;

  @override
  void paint(Canvas canvas, Size size) {
    final anchor = stage(size);
    if (size.isEmpty || anchor == null || anchor.stage.isEmpty) return;
    final scene = panorama;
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
  }

  @override
  bool shouldRepaint(_SceneryPainter oldDelegate) =>
      image != oldDelegate.image ||
      panorama != oldDelegate.panorama ||
      stage != oldDelegate.stage;
}
