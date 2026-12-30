import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/painting.dart' show AssetImage, ImageConfiguration;
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/chapter_panorama.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/board_footprint.dart';
import 'package:tarot_squared/fool/chapter_painting.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'panorama_sizes.dart';

late Artwork artwork;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    artwork = await Artwork.load();
  });

  test(
    'chapter panoramas change every five levels and at each finale',
    () async {
      final campaign = PuzzleCatalog.parse(
        File('assets/puzzles/elements.json').readAsStringSync(),
      );
      final assets = <String>{};
      String? previous;
      for (final puzzle in campaign.puzzles) {
        final level = ChapterPainting.levelFor(puzzle)!;
        final chapter = ChapterPainting.forLevel(level)!;
        final asset = chapter.asset(level);
        if (level == chapter.last || (level - chapter.first) % 5 == 0) {
          expect(assets.add(asset), isTrue, reason: puzzle.id);
          final buffer = await ImmutableBuffer.fromFilePath(asset);
          final image = await ImageDescriptor.encoded(buffer);
          expect(image.width, 2732);
          expect(image.height, 1366);
          expect(image.width / image.height, ChapterPainting.aspectRatio);
          image.dispose();
          buffer.dispose();
        } else {
          expect(asset, previous, reason: puzzle.id);
        }
        previous = asset;
      }
      expect(assets, hasLength(64));
    },
  );

  test('companion poses and homes have separate transparent margins', () async {
    for (final sprite in [Art.moth, Art.squirrel, Art.lion]) {
      final sheet = artwork.image(sprite);
      final data = (await sheet.toByteData())!;
      final side = sheet.width ~/ 2;
      final counts = List.filled(4, 0);
      for (var y = 0; y < sheet.height; y++) {
        for (var x = 0; x < sheet.width; x++) {
          if (data.getUint8(4 * (y * sheet.width + x) + 3) == 0) continue;
          final u = x % side, v = y % side;
          if (u == 0 || v == 0 || u == side - 1 || v == side - 1) {
            fail('${sprite.name} touches its frame at $x, $y');
          }
          counts[2 * (y ~/ side) + x ~/ side]++;
        }
      }
      expect(
        counts,
        everyElement(greaterThan(side * side * .20)),
        reason: sprite.name,
      );
    }
  });

  test(
    'later chapters resolve full artwork at phone and tablet densities',
    () async {
      final assets = {
        Art.walkingHermit.path: Art.walkingHermit.rasterSize,
        Art.walkingStrength.path: Art.walkingStrength.rasterSize,
        Art.squirrel.path: Art.squirrel.rasterSize,
        Art.moth.path: Art.moth.rasterSize,
        Art.lion.path: Art.lion.rasterSize,
        ChapterPainting.strength.pathAsset: const Size(1024, 2048),
        Art.walkingWheel.path: Art.walkingWheel.rasterSize,
        ChapterPainting.wheel.pathAsset: const Size(1024, 2048),
        ChapterPainting.hermit.pathAsset: const Size(1024, 2048),
        Art.walkingJustice.path: Art.walkingJustice.rasterSize,
        Art.magpie.path: Art.magpie.rasterSize,
        ChapterPainting.justice.pathAsset: const Size(1024, 2048),
        Art.walkingChariot.path: Art.walkingChariot.rasterSize,
        Art.foalTeam.path: Art.foalTeam.rasterSize,
        Art.foals.path: Art.foals.rasterSize,
        ChapterPainting.chariot.pathAsset: const Size(1024, 2048),
        Art.walkingLovers.path: Art.walkingLovers.rasterSize,
        ChapterPainting.lovers.pathAsset: const Size(887, 1774),
        for (final level in [
          141,
          146,
          151,
          156,
          160,
          161,
          166,
          171,
          176,
          180,
          201,
          206,
          211,
          216,
          220,
          221,
          226,
          231,
          236,
          240,
          241,
          246,
          251,
          256,
          260,
        ]) ...{
          for (final wide in [false, true])
            ChapterPanorama.forLevel(level)
                .assetFor(wide): expectedPanoramaSize(
              ChapterPanorama.forLevel(level),
              wide,
            ),
        },
      };
      for (final entry in assets.entries) {
        for (final density in [2.0, 3.0]) {
          final key = await AssetImage(entry.key)
              .obtainKey(ImageConfiguration(devicePixelRatio: density));
          expect(key.name, entry.key);
          final buffer = await key.bundle.loadBuffer(key.name);
          final image = await ImageDescriptor.encoded(buffer);
          expect(
            Size(image.width.toDouble(), image.height.toDouble()),
            entry.value,
            reason: key.name,
          );
          image.dispose();
          buffer.dispose();
        }
      }
    },
  );

  test('suit art fits its painted bounds without distortion', () {
    for (final art in [Art.cup, Art.wand, Art.sword, Art.coin]) {
      final image = artwork.image(art);
      expect(
        image.width / image.height,
        closeTo(art.rasterSize.aspectRatio, .001),
        reason: art.name,
      );
    }
  });

  test('chapter boards keep the frame and omit internal grid marks', () async {
    final puzzle = PuzzleCatalog.parse(
      File('assets/puzzles/elements.json').readAsStringSync(),
    ).puzzles.first;
    final pixels = await _pixels(puzzle, devicePixelRatio: 2);
    expect(pixels(0, 250), isNot(0xFFFFFFFF));
    expect(pixels(200, 200), 0xFFFFFFFF);
    expect(pixels(200, 250), 0xFFFFFFFF);
    expect(pixels(250, 200), 0xFFFFFFFF);
  });

  test(
    'water gaps have diagonal strokes on an otherwise white board',
    () async {
      final puzzle = PuzzleCatalog.parse(
        File('assets/puzzles/elements.json').readAsStringSync(),
      ).puzzles[2];
      final pixels = await _pixels(puzzle);
      final cell = puzzle.masked.firstWhere(puzzle.isWaterGap);
      final x = puzzle.size.columnOf(cell) * 100 + 10;
      final y = puzzle.size.rowOf(cell) * 100 + 10;
      final samples = [for (int d = 0; d < 36; d++) pixels(x + d, y)];
      expect(samples.toSet(), hasLength(greaterThan(1)));
      expect(
        samples.where((value) => value == 0xFFFFFFFF).length,
        greaterThan(18),
      );
      for (int d = 0; d < 36; d++) {
        expect(pixels(x + d + 1, y - 1), samples[d]);
        expect(samples[d] >> 24, greaterThan(200));
      }
      expect(pixels(150, 150), 0xFFFFFFFF);
      expect(pixels(250, 150), 0xFFFFFFFF);
    },
  );

  test('both slopes use the same hatch as a square', () async {
    final puzzle = PuzzleCatalog.parse(
      File('assets/puzzles/elements.json').readAsStringSync(),
    ).puzzles.singleWhere((p) => p.id == '023');
    final pixels = await _pixels(puzzle);
    for (var x = 9; x < 91; x++) {
      final square = pixels(300 + x, 250);
      if (x < 31) {
        expect(pixels(x, 250), square);
        expect(pixels(600 + x, 250), 0xFFFFFFFF);
      } else if (x > 69) {
        expect(pixels(x, 250), 0xFFFFFFFF);
        expect(pixels(600 + x, 250), square);
      }
    }
  });

  test(
    'hatch outlines follow exposed edges and leave the frame alone',
    () async {
      final puzzle = PuzzleCatalog.parse(
        File('assets/puzzles/elements.json').readAsStringSync(),
      ).puzzles.singleWhere((p) => p.id == '023');
      final pixels = await _pixels(puzzle, devicePixelRatio: 2);
      const white = 0xFFFFFFFF;
      for (var i = 0; i < 8; i++) {
        final x = 625 + i * 50;
        final wave = i.isEven ? 3 : -4;
        expect(pixels(x, 400 + wave), isNot(white));
        expect(pixels(x, 600 + wave), isNot(white));
        expect(pixels(x, 394), white);
        expect(pixels(x, 605), white);
      }
      for (var i = 0; i < 4; i++) {
        final y = 425 + i * 50;
        final wave = i.isEven ? -4 : 3;
        expect(pixels(600 + wave, y), isNot(white));
        expect(pixels(1000 + wave, y), isNot(white));
      }
      for (final x in [600, 800, 1000]) {
        for (final y in [400, 600]) {
          expect(pixels(x, y), isNot(white));
        }
      }
      for (var y = 416; y < 584; y++) {
        expect(pixels(800, y), pixels(788, y));
        expect(pixels(0, y), pixels(0, 300));
        expect(pixels(1399, y), pixels(1399, 300));
      }
      for (var i = 0; i < 6; i++) {
        final x = ((i + .5) * 200 / 6).floor();
        final wave = i.isEven ? 4 : -4;
        expect(pixels(x, 400 + x + wave), isNot(white));
        expect(pixels(1399 - x, 400 + x - wave), isNot(white));
      }
    },
  );

  test('adjacent hatches continue across the cell seam', () async {
    final puzzle = PuzzleCatalog.parse(
      File('assets/puzzles/elements.json').readAsStringSync(),
    ).puzzles.singleWhere((p) => p.id == '018');
    final pixels = await _pixels(puzzle);
    for (var y = 510; y < 590; y++) {
      expect(pixels(100, y), pixels(94, y));
      expect(pixels(100, y), pixels(106, y));
    }
  });
}

Future<int Function(int x, int y)> _pixels(
  PuzzleDefinition puzzle, {
  double devicePixelRatio = 1,
}) async {
  final board = Size(puzzle.size.columns * 100, puzzle.size.rows * 100);
  final width = (board.width * devicePixelRatio).ceil();
  final height = (board.height * devicePixelRatio).ceil();
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..scale(devicePixelRatio);
  final painter = BoardFootprintPainter(
    puzzle: puzzle,

    devicePixelRatio: devicePixelRatio,
  );
  painter.paint(canvas, board);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(width, height);
  final data = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
  image.dispose();
  picture.dispose();
  return (x, y) => data.getUint32((y * width + x) * 4, Endian.big);
}
