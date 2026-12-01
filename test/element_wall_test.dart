import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase;

Future<void> checkPaintedWall(CustomPainter painter, int cracks) async {
  const pitch = 36;
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), const Size.square(36));
  final picture = recorder.endRecording();
  final image = picture.toImageSync(pitch, pitch);
  final pixels = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  image.dispose();
  picture.dispose();

  for (var y = 0; y < pitch; y++) {
    for (var x = 0; x < pitch; x++) {
      expect(
        pixels.getUint8((y * pitch + x) * 4 + 3),
        255,
        reason: 'Transparent masonry at ($x, $y) with $cracks cracks',
      );
    }
  }
  final dark = <int>{};
  for (var i = 0; i < pitch * pitch; i++) {
    final rgba = pixels.getUint32(i * 4, Endian.big);
    if (rgba >> 24 < 120 &&
        ((rgba >> 16) & 255) < 115 &&
        ((rgba >> 8) & 255) < 110) {
      dark.add(i);
    }
  }
  var fissures = 0;
  while (dark.isNotEmpty) {
    final component = [dark.first];
    dark.remove(component.first);
    for (var n = 0; n < component.length; n++) {
      final x = component[n] % pitch, y = component[n] ~/ pitch;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final nx = x + dx, ny = y + dy;
          if (nx < 0 || nx >= pitch || ny < 0 || ny >= pitch) continue;
          final neighbour = ny * pitch + nx;
          if (dark.remove(neighbour)) component.add(neighbour);
        }
      }
    }
    expect(
      component.where((i) => pixels.getUint8(4 * i) < 90).length,
      greaterThanOrEqualTo(4),
      reason: 'Each fissure has a continuous dark core at phone size',
    );
    fissures++;
  }
  expect(fissures, cracks);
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
    final rows = data['board'] as List;
    rows[2] = rows[2].toString().replaceFirst('S#3', '#1#6');
    catalog = PuzzleCatalog.parse(jsonEncode(source));
  });
  testWidgets(
    'one through six cracks remain individually visible on an opaque wall',
    (tester) async {
      for (var cracks = 1; cracks <= 6; cracks++) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox.square(
                dimension: 36,
                child: ElementGlyph(ElementTile.stone, artwork, cracks: cracks),
              ),
            ),
          ),
        );
        final painter = tester
            .widget<CustomPaint>(find.byType(CustomPaint))
            .painter!;
        await tester.runAsync(() => checkPaintedWall(painter, cracks));
      }
    },
  );
  for (final edition in CardEdition.values) {
    testWidgets(
      'adjacent masonry reaches cell edges and retains damage in ${edition.name}',
      (tester) async {
        await tester.pumpWidget(
          TarotSquaredApp(
            catalog: catalog,
            artwork: artwork,
            unlockedPuzzle: '031',
            initialLanguage: 'en',
            initialCardEdition: edition,
          ),
        );
        await tester.pumpAndSettle();
        await openPhase(tester, '031');
        final board = tester.getRect(find.byKey(const Key('element-board')));
        final puzzle = catalog.puzzles.singleWhere((p) => p.id == '031');
        final pitch = board.width / puzzle.size.columns;
        final first = find.byKey(const Key('stone-wall-B3'));
        final next = find.byKey(const Key('stone-wall-C3'));
        final bounds = tester.getRect(next);
        expect(bounds.width, closeTo(pitch, .001));
        expect(bounds.height, closeTo(pitch, .001));
        expect(tester.getRect(first).right, closeTo(bounds.left, .001));
        final words = lookupAppLocalizations(const Locale('en'));
        Finder cracks(int n) => find.bySemanticsLabel(
          words.labelWithDetail('C3', words.elementStoneCracks(n)),
        );
        expect(cracks(6), findsOneWidget);
        await tester.runAsync(
          () => checkPaintedWall(tester.widget<CustomPaint>(next).painter!, 6),
        );
        await tester.tapAt(board.topLeft + Offset(4.5 * pitch, 2.5 * pitch));
        await tester.pumpAndSettle();
        expect(cracks(2), findsOneWidget);
        await tester.runAsync(
          () => checkPaintedWall(tester.widget<CustomPaint>(next).painter!, 2),
        );
        expect(tester.getRect(next), bounds);
        expect(tester.getRect(first).right, closeTo(bounds.left, .001));
      },
    );
  }
}
