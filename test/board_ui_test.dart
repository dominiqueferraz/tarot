import 'dart:ui' show ImageByteFormat, PictureRecorder;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/puzzle_presentation.dart';
import 'package:tarot_squared/fool/tableau_art.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show dragStroke, openPhase, showPhasePreview;
import 'board_ui_harness.dart';

import 'package:tarot_squared/fool/chapter_panorama.dart';
import 'package:tarot_squared/fool/painted_puzzle_scene.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';

import 'campaign_replays.dart';
import 'element_touch_replay.dart' show checkQuickTraces, continueFromFool;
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

const _duo = (
  name: 'unfolded Duo portrait',
  size: Size(669, 951),
  padding: FakeViewPadding(top: 24, bottom: 24),
  textScale: 1.0,
);
const _wideDuo = (
  name: 'unfolded Duo landscape',
  size: Size(951, 669),
  padding: FakeViewPadding(top: 24, bottom: 24),
  textScale: 1.0,
);
const _wideTablet = (
  name: 'landscape tablet',
  size: Size(1194, 834),
  padding: FakeViewPadding(top: 24, bottom: 20),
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

  testWidgets(
    'level previews resize with the window and keep the whole painting',
    (tester) async {
      _prepareView(tester);
      _resize(tester, _phone);
      final puzzle = elements.puzzles.firstWhere((p) => p.id == '042');
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: elements,
          artwork: artwork,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: puzzle.id,
        ),
      );
      await showPhasePreview(tester, puzzle.id);
      for (final (viewport, width) in [
        (_phone, 350.0),
        (_duo, 466.0),
        (_wideDuo, 576.0),
        (_tablet, 576.0),
        (_wideTablet, 576.0),
        (_phone, 350.0),
      ]) {
        _resize(tester, viewport);
        await tester.pumpAndSettle();
        final dialog = tester.getRect(find.byType(DialogPanel));
        expect(dialog.width, width, reason: viewport.name);
        expect(
          dialog.center.dx,
          viewport.size.width / 2,
          reason: viewport.name,
        );
        BoardUiHarness.verifyLaunch(tester, puzzle, 42, label: viewport.name);
      }
    },
  );

  testWidgets('large boards keep the same deal across rotations and folding', (
    tester,
  ) async {
    _prepareView(tester);
    _resize(tester, _wideDuo);
    await checkQuickTraces(tester, loadedArt: artwork, loadedCatalog: elements);
    final moves = find.byKey(const Key('board-moves'));
    final remaining = tester.widget<Text>(moves).data;
    final board = find.byKey(const Key('element-board'));
    final state = tester.state(find.byType(ElementPage));
    for (final viewport in [
      _wideDuo,
      _duo,
      _phone,
      _tablet,
      _wideTablet,
      _duo,
    ]) {
      _resize(tester, viewport);
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(ElementPage)), same(state));
      expect(tester.widget<Text>(moves).data, remaining);
      final grid = tester.getRect(board);
      if (viewport.size.width > viewport.size.height) {
        expect(grid.center.dx, greaterThan(viewport.size.width / 2));
      } else {
        expect(grid.center.dx, closeTo(viewport.size.width / 2, .01));
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('portrait art grows within the existing level 042 board bounds', (
    tester,
  ) async {
    _prepareView(tester);
    _resize(tester, _phone);
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: elements,
        artwork: artwork,
        initialLanguage: 'en',
        initialCardEdition: CardEdition.engraved,
        unlockedPuzzle: '042',
      ),
    );
    await openPhase(tester, '042');
    for (final (size, padding, gridTop, gridHeight, minHeight) in [
      (
        const Size(466, 678),
        const FakeViewPadding(right: 84, bottom: 34),
        240.0,
        394.0,
        70.0,
      ),
      (
        const Size(466, 678),
        const FakeViewPadding(left: 84, bottom: 34),
        240.0,
        394.0,
        70.0,
      ),
      (
        const Size(834, 1210),
        const FakeViewPadding(top: 32, bottom: 20),
        675.8,
        480.0,
        300.0,
      ),
      (
        const Size(1024, 1366),
        const FakeViewPadding(top: 24, bottom: 20),
        780.3,
        480.0,
        300.0,
      ),
    ]) {
      tester.view.physicalSize = size;
      tester.view.padding = padding;
      await tester.pumpAndSettle();
      final grid = tester.getRect(find.byKey(const Key('element-board')));
      expect(grid.top, closeTo(gridTop, .1));
      expect(grid.height, closeTo(gridHeight, .01));
      expect(grid.width, closeTo(gridHeight * 6 / 7, .01));
      final center = (size.width + padding.left - padding.right) / 2;
      expect(grid.center.dx, closeTo(center, .01));
      expect(grid.left, greaterThanOrEqualTo(padding.left));
      expect(grid.right, lessThanOrEqualTo(size.width - padding.right));
      final world = tester.widget<GameplayPainting>(
        find.byType(GameplayPainting),
      );
      Rect bounds(Key key) => tester.getRect(find.byKey(key));
      final stage = bounds(world.artAnchor);
      final header = bounds(world.headerAnchor);
      final tray = bounds(world.trayAnchor);
      final scene = ChapterPanorama.forLevel(42);
      final frame = size.width < 600
          ? scene.frame(
              header,
              Rect.fromLTWH(0, 0, size.width, tray.top),
              centerX: stage.center.dx,
            )
          : scene.stageFrame(stage, size);
      final view = scene.framing(
        frame,
        viewport: size,
        subjectWidth: stage.width,
      );
      final scale = view.destination.width / view.source.width;
      expect(scene.near.height * scale, greaterThan(minHeight));
      expect(frame.center.dx, closeTo(grid.center.dx, .01));
      expect(view.destination.top, greaterThanOrEqualTo(header.bottom + 3));
      expect(view.destination.bottom, lessThanOrEqualTo(tray.top - 3));
    }
  });

  testWidgets('board shape changes the fit in a square window', (tester) async {
    _prepareView(tester);
    for (final (id, window, split) in [
      ('090', const Size(818, 818), false),
      ('042', const Size(818, 818), true),
      ('005', const Size(600, 600), false),
      ('140', const Size(1366, 600), true),
      ('019', const Size(1024, 1366), false),
      ('002', const Size(1366, 1024), true),
    ]) {
      tester.view.physicalSize = window;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
      final puzzle = elements.puzzles.firstWhere((p) => p.id == id);
      await tester.pumpWidget(
        TarotSquaredApp(
          key: ValueKey(id),
          catalog: elements,
          artwork: artwork,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: id,
        ),
      );
      await openPhase(tester, id);
      final grid = tester.getRect(find.byKey(const Key('element-board')));
      final tray = tester.getRect(find.byKey(const Key('puzzle-board-tray')));
      final number = tester.getRect(
        find.byKey(const Key('puzzle-phase-number')),
      );
      final reason = '$id in $window';
      expect(
        grid.width / puzzle.size.columns,
        lessThanOrEqualTo(72.01),
        reason: reason,
      );
      expect(grid.size.longestSide, lessThanOrEqualTo(480.01), reason: reason);
      expect(number.right < tray.left, split, reason: reason);
      final header = tester.getRect(find.byKey(const Key('puzzle-header')));
      final top = split ? tray.top : header.top;
      expect(
        top - 24,
        closeTo(window.height - 20 - tray.bottom, .01),
        reason: reason,
      );
      BoardUiHarness.verifyElements(tester, ElementDeal(puzzle), label: reason);
    }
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
            initialCardEdition: CardEdition.engraved,
            initialLanguage: locale.languageCode,
            unlockedPuzzle: puzzle.id,
          ),
        );
        await openPhase(tester, puzzle.id, strings: strings);
        if (puzzle.awardsFool) await continueFromFool(tester);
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
          _wideDuo,
        ]) {
          _resize(tester, viewport);
          await tester.pumpAndSettle();
          if (viewport.size.shortestSide < 600) {
            final grid = tester.getRect(find.byKey(const Key('element-board')));
            expect(grid.left, greaterThanOrEqualTo(15.99), reason: puzzle.id);
            expect(
              grid.right,
              closeTo(viewport.size.width - grid.left, .01),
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
            initialCardEdition: CardEdition.engraved,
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
            initialCardEdition: CardEdition.engraved,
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
        initialCardEdition: CardEdition.engraved,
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
