import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/trace_halo.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';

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
    ('057', 'impact', 1),
    ('192', 'turn', 1),
    ('229', 'turn', 1),
    ('053', 'impact', 1),
    ('072', 'impact', 1),
    ('094', 'impact', 1),
    ('092', 'vine', 3),
    ('153', 'ink', 1),
    ('240', 'loss', 1),
    ('068', 'spread', 1),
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
          final at = deal.size.parseCell;
          if (id == '094') {
            deal.board[at('D5')] = ElementTile.wand4;
            deal.board[at('D4')] = ElementTile.cracked;
          } else if (id == '057') {
            deal.board[at('G2')] = ElementTile.cup2;
          } else if (id == '072') {
            deal.board[at('D5')] = ElementTile.cup2;
            deal.board[at('C5')] = ElementTile.wand2;
          } else if (id == '053' || id == '068' || id == '153') {
            deal.board[at('A1')] = ElementTile.cup2;
            deal.board[at('B1')] = ElementTile.wand2;
          }
          final steps = switch (id) {
            '001' => [deal.lesson!.map(deal.size.cellLabel).join(' ')],
            '240' => ['B6 B7 B8'],
            '053' || '068' || '153' => ['A1'],
            '072' => ['D5'],
            '057' => ['G2'],
            '094' => ['D5'],
            '092' => [
              for (final step in deal.level.guide)
                step.map(deal.size.cellLabel).join(' '),
              'D1',
            ],
            '192' => ['A4 A5', 'D1 D2 D3'],
            '229' => ['B2 C2', 'E4'],
            '005' => [
              for (final step in deal.level.guide)
                step.map(deal.size.cellLabel).join(' '),
            ],
            _ => throw StateError(id),
          };
          List<int> cells(String step) =>
              step.split(' ').map(deal.size.parseCell).toList();
          for (final step in steps.take(number - 1)) {
            expect(deal.play(cells(step)), isTrue);
          }
          if (id == '092') {
            deal.board[at('D1')] = ElementTile.cup2;
            deal.board[at('E1')] = ElementTile.wand2;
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
          final cancel = find.byKey(const Key('trace-cancel'));
          if (ordinary) {
            final attempt = await tester.startGesture(center(path.first));
            await attempt.moveTo(center(path.last));
            await attempt.moveTo(center(at('C3')));
            await tester.pump();
            expect(cancel, findsOneWidget);
            expect(
              tester.getCenter(cancel),
              offsetMoreOrLessEquals(center(at('C3'))),
            );
            final tip = center(at('C3')) + Offset(.12, -.12) * pitch;
            await attempt.moveTo(tip);
            await tester.pump();
            expect(tester.getCenter(cancel), offsetMoreOrLessEquals(tip));
            if (fast && !reduced) await capture?.call(tester, 'trace-cancel');
            await attempt.up();
            await tester.pumpAndSettle();
            expect(cancel, findsNothing);
            expect(deal.moves, 0);
            expect(
              tester.widget<TraceHalo>(find.byType(TraceHalo)).path,
              isEmpty,
            );
          }
          final drag = await tester.startGesture(center(path.first));
          for (final i in path.skip(1)) {
            await drag.moveTo(center(i));
            await tester.pump();
          }
          if (ordinary) {
            await drag.moveTo(center(at('C3')));
            await tester.pump();
            expect(cancel, findsOneWidget);
            await drag.moveTo(center(path.last));
            await tester.pump();
            expect(cancel, findsNothing);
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
          if (id == '094') {
            final press = at('D3');
            expect(action.resolutions[1].origin, at('D4'));
            expect(action.resolutions[1].refillBefore!.falls, isEmpty);
            expect(deal.board[press], ElementTile.wand3);
            expect(deal.presses, contains(press));
            expect(deal.halfOpenScrolls, isNotEmpty);
          }
          if (id == '068') {
            final source = deal.lastSpread!.evaporated!;
            final fade = find.byKey(const Key('mercury-evaporation'));
            if (reduced) {
              expect(fade, findsNothing);
              expect(
                find.byKey(Key('still-hit-${deal.size.cellLabel(source)}')),
                findsOneWidget,
              );
            } else {
              for (
                var frame = 0;
                frame < 80 && fade.evaluate().isEmpty;
                frame++
              ) {
                await tester.pump(const Duration(milliseconds: 16));
              }
              expect(fade, findsOneWidget);
              await tester.pump(const Duration(milliseconds: 48));
              expect(
                tester.widget<FadeTransition>(fade).opacity.value,
                inExclusiveRange(0, 1),
              );
            }
          }
          if (id == '005') {
            await tester.pumpAndSettle();
            return;
          }
          final next = steps.length > number
              ? cells(steps[number])
              : deal.options().first.path;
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
          if (id == '072') {
            expect(deal.filledCanalCells, contains(at('D4')));
          }
          if (id == '153') {
            expect(deal.stains, containsAll(['B5', 'B4', 'E3'].map(at)));
          }
          if (id == '092') {
            expect(deal.vines, contains(at('G4')));
          }
          if (id == '240') {
            expect(deal.flowers, isNot(contains(deal.size.parseCell('B8'))));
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
          if (ordinary) {
            final square = deal.lesson!;
            final edge = at('B2');
            expect(deal.board[edge], isNot(deal.board[square.first]));
            final close = await tester.startGesture(center(square.first));
            for (final cell in square.skip(1)) {
              await close.moveTo(center(cell));
              await tester.pump();
            }
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              selected.evaluate().any(
                (element) => tester
                    .getRect(find.byWidget(element.widget))
                    .contains(center(edge)),
              ),
              isTrue,
            );
            if (fast && !reduced) await capture?.call(tester, 'border-hit');
            await close.up();
            await tester.pumpAndSettle();
            expect(deal.moves, 2);
          }
        },
      );
    }
  }
}
