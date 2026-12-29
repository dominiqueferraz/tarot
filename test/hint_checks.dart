import 'package:material_ui/material_ui.dart' show Tooltip;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/hint_bubble.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void expectSharedHint(WidgetTester tester, String words, {Finder? target}) {
  final decoration = target == null
      ? null
      : tester
            .widget<Tooltip>(
              find.ancestor(of: target, matching: find.byType(Tooltip)).first,
            )
            .decoration;
  final bubble = find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is HintBubble &&
        (target == null || identical(widget.decoration, decoration)),
  );
  final message = find.descendant(of: bubble, matching: find.text(words));
  expect(message, findsOneWidget, reason: words);
  final frame = find.ancestor(of: message, matching: bubble);
  final hint = tester.widget<DecoratedBox>(frame).decoration as HintBubble;
  expect(hint.anchor.point, isNotNull);
  final point = hint.anchor.point!;
  final size = tester.getSize(frame);
  final (tip, side) = switch (hint.tail) {
    HintTail.top => (Offset(point.dx, 4), const Offset(6, 0)),
    HintTail.bottom => (Offset(point.dx, size.height - 4), const Offset(6, 0)),
    HintTail.left => (Offset(4, point.dy), const Offset(0, 6)),
    HintTail.right => (Offset(size.width - 4, point.dy), const Offset(0, 6)),
  };
  final canvas = TestRecordingCanvas();
  final painter = hint.createBoxPainter();
  painter.paint(canvas, Offset.zero, ImageConfiguration(size: size));
  painter.dispose();
  final fill = canvas.invocations
      .map((entry) => entry.invocation)
      .where((call) => call.memberName == #drawPath)
      .map((call) => call.positionalArguments.first as Path)
      .last;
  expect(fill.contains(tip), isTrue, reason: words);
  expect(fill.contains(tip + side), isFalse, reason: words);
  expect(fill.contains(tip - side), isFalse, reason: words);
  if (target != null) {
    final rect = tester.getRect(frame);
    final center = tester.getCenter(target);
    expect(rect.left + point.dx, closeTo(center.dx, 1), reason: words);
    expect(
      hint.tail,
      rect.center.dy > center.dy ? HintTail.top : HintTail.bottom,
    );
  }
  final text = tester.widget<Text>(message);
  expect(text.style, HintBubble.textStyle);
  expect(text.textAlign, TextAlign.start);
  expect(
    find.descendant(of: bubble, matching: find.byType(FittedBox)),
    findsNothing,
  );
}
