import 'dart:math' show Random;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'hint_checks.dart';
import 'app_test.dart' show showPhasePreview;
import 'element_touch_replay.dart' show continueFromFool;

class _DealSeed extends Fake implements Random {
  _DealSeed(this.seed);
  final int seed;
  @override
  int nextInt(int max) => seed;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  goalTooltipTests();
}

void goalTooltipTests({Set<String>? deviceSample}) {
  late Artwork art;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    art = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });
  for (final language in ['en', 'pt', 'es']) {
    final s = lookupAppLocalizations(Locale(language));
    if (deviceSample == null) {
      for (final size in [const Size(320, 568), const Size(360, 640)]) {
        testWidgets('seven goals fit preview and play in $language at $size', (
          tester,
        ) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          for (final companion in [false, true]) {
            final p = catalog.puzzles.firstWhere(
              (p) =>
                  p.elements.hasCompanion == companion &&
                  p.elements.goals.length == (companion ? 6 : 7) &&
                  (companion ||
                      p.elements.goals.values.where((n) => n >= 10).length >=
                          2),
            );
            await tester.pumpWidget(
              TarotSquaredApp(
                key: ValueKey(p.id),
                catalog: catalog,
                artwork: art,
                initialLanguage: language,
                refillRandom: _DealSeed(53),
                unlockedPuzzle: p.id,
                reserve: ArcanaReserve(random: Random(8)),
              ),
            );
            await showPhasePreview(tester, p.id, strings: s);
            for (final preview in [true, false]) {
              if (!preview) {
                await tester.tap(find.text(s.play));
                await tester.pumpAndSettle();
              }
              final icons = [
                if (companion) find.byKey(const Key('companion-goal')),
                for (final tile in p.elements.goals.keys)
                  find.byKey(Key('goal-icon-${tile.symbol}')),
              ];
              final rects = icons.map(tester.getRect).toList();
              expect(rects, hasLength(7));
              for (final (i, rect) in rects.indexed) {
                expect(rect.left, greaterThanOrEqualTo(0));
                expect(rect.right, lessThanOrEqualTo(size.width));
                expect(rect.height, greaterThan(0));
                if (!companion || i > 0) {
                  expect(
                    rect.center.dy,
                    closeTo(rects.last.center.dy, .1),
                    reason: p.id,
                  );
                }
                if (i > 0) expect(rect.left, greaterThan(rects[i - 1].right));
                expect(icons[i].hitTestable(), findsOneWidget);
              }
              for (final (i, tile) in p.elements.goals.keys.indexed) {
                final count = find.byKey(Key('goal-remaining-${tile.symbol}'));
                final rect = tester.getRect(count);
                final icon = rects[i + (companion ? 1 : 0)];
                expect(rect.center.dx, closeTo(icon.center.dx, .1));
                expect(rect.top, greaterThanOrEqualTo(icon.bottom - .1));
                expect(rect.bottom, lessThanOrEqualTo(size.height));
                expect(count.hitTestable(), findsOneWidget);
              }
              if (!preview) {
                final control = tester.getRect(
                  find.byKey(const Key('board-control')),
                );
                expect(control.width, closeTo(48, 0.001));
                expect(control.height, closeTo(48, 0.001));
                expect(control.left, greaterThan(rects.last.right));
              }
              for (final target in [icons.first, icons.last]) {
                final hint = companion && target == icons.first
                    ? p.elements.companion!.words(s).hint
                    : elementGoalHint(
                        s,
                        target == icons.first
                            ? p.elements.goals.keys.first
                            : p.elements.goals.keys.last,
                      );
                final text = find.text(hint, findRichText: true);
                final before = text.evaluate().length;
                await tester.tap(target);
                await tester.pump(const Duration(milliseconds: 240));
                expect(text, findsNWidgets(before + 1));
                Tooltip.dismissAllToolTips();
                await tester.pumpAndSettle();
              }
              expect(tester.takeException(), isNull);
            }
          }
        });
      }
    }
    testWidgets('tap every goal in preview and play in $language', (
      tester,
    ) async {
      if (deviceSample == null) {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
      }
      final seen = <Object>{};
      for (final p in catalog.puzzles) {
        if (deviceSample != null && !deviceSample.contains(p.id)) continue;
        final tips = <String, String>{};
        for (final tile in p.elements.goals.keys) {
          final words = elementGoalHint(s, tile);
          expect(words, isNot(s.elementGoalRule), reason: '${p.id} $tile');
          if (seen.add(tile)) {
            tips['goal-icon-${tile.symbol}'] = words;
            tips['goal-remaining-${tile.symbol}'] = words;
          }
        }
        final animal = p.elements.companion;
        if (animal != null && seen.add(animal)) {
          tips['companion-goal'] = animal.words(s).hint;
        }
        if (tips.isEmpty) continue;
        await tester.pumpWidget(
          TarotSquaredApp(
            key: ValueKey(p.id),
            catalog: catalog,
            artwork: art,
            initialLanguage: language,
            refillRandom: _DealSeed(53),
            unlockedPuzzle: p.id,
            reserve: ArcanaReserve(random: Random(8)),
          ),
        );
        await showPhasePreview(tester, p.id, strings: s);
        for (final preview in [true, false]) {
          if (!preview) {
            await tester.tap(find.text(s.play));
            await tester.pumpAndSettle();
            if (p.id == '019') await continueFromFool(tester);
          }
          for (final entry in tips.entries) {
            final target = find.byKey(Key(entry.key));
            final text = find.text(entry.value, findRichText: true);
            final before = text.evaluate().length;
            expect(
              find.ancestor(
                of: target,
                matching: find.byWidgetPredicate(
                  (w) => w is Semantics && w.properties.hint == entry.value,
                ),
              ),
              findsOneWidget,
            );
            await tester.tap(target);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 240));
            expect(
              text,
              findsNWidgets(before + 1),
              reason: '${p.id} ${entry.key} preview=$preview',
            );
            expectSharedHint(tester, entry.value, target: target);
            Tooltip.dismissAllToolTips();
            await tester.pumpAndSettle();
            expect(text, findsNWidgets(before));
          }
          if (!preview) {
            expect(
              tester
                  .widget<ElementPage>(find.byType(ElementPage))
                  .active!
                  .elements
                  .moves,
              0,
            );
          }
        }
      }
    });
  }
}
