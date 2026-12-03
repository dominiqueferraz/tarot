import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/fool/guide_hint.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';

void main() {
  testWidgets('cascade choices fit a phone and stack at large text sizes', (
    tester,
  ) async {
    for (final large in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MediaQuery(
                data: MediaQueryData(
                  textScaler: TextScaler.linear(large ? 2 : 1),
                ),
                child: SizedBox(
                  width: large ? 168 : 360,
                  height: 540,
                  child: GuideHint(
                    placement: (x: 3.5, y: 6, tail: HintTail.bottom),
                    pitch: 32,
                    explanation: 'Usar o modo lento?',
                    actions: [
                      DialogAction(
                        label: 'Não',
                        kind: DialogActionKind.secondary,
                        onPressed: () {},
                      ),
                      DialogAction(label: 'Sim', onPressed: () {}),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final bubble = tester.getRect(find.byKey(const Key('fool-help-bubble')));
      final buttons = find.byType(FilledButton);
      final no = tester.getRect(buttons.first),
          yes = tester.getRect(buttons.last);
      final question = tester.getRect(find.text('Usar o modo lento?'));
      expect(no.height, greaterThanOrEqualTo(48));
      expect(yes.height, greaterThanOrEqualTo(48));
      expect(
        bubble.contains(no.topLeft) && bubble.contains(yes.bottomRight),
        isTrue,
      );
      expect(no.top - question.bottom, greaterThanOrEqualTo(12));
      if (large) {
        expect(yes.top - no.bottom, greaterThanOrEqualTo(8));
      } else {
        expect(no.top, yes.top);
        expect(yes.left - no.right, greaterThanOrEqualTo(8));
      }
      expect(tester.takeException(), isNull);
    }
  });
}
