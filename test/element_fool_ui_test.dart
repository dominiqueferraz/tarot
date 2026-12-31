import 'dart:math' show Random;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialApp, GlobalMaterialLocalizations;
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';

import 'app_test.dart' show dragStroke;
import 'element_board_fixture.dart';

void main() {
  setUpElementBoard();
  for (final (language, choice) in [
    ('en', 'trace'),
    ('pt', 'lift'),
    ('es', 'cancel'),
    ('en', 'shuffle'),
  ]) {
    testWidgets('019 offers the second Fool on arrival seven ($choice)', (
      tester,
    ) async {
      final s = lookupAppLocalizations(Locale(language));
      final puzzle = catalog.puzzles.singleWhere((p) => p.id == '019');
      final active = ActiveDeal(puzzle, null, refillRandom: Random(73));
      final deal = active.elements;
      if (choice != 'trace') {
        expect(deal.play(deal.lesson!), isTrue);
      }
      final lives = LifePool();
      addTearDown(lives.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: GameMotion(
            fast: true,
            onFastModeChanged: (_) {},
            child: ElementPage(
              active: active,
              puzzle: puzzle,
              artwork: art,
              lives: lives,
              onClear: (_) {},
              helpProgress: HelpProgress(catalog: catalog, clearedCount: 18),
              catalog: catalog,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final size = deal.size;
      Future<void> play(List<int> path) =>
          dragStroke(tester, path.map(size.cellLabel).join(' '), size: size);
      if (choice == 'trace') {
        await dragStroke(tester, 'C1 D1', size: size);
        expect(deal.moves, 0);
        await play(deal.lesson!);
      }
      expect(deal.refillSeed, isNotNull);
      expect(deal.combinations, 0);
      expect(deal.lesson, isNull);
      expect(deal.level.suggestions, deal.level.guide);
      expect(deal.suggestedStroke?.path, deal.practiceDiamond!.path);
      expect(find.text(s.foolDiamondHint), findsOneWidget);
      List<int> pipPair() => deal
          .options()
          .firstWhere(
            (move) =>
                move.kind == ElementMove.trace &&
                move.path.length == 2 &&
                deal.board[move.path.first].pip,
          )
          .path;
      final hint = find.text(s.practiceFoolHint);
      expect(hint, findsNothing);
      if (choice == 'trace') {
        while (deal.arrivals < deal.level.foolArrival) {
          expect(hint, findsNothing);
          final before = deal.arrivals;
          await play(pipPair());
          expect(deal.arrivals, greaterThan(before));
        }
      } else {
        final before = deal.arrivals;
        await play(deal.practiceDiamond!.path);
        final incoming = [
          for (final lane in deal.level.refillLanes)
            for (final i in lane)
              if ((deal.fallRows[i] ?? 0) > size.rowOf(i)) deal.board[i],
        ];
        expect(deal.arrivals, before + incoming.length);
        expect(deal.level.foolArrival, 7);
        expect(incoming.indexOf(ElementTile.fool) + before + 1, 7);
      }
      expect(hint, findsOneWidget);
      expect(find.text(s.foolDiamondHint), findsNothing);
      final arrivalMove = deal.moves;
      if (choice != 'shuffle') {
        final pair = pipPair();
        if (choice == 'lift' || choice == 'cancel') {
          final board = tester.getRect(find.byKey(const Key('element-board')));
          final start = Offset(
            size.columnOf(pair.first) + .5,
            size.rowOf(pair.first) + .5,
          );
          final touch = await tester.startGesture(
            board.topLeft + start * (board.width / size.columns),
          );
          await tester.pump();
          expect(hint, findsNothing);
          if (choice == 'cancel') {
            await touch.cancel();
          } else {
            await touch.up();
          }
          await tester.pumpAndSettle();
          expect(hint, findsNothing);
          expect(deal.moves, 2);
        }
        await play(pair);
        expect(deal.moves, arrivalMove + 1);
        expect(deal.board, contains(ElementTile.fool));
        expect(hint, findsNothing);
      }
      await play([deal.board.indexOf(ElementTile.fool)]);
      expect(deal.moves, arrivalMove + (choice == 'shuffle' ? 1 : 2));
      expect(deal.board, isNot(contains(ElementTile.fool)));
      expect(hint, findsNothing);
    });
  }
}
