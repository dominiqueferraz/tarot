import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show ImageByteFormat, PictureRecorder, SemanticsAction;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show FilledButton, Icons, MaterialApp;
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/painted_puzzle_scene.dart';
import 'package:tarot_squared/fool/power_deck.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/puzzle_presentation.dart';
import 'package:tarot_squared/fool/stroke.dart';
import 'package:tarot_squared/fool/tableau_art.dart';
import 'package:tarot_squared/illustrated_chrome.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';
import 'package:tarot_squared/lives_indicator.dart';
import 'package:tarot_squared/main.dart';

import 'fool_deal_test.dart'
    show
        brokenRoadReplay,
        catalog,
        cells,
        dockReplay,
        dockSize,
        drawbridge,
        drawbridgeLeap,
        fairSplit,
        fairSplitReplay,
        foolsStep,
        guidedRoutes,
        lampReplay,
        lampSize,
        marketDayReplay,
        marketDaySize,
        marketDayVariant,
        marketSize,
        nightFishingReplay,
        openingSize,
        tallCatalog,
        threeMarkerLinkPuzzle,
        wideCatalog;

final english = lookupAppLocalizations(const Locale('en'));
final portuguese = lookupAppLocalizations(const Locale('pt'));
final spanish = lookupAppLocalizations(const Locale('es'));

Finder previewTarget(
  AppLocalizations strings,
  String target,
  String suit,
  int quota,
) => find.bySemanticsLabel(
  strings.labelWithDetail(target, strings.suitAndQuota(suit, quota)),
);

String targetSemantics(
  AppLocalizations strings,
  String cell,
  String name,
  int current,
  int quota, {
  String? suit,
}) {
  final progress = strings.namedTargetProgress(
    name,
    strings.targetProgress(current, quota),
  );
  return strings.labelWithDetail(
    cell,
    suit == null ? progress : strings.labelWithDetail(progress, suit),
  );
}

Future<void> dragStroke(
  WidgetTester tester,
  String route, {
  bool settle = true,
  BoardSize size = openingSize,
}) async {
  final board = tester.getRect(find.byKey(const Key('fool-grid')));
  final pitch = board.width / size.columns;
  final points = cells(route, size: size).map(
    (index) =>
        board.topLeft +
        Offset(
          (size.columnOf(index) + .5) * pitch,
          (size.rowOf(index) + .5) * pitch,
        ),
  );
  final gesture = await tester.startGesture(points.first);
  for (final point in points.skip(1)) {
    await gesture.moveTo(point);
    await tester.pump();
  }
  await gesture.up();
  if (settle) await tester.pumpAndSettle();
}

