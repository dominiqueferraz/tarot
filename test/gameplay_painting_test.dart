import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/painted_puzzle_scene.dart';

void main() {
  testWidgets('only a changed layout invalidates an unchanged panorama', (
    tester,
  ) async {
    final art = GlobalKey();
    final header = GlobalKey();
    final tray = GlobalKey();
    Widget scene(double height, Color color) => Directionality(
      textDirection: TextDirection.ltr,
      child: GameplayPainting(
        level: 1,
        artAnchor: art,
        landscape: false,
        headerAnchor: header,
        trayAnchor: tray,
        child: Column(
          children: [
            SizedBox(key: header, height: 30),
            SizedBox(key: art, width: 300, height: height),
            Expanded(key: tray, child: ColoredBox(color: color)),
          ],
        ),
      ),
    );
    const red = Color(0xFFFF0000);
    const blue = Color(0xFF0000FF);
    await tester.pumpWidget(scene(200, red));
    final painting = find.byType(GameplayPainting);
    final widget = tester.widget<GameplayPainting>(painting);
    await tester.runAsync(
      () => precacheImage(AssetImage(widget.asset), tester.element(painting)),
    );
    await tester.pumpAndSettle();
    CustomPainter painter() => tester
        .widget<CustomPaint>(
          find.descendant(of: painting, matching: find.byType(CustomPaint)),
        )
        .painter!;
    final first = painter();
    var changes = 0;
    void changed() => changes++;
    first.addListener(changed);
    try {
      await tester.pumpWidget(scene(200, blue));
      expect(painter().shouldRepaint(first), isFalse);
      expect(changes, 0);
      await tester.pumpWidget(scene(250, blue));
      expect(changes, 1);
      await tester.pumpAndSettle();
      expect(changes, 1);
    } finally {
      first.removeListener(changed);
    }
  });
}
