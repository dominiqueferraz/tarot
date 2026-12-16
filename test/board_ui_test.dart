import 'dart:ui' show ImageByteFormat, PictureRecorder;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/puzzle_presentation.dart';
import 'package:tarot_squared/fool/tableau_art.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show dragStroke, openPhase;
import 'board_ui_harness.dart';

import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';

import 'campaign_replays.dart';
import 'marks_replays.dart';

typedef _Viewport = ({
  String name,
  Size size,
  FakeViewPadding padding,
  double textScale,
});

const _compact = (
  name: 'compact portrait',
  size: Size(320, 640),
  padding: FakeViewPadding(top: 20, bottom: 12),
  textScale: 1.0,
);
const _phone = (
  name: 'phone portrait',
  size: Size(402, 874),
  padding: FakeViewPadding(top: 62, bottom: 34),
  textScale: 1.0,
);
const _largeText = (
  name: 'phone with large text',
  size: Size(402, 874),
  padding: FakeViewPadding(top: 62, bottom: 34),
  textScale: 1.35,
);
const _accessibility = (
  name: 'compact with double text size',
  size: Size(320, 640),
  padding: FakeViewPadding(top: 20, bottom: 12),
  textScale: 2.0,
);
const _tablet = (
  name: 'portrait tablet',
  size: Size(834, 1194),
  padding: FakeViewPadding(top: 24, bottom: 28),
  textScale: 1.0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PuzzleCatalog catalog;
  late PuzzleCatalog rankedCatalog;
  late PuzzleCatalog elements;
  late Artwork artwork;

  setUpAll(() async {
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString('assets/puzzles/fool.json'),
    );
    elements = PuzzleCatalog.parse(
      await rootBundle.loadString('assets/puzzles/elements.json'),
    );
    rankedCatalog = PuzzleCatalog.parse(
      await rootBundle.loadString('assets/puzzles/marks.json'),
    );
    artwork = await Artwork.load();
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('element board composition / ${locale.languageCode}', (
      tester,
    ) async {
      _prepareView(tester);
      final strings = lookupAppLocalizations(locale);
      final errands = <String>{};
      for (final puzzle in elements.puzzles) {
        _resize(tester, _phone);
        await tester.pumpWidget(
          TarotSquaredApp(
            key: ValueKey(puzzle.id),
            catalog: elements,
            artwork: artwork,
            initialCardEdition: CardEdition.scenic,
            initialLanguage: locale.languageCode,
            unlockedPuzzle: puzzle.id,
          ),
        );
        await openPhase(tester, puzzle.id, strings: strings);
        final objective = elementObjective(strings, puzzle);
        expect(
          errands.add(objective),
          isTrue,
          reason: 'Each stop has its own errand: ${puzzle.id}',
        );
        expect(find.text(objective), findsOneWidget);
        final deal = ElementDeal(puzzle);
        for (final viewport in [
          _phone,
          _compact,
          _largeText,
          _accessibility,
          _tablet,
        ]) {
          _resize(tester, viewport);
          await tester.pumpAndSettle();
          if (viewport != _tablet) {
            final grid = tester.getRect(find.byKey(const Key('element-board')));
            expect(grid.left, closeTo(16, .01), reason: puzzle.id);
            expect(
              grid.right,
              closeTo(viewport.size.width - 16, .01),
              reason: puzzle.id,
            );
          }
          BoardUiHarness.verifyElements(
            tester,
            deal,
            label:
                'scenic ${locale.languageCode} ${puzzle.id} ${viewport.name}',
          );
        }
      }
    });

    testWidgets(
      'suit requests switch and keep the final suit / ${locale.languageCode}',
      (tester) async {
        _prepareView(tester);
        _resize(tester, _phone);
        final puzzle = rankedCatalog.puzzles.firstWhere(
          (puzzle) => puzzle.id == '006',
        );
        final strings = lookupAppLocalizations(locale);
        final target = puzzle.targets[puzzle.size.parseCell('C4')]!;
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: rankedCatalog,
            artwork: artwork,
            initialCardEdition: CardEdition.scenic,
            initialLanguage: locale.languageCode,
            unlockedPuzzle: puzzle.id,
          ),
        );
        await openPhase(tester, puzzle.id, strings: strings);
        final icon = find.byKey(const Key('target-suit-C4'));
        void expectSuit(Suit suit, int progress) {
          final panel = tester.getRect(
            find.byKey(const Key('fool-suit-panel')),
          );
          final grid = tester.getRect(find.byKey(const Key('fool-grid')));
          expect(panel.left, closeTo(grid.left, .01));
          final painter =
              tester.widget<CustomPaint>(icon).painter! as RankedPipsPainter;
          expect(painter.suit, suit);
          expect(painter.rank, 1);
          expect(
            find.bySemanticsLabel(
              strings.labelWithDetail(
                'C4',
                strings.labelWithDetail(
                  targetName(strings, target.label),
                  strings.labelWithDetail(
                    suitName(strings, suit),
                    strings.targetProgress(progress, target.quota),
                  ),
                ),
              ),
            ),
            findsOneWidget,
          );
        }

        expectSuit(Suit.coin, 0);
        final route = marksReplays[puzzle.id]!.clear.split('/');
        await dragStroke(tester, route[0], size: puzzle.size);
        expectSuit(Suit.cup, 1);
        expect(find.byKey(const Key('puzzle-suit-cup')), findsOneWidget);
        await dragStroke(tester, route[1], size: puzzle.size);
        expectSuit(Suit.coin, 2);
        for (final step in route.skip(2)) {
          await dragStroke(tester, step, size: puzzle.size);
        }
        expect(find.bySemanticsLabel(strings.starRating(3)), findsOneWidget);
        expect(icon, findsNothing);
        expect(find.byKey(const Key('puzzle-suit-coin')), findsOneWidget);
        expect(find.byKey(const Key('puzzle-suit-cup')), findsNothing);
      },
    );

    testWidgets('board UI contract for ${locale.languageCode}', (tester) async {
      _prepareView(tester);
      final strings = lookupAppLocalizations(locale);
      final painted = <(Suit, int)>{};
      for (final puzzle in catalog.puzzles) {
        _resize(tester, _phone);
        await tester.pumpWidget(
          TarotSquaredApp(
            key: ValueKey(puzzle.id),
            catalog: catalog,
            artwork: artwork,
            initialCardEdition: CardEdition.scenic,
            initialLanguage: locale.languageCode,
            unlockedPuzzle: puzzle.id,
          ),
        );
        await openPhase(tester, puzzle.id, strings: strings);
        final deal = PuzzleDeal(puzzle);
        for (final viewport in [
          _phone,
          _compact,
          _largeText,
          _accessibility,
          _tablet,
        ]) {
          _resize(tester, viewport);
          await tester.pumpAndSettle();
          BoardUiHarness(
            tester,
            deal,
            'scenic ${locale.languageCode} ${puzzle.id} ${viewport.name}',
          ).verify();
        }
        for (final entry in puzzle.targets.entries) {
          final target = entry.value;
          if (painted.add((target.suit, target.rank))) {
            final marker = find.byKey(
              Key('target-suit-${puzzle.size.cellLabel(entry.key)}'),
            );
            await _expectPaintedSuit(tester, marker);
          }
        }
      }
    });
  }

  testWidgets('a moving marker keeps its suit and counter in its new cell', (
    tester,
  ) async {
    _prepareView(tester);
    _resize(tester, _phone);
    final puzzle = catalog.puzzles.firstWhere((puzzle) => puzzle.id == '021');
    final deal = PuzzleDeal(puzzle);
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: artwork,
        initialCardEdition: CardEdition.scenic,
        initialLanguage: 'en',
        unlockedPuzzle: puzzle.id,
      ),
    );
    await openPhase(tester, puzzle.id);
    final harness = BoardUiHarness(tester, deal, 'moving marker');
    final start = deal.markerCells.values.single;
    harness.verify();
    for (final route in campaignClears[puzzle.id]!) {
      final cells = route.split(' ').map(puzzle.size.parseCell).toList();
      deal.play(cells);
      await dragStroke(tester, route, size: puzzle.size);
      harness.verify();
      if (deal.markerCells.values.single != start) break;
    }
    expect(deal.markerCells.values.single, isNot(start));
  });
}

void _prepareView(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void _resize(WidgetTester tester, _Viewport viewport) {
  tester.view.physicalSize = viewport.size;
  tester.view.padding = viewport.padding;
  tester.platformDispatcher.textScaleFactorTestValue = viewport.textScale;
}

Future<void> _expectPaintedSuit(WidgetTester tester, Finder icon) async {
  final painter =
      tester.widget<CustomPaint>(icon).painter! as RankedPipsPainter;
  final pixels = await tester.runAsync(() async {
    final recorder = PictureRecorder();
    painter.paint(Canvas(recorder), const Size.square(64));
    final picture = recorder.endRecording();
    final image = picture.toImageSync(64, 64);
    picture.dispose();
    final data = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
    image.dispose();
    return data;
  });
  var visible = 0;
  for (var i = 3; i < pixels!.lengthInBytes; i += 4) {
    if (pixels.getUint8(i) >= 128) visible++;
  }
  expect(
    visible,
    greaterThan(50),
    reason: '${painter.suit.name} ${painter.rank}',
  );
}