Future<void> openPhase(
  WidgetTester tester,
  String id, {
  AppLocalizations? strings,
}) async {
  final play = find.text((strings ?? english).play);
  await tester.tap(play);
  await tester.pumpAndSettle();
  final phase = find.byKey(Key('phase-$id'));
  await tester.ensureVisible(phase);
  await tester.tap(phase);
  await tester.pumpAndSettle();
  await tester.ensureVisible(play);
  await tester.tap(play);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork artwork;
  late String catalogSource;
  setUpAll(() async {
    artwork = await Artwork.load();
    catalogSource = await rootBundle.loadString(PuzzleCatalog.assetPath);
  });

  void expectSuitRow(List<Rect> symbols) {
    for (var i = 1; i < symbols.length; i++) {
      final left = symbols[i - 1];
      final right = symbols[i];
      expect(left.center.dy, closeTo(right.center.dy, .01));
      expect(right.left - left.right, closeTo(12, .01));
    }
  }

  Future<({ByteData rgba, int width, int height})> capture(
    WidgetTester tester,
    Finder finder, {
    double density = 1,
  }) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(finder);
    return (await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: density);
      final rgba = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
      final data = (rgba: rgba, width: image.width, height: image.height);
      image.dispose();
      return data;
    }))!;
  }

  test('bundles launch and gameplay paintings for every puzzle', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final puzzles = PuzzleCatalog.parse(catalogSource).puzzles;
    expect(
      manifest.listAssets(),
      containsAll([
        for (final puzzle in puzzles) ...[
          PaintedPuzzleScene.assetFor(puzzle.scene),
          GameplayPainting.assetFor(puzzle.scene),
        ],
      ]),
    );
    for (final puzzle in puzzles) {
      final composition = GameplayComposition.forScene(puzzle.scene);
      final labels = puzzle.targets.values
          .map((target) => target.label)
          .toSet();
      expect(composition.goals.keys.toSet(), labels, reason: puzzle.id);
      for (final bounds in composition.goals.values) {
        expect(composition.foreground.contains(bounds.topLeft), isTrue);
        expect(composition.foreground.contains(bounds.bottomRight), isTrue);
      }
    }
  });

  test(
    'loads the two complete card editions and the original Marseille deck',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final available = manifest.listAssets().toSet();
      for (final (edition, file) in [
        (CardEdition.scenic, 'deck/scenic-marseille/manifest.json'),
        (CardEdition.minimal, 'deck/illustrated-marseille/manifest.json'),
      ]) {
        final document = jsonDecode(
          await rootBundle.loadString(file),
        ) as Map<String, dynamic>;
        final cards = document['cards'] as List<dynamic>;
        final artwork = [
          for (final card in cards)
            (card['artwork'] as String).substring('../../'.length),
        ];
        expect(artwork.toSet(), hasLength(78));
        expect(artwork.every(available.contains), isTrue);
        expect(artwork.first, edition.majorArt(DisplayCard.fool));
      }
      expect(
        DisplayCard.values.where(
          (card) => available.contains(CardEdition.abstractDeck.majorArt(card)),
        ),
        hasLength(22),
      );
    },
  );

  testWidgets(
    'asks before Home and switches to the original presentation from Settings',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final saved = <CardEdition>[];
      await tester.pumpWidget(
        TarotSquaredApp(
          chooseOpening: (_) => 0,
          catalog: catalog,
          artwork: artwork,
          initialLanguage: 'en',
          saveCardEdition: (edition) async => saved.add(edition),
        ),
      );
      expect(find.text(english.chooseCardTheme), findsOneWidget);
      expect(find.text(english.play), findsNothing);
      expect(find.byType(IllustratedWorld), findsNothing);
      final sizes = <Size>{};
      for (final edition in CardEdition.values) {
        final preview = find.byKey(ValueKey('theme-preview-${edition.id}'));
        sizes.add(tester.getSize(preview));
        final image = find.descendant(
          of: preview,
          matching: find.byType(CardArtwork),
        );
        expect(
          tester.widget<CardArtwork>(image).asset,
          edition.majorArt(DisplayCard.fool),
        );
      }
      expect(sizes, hasLength(1));
      final next = find.widgetWithText(FilledButton, english.continueFromTheme);
      expect(tester.widget<FilledButton>(next).onPressed, isNull);
      await tester.tap(find.byKey(const Key('card-edition-minimal')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text(english.appTitle), findsOneWidget);
      expect(saved, [CardEdition.minimal]);
      await tester.tap(find.byTooltip(english.settings));
      await tester.pumpAndSettle();
      expect(find.text(english.minimalCards), findsOneWidget);
      await tester.tap(find.text(english.cardTheme));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('card-edition-abstract')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(english.useDeck));
      await tester.pumpAndSettle();
      expect(saved, [CardEdition.minimal, CardEdition.abstractDeck]);
      expect(find.text(english.abstractCards), findsOneWidget);
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-cover-card')), findsOneWidget);
      await tester.tap(find.text(english.play));
      await tester.pumpAndSettle();
      final home = find.byTooltip(english.home);
      final pathHelp = find.byTooltip(english.howToPlay);
      expect(
        tester.getRect(pathHelp).left - tester.getRect(home).right,
        inInclusiveRange(8, 16),
      );
      expect(find.byIcon(Icons.help_outline_rounded), findsOneWidget);
      final hearts = find.byIcon(Icons.favorite);
      expect(hearts, findsNWidgets(LifePool.capacity));
      expect(
        tester.getCenter(hearts.first).dy,
        tester.getCenter(hearts.last).dy,
      );
      expect(
        tester.getTopLeft(hearts.first).dy,
        greaterThan(tester.getBottomLeft(pathHelp).dy),
      );
      await tester.tap(pathHelp);
      await tester.pumpAndSettle();
      expect(find.text(english.helpTraceBody).hitTestable(), findsOneWidget);
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      final fragments = find.descendant(
        of: find.byTooltip(english.openFoolCard),
        matching: find.byIcon(Icons.style_outlined),
      );
      expect(fragments.hitTestable(), findsOneWidget);
      final chapter = find.text(english.foolChapter);
      final titleButton = tester.getRect(find.byTooltip(english.openFoolCard));
      expect(titleButton.right, closeTo(298, .01));
      expect(titleButton.top, lessThan(tester.getTopLeft(home).dy));
      expect(
        titleButton.bottom,
        greaterThan(tester.getBottomLeft(hearts.last).dy),
      );
      expect(
        tester.getCenter(fragments).dy,
        closeTo(tester.getCenter(chapter).dy, .01),
      );
      expect(tester.getRect(fragments).height, 34);
      final subtitle = find.text(english.foolPrologueSubtitle);
      final subtitleStyle = tester.widget<Text>(subtitle).style!;
      expect(
        subtitleStyle.fontFamily,
        tester.widget<Text>(chapter).style!.fontFamily,
      );
      expect(subtitleStyle.fontSize, 21);
      expect(
        tester.getTopLeft(subtitle).dy,
        greaterThan(tester.getBottomLeft(chapter).dy),
      );
      await tester.tap(subtitle);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('fool-fragment-target')), findsOneWidget);
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(english.home));
      await tester.pumpAndSettle();
      await openPhase(tester, '001');
      expect(find.byKey(const Key('fool-header-rule')), findsOneWidget);
      expect(find.byType(IllustratedWorld), findsNothing);
      final help = find.byTooltip(english.howToPlay);
      expect(
        tester.getCenter(help).dy,
        tester.getCenter(find.byTooltip(english.returnToPath)).dy,
      );
      await tester.tap(help);
      await tester.pumpAndSettle();
      expect(find.text(english.helpTraceBody).hitTestable(), findsOneWidget);
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      await dragStroke(tester, 'C1 C2');
      expect(find.bySemanticsLabel(english.movesRemaining(24)), findsOneWidget);
    },
  );

  testWidgets('tall and wide boards draw and accept edge traces', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (rectangular, route, marker, light) in [
      (tallCatalog, 'D7 E7', 'F7', 2),
      (wideCatalog, 'F1 G1', 'H1', 2),
    ]) {
      final size = rectangular.puzzles.single.size;
      await tester.pumpWidget(
        TarotSquaredApp(
          chooseOpening: (_) => 0,
          initialCardEdition: CardEdition.scenic,
          key: ValueKey(marker),
          catalog: rectangular,
          artwork: artwork,
          initialLanguage: 'en',
        ),
      );
      await openPhase(tester, '002');
      final grid = tester.getRect(find.byKey(const Key('fool-grid')));
      expect(grid.width / grid.height, closeTo(size.aspectRatio, .0001));
      expect(grid.top, greaterThan(0));
      expect(grid.bottom, lessThan(640));
      expect(
        find.bySemanticsLabel(
          targetSemantics(english, marker, english.quayLamp, 0, 44),
        ),
        findsOneWidget,
      );
      await dragStroke(tester, route, size: size);
      expect(find.bySemanticsLabel(english.movesRemaining(24)), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          targetSemantics(english, marker, english.quayLamp, light, 44),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('lands the title and whole grid on a short landscape screen', (
    tester,
  ) async {
    const viewport = Size(780, 390);
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    final fool = tester.getRect(find.byType(FoolSprite));
    expect((Offset.zero & viewport).contains(fool.topLeft), isTrue);
    expect((Offset.zero & viewport).contains(fool.bottomRight), isTrue);
    await openPhase(tester, '001');

    final grid = tester.getRect(find.byKey(const Key('fool-grid')));
    final title = tester.getRect(find.text(english.foolsStepTitle));
    expect(title.right, lessThan(grid.left));
    expect(grid.size.aspectRatio, closeTo(1, .0001));
    expect(
      tester.getSize(find.byKey(const Key('puzzle-phase-number'))).width,
      greaterThanOrEqualTo(40),
    );
    expect(grid.right, lessThan(viewport.width));
    expect(grid.bottom, lessThan(viewport.height));
    await dragStroke(tester, 'C1 C2');
    expect(find.bySemanticsLabel(english.movesRemaining(24)), findsOneWidget);
  });

  for (final phase in ['014', '015', '016']) {
    testWidgets(
      'keeps phase $phase artwork clear of the board on compact screens',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          TarotSquaredApp(
            initialCardEdition: CardEdition.scenic,
            catalog: catalog,
            artwork: artwork,
            initialLanguage: 'en',
            unlockedPuzzle: phase,
          ),
        );
        await openPhase(tester, phase);

        final world = tester.widget<GameplayPainting>(
          find.byType(GameplayPainting),
        );
        final anchor = find.byKey(world.artAnchor);
        final tray = find.byKey(const Key('puzzle-board-tray'));
        final composition = GameplayComposition.forScene(world.scene);
        const image = Size(944, 1680);
        for (final viewport in [const Size(320, 580), const Size(780, 390)]) {
          tester.view.physicalSize = viewport;
          await tester.pumpAndSettle();
          final stageBounds = tester.getRect(anchor);
          final trayBounds = tester.getRect(tray);
          expect(stageBounds.isEmpty, isFalse);
          final Rect window;
          if (viewport.width > viewport.height) {
            expect(stageBounds.right, lessThan(trayBounds.left));
            window = Rect.fromLTWH(
              0,
              0,
              (stageBounds.right + trayBounds.left) / 2,
              viewport.height,
            );
          } else {
            expect(stageBounds.bottom, lessThan(trayBounds.top));
            window = Rect.fromLTWH(0, 0, viewport.width, trayBounds.top);
          }
          final painting = composition.place(
            image,
            stageBounds,
            window,
            portrait: viewport.width < viewport.height,
          );
          expect(painting.size.aspectRatio, closeTo(image.aspectRatio, .0001));
          Offset point(Offset uv) =>
              painting.topLeft +
              Offset(uv.dx * painting.width, uv.dy * painting.height);
          final objective = switch (phase) {
            '015' => english.farBankObjective,
            '016' => english.sharedBerthObjective,
            _ => null,
          };
          final visibleTop =
              objective != null && viewport.width < viewport.height
              ? tester.getBottomLeft(find.text(objective)).dy
              : stageBounds.top;
          for (final goal in [
            ...composition.goals.values,
            if (phase == '015') composition.foreground,
          ]) {
            expect(window.contains(point(goal.topLeft)), isTrue);
            expect(window.contains(point(goal.bottomRight)), isTrue);
            expect(
              point(goal.topLeft).dy,
              greaterThanOrEqualTo(visibleTop),
              reason: '$viewport, stage $stageBounds, tray $trayBounds',
            );
            expect(point(goal.bottomRight).dy, lessThan(stageBounds.bottom));
          }
          expect(trayBounds.bottom, lessThan(viewport.height));
        }
      },
    );
  }

  testWidgets('portrait boards share their width across footprints', (
    tester,
  ) async {
    const viewport = Size(390, 844);
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final edition in CardEdition.values) {
      double? width;
      for (final puzzle in catalog.puzzles) {
        final phase = puzzle.id;
        await tester.pumpWidget(
          TarotSquaredApp(
            key: ValueKey((edition, phase)),
            catalog: catalog,
            artwork: artwork,
            initialLanguage: 'en',
            initialCardEdition: edition,
            unlockedPuzzle: phase,
          ),
        );
        await openPhase(tester, phase);
        final grid = tester.getRect(find.byKey(const Key('fool-grid')));
        width ??= grid.width;
        expect(grid.width, closeTo(width, .01), reason: '$edition $phase');
        expect(grid.size.aspectRatio, closeTo(puzzle.size.aspectRatio, .0001));
        expect(grid.bottom, lessThan(viewport.height));
      }
    }
  });

  testWidgets(
    'portrait terrain surrounds the board and the Abstract rule is visible',
    (tester) async {
      const viewport = Size(390, 844);
      const density = 2.0;
      const surface = Key('gameplay-pixels');
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final (edition, phase) in [
        (CardEdition.scenic, '014'),
        (CardEdition.minimal, '006'),
        (CardEdition.abstractDeck, '014'),
      ]) {
        await tester.pumpWidget(
          RepaintBoundary(
            key: surface,
            child: TarotSquaredApp(
              key: ValueKey((edition, phase)),
              catalog: catalog,
              artwork: artwork,
              initialLanguage: 'en',
              initialCardEdition: edition,
              unlockedPuzzle: phase,
            ),
          ),
        );
        await openPhase(tester, phase);
        if (!edition.isAbstract) {
          final world = find.byType(GameplayPainting);
          final scene = tester.widget<GameplayPainting>(world).scene;
          await tester.runAsync(
            () => precacheImage(
              AssetImage(GameplayPainting.assetFor(scene)),
              tester.element(world),
            ),
          );
          await tester.pumpAndSettle();
        }
        final grid = tester.getRect(find.byKey(const Key('fool-grid')));
        final shot = await capture(
          tester,
          find.byKey(surface),
          density: density,
        );
        int pixel(double x, double y) => shot.rgba.getUint32(
          ((y * density).floor() * shot.width + (x * density).floor()) * 4,
        );
        if (edition.isAbstract) {
          for (final column in [
            grid.left + 8,
            grid.center.dx,
            grid.right - 8,
          ]) {
            expect(
              pixel(column, grid.top - BoardStyle.frameWidth / 2),
              0x252720FF,
            );
          }
        } else {
          for (final y in [grid.center.dy, grid.bottom + 14]) {
            final terrain = {
              for (final x in [
                5.0,
                10.0,
                viewport.width - 10,
                viewport.width - 5,
              ])
                pixel(x, y),
            };
            expect(
              terrain.length,
              greaterThan(1),
              reason: '$edition $phase at $y',
            );
            expect(
              terrain,
              isNot(contains(0xF5EDD9FF)),
              reason: '$edition $phase at $y',
            );
          }
        }
      }
    },
  );

  testWidgets('the illustrated trail translates with the iPad map', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(834, 1194);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();

    final trail = find.byKey(const Key('campaign-trail'));
    final viewport = find.byType(SingleChildScrollView);
    final controller = tester
        .widget<SingleChildScrollView>(viewport)
        .controller!;
    final bounds = tester.getRect(trail);
    final sampleTop = tester.getRect(viewport).top - bounds.top + 48;
    final marker = find.byKey(const Key('phase-medallion-004'));
    final markerStart = tester.getCenter(marker);

    Future<ByteData> trailPixelsAt(double offset) async {
      controller.jumpTo(offset);
      await tester.pumpAndSettle();
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder)..translate(0, -sampleTop - offset);
      tester.widget<CustomPaint>(trail).painter!.paint(canvas, bounds.size);
      final picture = recorder.endRecording();
      final pixels = await tester.runAsync(() async {
        final image = await picture.toImage(bounds.width.floor(), 180);
        final data = await image.toByteData(format: ImageByteFormat.rawRgba);
        image.dispose();
        return data!;
      });
      picture.dispose();
      return pixels!;
    }

    final before = (await trailPixelsAt(0)).buffer.asUint8List();
    expect(before.any((channel) => channel != 0), isTrue);
    for (final offset in [24.0, 48.0, 96.0]) {
      final after = (await trailPixelsAt(offset)).buffer.asUint8List();
      expect(tester.getCenter(marker), markerStart + Offset(0, offset));
      expect(
        listEquals(before, after),
        isTrue,
        reason: 'Scroll offset $offset',
      );
    }
  });

  testWidgets('only unlocked campaign phases open launch dialogs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();

    expect(find.byType(DisplayCardFace), findsNothing);
    final world = find.byType(IllustratedWorld);
    expect(
      tester.widget<IllustratedWorld>(world).landscape,
      StoryLandscape.journey,
    );
    expect(
      tester.getRect(world),
      tester.getRect(find.byKey(const Key('campaign-path'))),
    );
    final edgePanels = find.byKey(const Key('header-edge-fill'));
    expect(edgePanels, findsOneWidget);
    final controls = tester.getRect(edgePanels);
    expect(controls.left, closeTo(0, .01));
    final homeButton = find.byTooltip(english.home);
    final help = find.byTooltip(english.howToPlay);
    expect(tester.getRect(help).left - tester.getRect(homeButton).right, 8);
    expect(controls.right - tester.getRect(help).right, 18);
    final hearts = find.byIcon(Icons.favorite);
    expect(hearts, findsNWidgets(LifePool.capacity));
    final heartRow = tester
        .getRect(hearts.first)
        .expandToInclude(tester.getRect(hearts.last));
    final navigation = tester
        .getRect(homeButton)
        .expandToInclude(tester.getRect(help));
    expect(heartRow.center.dx, closeTo(navigation.center.dx, .01));
    expect(heartRow.top, greaterThan(navigation.bottom));
    await tester.tap(help);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(english.helpTraceDiagram), findsOneWidget);
    expect(find.text(english.helpShapesTab), findsNothing);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    final chapter = find.widgetWithText(StoryPlaque, english.foolChapter);
    expect(chapter, findsOneWidget);
    final fragments = find.descendant(
      of: find.byTooltip(english.openFoolCard),
      matching: find.byIcon(Icons.style_outlined),
    );
    expect(fragments.hitTestable(), findsOneWidget);
    expect(
      tester.getCenter(fragments).dy,
      tester.getCenter(find.text(english.foolChapter)).dy,
    );
    expect(tester.getRect(fragments).height, 34);
    final subtitle = find.text(english.foolPrologueSubtitle);
    expect(tester.widget<Text>(subtitle).style!.fontSize, 21);
    expect(
      tester.getTopLeft(subtitle).dy,
      greaterThan(tester.getBottomLeft(fragments).dy),
    );
    final plaqueBounds = tester.getRect(chapter);
    expect(plaqueBounds.left - controls.right, 12);
    expect(plaqueBounds.right, closeTo(353, .01));
    expect(plaqueBounds.top, controls.top);
    expect(plaqueBounds.bottom, controls.bottom);
    final trail = find.byKey(const Key('campaign-trail'));
    final trailBounds = tester.getRect(trail);
    final join = tester.getRect(chapter).bottomCenter + const Offset(0, 5);
    final scroll = tester
        .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
        .controller!;
    for (final fraction in [0.0, .38, 1.0]) {
      scroll.jumpTo(scroll.position.maxScrollExtent * fraction);
      await tester.pumpAndSettle();
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder)
        ..translate(trailBounds.left - join.dx, trailBounds.top - join.dy);
      tester
          .widget<CustomPaint>(trail)
          .painter!
          .paint(canvas, trailBounds.size);
      final picture = recorder.endRecording();
      final alpha = await tester.runAsync(() async {
        final image = await picture.toImage(1, 1);
        final pixel = await image.toByteData(format: ImageByteFormat.rawRgba);
        image.dispose();
        return pixel!.getUint8(3);
      });
      picture.dispose();
      expect(alpha, fraction == 1 ? 255 : 0);
    }
    scroll.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(fragments);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fool-fragment-target')), findsOneWidget);
    expect(find.text(english.foolFragments(0, 10)), findsOneWidget);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();

    final first = find.byKey(const Key('phase-001'));
    final next = find.byKey(const Key('phase-002'));
    expect(find.text(english.foolsStepTitle), findsOneWidget);
    expect(find.text(english.lamplighterTitle), findsOneWidget);
    final locked = tester
        .getSemantics(
          find.bySemanticsLabel(
            english.labelWithDetail(
              english.phaseLabel(2, english.lamplighterTitle),
              english.cups,
            ),
          ),
        )
        .getSemanticsData();
    expect(locked.value, english.lockedPhase);
    expect(locked.hasAction(SemanticsAction.tap), isFalse);
    final firstMarker = find.byKey(const Key('phase-medallion-001'));
    final nextMarker = find.byKey(const Key('phase-medallion-002'));
    final delta = tester.getCenter(firstMarker) - tester.getCenter(nextMarker);
    final viewport = tester.getRect(find.byType(SingleChildScrollView));
    expect(
      viewport.bottom - tester.getCenter(firstMarker).dy,
      closeTo(math.min(CampaignStyle.lowerMargin, viewport.height * .22), .01),
    );
    expect(
      delta.dy,
      closeTo(
        math.min(
          CampaignStyle.phaseSpacing,
          math.max(
            CampaignStyle.minimumPhaseSpacing,
            viewport.height * CampaignStyle.phaseSpacingFraction,
          ),
        ),
        .01,
      ),
    );
    expect(delta.dx.abs(), greaterThan(50));
    expect(
      tester.getSize(firstMarker),
      const Size.square(CampaignStyle.medallion),
    );
    final foolOnPath = tester.getRect(find.byType(FoolSprite));
    expect(foolOnPath.right, lessThan(tester.getRect(firstMarker).left));
    expect(tester.getSize(first).height, greaterThanOrEqualTo(44));
    expect(tester.getRect(first).overlaps(tester.getRect(next)), isFalse);
    for (final (id, number, locked) in [
      ('001', english.puzzleIndex(1), false),
      ('002', english.puzzleIndex(2), true),
      ('003', english.puzzleIndex(3), true),
    ]) {
      final marker = find.byKey(Key('phase-medallion-$id'));
      final label = find.descendant(of: marker, matching: find.text(number));
      expect(
        tester.widget<Text>(label).style?.fontSize,
        CampaignStyle.phaseNumberSize,
      );
      expect(
        find.descendant(of: marker, matching: find.byIcon(Icons.lock_rounded)),
        locked ? findsOneWidget : findsNothing,
      );
    }
    final preview = find.byKey(const Key('phase-preview'));
    await tester.tapAt(tester.getCenter(nextMarker));
    await tester.pumpAndSettle();
    expect(preview, findsNothing);

    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(preview, findsOneWidget);
    expect(find.byType(ModalBarrier), findsWidgets);
    expect(find.byKey(const Key('campaign-path')), findsOneWidget);
    final close = find.byTooltip(english.close);
    expect(
      tester.widget<Text>(find.text(english.moveLimit(25))).style?.fontFamily,
      'Baskerville',
    );
    expect(
      tester
          .widget<Text>(find.text(english.normalDifficulty))
          .style
          ?.fontFamily,
      'Baskerville',
    );
    final title = find.descendant(
      of: preview,
      matching: find.text(english.foolsStepTitle),
    );
    final previewPin = find.descendant(
      of: preview,
      matching: find.byType(StagePin),
    );
    expect(
      tester.getCenter(previewPin).dx,
      lessThan(tester.getCenter(title).dx),
    );
    expect(
      tester.getCenter(previewPin).dy,
      closeTo(tester.getCenter(title).dy, .01),
    );
    expect(find.text(english.close), findsNothing);
    expect(
      find.descendant(of: close, matching: find.byIcon(Icons.close)),
      findsOneWidget,
    );
    expect(tester.getSize(close), const Size.square(48));
    expect(
      tester.getCenter(close).dx,
      greaterThan(tester.getTopRight(title).dx),
    );
    expect(
      tester.getBottomLeft(close).dy,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('phase-illustration'))).dy,
      ),
    );
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.byType(DisplayCardFace), findsNothing);
    expect(preview, findsNothing);

    await tester.tap(first);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(preview, findsNothing);

    expect(find.text(english.play), findsNothing);
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(title, findsOneWidget);
    expect(
      previewTarget(english, english.trailMarker, english.wands, 30),
      findsOneWidget,
    );
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fool-grid')), findsOneWidget);
    expect(find.text(english.puzzleIndex(1)), findsOneWidget);
    expect(find.bySemanticsLabel(english.puzzleNumber(1)), findsOneWidget);
    final number = tester.getRect(find.byKey(const Key('puzzle-phase-number')));
    final plaque = tester.getRect(
      find.widgetWithText(StoryPlaque, english.foolsStepTitle),
    );
    expect(number.width, greaterThan(50));
    expect(number.center.dx, closeTo(plaque.center.dx, .01));
    expect(number.center.dy, lessThan(plaque.top));
    expect(number.bottom, greaterThan(plaque.top));
    expect(
      tester.getCenter(find.byTooltip(english.returnToPath)).dy,
      closeTo(plaque.center.dy, .01),
    );
    expect(
      tester.getCenter(find.byTooltip(english.howToPlay)).dy,
      closeTo(plaque.center.dy, .01),
    );
    expect(edgePanels, findsNWidgets(2));
    expect(tester.getRect(edgePanels.first).left, closeTo(0, .01));
    expect(tester.getRect(edgePanels.last).right, closeTo(360, .01));
    final returnToPath = find.byTooltip(english.returnToPath);
    expect(tester.getSize(returnToPath).width, greaterThanOrEqualTo(56));
    expect(
      tester.getSize(find.byTooltip(english.howToPlay)).width,
      greaterThanOrEqualTo(56),
    );
    expect(
      find.descendant(
        of: returnToPath,
        matching: find.byIcon(Icons.route_outlined),
      ),
      findsOneWidget,
    );
    await tester.tap(returnToPath);
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('campaign-path')), findsOneWidget);
    expect(find.byType(DisplayCardFace), findsNothing);
    final home = find.byTooltip(english.home);
    expect(
      find.descendant(of: home, matching: find.byIcon(Icons.home_outlined)),
      findsOneWidget,
    );
    await tester.tap(home);
    await tester.pumpAndSettle();
    expect(find.byTooltip(english.settings), findsOneWidget);
  });

  testWidgets('Home and the Path keep the Fool visible without cards', (
    tester,
  ) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    final play = find.widgetWithText(FilledButton, english.play);
    expect(tester.getSize(play).height, inInclusiveRange(48, 80));
    expect(find.byType(FoolSprite), findsOneWidget);
    expect(find.byType(DisplayCardFace), findsNothing);

    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('campaign-path')), findsOneWidget);
    expect(find.byType(DisplayCardFace), findsNothing);
    await tester.tap(find.byTooltip(english.home));
    await tester.pumpAndSettle();
    expect(find.text(english.appTitle), findsOneWidget);
    expect(find.byType(FoolSprite), findsOneWidget);
    expect(find.byType(DisplayCardFace), findsNothing);
  });

  testWidgets('the win dialog shows a fragment only when it is earned', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final night = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '010');
    final saves = <String>[];
    Future<void> start(String saved) => tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        key: ValueKey(saved),
        catalog: catalog,
        artwork: artwork,
        unlockedPuzzle: saved,
        saveUnlock: (id) async => saves.add(id),
      ),
    );

    final reward = find.bySemanticsLabel(english.journeyFragmentFound);
    final box = find.byKey(const Key('fragment-reward-box'));
    await start(night.id);
    await openPhase(tester, night.id);
    expect(reward, findsNothing);
    for (final (trace, _, _) in nightFishingReplay) {
      await dragStroke(tester, trace, size: night.size);
    }
    expect(reward, findsOneWidget);
    expect(
      find.descendant(
        of: box,
        matching: find.text('You obtained a piece of a card'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: box, matching: find.byType(CustomPaint)),
      findsOneWidget,
    );
    final stars = find.bySemanticsLabel(english.starRating(3));
    expect(tester.getBottomLeft(box).dy, lessThan(tester.getTopLeft(stars).dy));
    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('phase-preview')), findsNothing);
    await tester.tap(find.byKey(const Key('view-fool-journey')));
    await tester.pumpAndSettle();
    expect(find.text(english.foolFragments(10, 10)), findsOneWidget);
    expect(find.byKey(const Key('fool-fragment-target')), findsOneWidget);
    expect(saves, ['011']);

    await start(saves.single);
    await openPhase(tester, night.id);
    for (final (trace, _, _) in nightFishingReplay) {
      await dragStroke(tester, trace, size: night.size);
    }
    expect(find.text(english.returnToPath), findsOneWidget);
    expect(reward, findsNothing);
    expect(box, findsNothing);
    expect(saves, ['011']);

    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    final preview = find.byKey(const Key('phase-preview'));
    expect(preview, findsNothing);
    final nextStop = find.byKey(const Key('phase-011'));
    await tester.ensureVisible(nextStop);
    await tester.tap(nextStop);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: preview,
        matching: find.text(english.brokenRoadTitle),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('fool-grid')), findsNothing);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    expect(preview, findsNothing);
    expect(find.byKey(const Key('campaign-path')), findsOneWidget);
    await tester.tap(find.byKey(const Key('view-fool-journey')));
    await tester.pumpAndSettle();
    expect(find.text(english.foolFragments(10, 10)), findsOneWidget);
  });

  testWidgets('The Broken Road rings the bell with aimed Coin traces', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        unlockedPuzzle: '011',
      ),
    );
    await openPhase(tester, '011');
    expect(find.text(english.brokenRoadObjective), findsOneWidget);
    final scene = tester.getRect(find.byKey(const Key('broken-road-scene')));
    final grid = tester.getRect(find.byKey(const Key('fool-grid')));
    expect(
      grid.top - scene.bottom,
      closeTo(
        BoardStyle.spacing + BoardStyle.trayInset + BoardStyle.statusHeight,
        .01,
      ),
    );
    expect(
      find.bySemanticsLabel(english.labelWithDetail('C2', english.roadGap)),
      findsOneWidget,
    );
    final bell = find.byKey(const Key('target-value-E4'));
    await dragStroke(tester, 'B1 E1 E4 B4 B1');
    expect(find.bySemanticsLabel(english.movesRemaining(18)), findsOneWidget);
    expect(tester.widget<Text>(bell).data, english.targetProgress(0, 11));
    for (final (trace, total) in brokenRoadReplay) {
      await dragStroke(tester, trace);
      expect(tester.widget<Text>(bell).data, english.targetProgress(total, 11));
    }
    expect(find.text(english.returnToPath), findsOneWidget);
    expect(find.byKey(const Key('fragment-reward-box')), findsNothing);
  });

  testWidgets('teaches the final Leap and presents the Fool once', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final saves = <String>[];
    final helpSaves = <List<String>>[];
    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        unlockedPuzzle: 'cleared:011',
        saveUnlock: (id) async => saves.add(id),
        saveHelp: (mechanics) async => helpSaves.add(mechanics),
      ),
    );
    await openPhase(tester, '012');
    await tester.tap(find.byTooltip(english.howToPlay));
    await tester.pumpAndSettle();
    final leapTab = find.text(english.leapPower);
    expect(leapTab, findsNothing);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    final leap = find.byKey(const Key('arm-leap'));
    final reward = find.byKey(const Key('leap-acquisition'));
    final deck = find.byKey(const Key('open-power-deck'));
    final card = find.byKey(const Key('deck-fool-card'));
    final grid = find.byKey(const Key('fool-grid'));
    final marker = find.byKey(const Key('target-value-E1'));
    expect(find.text(english.drawbridgeObjective), findsOneWidget);
    expect(deck, findsNothing);
    expect(leap, findsNothing);
    final openingGrid = tester.getRect(grid);
    await dragStroke(tester, 'A1 A2', size: drawbridge.size);
    expect(leap, findsNothing);
    await dragStroke(tester, 'C1 D1', size: drawbridge.size);
    expect(tester.widget<Text>(marker).data, english.targetProgress(2, 6));
    expect(tester.getRect(grid), openingGrid);
    final button = tester.getRect(deck);
    final suits = tester.getRect(find.byKey(const Key('fool-suit-panel')));
    expect(button.width, closeTo(BoardStyle.statusHeight, .01));
    expect(button.height, closeTo(BoardStyle.statusHeight, .01));
    expect(button.bottom, lessThanOrEqualTo(openingGrid.top));
    final face = tester.getRect(find.byKey(const Key('power-deck-face')));
    expect(face.left - suits.right, closeTo(ScoringSuits.symbolGap, .01));
    expect(button.center.dy, closeTo(suits.center.dy, .01));
    expect(leap, findsNothing);
    expect(card, findsNothing);
    expect(find.text(english.leapHint(english.cups)), findsOneWidget);
    await tester.tap(find.byTooltip(english.howToPlay));
    await tester.pumpAndSettle();
    await tester.ensureVisible(leapTab);
    await tester.tap(leapTab);
    await tester.pumpAndSettle();
    expect(find.text(english.helpLeapBody), findsOneWidget);
    expect(
      find.bySemanticsLabel(english.helpLeapDiagram(english.cups)),
      findsOneWidget,
    );
    expect(helpSaves.last, contains('leap'));
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    await dragStroke(tester, 'C1 C2', size: drawbridge.size);
    expect(find.text(english.leapHint(english.cups)), findsOneWidget);
    await tester.tap(deck);
    await tester.pumpAndSettle();
    expect(find.descendant(of: leap, matching: card), findsOneWidget);
    expect(
      find.descendant(of: leap, matching: find.text(english.leapPower)),
      findsOneWidget,
    );
    await tester.tap(leap);
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    expect(find.text(english.leapArmedHint(english.cups)), findsOneWidget);
    await dragStroke(tester, drawbridgeLeap, size: drawbridge.size);
    expect(tester.widget<Text>(marker).data, english.targetProgress(6, 6));
    expect(reward, findsOneWidget);
    final title = find.byKey(const Key('leap-title-box'));
    expect(
      find.descendant(of: title, matching: find.text(english.leapPower)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: title, matching: find.byType(LeapSymbol)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: reward, matching: find.text(english.leapDescription)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: reward,
        matching: find.text(english.leapUsesPerAttempt),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('fool-card-fragment-slots')), findsOneWidget);
    expect(find.byKey(const Key('abstract-fool-card')), findsOneWidget);
    expect(saves, ['013']);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('campaign-path')), findsOneWidget);
    expect(find.byKey(const Key('phase-preview')), findsNothing);
    expect(find.byKey(const Key('fool-grid')), findsNothing);

    final play = find.text(english.play);
    final phase = find.byKey(const Key('phase-012'));
    await tester.ensureVisible(phase);
    await tester.pumpAndSettle();
    await tester.tap(phase);
    await tester.pumpAndSettle();
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(deck, findsNothing);
    await tester.tap(find.byTooltip(english.howToPlay));
    await tester.pumpAndSettle();
    expect(leapTab, findsOneWidget);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    await dragStroke(tester, 'C1 D1', size: drawbridge.size);
    await tester.tap(deck);
    await tester.pumpAndSettle();
    await tester.tap(leap);
    await tester.pumpAndSettle();
    await dragStroke(tester, drawbridgeLeap, size: drawbridge.size);
    expect(reward, findsNothing);
    expect(find.text(english.returnToPath), findsOneWidget);
    expect(saves, ['013']);
  });

  testWidgets('shows the Cups suit and a brief, nonnumeric fading cue', (
    tester,
  ) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
        unlockedPuzzle: '002',
      ),
    );
    await openPhase(tester, '002');
    await tester.tap(find.byTooltip(english.howToPlay));
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.helpAimTab));
    await tester.pumpAndSettle();
    expect(find.text(english.helpFadeBody), findsNothing);
    expect(find.text(english.helpAimBody(english.cups)), findsOneWidget);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    expect(find.text(english.puzzleIndex(2)), findsOneWidget);
    expect(find.bySemanticsLabel(english.puzzleNumber(2)), findsOneWidget);
    expect(find.text(english.lamplighterObjective), findsOneWidget);
    expect(find.bySemanticsLabel(english.cups), findsOneWidget);
    expect(find.bySemanticsLabel(english.wands), findsNothing);
    final paint = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is TableauPainter,
    );
    TableauPainter painter() =>
        tester.widget<CustomPaint>(paint).painter! as TableauPainter;
    PaintedTargetFeedback lamp() => tester
        .widget<GameplayPainting>(find.byType(GameplayPainting))
        .feedback()[TargetLabel.quayLamp]!;
    final hint = find.text(
      english.targetFadingHint(english.quayLamp, english.lightGoal(1)),
    );

    expect(lamp().progress, 0);
    await dragStroke(tester, lampReplay[0].$1, size: lampSize, settle: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(lamp().progress, inExclusiveRange(0, 9 / 44));
    expect(lamp().pulse, greaterThan(0));
    await tester.pumpAndSettle();
    expect(lamp().progress, 9 / 44);
    expect(lamp().pulse, 0);
    expect(painter().progress[lampSize.parseCell('C3')], 9 / 44);
    expect(painter().fadeProgress, 1);
    await dragStroke(tester, lampReplay[1].$1, size: lampSize, settle: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(painter().fadeProgress, inExclusiveRange(0, 1));
    expect(
      painter().progress[lampSize.parseCell('C3')],
      inExclusiveRange(8 / 44, 9 / 44),
    );
    expect(lamp().progress, painter().progress[lampSize.parseCell('C3')]);
    expect(lamp().pulse, 0);
    await tester.pumpAndSettle();
    expect(painter().fadeProgress, 1);
    expect(painter().progress[lampSize.parseCell('C3')], 8 / 44);
    expect(lamp().progress, 8 / 44);
    expect(hint, findsOneWidget);
    expect(find.text('−1'), findsNothing);
    await tester.tap(find.byTooltip(english.howToPlay));
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.helpAimTab));
    await tester.pumpAndSettle();
    expect(find.text(english.helpFadeBody), findsOneWidget);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    final (trace, total) = lampReplay[2];
    await dragStroke(tester, trace, size: lampSize, settle: false);
    await tester.pump();
    expect(lamp().progress, total / 44);
    expect(lamp().pulse, 0);
  });

  testWidgets('renders Marseille titles and numerals inside the frame', (
    tester,
  ) async {
    for (final (width, card, numeral, title) in [
      (70.0, DisplayCard.moon, 'XVIII', 'THE MOON'),
      (184.0, DisplayCard.thirteen, 'XIII', null),
      (184.0, DisplayCard.fool, null, 'THE FOOL'),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Center(
            child: SizedBox(
              width: width,
              child: DisplayCardFace(card: card),
            ),
          ),
        ),
      );
      final face = find.byType(DisplayCardFace);
      final text = find.descendant(of: face, matching: find.byType(Text));
      expect(tester.widgetList<Text>(text).map((widget) => widget.data), [
        ?numeral,
        ?title,
      ]);
      if (numeral != null) {
        final frame = tester.getRect(face);
        final number = tester.getRect(find.text(numeral));
        expect(number.top - frame.top, greaterThan(width * .04));
        expect(number.bottom, lessThan(frame.top + frame.height * .12));
      }
      expect(find.bySemanticsLabel(title ?? numeral!), findsOneWidget);
    }
  });

  testWidgets('changes language and opens the localized first puzzle', (
    tester,
  ) async {
    final saved = <String>[];
    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
        saveLanguage: (code) async => saved.add(code),
      ),
    );
    expect(find.bySemanticsLabel(english.appTitle), findsWidgets);
    expect(find.byType(DisplayCardFace), findsNothing);
    await tester.tap(find.byTooltip(english.settings));
    await tester.pumpAndSettle();
    expect(find.text(english.language), findsOneWidget);
    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(find.text(portuguese.play), findsOneWidget);
    expect(find.text(portuguese.appTitle), findsOneWidget);
    await tester.tap(find.byTooltip(portuguese.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();
    expect(find.text(spanish.play), findsOneWidget);
    expect(saved, ['pt', 'es']);
    await openPhase(tester, '001', strings: spanish);
    expect(find.text(spanish.puzzleIndex(1)), findsOneWidget);
    expect(find.bySemanticsLabel(spanish.puzzleNumber(1)), findsOneWidget);
    expect(find.text(spanish.foolsStepTitle), findsWidgets);
    expect(find.text(spanish.foolsStepObjective), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        targetSemantics(spanish, 'E4', spanish.trailMarker, 0, 30),
      ),
      findsOneWidget,
    );
    expect(find.text(spanish.guideMatch), findsOneWidget);
    expect(find.bySemanticsLabel(spanish.wands), findsOneWidget);
    expect(find.text('Pista'), findsNothing);
    expect(find.text('Reiniciar'), findsNothing);
  });

  testWidgets('reset levels clears saved progress after confirmation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final now = DateTime.utc(2026, 11, 24);
    String? savedProgress = 'cleared:012';
    var savedHelp = ['fading', 'leap'];
    var resets = 0;

    Future<void> launch() async {
      await tester.pumpWidget(
        TarotSquaredApp(
          chooseOpening: (_) => 0,
          initialCardEdition: CardEdition.scenic,
          key: UniqueKey(),
          catalog: catalog,
          artwork: artwork,
          initialLanguage: 'pt',
          unlockedPuzzle: savedProgress,
          savedHelp: savedHelp,
          resetProgress: () async {
            resets++;
            savedProgress = null;
            savedHelp = [];
          },
          savedLives: [
            'v2',
            '${now.add(const Duration(minutes: 10)).millisecondsSinceEpoch}',
          ],
          lifeClock: () => now,
        ),
      );
      await tester.pumpAndSettle();
    }

    await launch();
    await tester.tap(find.byTooltip(portuguese.settings));
    await tester.pumpAndSettle();
    final resetRow = find.text(portuguese.resetLevels);
    final confirm = find.widgetWithText(DialogAction, portuguese.resetLevels);
    await tester.ensureVisible(resetRow);
    await tester.tap(resetRow);
    await tester.pumpAndSettle();
    expect(find.text(portuguese.resetLevelsWarning), findsOneWidget);
    final cancel = find.byWidgetPredicate(
      (widget) =>
          widget is DialogAction && widget.kind == DialogActionKind.secondary,
    );
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(resets, 0);
    expect(savedProgress, 'cleared:012');

    await tester.tap(resetRow);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(PaperDialog),
        matching: find.byTooltip(portuguese.close),
      ),
    );
    await tester.pumpAndSettle();
    expect(resets, 0);
    expect(savedProgress, 'cleared:012');

    await tester.tap(resetRow);
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(resets, 1);
    expect(savedProgress, isNull);
    expect(resetRow, findsNothing);

    for (final relaunch in [false, true]) {
      if (relaunch) await launch();
      await tester.tap(find.text(portuguese.play));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<LivesIndicator>(find.byType(LivesIndicator))
            .lives
            .remaining,
        4,
      );
      await tester.tap(find.byKey(const Key('view-fool-journey')));
      await tester.pumpAndSettle();
      expect(find.text(portuguese.foolFragments(0, 10)), findsOneWidget);
      expect(find.byKey(const Key('abstract-fool-card')), findsNothing);
      await tester.tap(find.byTooltip(portuguese.close));
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(find.byKey(const Key('phase-002'))));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('phase-preview')), findsNothing);
      await tester.tap(find.byKey(const Key('phase-001')));
      await tester.pumpAndSettle();
      final play = find.widgetWithText(FilledButton, portuguese.play);
      expect(tester.widget<FilledButton>(play).onPressed, isNotNull);
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(portuguese.howToPlay));
      await tester.pumpAndSettle();
      expect(find.text(portuguese.helpTraceTab), findsOneWidget);
      expect(find.text(portuguese.helpShapesTab), findsNothing);
      expect(find.text(portuguese.leapPower), findsNothing);
    }
  });

  testWidgets('localizes each mooring cord and its progress', (tester) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'pt',
        unlockedPuzzle: '004',
      ),
    );
    await openPhase(tester, '004', strings: portuguese);
    expect(find.text(portuguese.mooringTitle), findsOneWidget);
    expect(find.text(portuguese.mooringObjective), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        targetSemantics(portuguese, 'C3', portuguese.bowCord, 0, 32),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        targetSemantics(portuguese, 'E5', portuguese.sternCord, 0, 47),
      ),
      findsOneWidget,
    );
    Future<void> openLinkHelp() async {
      await tester.tap(find.byTooltip(portuguese.howToPlay));
      await tester.pumpAndSettle();
      final linksTab = find.text(portuguese.helpLinksTab);
      await tester.ensureVisible(linksTab);
      await tester.tap(linksTab);
      await tester.pumpAndSettle();
    }

    await openLinkHelp();
    expect(find.text(portuguese.helpLinkBody), findsOneWidget);
    expect(find.text(portuguese.helpLinkedHitBody), findsNothing);
    await tester.tap(find.byTooltip(portuguese.close));
    await tester.pumpAndSettle();
    await dragStroke(tester, dockReplay.first.$1, size: dockSize);
    await openLinkHelp();
    expect(find.text(portuguese.helpLinkedHitBody), findsOneWidget);
    expect(
      find.bySemanticsLabel(portuguese.helpLinkAimDiagram),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip(portuguese.close));
    await tester.pumpAndSettle();
  });

  testWidgets('the market fits a compact phone and names both pans', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'pt',
        unlockedPuzzle: '005',
      ),
    );
    await openPhase(tester, '005', strings: portuguese);
    expect(find.text(portuguese.ferrymansFareTitle), findsOneWidget);
    expect(find.text(portuguese.ferrymansFareObjective), findsOneWidget);
    final bounds = tester.getRect(find.byKey(const Key('fool-grid')));
    expect(bounds.width, closeTo(bounds.height, .01));
    expect(bounds.bottom, lessThan(640));
    await dragStroke(tester, 'D4 E4', size: marketSize);
    expect(
      find.bySemanticsLabel(
        targetSemantics(portuguese, 'C4', portuguese.westPan, 0, 40),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        targetSemantics(portuguese, 'F4', portuguese.eastPan, 2, 48),
      ),
      findsOneWidget,
    );
    await dragStroke(tester, 'C4 F4 F7 C7 C4', size: marketSize);
    expect(find.text(portuguese.linkMovesRemaining(2)), findsOneWidget);
  });

  testWidgets(
    'Market Day shows its story and scoring suits in the preview and board',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        TarotSquaredApp(
          chooseOpening: (_) => 0,
          initialCardEdition: CardEdition.scenic,
          catalog: catalog,
          artwork: artwork,
          initialLanguage: 'es',
          unlockedPuzzle: '006',
        ),
      );
      final play = find.text(spanish.play);
      await tester.tap(play);
      await tester.pumpAndSettle();
      final marketPhase = find.byKey(const Key('phase-006'));
      await tester.ensureVisible(marketPhase);
      expect(
        tester
            .getRect(marketPhase)
            .overlaps(tester.getRect(find.byKey(const Key('phase-005')))),
        isFalse,
      );
      final phaseLabel = RegExp.escape(
        spanish.phaseLabel(6, spanish.marketDayTitle),
      );
      expect(
        find.bySemanticsLabel(
          RegExp(
            '$phaseLabel.*${spanish.wands}.*${spanish.cups}.*${spanish.coins}',
          ),
        ),
        findsOneWidget,
      );
      await tester.tap(marketPhase);
      await tester.pumpAndSettle();
      expect(find.text(spanish.marketDayStory), findsOneWidget);
      expect(find.text(spanish.marketDayObjective), findsNothing);
      final counts = <Offset>[];
      for (final (suit, name, target, quota) in [
        (Suit.wand, spanish.wands, spanish.marketLamp, 16),
        (Suit.cup, spanish.cups, spanish.marketInlet, 23),
        (Suit.coin, spanish.coins, spanish.paymentPan, 28),
      ]) {
        final tile = previewTarget(spanish, target, name, quota);
        final count = find.descendant(of: tile, matching: find.text('$quota'));
        final symbol = find.descendant(
          of: tile,
          matching: find.byWidgetPredicate(
            (widget) => widget is CustomPaint && widget.painter is SuitPainter,
          ),
        );
        expect(tile, findsOneWidget);
        expect(count, findsOneWidget);
        expect(
          tester.widget<CustomPaint>(symbol).painter,
          isA<SuitPainter>().having((painter) => painter.suits, 'suits', {
            suit,
          }),
        );
        counts.add(tester.getCenter(count));
      }
      expect(counts.map((count) => count.dy).toSet(), hasLength(1));
      expect(counts[0].dx, lessThan(counts[1].dx));
      expect(counts[1].dx, lessThan(counts[2].dx));
      expect(find.textContaining(spanish.waterGoal(23)), findsNothing);
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pumpAndSettle();
      expect(find.text(spanish.marketDayObjective), findsOneWidget);
      final panel = find.byKey(const Key('fool-suit-panel'));
      final symbols = <Rect>[];
      for (final (suit, name) in [
        (Suit.wand, spanish.wands),
        (Suit.cup, spanish.cups),
        (Suit.coin, spanish.coins),
      ]) {
        final badge = find.byKey(Key('puzzle-suit-${suit.name}'));
        expect(find.descendant(of: panel, matching: badge), findsOneWidget);
        expect(find.bySemanticsLabel(name), findsOneWidget);
        symbols.add(tester.getRect(badge));
      }
      expectSuitRow(symbols);
      final grid = tester.getRect(find.byKey(const Key('fool-grid')));
      expect(tester.getRect(panel).bottom, lessThanOrEqualTo(grid.top));
      expect(grid.bottom, lessThan(640));
      for (final cell in ['B7', 'F7']) {
        final wall = find.bySemanticsLabel(
          spanish.labelWithDetail(cell, spanish.wall),
        );
        expect(wall, findsOneWidget);
        expect(
          tester
              .getSemantics(wall)
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isFalse,
        );
      }
      await dragStroke(tester, 'E3 D3', size: marketDaySize);
      await dragStroke(tester, 'D3 E3', size: marketDaySize);
      expect(
        find.bySemanticsLabel(
          targetSemantics(
            spanish,
            'C3',
            spanish.marketLamp,
            2,
            16,
            suit: spanish.wands,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          targetSemantics(
            spanish,
            'F3',
            spanish.marketInlet,
            2,
            23,
            suit: spanish.cups,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          targetSemantics(
            spanish,
            'C5',
            spanish.paymentPan,
            0,
            28,
            suit: spanish.coins,
          ),
        ),
        findsOneWidget,
      );
      final painting = tester.widget<GameplayPainting>(
        find.byType(GameplayPainting),
      );
      final targets = painting.feedback;
      expect(painting.scene, PuzzleScene.breadStall);
      expect(find.byType(PaintedPuzzleScene), findsNothing);
      expect(
        tester.getRect(find.byKey(painting.artAnchor)).bottom,
        lessThan(
          tester.getTopLeft(find.byKey(const Key('puzzle-board-tray'))).dy,
        ),
      );
      expect(targets()[TargetLabel.marketLamp]!.progress, closeTo(2 / 16, .01));
      expect(
        targets()[TargetLabel.marketInlet]!.progress,
        closeTo(2 / 23, .01),
      );
      for (final (trace, _, _, _) in marketDayReplay.skip(2)) {
        await dragStroke(tester, trace, size: marketDaySize);
      }
      expect(targets().values.every((target) => target.progress == 1), isTrue);
      expect(targets().values.every((target) => target.pulse == 0), isTrue);
      expect(find.text(spanish.returnToPath), findsOneWidget);
      await tester.tap(find.text(spanish.returnToPath));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('phase-preview')), findsNothing);
      final nextStop = find.byKey(const Key('phase-007'));
      await tester.ensureVisible(nextStop);
      await tester.tap(nextStop);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('phase-preview')),
          matching: find.text(spanish.fairSplitTitle),
        ),
        findsOneWidget,
      );
      expect(find.text(spanish.fairSplitObjective), findsOneWidget);
      expect(
        previewTarget(spanish, spanish.westFloat, spanish.cups, 50),
        findsOneWidget,
      );
      expect(
        previewTarget(spanish, spanish.eastFloat, spanish.cups, 58),
        findsOneWidget,
      );
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pumpAndSettle();
      expect(find.text(spanish.retry), findsNothing);
      expect(
        tester.getRect(find.byKey(const Key('fool-grid'))).bottom,
        lessThan(640),
      );

      expect(
        find.bySemanticsLabel(
          targetSemantics(spanish, 'B3', spanish.westFloat, 0, 50),
        ),
        findsOneWidget,
      );
      for (final (step, (trace, west, east)) in fairSplitReplay.indexed) {
        await dragStroke(tester, trace, size: fairSplit.size);
        expect(
          tester.widget<Text>(find.byKey(const Key('target-value-B3'))).data,
          spanish.targetProgress(west, 50),
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('target-value-E6'))).data,
          spanish.targetProgress(east, 58),
        );
        if (step == 9) {
          expect(find.text(spanish.fillTogetherHint), findsOneWidget);
          expect(find.text(spanish.retry), findsNothing);
        }
      }
      expect(find.text(spanish.fillTogetherHint), findsNothing);
      expect(find.bySemanticsLabel(spanish.starRating(3)), findsOneWidget);
    },
  );

  testWidgets('two and four scoring suits fit on one row on a compact board', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (count, suits) in [
      (2, [Suit.wand, Suit.cup]),
      (4, [Suit.wand, Suit.cup, Suit.coin, Suit.sword]),
    ]) {
      await tester.pumpWidget(
        TarotSquaredApp(
          chooseOpening: (_) => 0,
          initialCardEdition: CardEdition.scenic,
          key: ValueKey(count),
          catalog: marketDayVariant(catalogSource, suitCount: count),
          artwork: artwork,
          initialLanguage: 'en',
        ),
      );
      await openPhase(tester, '006');
      final panel = tester.getRect(find.byKey(const Key('fool-suit-panel')));
      final moves = tester.getRect(find.byKey(const Key('board-moves')));
      final symbols = [
        for (final suit in suits)
          tester.getRect(find.byKey(Key('puzzle-suit-${suit.name}'))),
      ];
      expectSuitRow(symbols);
      expect(panel.right, lessThan(moves.left));
      expect(panel.center.dy, closeTo(moves.center.dy, .01));
    }
  });

  testWidgets('scoring suit symbols keep localized labels without text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final art in [artwork, artwork.minimalist]) {
      for (var mask = 1; mask < (1 << Suit.values.length); mask++) {
        final suits = {
          for (final (index, suit) in Suit.values.indexed)
            if (mask & (1 << index) != 0) suit,
        };
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: ScoringSuits(
                artwork: art,
                suits: suits,
                strings: spanish,
                size: 26,
              ),
            ),
          ),
        );
        for (final suit in suits) {
          final name = suitName(spanish, suit);
          expect(find.bySemanticsLabel(name), findsOneWidget);
          expect(find.text(name), findsNothing);
        }
      }
    }
    semantics.dispose();
  });

  testWidgets('scoring suit silhouettes share size, alignment and spacing', (
    tester,
  ) async {
    const density = 4.0;
    const surface = Key('scoring-suit-pixels');
    for (final art in [artwork, artwork.minimalist]) {
      for (final limit in [170.0, 84.0]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: RepaintBoundary(
                key: surface,
                child: ScoringSuits(
                  artwork: art,
                  suits: Suit.values.toSet(),
                  strings: english,
                  size: 26,
                  maxWidth: limit,
                ),
              ),
            ),
          ),
        );
        final row = find.byKey(surface);
        final rowBounds = tester.getRect(row);
        expect(rowBounds.width, lessThanOrEqualTo(limit + .01));
        final shot = await capture(tester, row, density: density);
        Rect? previous;
        for (final suit in Suit.values) {
          final slot = tester
              .getRect(find.byKey(Key('puzzle-suit-${suit.name}')))
              .shift(-rowBounds.topLeft);
          var left = shot.width;
          var top = shot.height;
          var right = 0;
          var bottom = 0;
          final firstColumn = (slot.left * density).floor();
          final lastColumn = math.min(
            (slot.right * density).ceil(),
            shot.width,
          );
          for (var y = 0; y < shot.height; y++) {
            for (var x = firstColumn; x < lastColumn; x++) {
              if (shot.rgba.getUint8((y * shot.width + x) * 4 + 3) < 128) {
                continue;
              }
              left = math.min(left, x);
              top = math.min(top, y);
              right = math.max(right, x + 1);
              bottom = math.max(bottom, y + 1);
            }
          }
          final bounds = Rect.fromLTRB(
            left / density,
            top / density,
            right / density,
            bottom / density,
          );
          final reason = '$suit at $limit, Abstract ${art.isMinimalist}';
          expect(
            bounds.longestSide,
            closeTo(slot.height * .8, .5),
            reason: reason,
          );
          expect(bounds.center.dx, closeTo(slot.center.dx, .5), reason: reason);
          expect(bounds.center.dy, closeTo(slot.center.dy, .5), reason: reason);
          if (previous != null) {
            expect(
              bounds.left - previous.right,
              closeTo(12, .5),
              reason: reason,
            );
          }
          previous = bounds;
        }
      }
    }
  });

  testWidgets('the board connector joins all three linked markers', (
    tester,
  ) async {
    final puzzle = threeMarkerLinkPuzzle(catalogSource);
    final deal = PuzzleDeal(puzzle);
    deal.play(cells('C3 F3 F6 C6 C3', size: marketDaySize));
    const extent = 700;
    const rgbaBlue = 0x194D68FF;
    for (final art in [artwork, artwork.minimalist]) {
      final recorder = PictureRecorder();
      TableauPainter(
        artwork: art,
        puzzle: puzzle,
        board: deal.board,
        path: const [],
        preview: null,
        demonstration: null,
        guideTime: 0,
        progress: {for (final cell in puzzle.targets.keys) cell: 0},
        link: deal.link,
      ).paint(Canvas(recorder), const Size.square(700));
      final picture = recorder.endRecording();
      final pixels = await tester.runAsync(() async {
        final image = await picture.toImage(extent, extent);
        final data = await image.toByteData(format: ImageByteFormat.rawRgba);
        image.dispose();
        return data!;
      });
      picture.dispose();

      for (final (column, row) in [(400, 245), (400, 395), (250, 395)]) {
        final connectorPixels = [
          for (var y = row - 15; y <= row + 15; y++)
            for (var x = column - 15; x <= column + 15; x++)
              if (pixels!.getUint32((y * extent + x) * 4) == rgbaBlue) (x, y),
        ];
        expect(connectorPixels, isNotEmpty, reason: 'Edge at ($column, $row)');
      }
    }
  });

  testWidgets('touch traces teach and only offer retry after failure', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var openingChoices = 0;
    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (count) {
          expect(count, greaterThan(1));
          return ++openingChoices;
        },
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await openPhase(tester, '001');
    expect(find.text(english.moveLimit(25)), findsOneWidget);
    expect(find.text(english.foolsStepObjective), findsOneWidget);
    final suitLabels = {
      Suit.wand: english.wand,
      Suit.cup: english.cup,
      Suit.sword: english.sword,
      Suit.coin: english.coin,
    };
    Finder variantPiece(int opening, int other) {
      final board = foolsStep.openings[opening];
      final different = foolsStep.openings[other];
      final changed = board.indexed.firstWhere(
        (piece) => piece.$2 != different[piece.$1],
      );
      return find.bySemanticsLabel(
        english.labelWithDetail(
          foolsStep.size.cellLabel(changed.$1),
          suitLabels[changed.$2]!,
        ),
      );
    }

    expect(variantPiece(1, 0), findsOneWidget);
    final helpBubble = find.byKey(const Key('fool-help-bubble'));
    expect(helpBubble, findsOneWidget);
    expect(find.text(english.guideMatch), findsOneWidget);
    final help = find.byTooltip(english.howToPlay);
    await tester.tap(help);
    await tester.pumpAndSettle();
    final helpDialog = find.widgetWithText(PaperDialog, english.howToPlay);
    Finder helpText(String text) =>
        find.descendant(of: helpDialog, matching: find.text(text));
    final close = find.byTooltip(english.close);
    final closePosition = tester.getCenter(close);
    await tester.ensureVisible(helpText(english.helpMovesBody));
    await tester.pumpAndSettle();
    expect(helpText(english.helpMovesBody).hitTestable(), findsOneWidget);
    expect(tester.getCenter(close), closePosition);
    expect(find.bySemanticsLabel(english.helpTraceDiagram), findsOneWidget);
    expect(helpText(english.puzzleIndex(1)), findsNothing);
    expect(helpText(english.helpRefillBody), findsNothing);
    expect(helpText(english.helpAimTab), findsNothing);
    expect(helpText(english.helpShapesTab), findsNothing);
    expect(helpText(english.helpLinksTab), findsNothing);
    expect(helpText(english.leapPower), findsNothing);
    await tester.tap(close);
    await tester.pumpAndSettle();
    final suit = find.bySemanticsLabel(english.wands);
    expect(suit, findsOneWidget);
    final ridge = tester.getRect(find.byKey(const Key('fool-ridge')));
    final suitPanel = tester.getRect(find.byKey(const Key('fool-suit-panel')));
    final grid = tester.getRect(find.byKey(const Key('fool-grid')));
    expect(grid.contains(tester.getTopLeft(helpBubble)), isTrue);
    expect(grid.contains(tester.getBottomRight(helpBubble)), isTrue);
    final touch = await tester.startGesture(tester.getCenter(helpBubble));
    await tester.pump();
    expect(helpBubble, findsNothing);
    await touch.cancel();
    await tester.pumpAndSettle();
    expect(helpBubble, findsOneWidget);
    expect(suitPanel.top, greaterThan(ridge.bottom));
    expect(suitPanel.bottom, lessThanOrEqualTo(grid.top));
    expect(suitPanel.width, lessThan(suitPanel.height));
    expect(ridge.left, moreOrLessEquals(grid.left));
    expect(tester.getRect(suit).center.dx, lessThan(grid.center.dx));
    final moves = find.bySemanticsLabel(english.movesRemaining(25));
    expect(
      tester.getRect(moves).center.dy,
      moreOrLessEquals(suitPanel.center.dy),
    );
    expect(tester.getRect(moves).center.dx, greaterThan(grid.center.dx));
    expect(tester.getRect(moves).bottom, lessThan(grid.top));
    final markerValue = find.byKey(const Key('target-value-E4'));
    double ridgeLight() => tester
        .widget<GameplayPainting>(find.byType(GameplayPainting))
        .feedback()[TargetLabel.trailMarker]!
        .progress;
    expect(ridgeLight(), 0);
    expect(
      tester.widget<Text>(markerValue).data,
      english.targetProgress(0, 30),
    );
    expect(find.text(english.targetProgress(0, 30)), findsOneWidget);
    expect(grid.top - ridge.bottom, greaterThanOrEqualTo(10));
    await dragStroke(tester, 'A2 B2');
    expect(find.text(english.moveLimit(25)), findsOneWidget);
    await dragStroke(tester, 'C1 D1 C1 C2');
    for (var step = 1; step < guidedRoutes.length; step++) {
      expect(helpBubble, findsOneWidget);
      await tester.tap(help);
      await tester.pumpAndSettle();
      expect(helpText(english.helpRefillBody), findsOneWidget);
      expect(helpText(english.helpAimTab), findsNWidgets(step >= 4 ? 1 : 0));
      expect(helpText(english.helpLinksTab), findsNothing);
      await tester.tap(helpText(english.helpShapesTab));
      await tester.pumpAndSettle();
      expect(
        helpText(
          step == 1 ? english.helpSquareBody : english.helpRectangleBody,
        ),
        findsOneWidget,
      );
      expect(
        helpText(english.helpAreaProgressBody(1, 4)),
        findsNWidgets(step >= 3 ? 1 : 0),
      );
      expect(
        helpText(english.helpWildCornersBody),
        findsNWidgets(step >= 5 ? 1 : 0),
      );
      if (step == 4) {
        await tester.tap(helpText(english.helpAimTab));
        await tester.pumpAndSettle();
        expect(
          helpText(english.helpAimBody(english.wands)).hitTestable(),
          findsOneWidget,
        );
      }
      await tester.tap(close);
      await tester.pumpAndSettle();
      if (step == 1) {
        expect(find.text(english.guideSquare), findsOneWidget);
      } else if (step == 2) {
        expect(find.text(english.guideRectangle), findsOneWidget);
      } else if (step == 3) {
        expect(
          find.text(
            english.guideWithGains(
              english.guideEnclose(english.wands, 4),
              english.targetGain(english.trailMarker, english.lightGoal(11)),
            ),
          ),
          findsOneWidget,
        );
      } else if (step == 4) {
        expect(
          tester.widget<Text>(markerValue).data,
          english.targetProgress(11, 30),
        );
        expect(
          find.text(
            english.guideWithGains(
              english.guideAim(english.wands),
              english.targetGain(english.trailMarker, english.lightGoal(2)),
            ),
          ),
          findsOneWidget,
        );
      } else if (step == 5) {
        expect(
          tester.widget<Text>(markerValue).data,
          english.targetProgress(13, 30),
        );
        expect(find.text(english.guideWildcard), findsOneWidget);
      }
      await dragStroke(tester, guidedRoutes[step], settle: step != 3);
      if (step == 3) {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(ridgeLight(), inExclusiveRange(0, 11 / 30));
        await tester.pumpAndSettle();
        expect(ridgeLight(), 11 / 30);
      }
    }
    expect(helpBubble, findsNothing);
    expect(suit, findsOneWidget);
    expect(
      tester.widget<Text>(markerValue).data,
      english.targetProgress(13, 30),
    );
    expect(find.text(english.moveLimit(19)), findsOneWidget);
    expect(find.text(english.retry), findsNothing);
    expect(find.text('Hint'), findsNothing);
    expect(find.text('Restart'), findsNothing);

    final replay = PuzzleDeal(foolsStep, openingIndex: 1);
    for (final route in guidedRoutes) {
      replay.play(cells(route));
    }
    final size = foolsStep.size;
    while (!replay.finished) {
      final setup = [
        for (var cell = 0; cell < size.cellCount; cell++)
          for (final next in size.neighbours(cell))
            if (replay.inspect([cell, next])?.totalGain == 0) [cell, next],
      ].first;
      replay.play(setup);
      final route = setup.map(size.cellLabel).join(' ');
      await dragStroke(tester, route);
    }
    expect(replay.lost, isTrue);
    expect(find.text(english.moveLimit(0)), findsOneWidget);
    expect(find.text(english.movesRemaining(0)), findsOneWidget);
    await tester.tap(find.text(english.retry));
    await tester.pumpAndSettle();
    expect(find.text(english.moveLimit(25)), findsOneWidget);
    expect(
      tester.widget<Text>(markerValue).data,
      english.targetProgress(0, 30),
    );
    expect(find.text(english.retry), findsNothing);
    expect(variantPiece(1, 0), findsOneWidget);
    expect(openingChoices, 1);

    await tester.tap(find.byTooltip(english.returnToPath));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(DialogAction, english.returnToPath));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('phase-001')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();
    expect(openingChoices, 2);
    expect(variantPiece(2, 1), findsOneWidget);
  });

  testWidgets('centers the hearts and countdown below campaign controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    var now = DateTime.utc(2026, 1, 1);

    await tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        initialLanguage: 'en',
        catalog: catalog,
        artwork: artwork,
        lifeClock: () => now,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();

    final indicator = find.byType(LivesIndicator);
    final lives = tester.widget<LivesIndicator>(indicator).lives;
    final hearts = find.descendant(
      of: indicator,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Icon &&
            (widget.icon == Icons.favorite ||
                widget.icon == Icons.heart_broken),
      ),
    );
    final countdown = find.text(english.refillsIn('20:00'));
    final home = find.byTooltip(english.home);
    final help = find.byTooltip(english.howToPlay);
    Iterable<double?> sizes() =>
        tester.widgetList<Icon>(hearts).map((icon) => icon.size);
    void expectCentered({required bool refilling}) {
      final navigation = tester
          .getRect(home)
          .expandToInclude(tester.getRect(help));
      final center = Offset(
        navigation.center.dx,
        tester.getCenter(indicator).dy,
      );
      final row = tester
          .getRect(hearts.first)
          .expandToInclude(tester.getRect(hearts.last));
      expect(row.center.dx, closeTo(center.dx, .01));
      expect(row.top, greaterThan(navigation.bottom));
      expect(row.height, closeTo(refilling ? 16 : 19, .01));
      if (refilling) {
        final caption = tester.getRect(countdown);
        expect(caption.center.dx, closeTo(center.dx, .01));
        expect(caption.top, greaterThan(row.bottom));
        expect(row.expandToInclude(caption).center.dy, closeTo(center.dy, .01));
      } else {
        expect(row.center.dy, closeTo(center.dy, .01));
      }
    }

    expect(sizes(), List.filled(LifePool.capacity, 19));
    expect(countdown, findsNothing);
    expectCentered(refilling: false);

    lives.loseLife();
    await tester.pumpAndSettle();
    expect(sizes(), List.filled(LifePool.capacity, 16));
    expectCentered(refilling: true);

    tester.view.physicalSize = const Size(800, 360);
    tester.view.padding = const FakeViewPadding(left: 48, right: 60);
    await tester.pumpAndSettle();
    expectCentered(refilling: true);

    now = now.add(const Duration(minutes: 20));
    await tester.pump(const Duration(seconds: 1));
    expect(sizes(), List.filled(LifePool.capacity, 19));
    expect(countdown, findsNothing);
    expectCentered(refilling: false);
  });

  testWidgets('confirms leaving and reopens play as individual lives refill', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final source = jsonDecode(catalogSource) as Map<String, dynamic>;
    final lamp =
        (source['puzzles'] as List<dynamic>)[1] as Map<String, dynamic>;
    lamp['moves'] = 1;
    lamp['par'] = 1;
    (lamp['target'] as Map<String, dynamic>)['quota'] = 2;
    source['puzzles'] = [lamp];
    final quickCatalog = PuzzleCatalog.parse(jsonEncode(source));

    var now = DateTime.utc(2026, 1, 1);
    const refillTime = Duration(minutes: 20);
    final firstRefill = now.add(refillTime);
    final expectedBalance = ['v2'];
    List<String>? saved;
    void expectLifeSpent() {
      expectedBalance.add('${now.add(refillTime).millisecondsSinceEpoch}');
      expect(saved, expectedBalance);
    }

    var saves = 0;
    Future<void> launch() => tester.pumpWidget(
      TarotSquaredApp(
        chooseOpening: (_) => 0,
        initialCardEdition: CardEdition.scenic,
        catalog: quickCatalog,
        artwork: artwork,
        initialLanguage: 'en',
        savedLives: saved,
        saveLives: (balance) async {
          saved = balance;
          saves++;
        },
        lifeClock: () => now,
      ),
    );

    final phase = find.byKey(const Key('phase-002'));
    final play = find.text(english.play);
    Future<void> enterDeal() async {
      await tester.tap(phase);
      await tester.pumpAndSettle();
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pumpAndSettle();
    }

    await launch();
    await openPhase(tester, '002');
    expect(find.byType(LifeStatus), findsNothing);
    await dragStroke(tester, 'A1 B1', size: lampSize);
    expect(saved, isNull);
    await tester.tap(find.byTooltip(english.returnToPath));
    await tester.pumpAndSettle();
    expect(find.text(english.leavePuzzleWarning), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNWidgets(5));
    final keepPlaying = find.widgetWithText(DialogAction, english.keepPlaying);
    final leave = find.widgetWithText(DialogAction, english.returnToPath);
    expect(
      tester.widget<DialogAction>(keepPlaying).kind,
      DialogActionKind.secondary,
    );
    expect(
      tester.widget<DialogAction>(leave).kind,
      DialogActionKind.destructive,
    );
    expect(tester.getSize(keepPlaying).height, tester.getSize(leave).height);
    expect(saved, isNull);
    await tester.tap(find.text(english.keepPlaying));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fool-grid')), findsOneWidget);
    expect(find.bySemanticsLabel(english.movesRemaining(1)), findsOneWidget);
    expect(saved, isNull);
    await tester.tap(find.byTooltip(english.returnToPath));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    expect(find.text(english.leavePuzzleWarning), findsNothing);
    expect(saved, isNull);
    await tester.tap(find.byTooltip(english.returnToPath));
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    expectLifeSpent();
    expect(find.byIcon(Icons.favorite), findsNWidgets(4));
    expect(find.byIcon(Icons.heart_broken), findsOneWidget);

    now = now.add(const Duration(minutes: 2));
    await tester.pump(const Duration(seconds: 1));
    await enterDeal();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(english.leavePuzzleWarning), findsOneWidget);
    expect(find.byIcon(Icons.heart_broken), findsOneWidget);
    expect(find.text(english.refillsIn('18:00')), findsOneWidget);
    expect(saved, expectedBalance);
    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    expectLifeSpent();
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(english.refillsIn('17:59')), findsOneWidget);
    await enterDeal();
    expect(find.byType(LifeStatus), findsNothing);
    expect(find.text(english.refillsIn('17:59')), findsNothing);

    for (var remaining = 2; remaining >= 0; remaining--) {
      await dragStroke(tester, 'A2 B2', size: lampSize);
      expect(find.byIcon(Icons.heart_broken), findsNWidgets(5 - remaining));
      expect(
        find.textContaining(english.noLivesLeft),
        remaining == 0 ? findsOneWidget : findsNothing,
      );
      expectLifeSpent();
      now = now.add(const Duration(minutes: 5));
      if (remaining == 2) {
        expect(find.text(english.retry), findsOneWidget);
        final close = find.byTooltip(english.close).hitTestable();
        expect(close, findsOneWidget);
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('campaign-path')), findsOneWidget);
        expect(find.byKey(const Key('fool-grid')), findsNothing);
        expect(saved, expectedBalance);
        await enterDeal();
      } else if (remaining > 0) {
        await tester.tap(find.text(english.retry));
        await tester.pumpAndSettle();
        expect(saved, expectedBalance);
      }
    }
    expect(saves, 5);
    expect(find.text(english.retry), findsNothing);
    expect(find.text(english.noLivesRefillsIn('07:59')), findsOneWidget);
    expect(find.byType(DialogPanel), findsOneWidget);
    expect(
      find.widgetWithText(DialogAction, english.returnToPath),
      findsOneWidget,
    );
    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    expect(find.text(english.leavePuzzleWarning), findsNothing);
    expect(saves, 5);
    expect(find.byIcon(Icons.heart_broken), findsNWidgets(5));
    await tester.tap(phase);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, english.noLivesLeft),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.text(english.noLivesLeft));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fool-grid')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await launch();
    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.heart_broken), findsNWidgets(5));
    await tester.tap(phase);
    await tester.pumpAndSettle();
    final preview = find.byKey(const Key('phase-preview'));
    Finder inPreview(Finder matching) =>
        find.descendant(of: preview, matching: matching);
    expect(inPreview(find.text(english.refillsIn('02:59'))), findsOneWidget);

    now = firstRefill;
    await tester.pump(const Duration(minutes: 3));
    expect(inPreview(find.byIcon(Icons.favorite)), findsOneWidget);
    expect(inPreview(find.text(english.refillsIn('02:00'))), findsOneWidget);
    now = firstRefill.add(const Duration(minutes: 2));
    await tester.pump(const Duration(minutes: 2));
    expect(inPreview(find.byIcon(Icons.favorite)), findsNWidgets(2));
    expect(inPreview(find.text(english.refillsIn('00:01'))), findsOneWidget);
    await tester.tap(inPreview(find.byType(LivesIndicator)));
    await tester.pumpAndSettle();
    final dialog = find.ancestor(
      of: find.text(english.lives),
      matching: find.byType(PaperDialog),
    );
    expect(
      find.descendant(of: dialog, matching: find.byIcon(Icons.heart_broken)),
      findsNWidgets(3),
    );
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.descendant(
        of: dialog,
        matching: find.text(english.refillsIn('05:00')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.byIcon(Icons.favorite)),
      findsNWidgets(3),
    );
    await tester.tap(
      find.descendant(of: dialog, matching: find.byTooltip(english.close)),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    await dragStroke(tester, 'A3 B3', size: lampSize);
    expect(find.bySemanticsLabel(english.starRating(3)), findsOneWidget);
    final resultText = find.descendant(
      of: find.byType(DialogPanel),
      matching: find.byType(Text),
    );
    expect(tester.widgetList<Text>(resultText).map((text) => text.data), [
      english.puzzleIndex(1),
      english.lamplighterTitle,
      english.journeyFragmentFound,
      english.returnToPath,
    ]);
    expect(saves, 5);

    await tester.pumpWidget(const SizedBox.shrink());
    now = firstRefill.add(const Duration(hours: 6));
    await launch();
    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsNWidgets(5));
    await tester.tap(find.bySemanticsLabel(english.livesRemaining(5, 5)));
    await tester.pumpAndSettle();
    expect(find.text(english.livesExplanation), findsOneWidget);
  });

  testWidgets('migrates existing balances without restarting the new timers', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 1, 1, 12);
    final oldDeadline = now.subtract(const Duration(minutes: 70));
    List<String>? migrated;
    final pool = LifePool(
      saved: ['0', '${oldDeadline.millisecondsSinceEpoch}'],
      clock: () => now,
      save: (state) async => migrated = state,
    );
    try {
      await tester.pump();
      final deadline = now
          .add(const Duration(minutes: 20))
          .millisecondsSinceEpoch;
      expect(pool.remaining, 2);
      expect(migrated, ['v2', '$deadline', '$deadline', '$deadline']);
    } finally {
      pool.dispose();
    }
    final restored = LifePool(
      saved: migrated,
      clock: () => now.add(const Duration(minutes: 5)),
    );
    try {
      expect(restored.remaining, 2);
      expect(restored.secondsUntilNext, 15 * 60);
    } finally {
      restored.dispose();
    }
  });
}
