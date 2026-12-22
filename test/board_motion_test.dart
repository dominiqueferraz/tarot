import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/fool/stroke.dart';
import 'package:tarot_squared/fool/trace_halo.dart';

void main() {
  test('refills rebound once by the same amount for short and long drops', () {
    for (final rows in [1, 7]) {
      expect(BoardMotion.refillOffset(rows, 0), -rows);
      expect(BoardMotion.refillOffset(rows, .275), -rows / 4);
      expect(BoardMotion.refillOffset(rows, .55), 0);
      expect(BoardMotion.refillOffset(rows, .775), closeTo(-.055, .001));
      expect(BoardMotion.refillOffset(rows, 1), 0);
      expect(BoardMotion.refillOffset(rows, 1.5), 0);
    }
    expect(BoardMotion.refillOffset(0, .775), 0);
  });

  testWidgets('each new cell pulses once and backtracking removes its halo', (
    tester,
  ) async {
    Future<void> trace(List<int> path, {bool reduced = false}) =>
        tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: TraceHalo(path, const BoardSize(3, 2), 60),
            ),
          ),
        );
    final rings = find.byType(DecoratedBox);
    await trace([0]);
    expect(rings, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 150));
    await trace([0, 1]);
    expect(rings, findsNWidgets(2));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getCenter(rings), const Offset(90, 30));
    await trace([0]);
    expect(rings, findsNothing);
    await trace([0, 1]);
    expect(rings, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 240));
    expect(rings, findsNothing);
    await trace([0, 1, 2], reduced: true);
    expect(rings, findsNothing);
  });
}
