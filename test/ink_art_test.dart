import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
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
