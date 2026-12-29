import 'package:tarot_squared/hint_bubble.dart';
import 'package:tarot_squared/campaign/cascade_audio.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/shape_feedback.dart';
import 'package:tarot_squared/fool/stroke.dart';

import 'dart:convert';
import 'dart:math' show Random;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show IconButton, MaterialLocalizations, SwitchListTile, Theme, Tooltip;
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/fool/mechanic_pages.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:flutter/foundation.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/dialogs.dart' show SettingsScope;

import 'hint_checks.dart';
import 'app_test.dart' show dragStroke, openPhase;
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
  for (final (language, choice) in [
    ('en', 'trace'),
    ('pt', 'lift'),
    ('es', 'cancel'),
    ('en', 'shuffle'),
  ]) {
    testWidgets('019 offers the second Fool on arrival seven ($choice)', (
      tester,
    ) async {
      final s = lookupAppLocalizations(Locale(language));
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: language,
          unlockedPuzzle: '019',
          refillRandom: Random(73),
        ),
      );
      await openPhase(tester, '019', strings: s);
      await continueFromFool(tester);
      final deal = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .active!
          .elements;
      final size = deal.size;
      Future<void> play(List<int> path) =>
          dragStroke(tester, path.map(size.cellLabel).join(' '), size: size);
      await dragStroke(tester, 'C1 D1', size: size);
      expect(deal.moves, 0);
      await play(deal.lesson!);
      expect(deal.level.suggestions, deal.level.guide);
      expect(deal.suggestedStroke, isNull);
      List<int> pipPair() => deal
          .options()
          .firstWhere(
            (move) =>
                move.kind == ElementMove.trace &&
                move.path.length == 2 &&
                deal.board[move.path.first].pip,
          )
          .path;
      final hint = find.text(s.practiceFoolHint);
      expect(hint, findsNothing);
      if (choice == 'trace') {
        while (deal.arrivals < deal.level.foolArrival) {
          expect(hint, findsNothing);
          final before = deal.arrivals;
          await play(pipPair());
          expect(deal.arrivals, greaterThan(before));
        }
      } else {
        await play(deal.practiceDiamond!.path);
        expect(deal.arrivals, deal.level.foolArrival);
      }
      expect(hint, findsOneWidget);
      final arrivalMove = deal.moves;
      if (choice != 'shuffle') {
        final pair = pipPair();
        if (choice == 'lift' || choice == 'cancel') {
          final board = tester.getRect(find.byKey(const Key('element-board')));
          final start = Offset(
            size.columnOf(pair.first) + .5,
            size.rowOf(pair.first) + .5,
          );
          final touch = await tester.startGesture(
            board.topLeft + start * (board.width / size.columns),
          );
          await tester.pump();
          expect(hint, findsNothing);
          if (choice == 'cancel') {
            await touch.cancel();
          } else {
            await touch.up();
          }
          await tester.pumpAndSettle();
          expect(hint, findsNothing);
          expect(deal.moves, 2);
        }
        await play(pair);
        expect(deal.moves, arrivalMove + 1);
        expect(deal.board, contains(ElementTile.fool));
        expect(hint, findsNothing);
      }
      await play([deal.board.indexOf(ElementTile.fool)]);
      expect(deal.moves, arrivalMove + (choice == 'shuffle' ? 1 : 2));
      expect(deal.board, isNot(contains(ElementTile.fool)));
      expect(hint, findsNothing);
    });
  }
  for (final (id, language, follow) in [
    ('016', 'en', true),
    ('016', 'pt', false),
    ('016', 'es', true),
    ('011', 'en', true),
    ('011', 'pt', false),
    ('011', 'es', true),
    ('019', 'en', true),
    ('019', 'pt', false),
    ('019', 'es', true),
  ]) {
    testWidgets('live refill on $id in $language with follow=$follow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      if (!follow) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      final words = lookupAppLocalizations(Locale(language));
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: language,
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: id,
          refillRandom: Random(73),
        ),
      );
      await openPhase(tester, id, strings: words);
      if (id == '019') await continueFromFool(tester);
      final page = tester.widget<ElementPage>(find.byType(ElementPage));
      final deal = page.active!.elements;
      expect(deal.refillSeed, isNotNull);
      final rect = tester.getRect(find.byKey(const Key('element-board')));
      final pitch = rect.width / deal.size.columns;
      Offset center(int i) =>
          rect.topLeft +
          Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) * pitch;
      Future<void> play(List<int> path) async {
        final before = deal.moves;
        final gesture = await tester.startGesture(center(path.first));
        for (final cell in path.skip(1)) {
          await gesture.moveTo(center(cell));
          await tester.pump();
        }
        await gesture.up();
        await tester.pumpAndSettle();
        expect(deal.moves, before + 1);
      }

      for (final path in deal.level.guide) {
        await play(path);
      }
      expect(deal.lesson, isNull);
      expect(deal.combinations, 0);
      if (id == '016') {
        expect(deal.suggestedStroke, isNull);
        final practice = 'B4 C5 B6 A5 B4'
            .split(' ')
            .map(deal.size.parseCell)
            .toList();
        expect(deal.inspect(practice)!.kind, ElementMove.diamond);
        await play(
          follow
              ? practice
              : deal
                    .options()
                    .firstWhere((move) => move.kind == ElementMove.trace)
                    .path,
        );
        expect(deal.lesson, isNull);
        return;
      }
      if (id == '019') {
        expect(deal.suggestedStroke, isNull);
        expect(find.text(words.practiceFoolHint), findsNothing);
        final diamond = deal.practiceDiamond!;
        if (follow) {
          await play(diamond.path);
          expect(find.text(words.practiceFoolHint), findsOneWidget);
        } else {
          await play(
            deal
                .options()
                .firstWhere(
                  (move) =>
                      move.kind == ElementMove.trace && move.path.length == 2,
                )
                .path,
          );
          expect(find.text(words.practiceFoolHint), findsNothing);
        }
        expect(deal.finished, isFalse);
        return;
      }
      final hint = deal.suggestedStroke!;
      expect(find.text(words.elementStopHint), findsOneWidget);
      expect(hint.path, deal.level.suggestions[deal.moves]);
      if (follow) {
        await play(hint.path);
        expect(find.text(words.elementSaltEncloseHint), findsOneWidget);
        await play(deal.suggestedStroke!.path);
      } else {
        final other = deal.options().firstWhere(
          (move) =>
              move.kind == ElementMove.trace &&
              !listEquals(move.path, hint.path),
        );
        await play(other.path);
        expect(find.text(words.elementSaltEncloseHint), findsNothing);
      }
      expect(deal.finished, isFalse);
    });
  }
  for (final language in ['en', 'pt', 'es']) {
    testWidgets(
      '013 teaches both scroll hits in $language',
      (tester) => checkScrollLesson(
        tester,
        loadedArt: art,
        loadedCatalog: catalog,
        language: language,
        reduced: language == 'pt',
        haptics: language != 'es',
      ),
    );
    testWidgets(
      '013 explains a missed second hit in $language',
      (tester) => checkScrollLesson(
        tester,
        loadedArt: art,
        loadedCatalog: catalog,
        language: language,
        reduced: language == 'pt',
        longTrace: true,
      ),
    );
  }
  testWidgets(
    '013 permits a different opening',
    (tester) => checkScrollLesson(
      tester,
      loadedArt: art,
      loadedCatalog: catalog,
      detour: true,
    ),
  );
  testWidgets(
    '011 teaches Salt traces and stopping a suit trace on the first grain',
    (tester) async {
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: '011',
        ),
      );
      await openPhase(tester, '011');
      final words = lookupAppLocalizations(const Locale('en'));
      expect(find.text(words.elementSaltHint), findsOneWidget);
      final board = tester.getRect(find.byKey(const Key('element-board')));
      final puzzle = catalog.puzzles[10];
      final pitch = board.width / puzzle.size.columns;
      Offset center(int cell) =>
          board.topLeft +
          Offset(
                puzzle.size.columnOf(cell) + .5,
                puzzle.size.rowOf(cell) + .5,
              ) *
              pitch;
      for (final path in puzzle.elements.guide) {
        final gesture = await tester.startGesture(center(path.first));
        for (final cell in path.skip(1)) {
          await gesture.moveTo(center(cell));
          await tester.pump();
        }
        await gesture.up();
        await tester.pumpAndSettle();
      }
      expect(find.text(words.elementStopHint), findsOneWidget);
      final bubble = tester.getRect(find.byKey(const Key('fool-help-bubble')));
      for (final label in ['G4', 'F4']) {
        final grain = Rect.fromCenter(
          center: center(puzzle.size.parseCell(label)),
          width: pitch * .65,
          height: pitch * .65,
        );
        expect(bubble.overlaps(grain), isFalse);
      }
      final start = center(puzzle.size.parseCell('G2'));
      final turn = start + Offset(0, pitch);
      final end = turn + Offset(0, pitch);
      final salt = find.byKey(const ValueKey('salt-ripple-G4'));
      final drag = await tester.startGesture(start);
      await drag.moveTo(turn);
      await tester.pump();
      expect(salt, findsNothing);
      await drag.moveTo(end);
      await tester.pump(const Duration(milliseconds: 250));
      expect(salt, findsOneWidget);
      await drag.moveTo(turn);
      await tester.pump();
      expect(salt, findsNothing);
      await drag.moveTo(end);
      await tester.pump(const Duration(milliseconds: 250));
      await drag.moveTo(end - Offset(pitch, 0));
      await tester.pump();
      expect(find.text(words.elementStopHint), findsNothing);
      expect(salt, findsOneWidget);
      expect(find.byKey(const ValueKey('salt-ripple-F4')), findsNothing);
      await drag.up();
      await tester.pumpAndSettle();
      expect(salt, findsNothing);
      expect(find.text(words.elementSaltEncloseHint), findsOneWidget);
    },
  );
  for (final reduced in [false, true]) {
    testWidgets(
      'Salt ripples only on traced grains while held, reduced=$reduced',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: reduced);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: catalog,
            artwork: art,
            initialLanguage: 'en',
            initialCardEdition: CardEdition.engraved,
            unlockedPuzzle: '021',
          ),
        );
        await openPhase(tester, '021');
        final board = tester.getRect(find.byKey(const Key('element-board')));
        final pitch = board.width / 7;
        final start = board.topLeft + const Offset(1.5, 2.5) * pitch;
        final end = start + Offset(0, pitch);
        Finder ripple(String cell) => find.byKey(ValueKey('salt-ripple-$cell'));
        double diameter(String cell) => tester
            .widget<FractionallySizedBox>(
              find.descendant(
                of: ripple(cell),
                matching: find.byType(FractionallySizedBox),
              ),
            )
            .widthFactor!;
        final drag = await tester.startGesture(start);
        await tester.pump();
        expect(ripple('B3'), findsNothing);
        await drag.moveTo(end);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        for (final cell in ['B3', 'B4']) {
          expect(ripple(cell), findsOneWidget);
        }
        expect(ripple('C4'), findsNothing);
        expect(ripple('C2'), findsNothing);
        expect(
          diameter('B3'),
          reduced ? equals(diameter('B4')) : greaterThan(diameter('B4')),
        );
        await tester.pumpAndSettle();
        expect(diameter('B3'), diameter('B4'));
        await drag.moveTo(start);
        await tester.pump();
        expect(ripple('B4'), findsNothing);
        await drag.moveTo(end);
        await tester.pump();
        expect(ripple('B4'), findsOneWidget);
        await drag.cancel();
        await tester.pump();
        expect(ripple('B4'), findsNothing);
        final retry = await tester.startGesture(start);
        await retry.moveTo(end);
        await tester.pump();
        expect(ripple('B4'), findsOneWidget);
        await retry.up();
        await tester.pump();
        expect(ripple('B4'), findsNothing);
        await tester.pumpAndSettle();
      },
    );
  }
  for (final cardFirst in [true, false]) {
    testWidgets(
      'Attraction can be cancelled or aimed again with cardFirst=$cardFirst',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: catalog,
            artwork: art,
            initialLanguage: 'en',
            initialCardEdition: CardEdition.engraved,
            unlockedPuzzle: '155',
          ),
        );
        await openPhase(tester, '155');
        final grid = tester.getRect(find.byKey(const Key('element-board')));
        final pitch = grid.width / 8;
        final heart = grid.topLeft + Offset(4.5, 3.5) * pitch;
        final five = grid.topLeft + Offset(1.5, 1.5) * pitch;
        int remaining() => int.parse(
          tester.widget<Text>(find.byKey(const Key('board-moves'))).data!,
        );
        final before = remaining();
        await tester.tapAt(heart);
        await tester.pumpAndSettle();
        final start = cardFirst ? five : heart;
        final end = cardFirst ? heart : five;
        for (final cancel in [true, false]) {
          final drag = await tester.startGesture(start);
          await drag.moveTo(end);
          await tester.pump();
          expect(tester.takeException(), isNull);
          if (cancel) {
            await drag.cancel();
          } else {
            await drag.moveTo(start);
            await drag.up();
          }
          await tester.pumpAndSettle();
          expect(remaining(), before);
        }
        final drag = await tester.startGesture(start);
        await drag.moveTo(grid.topLeft + Offset(5.5, 5.5) * pitch);
        await tester.pump();
        await drag.moveTo(end);
        await tester.pump();
        await drag.up();
        await tester.pump();
        final moving = find.byKey(const Key('attracted-card'));
        expect(tester.getCenter(moving), five);
        await tester.pump(const Duration(milliseconds: 120));
        expect((tester.getCenter(moving) - heart).distance, lessThan(.01));
        expect(find.byKey(const Key('reflection-D3')), findsOneWidget);
        await tester.pumpAndSettle();
        expect(remaining(), before - 1);
      },
    );
  }
  testWidgets('opening hint and control tooltips share readable spacing', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialLanguage: 'en',
        unlockedPuzzle: '001',
      ),
    );
    await openPhase(tester, '001');
    final bubble = find.byKey(const Key('fool-help-bubble'));
    final context = tester.element(bubble);
    final tooltip = Theme.of(context).tooltipTheme;
    final message = find.text(
      AppLocalizations.of(context)!.elementTraceIntoSquare,
    );
    final style = tester.widget<Text>(message).style!;
    expect(style.fontSize, 16);
    expect(style.color, tooltip.textStyle!.color);
    expect(tooltip, HintBubble.theme);
    expect(tester.widget<DecoratedBox>(bubble).decoration, isA<HintBubble>());
    expect(style, same(HintBubble.textStyle));
    expect(style.fontSize, tooltip.textStyle!.fontSize);
    expect(style.height, tooltip.textStyle!.height);
    final bounds = tester.getRect(bubble);
    final text = tester.getRect(message);
    expect(tooltip.constraints!.maxWidth, 300);
    expect(bounds.width, lessThanOrEqualTo(tooltip.constraints!.maxWidth));
    expect(bounds.width - text.width, greaterThanOrEqualTo(32 - 1e-6));
    expect(bounds.height - text.height, greaterThanOrEqualTo(24 - 1e-6));
    expect(
      tooltip.padding,
      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
    final label = AppLocalizations.of(context)!.howToPlay;
    final control = find.byWidgetPredicate(
      (w) => w is Tooltip && w.message == label,
    );
    await tester.longPress(control);
    await tester.pump(const Duration(milliseconds: 240));
    expectSharedHint(
      tester,
      label,
      target: find.descendant(of: control, matching: find.byType(IconButton)),
    );
  });

  testWidgets('020 accepts another opening under the gauge hint', (
    tester,
  ) async {
    final puzzle = catalog.puzzles.firstWhere(
      (p) => p.id == ArcanaReserve.debut,
    );
    final s = lookupAppLocalizations(const Locale('en'));
    final reserve = ArcanaReserve();
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialLanguage: 'en',
        unlockedPuzzle: puzzle.id,
        reserve: reserve,
      ),
    );
    await openPhase(tester, puzzle.id);
    expect(find.text(s.reserveSetup), findsOneWidget);
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / puzzle.size.columns;
    final start = board.topLeft + Offset(6.5 * pitch, .5 * pitch);
    final held = await tester.startGesture(start);
    await tester.pump();
    expect(find.text(s.reserveSetup), findsNothing);
    await held.cancel();
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(s.movesRemaining(puzzle.limit)),
      findsOneWidget,
    );
    final trace = await tester.startGesture(start);
    await trace.moveTo(start + Offset(0, pitch));
    await trace.up();
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(s.movesRemaining(puzzle.limit - 1)),
      findsOneWidget,
    );
    expect(find.text(s.reserveSetup), findsNothing);
    expect(find.text(s.reserveCascade), findsNothing);
    expect(reserve.chance, 0);
  });

  testWidgets('020 points the first missed roll hint at the gauge', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.reset);
    await checkArcanaReserve(
      tester,
      miss: true,
      loadedArt: art,
      loadedCatalog: PuzzleCatalog.parse(catalogSource),
    );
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
          loadedCatalog: PuzzleCatalog.parse(catalogSource),
        );
      },
    );
  }
  testWidgets(
    'a loss skips the closing cascade and its reserve roll',
    (tester) => checkClosingCascade(
      tester,
      loadedArt: art,
      loadedCatalogSource: catalogSource,
    ),
  );
  testWidgets(
    'a closing win still charges the gauge with reduced motion',
    (tester) => checkClosingCascade(
      tester,
      win: true,
      reducedMotion: true,
      loadedArt: art,
      loadedCatalogSource: catalogSource,
    ),
  );
  for (final moves in [2, 3]) {
    testWidgets('loss on move $moves restores the opening reserve for retry', (
      tester,
    ) async {
      final data = jsonDecode(catalogSource) as Map;
      final mooring = (data['puzzles'] as List).singleWhere(
        (p) => p['id'] == ArcanaReserve.debut,
      ) as Map;
      mooring['moves'] = moves;
      await checkArcanaReserve(
        tester,
        reducedMotion: true,
        loadedArt: art,
        loseAfterAward: moves == 3,
        loadedCatalog: PuzzleCatalog.parse(jsonEncode(data)),
      );
    });
  }
  testWidgets(
    'card taps tolerate drift and drags cannot fire on return',
    (tester) => checkCardTaps(tester, loadedArt: art, loadedCatalog: catalog),
  );
  testWidgets(
    'quick traces survive sparse events and refill',
    (tester) =>
        checkQuickTraces(tester, loadedArt: art, loadedCatalog: catalog),
  );
  for (final entry in longElementTraces.entries) {
    testWidgets('long ${entry.key} traces survive a stray cell at a turn', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      addTearDown(tester.view.reset);
      await checkLongElementTrace(
        tester,
        entry.value,
        loadedArt: art,
        loadedCatalogSource: catalogSource,
      );
    });
  }
  testWidgets('material art and optional signs follow every stage', (
    tester,
  ) async {
    for (final visible in [true, false]) {
      for (final tile in ElementTile.values.where(
        (tile) =>
            tile.traceableElement ||
            tile.isIron ||
            tile == ElementTile.tin ||
            tile == ElementTile.silver ||
            tile == ElementTile.lead ||
            tile == ElementTile.gold ||
            tile == ElementTile.zinc ||
            tile == ElementTile.antimony,
      )) {
        await tester.pumpWidget(
          SettingsScope(
            open: (_) {},
            hapticsEnabled: true,
            onHapticsChanged: (_) {},
            showElementSymbols: visible,
            onElementSymbolsChanged: (_) {},
            child: Center(
              child: SizedBox.square(
                dimension: 48,
                child: ElementGlyph(tile, art),
              ),
            ),
          ),
        );
        final glyph = find.byType(ElementGlyph);
        if (tile.isSulfur) {
          final red =
              tile == ElementTile.kindled || tile == ElementTile.burning;
          expect(
            find.byType(ColorFiltered),
            red ? findsOneWidget : findsNothing,
          );
        }
        final face = switch (tile) {
          ElementTile.settling || ElementTile.legacyFresh => ElementTile.salt,
          ElementTile.forming || ElementTile.legacySemi => ElementTile.semi,
          ElementTile.kindling ||
          ElementTile.kindled ||
          ElementTile.burning => ElementTile.sulfur,
          _ => tile,
        };
        expect(
          find.image(AssetImage(AppAssets.board(face))),
          findsOneWidget,
          reason: tile.name,
        );
        final paint = tester.widget<CustomPaint>(
          find.descendant(of: glyph, matching: find.byType(CustomPaint)).first,
        );
        expect(
          paint.foregroundPainter,
          visible ? isNotNull : isNull,
          reason: tile.name,
        );
        if (visible) {
          final bounds = tester
              .getRect(find.byType(Image))
              .shift(-tester.getTopLeft(glyph));
          await tester.runAsync(
            () => _checkSign(face, bounds, paint.foregroundPainter!),
          );
        }
      }
    }
  });

  for (final level in ['129', '142']) {
    testWidgets(
      'element symbols update the board and goals and survive relaunch on $level',
      (tester) async {
        final s = lookupAppLocalizations(const Locale('en'));
        final saves = <bool>[];
        Future<void> launch() async {
          await tester.pumpWidget(
            TarotSquaredApp(
              key: UniqueKey(),
              catalog: catalog,
              artwork: art,
              initialLanguage: 'en',
              unlockedPuzzle: level,
              initialElementSymbols: saves.lastOrNull ?? true,
              saveElementSymbols: (value) async => saves.add(value),
            ),
          );
          await tester.pumpAndSettle();
          await openPhase(tester, level);
        }

        void verifySigns(bool visible) {
          final board = find.byKey(const Key('element-board'));
          for (final area in [board, find.byType(ElementGoals)]) {
            final elements = find.descendant(
              of: area,
              matching: find.byWidgetPredicate(
                (w) =>
                    w is ElementGlyph &&
                    (w.tile.traceableElement || w.tile == ElementTile.silver),
              ),
            );
            expect(
              tester
                  .widgetList<ElementGlyph>(elements)
                  .map((w) => w.tile.base)
                  .toSet(),
              {
                ElementTile.sulfur,
                if (level == '142') ...{
                  ElementTile.salt,
                  ElementTile.silver,
                } else ...{
                  ElementTile.copperOre,
                  ElementTile.mercury,
                },
              },
            );
            final signs = find.descendant(
              of: elements,
              matching: find.byWidgetPredicate(
                (w) => w is CustomPaint && w.foregroundPainter != null,
              ),
            );
            expect(
              signs,
              findsNWidgets(visible ? elements.evaluate().length : 0),
            );
          }
        }

        await launch();
        verifySigns(true);
        for (final enabled in [false, true]) {
          await tester.tap(find.byTooltip(s.settings));
          await tester.pumpAndSettle();
          await tester.tap(find.text(s.settingsDisplay));
          await tester.pumpAndSettle();
          final toggle = find.widgetWithText(
            SwitchListTile,
            s.showElementSymbols,
          );
          expect(tester.widget<SwitchListTile>(toggle).value, !enabled);
          await tester.tap(toggle);
          await tester.pumpAndSettle();
          expect(tester.widget<SwitchListTile>(toggle).value, enabled);
          await tester.tap(find.byTooltip(s.close));
          await tester.pumpAndSettle();
          verifySigns(enabled);
          expect(saves.last, enabled);
          if (!enabled) {
            await launch();
            verifySigns(false);
          }
        }
        expect(saves, [false, true]);
      },
    );
  }
  testWidgets(
    'Slow Mode saves the setting and slows down a Salt trace',
    (tester) => checkSlowMode(tester, loadedArt: art, loadedCatalog: catalog),
  );
  testWidgets('moves give light impacts followed by softer cascade pulses', (
    tester,
  ) async {
    final impacts = <Object?>[];
    recordIPhoneImpacts(tester, impacts);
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
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final wave = ios ? 'soft' : 'HapticFeedbackType.selectionClick';
    expect(impacts, [
      for (final cards in [3, 0, 3, 4]) ...[
        if (ios) ...List.filled(cards, 'soft'),
        ios ? 'move' : 'HapticFeedbackType.lightImpact',
      ],
      ios ? 'move' : 'HapticFeedbackType.lightImpact',
      wave,
    ]);
  }, variant: TargetPlatformVariant.mobile());
  testWidgets(
    'one impact carries the strongest hit and later accents keep their timing',
    (tester) async {
      final impacts = <Object?>[];
      recordIPhoneImpacts(tester, impacts);
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          impacts.add(call.arguments);
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final feedback = BoardFeedback((_) {});
      addTearDown(feedback.dispose);
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final heavy = ios ? 'heavy' : 'HapticFeedbackType.heavyImpact';
      final medium = ios ? 'medium' : 'HapticFeedbackType.mediumImpact';
      final soft = ios ? 'soft' : 'HapticFeedbackType.selectionClick';
      feedback.move(lead: BoardSound.advance, detail: BoardSound.copper);
      feedback.move(lead: BoardSound.card, detail: BoardSound.shield);
      feedback.move(lead: BoardSound.trace, detail: BoardSound.root);
      feedback.move(lead: BoardSound.equalize);
      feedback.move(lead: BoardSound.solitude);
      feedback.event(BoardSound.leadDrop);
      feedback.move(lead: BoardSound.trace, detail: BoardSound.bell);
      feedback.pulse(BoardSound.bell);
      feedback.move(lead: BoardSound.whirlwind);
      feedback.move(lead: BoardSound.elastic);
      feedback.pulse(BoardSound.zincArc);
      expect(impacts, [
        heavy,
        heavy,
        medium,
        medium,
        soft,
        heavy,
        medium,
        medium,
        heavy,
        medium,
        medium,
      ]);
      impacts.clear();
      feedback.reducedMotionCascade([
        null,
        BoardSound.rite,
        BoardSound.cogwheel,
      ]);
      await tester.pump(const Duration(milliseconds: 99));
      expect(impacts, isEmpty);
      await tester.pump(const Duration(milliseconds: 101));
      expect(impacts, [soft, medium]);
      feedback.enabled = false;
      feedback.event(BoardSound.ink);
      feedback.pulse(BoardSound.bell);
      feedback.move(lead: BoardSound.revolution);
      await tester.pump(const Duration(milliseconds: 100));
      expect(impacts, [soft, medium]);
    },
    variant: TargetPlatformVariant.mobile(),
  );

  testWidgets('reduced motion spaces waves after an accessible shape release', (
    tester,
  ) async {
    final impacts = <Object?>[];
    recordIPhoneImpacts(tester, impacts);
    final feedback = BoardFeedback((_) {});
    feedback.update(StrokeShape.diamond);
    feedback.release(null);
    feedback.reducedMotionCascade([null, null, null]);
    expect(impacts, ['shape']);
    await tester.pump(const Duration(milliseconds: 100));
    expect(impacts, ['shape', 'shape']);
    await tester.pump(const Duration(milliseconds: 100));
    expect(impacts, ['shape', 'shape', 'soft']);
    await tester.pump(const Duration(milliseconds: 100));
    expect(impacts, ['shape', 'shape', 'soft', 'soft']);
    feedback.enabled = false;
    await tester.pump(const Duration(milliseconds: 100));
    expect(impacts, hasLength(4));
    feedback.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  testWidgets('disabling haptics cancels pending pulses and keeps sound', (
    tester,
  ) async {
    final impacts = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') impacts.add(call.arguments);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    const channel = MethodChannel('tarot/haptics');
    messenger.setMockMethodCallHandler(channel, (_) async => false);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    var sounds = 0;
    final feedback = BoardFeedback((_) => sounds++);
    feedback.update(StrokeShape.rectangle, at: Duration.zero);
    feedback.release(Duration.zero);
    feedback.enabled = false;
    feedback.update(StrokeShape.diamond, at: Duration.zero);
    feedback.release(Duration.zero);
    feedback.move();
    feedback.pulse();
    feedback.reducedMotionCascade([null, null]);
    feedback.finish(won: false);
    feedback.finish(won: true);
    feedback.enabled = true;
    await tester.pump(const Duration(milliseconds: 150));
    expect(sounds, 2);
    expect(impacts, ['HapticFeedbackType.mediumImpact']);
    feedback.move();
    feedback.pulse();
    await tester.pump();
    feedback.finish(won: false);
    feedback.finish(won: true);
    expect(impacts.skip(1), [
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.warningNotification',
      'HapticFeedbackType.successNotification',
    ]);
    feedback.dispose();
  }, variant: TargetPlatformVariant.mobile());
  testWidgets(
    'haptics switch persists and controls ordinary moves',
    (tester) =>
        checkHapticsSetting(tester, loadedArt: art, loadedCatalog: catalog),
    variant: TargetPlatformVariant.mobile(),
  );
  testWidgets(
    'square and diamond haptics follow closure and quick or held release',
    (tester) =>
        checkShapeHaptics(tester, loadedArt: art, loadedCatalog: catalog),
    variant: TargetPlatformVariant.mobile(),
  );
  testWidgets(
    'forming a Four during Sulfur burnout uses a normal refill',
    (tester) => checkFourRefill(tester, loadedArt: art, loadedCatalog: catalog),
  );
  test('move suggestions appear only when teaching a new rule', () {
    final taught = <HelpMechanic>{};
    var taughtReinforcedStone = false;
    for (final puzzle in catalog.puzzles) {
      final topics = HelpMechanic.completedElements(puzzle);
      final deal = ElementDeal(puzzle);
      if (deal.tutorialStep != null || deal.level.suggestions.isNotEmpty) {
        if (deal.level.stones.values.any((strength) => strength > 1) &&
            !taughtReinforcedStone) {
          expect(
            deal.level.guide.any(
              (path) =>
                  deal
                      .inspect(path)
                      ?.cells
                      .any((cell) => deal.wallStrengthAt(cell) > 1) ??
                  false,
            ),
            isTrue,
            reason: puzzle.id,
          );
          taughtReinforcedStone = true;
        } else {
          expect(topics.difference(taught), isNotEmpty, reason: puzzle.id);
        }
      }
      taught.addAll(topics);
    }
  });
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
  testWidgets('034 shows the Four cross and teaches the first reserve award', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    final reserve = ArcanaReserve();
    final deal = ElementDeal(catalog.puzzles[33]);
    final s = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialCardEdition: CardEdition.engraved,
        unlockedPuzzle: '034',
        initialLanguage: 'en',
        reserve: reserve,
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, '034');
    expect(find.text(s.elementMakeFour), findsOneWidget);
    expect(find.byKey(const Key('card-arrow-E5')), findsNothing);
    String gaugeValue() => tester
        .getSemantics(find.byKey(const Key('reserve-gauge')))
        .getSemanticsData()
        .value;
    expect(gaugeValue(), isEmpty);
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    Offset center(int i) =>
        board.topLeft +
        Offset(
          (deal.size.columnOf(i) + .5) * pitch,
          (deal.size.rowOf(i) + .5) * pitch,
        );
    Future<void> play(List<int> cells) async {
      final drag = await tester.startGesture(center(cells.first));
      for (final i in cells.skip(1)) {
        await drag.moveTo(center(i));
      }
      await drag.up();
      expect(deal.play(cells), isTrue);
      await tester.pumpAndSettle();
    }

    await play(deal.lesson!);
    expect(find.text(s.elementFour), findsOneWidget);
    await play(deal.lesson!);
    expect(reserve.count(ElementTile.fool), 1);
    expect(find.text(s.reserveEarned(s.foolChapter)), findsOneWidget);
    expect(gaugeValue(), s.reserveReady);
    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.byKey(const Key('reserve-flash')), findsOneWidget);
    await play(
      deal
          .options()
          .firstWhere(
            (m) => m.kind == ElementMove.trace && m.resolutions.length < 2,
          )
          .path,
    );
    expect(find.byKey(const Key('reserve-flash')), findsNothing);
    expect(find.text(s.reserveEarned(s.foolChapter)), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text(s.reserveEarned(s.foolChapter)), findsNothing);
    expect(gaugeValue(), s.reserveReady);
  });
  testWidgets(
    '093 blocks a crossing but allows a rectangle around both slopes',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: 'en',
          unlockedPuzzle: '093',
        ),
      );
      await openPhase(tester, '093');
      final grid = tester.getRect(find.byKey(const Key('element-board')));
      final size = catalog.puzzles.singleWhere((p) => p.id == '093').size;
      Offset center(String label) {
        final cell = size.parseCell(label);
        return grid.topLeft +
            Offset(size.columnOf(cell) + .5, size.rowOf(cell) + .5) *
                (grid.width / size.columns);
      }

      int moves() => int.parse(
        tester.widget<Text>(find.byKey(const Key('board-moves'))).data!,
      );
      Future<void> trace(String path) async {
        final points = path.split(' ').map(center);
        final drag = await tester.startGesture(points.first);
        for (final point in points.skip(1)) {
          await drag.moveTo(point);
          await tester.pump();
        }
        await drag.up();
        await tester.pumpAndSettle();
      }

      final start = moves();
      await trace('B4 C4 D4');
      expect(moves(), start);
      final deal = tester
          .widget<ElementPage>(find.byType(ElementPage))
          .active!
          .elements;
      for (final corner in ['B2', 'G2', 'B5', 'G5']) {
        deal.board[size.parseCell(corner)] = ElementTile.cup;
      }
      await trace('B2 G2 G5 B5 B2');
      expect(moves(), start - 1);
    },
  );

  testWidgets('002 labels the hatched cell as a fixed obstacle', (
    tester,
  ) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialLanguage: 'en',
        initialCardEdition: CardEdition.engraved,
        unlockedPuzzle: '002',
      ),
    );
    await openPhase(tester, '002');
    final s = lookupAppLocalizations(const Locale('en'));
    expect(find.text(s.elementWaterRule), findsOneWidget);
    final obstacle = find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          w.properties.label == s.labelWithDetail('C3', 'Obstacle'),
    );
    expect(obstacle, findsOneWidget);
    expect(tester.widget<Semantics>(obstacle).properties.onTap, isNull);
  });
  testWidgets('004 shows the slide until the player begins tracing', (
    tester,
  ) async {
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialLanguage: 'en',
        initialCardEdition: CardEdition.engraved,
        unlockedPuzzle: '004',
      ),
    );
    await openPhase(tester, '004');
    final s = lookupAppLocalizations(const Locale('en'));
    expect(find.text(s.elementSlideHint), findsOneWidget);
    final slope = find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          w.properties.label == s.labelWithDetail('B3', s.elementSlideRight),
    );
    expect(slope, findsOneWidget);
    expect(tester.widget<Semantics>(slope).properties.onTap, isNull);
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / catalog.puzzles[3].size.columns;
    final start = board.topLeft + Offset(2.5 * pitch, 2.5 * pitch);
    final drag = await tester.startGesture(start);
    await drag.moveTo(start + Offset(pitch, 0));
    await tester.pump();
    expect(find.text(s.elementSlideHint), findsNothing);
    await drag.up();
    await tester.pumpAndSettle();
    expect(find.text(s.elementSlideHint), findsNothing);
  });

  test('blank absorption appears as the lesson demonstrates it', () {
    final deal = ElementDeal(catalog.puzzles.singleWhere((p) => p.id == '005'));
    Set<HelpMechanic> currentTopics() =>
        HelpMechanic.elementLesson(deal, deal.inspect(deal.lesson!));

    expect(currentTopics(), contains(HelpMechanic.elementBlank));
    expect(currentTopics(), isNot(contains(HelpMechanic.elementBlastBlank)));
    final taught = <HelpMechanic>{};
    for (var route = deal.lesson; route != null; route = deal.lesson) {
      taught.addAll(currentTopics());
      expect(deal.play(route), isTrue);
    }
    expect(taught, contains(HelpMechanic.elementBlastBlank));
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
      'each revealed mechanic has a navigable board demonstration in $language',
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

          if (title == s.helpRectanglesTitle) {
            expect(find.text(s.shapeCardsRule), findsOneWidget);
          }
          if (page == 0) {
            await tester.drag(find.byType(PageView), const Offset(-350, 0));
          } else if (page < titles.length - 1) {
            await tester.tap(find.byTooltip(next));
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

Future<void> _checkSign(
  ElementTile tile,
  Rect face,
  CustomPainter painter,
) async {
  final asset = await rootBundle.load(AppAssets.board(tile));
  final codec = await ui.instantiateImageCodec(Uint8List.sublistView(asset));
  final image = (await codec.getNextFrame()).image;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(2)
    ..translate(4, 4);
  painter.paint(canvas, const Size.square(48));
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    face.shift(const Offset(56, 0)),
    Paint(),
  );
  final picture = recorder.endRecording();
  final raster = await picture.toImage(224, 112);
  final data = (await raster.toByteData())!;
  raster.dispose();
  picture.dispose();
  image.dispose();
  codec.dispose();
  int alpha(int x, int y) => data.getUint8((224 * y + x) * 4 + 3);
  Rect? ink;
  for (var y = 0; y < 112; y++) {
    for (var x = 0; x < 112; x++) {
      if (alpha(x, y) < 16) continue;
      final pixel = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
      ink = ink?.expandToInclude(pixel) ?? pixel;
      for (var dy = -4; dy <= 4; dy++) {
        for (var dx = -4; dx <= 4; dx++) {
          if (x + dx < 0 || x + dx >= 112 || y + dy < 0 || y + dy >= 112) {
            continue;
          }
          if (alpha(112 + x + dx, y + dy) >= 16) {
            fail('${tile.name} touches its sign');
          }
        }
      }
    }
  }
  expect(ink, isNotNull, reason: tile.name);
  expect(ink!.center.dx, closeTo(96.8, 1), reason: tile.name);
  expect(ink.center.dy, closeTo(15.2, 1), reason: tile.name);
  expect(ink.longestSide, closeTo(27, 1.5), reason: tile.name);
}
