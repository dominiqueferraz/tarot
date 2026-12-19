import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

import 'campaign_replays.dart' show campaignClears;
import 'fool_deal_test.dart' as fool;
import 'app_test.dart' show english, openPhase;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PuzzleCatalog catalog;
  late Artwork art;
  setUpAll(() async {
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    art = await Artwork.load();
  });

  test('ranked deal replays and retry replaces the saved moves', () async {
    String? saved;
    final active = ActiveDeal(fool.foolsStep, (value) async {
      saved = value;
    });
    final path = fool.cells(fool.guidedRoutes.first);
    expect(active.ranked!.play(path), isNotNull);
    active.move(path);
    await active.pending;
    final restored = ActiveDeal.restore(saved!, fool.catalog, 0, active.save)!;
    expect(restored.ranked!.board, active.ranked!.board);
    expect(restored.ranked!.movesLeft, active.ranked!.movesLeft);
    restored.restart();
    await restored.pending;
    expect(
      ActiveDeal.restore(saved!, fool.catalog, 0, null)!.ranked!.movesLeft,
      fool.foolsStep.limit,
    );
  });

  test('a placed reserve card survives without spending it again', () async {
    String? saved;
    final active = ActiveDeal(catalog.puzzles[40], (value) async {
      saved = value;
    });
    final reserve = ArcanaReserve(saved: ['0', '1', 'wheel=1']);
    final deal = active.elements!;
    final cell = deal.board.asMap().keys.firstWhere(deal.canPlaceArcana);
    expect(reserve.place(deal, cell, ElementTile.fool), isTrue);
    active.place(ElementTile.fool, cell);
    await active.pending;
    final restored = ActiveDeal.restore(saved!, catalog, 40, null)!;
    expect(restored.elements!.board, deal.board);
    expect(reserve.count(ElementTile.fool), 0);
  });

  test(
    'finishing clears a checkpoint even with earlier writes pending',
    () async {
      String? saved;
      final active = ActiveDeal(fool.foolsStep, (value) async {
        saved = value;
      })..checkpoint();
      for (final route in campaignClears[fool.foolsStep.id]!) {
        final path = fool.cells(route);
        expect(active.ranked!.play(path), isNotNull);
        active.move(path);
      }
      expect(active.ranked!.won, isTrue);
      await active.pending;
      expect(saved, isNull);
    },
  );

  testWidgets('Play resumes from Home after hearts recover', (tester) async {
    final puzzle = catalog.puzzles[2];
    var now = DateTime.utc(2026);
    String? saved;
    final lives = [
      'v2',
      '${now.add(const Duration(minutes: 20)).millisecondsSinceEpoch}',
    ];
    Future<void> launch() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: puzzle.id,
          savedDeal: saved,
          saveDeal: (value) async {
            saved = value;
          },
          savedLives: lives,
          lifeClock: () => now,
        ),
      );
      await tester.pumpAndSettle();
    }

    ElementPage page() => tester.widget<ElementPage>(find.byType(ElementPage));
    await launch();
    await openPhase(tester, puzzle.id);
    expect(page().lives.remaining, 4);
    expect(saved, isNotNull);
    final rect = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = rect.width / puzzle.size.columns;
    final gesture = await tester.startGesture(
      rect.topLeft + Offset(.5 * pitch, 3.5 * pitch),
    );
    for (var i = 1; i < 6; i++) {
      await gesture.moveTo(
        rect.topLeft + Offset((i + .5) * pitch, 3.5 * pitch),
      );
    }
    await gesture.up();
    await tester.pumpAndSettle();
    final before = page().active!.elements!;
    expect(before.moves, 1);
    expect(ActiveDeal.restore(saved!, catalog, 0, null), isNull);
    now = now.add(const Duration(minutes: 21));
    await launch();
    expect(find.byType(ElementPage), findsNothing);
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();
    final after = page().active!.elements!;
    expect(after, isNot(same(before)));
    expect(after.board, before.board);
    expect(after.progress, before.progress);
    expect(after.remaining, before.remaining);
    expect(page().lives.remaining, 5);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    expect(saved, isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();
    expect(find.byType(ElementPage), findsNothing);
    expect(find.byKey(Key('phase-${puzzle.id}')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
