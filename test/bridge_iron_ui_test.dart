import 'package:tarot_squared/fool/connected_art.dart';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'package:tarot_squared/fool/element_level.dart';

import 'app_test.dart' show dragStroke, openPhase;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    art = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });
  int frame(WidgetTester tester, String cell) {
    final section = tester.widget<CustomPaint>(
      find.byKey(Key('iron-barrier-$cell')),
    );
    expect(section.foregroundPainter, isNotNull);
    final sprite = section.painter! as ConnectedSprite;
    expect(sprite.sheet, same(art.image(Art.connectedIron)));
    return sprite.frame;
  }

  testWidgets('Iron joins both flanges at a corner before and after bending', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TarotSquaredApp(
        catalog: catalog,
        artwork: art,
        initialLanguage: 'en',
        initialCardEdition: CardEdition.engraved,
        unlockedPuzzle: '113',
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, '113');
    expect(frame(tester, 'D4'), 4);
    expect(frame(tester, 'D5'), 3);
    expect(frame(tester, 'E5'), 8);
    await dragStroke(tester, 'B5 C5 D5', size: catalog.puzzles[112].size);
    expect(frame(tester, 'D5'), 51);
  });

  testWidgets(
    'the bridge lesson bends a connected segment before opening its gap',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TarotSquaredApp(
          catalog: catalog,
          artwork: art,
          initialLanguage: 'en',
          initialCardEdition: CardEdition.engraved,
          unlockedPuzzle: '102',
        ),
      );
      await tester.pumpAndSettle();
      await openPhase(tester, '102');
      final board = tester.getRect(find.byKey(const Key('element-board')));
      final pitch = board.width / 6;
      final segment = find.byKey(const Key('iron-barrier-D4'));
      expect(
        tester.getRect(segment).top,
        closeTo(
          tester.getRect(find.byKey(const Key('iron-barrier-D3'))).bottom,
          .001,
        ),
      );
      final words = lookupAppLocalizations(const Locale('en'));
      Finder label(String coord, String name) =>
          find.bySemanticsLabel(words.labelWithDetail(coord, name));
      expect(label('D4', words.bridgeIron), findsOneWidget);
      expect(frame(tester, 'D4'), 5);
      await tester.tapAt(board.topLeft + Offset(2.5 * pitch, 3.5 * pitch));
      final frames = <int>{};
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        frames.add(frame(tester, 'D4'));
      }
      expect(frames, containsAllInOrder([21, 37, 53]));
      await tester.pumpAndSettle();
      expect(label('D4', words.bridgeWarpedIron), findsOneWidget);
      expect(label('D3', words.bridgeIron), findsOneWidget);
      await tester.tapAt(board.topLeft + Offset(4.5 * pitch, 3.5 * pitch));
      var fading = false;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        final fade = find.byKey(const Key('evaporate-D4'));
        if (fade.evaluate().isEmpty) continue;
        final opacity = tester.widget<FadeTransition>(fade).opacity.value;
        if (opacity <= 0 || opacity >= 1) continue;
        for (final cell in ['D3', 'D5']) {
          final neighbor =
              tester
                      .widget<CustomPaint>(
                        find.byKey(Key('iron-barrier-$cell')),
                      )
                      .painter!
                  as ConnectedSprite;
          expect(neighbor.previous, cell == 'D3' ? 5 : 1);
          expect(neighbor.remaining, opacity);
        }
        fading = true;
      }
      expect(fading, isTrue);
      await tester.pumpAndSettle();
      expect(segment, findsNothing);
      for (final cell in ['D3', 'D5']) {
        expect(frame(tester, cell), cell == 'D3' ? 1 : 0);
      }
      expect(
        tester.widget<Text>(find.byKey(const Key('goal-remaining-I'))).data,
        '${catalog.puzzles[101].elements.goals[ElementTile.iron]! - 1}',
      );
      expect(tester.takeException(), isNull);
    },
  );
}
