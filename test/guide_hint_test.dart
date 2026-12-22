import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/fool/guide_hint.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('cascade choices fit a phone and stack at large text sizes', (
    tester,
  ) async {
    final strings = lookupAppLocalizations(const Locale('pt'));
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
                    explanation: strings.slowModeQuestion,
                    actions: [
                      DialogAction(
                        label: strings.fastSpeed,
                        kind: DialogActionKind.secondary,
                        onPressed: () {},
                      ),
                      DialogAction(label: strings.slowSpeed, onPressed: () {}),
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
      await tester.ensureVisible(buttons.last);
      final fast = tester.getRect(buttons.first),
          slow = tester.getRect(buttons.last);
      final question = tester.getRect(find.text(strings.slowModeQuestion));
      expect(fast.height, greaterThanOrEqualTo(48));
      expect(slow.height, greaterThanOrEqualTo(48));
      expect(
        bubble.contains(fast.topLeft) && bubble.contains(slow.bottomRight),
        isTrue,
      );
      expect(fast.top - question.bottom, greaterThanOrEqualTo(12));
      if (large) {
        expect(slow.top - fast.bottom, greaterThanOrEqualTo(8));
      } else {
        expect(fast.top, slow.top);
        expect(slow.left - fast.right, greaterThanOrEqualTo(8));
      }
      expect(tester.takeException(), isNull);
    }
  });
}
