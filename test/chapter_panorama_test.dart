import 'dart:io';
import 'dart:ui';

import 'package:flutter/painting.dart' show HSLColor;
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/chapter_painting.dart';
import 'package:tarot_squared/fool/chapter_panorama.dart';

import 'panorama_sizes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'both editions keep each launch setting and every chapter finale in play',
    () {
      expect(
        ChapterPanorama.values.map((scene) => scene.assetFor(false)).toSet(),
        hasLength(64),
      );
      for (final chapter in ChapterPainting.values) {
        for (int level = chapter.first; level <= chapter.last; level++) {
          final scene = ChapterPanorama.forLevel(level);
          expect(scene.chapter, chapter);
          expect(
            scene.assetFor(false),
            chapter.asset(level).replaceFirst('/chapters/', '/panoramas/'),
          );
        }
      }
    },
  );

  test('the Wheel keeps the apricot wash distinct from clay and saffron', () {
    const wheel = ChapterPainting.wheel;
    final clay = HSLColor.fromColor(ChapterPainting.fool.tint).hue;
    final saffron = HSLColor.fromColor(ChapterPainting.justice.tint).hue;
    for (final color in [
      wheel.tint,
      wheel.mist,
      wheel.sky,
      wheel.ground,
      wheel.accent,
      for (final scene in ChapterPanorama.values)
        if (scene.chapter == wheel) scene.paperColor,
    ]) {
      expect(
        HSLColor.fromColor(color).hue,
        inExclusiveRange(clay, saffron),
        reason: color.toString(),
      );
    }
    for (final foreground in [wheel.ink, wheel.accent]) {
      final contrast =
          (wheel.tint.computeLuminance() + .05) /
          (foreground.computeLuminance() + .05);
      expect(contrast, greaterThanOrEqualTo(4.5));
    }
  });

  test('Strength uses raspberry lettering on blush paper', () {
    const chapter = ChapterPainting.strength;
    for (final scene in ChapterPanorama.values) {
      if (scene.chapter == chapter) expect(scene.paperColor, chapter.tint);
    }
    for (final paper in [
      chapter.tint,
      chapter.sky,
      chapter.mist,
      chapter.ground,
    ]) {
      expect(paper.r, greaterThanOrEqualTo(paper.g));
      expect(paper.r, greaterThan(paper.b));
      for (final foreground in [chapter.ink, chapter.accent]) {
        expect(HSLColor.fromColor(foreground).hue, inInclusiveRange(325, 340));
        final contrast =
            (paper.computeLuminance() + .05) /
            (foreground.computeLuminance() + .05);
        expect(contrast, greaterThanOrEqualTo(4.5));
      }
    }
  });

  test('launch and gameplay use the same centred crop at native density', () {
    const sheet = ChapterPanorama.sheet;
    const texture = Size(4502, 975);
    final scale = texture.width / sheet.width;
    final full = ChapterPanorama.textureSource(Offset.zero & sheet, texture);
    expect(full.center, texture.center(Offset.zero));
    expect(full.width, texture.width);
    expect(full.height, closeTo(sheet.height * scale, .0001));
    final scene = ChapterPanorama.lamplight;
    for (final crop in [
      scene.previewCrop(hasStars: true),
      scene.previewCrop(hasStars: false),
      scene.near,
      scene.wide,
    ]) {
      expect(ChapterPanorama.textureSource(crop, sheet), crop);
      final source = ChapterPanorama.textureSource(crop, texture);
      expect(source.left, closeTo(crop.left * scale, .0001));
      expect(source.top, closeTo(full.top + crop.top * scale, .0001));
      expect(source.size.aspectRatio, closeTo(crop.size.aspectRatio, .0001));
    }
  });

  test('launch crops fill the frame and keep figures above replay stars', () {
    for (final scene in ChapterPanorama.values) {
      final crop = scene.previewCrop(hasStars: true);
      final first = scene.previewCrop(hasStars: false);
      expect(
        (first.center - scene.near.center).distance,
        lessThan(.001),
        reason: scene.name,
      );
      expect(
        first.size.aspectRatio,
        closeTo(ChapterPainting.aspectRatio, .001),
      );
      expect(
        (Offset.zero & ChapterPanorama.sheet).inflate(.001).intersect(first),
        first,
      );
      expect(first.intersect(scene.near), scene.near, reason: scene.name);
      final focus = scene.near;
      expect(crop.size.aspectRatio, closeTo(ChapterPainting.aspectRatio, .001));
      expect((Offset.zero & ChapterPanorama.sheet).intersect(crop), crop);
      expect(crop.intersect(focus), focus, reason: scene.name);
      expect(crop.center.dx, closeTo(focus.center.dx, .001));
      expect(crop.bottom - focus.bottom, greaterThan(crop.height * .12));
      expect(
        focus.width / crop.width >= .919 || focus.height / crop.height >= .779,
        isTrue,
        reason: scene.name,
      );
    }
  });

  test(
    'side insets keep the subject over the grid and scenery across the screen',
    () {
      const window = Rect.fromLTWH(0, 0, 466, 399);
      for (final center in [191.0, 275.0]) {
        final header = Rect.fromCenter(
          center: Offset(center, 65),
          width: 250,
          height: 76,
        );
        for (final scene in ChapterPanorama.values) {
          final frame = scene.frame(header, window, centerX: center);
          expect(frame.center.dx, center);
          expect(frame.left, lessThanOrEqualTo(window.left));
          expect(frame.right, greaterThanOrEqualTo(window.right));
          expect(frame.top, header.bottom + 3);
          expect(frame.bottom, window.bottom - 3);
        }
      }
    },
  );

  test('both views maximize the subject inside the slot with room to fade', () {
    for (final scene in ChapterPanorama.values) {
      for (final (width, stage, landscape) in [
        (320.0, const Rect.fromLTWH(16, 165, 288, 60), false),
        (402.0, const Rect.fromLTWH(16, 201, 370, 195), false),
        (466.0, const Rect.fromLTWH(22, 120, 338, 62), false),
        (669.0, const Rect.fromLTWH(55, 180, 559, 285), false),
        (834.0, const Rect.fromLTWH(27, 175, 780, 420), false),
        (1024.0, const Rect.fromLTWH(122, 175, 780, 420), false),
        (951.0, const Rect.fromLTWH(49, 172, 432, 242), true),
        (1194.0, const Rect.fromLTWH(69, 200, 580, 320), true),
        (1366.0, const Rect.fromLTWH(129, 230, 600, 336), true),
      ]) {
        final viewport = Size(width, landscape ? 669 : 1210);
        final frame = scene.stageFrame(stage, viewport);
        final view = scene.framing(
          frame,
          viewport: viewport,
          subjectWidth: stage.width,
        );
        final source = view.source;
        final dest = view.destination;
        final focus = landscape ? scene.wide : scene.near;
        final reason = '${scene.name} at $width';
        final scale = dest.width / source.width;
        expect(
          (Offset.zero & ChapterPanorama.sheet).inflate(.001).intersect(source),
          source,
          reason: reason,
        );
        expect(source.intersect(focus), focus, reason: reason);
        expect(
          focus.top - source.top,
          greaterThanOrEqualTo(source.height * .10 - .001),
          reason: reason,
        );
        expect(
          source.bottom - focus.bottom,
          greaterThanOrEqualTo(source.height * .10 - .001),
          reason: reason,
        );
        expect(
          source.center.dy,
          closeTo(focus.center.dy, .001),
          reason: reason,
        );
        final widthLeft = stage.width - 6 - focus.width * scale;
        final heightLeft = frame.height * .8 - focus.height * scale;
        expect(widthLeft, greaterThanOrEqualTo(-.001), reason: reason);
        expect(heightLeft, greaterThanOrEqualTo(-.001), reason: reason);
        expect(widthLeft < .001 || heightLeft < .001, isTrue, reason: reason);
        expect(
          dest.height / source.height,
          closeTo(scale, .001),
          reason: reason,
        );
        expect(
          dest.top,
          greaterThanOrEqualTo(stage.top + 2.999),
          reason: reason,
        );
        expect(
          dest.bottom,
          lessThanOrEqualTo(stage.bottom - 2.999),
          reason: reason,
        );
        final center = dest.left + (focus.center.dx - source.left) * scale;
        expect(center, closeTo(stage.center.dx, .001), reason: reason);
        expect(focus.width * scale, lessThan(stage.width), reason: reason);
        if (stage.height > 100) {
          expect(dest.left, lessThanOrEqualTo(.001), reason: reason);
          expect(
            dest.right,
            greaterThanOrEqualTo(width - .001),
            reason: reason,
          );
        }
      }
    }
  });

  test(
    'all gameplay textures decode and fade above and below the subject',
    () async {
      final assets = <String>{};
      for (final scene in ChapterPanorama.values) {
        final preview = scene.chapter.asset(scene.start);
        final previewCodec = await instantiateImageCodec(
          await File(preview).readAsBytes(),
        );
        final painting = (await previewCodec.getNextFrame()).image;
        previewCodec.dispose();
        await _checkPaper(painting, scene.paperColor, preview);
        if (scene.chapter == ChapterPainting.justice) {
          final figure = await _justiceBounds(painting);
          expect(
            figure.bottom / painting.height,
            closeTo(.82, .01),
            reason: preview,
          );
        }
        painting.dispose();
        for (final landscape in [false, true]) {
          final path = scene.assetFor(landscape);
          expect(assets.add(path), isTrue);
          final codec = await instantiateImageCodec(
            await File(path).readAsBytes(),
          );
          final image = (await codec.getNextFrame()).image;
          codec.dispose();
          await _checkPaper(image, scene.paperColor, path, checkScenery: true);
          if (scene.chapter == ChapterPainting.justice) {
            final focus = ChapterPanorama.textureSource(
              landscape ? scene.wide : scene.near,
              Size(image.width.toDouble(), image.height.toDouble()),
            );
            final figure = await _justiceBounds(image, focus: focus);
            expect(focus.inflate(2).intersect(figure), figure, reason: path);
            expect(figure.center.dy, closeTo(focus.center.dy, 8), reason: path);
          }
          expect(
            Size(image.width.toDouble(), image.height.toDouble()),
            expectedPanoramaSize(scene, landscape),
            reason: path,
          );
          final frame = landscape
              ? const Rect.fromLTWH(-240, 5, 1200, 210)
              : const Rect.fromLTWH(0, 5, 390, 186);
          final subjectWidth = landscape ? 420.0 : 370.0;
          final view = scene.framing(
            frame,
            viewport: landscape ? const Size(1200, 800) : const Size(390, 844),
            subjectWidth: subjectWidth,
          );
          final recording = PictureRecorder();
          scene.paint(
            Canvas(recording),
            image,
            frame,
            viewport: landscape ? const Size(1200, 800) : const Size(390, 844),
            subjectWidth: subjectWidth,
          );
          final pic = recording.endRecording();
          final result = await pic.toImage(
            frame.right.floor(),
            frame.bottom.ceil() + 5,
          );
          final pixels = (await result.toByteData(
            format: ImageByteFormat.rawRgba,
          ))!;
          final strip = view.destination;
          for (final x in [0, frame.center.dx.floor(), result.width - 1]) {
            int alpha(int y) => pixels.getUint8((y * result.width + x) * 4 + 3);
            expect(alpha(0), 0);
            expect(alpha(result.height - 1), 0);
            final middle = alpha(strip.center.dy.floor());
            if (scene == ChapterPanorama.curtain &&
                x != frame.center.dx.floor()) {
              expect(middle, lessThan(25), reason: '$path at $x');
            } else {
              expect(middle, 255, reason: path);
            }
            for (final edge in [strip.top.floor(), strip.bottom.ceil() - 1]) {
              expect(
                alpha(edge),
                lessThanOrEqualTo(24),
                reason: '$path at $x, $edge',
              );
            }
          }
          result.dispose();
          pic.dispose();
          image.dispose();
        }
      }
      expect(assets, hasLength(128));
    },
  );

  test('sky and ground fade gradually while ink stays legible', () async {
    for (final (width, height) in [(390, 186), (390, 80), (1024, 52)]) {
      final scene = ChapterPanorama.lamplight;
      final frame = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
      final view = scene.framing(
        frame,
        viewport: Size(width.toDouble(), 1366),
        subjectWidth: frame.width,
      );
      final source = PictureRecorder();
      Canvas(source)
        ..drawColor(const Color(0xFFE0DAD5), BlendMode.src)
        ..drawRect(
          Rect.fromCenter(
            center: view.source.center,
            width: view.source.width / 4,
            height: view.source.height,
          ),
          Paint()..color = const Color(0xFF403035),
        );
      final original = source.endRecording();
      final image = await original.toImage(4096, 887);
      final recording = PictureRecorder();
      scene.paint(
        Canvas(recording)..scale(2),
        image,
        frame,
        viewport: Size(width.toDouble(), 1366),
        subjectWidth: frame.width,
      );
      final picture = recording.endRecording();
      final result = await picture.toImage(width * 2, height * 2);
      final data = (await result.toByteData(format: ImageByteFormat.rawRgba))!;
      for (final top in [true, false]) {
        final edge = top ? view.destination.top : view.destination.bottom;
        int alpha(int x, double depth) {
          final y = edge + (top ? depth : -depth) * view.destination.height;
          return data.getUint8(((y * 2).floor() * result.width + x) * 4 + 3);
        }

        for (final x in [
          (width - view.destination.width * .6).round(),
          (width + view.destination.width * .6).round(),
        ]) {
          expect(alpha(x, .01), lessThan(10));
          expect(alpha(x, .05), lessThan(65));
          expect(alpha(x, .12), inInclusiveRange(15, 180));
          expect(alpha(x, .45), 255);
          if (height == 52) {
            expect(alpha(x, .12), lessThan(65));
            expect(alpha(x, .25), inInclusiveRange(115, 200));
          } else if (height == 186) {
            expect(alpha(x, .12), inInclusiveRange(60, 90));
            expect(alpha(x, .25), inInclusiveRange(220, 245));
            expect(alpha(x, .33), 255);
          }
        }
        expect(alpha(width, .08), greaterThan(245));
      }
      if (height == 52) {
        expect(view.destination.left, greaterThan(0));
        expect(view.destination.right, lessThan(frame.right));

        int sideAlpha(double fraction) {
          final x = view.destination.left + fraction * view.destination.width;
          return data.getUint8(
            (height * result.width + (x * 2).floor()) * 4 + 3,
          );
        }

        expect(sideAlpha(.01), lessThan(10));
        expect(sideAlpha(.06), inInclusiveRange(115, 140));
        expect(sideAlpha(.12), 255);
        expect(sideAlpha(.94), inInclusiveRange(115, 140));
        expect(sideAlpha(.99), lessThan(10));
      }
      result.dispose();
      picture.dispose();
      image.dispose();
      original.dispose();
    }
  });
}

