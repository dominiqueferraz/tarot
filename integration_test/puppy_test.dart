import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show VerticalDivider;
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show showPhasePreview;
import '../test/puppy_replays.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  Future<PuzzleCatalog> loadGame(WidgetTester tester) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
      companions: true,
    );
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: await Artwork.load(),
        initialLanguage: 'en',
        initialCardEdition: CardEdition.engraved,
        unlockedPuzzle: '003',
      ),
    );
    return catalog;
  }

  testWidgets('only a refill crossing the puppy lights its halo', (
    tester,
  ) async {
    await loadGame(tester);
    await showPhasePreview(tester, '003');
    final play = find.text(lookupAppLocalizations(const Locale('en')).play);
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    final grid = tester.getRect(find.byKey(const Key('element-board')));
    Offset point(int x, int y) =>
        grid.topLeft + Offset(x + .5, y + .5) * (grid.width / 6);
    final trace = await tester.startGesture(point(1, 1));
    await trace.moveTo(point(0, 1));
    await trace.moveTo(point(0, 2));
    await trace.up();
    final halo = find.byKey(const Key('puppy-halo'));
    final houseHalo = find.byKey(const Key('kennel-halo'));
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (halo.evaluate().isNotEmpty &&
          tester.widget<AnimatedOpacity>(halo).opacity == 1) {
        break;
      }
    }
    expect(tester.widget<AnimatedOpacity>(halo).opacity, 1);
    expect(tester.widget<AnimatedOpacity>(houseHalo).opacity, 0);
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedOpacity>(halo).opacity, 0);
  });

  testWidgets('High Water leads the puppy from its own square', (tester) async {
    final catalog = await loadGame(tester);
    final puppy = find.byKey(const Key('companion-goal'));
    bool goalLit() => tester.widget<Opacity>(puppy).opacity == 1;
    void checkGoalSpacing() {
      final divider = find.descendant(
        of: find.byType(ElementGoals),
        matching: find.byType(VerticalDivider),
      );
      final goals = tester.getRect(find.byType(ElementGoals));
      final dog = tester.getRect(puppy);
      final cup = tester.getRect(find.byKey(const Key('goal-icon-C')));
      if (tester.widget<ElementGoals>(find.byType(ElementGoals)).preview) {
        expect(dog.left - goals.left, closeTo(goals.right - cup.right, .5));
      } else {
        final grid = tester.getRect(find.byKey(const Key('element-board')));
        expect(dog.left, closeTo(grid.left, .01));
      }
      expect(
        tester.getCenter(divider).dx,
        closeTo((dog.right + cup.left) / 2, 1),
      );
    }

    await showPhasePreview(tester, '003');
    checkGoalSpacing();
    final play = find.text(lookupAppLocalizations(const Locale('en')).play);
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    checkGoalSpacing();
    final grid = tester.getRect(find.byKey(const Key('element-board')));
    Offset point(int x, int y) =>
        grid.topLeft + Offset(x + .5, y + .5) * (grid.width / 6);
    final strings = lookupAppLocalizations(const Locale('en'));
    expect(find.text(strings.highWaterErrand), findsOneWidget);
    expect(find.text(strings.puppyHint), findsOneWidget);
    String? cups() =>
        tester.widget<Text>(find.byKey(const Key('goal-remaining-C'))).data;
    expect(goalLit(), isTrue);
    expect(cups(), '38');
    final cancelled = await tester.startGesture(point(1, 0));
    await tester.pump();
    expect(find.text(strings.puppyHint), findsNothing);
    await cancelled.moveTo(point(1, 1));
    await cancelled.moveTo(point(1, 0));
    await cancelled.cancel();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('puppy-B1')), findsOneWidget);
    expect(find.text(strings.puppyHint), findsNothing);
    final gesture = await tester.startGesture(point(1, 0));
    await gesture.moveTo(point(1, 1));
    await gesture.moveTo(point(0, 1));
    await gesture.moveTo(point(0, 2));
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byKey(const Key('puppy-B1')), findsOneWidget);
    final landed = find.byKey(const Key('puppy-A3'));
    for (var frame = 0; frame < 60 && landed.evaluate().isEmpty; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(landed, findsOneWidget);
    final halo = find.byKey(const Key('puppy-halo'));
    final houseHalo = find.byKey(const Key('kennel-halo'));
    expect(tester.widget<AnimatedOpacity>(halo).opacity, 0);
    expect(tester.widget<AnimatedOpacity>(houseHalo).opacity, 0);
    expect((tester.getCenter(houseHalo) - point(5, 6)).distance, lessThan(.01));
    expect((tester.getCenter(halo) - point(0, 2)).distance, lessThan(.01));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedOpacity>(halo).opacity, 0);
    expect(tester.widget<AnimatedOpacity>(houseHalo).opacity, 0);
    expect(landed, findsOneWidget);
    expect(cups(), '35');
    for (final route in puppyReplays.first.split(';').skip(1)) {
      final board = catalog.puzzles[2].size;
      final points = route
          .split(' ')
          .map(board.parseCell)
          .map((i) => point(board.columnOf(i), board.rowOf(i)));
      final trace = await tester.startGesture(points.first);
      for (final cell in points.skip(1)) {
        await trace.moveTo(cell);
      }
      if (route == 'B6 C6 C7 D7 E7 F7') {
        await trace.moveTo(point(4, 6));
        await tester.pump();
        await trace.moveTo(point(5, 6));
      }
      await trace.up();
      if (route == 'C4 C3 D3 D2') {
        ElementGoals goals() =>
            tester.widget<ElementGoals>(find.byType(ElementGoals));
        for (var i = 0; i < 80 && goals().escape == null; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(goals().escape, isNotNull);
        expect(goalLit(), isFalse);
        await tester.pump(const Duration(milliseconds: 610));
        expect(goalLit(), isTrue);
      }
      if (route == 'B6 C6 C7 D7 E7 F7') {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1150));
        expect(find.byKey(const Key('puppy-B6')), findsOneWidget);
      }
      await tester.pumpAndSettle();
      if (route == 'B6 C6 C7 D7 E7 F7') {
        expect(find.byKey(const Key('puppy-B6')), findsNothing);
        expect(find.byKey(const Key('puppy-F7')), findsNothing);
        expect(halo, findsNothing);
        expect(houseHalo, findsOneWidget);
        expect(find.byKey(const Key('puppy-home')), findsOneWidget);
        expect(cups(), '31');
        expect(goalLit(), isFalse);
        expect(
          tester.widget<ElementGoals>(find.byType(ElementGoals)).companionHome,
          isTrue,
        );
      }
      if (route == 'C4 C3 D3 D2') {
        expect(cups(), '19');
        expect(goalLit(), isTrue);
        expect(find.byKey(const Key('puppy-D3')), findsOneWidget);
        expect(houseHalo, findsOneWidget);
      }
      if (route == 'D6 D7 E7 F7') {
        expect(goalLit(), isFalse);
        expect(find.byKey(const Key('puppy-home')), findsOneWidget);
      }
    }
    await tester.tap(find.text(strings.returnToPath));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('phase-004')), findsOneWidget);
  });
}
