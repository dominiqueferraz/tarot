import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/connected_art.dart';
import 'package:tarot_squared/fool/stroke.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  setUpAll(() async => art = await Artwork.load());

  test(
    'each sprite meets just its linked edges and Iron clears its sign',
    () async {
      for (final kind in [Art.connectedIron, Art.connectedVine]) {
        final image = art.image(kind);
        final bytes = (await image.toByteData())!;
        const side = 224;
        final columns = image.width ~/ side;
        final total = kind == Art.connectedIron ? 64 : 32;
        expect(columns * image.height, total * side);
        for (var frame = 0; frame < total; frame++) {
          int alpha(int x, int y) {
            final row = frame ~/ columns * side + y;
            final col = frame % columns * side + x;
            return bytes.getUint8((row * image.width + col) * 4 + 3);
          }

          final edges = [0, 0, 0, 0];
          for (var i = 0; i < side; i++) {
            if (alpha(i, 1) > 110) edges[0]++;
            if (alpha(side - 2, i) > 110) edges[1]++;
            if (alpha(i, side - 2) > 110) edges[2]++;
            if (alpha(1, i) > 110) edges[3]++;
          }
          for (final (direction, width) in edges.indexed) {
            expect(
              width > 2,
              frame & (1 << direction) != 0,
              reason: '$kind frame $frame edge $direction',
            );
          }
          if (kind == Art.connectedIron) {
            var occupied = false;
            for (var y = 0; y < 64; y++) {
              for (var x = 160; x < side; x++) {
                if (alpha(x, y) > 32) occupied = true;
              }
            }
            expect(occupied, isFalse, reason: 'Iron frame $frame');
          }
        }
      }
    },
  );

  test(
    'Iron bends smoothly with intact flanges and fixed link endpoints',
    () async {
      final sheet = art.image(Art.connectedIron);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      for (var frame = 0; frame < 64; frame++) {
        canvas.save();
        canvas.translate(frame % 8 * 222.0, frame ~/ 8 * 222.0);
        IronSprite(sheet, frame).paint(canvas, const Size.square(222));
        canvas.restore();
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(1776, 1776);
      final pixels = (await image.toByteData())!;
      image.dispose();
      picture.dispose();
      int alpha(int frame, int x, int y) => pixels.getUint8(
        ((frame ~/ 8 * 222 + y) * 1776 + frame % 8 * 222 + x) * 4 + 3,
      );
      for (var frame = 0; frame < 64; frame++) {
        for (var i = 0; i < 222; i++) {
          for (final (x, y) in [(i, 0), (221, i), (i, 221), (0, i)]) {
            if ((alpha(frame, x, y) > 110) != (alpha(frame % 16, x, y) > 110)) {
              fail('Iron frame $frame moved the joint at $x, $y');
            }
          }
        }
        for (var y = 0; y < 63; y++) {
          for (var x = 159; x < 222; x++) {
            if (alpha(frame, x, y) > 32) {
              fail('Iron frame $frame touches the sign');
            }
          }
        }
      }
      List<int> metal(int frame, int x) => [
        for (var y = 0; y < 222; y++)
          if (alpha(frame, x, y) > 128) y,
      ];
      for (final frame in [16, 32, 48]) {
        final center = metal(frame, 117);
        final before = metal(frame - 16, 117);
        expect(center.first - before.first, closeTo(3.4, 1.4));
        expect(center.last - before.last, closeTo(3.4, 1.4));
        expect(
          center.last - center.first,
          closeTo(before.last - before.first, 2),
        );
        for (var x = 68; x <= 164; x++) {
          final slice = metal(frame, x);
          final adjacent = metal(frame, x - 1);
          expect(slice.first, closeTo(adjacent.first, 4));
          expect(slice.last, closeTo(adjacent.last, 4));
        }
      }
      for (final (x, lift) in [(65, 4), (163, 0)]) {
        final end = metal(48, x);
        final original = metal(0, x);
        expect(original.first - end.first, closeTo(lift, 2));
        expect(original.last - end.last, closeTo(lift, 2));
      }
      for (final top in [true, false]) {
        double sag(int frame) {
          int height(int x) {
            final slice = metal(frame, x);
            return top ? slice.first : slice.last;
          }

          return height(117) - ui.lerpDouble(height(65), height(163), 52 / 98)!;
        }

        expect(sag(48) - sag(0), closeTo(12, 1.5));
      }
      for (var mask = 0; mask < 16; mask++) {
        for (var y = 80; y < 144; y++) {
          final straight =
              ((mask ~/ 8 * 222 + y) * 1776 + mask % 8 * 222 + 117) * 4;
          final bent = straight + (6 * 222 + 11) * 1776 * 4;
          for (var channel = 0; channel < 4; channel++) {
            const centerDrop = 10.14;
            final sample = ui.lerpDouble(
              pixels.getUint8(straight + channel),
              pixels.getUint8(straight + 1776 * 4 + channel),
              11 - centerDrop,
            )!;
            expect(pixels.getUint8(bent + channel), closeTo(sample, 3));
          }
        }
      }
    },
  );

  testWidgets('vines grow from the adjoining cell and stay put on rebuild', (
    tester,
  ) async {
    Future<void> show({bool reduced = false}) => tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ConnectedLayer(
            art,
            const BoardSize(3, 3),
            {4, 5},
            50,
            growing: {5},
          ),
        ),
      ),
    );
    Rect revealed() => tester
        .widgetList<ClipRect>(find.byType(ClipRect))
        .last
        .clipper!
        .getClip(const Size.square(50));
    await show();
    expect(revealed().width, 0);
    await tester.pump(vineGrowth ~/ 4);
    final part = revealed();
    expect(part.left, 0);
    expect(part.height, 50);
    expect(part.width, inExclusiveRange(0, 50));
    await show();
    expect(revealed(), part);
    await tester.pumpAndSettle();
    expect(revealed().width, 50);
    await show(reduced: true);
    expect(find.byType(ClipRect), findsNothing);
  });

  testWidgets('adjacent vines alternate and disconnect after removal', (
    tester,
  ) async {
    Future<void> show(Set<int> cells) => tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ConnectedLayer(art, const BoardSize(4, 4), cells, 50),
        ),
      ),
    );
    Iterable<int> frames() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter)
        .whereType<ConnectedSprite>()
        .map((s) => s.frame);
    await show({5, 6});
    expect(frames(), [2, 24]);
    await show({6});
    await tester.pump(const Duration(milliseconds: 60));
    expect(frames(), containsAll([2, 24, 16]));
    await tester.pumpAndSettle();
    expect(frames(), [16]);
  });
}