Future<void> _checkPaper(
  Image image,
  Color paper,
  String path, {
  bool checkScenery = false,
}) async {
  final pixels = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
  final channels = [paper.r, paper.g, paper.b];
  for (final y in [0, image.height - 1]) {
    final start = (y * image.width + image.width ~/ 2) * 4;
    for (var i = 0; i < channels.length; i++) {
      expect(
        pixels.getUint8(start + i),
        closeTo((channels[i] * 255).round(), 3),
        reason: '$path at row $y',
      );
    }
  }
  if (!checkScenery) return;
  for (var i = 0; i <= 64; i++) {
    final x = (image.width - 1) * i ~/ 64;
    var range = 0;
    for (var c = 0; c < 3; c++) {
      var low = 255, high = 0;
      for (var y = 0; y < image.height; y += 6) {
        final value = pixels.getUint8((y * image.width + x) * 4 + c);
        if (value < low) low = value;
        if (value > high) high = value;
      }
      if (high - low > range) range = high - low;
    }
    expect(range, greaterThan(6), reason: '$path has flat paper at column $x');
  }
}

Future<Rect> _justiceBounds(Image image, {Rect? focus}) async {
  final pixels = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
  if (focus != null) {
    final head = Rect.fromCenter(
      center: Offset(focus.center.dx, focus.top + focus.height / 6),
      width: focus.height * .4,
      height: focus.height / 3,
    );
    final shadows = <int>[];
    for (var x = head.left.ceil(); x < head.right; x++) {
      for (var y = head.top.ceil(); y < head.bottom; y++) {
        final green = pixels.getUint8((y * image.width + x) * 4 + 1);
        if (green < 115) shadows.add(x);
      }
    }
    expect(shadows, isNotEmpty);
    expect(
      shadows[shadows.length ~/ 2],
      closeTo(focus.center.dx, focus.width * .012),
    );
  }
  var left = image.width, top = image.height, right = 0, bottom = 0;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final green = pixels.getUint8((y * image.width + x) * 4 + 1);
      if (green >= 190) continue;
      if (x < left) left = x;
      if (x > right) right = x;
      if (y < top) top = y;
      if (y > bottom) bottom = y;
    }
  }
  return Rect.fromLTRB(
    left.toDouble(),
    top.toDouble(),
    right + 1.0,
    bottom + 1.0,
  );
}
