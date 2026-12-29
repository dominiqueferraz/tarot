import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/suit_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('upright cards leave room around each suit at phone size', (
    tester,
  ) async {
    final artwork = await tester.runAsync(Artwork.load);
    final cards = ElementTile.values.where(
      (tile) => tile.numbered || tile.stamped || tile == ElementTile.cracked,
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(
          children: [
            for (final card in cards)
              SizedBox.square(
                dimension: 33.6,
                child: ElementGlyph(card, artwork!, key: ValueKey(card)),
              ),
          ],
        ),
      ),
    );
    for (final card in cards) {
      final face = find.byKey(ValueKey(card));
      final stock = tester.getRect(
        find.descendant(of: face, matching: find.byType(CustomPaint)).first,
      );
      expect(stock.width / stock.height, inInclusiveRange(.65, .8));
      expect(stock.height, lessThan(42));
      expect(stock.height, closeTo(33.6 * 1.1, .01));
      if (card == ElementTile.cracked) {
        final paint = tester.widget<CustomPaint>(
          find.descendant(of: face, matching: find.byType(CustomPaint)).first,
        );
        final recorder = ui.PictureRecorder();
        paint.painter!.paint(Canvas(recorder), const Size(78, 100));
        final picture = recorder.endRecording();
        final pixels = await tester.runAsync(() async {
          final image = await picture.toImage(78, 100);
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          image.dispose();
          return bytes!;
        });
        picture.dispose();
        bool hasInk(int x, int y) {
          final offset = (y * 78 + x) * 4;
          return pixels!.getUint8(offset + 3) > 200 &&
              pixels.getUint8(offset) < 120;
        }

        for (final edge in [2, 75]) {
          expect([
            for (var y = 25; y < 74; y++) hasInk(edge, y),
          ], contains(true));
        }
        continue;
      }
      final pipField = find.descendant(
        of: face,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is ScoringSuitPainter,
        ),
      );
      final emblem =
          tester.widget<CustomPaint>(pipField).painter! as ScoringSuitPainter;
      expect(emblem.suit.symbol, card.cardSuit!.symbol);
      final field = tester.getRect(pipField);
      final width = emblem.widthFor(field.height);
      expect(stock.right - field.center.dx - width / 2, greaterThan(2.5));
      if (card.stamped) {
        expect((field.center - stock.center).distance, lessThan(.01));
        final radius = stock.width * (22 - 1.25) / 78;
        final corner = Offset(width / 2, field.height * .4);
        expect(radius - corner.distance, greaterThan(.25));
        continue;
      }
      expect(
        find.descendant(of: face, matching: find.text('${card.rank}')),
        findsOneWidget,
      );
      final number = tester.getRect(
        find.descendant(of: face, matching: find.byType(Text)),
      );
      expect(field.height, greaterThanOrEqualTo(13));
      expect(number.width, greaterThanOrEqualTo(9));
      expect(number.right, lessThanOrEqualTo(field.left + .01));
      expect(number.center.dy, closeTo(field.center.dy, .01));
      expect(emblem.widthFor(field.height), lessThanOrEqualTo(field.width));
    }
  });
}
