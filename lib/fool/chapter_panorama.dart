import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'chapter_painting.dart';

class ChapterPanorama {
  ChapterPanorama.forLevel(this.level)
    : chapter = ChapterPainting.forLevel(level)!;

  static const _textureGutter = 32.0;

  final ChapterPainting chapter;
  final int level;

  String get asset => 'assets/art/panoramas/${chapter.setting(level)}.webp';

  double get subjectAspect => switch (chapter) {
    ChapterPainting.fool => 1.66,
    ChapterPainting.magician => 1.62,
    ChapterPainting.popess => 1.53,
    ChapterPainting.empress => 1.8,
    ChapterPainting.emperor => level < 111 ? 1.32 : 1.6,
    ChapterPainting.pope => 1.78,
  };

  Rect frame(Rect header, Rect window) {
    final top = header.bottom + 3;
    final bottom = window.bottom - 3;
    if (bottom <= top || window.isEmpty) return Rect.zero;
    final height = math.min(bottom - top, window.width / subjectAspect);
    return Rect.fromCenter(
      center: Offset(window.center.dx, (top + bottom) / 2),
      width: window.width,
      height: height,
    );
  }

  Rect _view(Size image, double aspect) {
    final detailHeight = switch (chapter) {
      ChapterPainting.magician || ChapterPainting.pope => 512.0,
      ChapterPainting.popess => 640.0,
      _ => null,
    };
    if (detailHeight == null) return Offset.zero & image;
    if (aspect * detailHeight <= image.width) {
      return Rect.fromLTWH(0, 0, image.width, detailHeight);
    }
    return Rect.fromLTRB(
      0,
      detailHeight + _textureGutter,
      image.width,
      image.height,
    );
  }

  ({Rect source, Rect destination}) framing(Rect frame, Size image) {
    final view = _view(image, frame.size.aspectRatio);
    final width = math.min(view.width, frame.size.aspectRatio * view.height);
    final source = Rect.fromCenter(
      center: view.center,
      width: width,
      height: view.height,
    );
    final destination = Rect.fromCenter(
      center: frame.center,
      width: frame.height * source.size.aspectRatio,
      height: frame.height,
    );
    return (source: source, destination: destination);
  }

  void paint(Canvas canvas, ui.Image image, Rect frame) {
    final view = framing(
      frame,
      Size(image.width.toDouble(), image.height.toDouble()),
    );
    canvas.drawImageRect(
      image,
      view.source,
      view.destination,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }
}
