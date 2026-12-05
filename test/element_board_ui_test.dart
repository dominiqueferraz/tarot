import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show MaterialLocalizations;
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/mechanic_pages.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:flutter/foundation.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/display_card.dart';

import 'element_touch_replay.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  late PuzzleCatalog catalog;
  late String catalogSource;
  setUpAll(() async {
    art = await Artwork.load();
    catalogSource = await rootBundle.loadString(PuzzleCatalog.assetPath);
    catalog = PuzzleCatalog.parse(catalogSource);
  });
  for (final (priorAwards, reducedMotion) in [
    (0, false),
    (1, true),
    (2, true),
  ]) {
    testWidgets(
      'earn and place a reserve card on Android after $priorAwards prior awards',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(360, 740);
        addTearDown(tester.view.reset);
        await checkArcanaReserve(
          tester,
          reducedMotion: reducedMotion,
          priorAwards: priorAwards,
          loadedArt: art,
          loadedCatalog: catalog,
        );
      },
    );
  }
  testWidgets('last-move award demonstrates the wheel in the result', (
    tester,
  ) async {
    final data = jsonDecode(catalogSource) as Map;
    final foundry =
        (data['puzzles'] as List).singleWhere((p) => p['id'] == '041') as Map;
    foundry['moves'] = 2;
    foundry['par'] = 2;
    await checkArcanaReserve(
      tester,
      reducedMotion: true,
      loadedArt: art,
      loadedCatalog: PuzzleCatalog.parse(jsonEncode(data)),
    );
  });
  testWidgets(
    'card taps tolerate drift and drags cannot fire on return',
    (tester) => checkCardTaps(tester, loadedArt: art, loadedCatalog: catalog),
  );
  testWidgets(
    'quick traces survive sparse events and refill',
    (tester) =>
        checkQuickTraces(tester, loadedArt: art, loadedCatalog: catalog),
  );
  testWidgets(
    'Slow Mode saves the setting and slows down a Salt trace',
    (tester) => checkSlowMode(tester, loadedArt: art, loadedCatalog: catalog),
  );
  testWidgets(
    'accepted powers give one light impact through the first cascade',
    (tester) async {
      final impacts = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            impacts.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await checkFirstCascadeSpeed(
        tester,
        loadedArt: art,
        loadedCatalog: catalog,
      );
      expect(impacts, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.lightImpact',
      ]);
    },
  );
  testWidgets(
    'square and diamond targets light on the single closure haptic',
    (tester) =>
        checkShapeClosure(tester, loadedArt: art, loadedCatalog: catalog),
  );
  testWidgets(
    'forming a Four during Sulfur burnout uses a normal refill',
    (tester) => checkFourRefill(tester, loadedArt: art, loadedCatalog: catalog),
  );
  testWidgets('each revealed mechanic has a navigable board demonstration', (
    tester,
  ) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialLanguage: 'en',
        initialCardEdition: CardEdition.scenic,
        unlockedPuzzle: '024',
      ),
    );
    final s = lookupAppLocalizations(const Locale('en'));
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
      s.elementBlank,
      s.helpTwoTitle,
      s.helpThreeTitle,
      s.helpCascadesTitle,
      s.helpDiamondsTitle,
      s.elementRankGoals,
      s.elementSalt,
      s.helpSaltShapesTitle,
      s.foolChapter,
      s.helpFourTitle,
    ];
    for (final (page, title) in titles.indexed) {
      expect(
        find.descendant(of: guide, matching: find.text(title)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: guide, matching: find.byType(ElementGlyph)),
        findsWidgets,
        reason: title,
      );
      if (page == 0) {
        await tester.drag(find.byType(PageView), const Offset(-350, 0));
      } else if (page < titles.length - 1) {
        await tester.tap(find.byTooltip(next));
      }
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip(s.helpIndex));
    await tester.pumpAndSettle();
    await tester.tap(find.text(s.elementWater));
    await tester.pumpAndSettle();
    expect(find.text(s.elementWaterRule), findsOneWidget);
    await tester.tap(find.byTooltip(s.close));
    await tester.pumpAndSettle();
  });
  testWidgets('plays the element chapter at Android phone dimensions', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    await replayElementChapter(tester, loadedArt: art, loadedCatalog: catalog);
  });
}
