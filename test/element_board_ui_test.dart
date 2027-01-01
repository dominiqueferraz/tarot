import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show IconButton, SwitchListTile, Theme, Tooltip;
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/dialogs.dart' show SettingsScope;
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/connected_art.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/hint_bubble.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase;
import 'element_board_fixture.dart';
import 'element_touch_replay.dart';
import 'hint_checks.dart';

void main() {
  setUpElementBoard();
  testWidgets('icon presets keep cells and touches fixed', (tester) async {
    const percent = int.fromEnvironment(
      'TAROT_ICON_PERCENT',
      defaultValue: 100,
    );
    final scale = switch (percent) {
      90 => .90,
      60 => .60,
      _ => 1.0,
    };
    expect(BoardStyle.iconScale, scale);
    for (final tile in [
      ElementTile.cup,
      ElementTile.salt,
      ElementTile.phosphorusBlack,
      ElementTile.cogwheel,
      ElementTile.cup7,
      ElementTile.blank,
    ]) {
      var taps = 0;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox.square(
              dimension: 36,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: ElementGlyph(tile, art),
              ),
            ),
          ),
        ),
      );
      final glyph = find.byType(ElementGlyph);
      final cell = tester.getRect(glyph);
      expect(cell.size, const Size.square(36));
      final scaled = find.descendant(
        of: glyph,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Transform &&
              !widget.transformHitTests &&
              widget.transform.entry(0, 0) == scale,
        ),
      );
      final shrink = scale < 1 && !tile.numbered && !tile.blankCard;
      expect(scaled, shrink ? findsOneWidget : findsNothing, reason: tile.name);
      if (shrink) expect(tester.getCenter(scaled), cell.center);
      await tester.tapAt(cell.topLeft + const Offset(1, 1));
      await tester.pump();
      expect(taps, 1);
    }
  });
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

  testWidgets(
    'card taps tolerate drift and drags cannot fire on return',
    (tester) => checkCardTaps(tester, loadedArt: art, loadedCatalog: catalog),
  );
  testWidgets(
    'angled swipes preview the release and can continue into diamonds',
    (tester) => checkAngledSwipes(tester, loadedArt: art, loadedCatalog: catalog),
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
    final frames = <ElementTile, Rect>{};
    var glow = (light: 0, area: 0);
    for (final visible in [true, false]) {
      for (final tile in ElementTile.values.where((tile) => tile.material)) {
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
                child: RepaintBoundary(
                  key: const Key("material"),
                  child: ElementGlyph(tile, art),
                ),
              ),
            ),
          ),
        );
        final glyph = find.byType(ElementGlyph);
        final face = switch (tile) {
          ElementTile.settling || ElementTile.legacyFresh => ElementTile.salt,
          ElementTile.forming || ElementTile.legacySemi => ElementTile.semi,
          ElementTile.kindling => ElementTile.sulfur,
          ElementTile.burning => ElementTile.kindled,
          _ => tile,
        };
        if (face.grain || face.isSulfur) {
          expect(find.byType(ColorFiltered), findsNothing);
          if (!visible) {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const Key("material")),
            );
            await tester.runAsync(
              () => precacheImage(
                AssetImage(AppAssets.board(face)),
                tester.element(glyph),
              ),
            );
            await tester.pumpAndSettle();
            await tester.runAsync(() => _checkPowder(boundary, tile));
          }
        }
        final iron = tile.isIron;
        final drawing = iron
            ? find.byWidgetPredicate(
                (w) => w is CustomPaint && w.painter is IronSprite,
              )
            : find.image(AssetImage(AppAssets.board(face)));
        expect(drawing, findsOneWidget, reason: tile.name);
        final beam = iron
            ? tester.widget<CustomPaint>(drawing).painter as IronSprite
            : null;
        if (iron) expect(beam!.frame, tile == ElementTile.warpedIron ? 48 : 0);
        final paint = tester.widget<CustomPaint>(
          find.descendant(of: glyph, matching: find.byType(CustomPaint)).first,
        );
        expect(
          paint.foregroundPainter,
          visible ? isNotNull : isNull,
          reason: tile.name,
        );
        if (tile.grain) expect(find.byType(ColorFiltered), findsNothing);
        final bounds = tester.getRect(drawing).shift(-tester.getTopLeft(glyph));
        if (visible) {
          frames[tile] = bounds;
          if (tile.isPhosphorus) {
            final overlay = tester
                .widgetList<CustomPaint>(
                  find.ancestor(
                    of: drawing,
                    matching: find.byType(CustomPaint),
                  ),
                )
                .firstWhere((w) => w.foregroundPainter != null && w != paint);
            final next = (await tester.runAsync(
              () => _measureGlow(overlay.foregroundPainter!),
            ))!;
            expect(next.light, greaterThan(glow.light), reason: tile.name);
            expect(next.area, greaterThan(glow.area * 1.5), reason: tile.name);
            glow = next;
          }
          await tester.runAsync(
            () => _checkSign(face, bounds, paint.foregroundPainter!, beam),
          );
        } else {
          expect(bounds, frames[tile], reason: tile.name);
        }
      }
    }
  });

  for (final level in ['080', '129', '142']) {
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
                    (w.tile.traceableElement ||
                        w.tile == ElementTile.silver ||
                        w.tile == ElementTile.tin),
              ),
            );
            expect(
              tester
                  .widgetList<ElementGlyph>(elements)
                  .map((w) => w.tile.base)
                  .toSet(),
              {
                ElementTile.sulfur,
                if (level == '080') ...{
                  ElementTile.copperOre,
                  ElementTile.salt,
                },
                if (level == '080') ElementTile.mercury,
                if (level == '129') ElementTile.tin,
                if (level == '142') ElementTile.silver,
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
  testWidgets(
    'forming a Four during Sulfur burnout uses a normal refill',
    (tester) => checkFourRefill(tester, loadedArt: art, loadedCatalog: catalog),
  );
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
      for (final corner in ['B2', 'G2', 'B7', 'G7']) {
        deal.board[size.parseCell(corner)] = ElementTile.cup;
      }
      await trace('B2 G2 G7 B7 B2');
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
}

Future<void> _checkSign(
  ElementTile tile,
  Rect face,
  CustomPainter painter,
  IronSprite? beam,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(2)
    ..translate(8, 8);
  painter.paint(canvas, const Size.square(48));
  canvas.translate(64 + face.left, face.top);
  if (beam != null) {
    beam.paint(canvas, face.size);
  } else {
    final asset = await rootBundle.load(AppAssets.board(tile));
    final codec = await ui.instantiateImageCodec(Uint8List.sublistView(asset));
    final image = (await codec.getNextFrame()).image;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & face.size,
      Paint(),
    );
    image.dispose();
    codec.dispose();
  }
  final picture = recorder.endRecording();
  final raster = await picture.toImage(256, 128);
  final data = (await raster.toByteData())!;
  raster.dispose();
  picture.dispose();
  int alpha(int x, int y) => data.getUint8((256 * y + x) * 4 + 3);
  Rect? silhouette;
  for (var y = 0; y < 128; y++) {
    for (var x = 0; x < 128; x++) {
      if (alpha(128 + x, y) < 16) continue;
      final pixel = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
      silhouette = silhouette?.expandToInclude(pixel) ?? pixel;
    }
  }
  final wide = tile.isSulfur || tile == ElementTile.moltenCopper;
  expect(
    tile.grain ? silhouette!.height : silhouette!.longestSide,
    closeTo(
      tile.grain
          ? 53.76
          : wide
          ? 76.8
          : 67.2,
      2,
    ),
    reason: tile.name,
  );
  expect(
    silhouette.shortestSide / silhouette.longestSide,
    tile == ElementTile.salt || tile.isSulfur
        ? closeTo(.65, .04)
        : greaterThanOrEqualTo(.90),
    reason: tile.name,
  );
  if (tile.grain) {
    if (tile == ElementTile.semi || tile == ElementTile.crystal) {
      expect(silhouette.width, closeTo(58.06, 1.5), reason: tile.name);
    }

    expect(silhouette.left, greaterThanOrEqualTo(16), reason: tile.name);
    expect(silhouette.right, lessThanOrEqualTo(112), reason: tile.name);
  }
  expect(silhouette.center.dx, closeTo(64, 1), reason: tile.name);
  expect(silhouette.center.dy, closeTo(64, 1), reason: tile.name);
  Rect? ink;
  for (var y = 0; y < 128; y++) {
    for (var x = 0; x < 128; x++) {
      if (alpha(x, y) < 16) continue;
      final pixel = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
      ink = ink?.expandToInclude(pixel) ?? pixel;
      for (var dy = -4; dy <= 4; dy++) {
        for (var dx = -4; dx <= 4; dx++) {
          if (x + dx < 0 || x + dx >= 128 || y + dy < 0 || y + dy >= 128) {
            continue;
          }
          if (alpha(128 + x + dx, y + dy) >= 16) {
            fail('${tile.name} touches its sign');
          }
        }
      }
    }
  }
  expect(ink, isNotNull, reason: tile.name);
  expect(ink!.center.dx, closeTo(111.04, 1), reason: tile.name);
  expect(ink.center.dy, closeTo(16.96, 1), reason: tile.name);
  expect(ink.width, closeTo(23, 1.5), reason: tile.name);
  expect(ink.height, closeTo(23, 1.5), reason: tile.name);
}

