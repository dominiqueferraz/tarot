import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/board_footprint.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PuzzleCatalog catalog;
  setUpAll(() {
    catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
  });

  for (final abstractStyle in [false, true]) {
    test(
      'water gaps interrupt the board frame and grid, Abstract $abstractStyle',
      () async {
        const frame = 0x80603CFF;
        const shore = 0x496568FF;
        final gridLine = abstractStyle ? 0xB8A98AFF : 0xAD8E62FF;

        final pool = await _pixels(
          catalog.puzzles[1],
          abstractStyle: abstractStyle,
        );
        expect(pool(199, 250), shore);
        expect(pool(300, 250), shore);

        final corner = await _pixels(
          catalog.puzzles[2],
          abstractStyle: abstractStyle,
        );
        expect(corner(50, 0), isNot(frame));
        expect(corner(150, 0), frame);
        expect(corner(100, 50), shore);

        final inlet = await _pixels(
          catalog.puzzles[3],
          abstractStyle: abstractStyle,
        );
        expect(inlet(100, 250), isNot(anyOf(frame, shore, gridLine)));
        expect(inlet(200, 250), shore);
        expect(inlet(100, 350), gridLine);
      },
    );
  }
}

Future<int Function(int x, int y)> _pixels(
  PuzzleDefinition puzzle, {
  required bool abstractStyle,
}) async {
  final width = puzzle.size.columns * 100;
  final height = puzzle.size.rows * 100;
  final recorder = PictureRecorder();
  BoardFootprintPainter(
    puzzle: puzzle,
    abstractStyle: abstractStyle,
  ).paint(Canvas(recorder), Size(width.toDouble(), height.toDouble()));
  final picture = recorder.endRecording();
  final image = picture.toImageSync(width, height);
  final data = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
  image.dispose();
  picture.dispose();
  return (x, y) => data.getUint32((y * width + x) * 4, Endian.big);
}
