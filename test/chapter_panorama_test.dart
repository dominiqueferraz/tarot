import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/chapter_painting.dart';
import 'package:tarot_squared/fool/chapter_panorama.dart';

Future<Image> decode(String path) async {
  final codec = await instantiateImageCodec(await File(path).readAsBytes());
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final scenes = <String, ChapterPanorama>{
    for (var level = 1; level <= 140; level++)
      ChapterPanorama.forLevel(level).asset: ChapterPanorama.forLevel(level),
  };

  test('gameplay and launch settings change together, including finales', () {
    expect(scenes, hasLength(34));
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
  });

  test(
    'proportional crops retain the central subject between both clearances',
    () async {
      const header = Rect.fromLTWH(64, 47, 262, 139);
      for (final scene in scenes.values) {
        final data = await ImmutableBuffer.fromFilePath(scene.asset);
        final descriptor = await ImageDescriptor.encoded(data);
        final size = Size(
          descriptor.width.toDouble(),
          descriptor.height.toDouble(),
        );
        descriptor.dispose();
        data.dispose();
        expect(size.longestSide, lessThanOrEqualTo(4096), reason: scene.asset);
        for (final (width, height) in [
          (320.0, 79.0),
          (390.0, 126 + 1 / 3),
          (430.0, 317.0),
          (834.0, 52.0),
          (1024.0, 52.0),
          for (int i = 13; i <= 240; i++) (i * 10.0, 100.0),
        ]) {
          final window = Rect.fromLTWH(0, 0, width, header.bottom + height + 6);
          final frame = scene.frame(header, window);
          final (:source, :destination) = scene.framing(frame, size);
          final reason = '${scene.asset} at $width × $height';
          expect(
            source.center.dx,
            closeTo(size.width / 2, .001),
            reason: reason,
          );
          expect(
            source.size.aspectRatio,
            greaterThanOrEqualTo(scene.subjectAspect - .001),
            reason: reason,
          );
          expect(
            source.size.aspectRatio,
            closeTo(destination.size.aspectRatio, .001),
            reason: reason,
          );
          expect(source.left, greaterThanOrEqualTo(-.001), reason: reason);
          expect(
            source.bottom,
            lessThanOrEqualTo(size.height + .001),
            reason: reason,
          );
          expect(
            destination.center.dx,
            closeTo(width / 2, .001),
            reason: reason,
          );
          expect(
            destination.top,
            greaterThanOrEqualTo(header.bottom + 2.999),
            reason: reason,
          );
          expect(
            destination.bottom,
            lessThanOrEqualTo(window.bottom - 2.999),
            reason: reason,
          );
          expect(
            destination.width,
            lessThanOrEqualTo(width + .001),
            reason: reason,
          );
          if (source.width < size.width - .001) {
            expect(destination.width, closeTo(width, .001), reason: reason);
          }
        }
      }
    },
  );

  test(
    'phone and tablet views fade into the tint without bleeding across crops',
    () async {
      final fades = <String>{};
      for (final scene in scenes.values) {
        final image = await decode(scene.asset);
        for (final (width, height) in [(390, 186), (375, 52), (1024, 52)]) {
          final frame = Rect.fromLTWH(
            0,
            2,
            width.toDouble(),
            height.toDouble(),
          );
          final recorder = PictureRecorder();
          scene.paint(Canvas(recorder), image, frame);
          final picture = recorder.endRecording();
          final output = await picture.toImage(width, height + 4);
          final pixels = (await output.toByteData(
            format: ImageByteFormat.rawRgba,
          ))!;
          output.dispose();
          picture.dispose();
          int alpha(int x, int y) => pixels.getUint8((y * width + x) * 4 + 3);
          final reason = '${scene.asset} at $width × $height';
          expect(
            alpha(width ~/ 2, height ~/ 2 + 2),
            greaterThan(230),
            reason: reason,
          );
          for (final y in [1, 2, height + 1, height + 2]) {
            final tint = scene.chapter.tint.toARGB32();
            int maxChange = 0;
            int maxAlpha = 0;
            for (var x = 0; x < width; x++) {
              final a = alpha(x, y);
              if (a > maxAlpha) maxAlpha = a;
              for (int c = 0; c < 3; c++) {
                final channel = (tint >> (16 - c * 8)) & 255;
                final diff =
                    (pixels.getUint8((y * width + x) * 4 + c) -
                            (a * channel / 255).round())
                        .abs();
                if (diff > maxChange) maxChange = diff;
              }
            }
            expect(maxAlpha, lessThanOrEqualTo(24), reason: '$reason edge $y');
            expect(maxChange, lessThanOrEqualTo(3), reason: '$reason edge $y');
          }
          if (width == 390) {
            final signature = [
              for (var x = 5; x < width; x += 10) ...[
                alpha(x, 17),
                alpha(x, height - 13),
              ],
            ];
            expect(fades.add(signature.join(',')), isTrue, reason: reason);
          }
        }
        image.dispose();
      }
    },
  );
}
