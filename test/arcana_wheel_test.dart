import 'dart:ui' show SemanticsAction;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase;

Future<void> checkEarnedWheel(
  WidgetTester tester,
  CardEdition edition, {
  required Artwork art,
  required PuzzleCatalog catalog,
  Future<void> Function(String position)? capture,
}) async {
  final s = lookupAppLocalizations(const Locale('en'));
  final reserve = ArcanaReserve(saved: ['0', '1', '0', '2', '3']);
  final app = TarotSquaredApp(
    catalog: catalog,
    artwork: art,
    initialLanguage: 'en',
    initialCardEdition: edition,
    unlockedPuzzle: '097',
    reserve: reserve,
  );
  await tester.pumpWidget(
    capture == null
        ? app
        : RepaintBoundary(
            key: const Key('campaign-replay-surface'),
            child: app,
          ),
  );
  await tester.pumpAndSettle();
  await openPhase(tester, '097');
  await capture?.call('board');
  final board = tester.getRect(find.byKey(const Key('element-board')));
  final puzzle = catalog.puzzles.singleWhere((p) => p.id == '097');
  final pitch = board.width / puzzle.size.columns;
  final opening = puzzle.elements.opening;
  Offset center(int cell) =>
      board.topLeft +
      Offset(
        (puzzle.size.columnOf(cell) + .5) * pitch,
        (puzzle.size.rowOf(cell) + .5) * pitch,
      );
  Finder option(DisplayCard card) =>
      find.byKey(ValueKey('arcana-choice-${card.name}'));
  final legal = [
    for (var i = 0; i < opening.length; i++)
      if (opening[i].pip && !puzzle.elements.roots.contains(i)) i,
  ];
  final heldPip = await tester.startGesture(center(legal.first));
  await tester.pump(const Duration(milliseconds: 650));
  expect(find.byType(ArcanaWheel), findsNothing);
  await heldPip.cancel();
  await tester.pumpAndSettle();
  final gauge = find.byKey(const Key('reserve-gauge'));
  await tester.tap(gauge);
  await tester.pumpAndSettle();
  expect(find.byType(ArcanaWheel), findsOneWidget);
  expect(find.byType(Dialog), findsNothing);
  expect(
    tester.getCenter(find.byKey(const Key('arcana-wheel-origin'))),
    tester.getCenter(gauge),
  );
  expect(find.byIcon(Icons.lock_outline), findsNWidgets(18));
  for (final card in DisplayCard.values) {
    final rect = tester.getRect(option(card));
    expect(
      (Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio))
          .contains(rect.center),
      isTrue,
    );
  }
  final held = await tester.startGesture(
    tester.getCenter(option(DisplayCard.magician)),
  );
  await tester.pump();
  expect(find.text(s.magicianCard), findsOneWidget);
  expect(find.text(DisplayCard.magician.numeral), findsOneWidget);
  final count = find.byKey(const Key('arcana-reserve-count'));
  expect(find.descendant(of: count, matching: find.text('0')), findsOneWidget);
  expect(
    tester.getCenter(count).dx,
    greaterThan(tester.getCenter(find.text(s.magicianCard)).dx),
  );
  expect(
    tester.getTopLeft(find.text(s.inReserve)).dy,
    greaterThanOrEqualTo(tester.getBottomLeft(count).dy),
  );
  expect(find.text(s.reserveMagicianPower), findsOneWidget);
  await capture?.call('centre');
  await held.cancel();
  await tester.pumpAndSettle();
  expect(find.byType(ArcanaWheel), findsNothing);
  expect(reserve.count(ElementTile.empress), 3);
  await tester.tap(gauge);
  await tester.pumpAndSettle();
  final selecting = await tester.startGesture(
    tester.getCenter(option(DisplayCard.fool)),
  );
  for (final (card, power) in [
    (DisplayCard.fool, s.reserveFoolPower),
    (DisplayCard.popess, s.reservePopessPower),
    (DisplayCard.empress, s.reserveEmpressPower),
  ]) {
    await selecting.moveTo(tester.getCenter(option(card)));
    await tester.pump();
    expect(find.text(power), findsOneWidget);
  }
  await capture?.call('edge');
  await selecting.up();
  await tester.pumpAndSettle();
  expect(find.byType(ArcanaWheel), findsNothing);
  expect(reserve.count(ElementTile.empress), 2);
  final dest = legal.singleWhere(
    (i) => find
        .bySemanticsLabel(
          s.labelWithDetail(puzzle.size.cellLabel(i), s.empressCard),
        )
        .evaluate()
        .isNotEmpty,
  );
  expect(
    find.bySemanticsLabel(
      s.labelWithDetail(puzzle.size.cellLabel(dest), s.empressCard),
    ),
    findsOneWidget,
  );
  expect(tester.getRect(find.byKey(const Key('element-board'))), board);
  await capture?.call('placed');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    art = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });
  testWidgets('a compact six-goal gauge keeps the full tap target', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialLanguage: 'en',
        unlockedPuzzle: '174',
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, '174');
    final gauge = tester.getRect(find.byKey(const Key('reserve-gauge')));
    final face = tester.getRect(find.byKey(const Key('reserve-gauge-face')));
    final moves = tester.getRect(
      find.byKey(const Key('board-moves-background')),
    );
    expect(gauge.size, const Size.square(48));
    expect(face.height, closeTo(34, .01));
    expect(moves.height, closeTo(face.height, .01));
    final point = gauge.centerLeft + const Offset(4, 0);
    expect(face.contains(point), isFalse);
    await tester.tapAt(point);
    await tester.pumpAndSettle();
    expect(find.byType(ArcanaWheel), findsOneWidget);
    expect(
      tester.getCenter(find.byKey(const Key('arcana-wheel-origin'))),
      gauge.center,
    );
  });

  testWidgets('earned Arcana selection and placement', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    await checkEarnedWheel(
      tester,
      CardEdition.engraved,
      art: art,
      catalog: catalog,
    );
  });

  testWidgets('each board power uses its reserve symbol', (tester) async {
    for (final (index, tile) in ArcanaReserve.cards.indexed) {
      await tester.pumpWidget(
        Center(
          child: SizedBox.square(dimension: 36, child: ElementGlyph(tile, art)),
        ),
      );
      final symbol = tester.widget<ArcanaSymbol>(find.byType(ArcanaSymbol));
      expect(symbol.card, DisplayCard.values[index], reason: tile.name);
      expect(
        find.image(AssetImage(AppAssets.board(symbol.card))),
        findsOneWidget,
      );
    }
    await tester.pumpWidget(
      Center(
        child: SizedBox.square(
          dimension: 36,
          child: ElementGlyph(ElementTile.popessColumn, art),
        ),
      ),
    );
    expect(
      find.image(AssetImage(AppAssets.board(ElementTile.popessColumn))),
      findsOneWidget,
    );
    await tester.pumpWidget(
      Center(
        child: SizedBox.square(
          dimension: 36,
          child: ElementGlyph(ElementTile.wild, art),
        ),
      ),
    );
    expect(find.byType(ArcanaSymbol), findsNothing);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('locked and empty reserve symbols in ${locale.languageCode}', (
      tester,
    ) async {
      final s = lookupAppLocalizations(locale);
      final stock = <DisplayCard, int>{};
      Future<void> open() async {
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: ArcanaWheel(
              anchor: const Rect.fromLTWH(30, 70, 36, 36),
              stock: stock,
              canPlace: false,
              onChoose: (_) => fail('Unexpected placement'),
              onCancel: () {},
              powerFor: (card) {
                expect(stock.containsKey(card), isTrue);
                return card.name;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await open();
      expect(find.text(s.reserveAllLocked), findsOneWidget);
      for (final card in DisplayCard.values) {
        final button = find.byKey(ValueKey('arcana-choice-${card.name}'));
        final symbol = find.descendant(
          of: button,
          matching: find.byType(ArcanaSymbol),
        );
        final lock = find.descendant(
          of: button,
          matching: find.byIcon(Icons.lock_outline),
        );
        expect(
          tester.getBottomLeft(symbol).dy,
          lessThanOrEqualTo(tester.getTopLeft(lock).dy),
        );
        final node = tester.getSemantics(
          find.bySemanticsLabel(
            s.labelWithDetail(card.title(s) ?? card.numeral, s.lockedPhase),
          ),
        );
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      }
      stock.addAll({DisplayCard.fool: 1, DisplayCard.magician: 0});
      await open();
      final empty = find.byKey(const Key('arcana-choice-magician'));
      final held = await tester.startGesture(tester.getCenter(empty));
      await tester.pump();
      expect(find.text('magician').hitTestable(), findsOneWidget);
      await held.cancel();
      await tester.tap(find.byKey(const Key('arcana-choice-fool')));
      await tester.pumpAndSettle();
      expect(find.byType(ArcanaWheel), findsOneWidget);
      expect(find.text('fool').hitTestable(), findsOneWidget);
    });
  }

  test('every Arcana can be reached from each board position', () {
    for (final size in [
      const Size(320, 568),
      const Size(393, 852),
      const Size(700, 320),
      const Size(820, 1180),
    ]) {
      final bounds = (Offset.zero & size).deflate(6);
      for (final side in [32.0, 48.0, 64.0]) {
        for (var x = side / 2; x < size.width; x += side) {
          for (var y = side / 2; y < size.height; y += side) {
            final anchor = Rect.fromCenter(
              center: Offset(x, y),
              width: side,
              height: side,
            );
            final layout = ArcanaWheelLayout(bounds, anchor);
            expect(layout.target, greaterThanOrEqualTo(44));
            expect(layout.caption.width, greaterThan(70));
            expect(layout.caption.height, greaterThan(24));
            expect(layout.caption.overlaps(anchor), isFalse);
            final wheelWithGap = Rect.fromCircle(
              center: layout.center,
              radius: layout.diameter / 2 + ArcanaWheelLayout.panelGap,
            );
            expect(layout.caption.overlaps(wheelWithGap), isFalse);
            expect(layout.hit(anchor.center), isNull);
            for (final entry in layout.centers.entries) {
              expect(
                layout.hit(entry.value),
                entry.key,
                reason: '$size $anchor',
              );
              expect(
                bounds
                    .inflate(.001)
                    .contains(
                      entry.value +
                          Offset(layout.target / 2, layout.target / 2),
                    ),
                isTrue,
              );
              expect(
                bounds
                    .inflate(.001)
                    .contains(
                      entry.value -
                          Offset(layout.target / 2, layout.target / 2),
                    ),
                isTrue,
              );
            }
          }
        }
      }
    }
  });
  testWidgets(
    'all 22 Arcana have separate reachable symbols at compact width',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      final stock = {
        for (final card in DisplayCard.values) card: card.index + 1,
      };
      DisplayCard? picked;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: ArcanaWheel(
            anchor: const Rect.fromLTWH(140, 300, 40, 40),
            stock: stock,
            canPlace: true,
            powerFor: (c) => c.name,
            onCancel: () {},
            onChoose: (card) => picked = card,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final centers = <Offset>[];
      for (final card in DisplayCard.values) {
        final button = find.byKey(ValueKey('arcana-choice-${card.name}'));
        expect(button.hitTestable(), findsOneWidget);
        expect(tester.getSize(button), const Size.square(48));
        final center = tester.getCenter(button);
        expect(
          centers.every((other) => (center - other).distance >= 48),
          isTrue,
          reason: card.name,
        );
        centers.add(center);
        final symbol = find.descendant(
          of: button,
          matching: find.byType(ArcanaSymbol),
        );
        final badge = find.byKey(ValueKey('arcana-stock-${card.name}'));
        expect(tester.getSize(symbol).shortestSide, greaterThanOrEqualTo(24));
        expect(
          tester.getBottomLeft(symbol).dy,
          lessThanOrEqualTo(tester.getTopLeft(badge).dy),
        );
      }
      await tester.tap(find.byKey(const Key('arcana-choice-world')));
      await tester.pumpAndSettle();
      expect(picked, DisplayCard.world);
      expect(tester.takeException(), isNull);
    },
  );
}
