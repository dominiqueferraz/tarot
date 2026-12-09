import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/board_footprint.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

late Artwork artwork;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PuzzleCatalog catalog;
  late PuzzleCatalog ranked;
  setUpAll(() async {
    artwork = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      File('assets/puzzles/fool.json').readAsStringSync(),
    );
    ranked = PuzzleCatalog.parse(
      File('assets/puzzles/marks.json').readAsStringSync(),
    );
  });

  test(
    'the muted wash reaches the grid edge and keeps joined gaps seamless',
    () async {
      const gridLine = 0xCEC9BCFF;
      int red(int rgba) => rgba >> 24;
      int blue(int rgba) => (rgba >> 8) & 0xFF;

      final pool = await _pixels(catalog.puzzles[1]);
      expect(pool(199, 250), 0xF5F2E9FF);
      expect(red(pool(208, 250)), inInclusiveRange(160, 205));
      expect(red(pool(200, 250)), closeTo(red(pool(208, 250)), 12));
      expect(red(pool(299, 250)), closeTo(red(pool(291, 250)), 12));
      expect(pool(300, 250), 0xEFE4CBFF);

      final corner = await _pixels(catalog.puzzles[2]);
      final topFrame = corner(50, 0);
      final leftFrame = corner(0, 50);
      expect(red(topFrame), greaterThan(blue(topFrame)));
      expect(red(leftFrame), greaterThan(blue(leftFrame)));
      expect(red(corner(99, 50)), closeTo(red(corner(91, 50)), 12));
      expect(corner(100, 50), 0xF5F2E9FF);

      final inlet = await _pixels(ranked.puzzles[3]);
      final leftWater = [for (var x = 10; x < 90; x += 5) inlet(x, 248)];
      final rightWater = [for (var x = 10; x < 90; x += 5) inlet(199 - x, 248)];
      expect(rightWater, isNot(orderedEquals(leftWater)));
      expect(red(inlet(100, 250)), closeTo(red(inlet(99, 250)), 4));
      final inletFrame = inlet(0, 250);
      expect(red(inletFrame), greaterThan(blue(inletFrame)));
      expect(red(inlet(3, 250)), closeTo(red(inlet(8, 250)), 12));
      expect(red(inlet(199, 250)), closeTo(red(inlet(191, 250)), 12));
      expect(inlet(200, 250), 0xF9F6ECFF);
      expect(inlet(100, 350), gridLine);
    },
  );

  test(
    'water and the piece clip share edges at fractional cell sizes',
    () async {
      const size = Size(319.4, 384.3);
      const ratio = 3.0;
      const overlay = 0xC51162FF;
      final pixels = await _pixels(
        catalog.puzzles[1],
        size: size,
        devicePixelRatio: ratio,
        overlayPlayable: true,
      );
      final left = (size.width * ratio * 2 / 5).round();
      final right = (size.width * ratio * 3 / 5).round();
      final y = (size.height * ratio * 2.5 / 6).round();
      expect(pixels(left - 1, y), overlay);
      expect(pixels(left, y), isNot(overlay));
      expect(pixels(right - 1, y), isNot(overlay));
      expect(pixels(right, y), overlay);
    },
  );
}

Future<int Function(int x, int y)> _pixels(
  PuzzleDefinition puzzle, {
  Size? size,
  double devicePixelRatio = 1,
  bool overlayPlayable = false,
}) async {
  final units = Size(puzzle.size.columns * 100, puzzle.size.rows * 100);
  final board = size ?? units;
  final width = (board.width * devicePixelRatio).ceil();
  final height = (board.height * devicePixelRatio).ceil();
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..scale(devicePixelRatio);
  final painter = BoardFootprintPainter(
    puzzle: puzzle,
    artwork: artwork,
    devicePixelRatio: devicePixelRatio,
  );
  painter.paint(canvas, board);
  if (overlayPlayable) {
    canvas.scale(board.width / units.width, board.height / units.height);
    canvas.clipPath(painter.playableClip(board, units), doAntiAlias: false);
    canvas.drawPaint(Paint()..color = const Color(0xFFC51162));
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(width, height);
  final data = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
  image.dispose();
  picture.dispose();
  return (x, y) => data.getUint32((y * width + x) * 4, Endian.big);
}
