import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui'
    show ImageByteFormat, ImageDescriptor, PictureRecorder, SemanticsAction;

import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        Divider,
        FilledButton,
        GlobalMaterialLocalizations,
        IconButton,
        Icons,
        ListTile,
        MaterialApp,
        MaterialLocalizations,
        Slider,
        SwitchListTile,
        TabBarView;
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/campaign/fool_journey.dart';
import 'package:tarot_squared/campaign/phase_preview.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/chapter_painting.dart';
import 'package:tarot_squared/fool/chapter_panorama.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/fool_fragments.dart';
import 'package:tarot_squared/fool/painted_puzzle_scene.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/puzzle_presentation.dart';
import 'package:tarot_squared/fool/stroke.dart';
import 'package:tarot_squared/home_title.dart';
import 'package:tarot_squared/tarot_card_face.dart';
import 'package:tarot_squared/illustrated_chrome.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';
import 'package:tarot_squared/lives_indicator.dart';
import 'package:tarot_squared/main.dart';

import 'board_ui_harness.dart';
import 'companion_replays.dart';
import 'element_replays.dart';
import 'element_touch_replay.dart'
    show cardAwardDialog, continueFromFool, expectNoReserveNotice;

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

Future<void> dragStroke(
  WidgetTester tester,
  String route, {
  bool settle = true,
  BoardSize size = const BoardSize(6, 6),
}) async {
  final board = tester.getRect(find.byKey(const Key('element-board')));
  final pitch = board.width / size.columns;
  final points = route
      .split(' ')
      .map(size.parseCell)
      .map(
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

class _ClosingAward extends Fake implements math.Random {
  _ClosingAward(this.card);

  final ElementTile card;
  bool pending = false;
  bool drawing = false;

  @override
  int nextInt(int max) {
    if (drawing) {
      drawing = false;
      expect(max, ArcanaReserve.cards.length);
      return ArcanaReserve.cards.indexOf(card);
    }
    if (!pending) return max - 1;
    drawing = true;
    pending = false;
    return 0;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork artwork;
  late String catalogSource;
  late PuzzleCatalog catalog;

  testWidgets(
    'the win counter announces the final value throughout the count',
    (tester) async {
      Future<void> show(bool reduced) => tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: ResultStars(3, points: 10, key: ValueKey(reduced)),
          ),
        ),
      );
      int count() => int.parse(
        tester.widget<Text>(find.byKey(const Key('result-score'))).data!,
      );
      await show(false);
      expect(find.text(english.resultScore), findsNothing);
      expect(count(), 0);
      await tester.pump(const Duration(milliseconds: 300));
      expect(count(), inExclusiveRange(0, 10));
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(english.resultScore))
            .getSemanticsData()
            .value,
        '10',
      );
      await tester.pumpAndSettle();
      expect(count(), 10);
      final rules = find.descendant(
        of: find.byType(ResultStars),
        matching: find.byType(Divider),
      );
      expect(rules, findsNWidgets(2));
      expect(tester.getSize(rules.first).width, 54);
      expect(tester.getSize(rules.last).width, 54);
      await show(true);
      expect(count(), 10);
    },
  );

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
    catalogSource = await rootBundle.loadString(PuzzleCatalog.assetPath);
    catalog = PuzzleCatalog.parse(catalogSource);
  });

  test('each chapter awards ten pieces ending just before its power', () {
    final awards = catalog.puzzles.where(
      (p) =>
          p.awardsFool ||
          p.awardsMagician ||
          p.awardsPopess ||
          p.awardsEmpress ||
          p.awardsEmperor ||
          p.awardsPope ||
          p.awardsLovers ||
          p.awardsChariot ||
          p.awardsJustice ||
          p.awardsHermit ||
          p.awardsWheel ||
          p.awardsStrength,
    );
    expect(
      awards.map((p) => int.parse(p.id)),
      FragmentSeries.values.map((s) => s.reveal),
    );
    for (final series in FragmentSeries.values) {
      final chapter = catalog.puzzles[series.reveal - 1].chapterArcana;
      expect(
        catalog.puzzles.indexWhere((p) => p.chapterArcana == chapter) + 1,
        series.first,
      );
      final levels = FoolFragment.values.map(series.levelFor).toList();
      expect(
        catalog.puzzles.lastIndexWhere((p) => p.chapterArcana == chapter) + 1,
        series.reveal + 5,
      );
      expect(levels.toSet(), hasLength(10));
      expect(levels, orderedEquals(levels.toList()..sort()));
      expect(levels.first, series.first);
      expect(levels.last, series.reveal - 1);
      expect(series.earned(levels), unorderedEquals(FoolFragment.values));
      expect(
        series.earned([levels.first, levels.first, series.reveal]),
        series.earned([levels.first]),
      );
      expect(FragmentSeries.byLevel[series.reveal], isNull);
    }
    expect(FoolFragment.values.map(FragmentSeries.fool.levelFor), [
      1,
      3,
      5,
      7,
      9,
      12,
      13,
      14,
      15,
      18,
    ]);
  });

  testWidgets(
    'win rewards start on every chapter opener and show progress between pieces',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.reset);
      for (final series in FragmentSeries.values) {
        for (final level in [
          series.first,
          if (series.levelFor(FoolFragment.values[1]) > series.first + 1)
            series.first + 1,
        ]) {
          final id = level.toString().padLeft(3, '0');
          await tester.pumpWidget(
            TarotSquaredApp(
              key: ValueKey(id),
              catalog: catalog,
              artwork: artwork,
              initialLanguage: 'en',
              unlockedPuzzle: id,
            ),
          );
          await openPhase(tester, id);
          final reward = tester
              .widget<ElementPage>(find.byType(ElementPage))
              .fragmentReward!;
          expect(reward.card, series.card);
          expect(reward.earned, series.earned([series.first]));
          expect(reward.fragment, FragmentSeries.pieces[level]);
        }
      }
    },
  );

  final trumps = ObjectType.values.where(
    (type) => type.family == ObjectFamily.trump,
  );
  test('each tagged trump has exactly one reserve slot and chapter', () {
    expect(
      ArcanaReserve.cards.map((tile) => tile.type),
      unorderedEquals(trumps),
    );
    expect(
      FragmentSeries.values.map((series) => series.name),
      unorderedEquals(trumps.map((type) => type.name)),
    );
  });

  for (final (language, trump) in [
    for (final locale in AppLocalizations.supportedLocales)
      for (final type in trumps) (locale.languageCode, type),
  ]) {
    testWidgets(
      'The Mooring shows the earned Fool and silently credits $trump ($language)',
      (tester) async {
        final closingAward = ArcanaReserve.cards.singleWhere(
          (tile) => tile.type == trump,
        );
        final words = lookupAppLocalizations(Locale(language));
        if (language == 'pt') {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        final data = jsonDecode(catalogSource) as Map;
        final mooring = (data['puzzles'] as List).singleWhere(
          (p) => p['id'] == ArcanaReserve.debut,
        ) as Map;
        mooring
          ..remove('scrolls')
          ..remove('tuning')
          ..remove('saltStock')
          ..['goals'] = {'W': 3};
        final focused = PuzzleCatalog.parse(jsonEncode(data));
        List<String>? saved;
        final roll = _ClosingAward(closingAward);
        final reserve = ArcanaReserve(
          random: roll,
          save: (balance) async {
            saved = balance;
          },
        );
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: focused,
            artwork: artwork,
            initialLanguage: language,
            unlockedPuzzle: focused.puzzles.last.id,
            reserve: reserve,
          ),
        );
        await openPhase(tester, '020', strings: words);
        final puzzle = focused.puzzles.firstWhere((p) => p.id == '020');
        final page = tester.widget<ElementPage>(find.byType(ElementPage));
        expect(page.earnedArcana, ArcanaReserve.cards);
        final traces = puzzle.elements.suggestions;
        for (final (i, trace) in traces.indexed) {
          roll.pending = i == traces.length - 1;
          await dragStroke(
            tester,
            trace.map(puzzle.size.cellLabel).join(' '),
            size: puzzle.size,
          );
        }
        final reward = find.byKey(const Key('fragment-reward-box'));
        final card = find.descendant(
          of: reward,
          matching: find.byType(DisplayCardFace),
        );
        expect(tester.widget<DisplayCardFace>(card).card, DisplayCard.fool);
        expect(find.text(words.journeyEarned), findsOneWidget);
        expect(find.text(words.journeyKeepPlaying), findsNothing);
        await reserve.pendingSave;
        expect(roll.pending, isFalse);
        expect(ArcanaReserve(saved: saved).count(closingAward), 1);
        expectNoReserveNotice(words);
      },
    );
  }
  testWidgets('later levels show the earned card for their own chapter', (
    tester,
  ) async {
    for (final series in FragmentSeries.values) {
      final level = series.reveal + 1;
      final id = level.toString().padLeft(3, '0');
      await tester.pumpWidget(
        TarotSquaredApp(
          key: ValueKey(id),
          catalog: catalog,
          artwork: artwork,
          initialLanguage: 'en',
          unlockedPuzzle: (level + 1).toString().padLeft(3, '0'),
        ),
      );
      await openPhase(tester, id);
      final reward = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .fragmentReward!;
      expect(reward.complete, isTrue);
      expect(reward.card, series.card);
    }
  });

  testWidgets('the Magician opener shows a piece only on its first clear', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    for (final checkpoint in ['025', '026']) {
      await tester.pumpWidget(
        TarotSquaredApp(
          key: ValueKey(checkpoint),
          catalog: catalog,
          artwork: artwork,
          initialLanguage: 'en',
          unlockedPuzzle: checkpoint,
        ),
      );
      await openPhase(tester, '025');
      for (final trace in companionReplays['025']!.first.split(';')) {
        await dragStroke(tester, trace, size: catalog.puzzles[24].size);
      }
      expect(find.text(english.returnToPath), findsOneWidget);
      final reward = find.byKey(const Key('fragment-reward-box'));
      if (checkpoint == '025') {
        expect(find.text(english.journeyFragmentFound), findsOneWidget);
        final picture = find.descendant(
          of: reward,
          matching: find.byType(DisplayCardArt),
        );
        expect(
          tester.widget<DisplayCardArt>(picture).card,
          DisplayCard.magician,
        );
      } else {
        expect(reward, findsNothing);
      }
    }
  });

  for (final series in FragmentSeries.values.skip(1)) {
    testWidgets(
      'saved clears reveal the right pieces for ${series.card.name}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 800);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: catalog,
            artwork: artwork,
            initialLanguage: 'en',
            unlockedPuzzle: series
                .levelFor(FoolFragment.values[6])
                .toString()
                .padLeft(3, '0'),
          ),
        );
        await tester.tap(find.text(english.play));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('view-fool-journey')));
        await tester.pumpAndSettle();
        expect(find.text(english.foolFragments(6, 10)), findsOneWidget);
        expect(
          tester.widget<DisplayCardArt>(find.byType(DisplayCardArt)).card,
          series.card,
        );
      },
    );
  }

  test(
    'bundles the chapter characters and both panoramas for every level',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      expect(
        manifest.listAssets(),
        containsAll({
          for (final chapter in ChapterPainting.values) chapter.pathAsset,
          Art.walkingFool.path,
          Art.walkingMagician.path,
          Art.walkingPopess.path,
          Art.walkingEmpress.path,
          Art.walkingEmperor.path,
          Art.walkingPope.path,
          Art.walkingLovers.path,
        }),
      );
      expect(
        catalog.puzzles.map((puzzle) => puzzle.scene).toSet(),
        hasLength(catalog.puzzles.length),
      );
      expect(catalog.puzzles.length, 260);
      final assets = manifest.listAssets().toSet();
      for (final puzzle in catalog.puzzles) {
        final scene = ChapterPanorama.forLevel(int.parse(puzzle.id));
        expect(
          assets,
          containsAll([scene.assetFor(false), scene.assetFor(true)]),
        );
      }
      expect(catalog.unlockedIndex('cleared:024'), 24);
    },
  );

  test('bundles exactly the current game artwork', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final expected = {
      for (final sprite in Art.values)
        if (sprite.path.startsWith('assets/art/')) sprite.path,
      for (final icon in DisplayCard.values) AppAssets.board(icon),
      for (final tile in const [
        ElementTile.salt,
        ElementTile.semi,
        ElementTile.crystal,
        ElementTile.sulfur,
        ElementTile.mercury,
        ElementTile.copperOre,
        ElementTile.moltenCopper,
        ElementTile.copperIngot,
        ElementTile.gold,
        ElementTile.nugget,
        ElementTile.lead,
        ElementTile.tin,
        ElementTile.silver,
        ElementTile.antimony,
        ElementTile.zinc,
        ElementTile.elastic,
        ElementTile.phosphorus,
        ElementTile.phosphorusRed,
        ElementTile.phosphorusViolet,
        ElementTile.phosphorusBlack,
        ElementTile.wild,
        ElementTile.shield,
        ElementTile.mirror,
        ElementTile.cogwheel,
        ElementTile.bell,
        ElementTile.gilding,
        ElementTile.kindled,
        ElementTile.flower,
        ElementTile.scroll,
        ElementTile.shutter,
        ElementTile.canal,
        ElementTile.popessColumn,
      ])
        AppAssets.board(tile),
      for (final landscape in StoryLandscape.values)
        'assets/art/${landscape.asset}.webp',
      for (final chapter in ChapterPainting.values) chapter.pathAsset,
      for (final scene in ChapterPanorama.values) ...[
        scene.assetFor(false),
        scene.assetFor(true),
      ],
      'assets/art/home-title.svg',
      'assets/art/board-readout-ink.webp',
      'assets/art/bridge-crossing.webp',
      'assets/art/foundry-bells.webp',
      'assets/art/orchard-lamp.webp',
      'assets/art/orchard-road.webp',
      'assets/art/trail-cards.webp',
      'assets/art/trail-help.webp',
      'assets/art/trail-seal-current.webp',
      'assets/art/trail-seal-locked.webp',
      'assets/art/trail-seal-open.webp',
    };
    final paths = manifest.listAssets().where(
      (p) => p.startsWith('assets/art/'),
    );
    expect(paths, unorderedEquals(expected));
  });

  test('bundles only the complete engraved deck', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final available = manifest.listAssets().toSet();
    const edition = CardEdition.engraved;
    const file = 'assets/decks/engraved/manifest.json';
    final document =
        jsonDecode(await rootBundle.loadString(file)) as Map<String, dynamic>;
    final cards = document['cards'] as List<dynamic>;
    final artwork = [
      for (final card in cards)
        Uri.parse(file).resolve(card['artwork'] as String).path,
    ];
    expect(artwork.toSet(), hasLength(78));
    expect(
      available.where((path) => path.startsWith('assets/decks/')),
      unorderedEquals([file, ...artwork]),
    );
    expect(artwork.take(22), DisplayCard.values.map(edition.majorArt));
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
      Finder heading(String text) => find.descendant(
        of: find.byType(DialogHeading).last,
        matching: find.text(text),
      );
      expect(heading(strings.appTitle), findsOneWidget);
      expect(find.byType(DialogDeck), findsNWidgets(2));
      expect(
        find.text(strings.aboutVersion('$appBuildName ($appBuildNumber)')),
        findsOneWidget,
      );
      await tester.tap(find.text(material.viewLicensesButtonLabel));
      await tester.pumpAndSettle();
      expect(heading(material.licensesPageTitle), findsOneWidget);
      final package = find.text('tarot_license_test');
      await tester.scrollUntilVisible(
        package,
        150,
        scrollable: find.descendant(
          of: find.byType(PaperDialog).last,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(package);
      await tester.pumpAndSettle();
      expect(heading('tarot_license_test'), findsOneWidget);
      expect(find.byType(DialogDeck), findsNWidgets(4));
      expect(heading(material.licensesPackageDetailText(2)), findsOneWidget);
      expect(find.text('First license notice.'), findsOneWidget);
      expect(find.text('Second license notice.'), findsOneWidget);
      await tester.tap(find.byTooltip(strings.close).last);
      await tester.pumpAndSettle();
      expect(heading(material.licensesPageTitle), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(heading(strings.appTitle), findsOneWidget);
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
          catalog: catalog,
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
      expect(
        find.descendant(
          of: find.byType(DialogHeading),
          matching: paintedIcon(TrailArt.settings),
        ),
        findsOneWidget,
      );
      expect(styleOf(english.slowMode).fontFamily, control.fontFamily);
      expect(find.text(english.slowModeDescription), findsOneWidget);
      await tester.tap(find.text(english.settingsDisplay));
      await tester.pumpAndSettle();
      expect(styleOf(english.language).fontFamily, title.fontFamily);
      expect(find.text("Deck type"), findsNothing);
      expect(find.text("Card theme"), findsNothing);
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
    expect(find.text("Choose your deck"), findsNothing);
  });

  testWidgets('centers the Fool and fixes plaque widths', (tester) async {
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
    for (final puzzle in catalog.puzzles.take(24)) {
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
      if (puzzle.awardsFool) await continueFromFool(tester);
      final world = tester.widget<GameplayPainting>(
        find.byType(GameplayPainting),
      );
      for (final viewport in viewports) {
        tester.view.physicalSize = viewport.size;
        tester.view.padding = FakeViewPadding(
          top: viewport.top,
          bottom: viewport.bottom,
        );
        await tester.pumpAndSettle();
        final title = tester.getRect(find.byKey(world.headerAnchor));
        final expectedWidth = titleWidths.putIfAbsent(
          viewport.size,
          () => title.width,
        );
        expect(title.width, closeTo(expectedWidth, .01), reason: puzzle.id);
        BoardUiHarness.verifyScene(
          tester,
          puzzle,
          find.byKey(const Key('element-board')),
          puzzle.id,
        );
      }
    }
  });

  testWidgets('level medallions adapt to short screens with side insets', (
    tester,
  ) async {
    final campaign = catalog;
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
      (Size(669, 951), FakeViewPadding(top: 24, bottom: 24)),
      (Size(951, 669), FakeViewPadding(top: 24, bottom: 24)),
      (Size(818, 818), FakeViewPadding(top: 24, bottom: 20)),
      (Size(674, 720), FakeViewPadding(right: 36, top: 24, bottom: 24)),
      (Size(720, 674), FakeViewPadding(right: 36, top: 24, bottom: 24)),
      (Size(834, 1194), FakeViewPadding(top: 24, bottom: 20)),
      (Size(1194, 834), FakeViewPadding(top: 24, bottom: 20)),
      (Size(1366, 1024), FakeViewPadding(top: 24, bottom: 20)),
    ];
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final doubleDigitHeights = <(Size, FakeViewPadding), double>{};
    for (final id in ['009', '010', '011', '088', '099', '100', '101', '160']) {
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
        expect(
          medallion.size.aspectRatio,
          closeTo(CampaignStyle.medallionAspectRatio, .001),
          reason: reason,
        );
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
        final panel = find.byKey(const Key('puzzle-header-rail'));
        final rail = tester.getRect(panel);
        final stage = tester.getRect(
          find.byKey(tester.widget<GameplayPainting>(scene).artAnchor),
        );
        final split = stage.right <= tray.left;
        final center = split ? stage.center.dx : tray.center.dx;
        expect(rail.center.dx, closeTo(center, .01), reason: reason);
        final inline =
            media.size.shortestSide < 600 &&
            media.size.height < 720 &&
            media.padding.horizontal > 0;
        final scale = frame.height / media.size.height;
        if (inline) {
          expect(medallion.height, closeTo(42 * scale, .01), reason: reason);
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
          final decoration =
              tester.widget<Container>(panel).decoration! as BoxDecoration;
          final insideLeft =
              rail.left + (decoration.border! as Border).left.width;
          expect(
            mapIcon.left - insideLeft,
            closeTo(medallion.left - mapIcon.right, .01),
            reason: reason,
          );
          expect(
            mapIcon.center.dy,
            closeTo(rail.center.dy, .01),
            reason: reason,
          );
          expect(map.contains(mapIcon.topLeft), isTrue, reason: reason);
          expect(map.contains(mapIcon.bottomRight), isTrue, reason: reason);
          expect(map.width, closeTo(48, .01), reason: reason);
          final settingsButton = find.byTooltip(english.settings);
          final settings = tester.getRect(settingsButton);
          final gear = tester.getCenter(
            find.descendant(
              of: settingsButton,
              matching: find.byType(PaintedIcon),
            ),
          );
          final help = tester.getCenter(
            find.descendant(
              of: find.byTooltip(english.howToPlay),
              matching: find.byType(PaintedIcon),
            ),
          );
          final gap = gear.dx - 14.5 - plaque.right;
          expect(gap, closeTo(14, .01), reason: reason);
          expect(
            help.dx - 12.5 - (gear.dx + 14.5),
            closeTo(gap, .01),
            reason: reason,
          );
          expect(
            rail.right - 1 - (help.dx + 12.5),
            closeTo(gap, .01),
            reason: reason,
          );
          expect(plaque.right, closeTo(settings.left, .01), reason: reason);
          expect(
            plaque.left,
            closeTo(map.right + medallion.width - 15, .01),
            reason: reason,
          );
          expect(
            map.right,
            lessThanOrEqualTo(medallion.left + .01),
            reason: reason,
          );
          expect(
            medallion.center.dy,
            closeTo(plaque.center.dy, .01),
            reason: reason,
          );
        } else {
          final compact = media.size.height < 720;
          final height = compact ? 46 : 50;
          final gear = tester.getRect(
            find.descendant(
              of: find.byTooltip(english.settings),
              matching: find.byType(PaintedIcon),
            ),
          );
          final header = tester.getRect(find.byKey(const Key('puzzle-header')));
          expect(
            header.right - gear.right,
            closeTo(8 * scale, .01),
            reason: reason,
          );
          expect(
            gear.top - header.top,
            closeTo((compact ? 11 : 16) * scale, .01),
            reason: reason,
          );
          expect(gear.bottom, lessThan(rail.top), reason: reason);
          expect(
            medallion.height,
            closeTo(height * scale, .01),
            reason: reason,
          );
          expect(plaque.center.dx, closeTo(center, .01), reason: reason);
          expect(
            medallion.center.dx,
            closeTo(plaque.center.dx, .01),
            reason: reason,
          );
          expect(medallion.center.dy, lessThan(plaque.top), reason: reason);
          expect(
            medallion.bottom - plaque.top,
            closeTo(18 * scale, .01),
            reason: reason,
          );
          expect(medallion.bottom, lessThan(title.top), reason: reason);
        }
        expect(
          number.width,
          lessThanOrEqualTo(medallion.width * .6 + .01),
          reason: reason,
        );
        expect(
          number.height,
          lessThanOrEqualTo(medallion.height * .64 + .01),
          reason: reason,
        );
        expect(
          number.center.dx,
          closeTo(medallion.center.dx, .01),
          reason: reason,
        );
        expect(
          number.center.dy,
          closeTo(medallion.center.dy, .01),
          reason: reason,
        );
        if (phase == 10) doubleDigitHeights[(size, padding)] = number.height;
        if (phase > 10) {
          expect(
            number.height,
            closeTo(doubleDigitHeights[(size, padding)]!, .1),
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
  }, variant: TargetPlatformVariant.mobile());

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

        if (phase == '019') await continueFromFool(tester);
        final world = tester.widget<GameplayPainting>(
          find.byType(GameplayPainting),
        );
        final anchor = find.byKey(world.artAnchor);
        final tray = find.byKey(const Key('puzzle-board-tray'));
        for (final viewport in [const Size(320, 580), const Size(360, 640)]) {
          tester.view.physicalSize = viewport;
          await tester.pumpAndSettle();
          final stageBounds = tester.getRect(anchor);
          final trayBounds = tester.getRect(tray);
          expect(stageBounds.isEmpty, isFalse);
          expect(stageBounds.bottom, lessThan(trayBounds.top));
          final puzzle = catalog.puzzles.firstWhere((p) => p.id == phase);
          final words = puzzleWords(english, puzzle.textKey);
          BoardUiHarness.verifyScene(
            tester,
            puzzle,
            find.byKey(const Key('element-board')),
            phase,
          );
          final plaque = tester.getRect(
            find.widgetWithText(StoryPlaque, words.title),
          );
          final back = tester.getRect(find.byTooltip(english.returnToPath));
          final help = tester.getRect(find.byTooltip(english.howToPlay));
          expect(back.right, closeTo(plaque.left, .01));
          expect(help.left, closeTo(plaque.right, .01));
          expect(trayBounds.bottom, lessThan(viewport.height));
        }
      },
    );
  }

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
            catalog: catalog,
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
        expect(settings.bottom, closeTo(plaqueTop - 2, .01));
        final gear = tester.getRect(paintedIcon(TrailArt.settings));
        expect(gear.right, closeTo(title.right - 1.5, .01));
        final crest = tester.getRect(find.byType(ChapterMedallion));
        expect(find.byTooltip(english.deck), findsNothing);
        expect(find.text(english.deck), findsNothing);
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
          catalog: catalog,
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
      inside(find.byTooltip(english.deck));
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
      centered(find.byKey(const Key('puzzle-header-rail')));
      inside(find.byType(StoryPlaque));
      inside(find.byTooltip(english.howToPlay));
      inside(find.byTooltip(english.returnToPath));
      expect(tester.takeException(), isNull);
    }
  });

  for (final strings in [english, portuguese, spanish]) {
    testWidgets(
      'each award pairs the board piece with its power in ${strings.localeName}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const host = Key('award-host');
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(strings.localeName),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SizedBox(key: host),
          ),
        );
        await tester.pumpAndSettle();
        final labels = [
          strings.foolNewBeginnings,
          strings.elementTransmute,
          strings.popessSweep,
          strings.orchardGrow,
          strings.emperorOrder,
          strings.foundryRite,
          strings.loversAttraction,
          strings.chariotAdvance,
          strings.justiceEqualize,
          strings.hermitSolitude,
          strings.revolution,
          strings.whirlwind,
        ];
        for (final series in FragmentSeries.values) {
          tester.view.physicalSize = const Size(360, 800);
          final award = showCardAward(tester.element(find.byKey(host)), series);
          await tester.pumpAndSettle();
          expect(cardAwardDialog(series), findsOneWidget);
          final face = find.byType(TarotCardFace);
          final symbol = find.byType(ArcanaSymbol);
          final label = find.text(labels[series.index]);
          expect(tester.widget<ArcanaSymbol>(symbol).card, series.card);
          expect(
            tester.widget<TarotCardFace>(face).title,
            series.card.title(strings),
          );
          expect(label.hitTestable(), findsOneWidget);
          expect(
            tester.getBottomLeft(face).dy,
            lessThan(tester.getTopLeft(label).dy),
          );
          if (series == FragmentSeries.justice) {
            expect(find.text(strings.justiceEqualizeRule), findsOneWidget);
          }
          tester.view.physicalSize = const Size(740, 360);
          await tester.pumpAndSettle();
          expect(
            tester.getTopRight(face).dx,
            lessThan(tester.getTopLeft(symbol).dx),
          );
          expect(label.hitTestable(), findsOneWidget);
          await tester.tap(
            series == FragmentSeries.fool
                ? find.text(strings.continueFromTheme)
                : find.byTooltip(strings.close),
          );
          await tester.pumpAndSettle();
          await award;
        }
      },
    );
  }

  testWidgets(
    'Deck lists earned cards while the Path follows the visible chapter',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: artwork,
          initialLanguage: 'en',
          unlockedPuzzle: catalog.puzzles.last.id,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(english.play));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(english.deck));
      await tester.pumpAndSettle();
      expect(find.text(english.trumpAlbum), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DialogPanel),
          matching: paintedIcon(TrailArt.deck),
        ),
        findsOneWidget,
      );
      final faces = find.byType(DisplayCardFace);
      expect(
        tester.widgetList<DisplayCardFace>(faces).map((face) => face.card),
        FragmentSeries.values.map((series) => series.card),
      );
      expect(
        tester
            .widgetList<ArcanaSymbol>(find.byType(ArcanaSymbol))
            .map((icon) => icon.card),
        FragmentSeries.values.map((series) => series.card),
      );
      expect(find.text(english.justiceEqualizeRule), findsOneWidget);
      expect(find.text(english.whirlwindRule), findsOneWidget);
      await tester.ensureVisible(faces.last);
      await tester.pumpAndSettle();
      expect(faces.last.hitTestable(), findsOneWidget);
      expect(find.text(english.trumpAlbum).hitTestable(), findsOneWidget);
      await tester.tap(find.byTooltip(english.close));
      await tester.pumpAndSettle();
      final scroll = tester
          .widget<SingleChildScrollView>(
            find.byWidgetPredicate(
              (w) => w is SingleChildScrollView && w.reverse,
            ),
          )
          .controller!;
      for (final series in FragmentSeries.values.reversed) {
        scroll.jumpTo(
          scroll.position.maxScrollExtent *
              (series.reveal - 1) /
              (catalog.puzzles.length - 1),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('view-fool-journey')));
        await tester.pumpAndSettle();
        expect(find.text(english.trumpAlbum), findsNothing);
        expect(faces, findsOneWidget);
        expect(tester.widget<DisplayCardFace>(faces).card, series.card);
        expect(
          tester.widget<ArcanaSymbol>(find.byType(ArcanaSymbol)).card,
          series.card,
        );
        await tester.tap(find.byTooltip(english.close));
        await tester.pumpAndSettle();
      }
    },
  );

  for (final strings in [english, portuguese, spanish]) {
    testWidgets(
      'unearned chapter cards show their own puzzle in ${strings.localeName}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 800);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: catalog,
            artwork: artwork,
            initialLanguage: strings.localeName,
            unlockedPuzzle: '006',
          ),
        );
        await tester.tap(find.text(strings.play));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(strings.deck));
        await tester.pumpAndSettle();
        expect(find.text(strings.trumpAlbum), findsOneWidget);
        expect(
          find.text(strings.emptyDeck(FragmentSeries.fool.reveal)),
          findsOneWidget,
        );
        expect(find.byType(DisplayCardFace), findsNothing);
        await tester.tap(find.byTooltip(strings.close));
        await tester.pumpAndSettle();
        final scroll = tester
            .widget<SingleChildScrollView>(
              find.byWidgetPredicate(
                (w) => w is SingleChildScrollView && w.reverse,
              ),
            )
            .controller!;
        final spacing = scroll.offset / 5;
        final button = find.byKey(const Key('view-fool-journey'));
        for (final (level, card, subtitle) in [
          (46, DisplayCard.magician, strings.winterCity),
          (66, DisplayCard.popess, strings.archiveChapter),
          (91, DisplayCard.empress, strings.orchardChapter),
          (111, DisplayCard.emperor, strings.bridgeChapter),
          (131, DisplayCard.pope, strings.foundryChapter),
          (151, DisplayCard.lovers, strings.loversChapter),
          (171, DisplayCard.chariot, strings.chariotChapter),
          (191, DisplayCard.justice, strings.justiceChapter),
          (211, DisplayCard.hermit, strings.hermitChapter),
          (231, DisplayCard.wheelOfFortune, strings.wheelChapter),
          (251, DisplayCard.strength, strings.strengthChapter),
        ]) {
          scroll.jumpTo((level - 1) * spacing);
          await tester.pumpAndSettle();
          expect(find.text(subtitle), findsOneWidget);
          await tester.tap(button);
          await tester.pumpAndSettle();
          final face = tester.widget<TarotCardFace>(find.byType(TarotCardFace));
          expect(
            tester.getSize(find.byType(TarotCardFace)).width,
            greaterThan(172),
          );
          final cards = find.descendant(
            of: find.byType(DialogDeck),
            matching: find.byType(RotationTransition),
          );
          expect(cards, findsNWidgets(2));
          for (final back in [cards.first, cards.last]) {
            expect(tester.getTopLeft(back).dx, greaterThanOrEqualTo(0));
            expect(tester.getTopRight(back).dx, lessThanOrEqualTo(360));
          }
          expect(face.title, card.title(strings));
          expect(face.numeral, card.numeral);
          expect(
            tester.widget<DisplayCardArt>(find.byType(DisplayCardArt)).card,
            card,
          );
          expect(find.text(strings.foolFragments(0, 10)), findsOneWidget);
          expect(find.byType(ArcanaSymbol), findsNothing);
          await tester.tap(find.byTooltip(strings.close));
          await tester.pumpAndSettle();
        }
        scroll.jumpTo(0);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.text(strings.foolFragments(3, 10)), findsOneWidget);
      },
    );
  }

  testWidgets('large Path titles stay aligned with the trail across rotation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
      expect(find.byTooltip(english.deck).hitTestable(), findsOneWidget);
      expect(
        tester.getCenter(paintedIcon(TrailArt.arcana)).dy,
        closeTo(tester.getCenter(find.text(english.foolChapter)).dy, .01),
      );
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
          catalog: catalog,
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
      final settings = find.byTooltip(english.settings);
      expect(tester.getSize(settings), const Size.square(48));
      expect(
        tester
            .widget<IconButton>(
              find.ancestor(
                of: paintedIcon(TrailArt.settings),
                matching: find.byType(IconButton),
              ),
            )
            .icon,
        isA<PaintedIcon>(),
      );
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
      expect(find.byType(FoolSprite), findsOneWidget);
      final title = tester.getRect(find.byKey(const Key('view-fool-journey')));
      final lives = tester.getRect(find.byType(LivesIndicator));
      expect(title.center.dx, closeTo(195, .01));
      expect(lives.center.dx, closeTo(title.center.dx, .01));
      expect(title.bottom, lessThan(lives.top));
      for (final art in [
        TrailArt.home,
        TrailArt.settings,
        TrailArt.deck,
        TrailArt.help,
      ]) {
        final icon = tester.getRect(paintedIcon(art));
        expect(icon.size, const Size.square(34));
        expect(icon.center.dy, closeTo(lives.center.dy, .01));
        expect(icon.overlaps(lives), isFalse);
      }
      for (final art in [
        TrailArt.home,
        TrailArt.help,
        TrailArt.deck,
        TrailArt.arcana,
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
    ('161', Art.walkingChariot),
    ('181', Art.walkingJustice),
    ('201', Art.walkingHermit),
    ('221', Art.walkingWheel),
    ('241', Art.walkingStrength),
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
            catalog: catalog,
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
              matching: find.text(english.bridge103Title),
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

  for (final (tier, strings) in [
    (PuzzleDifficulty.normal, english),
    (PuzzleDifficulty.hard, portuguese),
    (PuzzleDifficulty.superHard, spanish),
  ]) {
    testWidgets('level badges preserve ${tier.name} from Path to play', (
      tester,
    ) async {
      final puzzle = catalog.puzzles.firstWhere((p) => p.difficulty == tier);
      final number = catalog.puzzles.indexOf(puzzle) + 1;
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: artwork,
          initialLanguage: strings.localeName,
          unlockedPuzzle: puzzle.id,
        ),
      );
      void checkBadge(String key) {
        final badge = find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(ChapterMedallion),
        );
        expect(tester.widget<ChapterMedallion>(badge).difficulty, tier);
      }

      await tester.tap(find.text(strings.play));
      await tester.pumpAndSettle();
      final phase = find.byKey(Key('phase-${puzzle.id}'));
      await tester.ensureVisible(phase);
      await tester.pumpAndSettle();
      checkBadge('phase-medallion-${puzzle.id}');
      if (tier != PuzzleDifficulty.normal) {
        expect(
          tester.getSemantics(phase).label,
          contains(difficultyName(strings, tier)),
        );
      }
      await tester.tap(phase);
      await tester.pumpAndSettle();
      checkBadge('phase-heading');
      final label = tier == PuzzleDifficulty.normal
          ? strings.puzzleNumber(number)
          : strings.labelWithDetail(
              strings.puzzleNumber(number),
              difficultyName(strings, tier),
            );
      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(label))),
        findsOneWidget,
      );
      await tester.tap(find.text(strings.play));
      await tester.pumpAndSettle();
      checkBadge('puzzle-phase-number');
      expect(find.bySemanticsLabel(label), findsOneWidget);
    });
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
        expect(text.center.dy, closeTo(pin.center.dy, .01));
        expect(paintedIcon(TrailArt.lock), findsNothing);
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
    final homeButton = find.byTooltip(english.home);
    final help = find.byTooltip(english.howToPlay);
    final settings = tester.getRect(find.byTooltip(english.settings));
    expect(settings.left, tester.getRect(homeButton).right);
    final deck = tester.getRect(find.byTooltip(english.deck).hitTestable());
    expect(deck.size, const Size.square(48));
    expect(settings.right, lessThan(deck.left));
    expect(deck.right, tester.getRect(help).left);
    final hearts = paintedIcon(TrailArt.life);
    expect(hearts, findsNWidgets(LifePool.capacity));
    final heartRow = tester
        .getRect(hearts.first)
        .expandToInclude(tester.getRect(hearts.last));
    final navigation = tester
        .getRect(homeButton)
        .expandToInclude(tester.getRect(help));
    expect(heartRow.center.dx, closeTo(navigation.center.dx, .01));
    expect(heartRow.center.dy, closeTo(navigation.center.dy, .01));
    expect(heartRow.left, greaterThanOrEqualTo(settings.right));
    expect(heartRow.right, lessThanOrEqualTo(deck.left));
    await tester.tap(help);
    await tester.pumpAndSettle();
    expect(find.text(english.elementTrace), findsOneWidget);
    expect(find.text("Shapes"), findsNothing);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    final chapter = find.widgetWithText(StoryPlaque, english.foolChapter);
    expect(chapter, findsOneWidget);
    final fragments = find.descendant(
      of: find.byTooltip(english.openFoolCard),
      matching: paintedIcon(TrailArt.arcana),
    );
    expect(fragments.hitTestable(), findsOneWidget);
    expect(
      tester.getCenter(fragments).dy,
      closeTo(tester.getCenter(find.text(english.foolChapter)).dy, .01),
    );
    expect(tester.getRect(fragments).height, 34);
    final subtitle = find.text(english.foolPrologueSubtitle);
    expect(tester.widget<Text>(subtitle).style!.fontSize, 18);
    expect(
      tester.getTopLeft(subtitle).dy,
      greaterThan(tester.getBottomLeft(fragments).dy),
    );
    final plaqueBounds = tester.getRect(chapter);
    expect(plaqueBounds.left, closeTo(navigation.left, .01));
    expect(plaqueBounds.right, closeTo(navigation.right, .01));
    expect(plaqueBounds.bottom, lessThan(navigation.top));
    final trail = find.byKey(const Key('campaign-trail'));
    final trailBounds = tester.getRect(trail);
    final join = navigation.bottomCenter + const Offset(0, 5);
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
    expect(find.byKey(const Key('arcana-fragment-target')), findsOneWidget);
    expect(find.text(english.foolFragments(0, 10)), findsOneWidget);
    final panel = tester.getRect(find.byType(DialogPanel));
    expect(panel.width, greaterThan(218));
    expect(panel.height, lessThanOrEqualTo(740 * .7));
    expect(find.byType(DialogDeck), findsOneWidget);
    final count = tester.getCenter(find.text(english.foolFragments(0, 10)));
    final journeyTitle = find.descendant(
      of: find.byType(DialogPanel),
      matching: find.text(english.foolChapter),
    );
    final target = tester.getRect(
      find.byKey(const Key('arcana-fragment-target')),
    );
    expect(tester.getBottomLeft(journeyTitle).dy, lessThan(target.top));
    expect(count.dy, greaterThan(target.bottom));
    expect(target.width, closeTo(panel.width - 46, .01));
    final journeyPlaque = find.ancestor(
      of: journeyTitle,
      matching: find.byType(DialogHeading),
    );
    final journeyClose = tester.getRect(find.byType(DialogCloseButton));
    expect(tester.getTopLeft(journeyPlaque).dx, target.left);
    expect(journeyClose.right, target.right);
    expect(journeyClose.size, const Size.square(48));
    final readout = find.ancestor(
      of: find.text(english.foolFragments(0, 10)),
      matching: find.byType(StoryReadout),
    );
    expect(tester.getTopLeft(readout).dy - target.bottom, 14);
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
              elementGoalName(
                english,
                catalog.puzzles[1].elements.goals.keys.single,
              ),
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
      final plaque = find.descendant(
        of: find.byKey(Key('phase-$id')),
        matching: find.byType(BoardReadout),
      );
      final label = find.descendant(of: marker, matching: find.text(number));
      expect(
        tester.widget<Text>(label).style?.fontSize,
        CampaignStyle.phaseNumberSize,
      );
      expect(
        find.descendant(of: plaque, matching: paintedIcon(TrailArt.lock)),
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
      tester.element(
        find.text(elementObjective(english, catalog.puzzles.first)),
      ),
    ).style.fontFamily;
    for (final label in [
      english.moveLimit(catalog.puzzles.first.limit),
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
    expect(find.byType(ElementGoals), findsOneWidget);
    await tester.tap(find.text(english.play));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('element-board')), findsOneWidget);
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
    expect(find.byTooltip(english.deck), findsNothing);
    final backButton = tester.getRect(find.byTooltip(english.returnToPath));
    final helpButton = tester.getRect(find.byTooltip(english.howToPlay));
    expect(backButton.right, closeTo(plaque.left, .01));
    expect(helpButton.left, closeTo(plaque.right, .01));
    expect(backButton.left, closeTo(8, .01));
    expect(helpButton.right, closeTo(352, .01));
    final returnToPath = find.byTooltip(english.returnToPath);
    for (final control in [backButton, helpButton]) {
      expect(control.size, const Size.square(48));
    }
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

  testWidgets('the debug switch bypasses only campaign entry locks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final progressSaves = <String>[];
    final ratings = <String, int>{};
    final helpSaves = <List<String>>[];
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        initialLanguage: 'en',
        catalog: catalog,
        artwork: artwork,
        saveProgress: (id, stars) async {
          progressSaves.add(id);
          ratings.addAll(stars);
        },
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
    expect(find.byKey(const Key('element-board')), findsOneWidget);
    for (final trace in elementReplays['002']!['clear']!.split(';')) {
      await dragStroke(tester, trace, size: catalog.puzzles[1].size);
    }
    expect(find.text(english.journeyKeepPlaying), findsOneWidget);
    expect(find.text(english.journeyFragmentFound), findsNothing);
    expect(
      find.widgetWithText(DialogHeading, english.puzzleIndex(2)),
      findsOneWidget,
    );
    final score = tester.getRect(find.byKey(const Key('result-score')));
    final result = tester.getRect(find.byType(ResultStars));
    expect(result.bottom - score.bottom, closeTo(6, .1));
    expect(find.text(english.returnToPath).hitTestable(), findsOneWidget);
    expect(progressSaves, ['001']);
    expect(ratings.keys, ['002']);
    expect(helpSaves, isNotEmpty);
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

    for (final id in ['001', '002', '003', '004']) {
      final phase = find.byKey(Key('phase-$id'));
      await tester.ensureVisible(phase);
      await tester.pumpAndSettle();
      final semantics = tester.getSemantics(phase).getSemanticsData();
      expect(semantics.hasAction(SemanticsAction.tap), id != '004');
      if (id == '002') {
        expect(semantics.value, english.starRating(ratings[id]!));
      }
      if (id == '004') expect(semantics.value, english.lockedPhase);
    }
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
    await useCampaignLocks(tester, portuguese);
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
      final oval = tester.getRect(pin);
      final scale = oval.height / CampaignStyle.medallion;
      final title = tester.getRect(
        find.descendant(of: marker, matching: find.byType(BoardReadout)),
      );
      if (id == '006') {
        final lock = tester.getRect(
          find.descendant(of: marker, matching: paintedIcon(TrailArt.lock)),
        );
        expect(title.contains(lock.topLeft), isTrue);
        expect(title.contains(lock.bottomRight), isTrue);
      }
      if (rating == 0) {
        expect((oval.bottom - title.top) / scale, closeTo(15, .1));
      } else {
        final strip = tester.getRect(
          find.descendant(of: marker, matching: find.byType(CampaignStars)),
        );
        expect((oval.bottom - strip.top) / scale, closeTo(15, .1));
        expect((strip.bottom - title.top) / scale, closeTo(4, .1));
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
    void selectedLanguage(String name) {
      for (final label in ['English', 'Português', 'Español']) {
        final tile = find.widgetWithText(ListTile, label);
        expect(tester.widget<ListTile>(tile).selected, label == name);
      }
    }

    selectedLanguage('English');
    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(find.text(portuguese.play), findsOneWidget);
    expect(find.text(portuguese.appTitle), findsOneWidget);
    await tester.tap(find.byTooltip(portuguese.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text(portuguese.settingsDisplay));
    await tester.pumpAndSettle();
    selectedLanguage('Português');
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();
    expect(find.text(spanish.play), findsOneWidget);
    expect(saved, ['pt', 'es']);
    await openPhase(tester, '001', strings: spanish);
    expect(find.text(spanish.puzzleIndex(1)), findsOneWidget);
    expect(find.bySemanticsLabel(spanish.puzzleNumber(1)), findsOneWidget);
    expect(find.text(spanish.foolsStepTitle), findsWidgets);
    expect(find.byKey(const Key("element-board")), findsOneWidget);
    expect(find.text('Pista'), findsNothing);
    expect(find.text('Reiniciar'), findsNothing);
  });

  testWidgets(
    'Settings keeps its width and adjusts its height to the active tab',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TarotSquaredApp(
          initialLanguage: 'en',
          catalog: catalog,
          artwork: artwork,
        ),
      );
      await tester.tap(find.byTooltip(english.settings));
      await tester.pumpAndSettle();
      final frame = tester.getRect(find.byType(DialogPanel));
      expect(find.byType(DialogDeck), findsOneWidget);
      expect(frame.width, closeTo(390 * .78, .01));
      final reset = tester.getRect(find.text(english.resetLevels));
      expect(frame.bottom - reset.bottom, inInclusiveRange(20, 60));
      for (final tab in [
        english.settingsDisplay,
        english.settingsSound,
        english.settingsGame,
      ]) {
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        final panel = tester.getRect(find.byType(DialogPanel));
        expect(panel.width, frame.width);
        if (tab == english.settingsDisplay) {
          expect(panel.height, isNot(frame.height));
        }
        if (tab == english.settingsGame) expect(panel, frame);
        if (tab == english.settingsSound) {
          final body = tester.getRect(find.byType(TabBarView));
          final music = tester.getRect(find.byType(Slider).first);
          final effects = tester.getRect(find.byType(Slider).last);
          final haptics = tester.getRect(
            find.widgetWithText(SwitchListTile, english.haptics),
          );
          expect(music.height, greaterThanOrEqualTo(48));
          expect(effects.height, music.height);
          final musicCenter =
              (tester.getTopLeft(find.text(english.musicVolume)).dy +
                  music.bottom) /
              2;
          final effectsCenter =
              (tester.getTopLeft(find.text(english.effectsVolume)).dy +
                  effects.bottom) /
              2;
          expect(effectsCenter - musicCenter, closeTo(haptics.height + 1, 1));
          expect(haptics.bottom, closeTo(body.bottom, 1));
        }
      }
      expect(find.text(english.resetLevels).hitTestable(), findsOneWidget);
    },
  );

  testWidgets('resetting from a deal returns to Home', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      TarotSquaredApp(
        initialLanguage: 'en',
        catalog: catalog,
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
    await tester.pumpAndSettle();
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
      expect(find.byType(DialogDeck), findsOneWidget);
      expect(find.text(portuguese.helpTraceTab), findsOneWidget);
      expect(find.text("Formas"), findsNothing);
      expect(find.text("Vínculo"), findsNothing);
    }
  });

  testWidgets('launch dialogs show only play information', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final platform = tester.platformDispatcher;
    addTearDown(platform.clearTextScaleFactorTestValue);
    final lives = LifePool();
    addTearDown(lives.dispose);

    for (final locale in AppLocalizations.supportedLocales) {
      for (final (index, puzzle) in catalog.puzzles.indexed) {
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
          label: '${puzzle.id} ${locale.languageCode}',
        );
        if (index == 0) {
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
            label: '${puzzle.id} ${locale.languageCode} large text',
          );
          platform.clearTextScaleFactorTestValue();
        }
      }
    }
  });

  testWidgets('centers the hearts and countdown between Path controls', (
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
      expect(find.byTooltip(english.deck).hitTestable(), findsOneWidget);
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
      expect(center.dy, closeTo(navigation.center.dy, .01));
      expect(
        row.left,
        greaterThanOrEqualTo(
          tester.getTopRight(find.byTooltip(english.settings)).dx,
        ),
      );
      expect(
        row.right,
        lessThanOrEqualTo(tester.getTopLeft(find.byTooltip(english.deck)).dx),
      );
      expect(row.height, closeTo(22, .01));
      if (refilling) {
        final caption = tester.getRect(countdown);
        expect(caption.center.dx, closeTo(center.dx, .01));
        expect(caption.top, greaterThan(row.bottom));
        expect(row.expandToInclude(caption).center.dy, closeTo(center.dy, .01));
      } else {
        expect(row.center.dy, closeTo(center.dy, .01));
      }
    }

    expect(sizes(), List.filled(LifePool.capacity, 22));
    expect(countdown, findsNothing);
    expectCentered(refilling: false);

    lives.loseLife();
    await tester.pumpAndSettle();
    expect(sizes(), List.filled(LifePool.capacity, 22));
    expectCentered(refilling: true);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 48, bottom: 30);
    await tester.pumpAndSettle();
    expectCentered(refilling: true);

    now = now.add(const Duration(minutes: 20));
    await tester.pump(const Duration(seconds: 1));
    expect(sizes(), List.filled(LifePool.capacity, 22));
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
    final quickCatalog = PuzzleCatalog.parse(
      jsonEncode({
        'version': 3,
        'diamondFrom': null,
        'puzzles': [
          {
            'id': '002',
            'scene': 'quay',
            'textKey': 'lamplighter',
            'board': [
              'WSCSOC',
              'WWCWWW',
              'CCCSCO',
              'OCOCSC',
              'CWCCWC',
              'SCCOWC',
            ],
            'goals': {'C': 2},
            'seed': 205,
            'maxRank': 0,
            'saltEvery': 0,
            'foolArrival': 0,
            'lesson': [],
            'moves': 1,
          },
        ],
      }),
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
    expect(
      find.widgetWithText(StoryReadout, english.leavePuzzleWarning),
      findsOneWidget,
    );
    expect(paintedIcon(TrailArt.life), findsNWidgets(5));
    final keepPlaying = find.widgetWithText(DialogAction, english.keepPlaying);
    final leave = find.widgetWithText(DialogAction, english.returnToPath);
    expect(
      tester.widget<DialogAction>(keepPlaying).kind,
      DialogActionKind.primary,
    );
    expect(tester.widget<DialogAction>(leave).kind, DialogActionKind.primary);
    expect(tester.getSize(keepPlaying).height, tester.getSize(leave).height);
    expect(saved, isNull);
    await tester.tap(find.text(english.keepPlaying));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('element-board')), findsOneWidget);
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
      expect(
        find.widgetWithText(DialogHeading, english.puzzleIndex(1)),
        findsOneWidget,
      );
      expect(paintedIcon(TrailArt.spentLife), findsNWidgets(5 - remaining));
      expect(
        find.text(english.retry),
        remaining == 0 ? findsNothing : findsOneWidget,
      );
      expectLifeSpent();
      now = now.add(const Duration(minutes: 5));
      if (remaining == 2) {
        expect(find.text(english.retry), findsOneWidget);
        final close = find.text(english.returnToPath).hitTestable();
        expect(close, findsOneWidget);
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('campaign-path')), findsOneWidget);
        expect(find.byKey(const Key('element-board')), findsNothing);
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
    expect(find.text(english.refillsIn('07:59')), findsOneWidget);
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
    expect(find.byKey(const Key('element-board')), findsNothing);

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
    expect(inPreview(find.text(english.refillsIn('02:59'))), findsNothing);

    now = firstRefill;
    await tester.pump(const Duration(minutes: 3));
    expect(inPreview(paintedIcon(TrailArt.life)), findsOneWidget);
    expect(inPreview(paintedIcon(TrailArt.spentLife)), findsNWidgets(4));
    expect(inPreview(find.text(english.refillsIn('02:00'))), findsNothing);
    now = firstRefill.add(const Duration(minutes: 2));
    await tester.pump(const Duration(minutes: 2));
    expect(inPreview(paintedIcon(TrailArt.life)), findsNWidgets(2));
    expect(inPreview(paintedIcon(TrailArt.spentLife)), findsNWidgets(3));
    expect(inPreview(find.text(english.refillsIn('00:01'))), findsNothing);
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
    final timer = find.descendant(
      of: dialog,
      matching: find.text(english.refillsIn('00:01')),
    );
    expect(timer.hitTestable(), findsOneWidget);
    expect(
      tester.getBottomLeft(timer).dy,
      lessThan(tester.getTopLeft(find.text(english.livesExplanation)).dy),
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
      find.descendant(
        of: find.descendant(of: dialog, matching: find.byType(LifeStatus)),
        matching: paintedIcon(TrailArt.life),
      ),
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
    expect(find.bySemanticsLabel(english.starRating(1)), findsOneWidget);
    final reward = find.byKey(const Key('fragment-reward-box'));
    final card = tester.getRect(
      find.descendant(of: reward, matching: find.byType(TarotCardFace)),
    );
    final frame = tester.getRect(reward);
    expect(card.width, 80);
    expect(card.left - frame.left, greaterThanOrEqualTo(12));
    expect(card.top - frame.top, greaterThanOrEqualTo(12));
    expect(frame.bottom - card.bottom, greaterThanOrEqualTo(12));
    final resultText = find.descendant(
      of: find.byType(DialogPanel),
      matching: find.byType(Text),
    );
    expect(tester.widgetList<Text>(resultText).map((text) => text.data), [
      english.puzzleIndex(1),
      english.lamplighterTitle,
      '525',
      english.foolChapter.toUpperCase(),
      english.journeyKeepPlaying,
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
    expect(
      find.widgetWithText(StoryReadout, english.livesExplanation),
      findsOneWidget,
    );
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
