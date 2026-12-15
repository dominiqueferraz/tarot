import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'puzzle_definition.dart';

abstract interface class ChapterPalette {
  Color get tint;
  Color get ink;
  Color get accent;
  Color get mist;
}

enum ChapterPainting implements ChapterPalette {
  fool(
    1,
    24,
    Color(0xFFF0DED7),
    Color(0xFF633E34),
    Color(0xFF9B604E),
    Color(0xFFF8EFEB),
    Color(0xFFF8F2F0),
    Color(0xFFEBD5CE),
  ),
  magician(
    25,
    50,
    Color(0xFFEBDDEE),
    Color(0xFF503959),
    Color(0xFF805988),
    Color(0xFFF6EFF8),
    Color(0xFFF7EFF8),
    Color(0xFFE7D7E8),
  ),
  popess(
    51,
    75,
    Color(0xFFE1ECEC),
    Color(0xFF294649),
    Color(0xFF4C7678),
    Color(0xFFEDF5F4),
    Color(0xFFF1F6F6),
    Color(0xFFD6E4E4),
  ),
  empress(
    76,
    100,
    Color(0xFFE9EBDE),
    Color(0xFF41492E),
    Color(0xFF6B794C),
    Color(0xFFF4F5EB),
    Color(0xFFF6F6EF),
    Color(0xFFE0E2D4),
  ),
  emperor(
    101,
    120,
    Color(0xFFE1DFE6),
    Color(0xFF3E3C49),
    Color(0xFF686579),
    Color(0xFFF1F0F4),
    Color(0xFFF0EFF2),
    Color(0xFFD4D3D9),
  ),
  pope(
    121,
    140,
    Color(0xFFEFDEE0),
    Color(0xFF61363E),
    Color(0xFF9C5A65),
    Color(0xFFF8EAED),
    Color(0xFFF7ECEF),
    Color(0xFFE6D3D7),
  );

  const ChapterPainting(
    this.first,
    this.last,
    this.tint,
    this.ink,
    this.accent,
    this.mist,
    this.sky,
    this.ground,
  );

  final int first, last;
  @override
  final Color tint, ink, accent, mist;
  final Color sky, ground;
  String get pathAsset => 'assets/art/path/$name.webp';
  static const aspectRatio = 2.0;

  static ChapterPainting? forLevel(int level) {
    for (final chapter in values) {
      if (level >= chapter.first && level <= chapter.last) return chapter;
    }
    return null;
  }

  static int? levelFor(PuzzleDefinition puzzle) =>
      puzzle.elements == null ? null : int.tryParse(puzzle.id);

  String asset(int level) {
    assert(level >= first && level <= last);
    final start = level == last ? last : level - (level - first) % 5;
    return 'assets/art/chapters/${start.toString().padLeft(3, '0')}.webp';
  }

  static Rect frame(Rect header, Rect window) {
    final space = Rect.fromLTRB(
      window.left,
      header.bottom + 3,
      window.right,
      window.bottom - 3,
    );
    final fit = applyBoxFit(
      BoxFit.contain,
      const Size(aspectRatio, 1),
      space.size,
    );
    return Alignment.center.inscribe(fit.destination, space);
  }

  static void paint(Canvas canvas, ui.Image image, Rect rect, double width) {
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
}

class PathBlend implements ChapterPalette {
  PathBlend(this.from, this.to, this.amount);
  final ChapterPainting from, to;
  final double amount;

  static PathBlend? at(List<PuzzleDefinition> puzzles, double position) {
    final lower = position.floor();
    final upper = position.ceil();
    if (lower == upper) return null;
    ChapterPainting? chapter(int i) =>
        ChapterPainting.forLevel(ChapterPainting.levelFor(puzzles[i]) ?? 0);
    final from = chapter(lower);
    final to = chapter(upper);
    if (from == null || to == null || from == to) return null;
    final t = position - lower;
    return PathBlend(from, to, t * t * (3 - 2 * t));
  }

  @override
  late final Color ink = Color.lerp(from.ink, to.ink, amount)!;
  @override
  late final Color accent = Color.lerp(from.accent, to.accent, amount)!;
  @override
  late final Color tint = Color.lerp(from.tint, to.tint, amount)!;
  @override
  late final Color mist = Color.lerp(from.mist, to.mist, amount)!;
}

class ChapterTheme extends InheritedTheme {
  const ChapterTheme({
    required this.chapter,
    this.blend,
    required super.child,
    super.key,
  });

  final ChapterPainting chapter;
  final PathBlend? blend;

  static ChapterTheme? themeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ChapterTheme>();

  static ChapterPalette? paletteOf(BuildContext context) {
    final theme = themeOf(context);
    return theme?.blend ?? theme?.chapter;
  }

  static ChapterPainting? maybeOf(BuildContext context) =>
      themeOf(context)?.chapter;

  static ChapterPainting of(BuildContext context) =>
      maybeOf(context) ?? ChapterPainting.fool;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ChapterTheme(chapter: chapter, child: child);

  @override
  bool updateShouldNotify(ChapterTheme oldWidget) =>
      oldWidget.chapter != chapter || oldWidget.blend != blend;
}
