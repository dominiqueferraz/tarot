import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/hint_bubble.dart';

import 'hint_checks.dart';

void main() {
  test('all app tooltips use the shared pointer renderer', () {
    final bypass = RegExp(r'\b(?:RawTooltip|Tooltip)\s*\(|\btooltip\s*:');
    for (final file in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart') || file.path == 'lib/hint_bubble.dart') {
        continue;
      }
      expect(
        bypass.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });

  for (final alignment in [
    Alignment.topLeft,
    Alignment.topRight,
    Alignment.bottomLeft,
    Alignment.bottomRight,
  ]) {
    testWidgets('pointer follows the target at $alignment', (tester) async {
      const key = Key('target');
      const words = 'Guide each foal to a free harness beside the chariot.';
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(tooltipTheme: HintBubble.theme),
          home: Align(
            alignment: alignment,
            child: HintBubble.tooltip(
              message: words,
              tap: true,
              child: const ColoredBox(
                key: key,
                color: Colors.black,
                child: SizedBox.square(dimension: 48),
              ),
            ),
          ),
        ),
      );
      final target = find.byKey(key);
      await tester.tap(target);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));
      expectSharedHint(tester, words, target: target);
      Tooltip.dismissAllToolTips();
      await tester.pumpAndSettle();
    });
  }
}
