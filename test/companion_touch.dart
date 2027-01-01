import 'dart:math' show Random;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show VerticalDivider;
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/campaign/phase_preview.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/mechanic_pages.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/illustrated_chrome.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show showPhasePreview, openPhase, dragStroke;
import 'companion_replays.dart';

void companionTouches({bool device = false}) {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork artAssets;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    artAssets = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });
  if (const bool.fromEnvironment('TAROT_DEBUG_OPTIONS')) {
    testWidgets('the puppy takes one step and walks directly home', (
      tester,
    ) async {
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: artAssets,
          initialLanguage: 'en',
        ),
      );
      await tester.pumpAndSettle();
      await openPhase(tester, '003');
      final deal = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .active!
          .elements;
      for (final step in [
        'B1 B2',
        'B2 A2 A3',
        'A3 A4 B4 B5 B6',
        'B6 C6 C7 D7 E7',
        'E7 F7',
      ]) {
        await dragStroke(tester, step, size: deal.size);
        if (step == 'B1 B2') {
          expect(deal.animalCell, deal.size.parseCell('B2'));
        }
      }
      expect(deal.moves, 5);
      expect(deal.companionHome, isTrue);
    });
    testWidgets(
      'a puppy finish ahead of the campaign saves stars and its fragment',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        String? checkpoint;
        Map<String, int> stars = {};
        final s = lookupAppLocalizations(const Locale('en'));
        Future<void> launch() async {
          await tester.pumpWidget(
            TarotSquaredApp(
              key: UniqueKey(),
              catalog: catalog,
              artwork: artAssets,
              initialLanguage: 'en',
              unlockedPuzzle: checkpoint,
              savedStars: stars,
              saveProgress: (id, ratings) async {
                checkpoint = id;
                stars = ratings;
              },
            ),
          );
          await tester.pumpAndSettle();
        }

        await launch();
        await openPhase(tester, '003');
        final moves = companionReplays['003']![1].split(';');
        for (final move in moves) {
          await dragStroke(tester, move, size: catalog.puzzles[2].size);
        }
        expect(checkpoint, '001');
        expect(stars, {'003': 2});
        expect(find.byKey(const Key('fragment-reward-box')), findsOneWidget);
        expect(find.text(s.journeyFragmentFound), findsOneWidget);
        await tester.tap(find.text(s.returnToPath));
        await tester.pumpAndSettle();
        await launch();
        await tester.tap(find.text(s.play));
        await tester.pumpAndSettle();
        final phase = find.byKey(const Key('phase-003'));
        await tester.ensureVisible(phase);
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(phase).getSemanticsData().value,
          s.starRating(2),
        );
        await tester.tap(phase);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<CampaignStars>(
                find.descendant(
                  of: find.byType(PhasePreview),
                  matching: find.byType(CampaignStars),
                ),
              )
              .stars,
          2,
        );
      },
    );
  }
  for (final id in {'121', ...companionReplays.keys}) {
    testWidgets('companion on $id', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: device && id != '121');
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      if (!device) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.reset);
      }
      final p = catalog.puzzles.firstWhere((p) => p.id == id);
      final s = lookupAppLocalizations(const Locale('en'));
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: artAssets,
          initialLanguage: 'en',
          unlockedPuzzle: id,
          savedStars: {id: 2},
          reserve: ArcanaReserve(random: Random(93)),
          savedHelp: ['companion.${p.elements.companion!.name}'],
        ),
      );
      await tester.pumpAndSettle();
      await showPhasePreview(tester, id);
      final art = tester.getRect(find.byKey(const Key('phase-illustration')));
      final stars = tester.getCenter(find.byType(CampaignStars));
      expect((stars - art.bottomCenter).distance, lessThan(.05));
      expect(
        tester.widget<ElementGoals>(find.byType(ElementGoals)).companionHome,
        isFalse,
      );
      final play = find.text(s.play);
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pumpAndSettle();
      final active = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .active!;
      final animal = p.elements.companion!;
      final debut = catalog.puzzles.firstWhere(
        (item) => item.elements.companion == animal,
      );
      expect(
        find.text(animal.words(s).hint),
        p == debut ? findsOneWidget : findsNothing,
      );
      if (id == '003') {
        await tester.tap(find.byTooltip(s.howToPlay));
        await tester.pumpAndSettle();
        final guide = find.byType(MechanicPages);
        expect(
          find.descendant(of: guide, matching: find.text(s.companionRule)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: guide,
            matching: find.textContaining(s.puppyHint),
          ),
          findsNothing,
        );
        await tester.tap(find.byTooltip(s.close));
        await tester.pumpAndSettle();
      }
      final goal = tester.getRect(find.byKey(const Key('companion-goal')));
      if (p.scene.isChariot) {
        final portraits = find.descendant(
          of: find.byKey(const Key('companion-goal')),
          matching: find.byType(ClipPath),
        );
        expect(portraits, findsNWidgets(2));
        final size = tester.getSize(portraits.first);
        expect(size.width, closeTo(goal.width, .01));
        expect(size.height, closeTo(goal.height, .01));
        expect(tester.getRect(portraits.last), tester.getRect(portraits.first));
        final profiles = tester
            .widgetList<ClipPath>(portraits)
            .map((p) => p.clipper!.getClip(size));
        expect(
          profiles.map(
            (p) => p.contains(Offset(size.width * .6, size.height * .25)),
          ),
          [true, false],
        );
        expect(
          profiles.map(
            (p) => p.contains(Offset(size.width * .4, size.height * .75)),
          ),
          [false, true],
        );
      }
      final grid = tester.getRect(find.byKey(const Key('element-board')));
      expect(
        tester.getRect(find.byType(ElementGoals)).left,
        closeTo(grid.left, .01),
        reason: id,
      );
      final firstGoal = p.elements.goals.keys.first.symbol;
      final next = tester.getRect(find.byKey(ValueKey('goal-icon-$firstGoal')));
      expect(goal.height, greaterThanOrEqualTo(next.height));
      expect(
        goal.center.dy,
        closeTo(tester.getCenter(find.byType(ElementGoals)).dy, .01),
      );
      final divider = find
          .descendant(
            of: find.byType(ElementGoals),
            matching: find.byType(VerticalDivider),
          )
          .first;
      expect(
        tester.getCenter(divider).dx,
        closeTo(
          2 * goal.center.dx -
              tester
                  .getRect(
                    find
                        .descendant(
                          of: find.byType(ElementGoals),
                          matching: find.byType(Row),
                        )
                        .first,
                  )
                  .left +
              .5,
          .01,
        ),
        reason: id,
      );
      var count = 0;
      for (final move in companionReplays[id]!.first.split(';')) {
        final bounds = tester.getRect(find.byKey(const Key('element-board')));
        final pitch = bounds.width / p.size.columns;
        final points = move
            .split(' ')
            .map(p.size.parseCell)
            .map(
              (i) =>
                  bounds.topLeft +
                  Offset(p.size.columnOf(i) + .5, p.size.rowOf(i) + .5) * pitch,
            );
        final drag = await tester.startGesture(points.first);
        for (final point in points.skip(1)) {
          await drag.moveTo(point);
        }
        await drag.up();
        if (!device &&
            ((id == '003' && count == 0) || (id == '084' && count == 2))) {
          final cells = move.split(' ');
          double opacity(int step) => tester
              .widget<FadeTransition>(
                find.byKey(ValueKey('escort-${cells[step]}')),
              )
              .opacity
              .value;
          await tester.pump();
          expect(opacity(1), 1);
          final square = tester
              .widgetList<DecoratedBox>(
                find.ancestor(
                  of: find.byKey(ValueKey('escort-${cells[1]}')),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .first;
          expect((square.decoration as BoxDecoration).color, isNull);
          await tester.pump(const Duration(milliseconds: 170));
          expect(opacity(1), 1);
          await tester.pump(const Duration(milliseconds: 40));
          expect(opacity(1), 0);
          expect(opacity(2), 1);
          await tester.pump(const Duration(milliseconds: 130));
          expect(opacity(1), 0);
          expect(opacity(2), 1);
          await tester.pump(const Duration(milliseconds: 40));
          expect(opacity(2), 0);
          expect(opacity(3), 1);
          expect(active.elements.moves, count);
        }
        await tester.pumpAndSettle();
        if (find.text(s.slowModeQuestion).evaluate().isNotEmpty) {
          await tester.tap(find.text(s.fastSpeed));
          await tester.pumpAndSettle();
        }
        expect(active.elements.moves, ++count, reason: '$id $move');
      }
      expect(active.elements.won, isTrue);
      final back = find.text(s.returnToPath);
      await tester.ensureVisible(back);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('campaign-path')), findsOneWidget);
    });
  }
}
