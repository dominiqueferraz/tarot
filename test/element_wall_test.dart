import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase;
import 'board_ui_harness.dart';

const pitch = 36;
typedef WallMarks = ({
  List<Offset> intact,
  List<Offset> broken,
  int transparent,
});

Future<WallMarks> readMarks(CustomPainter painter) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), const Size.square(36));
  final picture = recorder.endRecording();
  final image = picture.toImageSync(pitch, pitch);
  final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  image.dispose();
  picture.dispose();

  final pale = <int>{}, dark = <int>{};
  var transparent = 0;
  for (var i = 0; i < pitch * pitch; i++) {
    final offset = i * 4;
    final r = data.getUint8(offset), g = data.getUint8(offset + 1);
    if (data.getUint8(offset + 3) < 255) transparent++;
    if (r >= 250 && g >= 241) pale.add(i);
    if (r < 115 && g < 108) dark.add(i);
  }

  List<Offset> centers(Set<int> pixels) {
    final marks = <Offset>[];
    while (pixels.isNotEmpty) {
      final connected = [pixels.first];
      pixels.remove(connected.first);
      var sum = Offset.zero;
      for (var n = 0; n < connected.length; n++) {
        final x = connected[n] % pitch, y = connected[n] ~/ pitch;
        sum += Offset(x.toDouble(), y.toDouble());
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final nx = x + dx, ny = y + dy;
            if (nx < 0 || nx >= pitch || ny < 0 || ny >= pitch) continue;
            final neighbour = ny * pitch + nx;
            if (pixels.remove(neighbour)) connected.add(neighbour);
          }
        }
      }
      if (connected.length >= 3) marks.add(sum / connected.length.toDouble());
    }
    return marks;
  }

  return (
    intact: centers(pale),
    broken: centers(dark),
    transparent: transparent,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork artwork;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    artwork = await Artwork.load();
    final source = jsonDecode(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final data = (source['puzzles'] as List).singleWhere(
      (p) => p['id'] == '031',
    );
    data.remove('gilding');
    data['tuning'].remove('gildedCell');
    data['board'] = [
      '#1#2#3#4#5#6.',
      'OuuOS_S',
      'W#1#2#1SWW',
      'WSSWuuW',
      'WSOOCaa',
      '.SOWWCC',
    ];
    data['maxRank'] = 5;
    data['openingValues'] = {'E3': 4, 'B4': 5};
    data['lesson'] = ['E3', 'B4'];
    data['goals'] = {'#': 3, 'u': 7};
    final gasworks = (source['puzzles'] as List).singleWhere(
      (p) => p['id'] == '036',
    );
    gasworks['openingValues'] = {};
    gasworks['lesson'] = [];
    gasworks['board'][0] = '#1CCSW#1.';
    gasworks['tuning']['reserve']['#'] = {'A1': 'C', 'F1': 'W'};
    gasworks['board'][4] = 'WS#2OCaa';
    gasworks['board'][2] = '>au..W<';
    gasworks['board'][3] = 'WOaCOCC';
    catalog = PuzzleCatalog.parse(jsonEncode(source));
  });

  Future<ElementDeal> open(
    WidgetTester tester,
    String id,
    CardEdition edition, {
    bool fast = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: artwork,
        unlockedPuzzle: id,
        initialLanguage: 'en',
        initialFastMode: fast,
        initialCardEdition: edition,
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, id);
    return ElementDeal(catalog.puzzles.singleWhere((p) => p.id == id));
  }

  Finder wall(String label) => find.byKey(Key('stone-wall-$label'));
  void expectRemaining(WidgetTester tester, int value) {
    final count = find.byKey(const Key('goal-remaining-#'));
    expect(tester.widget<Text>(count).data, '$value');
  }

  void expectRefilled(WidgetTester tester, ElementDeal deal, String label) {
    final tile = deal.board[deal.size.parseCell(label)];
    expect(tile, isNot(anyOf(ElementTile.stone, ElementTile.water)));
    expect(wall(label), findsNothing);
    final words = lookupAppLocalizations(const Locale('en'));
    final name = words.labelWithDetail(label, elementName(words, tile));
    final cell = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == name &&
          widget.properties.button == true &&
          widget.properties.onTap != null,
    );
    expect(cell, findsOneWidget);
    expect(
      find.descendant(of: cell, matching: find.byType(ElementGlyph)),
      findsOneWidget,
    );
  }

  Future<WallMarks> marks(WidgetTester tester, String label) async {
    final painter = tester.widget<CustomPaint>(wall(label)).painter!;
    return (await tester.runAsync(() => readMarks(painter)))!;
  }

  Future<void> gesture(WidgetTester tester, ElementDeal deal) async {
    final bounds = tester.getRect(find.byKey(const Key('element-board')));
    final step = bounds.width / deal.size.columns;
    Offset at(int cell) =>
        bounds.topLeft +
        Offset(
          (deal.size.columnOf(cell) + .5) * step,
          (deal.size.rowOf(cell) + .5) * step,
        );
    final route =
        deal.lesson ?? ['B3', 'C3', 'C4'].map(deal.size.parseCell).toList();
    final pointer = await tester.startGesture(at(route.first));
    for (final cell in route.skip(1)) {
      await pointer.moveTo(at(cell));
    }
    await pointer.up();
    await tester.pump();
    expect(deal.play(route), isTrue);
  }

  for (final fast in [false, true]) {
    testWidgets(
      'walls split, crumble and refill as the count drops (fast mode: $fast)',
      (tester) async {
        final deal = await open(
          tester,
          '031',
          CardEdition.engraved,
          fast: fast,
        );
        final face = tester.getRect(wall('C3'));
        final board = tester.getRect(find.byKey(const Key('element-board')));
        final step = board.width / deal.size.columns;
        final cell =
            board.topLeft + Offset(2 * step, 2 * step) & Size.square(step);
        expect(face, rectMoreOrLessEquals(cell.deflate(step * .08)));
        expect(
          face.left - tester.getRect(wall('B3')).right,
          closeTo(step * .16, .001),
        );
        for (final (i, label) in ['A1', 'B1', 'C1', 'D1', 'E1', 'F1'].indexed) {
          final state = await marks(tester, label);
          expect(state.intact, hasLength(i + 1));
          expect(state.broken, isEmpty);
          expect(state.transparent, 0);
        }
        final start = await marks(tester, 'C3');
        expect(start.intact, hasLength(2));
        final words = lookupAppLocalizations(const Locale('en'));
        expect(
          find.bySemanticsLabel(
            words.labelWithDetail('C3', words.elementStoneRemaining(2)),
          ),
          findsOneWidget,
        );
        expectRemaining(tester, 3);
        await gesture(tester, deal);
        await tester.pump(Duration(milliseconds: fast ? 125 : 250));
        final during = await marks(tester, 'D3');
        expect(during.intact, isEmpty);
        expect(during.broken, hasLength(1));
        expect(during.transparent, 0);
        await tester.pump(Duration(milliseconds: fast ? 73 : 145));
        expect((await marks(tester, 'D3')).transparent, greaterThan(0));
        await tester.pumpAndSettle();
        final after = await marks(tester, 'C3');
        expect(after.intact, hasLength(1));
        expect(after.broken, hasLength(1));
        expect(after.transparent, 0);
        for (final stud in after.intact) {
          expect(start.intact, contains(stud));
        }
        for (final fracture in after.broken) {
          expect(
            start.intact.any((stud) => (stud - fracture).distance < 3),
            isTrue,
          );
        }
        expect(
          find.bySemanticsLabel(
            words.labelWithDetail('C3', words.elementStoneRemaining(1)),
          ),
          findsOneWidget,
        );
        expectRefilled(tester, deal, 'D3');
        expectRemaining(tester, 2);
        expect(tester.getRect(wall('C3')), face);
        await gesture(tester, deal);
        await tester.pump(Duration(milliseconds: fast ? 125 : 250));
        final finalHit = await marks(tester, 'C3');
        expect(finalHit.broken, hasLength(2));
        expect(finalHit.transparent, 0);
        await tester.pumpAndSettle();
        expectRefilled(tester, deal, 'C3');
        expectRemaining(tester, 0);
        BoardUiHarness.verifyElements(
          tester,
          deal,
          label: '031 walls cleared (fast mode: $fast)',
        );
      },
    );
  }

  testWidgets('mixed fire leaves both wall studs intact', (tester) async {
    final deal = await open(tester, '036', CardEdition.engraved);
    await gesture(tester, deal);
    await tester.pump(const Duration(milliseconds: 250));
    final impact = await marks(tester, 'C5');
    expect(impact.intact, hasLength(2));
    expect(impact.broken, isEmpty);
    expect(impact.transparent, 0);
    await tester.pumpAndSettle();
    expect(wall('C5'), findsOneWidget);
    expectRemaining(tester, 3);
  });
}
