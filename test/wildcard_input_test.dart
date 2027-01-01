import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show dragStroke, openPhase;
import 'element_board_fixture.dart';

class _Supply extends Fake implements Random {
  @override
  int nextInt(int max) => 0;
}

void main({Future<void> Function(WidgetTester)? capture}) {
  setUpElementBoard();
  testWidgets('two Swords ending on Mercury collect one bead on 053', (
    tester,
  ) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialLanguage: 'en',
        unlockedPuzzle: '053',
      ),
    );
    await openPhase(tester, '053');
    final deal = tester
        .widget<ElementPage>(find.byType(ElementPage))
        .active!
        .elements;
    final at = deal.size.parseCell;
    expect(deal.board[at('G5')], ElementTile.mercury);
    await dragStroke(tester, 'G4 G5', size: deal.size);
    expect(deal.moves, 0);
    await dragStroke(tester, 'G3 G4 G5', size: deal.size);
    expect(deal.moves, 1);
    expect(deal.progress[ElementTile.mercury], 1);
  });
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
    expect(deal.board[at('D5')], ElementTile.mercury);
    expect(deal.board[at('D6')], ElementTile.wild);
    final before = deal.progress[ElementTile.mercury] ?? 0;
    final gesture = await tester.startGesture(center(at('D5')));
    await gesture.moveTo(center(at('D6')));
    await tester.pumpAndSettle();
    await capture?.call(tester);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(deal.moves, 2);
    expect(deal.progress[ElementTile.mercury], before + 2);
  });
}
