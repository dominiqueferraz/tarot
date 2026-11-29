import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/board_footprint.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PuzzleCatalog catalog;
  late PuzzleCatalog ranked;
  setUpAll(() {
    catalog = PuzzleCatalog.parse(
      File('assets/puzzles/fool.json').readAsStringSync(),
    );
    ranked = PuzzleCatalog.parse(
      File('assets/puzzles/marks.json').readAsStringSync(),
    );
  });

  for (final abstractStyle in [false, true]) {
    test(
      'water gaps interrupt the board frame and grid, Abstract $abstractStyle',
      () async {
        const frame = 0x80603CFF;
        const shore = 0x496568FF;
        final gridLine = abstractStyle ? 0xC5B697FF : 0xC4AF8CFF;

        final pool = await _pixels(
          catalog.puzzles[1],
          abstractStyle: abstractStyle,
        );
        expect(pool(199, 250), isNot(shore));
        expect(pool(200, 250), shore);
        expect(pool(299, 250), shore);
        expect(pool(300, 250), isNot(shore));

        final corner = await _pixels(
          catalog.puzzles[2],
          abstractStyle: abstractStyle,
        );
        expect(corner(50, 0), isNot(frame));
        expect(corner(150, 0), frame);
        expect(corner(99, 50), shore);
        expect(corner(100, 50), isNot(shore));

        final inlet = await _pixels(
          ranked.puzzles[3],
          abstractStyle: abstractStyle,
        );
        expect(inlet(100, 250), isNot(anyOf(frame, shore, gridLine)));
        expect(inlet(199, 250), shore);
        expect(inlet(200, 250), isNot(shore));
        expect(inlet(100, 350), gridLine);
      },
    );
  }

  test(
    'water and the piece clip share edges at fractional cell sizes',
    () async {
      const size = Size(319.4, 384.3);
      const ratio = 3.0;
      const overlay = 0xC51162FF;
      final pixels = await _pixels(
        catalog.puzzles[1],
        abstractStyle: false,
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
  required bool abstractStyle,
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
    abstractStyle: abstractStyle,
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
