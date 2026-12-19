import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase;

ElementDeal orderDeal({int emperorArrival = 0}) {
  final data = jsonDecode(File(PuzzleCatalog.assetPath).readAsStringSync());
  final level = {
    'id': '111',
    'scene': 'farBank',
    'textKey': 'gatedCrossing',
    'board': List.filled(6, 'CCCCCC'),
    'goals': {'2': 20, '3': 20},
    'maxRank': 6,
    'saltEvery': 0,
    'foolArrival': 0,
    'emperorArrival': emperorArrival,
    'moves': 25,
    'par': 16,
    'seed': 4567,
    'lesson': [],
  };
  data['diamondFrom'] = '111';
  data['puzzles'] = [level];
  return ElementDeal(PuzzleCatalog.parse(jsonEncode(data)).puzzles.single);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork artwork;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    artwork = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });
  testWidgets(
    'holding the Emperor previews every rank; release spends one move',
    (tester) async {
      final puzzle = catalog.puzzles.firstWhere((p) => p.awardsEmperor);
      final deal = ElementDeal(puzzle);
      final s = lookupAppLocalizations(const Locale('en'));
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: artwork,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: puzzle.id,
        ),
      );
      await tester.pumpAndSettle();
      await openPhase(tester, puzzle.id);
      final crown = deal.board.indexOf(ElementTile.emperor);
      final board = tester.getRect(find.byKey(const Key('element-board')));
      final pitch = board.width / deal.size.columns;
      final press = await tester.startGesture(
        board.topLeft +
            Offset(
              (deal.size.columnOf(crown) + .5) * pitch,
              (deal.size.rowOf(crown) + .5) * pitch,
            ),
      );
      await tester.pump();
      for (final (i, tile) in deal.board.indexed) {
        if (tile.numbered) {
          expect(
            find.byKey(ValueKey('order-preview-${deal.size.cellLabel(i)}')),
            findsOneWidget,
          );
        }
      }
      await press.up();
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(s.movesRemaining(puzzle.limit - 1)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'Order spends one move and fires each present card from its landing cell',
    () {
      final deal = orderDeal();
      final at = deal.size.parseCell;
      final crown = at('C4');
      deal.board[crown] = ElementTile.emperor;
      deal.board[at('C1')] = ElementTile.sword2;
      deal.board[at('C2')] = ElementTile.wand3;
      deal.board[at('D3')] = ElementTile.cup2;
      deal.board[at('F5')] = ElementTile.coin3;
      final before = [...deal.board];
      final stroke = deal.inspect([crown])!;
      final waves = stroke.resolutions;
      expect(stroke.kind, ElementMove.order);
      expect(waves.length, 4);
      expect(waves.first.origin, at('C1'));
      expect(waves.first.targets, contains(at('C2')));
      expect(waves.first.disappearing, contains(crown));
      expect(waves[1].origin, at('C3'));
      expect(
        [
          for (final wave in waves)
            (wave.refillBefore?.board ?? before)[wave.origin!],
        ],
        [
          ElementTile.sword2,
          ElementTile.wand3,
          ElementTile.cup2,
          ElementTile.coin3,
        ],
      );
      expect(deal.board, before);
      expect(deal.play([crown]), isTrue);
      expect(deal.moves, 1);
      expect(deal.board, isNot(contains(ElementTile.emperor)));
      expect(deal.progress[ElementTile.two], 2);
      expect(deal.progress[ElementTile.three], 2);
      expect(deal.puzzle.awardsEmperor, isTrue);
      expect(deal.puzzle.chapterArcana, ElementTile.emperor);
    },
  );

  test(
    'Order without a numbered card waits, and a single card needs one wave',
    () {
      final deal = orderDeal(emperorArrival: 1);
      final crown = deal.size.parseCell('A6');
      deal.board[crown] = ElementTile.emperor;
      expect(deal.inspect([crown]), isNull);
      expect(deal.play([crown]), isFalse);
      expect(deal.moves, 0);
      deal.board[0] = ElementTile.cup2;
      expect(deal.inspect([crown])!.resolutions, hasLength(1));
      expect(deal.play([crown]), isTrue);
      expect(deal.board[crown], isNot(ElementTile.emperor));
      expect(
        deal.board.where((tile) => tile == ElementTile.emperor),
        hasLength(1),
      );
      expect(deal.progress[ElementTile.two], 1);
    },
  );
}
