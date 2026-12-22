import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'app_test.dart' show openPhase;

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
          unlockedPuzzle: '101',
        ),
      );
      await tester.pumpAndSettle();
      await openPhase(tester, '101');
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
      expect(tester.widget<CustomPaint>(segment).foregroundPainter, isNotNull);
      await tester.tapAt(board.topLeft + Offset(2.5 * pitch, 3.5 * pitch));
      await tester.pumpAndSettle();
      expect(label('D4', words.bridgeWarpedIron), findsOneWidget);
      expect(tester.widget<CustomPaint>(segment).foregroundPainter, isNotNull);
      expect(label('D3', words.bridgeIron), findsOneWidget);
      await tester.tapAt(board.topLeft + Offset(4.5 * pitch, 3.5 * pitch));
      await tester.pumpAndSettle();
      expect(segment, findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const Key('goal-remaining-I'))).data,
        '2',
      );
      expect(tester.takeException(), isNull);
    },
  );
}