Future<({int light, int area})> _measureGlow(CustomPainter painter) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), const Size.square(48));
  final picture = recorder.endRecording();
  final image = await picture.toImage(48, 48);
  final data = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  var light = 0;
  var area = 0;
  var peakAlpha = 0;
  for (var i = 0; i < data.lengthInBytes; i += 4) {
    light += data.getUint8(i) + data.getUint8(i + 1) + data.getUint8(i + 2);
    final alpha = data.getUint8(i + 3);
    if (alpha >= 16) area++;
    if (alpha > peakAlpha) peakAlpha = alpha;
  }
  expect(peakAlpha, lessThan(255 * .75));
  return (light: light, area: area);
}

Future<void> _checkPowder(
  RenderRepaintBoundary boundary,
  ElementTile tile,
) async {
  final red = tile == ElementTile.kindled || tile == ElementTile.burning;
  final image = await boundary.toImage(pixelRatio: 4);
  final data = (await image.toByteData())!;
  image.dispose();
  final totals = [0, 0, 0];
  var greenSquares = 0;
  var brightestGreen = 0;
  var brightestRed = 0;
  var sumSquares = 0;
  var count = 0;
  for (var i = 0; i < data.lengthInBytes; i += 4) {
    if (data.getUint8(i + 3) < 250) continue;
    final green = data.getUint8(i + 1);
    if (data.getUint8(i) > brightestRed) brightestRed = data.getUint8(i);
    final channel = data.getUint8(i + (red ? 0 : 1));
    sumSquares += channel * channel;
    greenSquares += green * green;
    if (green > brightestGreen) brightestGreen = green;
    for (var c = 0; c < 3; c++) {
      totals[c] += data.getUint8(i + c);
    }
    count++;
  }
  expect(count, greaterThan(0));
  if (tile.grain) {
    const saltWhite = [226, 219, 209];
    for (var c = 0; c < 3; c++) {
      expect(totals[c] / count, closeTo(saltWhite[c], 4), reason: tile.name);
    }
    return;
  }
  expect(brightestRed, lessThan(245));
  expect(brightestGreen, lessThan(red ? 65 : 203));
  final mean = totals[red ? 0 : 1] / count;
  expect(sumSquares / count - mean * mean, greaterThan(red ? 540 : 550));
  if (red) {
    final greenMean = totals[1] / count;
    expect(greenSquares / count - greenMean * greenMean, greaterThan(220));
  }
  final original = red ? [229, 46, 26] : [229, 176, 28];
  for (var c = 0; c < 3; c++) {
    expect(
      totals[c] / count,
      closeTo(original[c], 6),
      reason: 'Sulfur channel $c, kindled=$red',
    );
  }
}
