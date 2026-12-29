import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialLocalizations;
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/fool/mechanic_pages.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'element_board_fixture.dart';

void main() {
  setUpElementBoard();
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
      11: [HelpMechanic.elementSalt, HelpMechanic.elementSaltShapes],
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
    final saved = [for (final topic in HelpMechanic.values) topic.name];
    final taught = <HelpMechanic>{};
    for (var cleared = 0; cleared < catalog.puzzles.length; cleared++) {
      final current = orderedDebuts[cleared + 1] ?? const [];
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
  for (final language in ['en', 'pt', 'es']) {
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
        for (final caption in [
          s.pressGrowRule,
          s.goldRanks,
          s.elementTraceStop,
          s.shapeScoreRule,
        ]) {
          expect(captions.contains(caption), learned, reason: caption);
        }
        await tester.tap(find.byTooltip(s.close));
        await tester.pumpAndSettle();
      }
    });
  }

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
          s.helpSaltShapesTitle,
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
          for (final caption in captions) {
            expect(caption.data?.trim() ?? '', isNotEmpty, reason: title);
          }
        }
        final pages = language == 'en' ? titles : titles.take(2);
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
