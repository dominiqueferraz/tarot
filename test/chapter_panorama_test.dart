import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/chapter_painting.dart';
import 'package:tarot_squared/fool/chapter_panorama.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'both editions keep each launch setting and every chapter finale in play',
    () {
      expect(
        ChapterPanorama.values.map((scene) => scene.asset).toSet(),
        hasLength(34),
      );
      for (final chapter in ChapterPainting.values) {
        for (int level = chapter.first; level <= chapter.last; level++) {
          final scene = ChapterPanorama.forLevel(level);
          expect(scene.chapter, chapter);
          expect(
            scene.asset,
            chapter.asset(level).replaceFirst('/chapters/', '/panoramas/'),
          );
        }
      }
    },
  );

  test('the image fills the width with one proportional crop clear of the header and tray', () {
    const header = Rect.fromLTWH(64, 47, 262, 139);
    for (final scene in ChapterPanorama.values) {
      for (final band in [scene.near, scene.wide, scene.distant]) {
        expect(
          band.bounds.intersect(band.focus.inflate(1)),
          band.focus.inflate(1),
          reason: scene.name,
        );
      }
      expect(scene.near.bottom, lessThan(scene.wide.top));
      expect(scene.wide.bottom, lessThan(scene.distant.top));
      for (final (width, height) in [
        (320.0, 79.0),
        (375.0, 52.0),
        (390.0, 186.0),
        (390.0, 126 + 1 / 3),
        (430.0, 317.0),
        (834.0, 52.0),
        (1024.0, 52.0),
        for (int i = 20; i <= 200; i++) (i * 10.0, 100.0),
      ]) {
        final window = Rect.fromLTWH(0, 0, width, header.bottom + height + 6);
        final frame = ChapterPainting.frame(header, window);
        final view = scene.framing(frame, width);
        final reason = '${scene.name} at $width × $height';
        final focus = view.band.focus.inflate(1);
        final source = view.source;
        final dest = view.destination;
        expect(source.intersect(focus), focus, reason: reason);
        expect(
          view.band.bounds.inflate(.001).intersect(source),
          source,
          reason: reason,
        );
        expect(
          source.size.aspectRatio,
          closeTo(dest.size.aspectRatio, .00001),
          reason: reason,
        );
        expect(dest.left, closeTo(0, .0001));
        expect(dest.right, closeTo(width, .0001));
        expect(
          dest.top,
          greaterThanOrEqualTo(header.bottom + 2.99),
          reason: reason,
        );
        expect(
          dest.bottom,
          lessThanOrEqualTo(window.bottom - 2.99),
          reason: reason,
        );
      }
    }
  });

  test(
    'all panoramas decode and fade vertically with full colour at both sides',
    () async {
      for (final scene in ChapterPanorama.values) {
        final codec = await instantiateImageCodec(
          await File(scene.asset).readAsBytes(),
        );
        final image = (await codec.getNextFrame()).image;
        codec.dispose();
        expect(
          Size(image.width.toDouble(), image.height.toDouble()),
          ChapterPanorama.sheet,
          reason: scene.name,
        );
        for (final (width, height) in [(390, 186), (375, 52), (1024, 52)]) {
          final frame = Rect.fromLTWH(
            (width - height * 2) / 2,
            10,
            height * 2.0,
            height.toDouble(),
          );
          final strip = scene.framing(frame, width.toDouble()).destination;
          final recording = PictureRecorder();
          scene.paint(Canvas(recording), image, frame, width.toDouble());
          final pic = recording.endRecording();
          final result = await pic.toImage(width, height + 20);
          final pixels = (await result.toByteData(
            format: ImageByteFormat.rawRgba,
          ))!;
          for (final x in [0, width ~/ 2, width - 1]) {
            int alpha(int y) => pixels.getUint8((y * width + x) * 4 + 3);
            expect(alpha(0), 0);
            expect(alpha(height + 19), 0);
            expect(alpha(strip.center.dy.floor()), 255);
            if (height > 100) {
              expect(
                alpha(strip.top.floor()),
                lessThan(255),
                reason: scene.name,
              );
              expect(
                alpha(strip.bottom.ceil() - 1),
                lessThan(255),
                reason: scene.name,
              );
            }
          }
          result.dispose();
          pic.dispose();
        }
        image.dispose();
      }
    },
  );

  test('every view keeps the colour of its own launch painting', () async {
    Future<Image> decode(String asset) async {
      final codec = await instantiateImageCodec(
        await File(asset).readAsBytes(),
      );
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      return image;
    }

    Future<List<double>> average(
      Image image,
      Rect source, [
      ColorFilter? filter,
    ]) async {
      final recorder = PictureRecorder();
      final paint = Paint()
        ..colorFilter = filter
        ..filterQuality = FilterQuality.medium;
      Canvas(
        recorder,
      ).drawImageRect(image, source, const Rect.fromLTWH(0, 0, 160, 64), paint);
      final picture = recorder.endRecording();
      final sample = await picture.toImage(160, 64);
      final bytes = (await sample.toByteData(format: ImageByteFormat.rawRgba))!;
      final totals = [0, 0, 0];
      for (var i = 0; i < bytes.lengthInBytes; i += 4) {
        for (var c = 0; c < 3; c++) {
          totals[c] += bytes.getUint8(i + c);
        }
      }
      picture.dispose();
      sample.dispose();
      return [for (final total in totals) total / (160 * 64)];
    }

    for (final scene in ChapterPanorama.values) {
      final launch = await decode(scene.chapter.asset(scene.start));
      final target = await average(
        launch,
        Rect.fromLTWH(0, 0, launch.width.toDouble(), launch.height.toDouble()),
      );
      launch.dispose();
      final sheet = await decode(scene.asset);
      for (final band in [scene.near, scene.wide, scene.distant]) {
        final actual = await average(sheet, band.bounds, band.balance);
        for (int c = 0; c < 3; c++) {
          expect(
            actual[c],
            closeTo(target[c], 2),
            reason: '${scene.name} at ${band.top} channel $c',
          );
        }
      }
      sheet.dispose();
    }
  });

  test('adjacent compositions cannot bleed into a scaled crop', () async {
    final scene = ChapterPanorama.lamplight;
    for (final (width, height) in [(390, 186), (375, 52), (1024, 52)]) {
      final frame = Rect.fromLTWH(0, 3.25, width.toDouble(), height.toDouble());
      final view = scene.framing(frame, width.toDouble());
      final source = PictureRecorder();
      Canvas(source)
        ..drawColor(const Color(0xFFFF0000), BlendMode.src)
        ..drawRect(view.band.bounds, Paint()..color = const Color(0xFF00FF00));
      final original = source.endRecording();
      final image = await original.toImage(2172, 724);
      final recording = PictureRecorder();
      scene.paint(Canvas(recording), image, frame, width.toDouble());
      final picture = recording.endRecording();
      final result = await picture.toImage(width, height + 7);
      final data = (await result.toByteData(format: ImageByteFormat.rawRgba))!;
      for (int y = 0; y < result.height; y++) {
        for (final x in [0, width ~/ 2, width - 1]) {
          expect(
            data.getUint8((y * width + x) * 4),
            0,
            reason: '$width at $x,$y',
          );
        }
      }
      original.dispose();
      image.dispose();
      picture.dispose();
      result.dispose();
    }
  });
}
