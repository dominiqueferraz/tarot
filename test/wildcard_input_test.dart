import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase;
import 'element_board_fixture.dart';

class _Supply extends Fake implements Random {
  @override
  int nextInt(int max) => 1;
}

void main({Future<void> Function(WidgetTester)? capture}) {
  setUpElementBoard();
  testWidgets('a wildcard takes Mercury through a live trace on 055', (
    tester,
  ) async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('campaign-replay-surface'),
        child: TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: 'en',
          unlockedPuzzle: '055',
          refillRandom: _Supply(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, '055');
    final deal = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .active!
        .elements;
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    final at = deal.size.parseCell;
    Offset center(int i) =>
        board.topLeft +
        Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) * pitch;
    await tester.tapAt(center(at('A3')));
    await tester.pumpAndSettle();
    expect(deal.board[at('E4')], ElementTile.mercury);
    expect(deal.board[at('E5')], ElementTile.wild);
    final before = deal.progress[ElementTile.mercury] ?? 0;
    final gesture = await tester.startGesture(center(at('E4')));
    await gesture.moveTo(center(at('E5')));
    await tester.pumpAndSettle();
    await capture?.call(tester);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(deal.moves, 2);
    expect(deal.progress[ElementTile.mercury], before + 2);
  });
}
