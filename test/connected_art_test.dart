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
      for (final kind in [
        Art.connectedIron,
        Art.connectedKnot,
        Art.connectedVine,
      ]) {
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
            Art.connectedVine,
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
    await tester.pump(const Duration(milliseconds: 240));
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

  testWidgets('Knot loosens and retightens independently of its neighbor', (
    tester,
  ) async {
    Future<void> show(Set<int> cells, Set<int> loose) => tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ConnectedLayer(
            art,
            Art.connectedKnot,
            const BoardSize(4, 4),
            cells,
            50,
            loose: loose,
          ),
        ),
      ),
    );
    Iterable<int> frames() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter)
        .whereType<ConnectedSprite>()
        .map((s) => s.frame);
    await show({5, 6}, {});
    expect(frames(), [2, 8]);
    await show({5, 6}, {5});
    await tester.pump(const Duration(milliseconds: 60));
    expect(frames(), containsAll([2, 18, 8]));
    await tester.pumpAndSettle();
    expect(frames(), [18, 8]);
    await show({5, 6}, {});
    await tester.pumpAndSettle();
    expect(frames(), [2, 8]);
    await show({5, 6}, {5});
    await tester.pumpAndSettle();
    await show({6}, {});
    await tester.pumpAndSettle();
    expect(frames(), [0]);
  });
}
