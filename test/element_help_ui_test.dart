import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialLocalizations;
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/fool/mechanic_pages.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'element_board_fixture.dart';
import 'current_clear.dart';

void main() {
  setUpElementBoard();
  for (final language in ['en', 'pt', 'es']) {
    for (final size in [const Size(360, 700), const Size(820, 1180)]) {
      testWidgets('scrollable lessons and index in $language at $size', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        final s = lookupAppLocalizations(Locale(language));
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: catalog,
            artwork: art,
            initialLanguage: language,
            unlockedPuzzle: catalog.puzzles.last.id,
          ),
        );
        await tester.tap(find.text(s.play));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(s.howToPlay));
        await tester.pumpAndSettle();
        final guide = find.byType(MechanicPages);
        final bar = find.descendant(
          of: guide,
          matching: find.byType(RawScrollbar),
        );
        final index = find.byTooltip(s.helpIndex);
        final header = tester.getCenter(find.text(s.howToPlay));
        final control = tester.getCenter(index);
        Future<void> scroll() async {
          final widget = tester.widget<RawScrollbar>(bar);
          expect(widget.thumbVisibility, isTrue);
          expect(widget.trackVisibility, isTrue);
          final position = widget.controller!.position;
          expect(position.maxScrollExtent, greaterThan(0));
          expect(position.pixels, 0);
          await tester.drag(bar, const Offset(0, -140));
          await tester.pumpAndSettle();
          expect(position.pixels, greaterThan(0));
          expect(tester.getCenter(find.text(s.howToPlay)), header);
          expect(tester.getCenter(index), control);
        }

        await scroll();
        await tester.tap(index);
        await tester.pumpAndSettle();
        await scroll();
        await tester.ensureVisible(find.text(s.helpRectanglesTitle));
        await tester.tap(find.text(s.helpRectanglesTitle));
        await tester.pumpAndSettle();
        await scroll();
        await tester.drag(find.byType(PageView), Offset(-size.width * .8, 0));
        await tester.pumpAndSettle();
        expect(tester.widget<RawScrollbar>(bar).controller!.offset, 0);
        await tester.tap(find.byTooltip(s.close));
        await tester.pumpAndSettle();
        showElementHelp(
          tester.element(find.byTooltip(s.howToPlay)),
          {
            HelpMechanic.elementSalt,
            HelpMechanic.elementSulfur,
            HelpMechanic.elementCopper,
            HelpMechanic.elementPhosphorus,
          },
          art,
          catalog,
        );
        await tester.pumpAndSettle();
        final lessons = tester.widget<MechanicPages>(guide).lessons;
        for (final (title, labels) in [
          (s.elementSalt, [s.elementFresh, s.elementHalf, s.elementCrystal]),
          (
            s.elementSulfur,
            [
              s.elementSulfurFresh,
              s.elementSulfurKindled,
              s.elementSulfurFlame,
            ],
          ),
          (
            s.orchardCopper,
            [s.orchardOre, s.orchardMolten, s.orchardIngot, s.coins],
          ),
          (
            s.hermitPhosphorus,
            [
              s.phosphorusWhite,
              s.phosphorusRed,
              s.phosphorusViolet,
              s.phosphorusBlack,
            ],
          ),
        ]) {
          tester
              .widget<PageView>(find.byType(PageView))
              .controller!
              .jumpToPage(lessons.indexWhere((lesson) => lesson.$1 == title));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text(labels.last));
          await tester.pumpAndSettle();
          final first = tester.getRect(find.text(labels.first));
          var bottom = first.bottom;
          for (final label in labels.skip(1)) {
            final rect = tester.getRect(find.text(label));
            expect(rect.left, first.left, reason: label);
            expect(rect.top, greaterThan(bottom), reason: label);
            bottom = rect.bottom;
          }
          expect(bottom, lessThanOrEqualTo(control.dy), reason: title);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  test('saved scroll help keeps its unlock and writes the new name', () async {
    List<String>? saved;
    final help = HelpProgress(
      catalog: catalog,
      clearedCount: 12,
      saved: const ['elementKnot'],
      save: (value) async {
        saved = value;
      },
    );
    expect(help.revealed, contains(HelpMechanic.elementScroll));
    help.reveal({HelpMechanic.elementDiamond});
    await help.pendingSave;
    expect(saved, contains('elementScroll'));
    expect(saved, isNot(contains('elementKnot')));
  });

  test('saved help cannot expose a future teaching level', () {
    const orderedDebuts = {
      1: [HelpMechanic.elementShapes],
      2: [HelpMechanic.elementWater],
      4: [HelpMechanic.elementSlide],
      5: [
        HelpMechanic.elementBlank,
        HelpMechanic.elementBlastBlank,
        HelpMechanic.elementTwo,
        HelpMechanic.elementThree,
        HelpMechanic.elementCascade,
      ],
      11: [HelpMechanic.elementSalt],
      13: [HelpMechanic.elementScroll],
      16: [HelpMechanic.elementDiamond],
      19: [HelpMechanic.elementFool],
      20: [HelpMechanic.arcanaReserve],
      21: [HelpMechanic.elementGilding],
      26: [HelpMechanic.elementSulfur, HelpMechanic.elementSpark],
      29: [HelpMechanic.elementStone],
      34: [HelpMechanic.elementFour],
      39: [HelpMechanic.elementStamped],
      43: [HelpMechanic.elementFive],
      45: [HelpMechanic.elementMagician],
      52: [HelpMechanic.elementMercury],
      57: [HelpMechanic.elementShutter],
      62: [HelpMechanic.elementCracked],
      67: [HelpMechanic.elementSix],
      70: [HelpMechanic.elementPopess],
      72: [HelpMechanic.elementCanal],
      77: [HelpMechanic.elementCopper],
      82: [HelpMechanic.elementPress],
      86: [HelpMechanic.elementSeven],
      92: [HelpMechanic.elementVine],
      95: [HelpMechanic.elementEmpress],
      102: [HelpMechanic.elementIron],
      109: [HelpMechanic.elementEight],
      115: [HelpMechanic.elementEmperor],
      122: [HelpMechanic.elementTin],
      129: [HelpMechanic.elementBell],
      135: [HelpMechanic.elementPope],
      142: [HelpMechanic.elementSilver],
      149: [HelpMechanic.elementNine],
      152: [HelpMechanic.elementInk],
      155: [HelpMechanic.elementLovers],
      162: [HelpMechanic.elementLead],
      169: [HelpMechanic.elementShield],
      175: [HelpMechanic.elementAdvance],
      182: [HelpMechanic.elementGold],
      189: [HelpMechanic.elementTen],
      192: [HelpMechanic.elementMirror],
      195: [HelpMechanic.elementEqualize],
      202: [HelpMechanic.elementPhosphorus],
      212: [HelpMechanic.elementFlower],
      215: [HelpMechanic.elementSolitude],
      222: [HelpMechanic.elementAntimony],
      229: [HelpMechanic.elementCogwheel],
      235: [HelpMechanic.elementRevolution],
      242: [HelpMechanic.elementZinc],
      249: [HelpMechanic.elementElastic],
      255: [HelpMechanic.elementWhirlwind],
    };
    expect(
      orderedDebuts.values.expand((topics) => topics),
      unorderedEquals(HelpMechanic.values),
    );
    final saved = [for (final topic in HelpMechanic.values) topic.name];
    final replay = HelpProgress(
      catalog: catalog,
      clearedCount: catalog.puzzles.length,
    );
    final taught = <HelpMechanic>{};
    for (var cleared = 0; cleared < catalog.puzzles.length; cleared++) {
      final current = orderedDebuts[cleared + 1] ?? const [];
      final puzzle = catalog.puzzles[cleared];
      final first = HelpProgress(catalog: catalog, clearedCount: cleared);
      final before = first.forLevel(puzzle, reserve: ArcanaReserve.cards);
      expect(before.difference(taught), isEmpty, reason: puzzle.id);
      final after = replay.forLevel(puzzle, reserve: ArcanaReserve.cards);
      expect(
        after.difference({...taught, ...current}),
        isEmpty,
        reason: puzzle.id,
      );
      expect(after, containsAll(current), reason: puzzle.id);
      expect(
        first.forLevel(
          puzzle,
          live: current.toSet(),
          reserve: ArcanaReserve.cards,
        ),
        after,
        reason: puzzle.id,
      );
      final level = puzzle.elements;
      expect(
        after.contains(HelpMechanic.elementDiamond),
        puzzle.allowsDiamonds,
      );
      expect(after.contains(HelpMechanic.elementVine), level.vines.isNotEmpty);
      expect(after.contains(HelpMechanic.elementInk), level.stains.isNotEmpty);
      expect(
        after.contains(HelpMechanic.elementSlide),
        level.triangles.isNotEmpty,
      );
      expect(
        after.contains(HelpMechanic.elementWater),
        puzzle.masked.isNotEmpty,
      );
      expect(
        after.contains(HelpMechanic.elementCanal),
        level.canals.isNotEmpty,
      );
      expect(
        after.contains(HelpMechanic.elementScroll),
        level.scrolls.isNotEmpty,
      );
      expect(
        after.contains(HelpMechanic.elementFlower),
        level.flowers.isNotEmpty,
      );
      expect(
        after.contains(HelpMechanic.elementShutter),
        level.shutters.isNotEmpty,
      );
      expect(after.contains(HelpMechanic.elementGilding), level.gilding);
      expect(
        after.contains(HelpMechanic.elementSpark),
        level.sulfurLines &&
            after.intersection(HelpMechanic.traceable).length >= 2,
      );
      for (final (rank, topic) in HelpMechanic.ranks.indexed) {
        expect(
          after.contains(topic),
          puzzle.dropRank >= rank + 2,
          reason: puzzle.id,
        );
      }
      final stock = {
        ...level.opening,
        ...ElementTile.values.where(level.refills),
      };
      final expected = stock.map(HelpMechanic.forPiece).nonNulls.toSet();
      for (final topic
          in ElementTile.values
              .where((t) => t.coverElement)
              .map(HelpMechanic.forPiece)
              .nonNulls
              .toSet()) {
        expect(
          after.contains(topic),
          expected.contains(topic),
          reason: '${puzzle.id} $topic',
        );
      }
      if (level.maxRank > 0) {
        for (final slot in [2, 22, 26, 28]) {
          final tile = RankSupply.blank(cleared + 1, slot, ElementTile.cup);
          expect(
            after,
            contains(HelpMechanic.illustration(tile)),
            reason: puzzle.id,
          );
        }
      }

      expect(
        HelpProgress(catalog: catalog, clearedCount: cleared).revealed,
        taught,
        reason: 'after clearing level $cleared',
      );
      taught.addAll(current);
      expect(
        HelpProgress(
          catalog: catalog,
          clearedCount: cleared,
          saved: saved,
        ).revealed,
        taught,
        reason: 'saved help at level ${cleared + 1}',
      );
    }
  });
  test(
    'opening pieces, subsequent falls and chains keep their applicable lessons',
    () {
      final progress = HelpProgress(
        catalog: catalog,
        clearedCount: catalog.puzzles.length,
      );
      var laterWaves = 0;
      for (final puzzle in catalog.puzzles) {
        final topics = progress.forLevel(puzzle, reserve: ArcanaReserve.cards);
        void check(Iterable<ElementTile> board) {
          final observed = board
              .map(HelpMechanic.illustration)
              .nonNulls
              .toSet();
          expect(observed.difference(topics), isEmpty, reason: puzzle.id);
        }

        final clear = findCurrentClear(puzzle);
        final deal = ElementDeal(puzzle, refillSeed: clear.seed);
        check(deal.board);
        for (final path in clear.steps) {
          final action = deal.inspect(path)!;
          expect(deal.play(path), isTrue, reason: puzzle.id);
          for (final wave in action.resolutions) {
            if (wave.refillBefore case final refill?) {
              laterWaves++;
              check(refill.board);
            }
          }
          check(deal.board);
        }
        expect(deal.won, isTrue, reason: puzzle.id);
      }
      expect(laterWaves, greaterThan(0));
    },
  );

  for (final language in ['en', 'pt', 'es']) {
    testWidgets(
      'every $language guide follows its deal and teaching progress',
      (tester) async {
        final s = lookupAppLocalizations(Locale(language));
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: catalog,
            artwork: art,
            initialLanguage: language,
          ),
        );
        await tester.tap(find.text(s.play));
        await tester.pumpAndSettle();
        final context = tester.element(find.byTooltip(s.howToPlay));
        final replay = HelpProgress(
          catalog: catalog,
          clearedCount: catalog.puzzles.length,
        );
        final progress = HelpProgress(catalog: catalog, clearedCount: 0);
        for (final puzzle in catalog.puzzles) {
          final deal = ElementDeal(puzzle);
          final hint = deal.tutorialStep;
          final live = HelpMechanic.elementLesson(
            deal,
            hint == null ? null : deal.inspect(hint),
          );
          final first = progress.forLevel(
            puzzle,
            live: live,
            reserve: ArcanaReserve.cards,
          );
          final later = replay.forLevel(puzzle, reserve: ArcanaReserve.cards);
          expect(first.difference(later), isEmpty, reason: puzzle.id);
          for (final visible in [first, later]) {
            final pages = elementHelpPages(
              context,
              visible,
              art,
              catalog,
              deal.animal,
            ).lessons;
            final titles = pages.map((page) => page.$1).toSet();
            final captions = [
              for (final (_, body) in pages)
                for (final t in (body as Column).children.whereType<Text>())
                  t.data!,
            ];
            final reason = '$language ${puzzle.id}';
            expect(titles, hasLength(pages.length), reason: reason);
            expect(
              titles.contains(s.helpDiamondsTitle),
              visible.contains(HelpMechanic.elementDiamond),
              reason: reason,
            );
            expect(
              titles.contains(s.helpRectanglesTitle),
              visible.contains(HelpMechanic.elementShapes),
              reason: reason,
            );
            expect(
              titles.contains(s.elementSalt),
              visible.contains(HelpMechanic.elementSalt),
              reason: reason,
            );
            expect(
              titles.contains(s.reservePlacementTitle),
              visible.contains(HelpMechanic.arcanaReserve),
              reason: reason,
            );
            expect(
              captions.contains(s.elementShapeHits),
              visible.contains(HelpMechanic.elementShapes) &&
                  visible.any(HelpMechanic.traceable.contains),
              reason: reason,
            );
            expect(
              captions.contains(s.diamondPurification),
              visible.contains(HelpMechanic.elementDiamond) &&
                  visible.any(HelpMechanic.materials.contains),
              reason: reason,
            );
            expect(
              captions.contains(s.goldRanks),
              visible.contains(HelpMechanic.elementTen) &&
                  visible.contains(HelpMechanic.elementGold),
              reason: reason,
            );
            expect(
              captions.contains(s.pressGrowRule),
              visible.contains(HelpMechanic.elementPress) &&
                  visible.contains(HelpMechanic.elementEmpress),
              reason: reason,
            );
            expect(
              [...titles, ...captions].join(' '),
              isNot(
                matches(
                  RegExp(
                    r'%|\b[0-9]{3}\b|\b(level|nível|nivel)\b',
                    caseSensitive: false,
                  ),
                ),
              ),
              reason: reason,
            );
          }
          progress.reveal(HelpMechanic.completedElements(puzzle));
        }
      },
    );

    testWidgets('help waits for related lessons in $language', (tester) async {
      final s = lookupAppLocalizations(Locale(language));
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: language,
        ),
      );
      await tester.tap(find.text(s.play));
      await tester.pumpAndSettle();
      final help = find.byTooltip(s.howToPlay);
      await tester.tap(help);
      await tester.pumpAndSettle();
      final guide = find.byType(MechanicPages);
      expect(tester.widget<MechanicPages>(guide).lessons, hasLength(1));
      expect(find.text(s.elementTrace), findsOneWidget);
      expect(find.text(s.elementTraceStop), findsNothing);
      expect(find.text(s.shapeScoreRule), findsNothing);
      await tester.tap(find.byTooltip(s.close));
      await tester.pumpAndSettle();

      for (final learned in [false, true]) {
        showElementHelp(
          tester.element(help),
          {
            HelpMechanic.elementPress,
            HelpMechanic.elementGold,
            if (learned) ...{
              HelpMechanic.elementEmpress,
              HelpMechanic.elementTen,
              HelpMechanic.elementSalt,
              HelpMechanic.elementShapes,
            },
          },
          art,
          catalog,
        );
        await tester.pumpAndSettle();
        final pages = tester.widget<MechanicPages>(guide).lessons;
        final captions = [
          for (final (_, body) in pages)
            for (final label in (body as Column).children.whereType<Text>())
              label.data,
        ];
        expect(captions, contains(s.elementTraceStop));
        for (final caption in [
          s.pressGrowRule,
          s.goldRanks,
          s.shapeScoreRule,
        ]) {
          expect(captions.contains(caption), learned, reason: caption);
        }
        await tester.tap(find.byTooltip(s.close));
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets(
    'replaying 018 filters examples before, during and after the move',
    (tester) async {
      final s = lookupAppLocalizations(const Locale('en'));
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: 'en',
          unlockedPuzzle: catalog.puzzles.last.id,
        ),
      );
      await tester.tap(find.text(s.play));
      await tester.pumpAndSettle();
      final progress = HelpProgress(
        catalog: catalog,
        clearedCount: catalog.puzzles.length,
      );
      final topics = progress.forLevel(
        catalog.puzzles[17],
        reserve: ArcanaReserve.cards,
      );
      expect(topics, isNot(contains(HelpMechanic.elementBlank)));
      expect(topics, isNot(contains(HelpMechanic.arcanaReserve)));
      showElementHelp(
        tester.element(find.byTooltip(s.howToPlay)),
        topics,
        art,
        catalog,
      );
      await tester.pumpAndSettle();
      final guide = find.byType(MechanicPages);
      final titles = tester
          .widget<MechanicPages>(guide)
          .lessons
          .map((page) => page.$1)
          .toList();
      expect(titles, [
        s.helpTraceTab,
        s.helpRectanglesTitle,
        s.elementWater,
        s.elementSlide,
        s.helpTwoTitle,
        s.helpThreeTitle,
        s.helpCascadesTitle,
        s.helpDiamondsTitle,
        s.elementSalt,
        s.boardScroll,
      ]);
      for (var page = 0; page < titles.length; page++) {
        tester
            .widget<PageView>(find.byType(PageView))
            .controller!
            .jumpToPage(page);
        await tester.pump();
        for (final millis in [0, 1100, 650, 600, 700]) {
          await tester.pump(Duration(milliseconds: millis));
          final tiles = tester
              .widgetList<ElementGlyph>(
                find.descendant(of: guide, matching: find.byType(ElementGlyph)),
              )
              .map((glyph) => glyph.tile);
          expect(tiles, isNotEmpty, reason: titles[page]);
          expect(
            tiles.where(
              (t) =>
                  !t.pip &&
                  !t.grain &&
                  !(t.numbered && t.rank <= 3) &&
                  t != ElementTile.water,
            ),
            isEmpty,
            reason: titles[page],
          );
        }
      }
      await tester.tap(find.byTooltip(s.close));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('only the active lesson moves and reduced motion holds a still', (
    tester,
  ) async {
    double time = 0;
    Future<void> show({bool active = true, bool reduced = false}) =>
        tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: LessonMotion(
              active: active,
              child: Builder(
                builder: (context) {
                  time = LessonMotion.of(context);
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
    await show();
    await tester.pump(const Duration(milliseconds: 850));
    expect(time, closeTo(.25, .001));
    await tester.pump(const Duration(milliseconds: 2550));
    expect(time, 1);
    await show(reduced: true);
    await tester.pump(const Duration(seconds: 2));
    expect(time, .5);
    await show(active: false);
    await tester.pump(const Duration(seconds: 2));
    expect(time, .5);
    await show();
    await tester.pump(const Duration(milliseconds: 340));
    expect(time, closeTo(.1, .001));
  });

  for (final language in ['en', 'pt', 'es']) {
    testWidgets(
      'localized lesson order and board demonstrations in $language',
      (tester) async {
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: catalog,
            artwork: art,
            initialLanguage: language,
            initialCardEdition: CardEdition.engraved,
            unlockedPuzzle: '260',
          ),
        );
        final s = lookupAppLocalizations(Locale(language));
        await tester.tap(find.text(s.play));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(s.howToPlay));
        await tester.pumpAndSettle();
        final guide = find.byType(MechanicPages);
        final pathTitles = tester
            .widget<MechanicPages>(guide)
            .lessons
            .map((entry) => entry.$1);
        expect(
          pathTitles,
          containsAll([s.elementSalt, s.elementSulfur, s.boardScroll]),
        );
        expect(pathTitles, isNot(contains(s.orchardVine)));
        expect(pathTitles, contains(s.justiceTen));
        await tester.tap(find.byTooltip(s.close));
        await tester.pumpAndSettle();
        showElementHelp(
          tester.element(find.byTooltip(s.howToPlay)),
          HelpMechanic.values.toSet(),
          art,
          catalog,
        );
        await tester.pumpAndSettle();
        final next = MaterialLocalizations.of(tester.element(guide))
            .nextPageTooltip;
        final titles = [
          s.helpTraceTab,
          s.helpRectanglesTitle,
          s.elementWater,
          s.elementSlide,
          s.elementBlank,
          s.helpTwoTitle,
          s.helpThreeTitle,
          s.helpCascadesTitle,
          s.helpDiamondsTitle,
          s.elementSalt,
          s.boardScroll,
          s.foolChapter,
          s.reserveTitle,
          s.reservePlacementTitle,
          s.boardGilding,
          s.helpFourTitle,
          s.elementSulfur,
          s.elementSpark,
          s.elementStone,
          s.elementStamped,
          s.elementTransmute,
          s.archiveMercury,
          s.shield,
          s.boardShutter,
          s.archiveFive,
          s.popessCard,
          s.archiveCracked,
          s.orchardCopper,
          s.orchardVine,
          s.orchardSix,
          s.empressCard,
          s.orchardPress,
          s.bridgeIron,
          s.emperorOrder,
          s.foundryTin,
          s.foundrySeven,
          s.foundryRite,
          s.foundryBell,
          s.loversSilver,
          s.boardCanal,
          s.justiceInk,
          s.loversEight,
          s.loversAttraction,
          s.chariotLead,
          s.chariotNine,
          s.chariotAdvance,
          s.mirror,
          s.justiceGold,
          s.justiceTen,
          s.justiceEqualize,
          s.hermitPhosphorus,
          s.cogwheel,
          s.boardFlower,
          s.hermitSolitude,
          s.antimony,
          s.revolution,
          s.zinc,
          s.elasticBand,
          s.whirlwind,
        ];
        final lessons = tester.widget<MechanicPages>(guide).lessons;
        expect(lessons.map((lesson) => lesson.$1), orderedEquals(titles));
        for (final (title, body) in lessons) {
          final captions = (body as Column).children.whereType<Text>();
          expect(captions, isNotEmpty, reason: title);
          if ({
            s.elementSulfur,
            s.archiveMercury,
            s.orchardCopper,
            s.foundryTin,
            s.loversSilver,
            s.chariotLead,
            s.justiceGold,
            s.hermitPhosphorus,
            s.antimony,
            s.zinc,
          }.contains(title)) {
            expect(
              captions.map((text) => text.data),
              contains(s.elementTraceHit),
              reason: title,
            );
          }
          expect(
            [title, ...captions.map((c) => c.data)].join(' '),
            isNot(
              matches(
                RegExp(
                  r'%|\b[0-9]{3}\b|\b(level|nível|nivel)\b',
                  caseSensitive: false,
                ),
              ),
            ),
          );
          for (final caption in captions) {
            expect(caption.data?.trim() ?? '', isNotEmpty, reason: title);
          }
        }
        final pages = titles;
        for (final (page, title) in pages.indexed) {
          expect(
            find.descendant(of: guide, matching: find.text(title)),
            findsOneWidget,
          );
          expect(
            find.descendant(of: guide, matching: find.byType(ElementGlyph)),
            findsWidgets,
            reason: title,
          );

          if (title == s.helpRectanglesTitle) {
            expect(find.text(s.shapeCardsRule), findsOneWidget);
          }
          if (page == 0) {
            await tester.drag(find.byType(PageView), const Offset(-350, 0));
          } else if (page == 1 && pages.length > 2) {
            await tester.tap(find.byTooltip(next));
          } else if (page < pages.length - 1) {
            tester
                .widget<PageView>(find.byType(PageView))
                .controller!
                .jumpToPage(page + 1);
          }
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byTooltip(s.helpIndex));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(s.elementWater));
        await tester.tap(find.text(s.elementWater));
        await tester.pumpAndSettle();
        expect(find.text(s.elementWaterRule), findsOneWidget);
        await tester.tap(find.byTooltip(s.close));
        await tester.pumpAndSettle();
      },
    );
  }
}
