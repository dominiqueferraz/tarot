import 'dart:math' show Random;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_level.dart';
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
    testWidgets('tap every goal in preview and play in $language', (
      tester,
    ) async {
      if (deviceSample == null) {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
      }
      final seen = <Object>{};
      for (final tile in ElementTile.values.where((t) => t.numbered)) {
        expect(elementGoalHint(s, tile), s.goalRankHint);
      }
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
