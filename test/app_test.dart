import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui'
    show ImageByteFormat, ImageDescriptor, PictureRecorder, SemanticsAction;

import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        FilledButton,
        GlobalMaterialLocalizations,
        Icons,
        MaterialApp,
        MaterialLocalizations,
        SwitchListTile;
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/campaign/phase_preview.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/chapter_painting.dart';
import 'package:tarot_squared/fool/painted_puzzle_scene.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/puzzle_presentation.dart';
import 'package:tarot_squared/fool/stroke.dart';
import 'package:tarot_squared/fool/tableau_art.dart';
import 'package:tarot_squared/fool/target_counter.dart';
import 'package:tarot_squared/home_title.dart';
import 'package:tarot_squared/illustrated_chrome.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';
import 'package:tarot_squared/lives_indicator.dart';
import 'package:tarot_squared/main.dart';

import 'board_ui_harness.dart';
import 'campaign_replays.dart' show campaignClears;
import 'fool_deal_test.dart'
    show catalog, cells, foolsStep, guidedRoutes, openingSize;
import 'marks_replays.dart' show marksReplays;

final english = lookupAppLocalizations(const Locale('en'));
final portuguese = lookupAppLocalizations(const Locale('pt'));
final spanish = lookupAppLocalizations(const Locale('es'));

Future<void> selectHelpLesson(
  WidgetTester tester,
  AppLocalizations s,
  String title,
) async {
  await tester.tap(find.byTooltip(s.helpIndex));
  await tester.pumpAndSettle();
  final entry = find.text(title);
  await tester.ensureVisible(entry);
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

Future<int?> trailAlphaAt(
  WidgetTester tester,
  Finder trail,
  Offset point,
) async {
  final bounds = tester.getRect(trail);
  return tester.runAsync(() async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..translate(bounds.left - point.dx, bounds.top - point.dy);
    tester.widget<CustomPaint>(trail).painter!.paint(canvas, bounds.size);
    final picture = recorder.endRecording();
    final image = await picture.toImage(1, 1);
    final data = await image.toByteData(format: ImageByteFormat.rawRgba);
    image.dispose();
    picture.dispose();
    return data!.getUint8(3);
  });
}

Finder paintedIcon(TrailArt art) => find.byWidgetPredicate(
  (widget) => widget is PaintedIcon && widget.art == art,
);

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
  final rankUp = route.startsWith('RANK ');
  final points = cells(rankUp ? route.substring(5) : route, size: size).map(
    (index) =>
        board.topLeft +
        Offset(
          (size.columnOf(index) + .5) * pitch,
          (size.rowOf(index) + .5) * pitch,
        ),
  );
  if (rankUp) {
    for (final point in points) {
      await tester.tapAt(point);
      await tester.pump();
    }
    if (settle) await tester.pumpAndSettle();
    return;
  }
  final gesture = await tester.startGesture(points.first);
  for (final point in points.skip(1)) {
    await gesture.moveTo(point);
    await tester.pump();
  }
  await gesture.up();
  if (settle) await tester.pumpAndSettle();
}

Future<void> useCampaignLocks(
  WidgetTester tester,
  AppLocalizations strings,
) async {
  if (!const bool.fromEnvironment('TAROT_DEBUG_OPTIONS')) return;
  await tester.tap(find.byTooltip(strings.settings));
  await tester.pumpAndSettle();
  await tester.tap(find.text(strings.playLockedLevels));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip(strings.close));
  await tester.pumpAndSettle();
}

Future<void> showPhasePreview(
  WidgetTester tester,
  String id, {
  AppLocalizations? strings,
}) async {
  final play = find.text((strings ?? english).play);
  await tester.tap(play);
  await tester.pumpAndSettle();
  final phase = find.byKey(Key('phase-$id'));
  await tester.ensureVisible(phase);
  await tester.pumpAndSettle();
  await tester.tap(phase);
  await tester.pumpAndSettle();
}

