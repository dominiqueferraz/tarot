import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/trace_halo.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';

import 'element_replays.dart';

void main() => checkMoveResolution();

void checkMoveResolution({
  Future<void> Function(WidgetTester, String)? capture,
}) {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    art = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });

  for (final (id, route, number) in [
    ('001', 'clear', 1),
    ('005', 'clear', 5),
    ('057', 'alternate', 3),
    ('192', 'turn', 1),
    ('229', 'turn', 1),
    ('053', 'mercury', 6),
    ('072', 'mercury', 9),
    ('092', 'vine', 13),
    ('153', 'longFill', 21),
    ('240', 'flower', 1),
  ]) {
    for (final (fast, reduced) in [
      (true, false),
      (false, false),
      (true, true),
    ]) {
      testWidgets(
        '$id holds input through resolution fast=$fast reduced=$reduced',
        (tester) async {
          final level = int.parse(id);
          final puzzle = catalog.puzzles[level - 1];
          final active = ActiveDeal(puzzle, null);
          final deal = active.elements;
          final steps = switch (id) {
            '053' => [
              'E1 F1 F2 E2 E1',
              'C8 B8 B7',
              'G5 G6',
              'F1 G1',
              'C8 C7 C6',
              'A2 G2 G6 A6 A2',
              'A1 B1 B2 A2 A1',
            ],
            '072' => [
              'D2 D3 D4',
              'A6 A7',
              'F6 F5 E5 D5',
              'B3 B2 A2',
              'B6 B7 B8',
              'G5 F5',
              'B8 C8',
              'D4 E4 E3',
              'F6 G6 G8 F8 F6',
              'A2 B2 B4 A4 A2',
            ],
            '092' => [
              'B6 B5 B4',
              'B4 E4 E6 B6 B4',
              'A6 E6 E8 A8 A6',
              'A7 B7 B8 C8',
              'D5 D6 C6',
              'A7 A6',
              'F3 E3',
              'E2 D2 D1',
              'B2 B1',
              'F2 G2 G3',
              'A6 B6',
              'C8',
              'D1',
              'B1 E1 E3 B3 B1',
            ],
            '192' => ['E7 D7', 'D1'],
            '240' => ['A2 B2 C2', 'G1 H1'],
            '229' => ['B2 C2', 'E4'],
            _ => elementReplays[id]![route]!.split(';'),
          };
          List<int> cells(String step) =>
              step.split(' ').map(deal.size.parseCell).toList();
          for (final step in steps.take(number - 1)) {
            expect(deal.play(cells(step)), isTrue);
          }
          final lives = LifePool();
          addTearDown(lives.dispose);
          await tester.pumpWidget(
            RepaintBoundary(
              key: const Key('campaign-replay-surface'),
              child: MaterialApp(
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: GameMotion(
                  fast: fast,
                  onFastModeChanged: (_) {},
                  child: MediaQuery(
                    data: MediaQueryData.fromView(tester.view)
                        .copyWith(disableAnimations: reduced),
                    child: ElementPage(
                      active: active,
                      puzzle: puzzle,
                      artwork: art,
                      lives: lives,
                      onClear: (_) {},
                      helpProgress: HelpProgress(
                        catalog: catalog,
                        clearedCount: level - 1,
                      ),
                      catalog: catalog,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final grid = find.byKey(const Key('element-board'));
          final board = tester.getRect(grid);
          final pitch = board.width / deal.size.columns;
          Offset center(int i) =>
              board.topLeft +
              Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) *
                  pitch;
          final path = cells(steps[number - 1]);
          final action = deal.inspect(path)!;
          final panel = id == '057';
          final turn = route == 'turn';
          final ordinary = id == '001';
          expect(action.cascades, !panel && !turn && !ordinary && id != '240');
          final drag = await tester.startGesture(center(path.first));
          for (final i in path.skip(1)) {
            await drag.moveTo(center(i));
            await tester.pump();
          }
          await drag.up();
          await tester.pump();
          final selected = find.descendant(
            of: grid,
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.selected == true,
            ),
          );
          Future<void> attempt(
            List<int> stroke, {
            required bool blocked,
            bool holdThroughSettlement = false,
          }) async {
            final tap = await tester.startGesture(center(stroke.first));
            for (final i in stroke.skip(1)) {
              await tap.moveTo(center(i));
            }
            await tester.pump();
            final trace = find.descendant(
              of: grid,
              matching: find.byType(TraceHalo),
            );
            expect(
              tester.widget<TraceHalo>(trace).path,
              blocked
                  ? isEmpty
                  : orderedEquals([
                      stroke.first,
                      for (var i = 1; i < stroke.length; i++)
                        ...deal.size.alignedSteps(stroke[i - 1], stroke[i]),
                    ]),
            );
            if (!blocked) expect(selected, findsWidgets);
            if (holdThroughSettlement) {
              await tester.pumpAndSettle();
              for (final i in stroke) {
                await tap.moveTo(center(i));
              }
              await tester.pump();
              expect(tester.widget<TraceHalo>(trace).path, isEmpty);
              await tap.up();
              await tester.pumpAndSettle();
              expect(deal.moves, number);
              return;
            }
            await tap.cancel();
            if (!blocked) await tester.pump();
          }

          if (reduced) {
            for (final (index, wave) in action.resolutions.indexed) {
              final marker = find.byKey(ValueKey(('still-wave', index)));
              expect(marker, findsOneWidget);
              for (final i in action.waveImpact(index)) {
                expect(
                  find.byKey(Key('still-hit-${deal.size.cellLabel(i)}')),
                  findsOneWidget,
                );
              }
              if (wave.origin case final origin?) {
                expect(
                  find.byKey(
                    Key('still-source-${deal.size.cellLabel(origin)}'),
                  ),
                  findsOneWidget,
                );
              }
              expect(
                find.byKey(const Key('numbered-card-burst')),
                findsNothing,
              );
              if (id == '005' && index == 1) {
                await capture?.call(tester, 'still-wave');
              }
              await attempt(path, blocked: true);
              for (
                var frame = 0;
                frame < 15 && marker.evaluate().isNotEmpty;
                frame++
              ) {
                await tester.pump(const Duration(milliseconds: 20));
              }
              expect(marker, findsNothing);
            }
          } else {
            if (id == '240') {
              expect(find.byKey(const Key('flower-seeds')), findsOneWidget);
              if (!fast) {
                await tester.pump(const Duration(milliseconds: 320));
                await capture?.call(tester, 'flower');
              }
            }
            if (deal.moves < number) await attempt(path, blocked: true);
            for (var frame = 0; frame < 150 && deal.moves < number; frame++) {
              await tester.pump(const Duration(milliseconds: 40));
            }
          }
          expect(deal.moves, number);
          if (id == '005') {
            await tester.pumpAndSettle();
            return;
          }
          final next = cells(steps[number]);
          if (turn || panel) {
            final label = panel
                ? 'F2'
                : id == '192'
                ? 'D3'
                : 'D4';
            final i = deal.size.parseCell(label);
            final effect = panel ? 'shutter' : 'quarter-turn';
            expect(
              find.byKey(ValueKey((effect, number, i))),
              reduced ? findsNothing : findsOneWidget,
            );
            expect(
              find.byKey(Key('still-hit-$label')),
              reduced ? findsOneWidget : findsNothing,
            );
            if (capture != null && !fast && id != '192') {
              await tester.pump(const Duration(milliseconds: 100));
              await capture(tester, effect);
            }
          }
          if (id == '092') {
            expect(deal.vines, contains(deal.size.parseCell('E4')));
          }
          if (id == '240') {
            expect(deal.flowers, isNot(contains(deal.size.parseCell('C2'))));
            expect(
              action.resolutions.single.seedFlights.values.single,
              hasLength(3),
            );
          }
          if (!ordinary || !reduced) {
            expect(
              find.descendant(
                of: grid,
                matching: find.byWidgetPredicate(
                  (w) => w is Semantics && w.properties.onTap != null,
                ),
              ),
              findsNothing,
            );
            await attempt(next, blocked: true, holdThroughSettlement: true);
          }
          await tester.pumpAndSettle();
          await attempt(next, blocked: false);
          expect(deal.moves, number);
        },
      );
    }
  }
}
