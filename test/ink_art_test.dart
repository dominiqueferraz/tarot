import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/ink_art.dart';
import 'package:tarot_squared/fool/stroke.dart';

void main() {
  const grid = BoardSize(3, 3);
  testWidgets('the wet edge advances once, even while the board rebuilds', (
    tester,
  ) async {
    Future<void> show(Set<int> cells) => tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: FlowingInk(InkPool(grid, cells), 64),
      ),
    );
    InkPoolPainter painter() =>
        tester.widget<CustomPaint>(find.byType(CustomPaint)).painter!
            as InkPoolPainter;
    await show({4});
    await show({4, 5});
    expect(painter().previous!.stains, {4});
    expect(painter().motion.value, 0);
    await tester.pump(const Duration(milliseconds: 150));
    final progress = painter().motion.value;
    expect(progress, inExclusiveRange(0, 1));
    await show({4, 5});
    expect(painter().motion.value, progress);
    await tester.pumpAndSettle();
    expect(painter().motion.value, 1);
  });

  test('the pool takes a snapshot of existing stains only', () {
    final stains = {0, 2, 5, 8};
    final ink = InkPool(grid, stains);
    stains.clear();
    expect(ink.stains, {0, 2, 5, 8});
  });

  test(
    'four wet squares meet without a hole, leaving dry cells clear',
    () async {
      final recorder = PictureRecorder();
      InkPoolPainter(
        InkPool(grid, {0, 1, 3, 4}),
        64,
      ).paint(Canvas(recorder), const Size.square(192));
      final picture = recorder.endRecording();
      final image = await picture.toImage(192, 192);
      final data = (await image.toByteData())!;
      image.dispose();
      picture.dispose();
      int alpha(int x, int y) => data.getUint8((y * 192 + x) * 4 + 3);
      for (var y = 40; y <= 88; y++) {
        for (var x = 40; x <= 88; x++) {
          expect(
            alpha(x, y),
            greaterThan(210),
            reason: 'wet interior at $x, $y',
          );
        }
      }
      for (final i in [2, 5, 6, 7, 8]) {
        expect(alpha(grid.columnOf(i) * 64 + 32, grid.rowOf(i) * 64 + 32), 0);
      }
    },
  );

  test('clearance follows the visible tile without replaying growth', () {
    final tiles = List.filled(9, ElementTile.cup);
    final before = InkPool(grid, {0}, tiles: tiles);
    for (final tile in ElementTile.values.where(
      (t) => t.material || t.fixedObstacle || t.numbered || t.blankCard,
    )) {
      tiles[1] = tile;
      final after = InkPool(grid, {0}, tiles: tiles);
      expect(after.clearance, contains(1), reason: tile.name);
      expect(after.matches(before), isTrue);
      expect(
        InkPoolPainter(after, 64).shouldRepaint(InkPoolPainter(before, 64)),
        isTrue,
      );
    }
    expect(before.clearance, isEmpty);
    expect(InkPool(grid, {0}, covers: {3}).clearance, {3});
    tiles[1] = ElementTile.salt;
    expect(InkPool(grid, {0, 1}, tiles: tiles).clearance, isEmpty);
  });

  test('spatter uses white corners and avoids neighboring artwork', () async {
    for (final tile in [ElementTile.cup, ElementTile.salt, ElementTile.bell]) {
      final tiles = List.filled(9, ElementTile.cup)..[4] = tile;
      final recorder = PictureRecorder();
      InkPoolPainter(
        InkPool(grid, {0}, tiles: tiles),
        64,
      ).paint(Canvas(recorder), const Size.square(192));
      final picture = recorder.endRecording();
      final image = await picture.toImage(192, 192);
      final data = (await image.toByteData())!;
      image.dispose();
      picture.dispose();
      var spatter = false;
      for (var y = 64; y < 128; y++) {
        for (var x = 64; x < 128; x++) {
          if (data.getUint8((y * 192 + x) * 4 + 3) == 0) continue;
          spatter = true;
          expect(x < 73 && y < 73, isTrue, reason: '$tile at $x, $y');
        }
      }
      expect(spatter, tile.pip, reason: tile.name);
    }
  });

  test('a surrounded obstacle stays clear throughout the spread', () async {
    final tiles = List.filled(9, ElementTile.cup)..[4] = ElementTile.stone;
    final previous = InkPool(grid, {0, 1, 2, 3, 6}, tiles: tiles);
    final next = InkPool(grid, {0, 1, 2, 3, 5, 6, 7, 8}, tiles: tiles);
    for (final t in [0.0, .25, .5, .75, 1.0]) {
      final recorder = PictureRecorder();
      InkPoolPainter(
        next,
        64,
        previous: previous,
        motion: AlwaysStoppedAnimation(t),
      ).paint(Canvas(recorder), const Size.square(192));
      final picture = recorder.endRecording();
      final image = await picture.toImage(192, 192);
      final data = (await image.toByteData())!;
      image.dispose();
      picture.dispose();
      for (var y = 63; y < 129; y++) {
        for (var x = 63; x < 129; x++) {
          expect(data.getUint8((y * 192 + x) * 4 + 3), 0, reason: '$t $x $y');
        }
      }
    }
  });

  test(
    'ink fills the inside of a bend without covering the diagonal card',
    () async {
      final source = InkPool(grid, {3, 4});
      final turn = InkPool(grid, {3, 4, 7});
      Future<int> coverage(double t) async {
        final recorder = PictureRecorder();
        InkPoolPainter(
          turn,
          64,
          previous: source,
          motion: AlwaysStoppedAnimation(t),
        ).paint(Canvas(recorder), const Size.square(192));
        final picture = recorder.endRecording();
        final image = await picture.toImage(192, 192);
        final data = (await image.toByteData())!;
        image.dispose();
        picture.dispose();
        int alpha(int x, int y) => data.getUint8((y * 192 + x) * 4 + 3);
        expect(alpha(32, 160), 0);
        var total = 0;
        for (var y = 112; y < 128; y++) {
          for (var x = 64; x < 80; x++) {
            total += alpha(x, y);
          }
        }
        return total;
      }

      final dry = await coverage(0);
      final wet = await coverage(1);
      expect(wet, greaterThan(dry));
      expect(await coverage(.6), inExclusiveRange(dry, wet));
    },
  );

  test(
    'a spreading stain stays connected on both sides of each seam',
    () async {
      for (final target in grid.neighbours(4)) {
        final previous = InkPool(grid, {4});
        final next = InkPool(grid, {4, target});
        for (final t in [0.0, .25, .5, .75, 1.0]) {
          final recorder = PictureRecorder();
          InkPoolPainter(
            next,
            64,
            previous: previous,
            motion: AlwaysStoppedAnimation(t),
          ).paint(Canvas(recorder), const Size.square(192));
          final picture = recorder.endRecording();
          final image = await picture.toImage(192, 192);
          final data = (await image.toByteData())!;
          image.dispose();
          picture.dispose();
          int alpha(int distance) {
            final x = 96 + (grid.columnOf(target) - 1) * distance;
            final y = 96 + (grid.rowOf(target) - 1) * distance;
            return data.getUint8((y * 192 + x) * 4 + 3);
          }

          for (var distance = 0; distance <= (t == 0 ? 8 : 38); distance++) {
            expect(
              alpha(distance),
              greaterThan(110),
              reason: '$target at $t, pixel $distance',
            );
          }
          if (t == 0) {
            expect(alpha(38), 0);
            expect(alpha(64), 0);
          }
          if (t == 1) expect(alpha(64), greaterThan(160));
        }
      }
    },
  );
}