Future<void> openPhase(
  WidgetTester tester,
  String id, {
  AppLocalizations? strings,
}) async {
  await showPhasePreview(tester, id, strings: strings);
  final play = find.text((strings ?? english).play);
  await tester.ensureVisible(play);
  await tester.tap(play);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork artwork;
  late String catalogSource;
  late Map<String, PuzzleCatalog> launchCatalogs;
  test('previous campaign progress maps to the expanded prologue', () {
    expect(migrateFoolProgress(null), isNull);
    expect(migrateFoolProgress('006'), '006');
    expect(migrateFoolProgress('011'), '011');
    expect(migrateFoolProgress('012'), '017');
    expect(migrateFoolProgress('018'), '024');
    expect(migrateFoolProgress('cleared:019'), 'cleared:025');
    expect(migrateFoolProgress('cleared:014', optionalClears: ['015']), '025');
  });

  setUpAll(() async {
    LicenseRegistry.addLicense(
      () => Stream.fromIterable(const [
        LicenseEntryWithLineBreaks([
          'tarot_license_test',
        ], 'First license notice.'),
        LicenseEntryWithLineBreaks([
          'tarot_license_test',
        ], 'Second license notice.'),
      ]),
    );
    artwork = await Artwork.load();
    catalogSource = await rootBundle.loadString('assets/puzzles/fool.json');
    launchCatalogs = {
      'element': PuzzleCatalog.parse(
        await rootBundle.loadString('assets/puzzles/elements.json'),
      ),
      'marker archive': PuzzleCatalog.parse(catalogSource),
      'ranked archive': PuzzleCatalog.parse(
        await rootBundle.loadString('assets/puzzles/marks.json'),
      ),
    };
  });

  PuzzleCatalog fixture(
    List<String> board,
    List<Map<String, Object>> targets, {
    String id = '002',
    String scene = 'quay',
    String textKey = 'lamplighter',
    String? link,
    int moves = 25,
    List<String>? ranks,
    int rankLimit = 4,
    bool diamonds = false,
  }) {
    final source = jsonDecode(catalogSource) as Map<String, dynamic>
      ..remove('diamondFrom')
      ..remove('mixedSquaresFrom');
    if (ranks != null) source['rankLimit'] = rankLimit;
    if (diamonds) source['diamondFrom'] = id;
    source['puzzles'] = [
      {
        'id': id,
        'scene': scene,
        'textKey': textKey,
        'board': board,
        'ranks': ?ranks,
        'targets': targets,
        'moves': moves,
        'par': moves,
        'difficulty': 'normal',
        'refill': {
          'type': 'guided',
          'seed': 205,
          'weights': {'W': 1, 'C': 1, 'S': 1, 'O': 1},
        },
        'link': ?link,
      },
    ];
    return PuzzleCatalog.parse(jsonEncode(source));
  }

  PuzzleCatalog rectangularFixture(List<String> board, String target) =>
      fixture(board, [
        {'cell': target, 'suit': 'C', 'quota': 44, 'label': 'quayLamp'},
      ]);

  PuzzleCatalog multiSuitFixture(List<Suit> suits) {
    const allCells = ['C3', 'F3', 'C6', 'F6'];
    const allLabels = [
      'marketLamp',
      'marketInlet',
      'paymentPan',
      'mooringCord',
    ];
    const codes = ['W', 'C', 'S', 'O'];
    String line(int row) => [
      for (var column = 0; column < 7; column++)
        if (List.generate(
          suits.length,
          (i) => allCells[i],
        ).contains('${String.fromCharCode(65 + column)}${row + 1}'))
          'L'
        else
          codes[(row + column) % codes.length],
    ].join();
    return fixture(
      List.generate(7, line),
      [
        for (final (index, suit) in suits.indexed)
          {
            'cell': allCells[index],
            'suit': codes[Suit.values.indexOf(suit)],
            'quota': 25,
            'label': allLabels[index],
          },
      ],
      id: '006',
      scene: 'breadStall',
      textKey: 'marketDay',
    );
  }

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

  test(
    'bundles the chapter characters and an individual painting for every level',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final puzzles = PuzzleCatalog.parse(catalogSource).puzzles;
      expect(
        manifest.listAssets(),
        containsAll({
          Art.fool.path,
          for (final chapter in ChapterPainting.values) chapter.pathAsset,
          Art.walkingFool.path,
          Art.walkingMagician.path,
          Art.walkingPopess.path,
          Art.walkingEmpress.path,
          Art.magician.path,
          Art.archivist.path,
          Art.empress.path,
          Art.emperor.path,
          Art.walkingEmperor.path,
          Art.pope.path,
          Art.walkingPope.path,
          Art.walkingLovers.path,
          for (final scene in PuzzleScene.values)
            if (!scene.isLovers) GameplayPainting.assetFor(scene),
        }),
      );
      for (final name in ['elements', 'marks', 'fool']) {
        final catalog = PuzzleCatalog.parse(
          await rootBundle.loadString('assets/puzzles/$name.json'),
        );
        expect(
          catalog.puzzles.map((puzzle) => puzzle.scene).toSet(),
          hasLength(catalog.puzzles.length),
          reason: name,
        );
        if (name == 'elements') {
          expect(catalog.puzzles.length, 160);
          for (final puzzle in catalog.puzzles) {
            if (puzzle.scene.isLovers) {
              final level = int.parse(puzzle.id);
              expect(
                manifest.listAssets(),
                contains(ChapterPainting.forLevel(level)!.asset(level)),
              );
              continue;
            }
            final expected = int.parse(puzzle.id) < 25
                ? Art.fool
                : puzzle.scene.isArchive
                ? Art.archivist
                : puzzle.scene.isFoundry
                ? Art.pope
                : puzzle.scene.isBridge
                ? Art.emperor
                : puzzle.scene.isOrchard
                ? Art.empress
                : Art.magician;
            final composition = GameplayComposition.forScene(puzzle.scene);
            expect(composition.character, expected, reason: puzzle.id);
            if (puzzle.scene.hasLandscapePainting) {
              final buffer = await rootBundle.loadBuffer(
                GameplayPainting.assetFor(puzzle.scene),
              );
              addTearDown(buffer.dispose);
              final image = await ImageDescriptor.encoded(buffer);
              addTearDown(image.dispose);
              expect(image.width / image.height, 1.5, reason: puzzle.id);
              expect(
                composition.imageAspectRatio,
                image.width / image.height,
                reason: puzzle.id,
              );
            }
          }
          expect(catalog.unlockedIndex('cleared:024'), 24);
        }
      }
      for (final puzzle in puzzles) {
        final composition = GameplayComposition.forScene(puzzle.scene);
        expect(
          composition.foolFeet,
          greaterThan(composition.foolHead.top),
          reason: puzzle.id,
        );
        final labels = puzzle.targets.values
            .map((target) => target.label)
            .toSet();
        expect(labels, isNotEmpty, reason: puzzle.id);
        for (final bounds in composition.goals.values) {
          expect(composition.foreground.contains(bounds.topLeft), isTrue);
          expect(composition.foreground.contains(bounds.bottomRight), isTrue);
        }
      }
    },
  );

  test('bundles only the complete engraved deck', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final available = manifest.listAssets().toSet();
    const edition = CardEdition.engraved;
    const file = 'assets/decks/engraved/manifest.json';
    expect(
      available.where((path) => path.startsWith('assets/decks/')),
      everyElement(startsWith('assets/decks/engraved/')),
    );
    final document =
        jsonDecode(await rootBundle.loadString(file)) as Map<String, dynamic>;
    final cards = document['cards'] as List<dynamic>;
    final artwork = [
      for (final card in cards)
        Uri.parse(file).resolve(card['artwork'] as String).path,
    ];
    expect(artwork.toSet(), hasLength(78));
    expect(artwork.every(available.contains), isTrue);
    expect(artwork.take(22), DisplayCard.values.map(edition.majorArt));
    expect(artwork.first, edition.journeyArt.path);
    for (final path in artwork) {
      final buffer = await rootBundle.loadBuffer(path);
      addTearDown(buffer.dispose);
      final image = await ImageDescriptor.encoded(buffer);
      addTearDown(image.dispose);
      expect((image.width, image.height), (384, 576), reason: path);
    }
  });

  for (final strings in [english, portuguese, spanish]) {
    testWidgets('opens About and licenses in ${strings.localeName}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        TarotSquaredApp(
          initialCardEdition: CardEdition.engraved,
          initialLanguage: strings.localeName,
          catalog: catalog,
          artwork: artwork,
        ),
      );
      final settings = find.byTooltip(strings.settings);
      final material = MaterialLocalizations.of(tester.element(settings));
      await tester.tap(settings);
      await tester.pumpAndSettle();
      final about = find.text(material.aboutListTileTitle(strings.appTitle));
      await tester.scrollUntilVisible(
        about.hitTestable(),
        100,
        scrollable: find.descendant(
          of: find.byType(ListView).first,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(about);
      await tester.pumpAndSettle();
      expect(find.text(strings.aboutDescription), findsOneWidget);
      expect(
        find.text(strings.aboutVersion('$appBuildName ($appBuildNumber)')),
        findsOneWidget,
      );
      await tester.tap(find.text(material.viewLicensesButtonLabel));
      await tester.pumpAndSettle();
      expect(find.text(material.licensesPageTitle), findsOneWidget);
      final package = find.text('tarot_license_test');
      await tester.scrollUntilVisible(
        package,
        150,
        scrollable: find.byType(Scrollable),
      );
      await tester.tap(package);
      await tester.pumpAndSettle();
      expect(find.text(material.licensesPackageDetailText(2)), findsOneWidget);
      expect(find.text('First license notice.'), findsOneWidget);
      expect(find.text('Second license notice.'), findsOneWidget);
      await tester.tap(find.byTooltip(material.backButtonTooltip));
      await tester.pumpAndSettle();
      expect(find.text(material.licensesPageTitle), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(strings.aboutDescription), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  testWidgets(
    'headings, controls and counters use the same serif across screens',
    (tester) async {
      TextStyle styleOf(String text) {
        final label = find.text(text);
        return DefaultTextStyle.of(tester.element(label)).style
            .merge(tester.widget<Text>(label).style);
      }

      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: launchCatalogs['element']!,
          artwork: artwork,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
        ),
      );
      await tester.pumpAndSettle();
      final title = styleOf(english.appTitle);
      final control = styleOf(english.play);
      expect(title.fontFamily, 'Baskerville');
      expect(title.fontWeight, FontWeight.w700);
      expect(control.fontFamily, title.fontFamily);
      await tester.tap(find.byTooltip(english.settings));
      await tester.pumpAndSettle();
      expect(styleOf(english.settings).fontFamily, title.fontFamily);
      expect(styleOf(english.slowMode).fontFamily, control.fontFamily);
      await tester.tap(find.text(english.settingsDisplay));
      await tester.pumpAndSettle();
      expect(styleOf(english.language).fontFamily, title.fontFamily);
      expect(find.text(english.deckType), findsNothing);
      expect(find.text(english.cardTheme), findsNothing);
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      await openPhase(tester, '001');
      expect(styleOf(english.foolsStepTitle).fontFamily, title.fontFamily);
      final moves = find.byKey(const Key('board-moves'));
      final counter = DefaultTextStyle.of(tester.element(moves)).style
          .merge(tester.widget<Text>(moves).style);
      expect(counter.fontFamily, control.fontFamily);
      expect(
        counter.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    },
    variant: TargetPlatformVariant.mobile(),
  );

  testWidgets('opens Home directly without a theme prompt', (tester) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(english.play), findsOneWidget);
    expect(find.text(english.chooseCardTheme), findsNothing);
  });

  testWidgets('tall and wide boards draw and accept edge traces', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (rectangular, route, marker, light) in [
      (
        rectangularFixture([
          'WSOCSO',
          'CCWCCW',
          'CCSSCO',
          'OCOCSC',
          'CWCCWC',
          'SCCOWC',
          'CCCCCL',
        ], 'F7'),
        'D7 E7',
        'F7',
        2,
      ),
      (
        rectangularFixture([
          'WSOCCCCL',
          'CCWCCWCC',
          'CCSSCOCW',
          'OCOCSCCC',
        ], 'H1'),
        'F1 G1',
        'H1',
        2,
      ),
    ]) {
      final size = rectangular.puzzles.single.size;
      await tester.pumpWidget(
        TarotSquaredApp(
          initialCardEdition: CardEdition.engraved,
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
          targetSemantics(
            english,
            marker,
            english.quayLamp,
            0,
            44,
            suit: english.cups,
          ),
        ),
        findsOneWidget,
      );
      await dragStroke(tester, route, size: size);
      expect(find.bySemanticsLabel(english.movesRemaining(24)), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          targetSemantics(
            english,
            marker,
            english.quayLamp,
            light,
            44,
            suit: english.cups,
          ),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('keeps a live puzzle in a portrait frame in a wide window', (
    tester,
  ) async {
    const portrait = Size(390, 780);
    const wideWindow = Size(780, 390);
    tester.view.physicalSize = portrait;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    final fool = tester.getRect(find.byType(FoolSprite));
    expect((Offset.zero & portrait).contains(fool.topLeft), isTrue);
    expect((Offset.zero & portrait).contains(fool.bottomRight), isTrue);
    await openPhase(tester, '001');

    tester.view.physicalSize = wideWindow;
    await tester.pumpAndSettle();
    final frame = tester.getRect(find.byType(GameplayPainting));
    final grid = tester.getRect(find.byKey(const Key('fool-grid')));
    final title = tester.getRect(find.text(english.foolsStepTitle));
    expect(frame.width, lessThan(frame.height));
    expect(frame.center, (Offset.zero & wideWindow).center);
    expect(title.bottom, lessThan(grid.top));
    expect(grid.size.aspectRatio, closeTo(1, .0001));
    expect(frame.contains(grid.topLeft), isTrue);
    expect(frame.contains(grid.bottomRight), isTrue);
    await dragStroke(tester, 'C1 C2');
    final moved = find.bySemanticsLabel(
      english.movesRemaining(foolsStep.limit - 1),
    );
    expect(moved, findsOneWidget);

    tester.view.physicalSize = portrait;
    await tester.pumpAndSettle();
    expect(moved, findsOneWidget);
  });

  testWidgets('centers the Fool and fixes plaque widths', (tester) async {
    const image = Size(944, 1680);
    const viewports = [
      (size: Size(320, 580), top: 20.0, bottom: 0.0),
      (size: Size(402, 874), top: 62.0, bottom: 34.0),
      (size: Size(834, 1194), top: 24.0, bottom: 20.0),
    ];
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetPadding);
    final titleWidths = <Size, double>{};
    for (final puzzle in catalog.puzzles) {
      tester.view.physicalSize = viewports[1].size;
      await tester.pumpWidget(
        TarotSquaredApp(
          key: ValueKey(puzzle.id),
          initialCardEdition: CardEdition.engraved,
          catalog: catalog,
          artwork: artwork,
          initialLanguage: 'en',
          unlockedPuzzle: puzzle.id,
        ),
      );
      await openPhase(tester, puzzle.id);
      final world = tester.widget<GameplayPainting>(
        find.byType(GameplayPainting),
      );
      final composition = GameplayComposition.forScene(puzzle.scene);
      for (final viewport in viewports) {
        tester.view.physicalSize = viewport.size;
        tester.view.padding = FakeViewPadding(
          top: viewport.top,
          bottom: viewport.bottom,
        );
        await tester.pumpAndSettle();
        final stage = tester.getRect(find.byKey(world.artAnchor));
        final tray = tester.getRect(find.byKey(world.trayAnchor));
        final title = tester.getRect(find.byKey(world.headerAnchor));
        final expectedWidth = titleWidths.putIfAbsent(
          viewport.size,
          () => title.width,
        );
        expect(title.width, closeTo(expectedWidth, .01), reason: puzzle.id);
        final window = Rect.fromLTWH(0, 0, viewport.size.width, tray.top);
        final painting = composition.place(image, stage, window, header: title);
        final head = composition.headBoundsIn(painting);
        final reason = '${puzzle.id} ${viewport.size} $head, $title, $window';
        expect(head.overlaps(title.inflate(9.9)), isFalse, reason: reason);
        expect(window.contains(head.topLeft), isTrue, reason: reason);
        expect(window.contains(head.bottomRight), isTrue, reason: reason);
        final figure = composition.foolVerticalBoundsIn(painting);
        expect(
          (figure.top + figure.bottom) / 2,
          closeTo((title.bottom + tray.top) / 2, .01),
          reason: reason,
        );
        expect(figure.top, greaterThan(title.bottom), reason: reason);
        expect(figure.bottom, lessThan(tray.top), reason: reason);
        expect(
          painting.center.dx,
          closeTo(window.center.dx, .01),
          reason: reason,
        );
        expect(
          painting.width,
          lessThanOrEqualTo(window.width + .01),
          reason: reason,
        );
        expect(
          painting.size.aspectRatio,
          closeTo(image.aspectRatio, .001),
          reason: reason,
        );
        final target = switch (puzzle.id) {
          '010' => TargetLabel.marketInlet,
          '023' => TargetLabel.floatingBarrel,
          '024' => TargetLabel.skiffFare,
          _ => null,
        };
        if (target != null && viewport == viewports[1]) {
          final goal = composition.goals[target]!;
          expect(
            painting.top + goal.bottom * painting.height,
            lessThan(tray.top),
            reason: reason,
          );
        }
      }
    }
  });

  testWidgets('level medallions adapt to short screens with side insets', (
    tester,
  ) async {
    final campaign = launchCatalogs['element']!;
    const screens = [
      (Size(320, 568), FakeViewPadding(top: 20)),
      (Size(360, 640), FakeViewPadding(top: 24, bottom: 24)),
      (Size(384, 674), FakeViewPadding(left: 36, top: 24, bottom: 24)),
      (Size(384, 674), FakeViewPadding(right: 36, top: 24, bottom: 24)),
      (Size(466, 678), FakeViewPadding(left: 84, bottom: 34)),
      (Size(466, 678), FakeViewPadding(right: 84, bottom: 34)),
      (Size(402, 719), FakeViewPadding(left: 36, top: 24, bottom: 24)),
      (Size(402, 720), FakeViewPadding(left: 36, top: 24, bottom: 24)),
      (Size(402, 874), FakeViewPadding(top: 62, bottom: 34)),
      (Size(674, 384), FakeViewPadding(left: 36, bottom: 24)),
      (Size(599, 840), FakeViewPadding(top: 24, bottom: 20)),
      (Size(600, 840), FakeViewPadding(top: 24, bottom: 20)),
      (Size(674, 720), FakeViewPadding(right: 36, top: 24, bottom: 24)),
      (Size(720, 674), FakeViewPadding(right: 36, top: 24, bottom: 24)),
      (Size(834, 1194), FakeViewPadding(top: 24, bottom: 20)),
      (Size(1194, 834), FakeViewPadding(top: 24, bottom: 20)),
      (Size(1366, 1024), FakeViewPadding(top: 24, bottom: 20)),
    ];
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final level100TextHeights = <(Size, FakeViewPadding), double>{};
    for (final id in ['011', '099', '100', '101']) {
      final phase = int.parse(id);
      final puzzle = campaign.puzzles.singleWhere((puzzle) => puzzle.id == id);
      final words = puzzleWords(english, puzzle.textKey);
      tester.view.physicalSize = const Size(402, 874);
      tester.view.resetPadding();
      await tester.pumpWidget(
        TarotSquaredApp(
          key: ValueKey(id),
          catalog: campaign,
          artwork: artwork,
          initialLanguage: 'en',
          unlockedPuzzle: id,
        ),
      );
      await openPhase(tester, id);
      for (final (size, padding) in screens) {
        tester.view.physicalSize = size;
        tester.view.padding = padding;
        await tester.pumpAndSettle();
        final reason =
            'Level $id at $size, side insets ${padding.left}/${padding.right}';
        final badge = find.byKey(const Key('puzzle-phase-number'));
        final number = tester.getRect(
          find.descendant(
            of: badge,
            matching: find.text(english.puzzleIndex(phase)),
          ),
        );
        final medallion = tester.getRect(badge);
        final heading = find.widgetWithText(StoryPlaque, words.title);
        final plaque = tester.getRect(heading);
        final title = tester.getRect(find.text(words.title));
        final tray = tester.getRect(find.byKey(const Key('puzzle-board-tray')));
        final scene = find.byType(GameplayPainting);
        final frame = tester.getRect(scene);
        final media = MediaQuery.of(tester.element(scene));
        final safeBottom =
            frame.bottom -
            media.padding.bottom * frame.height / media.size.height;
        final inline =
            media.size.shortestSide < 600 &&
            media.size.height < 720 &&
            media.padding.horizontal > 0;
        if (inline) {
          expect(medallion.center.dx, lessThan(plaque.left), reason: reason);
          expect(
            medallion.right - plaque.left,
            greaterThanOrEqualTo(14.99),
            reason: reason,
          );
          final objective = tester.getRect(
            find.descendant(
              of: heading,
              matching: find.text(
                tester.widget<StoryPlaque>(heading).subtitle!,
              ),
            ),
          );
          expect(
            title.left - medallion.right,
            greaterThanOrEqualTo(5),
            reason: reason,
          );
          expect(
            objective.left - medallion.right,
            greaterThanOrEqualTo(5),
            reason: reason,
          );
          final mapControl = find.byTooltip(english.returnToPath);
          final map = tester.getRect(mapControl);
          final mapIcon = tester.getRect(
            find.descendant(
              of: mapControl,
              matching: find.byIcon(Icons.route_outlined),
            ),
          );
          expect(
            medallion.left - map.right,
            inInclusiveRange(0, 2),
            reason: reason,
          );
          expect(
            medallion.left - mapIcon.right,
            inInclusiveRange(6, 8),
            reason: reason,
          );
          expect(
            medallion.center.dy,
            closeTo(plaque.center.dy, .01),
            reason: reason,
          );
        } else {
          expect(
            medallion.center.dx,
            closeTo(plaque.center.dx, .01),
            reason: reason,
          );
          expect(medallion.center.dy, lessThan(plaque.top), reason: reason);
          expect(
            medallion.bottom - plaque.top,
            closeTo(21 * frame.height / media.size.height, .01),
            reason: reason,
          );
          expect(medallion.bottom, lessThan(title.top), reason: reason);
        }
        expect(medallion.contains(number.topLeft), isTrue, reason: reason);
        expect(medallion.contains(number.bottomRight), isTrue, reason: reason);
        if (phase == 100) level100TextHeights[(size, padding)] = number.height;
        if (phase == 101) {
          expect(
            number.height,
            lessThan(level100TextHeights[(size, padding)]!),
            reason: reason,
          );
        }
        expect(tray.overlaps(plaque), isFalse, reason: reason);
        expect(
          tray.bottom,
          lessThanOrEqualTo(safeBottom + .01),
          reason: reason,
        );
        for (final label in [
          english.returnToPath,
          english.settings,
          english.howToPlay,
        ]) {
          final control = find.byTooltip(label).hitTestable();
          expect(control, findsOneWidget, reason: reason);
          expect(
            tester.getRect(control).overlaps(medallion),
            isFalse,
            reason: reason,
          );
        }
        expect(tester.takeException(), isNull, reason: reason);
      }
    }
  });

  for (final phase in ['019', '020', '021']) {
    testWidgets(
      'keeps phase $phase artwork clear of the board on compact screens',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          TarotSquaredApp(
            initialCardEdition: CardEdition.engraved,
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
        for (final viewport in [const Size(320, 580), const Size(360, 640)]) {
          tester.view.physicalSize = viewport;
          await tester.pumpAndSettle();
          final stageBounds = tester.getRect(anchor);
          final trayBounds = tester.getRect(tray);
          expect(stageBounds.isEmpty, isFalse);
          expect(stageBounds.bottom, lessThan(trayBounds.top));
          final window = Rect.fromLTWH(0, 0, viewport.width, trayBounds.top);
          final painting = composition.place(
            image,
            stageBounds,
            window,
            header: tester.getRect(find.byKey(world.headerAnchor)),
          );
          expect(painting.size.aspectRatio, closeTo(image.aspectRatio, .0001));
          Offset point(Offset uv) =>
              painting.topLeft +
              Offset(uv.dx * painting.width, uv.dy * painting.height);
          final puzzle = catalog.puzzles.singleWhere(
            (puzzle) => puzzle.id == phase,
          );
          final words = puzzleWords(english, puzzle.textKey);
          final plaque = tester.getRect(
            find.widgetWithText(StoryPlaque, words.title),
          );
          final back = tester.getRect(find.byTooltip(english.returnToPath));
          final help = tester.getRect(find.byTooltip(english.howToPlay));
          expect(back.right, closeTo(plaque.left, .01));
          expect(help.left, closeTo(plaque.right, .01));
          final visibleTop = tester
              .getBottomLeft(find.text(words.objective))
              .dy;
          for (final goal in composition.goals.values) {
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

  testWidgets(
    'portrait boards fit their footprints and share a maximum width',
    (tester) async {
      const viewport = Size(390, 844);
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      double? width;
      for (final puzzle in catalog.puzzles) {
        final phase = puzzle.id;
        await tester.pumpWidget(
          TarotSquaredApp(
            key: ValueKey(phase),
            catalog: catalog,
            artwork: artwork,
            initialLanguage: 'en',
            initialCardEdition: CardEdition.engraved,
            unlockedPuzzle: phase,
          ),
        );
        await openPhase(tester, phase);
        final grid = tester.getRect(find.byKey(const Key('fool-grid')));
        if (width == null) {
          expect(grid.width, greaterThanOrEqualTo(350), reason: phase);
          width = grid.width;
        }
        expect(grid.width, closeTo(width, .01), reason: phase);
        expect(grid.size.aspectRatio, closeTo(puzzle.size.aspectRatio, .0001));
        expect(grid.bottom, lessThan(viewport.height));
      }
    },
  );

  testWidgets(
    'Market Day fills the phone width when the grid fits vertically',
    (tester) async {
      tester.view.physicalSize = const Size(402, 1000);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: artwork,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: '010',
        ),
      );
      await openPhase(tester, '010');

      final grid = find.byKey(const Key('fool-grid'));
      final regular = tester.getRect(grid);
      expect(regular.left, closeTo(6 + BoardStyle.trayInset, .01));
      expect(regular.right, closeTo(402 - regular.left, .01));
      expect(regular.size.aspectRatio, closeTo(1, .0001));

      final moves = find.byKey(const Key('board-moves'));
      expect(tester.widget<Text>(moves).data, '27');
      expect(find.bySemanticsLabel(english.movesRemaining(27)), findsOneWidget);

      tester.view.physicalSize = const Size(402, 630);
      await tester.pumpAndSettle();
      final short = tester.getRect(grid);
      expect(short.width, lessThan(regular.width));
      expect(short.size.aspectRatio, closeTo(regular.size.aspectRatio, .0001));
      expect(short.bottom, lessThan(630 - 34));
    },
  );

  testWidgets(
    'changing safe insets alone repaints the scene inside the new gap',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: launchCatalogs['element']!,
          artwork: artwork,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: '010',
        ),
      );
      await openPhase(tester, '010');
      final scene = find.byType(GameplayPainting);
      final world = tester.widget<GameplayPainting>(scene);
      await tester.runAsync(
        () => precacheImage(AssetImage(world.asset), tester.element(scene)),
      );
      await tester.pumpAndSettle();
      final layer = find
          .descendant(of: scene, matching: find.byType(RepaintBoundary))
          .first;
      final before = await capture(tester, layer);
      tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
      await tester.pumpAndSettle();
      final after = await capture(tester, layer);
      expect(after.width, before.width);
      expect(after.height, before.height);
      final header = tester.getRect(find.byKey(world.headerAnchor));
      final tray = tester.getRect(find.byKey(world.trayAnchor));
      var cleared = 0;
      var painted = 0;
      for (var y = 0; y < after.height; y++) {
        for (var x = 0; x < after.width; x++) {
          final index = (y * after.width + x) * 4 + 3;
          final alpha = after.rgba.getUint8(index);
          if (y < header.bottom || y >= tray.top) {
            if (before.rgba.getUint8(index) > 0) cleared++;
            if (alpha != 0) fail('Painting outside new safe area at $x,$y');
          } else if (alpha > 200) {
            painted++;
          }
        }
      }
      expect(cleared, greaterThan(0));
      expect(painted, greaterThan(0));
    },
  );

  testWidgets(
    'Market Day goals make room for the gauge without moving the grid or moves',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const surface = Key('market-replay');
      const density = 2.0;
      Future<({ByteData rgba, int width, int height})> board(
        String unlocked,
      ) async {
        await tester.pumpWidget(
          RepaintBoundary(
            key: surface,
            child: TarotSquaredApp(
              key: ValueKey(unlocked),
              catalog: launchCatalogs['element']!,
              artwork: artwork,
              initialLanguage: 'en',
              initialCardEdition: CardEdition.engraved,
              unlockedPuzzle: unlocked,
            ),
          ),
        );
        await openPhase(tester, '010');
        final scene = find.byType(GameplayPainting);
        await tester.runAsync(
          () => precacheImage(
            AssetImage(tester.widget<GameplayPainting>(scene).asset),
            tester.element(scene),
          ),
        );
        await tester.pumpAndSettle();
        return capture(tester, find.byKey(surface), density: density);
      }

      final first = await board('021');
      expect(find.byKey(const Key('reserve-gauge')), findsNothing);
      final tray = find.byKey(const Key('puzzle-board-tray'));
      final bounds = tester.getRect(tray);
      final gridTop = tester
          .getTopLeft(find.byKey(const Key('element-board')))
          .dy;
      final goals = find.byKey(const Key('board-goals'));
      final moves = find.byKey(const Key('board-moves-background'));
      final firstGoals = tester.getRect(goals);
      final firstMoves = tester.getRect(moves);
      final replay = await board('022');
      expect(tester.getRect(moves), firstMoves);
      expect(tester.getRect(goals).width, closeTo(firstGoals.width - 46, .01));
      expect(
        tester.getTopLeft(find.byKey(const Key('element-board'))).dy,
        gridTop,
      );
      expect(tester.getRect(tray), bounds);
      final gauge = tester.getRect(find.byKey(const Key('reserve-gauge-face')));
      var changed = 0;
      for (var y = (bounds.top * density).ceil(); y < gridTop * density; y++) {
        for (
          var x = (bounds.left * density).ceil();
          x < bounds.right * density;
          x++
        ) {
          final offset = (y * first.width + x) * 4;
          if (first.rgba.getUint32(offset) == replay.rgba.getUint32(offset)) {
            continue;
          }
          changed++;
          expect(
            firstGoals
                .expandToInclude(gauge)
                .inflate(.5)
                .contains(Offset(x / density, y / density)),
            isTrue,
            reason: 'Board detail changed at ($x, $y)',
          );
        }
      }
      expect(changed, greaterThan(0));
    },
  );

  testWidgets('portrait terrain surrounds the board on both deals', (
    tester,
  ) async {
    const viewport = Size(390, 844);
    const density = 2.0;
    const surface = Key('gameplay-pixels');
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final (edition, phase) in [
      (CardEdition.engraved, '003'),
      (CardEdition.engraved, '004'),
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
      final world = find.byType(GameplayPainting);
      final scene = tester.widget<GameplayPainting>(world).scene;
      await tester.runAsync(
        () => precacheImage(
          AssetImage(GameplayPainting.assetFor(scene)),
          tester.element(world),
        ),
      );
      await tester.pumpAndSettle();
      final grid = tester.getRect(find.byKey(const Key('fool-grid')));
      final shot = await capture(tester, find.byKey(surface), density: density);
      int pixel(double x, double y) => shot.rgba.getUint32(
        ((y * density).floor() * shot.width + (x * density).floor()) * 4,
      );
      for (final y in [grid.center.dy, grid.bottom + 14]) {
        final terrain = {
          for (final x in [5.0, 10.0, viewport.width - 10, viewport.width - 5])
            pixel(x, y),
        };
        expect(terrain.length, greaterThan(1), reason: '$edition $phase at $y');
        expect(
          terrain,
          isNot(contains(0xF5EDD9FF)),
          reason: '$edition $phase at $y',
        );
      }
    }
  });

  testWidgets('the illustrated trail stays under approaching iPad map stops', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(834, 1194);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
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
    final marker = find.byKey(const Key('phase-medallion-004'));
    var previous = tester.getRect(marker);
    for (final offset in [24.0, 48.0, 96.0]) {
      controller.jumpTo(offset);
      await tester.pumpAndSettle();
      final current = tester.getRect(marker);
      expect(current.center.dy, greaterThan(previous.center.dy));
      expect(current.width, greaterThan(previous.width));
      expect(
        await trailAlphaAt(tester, trail, current.center),
        greaterThan(128),
      );
      previous = current;
    }
  });

  testWidgets(
    'Home centers the doorway and landing between the title and Play',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final (size, top, bottom, scale) in [
        (const Size(320, 568), 20.0, 0.0, 1.0),
        (const Size(402, 874), 62.0, 34.0, 1.0),
        (const Size(600, 600), 24.0, 20.0, 1.0),
        (const Size(650, 650), 24.0, 20.0, 1.0),
        (const Size(951, 669), 24.0, 24.0, 1.0),
        (const Size(1194, 834), 24.0, 20.0, 1.0),
        (const Size(320, 640), 20.0, 12.0, 1.0),
        (const Size(390, 844), 47.0, 34.0, 1.5),
        (const Size(375, 667), 20.0, 0.0, 1.0),
        (const Size(768, 1024), 24.0, 20.0, 1.0),
        (const Size(834, 1194), 24.0, 20.0, 1.0),
      ]) {
        tester.view.physicalSize = size;
        tester.view.padding = FakeViewPadding(top: top, bottom: bottom);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpWidget(
          TarotSquaredApp(
            initialCardEdition: CardEdition.engraved,
            catalog: launchCatalogs['element']!,
            artwork: artwork,
            initialLanguage: 'en',
          ),
        );
        await tester.pumpAndSettle();
        final title = tester.getRect(find.byType(HomeTitle));
        final lettering = tester.getRect(find.text(english.appTitle));
        final settings = tester.getRect(find.byTooltip(english.settings));
        final play = tester.getRect(
          find.widgetWithText(FilledButton, english.play),
        );
        final fool = tester.getRect(find.byType(FoolSprite));
        expect(settings.top, greaterThanOrEqualTo(top));
        final plaqueTop = title.top + title.width * HomeTitle.plaqueTop;
        expect(settings.bottom, lessThan(plaqueTop));
        final crest = tester.getRect(find.byType(ChapterMedallion));
        expect(crest.center.dx, closeTo(title.center.dx, .01));
        expect(crest.bottom, lessThan(lettering.top));
        expect(title.top, greaterThanOrEqualTo(top));
        expect(title.contains(lettering.topLeft), isTrue);
        expect(title.contains(lettering.bottomRight), isTrue);
        expect(lettering.center.dx, closeTo(title.center.dx, .01));
        expect(title.center.dx, closeTo(size.width / 2, .01));
        final painting = tester.getRect(find.byType(IllustratedWorld));
        expect(painting.top, lessThanOrEqualTo(.01));
        expect(painting.bottom, greaterThanOrEqualTo(size.height - .01));
        final doorTop = painting.top + painting.height * .368;
        final landing = painting.top + painting.height * .8;
        final upperGap = doorTop - title.bottom;
        final lowerGap = play.top - landing;
        expect(upperGap, greaterThan(8));
        expect(lowerGap - upperGap, inInclusiveRange(0, size.height * .03));
        final sole = fool.top + fool.height * Art.walkingFool.soles.last.$1.dy;
        expect(sole, closeTo(landing, 1));
        expect(fool.top, greaterThan(title.bottom));
        expect(fool.bottom, lessThan(play.top));
        expect(play.bottom, lessThanOrEqualTo(size.height - bottom));
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('Duo foreground follows each horizontal safe area inset', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(466, 678);
    addTearDown(tester.view.reset);
    for (final (left, right) in [(0.0, 84.0), (84.0, 0.0), (16.0, 62.0)]) {
      tester.view.padding = FakeViewPadding(
        left: left,
        right: right,
        bottom: 34,
      );
      final safeLeft = left;
      final safeRight = tester.view.physicalSize.width - right;
      final center = (safeLeft + safeRight) / 2;
      void inside(Finder finder) {
        final bounds = tester.getRect(finder);
        expect(bounds.left, greaterThanOrEqualTo(safeLeft));
        expect(bounds.right, lessThanOrEqualTo(safeRight));
      }

      void centered(Finder finder) {
        inside(finder);
        expect(tester.getCenter(finder).dx, closeTo(center, .01));
      }

      await tester.pumpWidget(
        TarotSquaredApp(
          key: ValueKey(right),
          initialCardEdition: CardEdition.engraved,
          catalog: launchCatalogs['element']!,
          artwork: artwork,
          initialLanguage: 'en',
        ),
      );
      await tester.pumpAndSettle();
      centered(find.byType(HomeTitle));
      inside(find.byTooltip(english.settings));
      final play = find.text(english.play);
      centered(play);
      await tester.tap(play);
      await tester.pumpAndSettle();
      centered(find.byKey(const Key('campaign-trail')));
      await tester.tap(find.byKey(const Key('phase-001')));
      await tester.pumpAndSettle();
      centered(find.byType(DialogPanel));
      final preview = tester.getRect(find.byType(DialogPanel));
      expect(
        preview.width,
        closeTo(math.min(358.0, safeRight - safeLeft - 52), .01),
      );
      await tester.tap(play);
      await tester.pumpAndSettle();
      centered(find.byKey(const Key('element-board')));
      centered(find.byType(StoryPlaque));
      inside(find.byTooltip(english.howToPlay));
      inside(find.byTooltip(english.returnToPath));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('large Path titles stay aligned with the trail across rotation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: launchCatalogs['element']!,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();
    for (final size in [
      const Size(669, 951),
      const Size(951, 669),
      const Size(1024, 1366),
    ]) {
      tester.view.physicalSize = size;
      tester.view.padding = const FakeViewPadding(
        left: 36,
        top: 24,
        bottom: 20,
      );
      await tester.pumpAndSettle();
      final center = (size.width + 36) / 2;
      final trail = tester.getRect(find.byKey(const Key('campaign-trail')));
      final title = tester.getRect(find.byKey(const Key('view-fool-journey')));
      final controls = tester
          .getRect(find.byTooltip(english.home))
          .expandToInclude(tester.getRect(find.byTooltip(english.howToPlay)));
      final lives = tester.getRect(find.byType(LivesIndicator));
      expect(trail.center.dx, closeTo(center, .01));
      expect(title.center.dx, closeTo(center, .01));
      expect(controls.right, lessThanOrEqualTo(title.left));
      expect(lives.left, greaterThanOrEqualTo(title.right));
      expect((controls.center.dx + lives.center.dx) / 2, closeTo(center, .01));
    }
  });

  testWidgets(
    'Home and the opening Path share the clay Fool and chapter icons',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        TarotSquaredApp(
          initialCardEdition: CardEdition.engraved,
          catalog: launchCatalogs['element']!,
          artwork: artwork,
          initialLanguage: 'en',
        ),
      );
      void verifyIcon(TrailArt art) {
        final icon = paintedIcon(art);
        expect(icon, findsWidgets);
        expect(
          find.descendant(of: icon, matching: find.byType(CustomPaint)),
          findsWidgets,
        );
        expect(
          find.descendant(of: icon, matching: find.byType(Image)),
          findsNothing,
        );
      }

      expect(find.image(AssetImage(Art.walkingFool.path)), findsOneWidget);
      verifyIcon(TrailArt.settings);
      expect(
        tester
            .widget<IllustratedWorld>(find.byType(IllustratedWorld))
            .landscape
            .asset,
        'home-stairway',
      );
      await tester.tap(find.text(english.play));
      await tester.pumpAndSettle();
      expect(find.image(AssetImage(Art.walkingFool.path)), findsOneWidget);
      expect(find.image(AssetImage(Art.fool.path)), findsNothing);
      final left = tester
          .getTopLeft(find.byKey(const Key('header-edge-fill')))
          .dx;
      final right = tester
          .getTopLeft(find.byKey(const Key('view-fool-journey')))
          .dx;
      final hearts = paintedIcon(TrailArt.life);
      final row = tester
          .getRect(hearts.first)
          .expandToInclude(tester.getRect(hearts.last));
      expect(row.center.dx, closeTo((left + right) / 2, .01));
      expect(row.width, closeTo(5 * 24, .01));
      for (final art in [TrailArt.home, TrailArt.help]) {
        final icon = tester.getRect(paintedIcon(art));
        expect(icon.width, greaterThanOrEqualTo(44));
        expect(row.top - icon.bottom, inInclusiveRange(0, 16));
      }
      for (final art in [
        TrailArt.home,
        TrailArt.help,
        TrailArt.cards,
        TrailArt.life,
      ]) {
        verifyIcon(art);
      }
      verifyIcon(TrailArt.settings);
      await tester.tap(find.byTooltip(english.settings));
      await tester.pumpAndSettle();
      expect(find.text(english.resetLevels), findsOneWidget);
      await tester.tap(find.text(english.settingsSound));
      await tester.pumpAndSettle();
      expect(find.text(english.musicVolume), findsOneWidget);
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('phase-001')), findsOneWidget);
    },
  );

  for (final (phase, art) in [
    ('025', Art.walkingMagician),
    ('051', Art.walkingPopess),
    ('076', Art.walkingEmpress),
    ('101', Art.walkingEmperor),
    ('121', Art.walkingPope),
    ('141', Art.walkingLovers),
  ]) {
    testWidgets(
      'the chapter figure approaches $phase from beside the painted trail',
      (tester) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          TarotSquaredApp(
            initialCardEdition: CardEdition.engraved,
            catalog: launchCatalogs['element']!,
            artwork: artwork,
            initialLanguage: 'en',
            unlockedPuzzle: phase,
          ),
        );
        await tester.tap(find.text(english.play));
        await tester.pumpAndSettle();

        final viewport = find.byType(SingleChildScrollView);
        final controller = tester
            .widget<SingleChildScrollView>(viewport)
            .controller!;
        final start = controller.offset;
        final trail = find.byKey(const Key('campaign-trail'));
        final marker = find.byKey(Key('phase-medallion-$phase'));
        final figure = find.image(AssetImage(art.path));
        final shadow = find.ancestor(
          of: figure,
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is PathFootingPainter,
          ),
        );
        final chapter = ChapterPainting.forLevel(int.parse(phase))!;
        final spacing = start / (chapter.first - 1);
        for (final t in [.25, .5, .75, .25]) {
          controller.jumpTo(start - (1 - t) * spacing);
          await tester.pumpAndSettle();
          final theme = tester
              .element(trail)
              .getInheritedWidgetOfExactType<ChapterTheme>()!;
          final blend = theme.blend!;
          final amount = t * t * (3 - 2 * t);
          expect(blend.from, ChapterPainting.values[chapter.index - 1]);
          expect(blend.to, chapter);
          expect(blend.amount, closeTo(amount, .001));
          expect(
            tester.widget<Opacity>(find.byKey(ValueKey(chapter))).opacity,
            closeTo(amount, .001),
          );
          expect(
            tester.widget<Opacity>(find.byKey(ValueKey(blend.from))).opacity,
            1,
          );
          expect(tester.widget<StagePin>(marker).chapter, chapter);
        }
        var previousHeight = 0.0;
        for (final delta in [300.0, 150.0, 0.0]) {
          controller.jumpTo(start - delta);
          await tester.pumpAndSettle();
          final palette = tester
              .element(trail)
              .getInheritedWidgetOfExactType<ChapterTheme>()!;
          if (delta == 0) {
            expect(palette.chapter, chapter);
          } else if (delta == 300) {
            expect(
              palette.chapter,
              ChapterPainting.forLevel(chapter.first - 1),
            );
          }
          expect(tester.widget<StagePin>(marker).chapter, chapter);
          final rect = tester.getRect(figure);
          final boot =
              rect.topLeft + art.pivot * (rect.height / art.rasterSize.height);
          expect(tester.getRect(shadow), rect);
          expect(
            tester.getRect(viewport).contains(boot),
            isTrue,
            reason:
                'The planted boot should be visible $delta pixels before $phase.',
          );
          expect(boot.dx, greaterThan(tester.getCenter(marker).dx));
          if (phase == '101') {
            final name = find.descendant(
              of: find.byKey(const Key('phase-101')),
              matching: find.text(english.bridge101Title),
            );
            expect(tester.getRect(name).right, lessThan(rect.left));
          }
          expect(rect.height, greaterThan(previousHeight));
          expect(rect.right, lessThanOrEqualTo(tester.getRect(viewport).right));
          expect(await trailAlphaAt(tester, trail, boot), 0);
          final aheadOfToe = Offset(rect.left - rect.width * .06, boot.dy);
          expect(await trailAlphaAt(tester, trail, aheadOfToe), 0);
          previousHeight = rect.height;
        }
        await tester.tap(marker);
        await tester.pumpAndSettle();
        final preview = find.byKey(const Key('phase-preview'));
        expect(preview, findsOneWidget);
        expect(
          ModalRoute.of(tester.element(preview))!.barrierColor,
          chapter.tint.withValues(alpha: .80),
        );
      },
    );
  }

  testWidgets('level medallions keep one oval shape across digit counts', (
    tester,
  ) async {
    for (final number in ['9', '99', '100', '111', '140']) {
      for (final (diameter, onPath, current, locked) in [
        (CampaignStyle.medallion, true, true, false),
        (CampaignStyle.medallion, true, false, false),
        (CampaignStyle.medallion, true, false, true),
        (60.0, false, true, false),
        (38.0, false, true, false),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: StagePin(
                number: number,
                diameter: diameter,
                onPath: onPath,
                current: current,
                locked: locked,
              ),
            ),
          ),
        );
        final pin = tester.getRect(find.byType(StagePin));
        final text = tester.getRect(find.text(number));
        expect(pin.height, diameter);
        expect(text.center.dx, closeTo(pin.center.dx, .01));
        expect(pin.width, greaterThan(pin.height));
        expect(
          pin.width / pin.height,
          closeTo(CampaignStyle.medallionAspectRatio, .001),
        );
        expect(text.width, lessThan(pin.width * .7));
        if (locked) {
          final lock = tester.getRect(paintedIcon(TrailArt.lock));
          expect(lock.top, greaterThanOrEqualTo(text.bottom - .01));
          expect(lock.bottom, lessThan(pin.bottom));
        } else {
          expect(text.center.dy, closeTo(pin.center.dy, .01));
        }
      }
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
        initialCardEdition: CardEdition.engraved,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await useCampaignLocks(tester, english);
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
    final settings = tester.getRect(find.byTooltip(english.settings));
    expect(settings.left, tester.getRect(homeButton).right);
    expect(settings.right, tester.getRect(help).left);
    expect(controls.right - tester.getRect(help).right, 15);
    final hearts = paintedIcon(TrailArt.life);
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
      matching: paintedIcon(TrailArt.cards),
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
      expect(alpha, fraction == 1 ? greaterThan(128) : isZero);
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
              english.wands,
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
    final thirdMarker = find.byKey(const Key('phase-medallion-003'));
    final fartherGap =
        tester.getCenter(nextMarker).dy - tester.getCenter(thirdMarker).dy;
    expect(delta.dy, greaterThan(fartherGap));
    expect(fartherGap, greaterThan(CampaignStyle.medallion));
    expect(
      tester.getRect(firstMarker).width,
      greaterThan(tester.getRect(nextMarker).width),
    );
    expect(
      tester.getRect(nextMarker).width,
      greaterThan(tester.getRect(thirdMarker).width),
    );
    expect(delta.dx.abs(), greaterThan(44));
    expect(
      tester.getSize(firstMarker),
      const Size(CampaignStyle.medallionWidth, CampaignStyle.medallion),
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
        find.descendant(of: marker, matching: paintedIcon(TrailArt.lock)),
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
    final storyFont = DefaultTextStyle.of(
      tester.element(find.text(english.foolsStepObjective)),
    ).style.fontFamily;
    for (final label in [
      english.moveLimit(foolsStep.limit),
      english.normalDifficulty,
    ]) {
      final field = find.text(label);
      final style = DefaultTextStyle.of(tester.element(field)).style
          .merge(tester.widget<Text>(field).style);
      expect(style.fontFamily, storyFont);
      expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
    }
    final title = find.descendant(
      of: preview,
      matching: find.text(english.foolsStepTitle),
    );
    final previewPin = find.descendant(
      of: preview,
      matching: find.byType(StagePin),
    );
    expect(
      tester.getTopRight(previewPin).dx,
      lessThan(tester.getTopLeft(title).dx),
    );
    expect(
      tester.getCenter(previewPin).dy,
      closeTo(tester.getCenter(title).dy, .01),
    );
    expect(find.text(english.close), findsNothing);
    expect(
      find.descendant(of: close, matching: paintedIcon(TrailArt.close)),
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
      previewTarget(
        english,
        english.trailMarker,
        english.wands,
        foolsStep.targets.values.single.quota,
      ),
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
    expect(edgePanels, findsNothing);
    final backButton = tester.getRect(find.byTooltip(english.returnToPath));
    final helpButton = tester.getRect(find.byTooltip(english.howToPlay));
    expect(backButton.right, closeTo(plaque.left, .01));
    expect(helpButton.left, closeTo(plaque.right, .01));
    expect(backButton.left, closeTo(8, .01));
    expect(helpButton.right, closeTo(352, .01));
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
      find.descendant(of: home, matching: paintedIcon(TrailArt.home)),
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
        initialCardEdition: CardEdition.engraved,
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

    final route = campaignClears[foolsStep.id]!;
    final saves = <String>[];
    Map<String, int> savedStars = {};
    Future<void> start(String saved, {Map<String, int> stars = const {}}) =>
        tester.pumpWidget(
          TarotSquaredApp(
            initialCardEdition: CardEdition.engraved,
            key: ValueKey(saved),
            catalog: catalog,
            artwork: artwork,
            unlockedPuzzle: saved,
            savedStars: stars,
            saveProgress: (id, stars) async {
              saves.add(id);
              savedStars = stars;
            },
          ),
        );

    final reward = find.bySemanticsLabel(english.journeyFragmentFound);
    final box = find.byKey(const Key('fragment-reward-box'));
    await start('001');
    await openPhase(tester, '001');
    expect(reward, findsNothing);
    for (final trace in route) {
      await dragStroke(tester, trace);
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
    final firstStop = find.byKey(const Key('phase-001'));
    await tester.ensureVisible(firstStop);
    expect(
      tester.getSemantics(firstStop).getSemanticsData().value,
      english.starRating(3),
    );
    await tester.tap(find.byKey(const Key('view-fool-journey')));
    await tester.pumpAndSettle();
    expect(find.text(english.foolFragments(1, 10)), findsOneWidget);
    expect(find.byKey(const Key('fool-fragment-target')), findsOneWidget);
    expect(saves, ['002']);
    expect(savedStars, {'001': 3});

    await start(saves.single, stars: {'001': 1});
    await openPhase(tester, '001');
    for (final trace in route) {
      await dragStroke(tester, trace);
    }
    expect(find.text(english.returnToPath), findsOneWidget);
    expect(reward, findsNothing);
    expect(box, findsNothing);
    expect(saves, ['002', '002']);
    expect(savedStars, {'001': 3});

    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    final preview = find.byKey(const Key('phase-preview'));
    expect(preview, findsNothing);
    final nextStop = find.byKey(const Key('phase-002'));
    await tester.ensureVisible(nextStop);
    await tester.tap(nextStop);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: preview,
        matching: find.text(english.lamplighterTitle),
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
    expect(find.text(english.foolFragments(1, 10)), findsOneWidget);
  });

  testWidgets('the debug switch bypasses campaign locks', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final progressSaves = <String>[];
    final helpSaves = <List<String>>[];
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        initialLanguage: 'en',
        catalog: catalog,
        artwork: artwork,
        saveProgress: (id, _) async => progressSaves.add(id),
        saveHelp: (mechanics) async => helpSaves.add(mechanics),
      ),
    );

    final settings = find.byTooltip(english.settings);
    final toggle = find.widgetWithText(
      SwitchListTile,
      english.playLockedLevels,
    );
    await tester.tap(settings);
    await tester.pumpAndSettle();
    const debugOptions = bool.fromEnvironment('TAROT_DEBUG_OPTIONS');
    expect(
      tester
          .widget<SwitchListTile>(
            find.widgetWithText(SwitchListTile, english.slowMode),
          )
          .value,
      isFalse,
    );
    if (!debugOptions) {
      expect(toggle, findsNothing);
      return;
    }
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();

    await openPhase(tester, '002');
    expect(find.byKey(const Key('fool-grid')), findsOneWidget);
    for (final trace in campaignClears['002']!) {
      await dragStroke(tester, trace, size: catalog.puzzles[1].size);
    }
    expect(find.byKey(const Key('fragment-reward-box')), findsNothing);
    expect(progressSaves, isEmpty);
    expect(helpSaves, isEmpty);
    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(english.home));
    await tester.pumpAndSettle();

    await tester.tap(settings);
    await tester.pumpAndSettle();
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();

    final phase = find.byKey(const Key('phase-002'));
    await tester.ensureVisible(phase);
    await tester.pumpAndSettle();
    final semantics = tester.getSemantics(phase).getSemanticsData();
    expect(semantics.value, english.lockedPhase);
    expect(semantics.hasAction(SemanticsAction.tap), isFalse);
  });

  testWidgets('the path and launch dialog show recorded star ratings', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        initialLanguage: 'pt',
        catalog: catalog,
        artwork: artwork,
        unlockedPuzzle: '005',
        savedStars: const {'001': 1, '002': 2, '003': 3},
      ),
    );
    await tester.tap(find.text(portuguese.play));
    await tester.pumpAndSettle();
    for (final (id, rating) in [
      ('001', 1),
      ('002', 2),
      ('003', 3),
      ('004', 0),
      ('005', 0),
      ('006', 0),
    ]) {
      final marker = find.byKey(Key('phase-$id'));
      final pin = find.byKey(Key('phase-medallion-$id'));
      await tester.ensureVisible(marker);
      await tester.pumpAndSettle();
      final filled = find.descendant(
        of: marker,
        matching: paintedIcon(TrailArt.star),
      );
      final outlined = find.descendant(
        of: marker,
        matching: paintedIcon(TrailArt.emptyStar),
      );
      expect(filled, findsNWidgets(rating), reason: id);
      expect(outlined, findsNWidgets(rating == 0 ? 0 : 3 - rating));
      if (rating > 0) {
        expect(
          tester.getSemantics(marker).getSemanticsData().value,
          portuguese.starRating(rating),
        );
        expect(
          tester.getCenter(filled.first).dy,
          greaterThan(tester.getCenter(pin).dy),
        );
      }
      if (id == '002' || id == '005') {
        await tester.tap(marker);
        await tester.pumpAndSettle();
        final preview = find.byType(PhasePreview);
        expect(
          tester.widget<PhasePreview>(preview).bestStars,
          rating == 0 ? null : rating,
        );
        expect(
          find.descendant(of: preview, matching: paintedIcon(TrailArt.star)),
          findsNWidgets(rating),
        );
        expect(
          find.descendant(
            of: preview,
            matching: paintedIcon(TrailArt.emptyStar),
          ),
          findsNWidgets(rating == 0 ? 0 : 3 - rating),
        );
        await tester.tap(find.byTooltip(portuguese.close));
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('water is taught on the single Lamplighter board', (
    tester,
  ) async {
    final puzzle = catalog.puzzles[1];
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: catalog,
        artwork: artwork,
        unlockedPuzzle: '002',
      ),
    );
    await openPhase(tester, '002');
    expect(find.text(english.lamplighterObjective), findsOneWidget);
    expect(find.bySemanticsLabel(english.wands), findsOneWidget);
    expect(find.byKey(const Key('open-power-deck')), findsNothing);
    for (final gap in puzzle.masked) {
      expect(
        find.bySemanticsLabel(
          english.labelWithDetail(puzzle.size.cellLabel(gap), english.roadGap),
        ),
        findsOneWidget,
      );
    }
    expect(find.text(english.guideWaterRoute(english.wands)), findsOneWidget);
    await dragStroke(
      tester,
      puzzle.guide.first.path.map(puzzle.size.cellLabel).join(' '),
      size: puzzle.size,
    );
    expect(find.text(english.guideWaterEnclose), findsOneWidget);
    await dragStroke(
      tester,
      puzzle.guide.last.path.map(puzzle.size.cellLabel).join(' '),
      size: puzzle.size,
    );
    expect(find.text(english.guideWaterEnclose), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Shapes Help shows a mixed square delivering to a pan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final puzzle = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '006');
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
        unlockedPuzzle: puzzle.id,
      ),
    );
    await openPhase(tester, puzzle.id);
    for (final lesson in puzzle.guide) {
      await dragStroke(
        tester,
        lesson.path.map(puzzle.size.cellLabel).join(' '),
        size: puzzle.size,
      );
    }
    await tester.tap(find.byTooltip(english.howToPlay));
    await tester.pumpAndSettle();
    await selectHelpLesson(tester, english, english.helpMixedSquaresTitle);
    await tester.pumpAndSettle();
    final diagram = find.bySemanticsLabel(english.helpMixedSquareDiagram);
    await tester.ensureVisible(diagram);
    expect(diagram.hitTestable(), findsOneWidget);
  });

  testWidgets('ranked gestures lock their axis and keep a square straight', (
    tester,
  ) async {
    const systemVibration = 'system';
    final impacts = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        impacts.add(call.arguments ?? systemVibration);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final ranked = fixture(
      ['WSWCL', 'CSWWO', 'WOWWW', 'CCSWO', 'OOCSO'],
      [
        {'cell': 'E1', 'suit': 'W', 'quota': 20, 'label': 'quayLamp'},
      ],
      ranks: ['21210', '11111', '21211', '11111', '11111'],
      diamonds: true,
    );
    final puzzle = ranked.puzzles.single;
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: ranked,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await openPhase(tester, puzzle.id);
    final grid = find.byKey(const Key('fool-grid'));
    final board = tester.getRect(grid);
    final pitch = board.width / puzzle.size.columns;
    Offset center(String label) {
      final cell = puzzle.size.parseCell(label);
      return board.topLeft +
          Offset(
            (puzzle.size.columnOf(cell) + .5) * pitch,
            (puzzle.size.rowOf(cell) + .5) * pitch,
          );
    }

    TableauPainter tableau() => tester
        .widgetList<CustomPaint>(
          find.descendant(of: grid, matching: find.byType(CustomPaint)),
        )
        .map((widget) => widget.painter)
        .whereType<TableauPainter>()
        .single;
    void expectPath(String route) =>
        expect(tableau().path, cells(route, size: puzzle.size));
    Future<void> move(
      TestGesture gesture,
      String label, {
      Duration timeStamp = Duration.zero,
    }) async {
      await gesture.moveTo(center(label), timeStamp: timeStamp);
      await tester.pump();
    }

    var gesture = await tester.startGesture(center('C2'));
    await move(gesture, 'D2');
    await move(gesture, 'E3');
    expectPath('C2 D2');
    await move(gesture, 'D3');
    expectPath('C2 D2 D3');
    await gesture.cancel();
    await tester.pump();

    gesture = await tester.startGesture(center('D2'));
    await move(gesture, 'E3');
    await move(gesture, 'E4');
    expectPath('D2 E3');
    await move(gesture, 'D4');
    await move(gesture, 'C3');
    await move(gesture, 'D2');
    expect(tableau().preview?.isDiamond, isTrue);
    expect(impacts, [systemVibration]);
    await move(gesture, 'C3');
    expectPath('D2 E3 D4 C3');
    expect(tableau().preview, isNull);
    await gesture.cancel();
    await tester.pump();

    gesture = await tester.startGesture(center('B1'));
    await move(gesture, 'C2');
    await move(gesture, 'B1');
    await move(gesture, 'C1');
    expectPath('B1 C1');
    await gesture.cancel();
    await tester.pump();

    gesture = await tester.startGesture(center('A1'));
    await move(gesture, 'C1');
    expectPath('A1 C1');
    expect(tableau().preview?.card, 4);
    await move(gesture, 'C3');
    await move(gesture, 'B3');
    expectPath('A1 B1 C1 C2 C3 B3');
    expect(tableau().preview, isNull);
    await move(gesture, 'A3');
    expectPath('A1 B1 C1 C2 C3 B3 A3');
    expect(tableau().preview, isNull);
    expect(
      PuzzleDeal(puzzle)
          .inspect(cells('A1 C1 C2 C3 A3', size: puzzle.size))
          ?.card,
      isNotNull,
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(english.movesRemaining(puzzle.limit)),
      findsOneWidget,
    );

    gesture = await tester.startGesture(center('B1'));
    await move(gesture, 'C1');
    await move(gesture, 'C3');
    await move(gesture, 'A3');
    expectPath('B1 C1 C2 C3 B3 A3');
    expect(tableau().preview, isNull);
    await move(gesture, 'A1');
    await move(gesture, 'B1');
    expect(tableau().preview?.isRectangle, isTrue);
    await move(gesture, 'A1');
    expect(tableau().preview, isNull);
    expect(tableau().path.last, puzzle.size.parseCell('A1'));
    const reclosedAt = Duration(milliseconds: 100);
    const hold = Duration(milliseconds: 200);
    await move(gesture, 'B1', timeStamp: reclosedAt);
    expect(tableau().preview?.isRectangle, isTrue);
    expect(impacts, List.filled(3, systemVibration));
    await gesture.up(timeStamp: reclosedAt + hold);
    await tester.pumpAndSettle();
    expect(impacts, List.filled(4, systemVibration));
    expect(
      find.bySemanticsLabel(english.movesRemaining(puzzle.limit - 1)),
      findsOneWidget,
    );
  });

  for (final id in ['002', '009']) {
    testWidgets('a ranked delivery can pass through an open rectangle on $id', (
      tester,
    ) async {
      final ranked = await tester.runAsync(
        () async => PuzzleCatalog.parse(
          await rootBundle.loadString('assets/puzzles/marks.json'),
        ),
      );
      final puzzle = ranked!.puzzles.singleWhere((puzzle) => puzzle.id == id);
      final deal = PuzzleDeal(puzzle);
      await tester.pumpWidget(
        TarotSquaredApp(
          initialCardEdition: CardEdition.engraved,
          catalog: ranked,
          artwork: artwork,
          initialLanguage: 'en',
          unlockedPuzzle: puzzle.id,
        ),
      );
      await openPhase(tester, puzzle.id);

      for (final step in marksReplays[puzzle.id]!.clear.split('/')) {
        expect(
          deal.play(
            cells(
              step.startsWith('RANK ') ? step.substring(5) : step,
              size: puzzle.size,
            ),
            rankUp: step.startsWith('RANK '),
          ),
          isNotNull,
          reason: step,
        );
        await dragStroke(tester, step, size: puzzle.size);
        expect(
          find.bySemanticsLabel(english.movesRemaining(deal.movesLeft)),
          findsOneWidget,
          reason: step,
        );
      }
      expect(
        find.bySemanticsLabel(english.starRating(deal.stars)),
        findsOneWidget,
      );
    });
  }

  TableauPainter tableauOn(WidgetTester tester, Finder grid) => tester
      .widgetList<CustomPaint>(
        find.descendant(of: grid, matching: find.byType(CustomPaint)),
      )
      .map((widget) => widget.painter)
      .whereType<TableauPainter>()
      .single;

  testWidgets('a trace can backtrack across a jump and return to its start', (
    tester,
  ) async {
    final ranked = fixture(
      ['CSOCW', 'WW.WL', 'WWOCW'],
      [
        {'cell': 'E2', 'suit': 'W', 'quota': 20, 'label': 'quayLamp'},
      ],
      ranks: ['11111', '11010', '11111'],
    );
    final puzzle = ranked.puzzles.single;
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: ranked,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await openPhase(tester, puzzle.id);
    final grid = find.byKey(const Key('fool-grid'));
    final board = tester.getRect(grid);
    final pitch = board.width / puzzle.size.columns;
    Offset center(int column) =>
        board.topLeft + Offset((column + .5) * pitch, 1.5 * pitch);
    final gesture = await tester.startGesture(center(0));
    await gesture.moveTo(center(4));
    await tester.pump();
    expect(
      tableauOn(tester, grid).preview?.delivery?.cell,
      puzzle.size.parseCell('E2'),
    );

    await gesture.moveTo(center(3));
    await tester.pump();
    expect(tableauOn(tester, grid).preview?.delivery, isNull);
    expect(tableauOn(tester, grid).path, cells('A2 B2 D2', size: puzzle.size));

    await gesture.moveTo(center(1));
    await tester.pump();
    expect(tableauOn(tester, grid).path, cells('A2 B2', size: puzzle.size));
    expect(tableauOn(tester, grid).preview?.card, 2);

    await gesture.moveTo(center(0) + Offset(.47 * pitch, 0));
    await tester.pump();
    expect(tableauOn(tester, grid).path, cells('A2', size: puzzle.size));
    expect(tableauOn(tester, grid).preview, isNull);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tableauOn(tester, grid).path, isEmpty);
    expect(
      find.bySemanticsLabel(english.movesRemaining(puzzle.limit)),
      findsOneWidget,
    );

    final offCenter = Offset(0, -.46 * pitch);
    final edgeGesture = await tester.startGesture(center(0));
    await edgeGesture.moveTo(center(1));
    await edgeGesture.moveTo(center(1) + offCenter);
    await edgeGesture.moveTo(center(3) + offCenter);
    await edgeGesture.moveTo(center(3));
    await tester.pump();
    expect(tableauOn(tester, grid).path, cells('A2 B2 D2', size: puzzle.size));
    await edgeGesture.moveTo(center(1));
    await tester.pump();
    expect(tableauOn(tester, grid).path, cells('A2 B2', size: puzzle.size));
    await edgeGesture.moveTo(center(1) + Offset(0, pitch));
    await tester.pump();
    expect(tableauOn(tester, grid).path, cells('A2 B2 B3', size: puzzle.size));
    await edgeGesture.up();
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(english.movesRemaining(puzzle.limit - 1)),
      findsOneWidget,
    );
  });

  Future<ByteData> paintTableau(
    WidgetTester tester,
    Finder grid,
    int width,
    int height,
  ) async {
    final painter = tableauOn(tester, grid);
    return (await tester.runAsync(() async {
      final recorder = PictureRecorder();
      painter.paint(
        Canvas(recorder),
        Size(width.toDouble(), height.toDouble()),
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(width, height);
      final bytes = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
      image.dispose();
      picture.dispose();
      return bytes;
    }))!;
  }

  testWidgets('a blocked square keeps its outline off the water', (
    tester,
  ) async {
    final ranked = fixture(
      ['CSOCW', 'C.CWO', 'SSSSO', 'COCWS', 'COCWL'],
      [
        {'cell': 'E5', 'suit': 'W', 'quota': 20, 'label': 'quayLamp'},
      ],
      ranks: ['11111', '30411', '11111', '11411', '11110'],
    );
    final puzzle = ranked.puzzles.single;
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: ranked,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await openPhase(tester, puzzle.id);
    final grid = find.byKey(const Key('fool-grid'));
    final board = tester.getRect(grid);
    final pitch = board.width / puzzle.size.columns;
    Offset center(String label) {
      final cell = puzzle.size.parseCell(label);
      return board.topLeft +
          Offset(
            (puzzle.size.columnOf(cell) + .5) * pitch,
            (puzzle.size.rowOf(cell) + .5) * pitch,
          );
    }

    final before = await paintTableau(tester, grid, 500, 500);
    final finger = await tester.startGesture(center('A2'));
    for (final corner in ['C2', 'C4', 'A4', 'A2']) {
      await finger.moveTo(center(corner));
      await tester.pump();
    }
    final painter = tableauOn(tester, grid);
    expect(painter.path.length, greaterThan(4));
    expect(painter.path.first, painter.path.last);
    expect(painter.preview, isNull);

    final after = await paintTableau(tester, grid, 500, 500);
    int pixel(int x, int y) => (y * 500 + x) * 4;
    expect(
      after.getUint32(pixel(95, 150)),
      isNot(before.getUint32(pixel(95, 150))),
    );
    for (var y = 140; y <= 160; y++) {
      for (var x = 100; x < 200; x++) {
        final index = pixel(x, y);
        expect(after.getUint32(index), before.getUint32(index));
      }
    }

    await finger.up();
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(english.movesRemaining(puzzle.limit)),
      findsOneWidget,
    );
  });

  testWidgets('Market Day Coins jump the lamp', (tester) async {
    final catalog = (await tester.runAsync(
      () async => PuzzleCatalog.parse(
        await rootBundle.loadString('assets/puzzles/marks.json'),
      ),
    ))!;
    final puzzle = catalog.puzzles.singleWhere((level) => level.id == '010');
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
        unlockedPuzzle: puzzle.id,
      ),
    );
    await openPhase(tester, puzzle.id);
    await dragStroke(tester, 'A2 E2 E6 A6 A2', size: puzzle.size);
    await dragStroke(tester, 'C2 C3 C4 C5', size: puzzle.size);

    String progress(String cell) => tester
        .widget<Text>(find.byKey(Key('target-value-$cell')))
        .data!
        .replaceFirst('\n', '/');
    expect(
      progress('C3'),
      english.targetProgress(
        0,
        puzzle.targets[puzzle.size.parseCell('C3')]!.quota,
      ),
    );
    expect(
      progress('C5'),
      english.targetProgress(
        4,
        puzzle.targets[puzzle.size.parseCell('C5')]!.quota,
      ),
    );
    expect(
      find.bySemanticsLabel(english.movesRemaining(puzzle.limit - 2)),
      findsOneWidget,
    );
  });

  testWidgets('tap two neighboring cards to rank up the second', (
    tester,
  ) async {
    final ranked = fixture(
      ['CSOCW', 'WW.LC', 'CSOCW'],
      [
        {'cell': 'D2', 'suit': 'W', 'quota': 20, 'label': 'quayLamp'},
      ],
      ranks: ['11111', '11001', '11111'],
    );
    final puzzle = ranked.puzzles.single;
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: ranked,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await openPhase(tester, puzzle.id);
    final grid = find.byKey(const Key('fool-grid'));
    final board = tester.getRect(grid);
    final pitch = board.width / puzzle.size.columns;
    final second = puzzle.size.parseCell('B2');
    await tester.tapAt(board.topLeft + Offset(pitch * .5, pitch * 1.5));
    await tester.pump();
    expect(tableauOn(tester, grid).values[second], isNull);
    expect(
      find.bySemanticsLabel(english.movesRemaining(puzzle.limit)),
      findsOneWidget,
    );

    await tester.tapAt(board.topLeft + Offset(pitch * 1.5, pitch * 1.5));
    await tester.pump();
    expect(tableauOn(tester, grid).turn?.stroke.hasCaneMotion, isFalse);
    await tester.pumpAndSettle();
    expect(tableauOn(tester, grid).values[second], 2);
    expect(
      find.bySemanticsLabel(english.movesRemaining(puzzle.limit - 1)),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const Key('target-value-D2')))
          .data
          ?.replaceFirst('\n', '/'),
      english.targetProgress(0, 20),
    );
  });

  testWidgets('ranking up to a Five uses the ordinary board fall', (
    tester,
  ) async {
    final ranked = fixture(
      ['CSOCW', 'WW.LC', 'CSOCW'],
      [
        {'cell': 'D2', 'suit': 'W', 'quota': 20, 'label': 'quayLamp'},
      ],
      ranks: ['11111', '14001', '11111'],
      rankLimit: 5,
    );
    final puzzle = ranked.puzzles.single;
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: ranked,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await openPhase(tester, puzzle.id);
    final grid = find.byKey(const Key('fool-grid'));
    final board = tester.getRect(grid);
    final pitch = board.width / puzzle.size.columns;
    await tester.tapAt(board.topLeft + Offset(pitch * .5, pitch * 1.5));
    await tester.pump();
    await tester.tapAt(board.topLeft + Offset(pitch * 1.5, pitch * 1.5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final tableau = tableauOn(tester, grid);
    final turn = tableau.turn!;
    final landing = puzzle.size.parseCell('B2');
    expect(
      tableau.turnProgress,
      inExclusiveRange(BoardMotion.releaseFraction(false), 1),
    );
    expect(tableau.path, isEmpty);
    expect(turn.stroke.isShape, isFalse);
    expect(turn.stroke.hasCaneMotion, isFalse);
    expect(turn.stroke.merge, (cell: landing, value: 5));
    expect(turn.falls.any((fall) => fall.fromRow < fall.toRow), isTrue);

    await tester.pumpAndSettle();
    expect(tableauOn(tester, grid).values[landing], 5);
  });

  testWidgets('a ranked jump stays visible across a water gap', (tester) async {
    final ranked = fixture(
      ['CSOCW', 'WW.LC', 'CSOCW'],
      [
        {'cell': 'D2', 'suit': 'W', 'quota': 20, 'label': 'quayLamp'},
      ],
      ranks: ['11111', '11001', '11111'],
    );
    final puzzle = ranked.puzzles.single;
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: ranked,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await openPhase(tester, puzzle.id);
    final grid = find.byKey(const Key('fool-grid'));
    final board = tester.getRect(grid);
    final pitch = board.width / puzzle.size.columns;
    Offset center(int column) =>
        board.topLeft + Offset((column + .5) * pitch, pitch * 1.5);
    final target = find.byKey(const Key('target-value-D2'));

    final gesture = await tester.startGesture(center(0));
    await gesture.moveTo(center(1));
    await tester.pump();
    final before = await paintTableau(tester, grid, 500, 300);
    expect(tableauOn(tester, grid).preview?.aimedCell, isNull);
    await gesture.moveTo(center(3));
    await tester.pump();
    final after = await paintTableau(tester, grid, 500, 300);
    expect(
      tableauOn(tester, grid).preview?.aimedCell,
      puzzle.size.parseCell('D2'),
    );
    final copper = traceCopper.toARGB32() & 0xFFFFFF;
    final arrowWing = [
      for (var y = 154; y <= 163; y++)
        for (var x = 308; x <= 320; x++) (y * 500 + x) * 4,
    ];
    expect(
      arrowWing.any(
        (pixel) =>
            after.getUint32(pixel) >> 8 == copper &&
            before.getUint32(pixel) >> 8 != copper,
      ),
      isTrue,
    );
    var changed = 0;
    for (var y = 108; y <= 132; y++) {
      for (var x = 230; x <= 270; x++) {
        final pixel = (y * 500 + x) * 4;
        if (before.getUint32(pixel) != after.getUint32(pixel)) changed++;
      }
    }
    expect(changed, greaterThan(20));
    expect(
      tester.widget<Text>(target).data?.replaceFirst('\n', '/'),
      english.targetProgress(2, 20),
    );
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(target).data?.replaceFirst('\n', '/'),
      english.targetProgress(0, 20),
    );
  });

  testWidgets('the Mooring guides a 2×2 diamond and explains it in Help', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final puzzle = catalog.puzzles[10];
    final guide = puzzle.guide.single;
    final hint = find.text(english.guideDiamond(english.swords));
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
        unlockedPuzzle: puzzle.id,
      ),
    );
    await openPhase(tester, puzzle.id);
    expect(hint, findsOneWidget);
    final grid = tester.getRect(find.byKey(const Key('fool-grid')));
    final pitch = grid.width / puzzle.size.columns;
    final rightTip = guide.path.map(puzzle.size.columnOf).reduce(math.max);
    final bubble = tester.getRect(find.byKey(const Key('fool-help-bubble')));
    expect(bubble.left, greaterThan(grid.left + (rightTip + .5) * pitch));
    final start =
        grid.topLeft +
        Offset(
          (puzzle.size.columnOf(guide.path.first) + .5) * pitch,
          (puzzle.size.rowOf(guide.path.first) + .5) * pitch,
        );
    final finger = await tester.startGesture(start);
    await tester.pump();
    expect(hint, findsNothing);
    await finger.cancel();
    await tester.pumpAndSettle();
    expect(hint, findsOneWidget);

    await dragStroke(
      tester,
      guide.path.map(puzzle.size.cellLabel).join(' '),
      size: puzzle.size,
    );
    expect(hint, findsNothing);
    expect(
      find.bySemanticsLabel(
        english.labelWithDetail(
          'C3',
          english.labelWithDetail(
            english.bowCord,
            markerRequestLabel(
              english,
              puzzle.targets[puzzle.size.parseCell('C3')]!,
              progress: 1,
            ),
          ),
        ),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('open-power-deck')), findsNothing);
    await tester.tap(find.byTooltip(english.howToPlay));
    await tester.pumpAndSettle();
    await selectHelpLesson(tester, english, english.helpDiamondsTitle);
    await tester.pumpAndSettle();
    final diagram = find.bySemanticsLabel(english.helpDiamondDiagram);
    await tester.ensureVisible(diagram);
    expect(diagram.hitTestable(), findsOneWidget);
  });

  testWidgets(
    'the Drawbridge lends Link and awards the Fool on its first clear',
    (tester) async {
      final puzzle = catalog.puzzles[15];
      final saves = <String>[];
      await tester.pumpWidget(
        TarotSquaredApp(
          initialCardEdition: CardEdition.engraved,
          catalog: catalog,
          artwork: artwork,
          initialLanguage: 'en',
          unlockedPuzzle: puzzle.id,
          saveProgress: (progress, _) async => saves.add(progress),
        ),
      );
      await openPhase(tester, puzzle.id);
      final deck = find.byKey(const Key('open-power-deck'));
      final activate = find.byKey(const Key('arm-link'));
      final square = puzzle.guide.first.path
          .map(puzzle.size.cellLabel)
          .join(' ');
      final aim = puzzle.guide.last.path.map(puzzle.size.cellLabel).join(' ');
      expect(find.text(english.guideArmLink), findsOneWidget);
      await dragStroke(tester, square, size: puzzle.size);
      await tester.pump(BoardMotion.rejected);
      await tester.pumpAndSettle();
      expect(find.text(english.guideArmLink), findsOneWidget);
      expect(
        find.bySemanticsLabel(english.movesRemaining(puzzle.limit)),
        findsOneWidget,
      );
      await tester.tap(deck);
      await tester.pumpAndSettle();
      expect(activate, findsOneWidget);
      await tester.tap(activate);
      await tester.pumpAndSettle();
      expect(find.text(english.guideLinkSquare(2)), findsOneWidget);
      await dragStroke(tester, square, size: puzzle.size);
      expect(deck, findsNothing);
      expect(find.text(english.linkMovesRemaining(2)), findsOneWidget);
      await dragStroke(tester, aim, size: puzzle.size);
      for (final route in campaignClears[puzzle.id]!.skip(
        puzzle.guide.length,
      )) {
        await dragStroke(tester, route, size: puzzle.size);
      }
      expect(find.byKey(const Key('link-acquisition')), findsOneWidget);
      expect(find.text(english.linkDescription), findsOneWidget);
      expect(saves, ['017']);
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text(english.returnToPath));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('campaign-path')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final playLocked in [
    false,
    if (const bool.fromEnvironment('TAROT_DEBUG_OPTIONS')) true,
  ]) {
    final access = playLocked ? 'with Play locked levels' : 'through progress';
    testWidgets('the ranked Drawbridge plays $access', (tester) async {
      final ranked = (await tester.runAsync(
        () async => PuzzleCatalog.parse(
          await rootBundle.loadString('assets/puzzles/marks.json'),
        ),
      ))!;
      final puzzle = ranked.puzzles.singleWhere((level) => level.id == '016');
      final saves = <String>[];
      await tester.pumpWidget(
        TarotSquaredApp(
          initialCardEdition: CardEdition.engraved,
          catalog: ranked,
          artwork: artwork,
          initialLanguage: 'en',
          unlockedPuzzle: playLocked ? null : puzzle.id,
          saveProgress: (progress, _) async => saves.add(progress),
        ),
      );
      await openPhase(tester, puzzle.id);

      final fool = find.bySemanticsLabel(
        english.labelWithDetail('B3', english.foolPowerPiece),
      );
      final canes = find.bySemanticsLabel(
        RegExp(RegExp.escape(english.canePowerPiece)),
      );
      final routes = marksReplays[puzzle.id]!.clear.split('/');
      final grid = find.byKey(const Key('fool-grid'));
      expect(fool, findsOneWidget);
      await dragStroke(tester, routes.first, size: puzzle.size, settle: false);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(fool, findsOneWidget);
      expect(canes, findsNothing);
      await tester.pump(
        GameMotion.durationOf(
          tester.element(grid),
          const Duration(milliseconds: 400),
        ),
      );
      final launch = tableauOn(tester, grid);
      expect(launch.turn?.stroke.aimedCell, puzzle.size.parseCell('D3'));
      expect(launch.turn?.stroke.caneLaunches, hasLength(4));
      expect(launch.turnProgress, lessThan(BoardMotion.releaseFraction(true)));
      await tester.pumpAndSettle();
      expect(fool, findsNothing);
      expect(canes, findsNWidgets(4));

      await dragStroke(tester, routes[1], size: puzzle.size, settle: false);
      await tester.pump();
      await tester.pump(
        GameMotion.durationOf(
          tester.element(grid),
          const Duration(milliseconds: 300),
        ),
      );
      final sweep = tableauOn(tester, grid);
      expect(sweep.turn?.stroke.caneSweeps, hasLength(2));
      expect(sweep.turnProgress, lessThan(BoardMotion.releaseFraction(true)));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();

      for (final route in routes.skip(2)) {
        await dragStroke(tester, route, size: puzzle.size);
      }
      expect(find.bySemanticsLabel(english.starRating(3)), findsOneWidget);
      expect(saves, playLocked ? isEmpty : ['017']);
    });
  }

  testWidgets('renders Marseille titles and numerals inside the frame', (
    tester,
  ) async {
    for (final (width, card, numeral, title) in [
      (70.0, DisplayCard.moon, 'XVIII', 'THE MOON'),
      (70.0, DisplayCard.popess, 'II', 'THE POPESS'),
      (70.0, DisplayCard.pope, 'V', 'THE POPE'),
      (70.0, DisplayCard.lovers, 'VI', 'THE LOVER'),
      (70.0, DisplayCard.tower, 'XVI', 'THE HOUSE OF GOD'),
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
        initialCardEdition: CardEdition.engraved,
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
    await tester.tap(find.text(english.settingsDisplay));
    await tester.pumpAndSettle();
    expect(find.text(english.language), findsOneWidget);
    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(find.text(portuguese.play), findsOneWidget);
    expect(find.text(portuguese.appTitle), findsOneWidget);
    await tester.tap(find.byTooltip(portuguese.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text(portuguese.settingsDisplay));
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
        targetSemantics(
          spanish,
          'E4',
          spanish.trailMarker,
          0,
          foolsStep.targets.values.single.quota,
          suit: spanish.wands,
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(spanish.guideMatch), findsOneWidget);
    expect(find.bySemanticsLabel(spanish.wands), findsOneWidget);
    expect(find.text('Pista'), findsNothing);
    expect(find.text('Reiniciar'), findsNothing);
  });

  testWidgets('resetting from a deal returns to Home', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TarotSquaredApp(
        initialLanguage: 'en',
        catalog: launchCatalogs['element']!,
        artwork: artwork,
      ),
    );
    await openPhase(tester, '001');
    await tester.tap(find.byTooltip(english.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.resetLevels));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(DialogAction, english.resetLevels));
    await tester.pumpAndSettle();
    expect(find.text(english.play), findsOneWidget);
    expect(find.byKey(const Key('element-board')), findsNothing);
    expect(find.byType(PaperDialog), findsNothing);
  });

  testWidgets('reset levels clears progress and refills lives', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final now = DateTime.utc(2026, 11, 24);
    String? savedProgress = 'cleared:012';
    var savedHelp = ['fading', 'leap'];
    var savedLives = [
      'v2',
      '${now.add(const Duration(minutes: 10)).millisecondsSinceEpoch}',
    ];
    var resets = 0;

    Future<void> launch() async {
      await tester.pumpWidget(
        TarotSquaredApp(
          initialCardEdition: CardEdition.engraved,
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
          savedLives: savedLives,
          saveLives: (state) async => savedLives = state,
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
        of: find.byWidgetPredicate(
          (w) => w is PaperDialog && w.title == portuguese.resetLevelsTitle,
        ),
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
      await useCampaignLocks(tester, portuguese);
      await tester.tap(find.text(portuguese.play));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<LivesIndicator>(find.byType(LivesIndicator))
            .lives
            .remaining,
        LifePool.capacity,
      );
      await tester.tap(find.byKey(const Key('view-fool-journey')));
      await tester.pumpAndSettle();
      expect(find.text(portuguese.foolFragments(0, 10)), findsOneWidget);
      expect(find.byKey(const Key('acquired-fool-card')), findsNothing);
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
      expect(find.text(portuguese.linkPower), findsNothing);
    }
  });

  testWidgets('localizes the mooring requests and keeps the deck closed', (
    tester,
  ) async {
    final puzzle = catalog.puzzles[10];
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'pt',
        unlockedPuzzle: puzzle.id,
      ),
    );
    await openPhase(tester, puzzle.id, strings: portuguese);
    expect(find.text(portuguese.mooringObjective), findsOneWidget);
    for (final MapEntry(key: cell, value: target) in puzzle.targets.entries) {
      expect(
        find.bySemanticsLabel(
          target.isExact
              ? portuguese.labelWithDetail(
                  puzzle.size.cellLabel(cell),
                  portuguese.labelWithDetail(
                    targetName(portuguese, target.label),
                    markerRequestLabel(portuguese, target),
                  ),
                )
              : targetSemantics(
                  portuguese,
                  puzzle.size.cellLabel(cell),
                  targetName(portuguese, target.label),
                  0,
                  target.quota,
                  suit: suitName(portuguese, target.suit),
                ),
        ),
        findsOneWidget,
      );
    }
    expect(find.byKey(const Key('open-power-deck')), findsNothing);
  });

  for (final name in ['element', 'marker archive', 'ranked archive']) {
    testWidgets('launch dialogs show only play information ($name)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final platform = tester.platformDispatcher;
      addTearDown(platform.clearTextScaleFactorTestValue);
      final lives = LifePool();
      addTearDown(lives.dispose);

      for (final locale in AppLocalizations.supportedLocales) {
        for (final (index, puzzle) in launchCatalogs[name]!.puzzles.indexed) {
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: CardEditionScope(
                edition: CardEdition.engraved,
                child: PhasePreview(
                  puzzle: puzzle,
                  phaseNumber: index + 1,
                  artwork: artwork,
                  lives: lives,
                  onPlay: () {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          BoardUiHarness.verifyLaunch(
            tester,
            puzzle,
            index + 1,
            label: '$name ${puzzle.id} ${locale.languageCode}',
          );
          if (name == 'element' && index == 0) {
            final cards = find.descendant(
              of: find.byType(RotationTransition),
              matching: find.byType(Container),
            );
            expect(cards, findsNWidgets(2));
            final panel = tester.getRect(find.byType(DialogPanel));
            final screen = Offset.zero & tester.view.physicalSize;
            for (final card in [cards.first, cards.last]) {
              final corners = [
                tester.getTopLeft(card),
                tester.getTopRight(card),
                tester.getBottomLeft(card),
                tester.getBottomRight(card),
              ];
              for (final corner in corners) {
                expect(screen.contains(corner), isTrue);
                expect(panel.contains(corner), isFalse);
              }
            }
            platform.textScaleFactorTestValue = 1.6;
            await tester.pumpAndSettle();
            BoardUiHarness.verifyLaunch(
              tester,
              puzzle,
              index + 1,
              label: '$name ${puzzle.id} ${locale.languageCode} large text',
            );
            platform.clearTextScaleFactorTestValue();
          }
        }
      }
    });
  }

  testWidgets('Market Day shares its story goal with the launch dialog', (
    tester,
  ) async {
    final puzzle = catalog.puzzles[9];
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'es',
        unlockedPuzzle: '010',
      ),
    );
    await tester.tap(find.text(spanish.play));
    await tester.pumpAndSettle();
    final phase = find.byKey(const Key('phase-010'));
    await tester.ensureVisible(phase);
    await tester.tap(phase);
    await tester.pumpAndSettle();
    final goal = find.text(spanish.marketDayObjective);
    expect(goal, findsOneWidget);
    for (final target in puzzle.targets.values) {
      expect(
        target.isExact
            ? find.bySemanticsLabel(
                spanish.labelWithDetail(
                  targetName(spanish, target.label),
                  markerRequestLabel(spanish, target),
                ),
              )
            : previewTarget(
                spanish,
                targetName(spanish, target.label),
                suitName(spanish, target.suit),
                target.quota,
              ),
        findsOneWidget,
      );
    }
    await tester.ensureVisible(find.text(spanish.play));
    await tester.tap(find.text(spanish.play));
    await tester.pumpAndSettle();
    expect(goal, findsOneWidget);
    expect(find.byKey(const Key('open-power-deck')), findsNothing);
    for (final entry in puzzle.targets.entries) {
      final target = entry.value;
      final cell = puzzle.size.cellLabel(entry.key);
      final key = target.isExact
          ? 'puzzle-card-${target.suit.name}-${target.rank}'
          : 'puzzle-suit-${target.suit.name}';
      expect(find.byKey(Key(key)), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          spanish.labelWithDetail(
            cell,
            spanish.labelWithDetail(
              targetName(spanish, target.label),
              markerRequestLabel(spanish, target),
            ),
          ),
        ),
        findsOneWidget,
      );
      final counter = find.byKey(Key('target-value-$cell'));
      expect(
        tester.widget<Text>(counter).data?.replaceFirst('\n', '/'),
        spanish.targetProgress(0, target.quota),
      );
    }
  });

  testWidgets('Two Pans shows both requested Coin ranks above the board', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
        unlockedPuzzle: '007',
      ),
    );
    await openPhase(tester, '007');
    final two = find.byKey(const Key('puzzle-card-coin-2'));
    final three = find.byKey(const Key('puzzle-card-coin-3'));
    expect(two, findsOneWidget);
    expect(three, findsOneWidget);
    expect(find.bySemanticsLabel('Two of Coins'), findsOneWidget);
    expect(find.bySemanticsLabel('Three of Coins'), findsOneWidget);
    final panel = tester.getRect(find.byKey(const Key('fool-suit-panel')));
    final moves = tester.getRect(find.byKey(const Key('board-moves')));
    expect(tester.getRect(two).right, lessThan(tester.getRect(three).left));
    expect(panel.right, lessThan(moves.left));
    expect(
      panel.bottom,
      lessThanOrEqualTo(tester.getRect(find.byKey(const Key('fool-grid'))).top),
    );
  });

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
          initialCardEdition: CardEdition.engraved,
          key: ValueKey(count),
          catalog: multiSuitFixture(suits),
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
      final badge = tester.getRect(
        find.byKey(const Key('board-moves-background')),
      );
      expect(moves.left - badge.left, closeTo(badge.right - moves.right, .01));
    }
  });

  testWidgets('full target counts fit their counter area', (tester) async {
    const label = Key('counter-value');
    const badge = Key('counter-badge');
    for (final (placement, pitch, value) in [
      (BoardTargetPlacement.footer, 60.0, '140/140'),
      (BoardTargetPlacement.side, 32.0, '140/140'),
      (BoardTargetPlacement.exactStacked, 32.0, '14/14'),
    ]) {
      final bounds = placement.counterBounds;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              key: badge,
              width: pitch * bounds.width,
              height: pitch * bounds.height,
              child: BoardTargetCounter(
                valueKey: label,
                value: value,
                pitch: pitch,
                placement: placement,
              ),
            ),
          ),
        ),
      );
      final text = tester.getRect(find.byKey(label));
      final box = tester.getRect(find.byKey(badge));
      expect(box.inflate(.01).contains(text.topLeft), isTrue);
      expect(box.inflate(.01).contains(text.bottomRight), isTrue);
      expect(text.center.dx, closeTo(box.center.dx, .01));
      expect(
        tester.widget<Text>(find.byKey(label)).data,
        placement.stacked ? value.replaceFirst('/', '\n') : value,
      );
    }
  });

  testWidgets('scoring suit symbols keep localized labels without text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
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
              artwork: artwork,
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
    semantics.dispose();
  });

  testWidgets('scoring suit silhouettes share size, alignment and spacing', (
    tester,
  ) async {
    const density = 4.0;
    const surface = Key('scoring-suit-pixels');
    for (final limit in [170.0, 84.0]) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: surface,
              child: ScoringSuits(
                artwork: artwork,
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
        final lastColumn = math.min((slot.right * density).ceil(), shot.width);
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
        final reason = '$suit at $limit';
        expect(
          bounds.longestSide,
          closeTo(slot.height * .8, .5),
          reason: reason,
        );
        expect(bounds.center.dx, closeTo(slot.center.dx, .5), reason: reason);
        expect(bounds.center.dy, closeTo(slot.center.dy, .5), reason: reason);
        if (previous != null) {
          expect(bounds.left - previous.right, closeTo(12, .5), reason: reason);
        }
        previous = bounds;
      }
    }
  });

  testWidgets('the board connector joins all three linked markers', (
    tester,
  ) async {
    final puzzle = fixture(
      [
        'SWOCSOC',
        'OCSCCOW',
        'SOLWWLC',
        'COSOWOC',
        'WCOCSOW',
        'OWLOOWC',
        'CSSOOSC',
      ],
      [
        {'cell': 'C3', 'suit': 'W', 'quota': 16, 'label': 'marketLamp'},
        {'cell': 'F3', 'suit': 'C', 'quota': 23, 'label': 'marketInlet'},
        {'cell': 'C6', 'suit': 'O', 'quota': 28, 'label': 'paymentPan'},
      ],
      scene: 'breadStall',
      textKey: 'marketDay',
      link: 'dealt',
    ).puzzles.single;
    final deal = PuzzleDeal(puzzle);
    deal.play(cells('C3 F3 F6 C6 C3', size: puzzle.size), armLink: true);
    const extent = 700;
    const rgbaBlue = 0x194D68FF;
    final recorder = PictureRecorder();
    TableauPainter(
      artwork: artwork,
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
  });

  testWidgets('touch traces teach and only offer retry after failure', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        catalog: catalog,
        artwork: artwork,
        initialLanguage: 'en',
      ),
    );
    await openPhase(tester, '001');
    final movesValue = find.byKey(const Key('board-moves'));
    expect(
      tester.widget<Text>(movesValue).data,
      english.puzzleIndex(foolsStep.limit),
    );
    expect(find.text(english.foolsStepObjective), findsOneWidget);
    final startingPiece = find.bySemanticsLabel(
      english.labelWithDetail('A1', english.sword),
    );
    expect(startingPiece, findsOneWidget);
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
    expect(helpText(english.linkPower), findsNothing);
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
    final moves = find.bySemanticsLabel(
      english.movesRemaining(foolsStep.limit),
    );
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
      tester.widget<Text>(markerValue).data?.replaceFirst('\n', '/'),
      english.targetProgress(0, foolsStep.targets.values.single.quota),
    );
    expect(grid.top - ridge.bottom, greaterThanOrEqualTo(10));
    await dragStroke(tester, 'A2 B2');
    expect(
      tester.widget<Text>(movesValue).data,
      english.puzzleIndex(foolsStep.limit),
    );
    await dragStroke(tester, 'C1 D1 C1 C2');
    for (var step = 1; step < guidedRoutes.length; step++) {
      expect(helpBubble, findsOneWidget);
      await tester.tap(help);
      await tester.pumpAndSettle();
      expect(helpText(english.helpRefillBody), findsOneWidget);
      for (final art in [
        TrailArt.helpIndex,
        TrailArt.previous,
        TrailArt.next,
      ]) {
        expect(paintedIcon(art), findsOneWidget);
      }
      await tester.tap(find.byTooltip(english.helpIndex));
      await tester.pumpAndSettle();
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
      expect(
        find.bySemanticsLabel(english.helpWildCornersDiagram),
        findsNWidgets(step >= 5 ? 1 : 0),
      );
      if (step == 4) {
        await selectHelpLesson(tester, english, english.helpAimTab);
        await tester.ensureVisible(
          helpText(english.helpAimBody(english.wands)),
        );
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
          tester.widget<Text>(markerValue).data?.replaceFirst('\n', '/'),
          english.targetProgress(11, foolsStep.targets.values.single.quota),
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
          tester.widget<Text>(markerValue).data?.replaceFirst('\n', '/'),
          english.targetProgress(13, foolsStep.targets.values.single.quota),
        );
        expect(find.text(english.guideWildcard), findsOneWidget);
      }
      await dragStroke(tester, guidedRoutes[step], settle: step != 3);
      if (step == 3) {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(
          ridgeLight(),
          inExclusiveRange(0, 11 / foolsStep.targets.values.single.quota),
        );
        await tester.pumpAndSettle();
        expect(ridgeLight(), 11 / foolsStep.targets.values.single.quota);
      }
    }
    expect(helpBubble, findsNothing);
    expect(suit, findsOneWidget);
    expect(
      tester.widget<Text>(markerValue).data?.replaceFirst('\n', '/'),
      english.targetProgress(13, foolsStep.targets.values.single.quota),
    );
    expect(
      tester.widget<Text>(movesValue).data,
      english.puzzleIndex(foolsStep.limit - guidedRoutes.length),
    );
    expect(find.text(english.retry), findsNothing);
    expect(find.text('Hint'), findsNothing);
    expect(find.text('Restart'), findsNothing);

    final replay = PuzzleDeal(foolsStep);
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
    expect(tester.widget<Text>(movesValue).data, english.puzzleIndex(0));
    expect(find.text(english.movesRemaining(0)), findsOneWidget);
    await tester.tap(find.text(english.retry));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(movesValue).data,
      english.puzzleIndex(foolsStep.limit),
    );
    expect(
      tester.widget<Text>(markerValue).data?.replaceFirst('\n', '/'),
      english.targetProgress(0, foolsStep.targets.values.single.quota),
    );
    expect(find.text(english.retry), findsNothing);
    expect(startingPiece, findsOneWidget);

    await tester.tap(find.byTooltip(english.returnToPath));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(DialogAction, english.returnToPath));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('phase-001')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();
    expect(startingPiece, findsOneWidget);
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
        initialCardEdition: CardEdition.engraved,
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
            widget is PaintedIcon &&
            (widget.art == TrailArt.life || widget.art == TrailArt.spentLife),
      ),
    );
    final countdown = find.text(english.refillsIn('20:00'));
    final home = find.byTooltip(english.home);
    final help = find.byTooltip(english.howToPlay);
    Iterable<double?> sizes() =>
        tester.widgetList<PaintedIcon>(hearts).map((icon) => icon.size);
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
      expect(row.height, closeTo(24, .01));
      if (refilling) {
        final caption = tester.getRect(countdown);
        expect(caption.center.dx, closeTo(center.dx, .01));
        expect(caption.top, greaterThan(row.bottom));
        expect(row.expandToInclude(caption).center.dy, closeTo(center.dy, .01));
      } else {
        expect(row.center.dy, closeTo(center.dy, .01));
      }
    }

    expect(sizes(), List.filled(LifePool.capacity, 24));
    expect(countdown, findsNothing);
    expectCentered(refilling: false);

    lives.loseLife();
    await tester.pumpAndSettle();
    expect(sizes(), List.filled(LifePool.capacity, 24));
    expectCentered(refilling: true);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 48, bottom: 30);
    await tester.pumpAndSettle();
    expectCentered(refilling: true);

    now = now.add(const Duration(minutes: 20));
    await tester.pump(const Duration(seconds: 1));
    expect(sizes(), List.filled(LifePool.capacity, 24));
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
    final quickCatalog = fixture(
      ['WSCSOC', 'CCWCCW', 'CCLSCO', 'OCOCSC', 'CWCCWC', 'SCCOWC'],
      [
        {'cell': 'C3', 'suit': 'C', 'quota': 2, 'label': 'quayLamp'},
      ],
      moves: 1,
    );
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
        initialCardEdition: CardEdition.engraved,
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
    await dragStroke(tester, 'A1 B1', size: quickCatalog.puzzles.single.size);
    expect(saved, isNull);
    await tester.tap(find.byTooltip(english.returnToPath));
    await tester.pumpAndSettle();
    expect(find.text(english.leavePuzzleWarning), findsOneWidget);
    expect(paintedIcon(TrailArt.life), findsNWidgets(5));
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
    expect(paintedIcon(TrailArt.life), findsNWidgets(4));
    expect(paintedIcon(TrailArt.spentLife), findsOneWidget);

    now = now.add(const Duration(minutes: 2));
    await tester.pump(const Duration(seconds: 1));
    await enterDeal();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(english.leavePuzzleWarning), findsOneWidget);
    expect(paintedIcon(TrailArt.spentLife), findsOneWidget);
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
      await dragStroke(tester, 'A2 B2', size: quickCatalog.puzzles.single.size);
      expect(paintedIcon(TrailArt.spentLife), findsNWidgets(5 - remaining));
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
    expect(find.byType(DialogCloseButton), findsNothing);
    expect(find.byType(DialogPanel), findsOneWidget);
    expect(
      find.widgetWithText(DialogAction, english.returnToPath),
      findsOneWidget,
    );
    await tester.tap(find.text(english.returnToPath));
    await tester.pumpAndSettle();
    expect(find.text(english.leavePuzzleWarning), findsNothing);
    expect(saves, 5);
    expect(paintedIcon(TrailArt.spentLife), findsNWidgets(5));
    await tester.tap(phase);
    await tester.pumpAndSettle();
    BoardUiHarness.verifyLaunch(
      tester,
      quickCatalog.puzzles.single,
      1,
      label: 'zero lives',
    );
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
    expect(paintedIcon(TrailArt.spentLife), findsNWidgets(5));
    await tester.tap(phase);
    await tester.pumpAndSettle();
    final preview = find.byKey(const Key('phase-preview'));
    Finder inPreview(Finder matching) =>
        find.descendant(of: preview, matching: matching);
    expect(inPreview(find.text(english.refillsIn('02:59'))), findsOneWidget);

    now = firstRefill;
    await tester.pump(const Duration(minutes: 3));
    expect(inPreview(paintedIcon(TrailArt.life)), findsOneWidget);
    expect(inPreview(paintedIcon(TrailArt.spentLife)), findsNWidgets(4));
    expect(inPreview(find.text(english.refillsIn('02:00'))), findsOneWidget);
    now = firstRefill.add(const Duration(minutes: 2));
    await tester.pump(const Duration(minutes: 2));
    expect(inPreview(paintedIcon(TrailArt.life)), findsNWidgets(2));
    expect(inPreview(paintedIcon(TrailArt.spentLife)), findsNWidgets(3));
    expect(inPreview(find.text(english.refillsIn('00:01'))), findsOneWidget);
    final indicator = inPreview(find.byType(LivesIndicator));
    await tester.ensureVisible(indicator);
    await tester.tap(indicator);
    await tester.pumpAndSettle();
    final dialog = find.ancestor(
      of: find.text(english.lives),
      matching: find.byType(PaperDialog),
    );
    expect(
      find.descendant(of: dialog, matching: paintedIcon(TrailArt.spentLife)),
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
      find.descendant(of: dialog, matching: paintedIcon(TrailArt.life)),
      findsNWidgets(3),
    );
    await tester.tap(
      find.descendant(of: dialog, matching: find.byTooltip(english.close)),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(play);
    await tester.tap(play);
    await tester.pumpAndSettle();
    await dragStroke(tester, 'A3 B3', size: quickCatalog.puzzles.single.size);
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
    expect(paintedIcon(TrailArt.life), findsNWidgets(5));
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
