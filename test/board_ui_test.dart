import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show dragStroke, openPhase, showPhasePreview;
import 'board_ui_harness.dart';

import 'package:tarot_squared/fool/chapter_panorama.dart';
import 'package:tarot_squared/fool/painted_puzzle_scene.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';

import 'element_touch_replay.dart' show continueFromFool;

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
  late PuzzleCatalog elements;
  late Artwork artwork;

  setUpAll(() async {
    elements = PuzzleCatalog.parse(
      await rootBundle.loadString('assets/puzzles/elements.json'),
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

  testWidgets('a short errand shares the title row until text grows', (
    tester,
  ) async {
    _prepareView(tester);
    _resize(tester, _tablet);
    tester.platformDispatcher.textScaleFactorTestValue = .85;
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: elements,
        artwork: artwork,
        initialCardEdition: CardEdition.engraved,
        initialLanguage: 'en',
        unlockedPuzzle: '006',
      ),
    );
    await openPhase(tester, '006');
    final strings = lookupAppLocalizations(const Locale('en'));
    final title = find.text(strings.fairFareTitle);
    final objective = find.text(strings.fairFareErrand);
    final plaque = find.byKey(
      tester
          .widget<GameplayPainting>(find.byType(GameplayPainting))
          .headerAnchor,
    );
    final caption = tester.widget<Text>(objective).style!;
    expect(tester.widget<Text>(title).style!.fontSize, 22);
    expect(tester.getSize(plaque).height, 64);
    expect(
      tester.getSize(find.byKey(const Key('puzzle-header-rail'))).height,
      50,
    );
    final grid = find.byKey(const Key('element-board'));
    final before = tester.getRect(grid);
    expect(
      tester.getCenter(title).dy,
      closeTo(tester.getCenter(objective).dy, .01),
    );
    expect(
      tester.getRect(title).right,
      lessThan(tester.getRect(objective).left),
    );
    _resize(tester, _tablet);
    await tester.pumpAndSettle();
    expect(tester.getSize(plaque).height, 84);
    expect(tester.widget<Text>(title).style!.fontSize, 24);
    expect(tester.widget<Text>(objective).style, caption);
    expect(tester.getRect(grid), before);
    _resize(tester, _accessibility);
    await tester.pumpAndSettle();
    expect(tester.getSize(plaque).height, greaterThan(64));
    expect(
      tester.getRect(title).bottom,
      lessThan(tester.getRect(objective).top),
    );
  });

  testWidgets('large boards keep the same deal across rotations and folding', (
    tester,
  ) async {
    _prepareView(tester);
    _resize(tester, _wideDuo);
    final puzzle = elements.puzzles.singleWhere((p) => p.id == '003');
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: elements,
        artwork: artwork,
        initialLanguage: 'en',
        initialCardEdition: CardEdition.engraved,
        unlockedPuzzle: puzzle.id,
      ),
    );
    await openPhase(tester, puzzle.id);
    final active = tester.widget<ElementPage>(find.byType(ElementPage)).active!;
    await dragStroke(tester, 'A4 B4 C4 D4 E4 F4', size: puzzle.size);
    expect(active.elements.moves, 1);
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
      ('006', const Size(818, 818), false),
      ('042', const Size(818, 818), true),
      ('005', const Size(600, 600), false),
      ('140', const Size(1366, 600), true),
      ('020', const Size(1024, 1366), false),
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
    final strings = lookupAppLocalizations(locale);
    test('each stop has its own errand / ${locale.languageCode}', () {
      final errands = <String>{};
      for (final puzzle in elements.puzzles) {
        expect(
          errands.add(elementObjective(strings, puzzle)),
          isTrue,
          reason: puzzle.id,
        );
      }
    });

    testWidgets('crowded goals and long objectives / ${locale.languageCode}', (
      tester,
    ) async {
      _prepareView(tester);
      final crowded = elements.puzzles.reduce(
        (a, b) => a.elements.goals.length >= b.elements.goals.length ? a : b,
      );
      final longest = elements.puzzles
          .where((p) => p != crowded)
          .reduce(
            (a, b) =>
                elementObjective(strings, a).length >=
                    elementObjective(strings, b).length
                ? a
                : b,
          );
      for (final puzzle in [crowded, longest]) {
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
        expect(find.text(objective), findsOneWidget);
        final deal = ElementDeal(puzzle);
        for (final viewport in [
          _phone,
          _compact,
          for (final size in const [
            Size(320, 568),
            Size(360, 640),
            Size(375, 667),
          ])
            for (final scale in [1.0, 2.0])
              (
                name: '$size at $scale',
                size: size,
                padding: const FakeViewPadding(top: 20),
                textScale: scale,
              ),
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
  }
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
